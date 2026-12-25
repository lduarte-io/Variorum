//
//  BookcaseStrip.swift
//  Variorum (Mac)
//
//  13i-d U1 — **THE SHELF STRIP** (the sitting record §7, §21, §23, §24;
//  mockup v5's State A — its SHAPE and idiom, the app's own tokens, never its
//  rounded edges, §22).
//
//  ONE line under the masthead, nothing above it (§23: *"the shelf options
//  themselves can't have anything above them — they're a STRONG
//  subheading"*):
//
//      All · Welcome · The Work · ☾ Night …  ⋯  + shelf      № · order ▾ · details
//
//  - The names are a MODE ROW (§21): muted words, the active one in ink and
//    weight — no underline, no pills, no fills. Counts are whispered on
//    hover. The line never wraps; past the room it has it scrolls
//    horizontally under a trailing edge fade, and a pinned ⋯ opens the
//    type-to-filter shelf panel (§24).
//  - Every name is a DROP TARGET: a book re-shelves onto it, which outlines
//    it; a dragged name lands right before it, which lights the line in that
//    gap (`BookcaseDropLight`). The strip draws nothing else over its names.
//  - Right-click a name: Rename · Set Glyph · Make Default · Move to Start ·
//    Move to End · Delete (§7, §24) — `ShelfMenu`, ONE builder the strip, the
//    ⋯ panel and All's section headers all render.
//  - The utility run (§23): № (the census, collapsed by default to just the
//    mark) · order ▾ (§24) · details (§21/§23). Clear air before it (her
//    build note, spaced by the app's own measure).
//

import AppKit
import SwiftUI
import UniformTypeIdentifiers
import VariorumCore

// MARK: - Dragging books and shelves (one in-app payload)

/// What a Bookcase drag carries: a BOOK (re-shelve / place by hand) or a
/// SHELF (reorder the strip).
nonisolated enum BookcaseDrag: Equatable, Sendable {
    case book(String)
    case shelf(String)
}

/// **The transport** — its own transfer type, the `OpenNoteDragToken`
/// precedent exactly (SwiftUI's `Transferable` road, the one every drag in
/// the app rides): deliberately not a plain String, so a dragged book is
/// never typed into an editor as words, and never imported as a note's text
/// by the sidebar's file/text drop.
///
/// *(The walk's finding, recorded so it is not re-met: a first build carried
/// the payload on a hand-registered `NSItemProvider` + `onDrop(of:)`; the drag
/// session STARTED — the row's image followed the pointer — but no target
/// ever lit, so nothing landed. Moving to `Transferable` did NOT cure it: the
/// cause was this token's content type never being DECLARED (17y B2, F-B2-1).
/// Every in-app drag type is now exported in `App/Variorum/VariorumInfo.plist`
/// (`UTExportedTypeDeclarations`), pinned by `DragTypeDeclarationTests` — a
/// new token's type must join that list or its drops never land.)*
nonisolated struct BookcaseDragToken: Codable, Transferable, Sendable {
    let kind: String
    let id: String

    init(_ drag: BookcaseDrag) {
        switch drag {
        case .book(let id): (kind, self.id) = ("book", id)
        case .shelf(let id): (kind, self.id) = ("shelf", id)
        }
    }

    var drag: BookcaseDrag? {
        switch kind {
        case "book": .book(id)
        case "shelf": .shelf(id)
        default: nil
        }
    }

    static let contentType = UTType(exportedAs: "io.lduarte.variorum.bookcase-item")

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: contentType)
    }
}

extension Notification.Name {
    /// A book or a shelf's name is being dragged in some window
    /// (`userInfo["drag"]`, a `BookcaseDragToken`), said again and again while
    /// it is: each window's board has its own model, and a drag lifted from one
    /// may be dropped on another.
    static let variorumBookcaseDragBegan = Notification.Name("variorumBookcaseDragBegan")
}

