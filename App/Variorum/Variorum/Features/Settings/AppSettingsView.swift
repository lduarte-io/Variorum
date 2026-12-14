//
//  AppSettingsView.swift
//  Variorum
//
//  The Settings window: a LEADING PANE LIST, the search field at its head,
//  beside a detail column. The panes (`SettingsPane`), the catalog and the
//  search brain are `SettingsShape.swift`; this file composes them. A pane
//  list, not a tab bar: the panes cannot fit one, and the search needs a
//  home — where macOS puts one. General stays SHORT (at most seven rows,
//  pinned in `SettingsShapeTests`), so the appearance choice is on screen
//  the moment Settings opens. Tags is tag management's home (R52).
//

import GRDB  // AsyncValueObservation iteration (the ThemeStore pattern)
import SwiftUI
import VariorumCore

struct AppSettingsView: View {
    let session: AppSession
    /// The Data Safety pane reads the backup scheduler and the
    /// sync session. Optional for the same reason `RootView`'s is — the
    /// Settings scene can open before the main window's composition has run,
    /// and the pane says so honestly rather than rendering dashes.
    let services: AppServices?
    /// The bootstrap's protection controller (VX-329): its road arms only (the Settings pane request a crossing's
    /// reopen adopts; the Protection pane renders where one exists). Optional like `services`.
    let protection: ProtectionController?
    /// The app's ONE appearance owner (R-Q12; `NSApp.appearance`
    /// at the root — `AppearanceChoice.swift`). Optional like `services`
    /// and `protection`: a host that composes this pane without the app
    /// delegate (a preview, a pin) gets the row's door hidden rather than a
    /// second owner minted beside the real one.
    let appearance: AppearanceController?
    /// The app's ONE update channel — General's "Check for updates
    /// automatically" maps onto Sparkle's own setting through it. Rendered
    /// only where the channel is LIVE (P-2: never in a Debug build).
    let updates: UpdateChannel?
    /// The app's ONE crash-reporting owner — Settings ▸
    /// Diagnostics reads and calls it. Optional like `protection`: a host
    /// without the app delegate (a preview, a pin) gets no Diagnostics pane
    /// rather than a second owner minted beside the real one (P-2).
    let crashReports: CrashReporting?
    /// The app's ONE MCP door owner (the app delegate's). nil
    /// hosts render no MCP pane (P-2).
    let mcp: MCPDoor?
    @State private var theme: ThemeStore
    @State private var tags: TagsViewModel
    /// VX-1088: Settings ▸ Wings' brain — the window's own (a feature never
    /// holds another window's), tracking the wings and her choices.
    @State private var wings: WingsModel
    /// The pane on screen; General opens.
    @State private var pane: SettingsPane = .general
    /// The search field. Session-lived and nothing else — no storage, nothing
    /// synced, gone when the window closes.
    @State private var query = ""
    @Environment(\.colorScheme) private var scheme

    /// Data Safety's hand-off twin (Settings' own
    /// presenter behind it). nil hosts render no door.
    let handOffDoor: (() -> Void)?
    /// VX-306: the road's open library faces (nil while no library is open on it) —
    /// the Protection pane's one *Set a passphrase…* row reads it.
    let roadStanding: RoadStandingModel?
    /// VX-306: the road's Restore list (nil while none stands) — Data Safety's rows read it.
    let roadDoors: RoadDoorsHost?

    init(
        session: AppSession, services: AppServices? = nil,
        protection: ProtectionController? = nil,
        appearance: AppearanceController? = nil,
        updates: UpdateChannel? = nil,
        crashReports: CrashReporting? = nil,
        mcp: MCPDoor? = nil,
        handOffDoor: (() -> Void)? = nil,
        roadStanding: RoadStandingModel? = nil,
        roadDoors: RoadDoorsHost? = nil,
        // VX-838: the Tags pane's model, injectable so a pin can hold the one
        // it mounts. Production passes nothing — the window makes its own.
        tags: TagsViewModel? = nil
    ) {
        self.session = session
        self.services = services
        self.protection = protection
        self.appearance = appearance
        self.updates = updates
        self.crashReports = crashReports
        self.mcp = mcp
        self.handOffDoor = handOffDoor
        self.roadStanding = roadStanding
        self.roadDoors = roadDoors
        _theme = State(initialValue: ThemeStore(session: session))
        _tags = State(initialValue: tags ?? TagsViewModel(session: session))
        _wings = State(initialValue: Self.paneWings(session: session))
    }

    /// **Settings ▸ Wings' brain** — the window's own, speaking into its OWN
    /// status centre: Settings has no status bar, so a message born in the
    /// pane (a card's refusal, a rename, a move) is said on the pane's line
    /// alone and the main window says nothing of it (P-1086-B4-2). Her receipt
    /// style is adopted from the session's seam (and again as the pane
    /// appears). It arranges and never goes: a wing made here is not stood in,
    /// and deleting the wing she stands in says "Now in Home." in the main
    /// window (`WingsModel.arrangesOnly`, P-1086-R1-1).
    static func paneWings(session: AppSession) -> WingsModel {
        let status = StatusCenter()
        status.receiptStyle = session.status.receiptStyle
        let wings = WingsModel(session: session, status: status)
        wings.arrangesOnly = true
        return wings
    }

    private var tokens: VoiceTokens { theme.tokens(for: scheme) }

    /// **Which catalog rows each pane actually renders** — the registry
    /// walk's own shape (`CommitBar.renderedCapabilities`, P-1: declared ⇔
    /// rendered), one layer down. Without it the catalog could name a
    /// control no pane shows, and the search would send her to a pane that
    /// does not hold the thing it promised.
    ///
    /// The panes composed from other files (`Tags`, `Protection`, `Data
    /// Safety`, `Diagnostics`, `Acknowledgments`) carry ONE catalog row each
    /// — the pane itself (Diagnostics': its one toggle), so it can be found by
    /// name — and that row is what these entries say. The Protection pane
    /// also renders the account section (`RoadAccountSection`, its row
    /// `"account"` — VX-453).
    static let rowIDsRendered: [SettingsPane: [String]] = {
        var rendered = paneRowIDs
        rendered[.protection, default: []].append(SettingsCatalog.accountRow.id)
        return rendered
    }()

