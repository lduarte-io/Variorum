//
//  TimelineView.swift
//  Variorum
//
//  The timeline view: keyset pages under the strict-stamp semantics — a
//  timeline keyed on a stamp lists ONLY rows carrying it (an undated post
//  is not on the entry-date timeline); the `library` lens is the total
//  surface (missing stamps COALESCE to created_at). A page costs the page,
//  wherever it sits (P1); "Load more" continues from the cursor. Item
//  affordance: open-in-editor only (PROVISIONAL). It wears the voice —
//  `VoiceTokens` for every size and ink, `TimeStampFace` for every stamp
//  (one note's time, one grammar).
//

import Foundation
import Observation
import SwiftUI
import VariorumCore

@MainActor
@Observable
final class TimelineViewModel {
    enum Lens: String, CaseIterable, Identifiable {
        case entryDate = "Entry date"
        case lastTouched = "Last touched"
        case lastMajorRevision = "Major revision"
        case library = "All notes"
        var id: String { rawValue }

        /// **Which Library sort this lens IS.**
        /// The rows' stamps are worded by the one brain, and *which* stamp
        /// a row is showing is a rule the Library already owns
        /// (`LibrarySortFace.stampSubject`) — so this lens says which sort
        /// it is rather than repeating that rule, which would be the drift
        /// class. `.library` is the total surface ordered by last-touched.
        nonisolated var sort: Queries.LibrarySort {
            switch self {
            case .entryDate: .entryDate
            case .lastTouched, .library: .lastTouched
            case .lastMajorRevision: .lastMajorRevision
            }
        }

        /// What the row's trailing stamp is ABOUT under this lens.
        nonisolated var stampSubject: TimeStampFace.Subject {
            LibrarySortFace.stampSubject(sort)
        }
    }

    @ObservationIgnored private let session: AppSession
    let pageSize = 50

    private(set) var lens: Lens = .lastTouched
    /// **The All Wings Library's Timeline** (VX-1041): every lens lists the
    /// wings taking part (the store's span at each page), each row wearing
    /// its wing's dot; false lists the wing she stands in. The view sets it
    /// from the Library's scope before each reload.
    var allWings = false
    private(set) var items: [Queries.TimelineItem] = []
    private(set) var exhausted = false
    private(set) var lastError: String?
    /// **Who reaches each row's note now** (VX-268 — the ONE icon on the
    /// rows): `Queries.mcpNoteReaches`,
    /// HELD over the near window (`reachIDs`); a row outside it keeps its last
    /// answer until she scrolls back (the Library's own rule).
    private(set) var reach: [String: [MCPPlaceReach]] = [:]

    /// **VX-831 — each row's Private mark** (the closed eye beside the shared
    /// icon): `Queries.privateMarksDrawn`, HELD over the SAME near window
    /// (`reachIDs`) — drawn only while a client is approved (R-878-K3).
    private(set) var privateMarks: [String: Queries.PrivateMark] = [:]

    /// **The near window** (`NearWindow`, the Library's
    /// own rule, over this list's 50-row pages): the pages around the rows on
    /// screen. Only a page boundary moves it.
    private(set) var nearPages: ClosedRange<Int> = 0...1
    /// The rows on screen now, by position (the List's own reports).
    @ObservationIgnored private var visible: Set<Int> = []
    /// Each loaded row's position, rebuilt whenever the rows change.
    @ObservationIgnored private var positions: [String: Int] = [:]

    init(session: AppSession) {
        self.session = session
    }

    /// **The rows whose reach the view HOLDS** (its `.task(id:)` reads this):
    /// the near window's rows — the pages around what is on screen, never
    /// every page she has loaded. The read touches `container` (rewritten at
    /// autosave rate), so holding every loaded page would grow a batch with
    /// each "Load More" that re-runs on every keystroke's save while the
    /// Timeline stands beside an editor — the P1 shape `AppDatabase.observe`
    /// forbids (a held observation's fetch must itself be viewport-shaped).
    var reachIDs: [String] {
        let start = nearPages.lowerBound * pageSize
        let end = min(items.count, (nearPages.upperBound + 1) * pageSize)
        guard start < end else { return [] }
        return items[start..<end].map(\.postID)
    }

    /// A row came on screen (the List's own report) — moves the window when
    /// it crosses a page.
    func rowAppeared(_ id: String) {
        guard let position = positions[id] else { return }
        visible.insert(position)
        moveWindow()
    }

    /// A row left the screen. The window never shrinks to an empty screen
    /// between two rows' reports (the Library's rule).
    func rowDisappeared(_ id: String) {
        guard let position = positions[id] else { return }
        visible.remove(position)
        if !visible.isEmpty { moveWindow() }
    }

    private func moveWindow() {
        let next = NearWindow.pages(visible: visible, count: items.count, pageSize: pageSize)
        if next != nearPages { nearPages = next }
    }