extension ShelfViewModel {
    /// TK(macOS 27.0; pin: none)
    /// The drag session of a book's row or a shelf's name moved on: as it
    /// begins, and all through the hold, it says what is in flight. Its end says
    /// nothing: it can come after another drag has begun.
    func dragSessionUpdated(_ phase: DragSession.Phase, of drag: BookcaseDrag) {
        switch phase {
        case .initial, .active: _ = beginDrag(drag)
        default: break
        }
    }
}

extension View {
    /// A book's row and a shelf's name say through their drag's session what is
    /// dragged. The closure that makes the payload says it too, but it may not
    /// run at a repeated drag (`NoteDragToken`).
    func saysBookcaseDrag(_ drag: BookcaseDrag, to model: ShelfViewModel) -> some View {
        onDragSessionUpdated { session in model.dragSessionUpdated(session.phase, of: drag) }
    }

    /// A shelf name's drop target (the strip's chips and the starred word, the
    /// ⋯ panel's rows): it decodes the token and reports its hover. What stands
    /// on the board takes the same token through `OnBoardDrop`.
    func bookcaseDropSite(
        onHover: @escaping (Bool) -> Void, onDrop: @escaping @MainActor (BookcaseDrag) -> Bool
    ) -> some View {
        dropDestination(for: BookcaseDragToken.self) { tokens, _ in
            guard let drag = tokens.first?.drag else { return false }
            return onDrop(drag)
        } isTargeted: { onHover($0) }
    }
}

// MARK: - The shelf menu (one builder, three renderers)

/// What a shelf menu can ask its host to present (the alerts and the glyph
/// sheet live in `ShelfView`, which owns the presentation state).
struct ShelfMenuActions {
    let rename: (Shelf) -> Void
    let setGlyph: (Shelf) -> Void
    let delete: (Shelf) -> Void
}

struct ShelfMenu: View {
    let shelf: Shelf
    let model: ShelfViewModel
    let actions: ShelfMenuActions

    var body: some View {
        Button(CapabilityRegistry.capability(.renameShelf).verb) { actions.rename(shelf) }
        Button(CapabilityRegistry.capability(.setShelfGlyph).verb) { actions.setGlyph(shelf) }
        if model.defaultShelfID == shelf.id {
            // The same act's other direction — the default is a toggle.
            Button(BookcaseCopy.openOnAllVerb) { model.makeDefault(nil) }
        } else {
            Button(CapabilityRegistry.capability(.makeDefaultShelf).verb) { model.makeDefault(shelf.id) }
        }
        // P-2: a door that cannot act is not rendered — the first shelf has
        // no "start" to move to, the last no "end".
        if model.shelves.first?.id != shelf.id {
            Button(CapabilityRegistry.capability(.moveShelfToStart).verb) {
                Task { await model.moveShelf(shelf.id, to: .start) }
            }
        }
        if model.shelves.last?.id != shelf.id {
            Button(CapabilityRegistry.capability(.moveShelfToEnd).verb) {
                Task { await model.moveShelf(shelf.id, to: .end) }
            }
        }
        Divider()
        Button(CapabilityRegistry.capability(.deleteShelf).verb, role: .destructive) {
            actions.delete(shelf)
        }
    }
}

// MARK: - The strip

struct BookcaseStrip: View {
    /// P-1's walk: the acts the shelf menu renders (strip names, the ⋯
    /// panel's rows and All's section headers — one builder, `ShelfMenu`).
    static let contextMenuCapabilities: [CapabilityID] = [
        .renameShelf, .setShelfGlyph, .makeDefaultShelf,
        .moveShelfToStart, .moveShelfToEnd, .deleteShelf,
    ]
    /// The one inline door: the "+ shelf" word.
    static let surfaceCapabilities: [CapabilityID] = [.newShelf]

    let model: ShelfViewModel
    let tokens: VoiceTokens
    let menuActions: ShelfMenuActions
    let onNewShelf: () -> Void

    @State private var contentWidth: CGFloat = 0
    @State private var visibleWidth: CGFloat = 0
    @State private var dropLight: BookcaseDropLight?
    @State private var panelShown = false
    @State private var orderHovering = false

    private var overflowed: Bool { contentWidth > visibleWidth + 0.5 }

