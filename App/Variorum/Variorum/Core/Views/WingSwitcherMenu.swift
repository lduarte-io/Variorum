//
//  WingSwitcherMenu.swift
//  Variorum — Core/Views (since 13n-c U4: the Bookcase AND the Library
//  mastheads render it — a view two features consume lives in the shared
//  home, CLAUDE.md)
//
//  13i-d U5 — THE WING SWITCHER (the sitting record §21: Direction C, "the
//  right shape for the WING switcher" — her sketch, 2026-08-25: "what library
//  you're in … right above the shelf, with a drop down selector"). The
//  masthead reads "Bookcase · Home ▾"; the menu lists the wings in her order
//  (`WingOrder` — Home first until she places it) — the current one CHECKED (an inline picker: the
//  native checkmark, U3's W-1 lesson), then New Wing…, and for an additional
//  wing Rename Wing… / Delete Wing… (Home is virtual — never renamed, never
//  deleted, R-13ia-2). Drawn ALWAYS so New Wing… has a home (PROVISIONAL
//  P-13id-U5-6 — the alternative hides the switcher until a second wing
//  exists and moves New Wing… to the menu bar).
//
//  13n-c U4 — FAST TO CLICK (her VX-157: "type to filter; click-without-typing
//  CYCLES; fast to click — fast navigation is important"; VX-157: "the
//  masthead switcher clicked without typing also cycles"; round 5: "the wing
//  switcher must be reachable from the LIBRARY pane"):
//  · with TWO OR MORE wings the masthead's wing WORD is a button that CYCLES
//    to the next wing (wrapping) and says so ("Now in …"); the ▾ beside it is
//    the menu — the list and every wing act (New / Rename / Move Everything /
//    Delete), so nothing that was reachable stopped being reachable;
//  · with ONE wing there is nothing to cycle to, so the word is no cycle door
//    (P-2) — the whole "· Home ▾" opens the menu, exactly as before;
//  · ⌘L is the typed road (`WingSwitcherSheet`); the cycling word's hover
//    names it (a greyed "Switch Wing… ⌘L" row in the menu read as a dead
//    door, so the menu carries none);
//  · the menu carries ONE quiet line: Snippets is the one room every wing
//    shares (round 5 — the wing-isolation UI says so);
//  · a waiting WING ask shows its pending glyph beside the word (every wing's
//    — the word is the door to them all) and on that wing's row in the list.
//
//  §22's caution binds: the SHAPE is the mockup's, the type, ink and spacing
//  are the voice's own.
//

import SwiftUI
import VariorumCore

struct WingSwitcherMenu: View {
    let tokens: VoiceTokens
    let wings: WingsModel
    /// **VX-870 — which masthead draws the menu** (the cycle's one
    /// host-dependent fact; composition, never a broadcast): the Bookcase by
    /// default, the Library where `LibraryCatalogView` says so.
    var host: Host = .bookcase

    enum Host: Equatable, Sendable { case bookcase, library }

    /// What the ▾ list's picker picks: a wing, or the All Wings Library (no
    /// wing — P-1086-A-5).
    enum Pick: Hashable { case wing(String), allWings }

    /// **The cycling word's press, by host** (VX-870, the VX-914 run's batch 4
    /// — her word: *"it would be nice if clicking it in library didn't move you
    /// either"*). The Library's cycle switches the wing IN PLACE
    /// (`WingsModel.cycleInPlace` — said, never landed: she stays in the
    /// Library and it re-scopes under her); the Bookcase's keeps VX-833's road
    /// (`cycle` — it lands on the wing's Bookcase, where she already stands).
    /// The ▾ list beside it lands from BOTH mastheads, as ⌘L and ⌘1–⌘9 do.
    static func cycle(_ wings: WingsModel, from host: Host) {
        switch host {
        case .bookcase: wings.cycle()
        case .library: wings.cycleInPlace()
        }
    }