    /// The rows changed (a page landed, a lens switched): re-index them and
    /// let the window settle on the listing as it now stands.
    private func rowsChanged() {
        var index: [String: Int] = [:]
        index.reserveCapacity(items.count)
        for (position, item) in items.enumerated() { index[item.postID] = position }
        positions = index
        if items.isEmpty { visible = [] }
        visible = visible.filter { $0 < items.count }
        moveWindow()
    }

    /// VX-268 — hold the window's reach (the view's `.task(id: reachIDs)` —
    /// a page boundary crossed, a page landed in the window or a lens
    /// switched restarts it). Only the held rows' answers land; a row outside
    /// keeps its last one.
    func holdReach(_ ids: [String]) async {
        await MCPRowReach.hold(session, { try Queries.mcpNoteReaches($0, noteIDs: ids) }) { [weak self] value in
            self?.landReach(value, for: ids)
        }
    }

    /// VX-831 — hold the window's Private marks (the view's `.task(id:
    /// reachIDs)` beside the reach's). Only the held rows' answers land.
    func holdPrivateMarks(_ ids: [String]) async {
        await PrivateMarkHold.notes(session, ids) { [weak self] value in
            guard let self else { return }
            var next = self.privateMarks
            for id in ids { next[id] = value[id] }
            if next != self.privateMarks { self.privateMarks = next }
        }
    }

    private func landReach(_ value: [String: [MCPPlaceReach]], for ids: [String]) {
        var next = reach
        for id in ids {
            let found = value[id] ?? []
            next[id] = found.isEmpty ? nil : found
        }
        if next != reach { reach = next }
    }

    func setLens(_ new: Lens) async {
        lens = new
        await reload()
    }

    func reload() async {
        items = []
        exhausted = false
        rowsChanged()
        await loadMore()
    }

    /// One page per call — keyset for the stamp lenses (the cursor is the
    /// last item), a growing top-N for the total surface (a deliberate
    /// user action, cost ∝ post count, never corpus text).
    func loadMore() async {
        guard !exhausted else { return }
        do {
            switch lens {
            case .library:
                let limit = items.count + pageSize
                let wing = session.wing.currentID  // 13i-d U5: this library's
                let allWings = allWings
                let page = try await session.database.read { [limit] db in
                    try Queries.library(
                        db, sort: .lastTouched, direction: .desc, limit: limit, wingID: wing,
                        wings: allWings ? try Queries.allWingsSpan(db) : nil)
                }
                exhausted = page.count < limit
                items = page
                rowsChanged()
            case .entryDate, .lastTouched, .lastMajorRevision:
                let order: Queries.TimelineOrder = switch lens {
                case .entryDate: .entryDate
                case .lastMajorRevision: .lastMajorRevision
                default: .lastTouched
                }
                let cursor = items.last
                let wing = session.wing.currentID  // VX-1188: this library's, as the total lens
                let allWings = allWings
                let page = try await session.database.read { [pageSize] db in
                    try Queries.timelinePage(
                        db, order: order, direction: .desc, after: cursor, limit: pageSize, wingID: wing,
                        wings: allWings ? try Queries.allWingsSpan(db) : nil)
                }
                exhausted = page.count < pageSize
                items += page
                rowsChanged()
            }
            lastError = nil
        } catch {
            lastError = String(describing: error)
        }
    }
}

struct TimelineView: View {
    /// VX-268 (P-1's declared ⇔ rendered walk): a row's ONE shared icon and
    /// its popover's Change… / Revoke.
    static let surfaceCapabilities: [CapabilityID] = MCPSharedIcon.surfaceCapabilities
        // VX-831: the Private mark beside it.
        + PrivateMarkView.noteSurfaceCapabilities

    let session: AppSession
    /// **The Library shows All wings** (VX-1041): the lenses list the wings
    /// taking part, each row wearing its wing's dot.
    var allWings = false
    var openPost: (String) -> Void
    /// "now", for the relative rule (the `CatalogRowStamp` convention: a
    /// default here, injected by a pin so the pin holds the rule and not
    /// the machine's clock).
    var now: Date = Date()
    @State private var model: TimelineViewModel

    /// The voice, in the `LibraryCatalogView` shape: optional environment,
    /// the leading
    /// voice's tokens as the fallback, so a test host without a store still
    /// renders.
    @Environment(ThemeStore.self) private var themeStore: ThemeStore?
    @Environment(\.colorScheme) private var scheme
    /// VX-1041: the window's wings — the rows' dots in the All Wings Library
    /// (nil in harness mounts: no dot).
    @Environment(WingsModel.self) private var wings: WingsModel?

    private var tokens: VoiceTokens {
        themeStore?.tokens(for: scheme) ?? .fallback(for: scheme)
    }

    init(
        session: AppSession, allWings: Bool = false, now: Date = Date(),
        openPost: @escaping (String) -> Void
    ) {
        self.init(session: session, model: TimelineViewModel(session: session), now: now, openPost: openPost)
        self.allWings = allWings
    }