    var body: some View {
        // CENTER, not baseline: a ScrollView publishes no text baseline, so a
        // baseline row set the names above the rest of the line (the walk).
        HStack(alignment: .center, spacing: 14) {
            names
            if overflowed {
                // 17y B-WALK W-3: opening the ⋯ panel dismisses the № float.
                Button("\u{22EF}") {
                    panelShown.toggle()
                    model.mastheadDoorOpened()
                }
                    .buttonStyle(.plain)
                    .font(tokens.navigation)
                    .foregroundStyle(tokens.muted)
                    .help("Every shelf — type to find one")
                    .popover(isPresented: $panelShown, arrowEdge: .bottom) {
                        ShelfOverflowPanel(
                            model: model, tokens: tokens, menuActions: menuActions,
                            close: { panelShown = false })
                    }
            }
            Button { onNewShelf() } label: {
                Text(tokens.chromeLabel("+ shelf"))
                    .font(tokens.navigation)
                    .foregroundStyle(tokens.faint)
                    .lineLimit(1)
                    .fixedSize()
                    // VR-119: the reference's "+ shelf" rests on a chip too.
                    .padding(Self.chipInsets)
                    .background(
                        Self.chipFill(active: false, tokens: tokens),
                        in: RoundedRectangle(cornerRadius: QuietFill.corner))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Make a new shelf at the end of the strip")
            // Clear air between the shelf names and the utility run (her
            // build note, §24) — the app's own measure, never a pixel copy.
            Spacer(minLength: 36)
            utilityRun
        }
        .padding(.horizontal, 28)
        // The names carry the rest of the strip's own 10 above and 8 below
        // (`lightRoom`): a name's light stands in it, inside their scroll view.
        .padding(.top, 10 - Self.lightRoom)
        .padding(.bottom, 8 - Self.lightRoom)
    }

    /// The room a chip's light takes above and below the line of names, beyond
    /// the one point of air the line keeps for itself.
    private static let lightRoom = BookcaseDropLightMetrics.aboveChip - 1

    // MARK: The names (one line; scrolls; fades at the trailing edge)

    private var names: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .firstTextBaseline, spacing: Self.chipSpacing) {
                word(
                    "All", active: model.effectiveScope == .all,
                    help: "Every shelf, stacked in strip order — unshelved books on top"
                ) { model.scope = .all }
                starredWord
                ForEach(model.shelves, id: \.id) { shelf in
                    shelfName(shelf)
                }
            }
            // VR-119: the chips carry their own room. The line keeps air
            // around them so that a chip's drop light is never clipped.
            .padding(.vertical, BookcaseDropLightMetrics.aboveChip)
            .padding(.horizontal, BookcaseDropLightMetrics.besideChip)
            .lineLimit(1)  // 19g: the strip is one line by contract (P-8)
            .fixedSize()
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { contentWidth = $0 }
        }
        .frame(maxWidth: contentWidth > 0 ? contentWidth : nil, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { visibleWidth = $0 }
        .mask {
            // The trailing edge FADE, only while the line overflows (§24).
            if overflowed {
                LinearGradient(
                    stops: [.init(color: .black, location: 0),
                            .init(color: .black, location: max(0, 1 - 28 / max(visibleWidth, 1))),
                            .init(color: .clear, location: 1)],
                    startPoint: .leading, endPoint: .trailing)
            } else {
                Rectangle()
            }
        }
        // The air beside the first and the last chip is the light's, not the
        // strip's: the chips stand as they would with one point of it.
        .padding(.horizontal, 1 - BookcaseDropLightMetrics.besideChip)
        .layoutPriority(-1)
    }

    private func shelfName(_ shelf: Shelf) -> some View {
        let count = model.shelfCounts[shelf.id] ?? 0
        let isDefault = model.defaultShelfID == shelf.id
        return word(
            ShelfFace.label(shelf), active: model.effectiveScope == .shelf(shelf.id),
            help: "\(count) \(count == 1 ? "book" : "books")" + (isDefault ? " · opens here" : "")
        ) { model.scope = .shelf(shelf.id) }
        // Lit only where the drop would act (`shelfNameDropLights`).
        .overlay { ChipDropLight(light: dropLight, key: shelf.id, tokens: tokens) }
        .draggable(model.beginDrag(.shelf(shelf.id)))
        .saysBookcaseDrag(.shelf(shelf.id), to: model)
        // 17y B-WALK W-3: a name's right-click menu dismisses the № float
        // (its plain click solos the shelf and leaves the float alone).
        .reportsPress(secondaryOnly: true) { model.mastheadDoorOpened() }
        .bookcaseDropSite(
            onHover: { hovering in
                dropLight = .after(
                    dropLight, over: shelf.id, hovering: hovering,
                    lights: model.shelfNameDropLights(shelfID: shelf.id), shelfInFlight: model.shelfInFlight)
            }
        ) { payload in
            model.drop(payload, onShelfName: shelf.id)
        }
        .contextMenu { ShelfMenu(shelf: shelf, model: model, actions: menuActions) }
    }

    /// **THE STARRED SHELF's word** (17y item (s), R-17y-9 + both addenda):
    /// beside All at the strip's head, ALWAYS shown, the bare lowercase word
    /// — no count, no sentence, no badge inline (her second addendum; the
    /// empty one-liner lives in the solo'd board). It solos like a shelf;
    /// a BOOK dropped on it is STARRED (`ShelfViewModel.starBook` — the
    /// union star's one road — no count refuses since VX-643); a dragged
    /// SHELF name does nothing here (the starred shelf is
    /// virtual — it has no strip position to take). No right-click menu: it
    /// cannot be renamed, re-glyphed, moved or deleted (structurally).
    /// PROVISIONALs P-17y-B3-s1/s2 (place · shown always · the word).
    private var starredWord: some View {
        word(
            BookcaseCopy.starredShelfName, active: model.effectiveScope == .starred,
            help: BookcaseCopy.starredShelfHelp
        ) { model.scope = .starred }
        .overlay { ChipDropLight(light: dropLight, key: BookcaseBoard.starredSectionID, tokens: tokens) }
        // It lights only for a book its drop would star: an already-starred
        // book or a shelf name releases into nothing, so it is offered nothing.
        .bookcaseDropSite(
            onHover: { hovering in
                dropLight = .after(
                    dropLight, over: BookcaseBoard.starredSectionID, hovering: hovering,
                    lights: model.starredDropLights(), shelfInFlight: false)
            }
        ) { payload in
            guard case .book(let readingID) = payload else { return false }
            Task { await model.starBook(readingID) }
            return true
        }
    }

    /// One strip word. **librarywalkpolish VR-119 (R-LWP-2, her Option 2):**
    /// every name sits on a quiet near-square light-wash CHIP, the solo'd one
    /// FILLED with the subtle accent tone and set in weight — her words,
    /// "very subtle and square - not ugly standard web ui pills, some
    /// restrained, tasteful, light wash squares... I like the subtle tone
    /// indicator too" (the committed reference, Part 2 / OPTION 2: every
    /// chip's word in ink, the solo'd one bold on the fill — PROVISIONAL
    /// against the old muted-inactive words, #188).
    private func word(
        _ text: String, active: Bool, help: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(tokens.chromeLabel(text))
                .font(tokens.navigation)
                .fontWeight(active ? .semibold : .regular)
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
                .fixedSize()
                .padding(Self.chipInsets)
                .background(
                    Self.chipFill(active: active, tokens: tokens),
                    in: RoundedRectangle(cornerRadius: QuietFill.corner))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
    }

    /// The chip's fill (VR-119): the masthead's one quiet language — resting
    /// wash, or the chosen tone (`QuietFill`, the popovers' selected row too).
    static func chipFill(active: Bool, tokens: VoiceTokens) -> Color {
        active ? QuietFill.chosen(tokens) : QuietFill.rest(tokens)
    }

    /// The chip's room around its word (the reference's 3 × 10 at 13.5 px,
    /// nearer square).
    static let chipInsets = EdgeInsets(top: 3, leading: 9, bottom: 3, trailing: 9)
    /// The air between two chips (the reference's 4 px, a touch more).
    static let chipSpacing: CGFloat = 6

    // MARK: The utility run — № · order ▾ · details

    private var utilityRun: some View {
        HStack(alignment: .center, spacing: 10) {
            // librarywalkpolish VR-115: № and order ▾ open the ONE masthead
            // popover idiom (`MastheadPopover`, seated by the board under the
            // control's published anchor); opening either closes the other.
            Button("\u{2116}") { model.toggleCensus() }
                .buttonStyle(.plain)
                .font(tokens.small)
                // A solo in force is never invisible: the mark wears ink and
                // weight while the board is filtered.
                .fontWeight(model.solo != nil ? .semibold : .regular)
                .foregroundStyle(model.solo != nil || model.censusOpen ? tokens.ink : tokens.muted)
                .lineLimit(1)
                .fixedSize()
                .help(censusHelp)
                .mastheadDropperAnchor(.census)
            StatusDot(tokens: tokens)
            orderDoor
            StatusDot(tokens: tokens)
            Button(tokens.chromeLabel("details")) { model.detailsShown.toggle() }
                .buttonStyle(.plain)
                .font(tokens.small)
                .foregroundStyle(model.detailsShown ? tokens.muted : tokens.faint)
                .lineLimit(1)
                .fixedSize()
                .help(model.detailsShown
                    ? "Hide the counts, words and status at each row's end"
                    : "Show the counts, words and status at each row's end")
        }
        .lineLimit(1)  // 19g: a one-line counts row (P-8)
        .fixedSize()
    }

    /// **order ▾** — the app's own door (VR-115: the native menu "looks out
    /// of place in the app"), worded and inked as the quiet chrome menu it
    /// replaces; it names the order the board DRAWS (a stored "my order"
    /// reads A–Z while hand placing steps back — VR-118).
    private var orderDoor: some View {
        Button { model.toggleOrder() } label: {
            Text(tokens.chromeLabel("order \u{00B7} \(model.effectiveOrderMode.label)") + " \u{25BE}")
                .font(tokens.small)
                .foregroundStyle(model.orderOpen ? tokens.ink : tokens.muted)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(
                    orderHovering || model.orderOpen ? tokens.wash : Color.clear,
                    in: RoundedRectangle(cornerRadius: 4))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { orderHovering = $0 }
        .help("How the books are ordered on every shelf \u{2014} A\u{2013}Z or last edited")
        .mastheadDropperAnchor(.order)
    }

    /// Hover reveals the counts while the № is collapsed (§19(c)'s "hover to
    /// reveal while collapsed", carried onto the № by §23).
    private var censusHelp: String {
        let census = model.census
        let line = BookcaseSolo.allCases
            .map { $0.label(count: census[$0] ?? 0) }
            .joined(separator: " · ")
        if let solo = model.solo {
            return "Showing only: \(solo.label(count: census[solo] ?? 0)) — \(line)"
        }
        return line
    }
}

