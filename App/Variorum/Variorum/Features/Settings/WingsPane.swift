//
//  WingsPane.swift
//  Variorum (Mac)
//
//  **Settings ▸ Wings** (VX-1088; the design `notes/plans/vx-1036-organizing-inside-a-book.md`
//  §4d W-5′ and §4f, drawn as frame 7 of `notes/plans/vx-1036/mockup-3-round-2.html`;
//  the run's fills `notes/plans/vx-1086-execution-plan.md` §3, P-1086-A-10).
//  Top to bottom: the Starred choice; one card per wing in HER order — the
//  grip, the ⌘-number its place gives it (the first nine), the colour swatch,
//  the name, what it holds, the two switches, and on every wing but Home
//  Rename… · Move Everything… · Delete…; New Wing… below.
//
//  Every door is the switcher's own act with its own alert and confirm (one
//  set, `WingActAlerts`); the pane's own acts — a wing's place, its colour,
//  its switches, the Starred choice — are declared once in the capability
//  registry, and each runs its one operation through the wings' brain
//  (`WingChoiceActs.swift`). The pane renders from the brain's one tracked
//  read, so a change from another window or device redraws it. The
//  reorder's drag and its line are `WingsPaneDrag.swift`.
//
//  What each wing holds is the delete ask's own count (`Queries.wingContents`)
//  — a deliberately opened pane's read, once per wing when the pane appears
//  and again after a wing act, never held (its counts scale with the wing's
//  notes).
//

import SwiftUI
import VariorumCore

struct WingsPane: View {
    /// P-1: the doors the pane renders inline — the switcher's four acts on
    /// each card and below them, and the pane's own five.
    static let surfaceCapabilities: [CapabilityID] = [
        .newWing, .renameWing, .deleteWing, .moveWingContents,
        .reorderWing, .setWingColor, .setWingInAllWings, .setWingInAllStarred, .setStarredScope,
    ]
    /// The card's context menu: Move Up / Move Down, the reorder's keyboard
    /// road.
    static let contextMenuCapabilities: [CapabilityID] = [.reorderWing]

    let session: AppSession
    let wings: WingsModel
    let tokens: VoiceTokens

    @State private var acts = WingActAsks()
    @State private var contentsAsk: WingsModel.ContentsMoveAsk?
    /// What each wing holds, by id (read, never held).
    @State private var holds: [String: Queries.WingContents] = [:]
    @State private var drag = WingsPaneDragState()
    /// The cards' frames in the cards' own space, by wing — the line's input.
    @State private var frames: [String: CGRect] = [:]
    /// The brain's message as the pane found it — only what is said after the
    /// pane appeared shows on its foot line.
    @State private var spokenAtAppear: StatusCenter.Item?
    @State private var appeared = false
    @State private var explainerShown: String?