    /// P-1: the switcher's acts (the in-menu PICK stays a view choice —
    /// undeclared, the Library `sort ▾` precedent — while the word's cycling
    /// click is `.switchWing`'s `.surface` door, 13n-c U4), and the wing asks'
    /// pending glyph.
    static let surfaceCapabilities: [CapabilityID] = [
        .newWing, .renameWing, .deleteWing,
        // 13i-d U5b — her R-13id-4 backdoor (R-13id-6 item 9): additional
        // wings only, so the daily Journal's Home is never its source.
        .moveWingContents,
        // 13n-c U4: the word's cycling click (VX-157).
        .switchWing,
        // VX-1041: the ▾ list's last entry, the All Wings Library.
        .showAllWings,
    ] + MCPAskGlyph.surfaceCapabilities

    /// **A menu row's ONE mark** (VX-268 — pure, pinned): the pending glyph
    /// while an ask waits on the wing, else the shared icon while an approved
    /// client reaches it, else none. A menu row carries one image, and a
    /// waiting ask is the one that wants her (P-VX281-U2-1).
    static func rowMark(asking: Bool, shared: Bool) -> String? {
        if asking { return MCPSharedIcon.pendingSymbol }
        return shared ? MCPSharedIcon.symbol : nil
    }

    /// 13i-d U5b — which of the CURRENT wing's acts the menu draws (DATA,
    /// P-1/P-2, pinned): none on Home — virtual, never renamed or deleted,
    /// and never the bulk move's source (it holds the daily Journal, R-13id-6
    /// item 7) — and all three on an additional wing.
    static func currentWingActs(_ currentID: String) -> [CapabilityID] {
        currentID.isEmpty ? [] : [.renameWing, .moveWingContents, .deleteWing]
    }

    @Environment(\.mcpAskBoard) private var asks
    /// VX-1041: the window's All Wings Library door (nil in harness mounts —
    /// no entry is drawn).
    @Environment(\.allWingsDoor) private var allWingsDoor
    /// VX-934: the window's road — only for her AI-pair switch (a menu row's
    /// shared image is the shared icon's, so it follows the one rule).
    @Environment(\.mcpShareRoad) private var road
    /// The wing acts' asks (`WingActAlerts` — the one set of alerts the menu
    /// and Settings ▸ Wings both present).
    @State private var acts = WingActAsks()
    /// 13i-d U5b — the bulk move's confirm (its item IS the act's preview).
    @State private var contentsAsk: WingsModel.ContentsMoveAsk?

    /// **The Library host reads "All wings"** while its window's Library shows
    /// the All Wings Library (P-1086-A-6); the Bookcase's word is always the
    /// wing she stands in.
    private var readsAllWings: Bool {
        host == .library && allWingsDoor?.isShowing == true
    }