// MARK: - The № census panel (§23)

/// Every count, each row a SOLO filter — click to solo, again to clear. A
/// zero row is faint and inert (P-2: it could only empty the board).
/// **VR-115 (R-LWP-1 amended):** the rows are the ONE masthead popover's —
/// the active solo's row washed, no "solo"/"clear" column ("solo is fairly
/// meaningless - highlighting the selected row would be better"); the
/// washed row's click CLEARS it (PROVISIONAL, #188).
struct BookcaseCensusPanel: View {
    let model: ShelfViewModel
    let tokens: VoiceTokens

    /// The rows, as data (pinned).
    static func rows(_ model: ShelfViewModel) -> [MastheadPopoverRow] {
        let census = model.census
        return BookcaseSolo.allCases.map { solo in
            let count = census[solo] ?? 0
            let active = model.solo == solo
            return MastheadPopoverRow(
                id: solo.rawValue, title: solo.label(count: count),
                selected: active, enabled: count > 0 || active
            ) { model.toggleSolo(solo) }
        }
    }

    var body: some View {
        MastheadPopover(tokens: tokens, rows: Self.rows(model))
    }
}

/// **The order popover** (VR-115): the orders this release offers (a–z ·
/// last edited — my order steps back, VR-118), the one the board draws
/// washed; a pick closes it.
struct BookcaseOrderPanel: View {
    let model: ShelfViewModel
    let tokens: VoiceTokens