    /// The panes' own rows (the account section's joins them in `rowIDsRendered`).
    static let paneRowIDs: [SettingsPane: [String]] = [
        // VX-589: + "hideStarredFromOpen", the Open notes section's second toggle.
        .general: ["voice", "palette", "appearance", "receipts", "keepOpenNotes", "hideStarredFromOpen",
                   "updates"],
        // VX-934: "ownershipBadges" sits here, beside its twin.
        .editor: ["seams", "indicator", "inlineComments", "paragraphGap",
                  "arrivalFlash", "ownershipBadges", "hideOwnedDefault",
                  "hoverHandles", "spellcheck", "longBlocks"],
        .takes: ["fanStyle", "followScroll"],
        .writing: ["segmentation", "cadence", "pruning"],
        .shortcuts: [],
        .tags: ["tagManager"],
        // VX-1088: the Starred choice, the order, the colour, each card's two
        // switches and the switcher's doors.
        .wings: ["wingsStarred", "wingsOrder", "wingsColour", "wingsAllSearch", "wingsAllStarred",
                 "wingsDoors"],
        // The MCP pane's rows: Waiting renders while an ask waits; the open
        // book renders in the Shared with AI tab, and a search finding it
        // opens the pane on that tab (`MCPPaneTab.holding`); a search for the
        // setup's words lands on the Connect tab's section ("Connect a
        // client"), and "client"/"clients" on the Clients tab (its label is
        // the row's title). The show dial (VX-676) and the trail dial under
        // it (VX-874, drawn while a client is approved) sit above the tabs,
        // beside the server switch; the AI pair's switch (the shared icon and
        // the Private eye — VX-934) sits at the pane's FOOT, under whichever
        // tab shows, drawn once the library has ever had a client.
        .mcp: ["mcpServer", "mcpShowDial", "mcpTrailDial", "mcpWaiting", "mcpConnect", "mcpClients", "mcpOpenBook",
               "mcpAIMarks"],
        .protection: ["protection"],
        // VX-79: + "searchIndex", the search index's own section.
        .dataSafety: ["backups", "searchIndex"],
        .diagnostics: ["crashReports"],
        .acknowledgments: ["acknowledgments"],
    ]

    /// The panes this window can show. Protection is dropped where no
    /// controller exists (a preview, a pin) rather than rendered empty —
    /// P-2's letter.
    private var panes: [SettingsPane] {
        SettingsPane.allCases.filter {
            ($0 != .protection || protection != nil)
                && ($0 != .diagnostics || crashReports != nil)
                && ($0 != .mcp || mcp != nil)
        }
    }

    // MARK: - The window's geometry (VX-225)
    //
    // The leading column clears the window title ("Variorum Settings",
    // leading-aligned after the traffic lights — ≈200 pt from the window's
    // edge, measured) with the traffic-light-to-title gap to spare: on her
    // Mac the title ran a few points past a narrower column's edge while the
    // titlebar's backing stopped there (why is unexplained — it never
    // reproduced on the dev build), and a column that clears it makes that
    // invisible. The WINDOW grows by exactly that delta, so the detail column
    // — where every pane was laid out — keeps its width. Pinned by
    // `SettingsTitleClearanceTests`.
    //
    // DEBUG RESIDUAL (by design — never a reason to reopen VX-225): the Debug
    // build is titled "Variorum Dev Settings", which ends ≈228 pt — past this
    // 224-pt column. The column is sized for the Release title.