    var body: some View {
        let current = wings.currentID
        let name = wings.currentName
        let word = readsAllWings ? WingCopy.allWings : name
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            if let next = wings.nextWing {
                // TWO OR MORE wings: the word CYCLES, the ▾ is the menu.
                Text("\u{00B7}")
                    .font(tokens.heading)
                    .foregroundStyle(tokens.faint)
                Button {
                    Self.cycle(wings, from: host)
                } label: {
                    Text(tokens.chromeLabel(word))
                        .font(tokens.heading)
                        .foregroundStyle(tokens.ink)
                        .lineLimit(1)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // While it reads "All wings" the press returns the Library to
                // the wing she stands in (`WingsModel.cycleInPlace`'s first
                // answer — the window's composition).
                .help(readsAllWings
                      ? WingCopy.allWingsWordHelp(standing: name) : WingCopy.cycleHelp(next: next.name))
                .accessibilityHint(readsAllWings
                      ? WingCopy.allWingsWordHelp(standing: name) : WingCopy.cycleHelp(next: next.name))
                MCPAskGlyph(.anyWing, tokens: tokens)
                menu(current: current, name: name) {
                    Text("\u{25BE}")
                        .font(tokens.small)
                        .foregroundStyle(tokens.accent)
                        // A real target to hit, not a 7 pt glyph (her "fast
                        // to click").
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .contentShape(Rectangle())
                }
                .help(WingCopy.menuDoorHelp)
            } else {
                // ONE wing: nothing to cycle to — the whole label is the menu.
                menu(current: current, name: name) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\u{00B7}")
                            .foregroundStyle(tokens.faint)
                        Text(tokens.chromeLabel(name))
                            .foregroundStyle(tokens.ink)
                        Text("\u{25BE}")
                            .font(tokens.small)
                            .foregroundStyle(tokens.accent)
                    }
                    .font(tokens.heading)
                    .lineLimit(1)
                }
                .help("Which library you're in \u{2014} each wing is a separate library")
                MCPAskGlyph(.anyWing, tokens: tokens)
            }
        }
        // P-8: a `fixedSize` chrome label states its line policy.
        .lineLimit(1)
        .fixedSize()
        .modifier(WingActAlerts(asks: $acts, contentsAsk: $contentsAsk, wings: wings))
    }

    /// The menu — the list and every wing act — behind whichever label the
    /// masthead draws.
    private func menu<MenuLabel: View>(
        current: String, name: String, @ViewBuilder label: () -> MenuLabel
    ) -> some View {
        Menu {
            // VX-833: the list's pick is a DELIBERATE switch — it lands in the
            // wing's Bookcase (the one road, `WingsModel.goTo`), still silent
            // (13i-d: she reads the name she picked). VX-1041: "All wings",
            // last, is no wing — it shows the All Wings Library and moves her
            // nowhere (the window's door), checked on the Library host while
            // its Library shows it.
            Picker(selection: Binding(
                get: { readsAllWings ? Pick.allWings : Pick.wing(wings.currentID) },
                set: { pick in
                    switch pick {
                    case .wing(let id): wings.goTo(id, saying: false)
                    case .allWings: allWingsDoor?.show()
                    }
                })
            ) {
                ForEach(wings.rows) { row in
                    // 13n-c U4: a wing an ask waits on wears its pending glyph
                    // here too (the glyph's press road is the masthead word's,
                    // ⌘L's row and Settings ▸ MCP ▸ Waiting — a menu row's
                    // press switches the wing, as it always has). VX-268: a
                    // wing an approved client reaches wears the shared icon
                    // the same way — a MARK only (a menu row hosts no
                    // popover; ⌘L's row is the icon's door). One image per
                    // row: a waiting ask outranks it (P-VX281-U2-1). VX-934:
                    // the image is the shared icon's, so it draws only while
                    // her AI-pair switch is on (`MCPAIMarksSwitch` — the
                    // faces' one rule); the pending glyph is no part of the pair.
                    // VX-1088: the row's one image LEADS with the wing's colour
                    // dot — the legend for the colours the wings wear
                    // elsewhere (P-1086-A-4) — and carries the mark after it.
                    let mark = Self.rowMark(
                        asking: !asks.asks(.wing(row.id)).isEmpty,
                        shared: MCPAIMarksSwitch.drawn(aiMarksOn: road?.aiMarksOn)
                            && !(wings.reach[row.id] ?? []).isEmpty)
                    Label {
                        Text(row.name)
                    } icon: {
                        Image(nsImage: WingDot.menuImage(wings.color(of: row.id), mark: mark))
                            .renderingMode(.original)
                    }
                    .tag(Pick.wing(row.id))
                }
                // P-2: drawn only while a second wing exists (the act's own
                // availability) and a window's Library can show it.
                if allWingsDoor != nil, wings.rows.count > 1 {
                    Text(WingCopy.allWings)
                        .tag(Pick.allWings)
                        .accessibilityLabel(CapabilityRegistry.capability(.showAllWings).verb)
                }
            } label: {
                // 13i-d U6 (b): the list's own header says what a wing is.
                Text(WingCopy.switcherHeader)
            }
            .pickerStyle(.inline)
            // Round 5: the one shared room, said where she switches.
            Text(WingCopy.snippetsShared)
            Divider()
            Button(CapabilityRegistry.capability(.newWing).verb) {
                acts.askNew()
            }
            let currentActs = Self.currentWingActs(current)
            if currentActs.contains(.renameWing) {
                Button(CapabilityRegistry.capability(.renameWing).verb) {
                    acts.askRename(current, name: name)
                }
            }
            if currentActs.contains(.moveWingContents) {
                // 13i-d U5b — MOVE EVERYTHING TO ANOTHER WING ▸ (her R-13id-4
                // backdoor: empty the wing in one act, then Delete succeeds).
                // Any other live wing, in her order (`WingOrder` — Home first
                // until she places it); the confirm counts.
                Menu(CapabilityRegistry.capability(.moveWingContents).verb) {
                    ForEach(wings.destinations(from: current)) { row in
                        Button(row.name) {
                            Task { contentsAsk = await wings.contentsMoveAsk(to: row.id) }
                        }
                    }
                }
            }
            if currentActs.contains(.deleteWing) {
                Button(CapabilityRegistry.capability(.deleteWing).verb) {
                    Task { if await wings.deleteAsk(current) { acts.askDelete(current) } }
                }
            }
        } label: {
            label()
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
    }
}