    static func rows(_ model: ShelfViewModel) -> [MastheadPopoverRow] {
        model.offeredOrderModes.map { mode in
            MastheadPopoverRow(
                id: mode.rawValue, title: mode.label,
                selected: model.effectiveOrderMode == mode
            ) {
                model.pickOrder(mode)
                if mode == .lastEdited { Task { await model.refreshAggregates() } }
            }
        }
    }

    var body: some View {
        MastheadPopover(tokens: tokens, rows: Self.rows(model))
    }
}

// MARK: - The ⋯ shelf panel (type-to-filter, §7/§24)

struct ShelfOverflowPanel: View {
    let model: ShelfViewModel
    let tokens: VoiceTokens
    let menuActions: ShelfMenuActions
    let close: () -> Void

    @State private var filter = ""
    @State private var dropLight: BookcaseDropLight?
    @FocusState private var focused: Bool

    private var matches: [Shelf] {
        let query = filter.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return model.shelves }
        return model.shelves.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField("Find a shelf", text: $filter)
                .textFieldStyle(.plain)
                .font(tokens.small)
                .focused($focused)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .onSubmit {
                    if let first = matches.first {
                        model.scope = .shelf(first.id)
                        close()
                    }
                }
            Divider().overlay(tokens.line)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(matches, id: \.id) { shelf in
                        row(shelf)
                    }
                    if matches.isEmpty {
                        Text(tokens.chromeLabel("No shelf matches."))
                            .font(tokens.small)
                            .foregroundStyle(tokens.faint)
                            .padding(10)
                    }
                }
            }
            .frame(maxHeight: 280)
            // Hug a short list; scroll a long one (the Starred section's
            // shape, `SidebarView`).
            .fixedSize(horizontal: false, vertical: matches.count <= 9)
        }
        .padding(.vertical, 6)
        .frame(width: 240)
        .background(tokens.room)
        .onAppear { focused = true }
    }

    private func row(_ shelf: Shelf) -> some View {
        let active = model.effectiveScope == .shelf(shelf.id)
        let count = model.shelfCounts[shelf.id] ?? 0
        return Button {
            model.scope = .shelf(shelf.id)
            close()
        } label: {
            HStack(alignment: .firstTextBaseline) {
                Text(tokens.chromeLabel(ShelfFace.label(shelf)))
                    .fontWeight(active ? .semibold : .regular)
                    .foregroundStyle(active ? tokens.ink : tokens.muted)
                    .lineLimit(1)
                Spacer(minLength: 12)
                Text("\(count)")
                    .foregroundStyle(tokens.faint)
            }
            .font(tokens.navigation)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay { ShelfRowDropLight(light: dropLight, key: shelf.id, tokens: tokens) }
        // Reorder by dragging the panel's rows (§7, ruled) — and a book
        // dropped here re-shelves, exactly as on a strip name, lit by the
        // strip's own rule.
        .draggable(model.beginDrag(.shelf(shelf.id)))
        .saysBookcaseDrag(.shelf(shelf.id), to: model)
        .bookcaseDropSite(
            onHover: { hovering in
                dropLight = .after(
                    dropLight, over: shelf.id, hovering: hovering,
                    lights: model.shelfNameDropLights(shelfID: shelf.id), shelfInFlight: model.shelfInFlight)
            }
        ) { payload in
            model.drop(payload, onShelfName: shelf.id)
        }
        .contextMenu { ShelfMenu(shelf: shelf, model: model, actions: menuActions) }
    }
}

// MARK: - A shelf's face (glyph + name)

nonisolated enum ShelfFace {
    /// "☾ Night" — the glyph inherits the text's ink (§7: monochrome); the
    /// name is hers, set as she typed it.
    static func label(_ shelf: Shelf) -> String {
        if let glyph = shelf.glyph, !glyph.isEmpty { return glyph + "\u{2009}" + shelf.name }
        return shelf.name
    }
}