    /// The leading column (search + pane list).
    static let sidebarWidth: CGFloat = 224
    /// The detail column — the width every pane was laid out at (720 − 196 − the hairline).
    static let detailWidth: CGFloat = 523
    /// The window's content: the column, the 1-pt hairline, the detail.
    static let contentSize = CGSize(width: sidebarWidth + 1 + detailWidth, height: 520)

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            // The reference artifact's "solid geometric lines" — one
            // hairline, never a floating pane (W8-3's retirement).
            Rectangle()
                .fill(tokens.line)
                .frame(width: 1)
            detail
        }
        .frame(width: Self.contentSize.width, height: Self.contentSize.height)
        .background(tokens.room)
        // Every voiced modifier inside Settings (`alarmVoice()` and its
        // siblings) reads the store from the environment and otherwise falls
        // back to the fallback voice — this one line is what makes the panes
        // wear the voice she chose.
        .environment(theme)
        .tint(tokens.accent)
        .task { await theme.start() }
        // The pane FOLLOWS the app's wing live (R-828-2). Keyed on the wing,
        // RootView's own idiom for the same model: a plain `.task` would run
        // once per window, pinned to the wing open at the time, leaving
        // Settings ▸ Tags on the old wing's vocabulary (and a root tag minted
        // there landing, unseen, in the new).
        .task(id: session.wing.currentID) { await tags.start() }
        // VX-1088: the wings and her choices, held while Settings is open.
        .task { await wings.track() }
        // ⌥⌘, (MCP Settings…): the pane OPENS at MCP — on a fresh
        // window (appear) and on a window already up (the request changing).
        .onAppear { adoptMCPRequest() }
        .onChange(of: mcp?.settingsRequest) { _, _ in adoptMCPRequest() }
        // VX-206 — a ceremony opened from Protection ENDS on Protection: on a
        // fresh window (the re-key's reopen rebuilt this one at General) and
        // on a window already up (the request changing).
        .onAppear { adoptProtectionRequest() }
        .onChange(of: protection?.settingsRequest) { _, _ in adoptProtectionRequest() }
        // The tour's Settings stop (R-292-8): the pane OPENS at General, on a
        // fresh window and on one already up.
        .onAppear { adoptGeneralRequest() }
        .onChange(of: session.commandRouter.generalSettingsRequest) { _, _ in adoptGeneralRequest() }
    }

    /// The tour's request, adopted once each (the router's counter and this
    /// window's "seen" mark — `CommandRouter.generalSettingsRequest`).
    private func adoptGeneralRequest() {
        let router = session.commandRouter
        guard Self.adopts(
            request: router.generalSettingsRequest, adopted: router.generalSettingsRequestAdopted)
        else { return }
        router.generalSettingsRequestAdopted = router.generalSettingsRequest
        query = ""
        pane = .general
    }

    /// VX-206 — the ceremony's request, adopted once each (the controller's
    /// counter and this window's "seen" mark, both on the controller —
    /// `ProtectionController.settingsRequest`). Landing on Protection mounts
    /// the pane, and the pane presents the ceremony's sheet (held on the
    /// controller across the re-key): its Done, up where she acted.
    private func adoptProtectionRequest() {
        guard let protection,
              Self.adopts(request: protection.settingsRequest, adopted: protection.settingsRequestAdopted)
        else { return }
        protection.settingsRequestAdopted = protection.settingsRequest
        query = ""
        pane = .protection
    }

    /// ⌥⌘,'s request, adopted once each (the door's counter and this
    /// window's "seen" mark — `MCPDoor.settingsRequest`).
    private func adoptMCPRequest() {
        guard let mcp, Self.adopts(request: mcp.settingsRequest, adopted: mcp.settingsRequestAdopted)
        else { return }
        mcp.settingsRequestAdopted = mcp.settingsRequest
        query = ""
        pane = .mcp
    }

    /// Pure: a request is adopted exactly once.
    nonisolated static func adopts(request: Int, adopted: Int) -> Bool {
        request > adopted
    }

    // MARK: - The leading column (the search, then the panes)

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            searchField
            ScrollView {
                VStack(alignment: .leading, spacing: 1) {
                    ForEach(panes) { candidate in
                        paneRow(candidate)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
            }
        }
        .frame(width: Self.sidebarWidth)
        .background(tokens.surface)
    }

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(tokens.small)
                .foregroundStyle(tokens.faint)
            TextField(text: $query) {
                Text(tokens.chromeLabel("search settings"))
            }
            .textFieldStyle(.plain)
            .font(tokens.small)
            .foregroundStyle(tokens.ink)
            .lineLimit(1)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(tokens.small)
                        .foregroundStyle(tokens.faint)
                }
                .buttonStyle(.plain)
                .help("Clear the search")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(tokens.card, in: RoundedRectangle(cornerRadius: 7))
        .overlay(RoundedRectangle(cornerRadius: 7).stroke(tokens.line, lineWidth: 1))
        .padding(10)
    }

    private func paneRow(_ candidate: SettingsPane) -> some View {
        let selected = candidate == pane && query.isEmpty
        return Button {
            query = ""
            pane = candidate
        } label: {
            HStack(spacing: 7) {
                Image(systemName: candidate.symbol)
                    .font(tokens.small)
                    .frame(width: 16)
                    .foregroundStyle(selected ? tokens.accent : tokens.muted)
                Text(tokens.chromeLabel(candidate.title))
                    .font(tokens.small)
                    .fontWeight(selected ? .semibold : .regular)
                    .foregroundStyle(selected ? tokens.ink : tokens.muted)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                selected ? AnyShapeStyle(tokens.wash) : AnyShapeStyle(Color.clear),
                in: RoundedRectangle(cornerRadius: 7))
            .contentShape(RoundedRectangle(cornerRadius: 7))
        }
        .buttonStyle(.plain)
    }

    // MARK: - The detail column

    @ViewBuilder private var detail: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Rectangle().fill(tokens.line).frame(height: 1)
            if query.isEmpty {
                paneBody
            } else {
                SettingsResultsPane(
                    tokens: tokens, query: query,
                    // VX-453: the account section's row only where the Protection pane renders that section.
                    accountSection: roadStanding?.account != nil,
                    // VX-590: the MCP pane's Shared with AI tab only once the library has had a client
                    // (VX-934: and the AI pair's switch at its foot, on the same fact).
                    mcpSharingFace: mcp.map { MCPPane.showsSharingFace($0.snapshot) } ?? true,
                    // VX-903: the MCP pane's trail dial only while a client is approved.
                    mcpTrailDial: mcp.map { MCPPane.drawsTrailDial($0.snapshot) } ?? true,
                    onOpen: { finding in
                        query = ""
                        // The MCP pane is in tabs — a finding whose
                        // row lives behind one (the open book) opens it there.
                        if finding.pane == .mcp, let tab = MCPPaneTab.holding(findingLead: finding.lead) {
                            mcp?.paneTab = tab
                        }
                        pane = finding.pane
                    })
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// **The pane's title** — the pane's own name, except Tags, which NAMES the
    /// wing its list is (VX-838: "Tags — in ‹wing›" — a wing-scoped list says
    /// which wing it is). The name is the MODEL's — read with the list it
    /// titles, never re-derived here.
    nonisolated static func title(of pane: SettingsPane, tagsWingName: String) -> String {
        pane == .tags ? TagManagerCopy.title(wingName: tagsWingName) : pane.title
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(tokens.chromeLabel(
                query.isEmpty ? Self.title(of: pane, tagsWingName: tags.shownWing.name) : "search"))
                .font(tokens.heading)
                .foregroundStyle(tokens.ink)
                .lineLimit(1)
            // An empty blurb renders nothing — General is the one pane
            // without a subtitle.
            let subtitle = query.isEmpty
                ? pane.blurb
                : "Settings, keyboard shortcuts and the app's own words — all three."
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }

    @ViewBuilder private var paneBody: some View {
        switch pane {
        case .general:
            GeneralPane(theme: theme, session: session, appearance: appearance, updates: updates)
        case .editor:
            EditorSettingsPane(theme: theme)
        case .takes:
            TakesSettingsPane(theme: theme)
        case .writing:
            WritingSettingsPane(session: session)
        case .shortcuts:
            ShortcutsSettingsPane(tokens: tokens)
        case .tags:
            TagManagerPane(session: session, tags: tags)
        case .wings:
            WingsPane(session: session, wings: wings, tokens: tokens)
        case .protection:
            if protection != nil {
                // The protection road's sections (`ProtectionPane`).
                ProtectionPane(services: services, roadStanding: roadStanding)
            }
        case .dataSafety:
            // Backups, their freshness, and what restoring one does —
            // including to things that were deleted — and the Restore from
            // Backup rows.
            DataSafetyPane(
                services: services, handOffDoor: handOffDoor, roadDoors: roadDoors, roadStanding: roadStanding)
        case .diagnostics:
            // The crash-report opt-in at the head, the received reports
            // verbatim under it (R-13r-5).
            if let crashReports {
                DiagnosticsPane(crashReports: crashReports)
            }
        case .mcp:
            // The MCP door's pane — the app's ONE door owner, handed
            // down like `crashReports` (P-1: its acts render from the registry).
            if let mcp {
                // The pane's DEBUG geometry oracle reports under this window's
                // session (`MCPPaneGeometry`; a no-op outside DEBUG).
                MCPPane(door: mcp)
                    .debugProbeScope(session)
            }
        case .acknowledgments:
            // The attribution obligation (R13p-11): the Zetetic copyright
            // line, the SQLCipher license text, and the dependency notices —
            // user-accessible, functional over polish.
            AcknowledgmentsPane()
        }
    }
}

// MARK: - The search results

/// The detail column while the field has words in it. A result names its
/// PANE, so the answer teaches where the thing lives as well as what it is
/// — and a shortcut or a dictionary word answers without going anywhere:
/// "how do I make a callout" is answered by a chord, not a setting.
private struct SettingsResultsPane: View {
    let tokens: VoiceTokens
    let query: String
    /// VX-453: whether the Protection pane renders the account section.
    let accountSection: Bool
    /// VX-590: whether Settings ▸ MCP shows its sharing face (Shared with AI and the open book inside it;
    /// VX-934: and the AI pair's switch at the pane's foot).
    let mcpSharingFace: Bool
    /// VX-903: whether Settings ▸ MCP draws its trail dial (a client is approved).
    let mcpTrailDial: Bool
    let onOpen: (SettingsFinding) -> Void