    /// The space between two cards (the line sits in its middle).
    static let cardSpacing: CGFloat = 10
    private static let space = "wingsPaneCards"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                starredChoice
                Text(WingsPaneCopy.intro)
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                cards
                Button(WingsPaneCopy.newWingLabel) { acts.askNew() }
                    .buttonStyle(CalmButtonStyle(tokens: tokens, compact: true))
                    .help(CapabilityRegistry.capability(.newWing).verb)
                    .accessibilityLabel(CapabilityRegistry.capability(.newWing).verb)
                messageLine
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .modifier(WingActAlerts(asks: $acts, contentsAsk: $contentsAsk, wings: wings))
        .task(id: holdsKey) { await readHolds() }
        #if DEBUG
        // The oracle's foot line: what the pane's line says now.
        .onChange(of: lineItem?.text, initial: true) { _, text in
            WingsPaneGeometry.messageLines[ObjectIdentifier(wings)] = text
        }
        #endif
        .onAppear {
            wings.status.receiptStyle = session.status.receiptStyle
            guard !appeared else { return }
            appeared = true
            spokenAtAppear = wings.status.spoken
        }
    }

    // MARK: - The Starred choice

    private var starredChoice: some View {
        VStack(alignment: .leading, spacing: 6) {
            Picker(SettingsCatalog.title("wingsStarred"), selection: Binding(
                get: { wings.choices.starredScope },
                set: { scope in Task { await wings.setStarredScope(scope) } })
            ) {
                ForEach(StarredScope.allCases, id: \.self) { scope in
                    Text(WingsPaneCopy.starredOption(scope)).tag(scope)
                }
            }
            .pickerStyle(.segmented)
            .font(tokens.small)
            .lineLimit(1)
            .fixedSize()
            .accessibilityHint(CapabilityRegistry.capability(.setStarredScope).verb)
            Text(WingsPaneCopy.starredLine)
                .font(tokens.small)
                .foregroundStyle(tokens.faint)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - The cards

    private var rows: [WingsModel.Row] { wings.rows }

    private var cards: some View {
        let ids = rows.map(\.id)
        return VStack(alignment: .leading, spacing: Self.cardSpacing) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                card(row, index: index, ids: ids)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: {
                        frames[row.id] = $0
                    }
            }
            endZone(ids)
        }
        .coordinateSpace(.named(Self.space))
        .overlay(alignment: .topLeading) { insertionLine(ids) }
        .animation(.snappy(duration: SidebarLayout.railTransition), value: ids)
    }

    private func card(_ row: WingsModel.Row, index: Int, ids: [String]) -> some View {
        CalmCard(tokens: tokens) {
            VStack(alignment: .leading, spacing: 8) {
                header(row, index: index)
                Text(holds[row.id].map(WingsPaneCopy.holds) ?? " ")
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, Self.subLineInset)
                switchRow(
                    SettingsCatalog.title("wingsAllSearch"),
                    isOn: Binding(
                        get: { wings.choices.takesPartInAll(row.id) },
                        set: { on in Task { await wings.setTakesPartInAll(row.id, on) } }),
                    act: .setWingInAllWings, explainer: row.id)
                switchRow(
                    SettingsCatalog.title("wingsAllStarred"),
                    isOn: Binding(
                        get: { wings.choices.showsInAllStarred(row.id) },
                        set: { on in Task { await wings.setShownInAllStarred(row.id, on) } }),
                    act: .setWingInAllStarred, explainer: nil)
            }
        }
        .overlay { halves(row.id, ids: ids) }
        .dropDestination(for: WingCardDragToken.self) { tokens, _ in
            drop(tokens, onto: .before(row.id), ids: ids)
        } isTargeted: { targeted in
            drag.targeted(.before(row.id), targeted)
        }
        .contextMenu { orderMenu(row.id) }
        .accessibilityElement(children: .contain)
        .accessibilityActions {
            if wings.canMove(row.id, up: true) {
                Button(WingsPaneCopy.moveUp) { Task { await wings.moveUp(row.id) } }
            }
            if wings.canMove(row.id, up: false) {
                Button(WingsPaneCopy.moveDown) { Task { await wings.moveDown(row.id) } }
            }
        }
    }

    /// Where the sub-line starts: under the name (grip, number, swatch).
    private static let subLineInset: CGFloat = 66

    private func header(_ row: WingsModel.Row, index: Int) -> some View {
        HStack(alignment: .center, spacing: 8) {
            HStack(spacing: 6) {
                Text("\u{283F}")
                    .font(tokens.body)
                    .foregroundStyle(tokens.faint)
                    .lineLimit(1)
                Text(WingsPaneCopy.chord(place: index) ?? "")
                    .font(tokens.small.monospacedDigit())
                    .foregroundStyle(tokens.faint)
                    .lineLimit(1)
                    .frame(width: 24, alignment: .leading)
            }
            .contentShape(Rectangle())
            .help(WingsPaneCopy.gripHelp)
            .draggable(token(row.id))
            .onDragSessionUpdated { drag.dragSessionUpdated($0.phase) }
            colourDoor(row)
            // The name is what yields to a narrow card — one line, cut with
            // "…", its whole text on hover — never the doors beside it.
            Text(row.name)
                .font(tokens.body.weight(.semibold))
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
                .truncationMode(.tail)
                .help(row.name)
                .modifier(WingsPanePartProbe(wings: wings, wingID: row.id, part: .name))
                .contentShape(Rectangle())
                .draggable(token(row.id))
                .onDragSessionUpdated { drag.dragSessionUpdated($0.phase) }
            Spacer(minLength: 8)
            if !row.id.isEmpty { doors(row) }
        }
    }

    /// The drag's payload, made when the drag begins: it arms the pane's drag.
    private func token(_ id: String) -> WingCardDragToken {
        drag.began(id)
        return WingCardDragToken(wingID: id, paneID: drag.paneID)
    }

    private func colourDoor(_ row: WingsModel.Row) -> some View {
        let chosen = wings.choices.chosenColor(of: row.id)
        let wears = wings.color(of: row.id)
        let fallback = WingColor.color(of: row.id, wings: wings.wings, choices: WingChoices())
        return ColorChoiceDoor(
            title: WingsPaneCopy.colourTitle(name: row.name),
            stored: chosen,
            noneInk: { TagColorInk.color(fallback, dark: $0) },
            noneHelp: WingsPaneCopy.noneHelp(default: fallback),
            help: WingsPaneCopy.colourHelp(name: row.name, chosen: chosen, wears: wears),
            accessibilityLabel: CapabilityRegistry.capability(.setWingColor).verb,
            accessibilityValue: WingsPaneCopy.colourValue(chosen: chosen, wears: wears),
            probeKey: "wing:" + row.id,
            onPick: { color in Task { await wings.setColor(row.id, color) } })
    }

    /// Rename… · Move Everything… · Delete… — the switcher's acts on this
    /// card's wing (never on Home: it is never renamed, deleted or emptied
    /// into another wing).
    private func doors(_ row: WingsModel.Row) -> some View {
        HStack(spacing: 6) {
            Button(WingsPaneCopy.renameLabel) { acts.askRename(row.id, name: row.name) }
                .accessibilityLabel(CapabilityRegistry.capability(.renameWing).verb)
                .modifier(WingsPanePartProbe(wings: wings, wingID: row.id, part: .rename))
            Menu(WingsPaneCopy.moveEverythingLabel) {
                ForEach(wings.destinations(from: row.id)) { destination in
                    Button(destination.name) {
                        Task { contentsAsk = await wings.contentsMoveAsk(from: row.id, to: destination.id) }
                    }
                }
            }
            .menuIndicator(.hidden)
            .lineLimit(1)
            .fixedSize()
            .accessibilityLabel(CapabilityRegistry.capability(.moveWingContents).verb)
            .modifier(WingsPanePartProbe(wings: wings, wingID: row.id, part: .moveEverything))
            Button(WingsPaneCopy.deleteLabel) {
                Task { if await wings.deleteAsk(row.id) { acts.askDelete(row.id) } }
            }
            .accessibilityLabel(CapabilityRegistry.capability(.deleteWing).verb)
            .modifier(WingsPanePartProbe(wings: wings, wingID: row.id, part: .delete))
        }
        .buttonStyle(CalmButtonStyle(tokens: tokens, compact: true))
        .lineLimit(1)
        // The three doors keep their words at their own widths, whatever the
        // name beside them (the header's name yields instead).
        .fixedSize(horizontal: true, vertical: false)
    }

    private func switchRow(
        _ title: String, isOn: Binding<Bool>, act: CapabilityID, explainer: String?
    ) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(tokens.small)
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
            if let explainer {
                Button {
                    explainerShown = explainer
                } label: {
                    Image(systemName: "info.circle")
                        .font(tokens.small)
                        .foregroundStyle(tokens.faint)
                }
                .buttonStyle(.plain)
                .help(WingsPaneCopy.allWingsExplainer)
                .accessibilityLabel(WingsPaneCopy.explainerLabel)
                .accessibilityHint(WingsPaneCopy.allWingsExplainer)
                .popover(isPresented: Binding(
                    get: { explainerShown == explainer }, set: { if !$0 { explainerShown = nil } })
                ) {
                    Text(WingsPaneCopy.allWingsExplainer)
                        .font(tokens.small)
                        .lineLimit(3)
                        .frame(width: 240, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(12)
                }
            }
            Spacer(minLength: 8)
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .accessibilityLabel(title)
                .accessibilityHint(CapabilityRegistry.capability(act).verb)
        }
        .padding(.leading, Self.subLineInset)
    }

    /// Move Up / Move Down — drawn only where they act (P-2).
    @ViewBuilder
    private func orderMenu(_ id: String) -> some View {
        if wings.canMove(id, up: true) {
            Button(WingsPaneCopy.moveUp) { Task { await wings.moveUp(id) } }
        }
        if wings.canMove(id, up: false) {
            Button(WingsPaneCopy.moveDown) { Task { await wings.moveDown(id) } }
        }
    }

    // MARK: - The drag's drops and its line

    /// A card's two halves, live only while this pane's drag is in flight
    /// (at rest every door on the card is exactly itself). They reach half a
    /// gap past the card on each side, so the column has no dead room.
    private func halves(_ id: String, ids: [String]) -> some View {
        VStack(spacing: 0) {
            half(.before(id), ids: ids)
            half(.after(id), ids: ids)
        }
        .padding(.vertical, -Self.cardSpacing / 2)
        .allowsHitTesting(drag.dragInFlight(among: ids))
        .accessibilityHidden(true)
    }

    private func half(_ target: WingsPaneDrop.Target, ids: [String]) -> some View {
        Color.clear
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .dropDestination(for: WingCardDragToken.self) { tokens, _ in
                drop(tokens, onto: target, ids: ids)
            } isTargeted: { targeted in
                drag.targeted(target, targeted)
            }
    }

    /// The end zone under the last card: the last slot.
    private func endZone(_ ids: [String]) -> some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: WingsPaneDrop.endZoneHeight)
            .contentShape(Rectangle())
            .padding(.top, -Self.cardSpacing)
            .dropDestination(for: WingCardDragToken.self) { tokens, _ in
                drop(tokens, onto: .end, ids: ids)
            } isTargeted: { targeted in
                drag.targeted(.end, targeted)
            }
            .accessibilityHidden(true)
    }

    /// The release: the placement it names, through the one operation.
    private func drop(_ tokens: [WingCardDragToken], onto target: WingsPaneDrop.Target, ids: [String]) -> Bool {
        guard let move = drag.placement(tokens, onto: target, rows: ids) else { return false }
        Task { await wings.place(move.wingID, move.placement) }
        return true
    }

    /// The 2-pt line in the ring token, drawn over the cards where the drop
    /// would land, taking no hits.
    private func insertionLine(_ ids: [String]) -> some View {
        let top = WingsPaneDrop.lineTop(
            drag.target, rows: ids, dragged: drag.dragging,
            frames: ids.compactMap { frames[$0] }, spacing: Self.cardSpacing)
        return ZStack(alignment: .topLeading) {
            if let top {
                Rectangle()
                    .fill(tokens.ring)
                    .frame(height: WingsPaneDrop.lineThickness)
                    .padding(.top, top)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: - What each wing holds

    /// The read's key: the SET of wings (never her order — a reorder changes
    /// what no wing holds, and each count scales with its wing's notes) and
    /// the wing acts landed.
    private var holdsKey: String {
        rows.map(\.id).sorted().joined(separator: ",") + "|\(wings.actGeneration)"
    }

    private func readHolds() async {
        let ids = rows.map(\.id)
        guard let read = try? await session.database.read({ db in
            try ids.reduce(into: [String: Queries.WingContents]()) { out, id in
                out[id] = try Queries.wingContents(db, wingID: id)
            }
        }) else { return }
        holds = read
        #if DEBUG
        WingsPaneGeometry.holdsReads[ObjectIdentifier(wings), default: 0] += 1
        #endif
    }

    // MARK: - The pane's message line

    /// What a door said since the pane appeared — the Settings window has no
    /// status bar, so this line is the one home of what the pane's brain says
    /// (it speaks into its own centre — `AppSettingsView.paneWings`): a
    /// refusal (a wing that still holds something) is said here and nowhere
    /// else.
    private var lineItem: StatusCenter.Item? {
        guard appeared, let item = wings.status.spoken, item != spokenAtAppear else { return nil }
        return item
    }

    @ViewBuilder private var messageLine: some View {
        if let item = lineItem {
            if item.kind == .refusal {
                Text(item.text)
                    .font(tokens.small)
                    .alarmVoice()
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(item.text)
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// A card's header part, measured for the DEBUG oracle (nothing in a
/// shipping build).
private struct WingsPanePartProbe: ViewModifier {
    let wings: WingsModel
    let wingID: String
    let part: WingsPaneGeometry.Part

    func body(content: Content) -> some View {
        #if DEBUG
        content.onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            WingsPaneGeometry.partWidths[ObjectIdentifier(wings), default: [:]][wingID, default: [:]][part] = width
        }
        #else
        content
        #endif
    }
}

/// **The pane's DEBUG oracle** — what it drew, keyed by the wings brain the
/// pane renders (a pin holds its own, so a concurrent suite's pane never
/// answers it): each card's name and three doors at their drawn widths, the
/// foot line's words, and how many times the pane read what the wings hold.
@MainActor
enum WingsPaneGeometry {
    nonisolated enum Part: Hashable { case name, rename, moveEverything, delete }

    #if DEBUG
    static var partWidths: [ObjectIdentifier: [String: [Part: CGFloat]]] = [:]
    static var messageLines: [ObjectIdentifier: String] = [:]
    static var holdsReads: [ObjectIdentifier: Int] = [:]
    #endif
}