    /// The pins' seam: a model the harness drives by hand — the
    /// `LibraryCatalogView` shape.
    init(
        session: AppSession, model: TimelineViewModel, now: Date = Date(),
        openPost: @escaping (String) -> Void
    ) {
        self.session = session
        self.now = now
        self.openPost = openPost
        _model = State(initialValue: model)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Picker("Timeline", selection: Binding(
                get: { model.lens },
                set: { new in Task { await model.setLens(new) } })
            ) {
                ForEach(TimelineViewModel.Lens.allCases) { lens in
                    Text(tokens.chromeLabel(lens.rawValue)).tag(lens)
                }
            }
            .pickerStyle(.segmented)
            .font(tokens.small)
            .padding(8)
            List {
                ForEach(model.items, id: \.postID) { item in
                    Button {
                        openPost(item.postID)
                    } label: {
                        row(item)
                    }
                    .buttonStyle(.plain)
                    // The rows on screen move the reach window (the Library's
                    // near window, `NearWindow`).
                    .onAppear { model.rowAppeared(item.postID) }
                    .onDisappear { model.rowDisappeared(item.postID) }
                }
                if !model.exhausted {
                    Button(tokens.chromeLabel("Load More")) {
                        Task { await model.loadMore() }
                    }
                    .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                }
            }
            .scrollContentBackground(.hidden)
            .background(tokens.surface)
            if let error = model.lastError {
                Text(error)
                    .font(tokens.small)
                    .alarmVoice()
                    .textSelection(.enabled)
                    .padding(4)
            }
        }
        .background(tokens.surface)
        // Every lens lists the wing she stands in, so a switch made in place
        // (the Library masthead's word) lists the new wing's (VX-1188) — or,
        // in the All Wings Library, the wings taking part, which the
        // cross-wing follow after an open does not start over and a wing
        // switched out of it (or back in) re-reads (VX-1041).
        .task(id: allWings
              ? AllWingsLibraryKey.reask(outOfAll: wings?.choices.outOfAll ?? [])
              : session.wing.currentID) {
            model.allWings = allWings
            await model.reload()
        }
        // VX-268: who reaches the rows — held over the near window,
        // re-aimed only when the window crosses a page.
        .task(id: model.reachIDs) { await model.holdReach(model.reachIDs) }
        // VX-831: the same window's Private marks.
        .task(id: model.reachIDs) { await model.holdPrivateMarks(model.reachIDs) }
    }

    /// **A timeline row, in the voice's own type**: the same monospace the
    /// List mode's rows wear in Terminal and the same serif they wear in
    /// Study — and the same WORDS: the stamps go through `TimeStampFace`, the
    /// one brain, never the RAW stored column (one note's time, one grammar —
    /// R3-2).
    @ViewBuilder private func row(_ item: Queries.TimelineItem) -> some View {
        let subject = model.lens.stampSubject
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            // VX-1041: in the All Wings Library the row LEADS with its wing's
            // dot, inline — the native list's row inset is not this view's to
            // hang it in (nothing on a one-wing row).
            if let wingID = item.wingID, let wings {
                WingRowDot(color: wings.color(of: wingID), wingName: wings.name(of: wingID))
            }
            Text(item.displayTitle)
                .font(tokens.body)
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
            // VX-268: the ONE shared icon (nothing when nobody reaches the
            // note) — its own button: the row's open never fires for it.
            MCPSharedIcon(reaches: model.reach[item.postID] ?? [], tokens: tokens)
            // VX-831: the Private mark (nothing when the note is not Private).
            PrivateMarkView(
                door: PrivateMarkFace.note(model.privateMarks[item.postID])
                    .map { PrivateMarkDoor(mark: $0, subjectID: item.postID, session: session) },
                tokens: tokens)
            // R3-2's rule, applied by hand because this row holds one hit
            // and not a catalog's: under the entry-date lens the trailing
            // stamp already SAYS the stated day, so the row never prints
            // one day twice.
            if subject != .dated,
               let day = TimeStampFace.stamp(.dated, day: item.entryDate, now: now) {
                Text(tokens.chromeLabel(day))
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(1)
                    // VX-351: the stated day hovers its whole fact too — the
                    // List row's beside-the-title day's rule.
                    .help(TimeStampFace.tooltip(.dated, day: item.entryDate) ?? day)
            }
            Spacer(minLength: 4)
            if let stamp = TimeStampFace.stamp(subject, iso: item.stamp, now: now) {
                Text(tokens.chromeLabel(stamp))
                    .font(tokens.small)
                    .foregroundStyle(tokens.faint)
                    .lineLimit(1)
                    .help(TimeStampFace.tooltip(subject, iso: item.stamp) ?? stamp)
            }
        }
        .contentShape(Rectangle())
    }
}