    private var findings: [SettingsFinding] {
        SettingsSearch.findings(
            matching: query,
            in: SettingsSearch.wholeIndex(
                accountSection: accountSection, mcpSharingFace: mcpSharingFace, mcpTrailDial: mcpTrailDial))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 7) {
                if findings.isEmpty {
                    Text("Nothing here matches “\(query)”. Try a word from the thing itself — "
                         + "“callout”, “dark”, “seam”, “commit”.")
                        .font(tokens.small)
                        .foregroundStyle(tokens.muted)
                        // P-8, per site and deliberate: this is PROSE, and a
                        // sentence whose own point falls off the end is a
                        // defect (`CalmSectionHeader`'s own note says the
                        // same). `nil` is the decision, not the default.
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                } else {
                    ForEach(findings) { finding in
                        Button { onOpen(finding) } label: {
                            CalmCard(tokens: tokens) {
                                row(finding)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func row(_ finding: SettingsFinding) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(finding.lead)
                    .font(finding.kind == .shortcut
                          ? .system(.body, design: .monospaced)
                          : tokens.body)
                    .foregroundStyle(tokens.ink)
                    // P-8: a row's NAME, so a cap — but a generous one,
                    // because a helper row's `keys` can be a phrase
                    // ("⏎ / ⇧⏎ in a capture box").
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(tokens.chromeLabel(badge(finding)))
                    .font(tokens.small)
                    .foregroundStyle(tokens.faint)
                    .lineLimit(1)
            }
            Text(finding.detail)
                .font(tokens.small)
                .foregroundStyle(tokens.muted)
                // P-8, deliberate: the ANSWER. Truncating it would be the
                // feature failing at the moment it works — "how do I make a
                // callout" is the sentence, not its first line.
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// What kind of answer this is, in the app's own words.
    private func badge(_ finding: SettingsFinding) -> String {
        switch finding.kind {
        case .setting: finding.pane.title
        case .shortcut: "shortcut"
        case .word: "the word"
        }
    }
}

// MARK: - General

/// The three appearance dials and how the app talks back — everything here
/// is about the WHOLE app rather than one surface. Deliberately the SHORT
/// pane, so nothing here sits below the fold — at most seven rows, pinned
/// (`SettingsShapeTests`).
private struct GeneralPane: View {
    let theme: ThemeStore
    let session: AppSession
    let appearance: AppearanceController?
    let updates: UpdateChannel?
    /// VX-139: the Open strip across launches. LOCAL (this Mac's
    /// UserDefaults, the writeHoverHandles class) — the strip is one
    /// window's chrome on one machine; the ids never sync.
    @AppStorage(OpenNotesMemory.settingKey) private var keepOpenNotes = true
    /// VX-589: "Hide starred notes from Open" — LOCAL like its
    /// neighbour (the Open list is this Mac's view state), default OFF.
    @AppStorage(SidebarLayout.OpenListStarredFilter.settingKey) private var hideStarredFromOpen = false

    var body: some View {
        Form {
            // The control reads "Theme" (the catalog's title), with no
            // explanation beneath it and no "Voice" section header, so "Theme"
            // reads once.
            Section {
                Picker(SettingsCatalog.title("voice"), selection: Binding(
                    get: { theme.settings.voice },
                    set: { theme.setVoice($0) })) {
                    Text("Terminal").tag(ThemeVoice.terminal)
                    Text("Study").tag(ThemeVoice.study)
                }
                .pickerStyle(.segmented)
            }
            // The light/dark choice (R-Q12). ORDER IS LOAD-BEARING: the two
            // SHORT dials (Theme, Light & dark) sit at the top, on screen the
            // moment Settings opens, and the palette — five swatch rows and
            // two paragraphs, by far the tallest control in the app's
            // settings — follows them; with the palette between them, "Light
            // & dark" falls under the fold at the shipped window size. What
            // sits above the palette is two pickers and two short paragraphs,
            // so its custom-hex refusal stays in reach.
            if let appearance {
                AppearanceChoiceRow(appearance: appearance)
            }
            // The palette layers UNDER the voice (R-Q6), and reads that way —
            // the third thing on the pane, below both dials it modifies. Its
            // own file, so a pane never grows into a god file.
            Section {
                PaletteSettingsRow(session: session, theme: theme)
            }
            // Its OWN section (R-Q5), because it is neither a look
            // of the writing surface nor a habit of the document — it is how
            // the app talks back, everywhere. Synced like the Writing pane's
            // settings, so the same act confirms the same way on every
            // device (the fan_style class).
            Section("Confirmations") {
                Picker(SettingsCatalog.title("receipts"), selection: Binding(
                    get: { theme.settings.receiptStyle },
                    set: { theme.setReceiptStyle($0) })) {
                    ForEach(ReceiptStyle.allCases, id: \.self) { style in
                        Text(ReceiptStyleCopy.label(style)).tag(style)
                    }
                }
                // ONE direct paragraph, the refusal sentence folded in
                // (`ReceiptStyleCopy.help` carries both).
                Text(ReceiptStyleCopy.help)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // VX-139: the Open
            // strip across launches. Beside Confirmations rather than on a
            // writing pane — it is how the app OPENS, not how a note behaves.
            Section("Open notes") {
                Toggle(SettingsCatalog.title("keepOpenNotes"), isOn: $keepOpenNotes)
                // VX-589: the sidebar's kindred toggle, in its section.
                Toggle(SettingsCatalog.title("hideStarredFromOpen"), isOn: $hideStarredFromOpen)
                // The one line beneath.
                Text("This Mac only.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // THE CALM-ASKS CADENCE's rule 4: the update ask is always
            // answerable here, without the popup. The checkbox IS Sparkle's
            // own setting; touching it answers the question, so the ask
            // retires for good. Only where a live channel can act (P-2); no
            // text beneath the toggle.
            if let updates, updates.isLive {
                Section(UpdateSettingsCopy.section) {
                    Toggle(SettingsCatalog.title("updates"), isOn: Binding(
                        get: { updates.automaticallyChecks },
                        set: { updates.setAutomaticallyChecks($0) }))
                }
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
    }
}

// MARK: - Editor

/// How the writing surface looks and behaves. Everything here is LOCAL to
/// this Mac except the settings in the synced `setting` table — seams, the
/// editing indicator, inline comments, the arrival flash, the badge switch
/// and the hide-owned default — which say so in their own help.
private struct EditorSettingsPane: View {
    let theme: ThemeStore
    /// Hover-revealed drag handles in Write (S4-19) — default ON; OFF = the
    /// fully clean surface. LOCAL (this Mac's UserDefaults, the takes-density
    /// class — deliberately not the synced setting table).
    @AppStorage("writeHoverHandles") private var writeHoverHandles = true
    /// The phantom fix's KILL SWITCH (QUESTIONS #39). Default ON; LOCAL
    /// like the hover-handle setting (this is one Mac's editor behaviour,
    /// not document semantics).
    @AppStorage(LongBlockLayout.settingKey) private var longBlockLayout = true
    /// The paragraph-gap choice (A23). LOCAL like its two
    /// neighbours above — one Mac's editor look, not document semantics,
    /// and stored nowhere in the schema (no export byte moves).
    @AppStorage(ParagraphGap.settingKey) private var paragraphGap = ParagraphGap.standard
    /// Spellcheck level, coarse by TEXTKIT2 §3's warning.
    @AppStorage(SpellcheckLevel.settingKey) private var spellcheck = SpellcheckLevel.off

    var body: some View {
        Form {
            Section("The page") {
                Toggle(SettingsCatalog.title("seams"), isOn: Binding(
                    get: { theme.settings.seamsVisible },
                    set: { theme.setSeamsVisible($0) }))
                Picker(SettingsCatalog.title("indicator"), selection: Binding(
                    get: { theme.settings.editingIndicator },
                    set: { theme.setEditingIndicator($0) })) {
                    Text("Off — the cursor is enough").tag(EditingIndicatorStyle.off)
                    Text("Outline ring").tag(EditingIndicatorStyle.outline)
                    Text("Background").tag(EditingIndicatorStyle.background)
                }
                Toggle(SettingsCatalog.title("inlineComments"), isOn: Binding(
                    get: { theme.settings.inlineComments },
                    set: { theme.setInlineComments($0) }))
                // The paragraph gap: pure presentation — uniform and
                // per-PARAGRAPH, never per-seam (boundaries stay invisible at
                // rest).
                Picker(SettingsCatalog.title("paragraphGap"), selection: $paragraphGap) {
                    Text("Standard").tag(ParagraphGap.standard)
                    Text("A blank line's worth").tag(ParagraphGap.paragraphTall)
                }
                Text("Air after every paragraph — inside a block and between blocks alike, so block boundaries stay invisible at rest. Purely how it looks: nothing is stored, and exports are byte-identical either way. This Mac only.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // The mode switch's arrival flash (R-18l-7). Synced,
            // like the three above it — the same switch on every device.
            Section("Switching modes") {
                Toggle(SettingsCatalog.title("arrivalFlash"), isOn: Binding(
                    get: { theme.settings.arrivalFlash },
                    set: { theme.setArrivalFlash($0) }))
                Text(ArrivalFlashCopy.help)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // The badge family's one switch and the hide-owned global
            // default — synced, like the flash. The badge switch governs the
            // BOOK marks only (VX-934); the Private eye and the shared icon
            // have their own switch at Settings ▸ MCP's foot (`MCPPane`).
            Section(OwnershipSettingsCopy.section) {
                Toggle(SettingsCatalog.title("ownershipBadges"), isOn: Binding(
                    get: { theme.settings.ownershipBadges },
                    set: { theme.setOwnershipBadges($0) }))
                Text(OwnershipSettingsCopy.badgesHelp)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(6)
                    .fixedSize(horizontal: false, vertical: true)
                Toggle(SettingsCatalog.title("hideOwnedDefault"), isOn: Binding(
                    get: { theme.settings.hideOwnedByDefault },
                    set: { theme.setHideOwnedDefault($0) }))
                Text(OwnershipSettingsCopy.hideOwnedHelp)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Section("While you write") {
                Toggle(SettingsCatalog.title("hoverHandles"), isOn: $writeHoverHandles)
                Text("ON: pointing at a block in Write reveals its ⠿ drag handle in the left margin. OFF: the fully clean writing surface. With block seams shown (⌘⇧B), every handle shows regardless. This Mac only.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(6)
                    .fixedSize(horizontal: false, vertical: true)
                // Coarse by design — TEXTKIT2 §3 records
                // continuous checking + the completion popover crashing
                // NSTextView, so three levels and no finer.
                Picker(SettingsCatalog.title("spellcheck"), selection: $spellcheck) {
                    Text("Off").tag(SpellcheckLevel.off)
                    Text("Check while typing").tag(SpellcheckLevel.checkWhileTyping)
                    Text("Check and correct").tag(SpellcheckLevel.checkAndCorrect)
                }
                Text("Off (the default): no underlines; Edit ▸ Spelling and Grammar still checks on demand. Check while typing: red underlines as you go. Check and correct: macOS also fixes what it is confident about. Applies to every writing surface — Write, takes, comparisons. This Mac only.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(8)
                    .fixedSize(horizontal: false, vertical: true)
                Toggle(SettingsCatalog.title("longBlocks"), isOn: $longBlockLayout)
                Text("ON: when you scroll near a very long block, Variorum asks the text system to measure that one block properly — which removes the empty space it was guessing at underneath. It happens once per block, only for blocks over about a long-paragraph's length and under a measured size cap, and never while you are actually scrolling. OFF: the text system's own estimate stands, and long blocks can show phantom space that vanishes when you scroll onto them. This Mac only.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(10)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
    }
}

// MARK: - Takes

/// Two controls, and that is on purpose. A takes-shaped question ("where do
/// I change how takes open?") gets a pane with the word on it rather than a
/// row buried in the Editor pane. (PROVISIONAL — QUESTIONS #131: folding
/// these two back under Editor is one `case` away.)
private struct TakesSettingsPane: View {
    let theme: ThemeStore

    var body: some View {
        Form {
            Section("The fan") {
                Picker(SettingsCatalog.title("fanStyle"), selection: Binding(
                    get: { theme.settings.fanStyle },
                    set: { theme.setFanStyle($0) })) {
                    Text("Stack").tag(FanStyle.stack)
                    Text("Carousel").tag(FanStyle.carousel)
                    Text("Margin grid").tag(FanStyle.marginGrid)
                    Text("Slot split").tag(FanStyle.slotSplit)
                }
                Toggle(SettingsCatalog.title("followScroll"), isOn: Binding(
                    get: { theme.settings.followTheScroll },
                    set: { theme.setFollowTheScroll($0) }))
                Text("Takes open with ⌘⇧T on the block you are in, and ⎋ closes them all. Both settings are synced, so a fan opens the same way on every device.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
    }
}

// MARK: - Writing (the document's own habits — the synced three)

private struct WritingSettingsPane: View {
    let session: AppSession
    /// The DOCUMENT-GLOBAL segmentation default — synced,
    /// because it changes what entry DOES to the store rather than how one
    /// Mac looks.
    @State private var defaultSegmentation: Segmentation = .paragraph
    @State private var segmentationNote: String?
    /// The ONE cadence setting — synced document semantics, exactly
    /// like the segmentation default beside it.
    @State private var savepointCadence: SavepointCadence = .everySession
    @State private var cadenceNote: String?
    /// History pruning — synced like the cadence.
    @State private var historyPruning: HistoryPruning = .standard
    @State private var pruningNote: String?

    var body: some View {
        Form {
            // Document semantics, so it is SYNCED, and it says so. Per-post
            // settings still win where they are set.
            Section("Typing") {
                Picker(SettingsCatalog.title("segmentation"), selection: Binding(
                    get: { defaultSegmentation },
                    set: { setDefaultSegmentation($0) })) {
                    Text(SegmentationFaceCopy.globalParagraph).tag(Segmentation.paragraph)
                    Text(SegmentationFaceCopy.globalOneBlock).tag(Segmentation.oneBlock)
                }
                Text(SegmentationFaceCopy.globalHelp)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(8)
                    .fixedSize(horizontal: false, vertical: true)
                if let segmentationNote {
                    Text(segmentationNote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Section("Commits") {
                // The ONE cadence setting.
                // SYNCED like segmentation above it, and for the same reason
                // — it is a habit of the document, not a look of this Mac.
                Picker(SettingsCatalog.title("cadence"), selection: Binding(
                    get: { savepointCadence },
                    set: { setSavepointCadence($0) })) {
                    ForEach(SavepointCadence.allCases, id: \.self) { cadence in
                        Text(SavepointCadenceCopy.label(cadence)).tag(cadence)
                    }
                }
                Text(SavepointCadenceCopy.help)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(8)
                    .fixedSize(horizontal: false, vertical: true)
                // The sentence the setting must never leave out: the
                // INSURANCE occasions are not a cadence and stay on in
                // every mode.
                Text(SavepointCadenceCopy.insuranceNote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(6)
                    .fixedSize(horizontal: false, vertical: true)
                if let cadenceNote {
                    Text(cadenceNote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // History PRUNING — one row beside the cadence it exists
                // because of. Synced like it: "Never" means never on every
                // device.
                Picker(SettingsCatalog.title("pruning"), selection: Binding(
                    get: { historyPruning },
                    set: { setHistoryPruning($0) })) {
                    ForEach(HistoryPruning.allCases, id: \.self) { pruning in
                        Text(HistoryPruningCopy.label(pruning)).tag(pruning)
                    }
                }
                Text(HistoryPruningCopy.help)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(8)
                    .fixedSize(horizontal: false, vertical: true)
                if let pruningNote {
                    Text(pruningNote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
        // A tiny bounded observation over the `setting` table (the
        // ThemeStore pattern) — so a change made on another device shows
        // here, and the picker never drifts from the store.
        .task {
            do {
                for try await value in session.database.observe({ db in
                    try Queries.defaultSegmentation(db)
                }) {
                    defaultSegmentation = value
                }
            } catch {}
        }
        // The same bounded observation for the cadence, so a change
        // made on another device shows here and the picker never drifts.
        .task {
            do {
                for try await value in session.database.observe({ db in
                    try Queries.savepointCadence(db)
                }) {
                    savepointCadence = value
                }
            } catch {}
        }
        .task {
            do {
                for try await value in session.database.observe({ db in
                    try Queries.historyPruning(db)
                }) {
                    historyPruning = value
                }
            } catch {}
        }
    }

    /// The write goes through the runner like every other setting write
    /// (the ThemeStore setters' shape); the observation above carries the
    /// new value back, so the picker never holds an optimistic guess.
    private func setDefaultSegmentation(_ segmentation: Segmentation) {
        guard segmentation != defaultSegmentation else { return }
        segmentationNote = segmentation == .oneBlock
            ? SegmentationFaceCopy.globalMintOffNote
            : SegmentationFaceCopy.globalMintOnNote
        Task {
            do {
                try await session.runner.run { try $0.setDefaultSegmentation(segmentation) }
            } catch {
                // Readable words, never the raw enum dump.
                segmentationNote = OpsRefusalCopy.message(for: error)
            }
        }
    }

    /// The same shape as its neighbour: the write goes through the
    /// runner, and the observation above carries the new value back, so the
    /// picker never holds an optimistic guess.
    private func setSavepointCadence(_ cadence: SavepointCadence) {
        guard cadence != savepointCadence else { return }
        cadenceNote = nil
        Task {
            do {
                try await session.runner.run { try $0.setSavepointCadence(cadence) }
            } catch {
                cadenceNote = OpsRefusalCopy.message(for: error)
            }
        }
    }

    /// The pruning setter, its neighbours' exact shape.
    private func setHistoryPruning(_ pruning: HistoryPruning) {
        guard pruning != historyPruning else { return }
        pruningNote = nil
        Task {
            do {
                try await session.runner.run { try $0.setHistoryPruning(pruning) }
            } catch {
                pruningNote = OpsRefusalCopy.message(for: error)
            }
        }
    }
}

// MARK: - Shortcuts

/// The keyboard map, in Settings — **the same grouped list the ⌘/ helper
/// shows**, read from `HelperView.groups` rather than copied, because two
/// copies of a list is two lists (that one is the registry's own —
/// `ShortcutCatalog`, its chords read from the declarations). Its face
/// stays this pane's cards (PROVISIONAL P-572-4); the ⌘/ tab is the
/// searchable, folded one. The Formatting group names every door, keyed
/// and keyless alike.
private struct ShortcutsSettingsPane: View {
    let tokens: VoiceTokens

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Every shortcut here is also a menu item — the menus are the map. "
                     + "The search field finds any of these by what it does.")
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(HelperView.groups) { group in
                    VStack(alignment: .leading, spacing: 5) {
                        CalmSectionHeader(tokens: tokens, title: group.title)
                        CalmCard(tokens: tokens) {
                            VStack(alignment: .leading, spacing: 5) {
                                ForEach(group.items, id: \.keys) { item in
                                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                                        Text(item.keys)
                                            .font(.system(.caption, design: .monospaced))
                                            .foregroundStyle(tokens.ink)
                                            .frame(width: 126, alignment: .leading)
                                            // P-8: the chord column. Three
                                            // lines is the widest row the
                                            // helper actually has ("⏎ / ⇧⏎
                                            // in a capture box").
                                            .lineLimit(3)
                                            .fixedSize(horizontal: false, vertical: true)
                                        Text(item.does)
                                            .font(tokens.small)
                                            .foregroundStyle(tokens.muted)
                                            // P-8, deliberate: prose that
                                            // must finish — this is the
                                            // ⌘/ helper's own wording and
                                            // several rows run four lines.
                                            .lineLimit(nil)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                        }
                    }
                }
                Text("⌘/ opens the same list in its own window, beside the dictionary of the "
                     + "app's own words.")
                    .font(tokens.small)
                    .foregroundStyle(tokens.faint)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - The tag manager (R52)

struct TagManagerPane: View {
    /// The pane's declared doors (P-1), walked by the registry tests: the
    /// delete act's two (the row's visible trash and its context row), the
    /// unused-tags sweep's door in the pane's foot (VX-840), and each row's
    /// colour door (VX-1109). Create and rename are not declared here.
    static let surfaceCapabilities: [CapabilityID] = [.deleteTag, .deleteUnusedTags, .setTagColor]
    static let contextMenuCapabilities: [CapabilityID] = [.deleteTag]

    let session: AppSession
    let tags: TagsViewModel
    @State private var newTagParent: String?
    @State private var newTagSheet = false
    @State private var renameTarget: Tag?
    /// VX-221: the ONE confirm both delete doors open — the act runs only
    /// from its button. It holds what the door read at the press
    /// (`TagDeletion.Ask`): the confirm draws its words from that value and
    /// its Delete hands the act that value's plan (notes/plans/vx-1323/design.md
    /// D-4).
    @State private var deleteAsk: TagDeletion.Ask?
    @State private var nameField = ""
    /// VX-889: the Make a Gathering sheet's request — the checked paths and
    /// the wing they were checked in, snapshotted at the door's press (the
    /// checks themselves live on the model, beside the list they belong to).
    @State private var promote: TagsViewModel.GatheringRequest?
    /// VX-840: the sweep sheet's boxes — a SNAPSHOT of the wing's unused tags
    /// taken at the door's press (the act re-checks every one inside its
    /// write, so the list need not move under her while she decides); nil
    /// while the sheet is down.
    @State private var sweep: UnusedTagSelection?
    /// What the pane's last act said — the sweep's receipt or refusal
    /// (VX-840), a tag delete's receipt — in the pane's own message line (the
    /// Settings window has no status bar).
    @State private var paneLine: PaneLine?

    /// The pane's spoken outcome.
    nonisolated enum PaneLine: Equatable {
        case receipt(String)
        case refusal(String)
    }

    /// **VX-840 — the door is drawn only while it could act** (P-2 — count
    /// 0 ⇒ not rendered): the wing holds an unused tag.
    nonisolated static func showsSweepDoor(unusedCount: Int) -> Bool {
        unusedCount > 0
    }

    /// The sheet's boxes for the listed tags, all checked (Q-E3 (i)).
    static func selection(for unused: [Tag]) -> UnusedTagSelection {
        UnusedTagSelection(rows: unused.map {
            UnusedTagSelection.Row(id: $0.id, name: $0.name, path: $0.path, wingID: $0.wingId)
        })
    }

    /// What the act's answer says: how many went (a receipt), none (the race's
    /// refusal — nothing was written), or nil when the act threw (the model's
    /// `lastError` speaks the operations layer's words).
    nonisolated static func sweepLine(taken: Int?) -> PaneLine? {
        guard let taken else { return nil }
        return taken > 0
            ? .receipt(TagManagerCopy.receipt(count: taken))
            : .refusal(TagManagerCopy.nothingLeftToDelete)
    }

    /// What a tag delete's answer says: what the act removed beside the tags
    /// (`TagManagerCopy.deleteReceipt`, from the act's own answer — never the
    /// confirm's list), or nothing when it removed nothing a face shows or
    /// when it threw (the model's `lastError` speaks then).
    nonisolated static func deleteLine(_ ask: TagDeletion.Ask, done: Operations.TagDeletionResult?) -> PaneLine? {
        guard let done else { return nil }
        return TagManagerCopy.deleteReceipt(
            name: ask.name, subtreeCount: max(done.tagIDs.count - 1, 0), removed: done.removed
        ).map(PaneLine.receipt)
    }

    /// Both delete doors: the last act's line retires, the ask is read off
    /// the main thread and the one confirm comes up with it; a tag that cannot
    /// be read presents nothing (the model's line says why).
    private func askToDelete(_ tag: Tag) {
        paneLine = nil
        Task { deleteAsk = await tags.deleteAsk(for: tag.id) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            List {
                ForEach(tags.tags, id: \.id) { tag in
                    HStack {
                        Toggle("", isOn: Binding(
                            get: { tags.gatheringChecks.contains(tag.path) },
                            set: { on in tags.setGatheringCheck(tag.path, on) }))
                        .labelsHidden()
                        .toggleStyle(.checkbox)
                        Text(String(repeating: "    ", count: tags.depth(of: tag)) + tag.name)
                        Text(tag.path)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        // VX-1109: the tag's colour door — its
                        // swatch opens the selector; a settled pick writes
                        // this ONE row (`TagColorDoor`).
                        TagColorDoor(tag: tag) { color in
                            Task { await tags.setTagColor(tag.id, color) }
                        }
                        // VX-221: the act's visible door
                        // on every row — quiet, always there; it opens the
                        // same confirm as the context row.
                        Button {
                            askToDelete(tag)
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(.secondary)
                        .help("Delete \u{201C}\(tag.name)\u{201D}\u{2026}")
                        .accessibilityLabel(CapabilityRegistry.capability(.deleteTag).verb)
                    }
                    .contextMenu {
                        Button("New Child Tag…") {
                            newTagParent = tag.id
                            nameField = ""
                            newTagSheet = true
                        }
                        Button("Rename…") {
                            nameField = tag.name
                            renameTarget = tag
                        }
                        Divider()
                        // VX-221: the same act's second door — the same
                        // confirm.
                        Button(CapabilityRegistry.capability(.deleteTag).verb, role: .destructive) {
                            askToDelete(tag)
                        }
                    }
                }
                if tags.tags.isEmpty {
                    Text("No tags yet.").foregroundStyle(.secondary)
                }
            }
            HStack {
                Button("New Tag…") {
                    newTagParent = nil
                    nameField = ""
                    newTagSheet = true
                }
                // VX-840: the sweep's door, counting what it lists, drawn
                // only while the wing has an unused tag (P-2). It opens the
                // sheet; the sheet's button is the confirm.
                if Self.showsSweepDoor(unusedCount: tags.unused.count) {
                    Button(TagManagerCopy.doorLabel(count: tags.unused.count)) {
                        paneLine = nil
                        sweep = Self.selection(for: tags.unused)
                    }
                    .help(TagManagerCopy.doorHelp)
                    .accessibilityLabel(CapabilityRegistry.capability(.deleteUnusedTags).verb)
                }
                Spacer()
                // R30/R37: promote one or SEVERAL tags to a saved GATHERING —
                // AND-joined or OR-joined; the tags stay on the posts. The
                // door names what it mints.
                Button("Make a Gathering…") { promote = tags.gatheringRequest() }
                    .disabled(tags.gatheringChecks.isEmpty)
            }
            if let error = tags.lastError {
                Text(error).font(.caption).alarmVoice()
            }
            // The last act's receipt (muted) or the sweep's refusal (alarm
            // voice). A delete's receipt can name a lane, a gathering and a
            // book, so the line runs to three lines.
            switch paneLine {
            case .receipt(let text):
                Text(text).font(.caption).foregroundStyle(.secondary).lineLimit(3)
            case .refusal(let text):
                Text(text).font(.caption).alarmVoice().lineLimit(2)
            case nil:
                EmptyView()
            }
        }
        .padding(12)
        // VX-840: the wing's unused tags, held only while the pane shows — and,
        // like the list, restarted on a wing switch (the read is per wing).
        .task(id: session.wing.currentID) { await tags.startUnused() }
        // A switch takes the sheet's snapshot (another wing's tags) and the
        // last sweep's words with it — and (VX-889) the Make a Gathering
        // sheet, whose request is the wing it was opened over, and (VX-960)
        // the New Tag ask: neither outlives that wing's showing. (The checks
        // themselves clear when the new wing's listing lands —
        // `TagsViewModel.adopt`.)
        .onChange(of: session.wing.currentID) { _, _ in
            sweep = nil
            paneLine = nil
            promote = nil
            newTagSheet = false
        }
        // …and the vocabulary GROWING retires the words too: an ⌥⌘Z that
        // brought the deleted tags back (or a new tag) makes the receipt
        // stale, while the act's own shrink leaves its receipt standing.
        .onChange(of: tags.tags.count) { before, after in
            if after > before { paneLine = nil }
        }
        .sheet(isPresented: Binding(
            get: { sweep != nil },
            set: { if !$0 { sweep = nil } })
        ) {
            if let current = sweep {
                UnusedTagsSheet(
                    selection: Binding(get: { sweep ?? current }, set: { sweep = $0 }),
                    wingName: tags.shownWing.name,
                    onCancel: { sweep = nil },
                    onDelete: { ids in
                        sweep = nil
                        Task { paneLine = Self.sweepLine(taken: await tags.deleteUnusedTags(ids)) }
                    })
            }
        }
        .alert(newTagParent == nil ? "New Tag" : "New Child Tag", isPresented: $newTagSheet) {
            TextField("Name", text: $nameField)
            Button("Create") {
                let name = nameField
                let parent = newTagParent
                Task { await tags.createTag(parentID: parent, name: name) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(
            "Rename Tag",
            isPresented: Binding(
                get: { renameTarget != nil },
                set: { if !$0 { renameTarget = nil } }),
            presenting: renameTarget
        ) { tag in
            TextField("Name", text: $nameField)
            Button("Rename") {
                let name = nameField
                Task { await tags.renameTag(tag.id, to: name) }
            }
            Button("Cancel", role: .cancel) {}
        }
        // The delete act's ONE confirm, for both its doors, drawn from the ask
        // the door read (`TagDeletion.consequence(_:)`): the subtree goes too
        // and every note loses those tags, then what goes with the tag and
        // whom it stops. The act is undoable — "Undo Delete Tag", ⌥⌘Z — so the
        // confirm never says nothing undoes it. Delete hands the act the same
        // ask's plan; Cancel reads and writes nothing.
        .alert(
            TagDeletion.confirmTitle,
            isPresented: Binding(
                get: { deleteAsk != nil },
                set: { if !$0 { deleteAsk = nil } }),
            presenting: deleteAsk
        ) { ask in
            Button(TagDeletion.confirmVerb, role: .destructive) {
                Task { paneLine = Self.deleteLine(ask, done: await tags.delete(ask)) }
            }
            Button("Cancel", role: .cancel) {}
        } message: { ask in
            Text(TagDeletion.consequence(ask))
        }
        .sheet(item: $promote) { request in
            PromoteTagsSheet(session: session, request: request)
        }
    }
}

/// **VX-840 — the sweep's sheet**: every unused
/// tag of the wing, indented as the manager indents, all checked, the boxes
/// LINKED to `deleteTag`'s subtree reality (`UnusedTagSelection`). Its
/// destructive button IS the one confirm — it names the checked count — and
/// the act is ONE ⌥⌘Z entry, "Delete Unused Tags". A tag a book or gathering
/// names is never listed (`Queries.unusedTags`).
struct UnusedTagsSheet: View {
    @Binding var selection: UnusedTagSelection
    let wingName: String
    let onCancel: () -> Void
    let onDelete: ([String]) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(TagManagerCopy.sheetTitle(wingName: wingName))
                .font(.headline)
                .lineLimit(1)
            Text(TagManagerCopy.sheetLine)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)
            List(selection.rows) { row in
                Toggle(isOn: Binding(
                    get: { selection.isChecked(row.id) },
                    set: { _ in selection.toggle(row.id) })
                ) {
                    HStack {
                        Text(String(repeating: "    ", count: row.depth) + row.name)
                            .lineLimit(1)
                        Text(row.path)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .toggleStyle(.checkbox)
            }
            .frame(minHeight: 200)
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { onCancel() }
                    .keyboardShortcut(.cancelAction)
                Button(TagManagerCopy.confirmVerb(count: selection.checkedCount), role: .destructive) {
                    onDelete(selection.checkedIDs)
                }
                .disabled(selection.checkedCount == 0)
            }
        }
        .padding(16)
        .frame(minWidth: 400)
    }
}

/// R30's face: tags → a saved GATHERING on the Bookcase. AND-joined
/// (`tagsAll`) or OR-joined (`tags`); the promotion LEAVES the tags on the
/// posts (R37 — trivially: nothing here touches applications).
struct PromoteTagsSheet: View {
    let session: AppSession
    /// VX-889: the checked paths AND the wing they were checked in — the
    /// pane's shown wing at the door's press.
    let request: TagsViewModel.GatheringRequest
    private var tagPaths: [String] { request.paths }
    @State private var name = ""
    @State private var joinAll = false
    @State private var error: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Make a Gathering").font(.headline)
            Text("Makes a gathering on the Bookcase that shows every note with these tags \u{2014} it holds none of them. The tags stay on the notes.")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(tagPaths.map { "#\($0)" }.joined(separator: "  "))
                .font(.callout)
            TextField("Gathering name", text: $name)
            if tagPaths.count > 1 {
                Picker("Notes must carry", selection: $joinAll) {
                    Text("any of these tags (OR)").tag(false)
                    Text("all of these tags (AND)").tag(true)
                }
                .pickerStyle(.radioGroup)
            }
            if let error {
                Text(error).font(.caption).alarmVoice()
            }
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                Button("Make Gathering") { promote() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(16)
        .frame(minWidth: 380)
    }

    /// The spec construction is the whole promotion (pinned in
    /// `ShelfAndPaletteTests`): OR → `tags`, AND → `tagsAll` (R30's letter,
    /// the A2 vocabulary).
    static func spec(paths: [String], joinAll: Bool) -> Queries.SmartQuerySpec {
        joinAll
            ? Queries.SmartQuerySpec(tagsAll: paths)
            : Queries.SmartQuerySpec(tags: paths)
    }

    /// **The sheet's mint** (its own function so a pin reaches
    /// the door's real body). It mints IN THE WING THE PANE SHOWED at the
    /// door's press (`request.wingID`, the list's own `shownWing`) — the row
    /// lands on that wing's Bookcase and the rule's paths resolve against that
    /// wing's vocabulary (`createReading`'s v1-draft normalization). ONE value
    /// names the wing for the name guard AND the mint, so they can never
    /// disagree. A wing that died under the sheet refuses `wingNotFound`
    /// (a book is born in a live wing) — it lands nowhere, never silently in
    /// Home.
    @discardableResult
    static func mint(
        _ session: AppSession, request: TagsViewModel.GatheringRequest,
        name bookName: String, joinAll all: Bool
    ) async throws -> Reading {
        let wing = request.wingID
        let querySpec = try spec(paths: request.paths, joinAll: all).encodedJSON()
        return try await session.runner.run { ops in
            // A book-CREATING door with a free-text name carries the same
            // guard the shelf's does, inside the runner closure with the mint
            // — of the wing the mint lands in, the same `wing` (VX-816).
            try ops.assertBookNameIsFree(bookName, inWing: wing)
            return try ops.createReading(
                name: bookName, kind: .gathering, querySpec: querySpec, wingId: wing)
        }
    }

    private func promote() {
        let bookName = name.trimmingCharacters(in: .whitespaces)
        let request = request
        let all = joinAll
        Task {
            do {
                try await Self.mint(session, request: request, name: bookName, joinAll: all)
                dismiss()
            } catch {
                // …and speaks the ops layer's refusal in the app's words
                // rather than dumping the raw enum (the R93 class).
                self.error = OpsRefusalCopy.message(for: error)
            }
        }
    }
}

// MARK: - Acknowledgments (R13p-11's attribution obligation)

/// The dependency notices, verbatim from their checkouts — Zetetic's
/// copyright line and SQLCipher license lead, per the ruling. Functional
/// and honest is the bar here.
private struct AcknowledgmentsPane: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(AcknowledgmentsCopy.intro)
                    .font(.callout)
                ForEach(AcknowledgmentsCopy.all) { notice in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(notice.name)
                            .font(.headline)
                        Text(notice.role)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                        Text(notice.text)
                            .font(.system(size: 11, design: .monospaced))
                            .textSelection(.enabled)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.primary.opacity(0.04)))
                }
            }
            .padding(16)
        }
    }
}