// MARK: - The wing acts' asks (one set of alerts, two doors)

/// **The wing acts' pending asks** — New Wing's name, Rename's name, Delete's
/// confirm — each carrying the wing it acts on, so the masthead menu (the
/// current wing) and Settings ▸ Wings (each card's wing) open the same alerts
/// (`WingActAlerts`) and never a second copy of one.
struct WingActAsks: Equatable {
    /// What the name field is for.
    enum Naming: Equatable {
        case new
        case rename(String)
    }

    var naming: Naming?
    /// The wing whose delete is being confirmed (the contents read already
    /// found it empty — `WingsModel.deleteAsk`).
    var deleting: String?
    var field = ""

    mutating func askNew() {
        field = ""
        naming = .new
    }

    mutating func askRename(_ id: String, name: String) {
        field = name
        naming = .rename(id)
    }

    mutating func askDelete(_ id: String) {
        deleting = id
    }

    /// The wing a Rename ask names, if one stands.
    var renaming: String? {
        if case .rename(let id) = naming { return id }
        return nil
    }
}

/// **The wing acts' alerts**, presented by whichever door asked: the new
/// wing's name, a rename, the bulk move's confirm and the delete's.
struct WingActAlerts: ViewModifier {
    @Binding var asks: WingActAsks
    @Binding var contentsAsk: WingsModel.ContentsMoveAsk?
    let wings: WingsModel

    func body(content: Content) -> some View {
        content
            .alert(WingCopy.newWingTitle, isPresented: Binding(
                get: { asks.naming == .new }, set: { if !$0 { asks.naming = nil } })
            ) {
                TextField("Name", text: $asks.field)
                Button("Make Wing") {
                    let typed = asks.field
                    Task { await wings.mint(named: typed) }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(WingWords.lesson)
            }
            .alert(
                WingCopy.renameWingTitle,
                isPresented: Binding(
                    get: { asks.renaming != nil }, set: { if !$0 { asks.naming = nil } }),
                presenting: asks.renaming
            ) { id in
                TextField("Name", text: $asks.field)
                Button("Rename") {
                    let typed = asks.field
                    Task { await wings.rename(id, to: typed) }
                }
                Button("Cancel", role: .cancel) {}
            }
            .wingContentsMoveConfirm($contentsAsk, wings: wings)
            .alert(
                WingCopy.deleteTitle(wings.name(of: asks.deleting ?? "")),
                isPresented: Binding(
                    get: { asks.deleting != nil }, set: { if !$0 { asks.deleting = nil } }),
                presenting: asks.deleting
            ) { id in
                Button("Delete Wing", role: .destructive) {
                    Task { await wings.delete(id) }
                }
                Button("Cancel", role: .cancel) {}
            } message: { _ in
                Text(WingCopy.deleteMessage)
            }
    }
}

// MARK: - VX-1041 — the All Wings Library's door

/// **The All Wings Library's door on the wing switcher** (P-1086-A-5),
/// handed down by the window that owns the Library's model (composition, never
/// a broadcast): whether that Library shows All wings now, and the act that
/// shows it — in place where the Library stands, else by opening it.
struct AllWingsDoor {
    let isShowing: Bool
    let show: @MainActor () -> Void
}

private struct AllWingsDoorKey: EnvironmentKey {
    static let defaultValue: AllWingsDoor? = nil
}

extension EnvironmentValues {
    /// nil in harness mounts and wherever no window built one — the ▾ list
    /// then draws no "All wings".
    var allWingsDoor: AllWingsDoor? {
        get { self[AllWingsDoorKey.self] }
        set { self[AllWingsDoorKey.self] = newValue }
    }
}
