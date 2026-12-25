//
//  RootView.swift
//  Variorum
//
//  Root chrome: the sidebar (Bookcase · Library · Pool · Snippets ·
//  Archived — AppSpec §12) + the selected traversal in the detail pane,
//  voiced through the token layer. The Bookcase is HOME. Cross-feature
//  routing lives HERE, in composition — plus the shell router's adoption
//  (⌘N/⌘J/⌘K arrive from the menu bar) and the ⌘K palette (R15).
//

import SwiftUI
import VariorumCore

struct RootView: View {
    let session: AppSession
    /// Session services — nil for the first frames until the root `.task`
    /// starts them; the footer appears when ready.
    let services: AppServices?
    /// The app's register of open windows and the ONE
    /// authority on which is key. This window reads two things from it — is
    /// it the key window (the mount gate) and is it the navigation target
    /// (the app-wide broadcasts) — and writes one: its own registration.
    let windows: WindowRegistry
    /// The app's SYSTEM hot keys. This window INSTALLS them —
    /// it is the one place that holds both the app-lifetime centre and the
    /// `openWindow` a summon needs — and installing is idempotent, so a
    /// second window replaces the action with an identical one and asks the
    /// system for nothing more.
    let hotKeys: GlobalHotKeyCenter
    /// Menu-command routing (⌘N/⌘J/⌘K) and this window's WORKSPACE. Owned
    /// per window, never App-level `@State`: an App-level router is shared by
    /// every `WindowGroup` window — one Open strip, one set of histories, one
    /// fold, for all of them.
    @State private var router: ShellRouter
    /// This window's identity in the registry. Minted once per window.
    @State private var windowID = UUID()
    @State private var library: LibraryViewModel
    @State private var tags: TagsViewModel
    @State private var readings: ReadingsViewModel
    @State private var pool: PoolViewModel
    @State private var shelf: ShelfViewModel
    @State private var catalog: LibraryCatalogModel
    @State private var poolPosts: PoolPostsModel
    @State private var palette: PaletteModel
    /// The starred notes and books. STORE state, not window state — it is
    /// synced, so every window shows the same stars; each window observes it
    /// for itself, exactly as it does the library.
    @State private var stars: StarsModel
    /// The sidebar Starred section's BOOK rows' menu brain (`BookRowMenu` —
    /// the Bookcase's menu trimmed of position).
    @State private var starredBookDoors: BookRowDoors
    /// The WINGS (the shared `Core/Views` brain): the Bookcase's switcher and
    /// the note rows' Move/Copy to Wing doors read this one.
    @State private var wings: WingsModel
    @State private var paletteOpen = false
    /// The iCloud Drive offer's brain — made once the services exist; nil
    /// until then and in harness mounts without services.
    @State private var iCloudOffer: ICloudDriveOfferModel?
    /// What's New's ledger (the app delegate's one instance; nil in harness
    /// mounts, which then never auto-show) and this window's sheet.
    let whatsNew: WhatsNewLedger?
    /// VX-468: this process adopted a library through a copy door before this window — the automatic show waits for the
    /// next ordinary launch (`WhatsNewLedger.claimAutoShow(afterAdoption:)`).
    let whatsNewWaits: Bool
    @State private var whatsNewShown = false
    /// The calm-asks scheduler (the app delegate's one instance); this window
    /// registers the backup-folder ask once its services exist.
    let calmAsks: CalmAskScheduler?
    /// The first-open tour offer (R-13s-2) — the app delegate's ONE model
    /// (one per process, every window's Bookcase reads it); nil in harness
    /// mounts, which then draw no offer.
    let tourOffer: TourOfferModel?
    /// VX-307 U2b — the open library's protection faces (the bootstrap's `roadStanding`; nil while no library is open on
    /// the road, and in harness mounts): the card above the quick entry (the twelve words and rule 3's reminder)
    /// and the tour's last card's two asks. The shell renders their views and never holds a sibling's model beyond
    /// handing it down (composition's road).
    let protectionFaces: RoadStandingModel?
    /// The app's ONE MCP door (the app delegate's; nil in harness
    /// mounts, which then draw no share face). This window composes its
    /// `MCPShareRoad` from the door's two narrow gates and presents THE grant
    /// sheet its doors ask for — no feature below ever holds the door.
    let mcp: MCPDoor?
    /// The grant sheet this window is presenting (its road's `open`, ⌥⌘A's
    /// no-history road and the receipts' Change… all land here through
    /// `ShellRouter.mcpGrantRequest`).
    @State private var mcpGrantSheet: MCPGrantOpening?
    /// The ask HER press opened in this window (a pending glyph —
    /// `ShellRouter.mcpAskRequest`); asks never present themselves.
    @State private var mcpAskSheetOpening: MCPAskOpening?
    /// ⌘L's wing switcher while it is up in this window (VX-157).
    @State private var wingSwitcher: WingSwitcherModel?
    /// VX-377 — ⌘K's Move/Copy to Wing selector while it is up in this window.
    @State private var wingDestination: WingDestinationModel?
    /// THE TOUR, while one runs in THIS window (its `engine` is
    /// nil otherwise). Per window by construction (`RootView` is the window);
    /// born at `startTour()`, dropped when the tour finishes or ends. A SLOT
    /// object rather than a bare `@State` engine so the engine's doors can
    /// hold it weakly — a window closed mid-tour leaves no cycle behind.
    @State private var tourSlot = TourSlot()
    // Every Bookcase mount asks for focus through the quick entry's waiting,
    // never-stealing road and stands down while this window's tour runs —
    // `tourRunning` below (VX-332).
    /// **THE SIDEBAR'S NOTE BOX, composed here (U-10).** The focused pane's
    /// book publishes a VALUE and a DOOR; this view builds the box's content —
    /// the facts from the published id, the bar from the editor UNDER THE
    /// CARET (`EditorRouter.editing`, never `active`) — and hands the sidebar
    /// a view to RENDER. The sidebar never constructs or holds the book's or
    /// the editor's view model (CLAUDE.md, Architecture); this composition
    /// is what keeps that true.
    ///
    /// Per WINDOW by construction: `RootView` is the window, exactly as its
    /// `router` is.
    @State private var noteBoxReport: NoteBoxReport?
    @State private var noteBoxDoor: NoteBoxDoor?
    /// **The focused book's mode, as it said it** (the tour reads it: the
    /// Book tab, then Read). Per window; read only through the focused-book
    /// gate (`tourBookMode`).
    @State private var bookModeReport: BookModeReport?

    struct BookModeReport: Equatable {
        let bookID: String
        let mode: BookStructureModel.ViewMode
    }
    @State private var noteBoxFacts = NoteBoxFactsModel()
    /// **VX-141 — the book that has said "no box"** while it was the focused
    /// pane's book (Read, which shows none). Without this the window cannot
    /// tell a book that has not spoken YET — whose slot is held — from one
    /// that has spoken and shows nothing. A book that LEAVES the pane takes
    /// its word with it, so its next visit holds the slot again.
    @State private var noteBoxDeclinedBy: String?

    /// The live voice — tokens + idioms, environment-fed.
    @State private var theme: ThemeStore
    @Environment(\.openSettings) private var openSettings
    @Environment(\.colorScheme) private var scheme
    /// "Open in New Window" on a note row.
    @Environment(\.openWindow) private var openWindow

    /// The note-row door's one body, handed to the three surfaces that
    /// render the note-row menu (the Open strip, the Library catalog, the
    /// Pool) — ONE declaration, three renderers, exactly as `.openBeside`.
    private func openInNewWindow(_ noteID: String) {
        openWindow(id: EditorCommands.noteWindowGroupID, value: noteID)
    }

    /// The quick note's ONE summon, from this window's environment —
    /// used by ⌘K's row (through the shell) and by the system hot key, which
    /// this window installs. `QuickNoteSummon` is the line all four doors
    /// share.
    private func summonQuickNote() {
        QuickNoteSummon.summon { openWindow(id: $0) }
    }

    /// ONE door value, handed to every surface that
    /// renders the star act (the Open strip, the Library catalog, the Pool,
    /// the shelf's book rows) — so the menu's word is derived in one place
    /// and the four cannot drift apart.
    private var starDoor: StarDoor {
        StarDoor(
            isStarred: { stars.isStarred($0) },
            toggle: { target in Task { await stars.toggle(target) } })
    }

    init(
        session: AppSession, services: AppServices? = nil,
        router: ShellRouter = ShellRouter(), windows: WindowRegistry = WindowRegistry(),
        // Defaulted like `windows`, and defaulted to the INERT
        // system — a harness that mounts this view must never ask the real
        // system for her chord (it would fight the running app for it).
        hotKeys: GlobalHotKeyCenter = GlobalHotKeyCenter(system: .inert),
        whatsNew: WhatsNewLedger? = nil,
        whatsNewWaits: Bool = false,
        calmAsks: CalmAskScheduler? = nil,
        tourOffer: TourOfferModel? = nil,
        mcp: MCPDoor? = nil,
        protectionFaces: RoadStandingModel? = nil,
        // VX-823: a pin's road to the window's Library model (the return road
        // through this shell's own arm swap is pinned on it); the app passes
        // nothing and the shell makes its own.
        catalog: LibraryCatalogModel? = nil
    ) {
        self.session = session
        self.services = services
        self.windows = windows
        self.hotKeys = hotKeys
        self.whatsNew = whatsNew
        self.whatsNewWaits = whatsNewWaits
        self.calmAsks = calmAsks
        self.tourOffer = tourOffer
        self.mcp = mcp
        self.protectionFaces = protectionFaces
        _router = State(initialValue: router)
        _library = State(initialValue: LibraryViewModel(session: session))
        _tags = State(initialValue: TagsViewModel(session: session))
        _readings = State(initialValue: ReadingsViewModel(session: session))
        _pool = State(initialValue: PoolViewModel(session: session))
        // The Bookcase is ONE wing's surface — the current one.
        _shelf = State(initialValue: ShelfViewModel(
            session: session, wingID: session.wing.currentID))
        _catalog = State(initialValue: catalog ?? LibraryCatalogModel(session: session))
        _poolPosts = State(initialValue: PoolPostsModel(session: session))
        _palette = State(initialValue: PaletteModel(session: session))
        _stars = State(initialValue: StarsModel(session: session))
        _starredBookDoors = State(initialValue: BookRowDoors(session: session))
        _wings = State(initialValue: WingsModel(session: session))
        _theme = State(initialValue: ThemeStore(session: session))
    }

    /// The `.surface` acts this shell renders (P-1's declared ⇔ rendered
    /// walk): the sidebar toggle (a toolbar door — the split is ours), the
    /// toolbar's "in ‹wing›" label (the wing switcher's door), and ⌘1–⌘9's
    /// wing chord, whose door is this window's key monitor
    /// (`WingNumberKeyMonitor`).
    static let surfaceCapabilities: [CapabilityID] = [.toggleSidebar, .switchWing, .goToWing]

    /// **This window's road to the MCP door** (`MCPShareRoad`): the two gates
    /// read off the door's NARROW observables (so this body re-runs only when
    /// a client is first approved / last un-approved, or the server switch
    /// flips), the AI pair's synced switch off this window's theme store
    /// (VX-934), `open` through the window's own request, and the sheet a
    /// nested host presents itself (Book Settings).
    private var mcpRoad: MCPShareRoad? {
        guard let mcp else { return nil }
        let router = router
        let theme = theme
        return MCPShareRoad(
            canShare: mcp.hasApprovedClient,
            // VX-900: the switch itself — it dims the marks, gates none.
            serverOn: mcp.serverOn,
            // VX-934: her AI-pair switch (synced, this window's theme store) —
            // the shared icon and the Private eye draw only while it is ON.
            aiMarksOn: theme.settings.aiMarks,
            open: { router.mcpGrantRequest = $0 },
            sheet: { opening, done in
                AnyView(MCPGrantSheet(door: mcp, opening: opening, done: done).environment(theme))
            },
            revoke: { await mcp.revokeFromReceipt($0) },
            // A pending glyph's press opens THAT ask's sheet here (her press,
            // never the ask's arrival) — and a host already in a sheet (⌘L's
            // switcher) presents it itself.
            answerAsk: { router.mcpAskRequest = $0 },
            askSheet: { opening in
                AnyView(mcp.ask(opening).map { MCPAskSheet(door: mcp, ask: $0).environment(theme) })
            })
    }

    var body: some View {
        // The flat shell — `ShellSplit` (an HStack, one honest divider), never
        // `NavigationSplitView`, whose Tahoe sidebar is the floating glass
        // pane W8-3 ruled out. The container's reason is in its file header.
        ShellSplit(tokens: theme.tokens(for: scheme), sidebarShown: router.sidebarShown) {
            SidebarView(
                session: session, model: library, pool: pool,
                workspace: router.workspace, stars: stars, starDoor: starDoor,
                bookRowDoors: starredBookDoors,
                // VX-822: the sidebar's search field — its own landing
                // (`takeSidebarQuestion`) into the Library's one search
                // (R-819-3/-4; the F1/F3 resets are the sidebar road's own).
                searchDoor: sidebarSearchDoor,
                selection: selectionBinding,
                onOpenBeside: { router.openBeside(.post($0)) },
                onOpenInNewWindow: openInNewWindow,
                // The rail's marker reads the router's observable mode truth.
                postMode: (session.commandRouter.activeMode ?? .takes).rawValue,
                noteBox: noteBoxView,
                bottom: statusRows,
                // VX-679: the AI section, near the column's bottom.
                footerSection: mcpTrailFooter,
                // VX-425: the note rows' Move/Copy to Wing ▸ doors.
                wings: wings)
        } detail: {
            paneRow
                // The ONE status/refusal presentation — every transient
                // outcome (refusals, undo reports, routed speech) renders
                // HERE, mode- and surface-independent, with the one
                // auto-dismiss policy. Placed by RULE (VX-121): its resting
                // 46 pt, lifted above any band the panes mark as kept clear
                // (the quick-entry bar's), never a per-toast offset.
                .statusToastHost(session.status, tokens: theme.tokens(for: scheme))
        }
        .toolbar {
            // The sidebar's own door, leading — where the split view's
            // button stood; ⌃⌘S is its View-menu twin.
            ToolbarItem(placement: .navigation) {
                Button(WorkspaceNaming.toggleSidebarVerb, systemImage: "sidebar.leading") {
                    router.sidebarShown.toggle()
                }
                .help("\(WorkspaceNaming.toggleSidebarVerb) (\u{2303}\u{2318}S)")
            }
            ToolbarItem(placement: .navigation) {
                Button("New Note", systemImage: "square.and.pencil") {
                    Task {
                        if let id = await library.createPost() {
                            adopt(.post(id), in: router.workspace.focusedPane)
                        }
                    }
                }
            // VX-426: the hover says ⌘N's own words — the sidebar toggle's shape.
                .help(CapabilityRegistry.capability(.newPost).menuTitle())
            }
            // The "in ‹wing›" label (VX-644): THIS button mints into the
            // current wing on every surface, so the wing it lands in sits
            // beside it — the quick-entry bars' words and hover (one
            // vocabulary), from the shell's one wing (it follows the focused
            // note). The label IS the wing switcher's door — a plain-styled
            // voiced word (the chrome vocabulary's quiet role) whose press is
            // ⌘L's own act in this window (`ShellActions.openWingSwitcher` —
            // the sheet, or ⌘L's one-wing note spoken). No glass button
            // behind it.
            ToolbarItem(placement: .navigation) {
                let tokens = theme.tokens(for: scheme)
                WingToolbarSlot(sidebarShown: router.sidebarShown) { wordsMaxWidth in
                    Button {
                        ShellActions(session: session, shell: router).openWingSwitcher()
                    } label: {
                        WingMarquee(
                            words: tokens.chromeLabel(QuickEntryCopy.wingLabel(wings.currentName)),
                            maxWidth: wordsMaxWidth)
                            .font(tokens.small)
                            .foregroundStyle(tokens.muted)
                            .lineLimit(1)
                    }
                    .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
                    .help(QuickEntryCopy.wingHelp(wings.currentName))
                }
            }
            .sharedBackgroundVisibility(.hidden)
        }
        // WT-4: the word across the top of the detail pane is the WINDOW
        // TITLE, drawn in a band (MEASURED — the sidebar `Section` header
        // renders nothing at all on macOS 26). Removing the title takes the
        // word and its divider, so the pane's own chrome is the topmost thing
        // in the detail; the shell's `.windowToolbarStyle(.unifiedCompact)`
        // keeps the toolbar row short (`VariorumApp` records the two
        // attempts measured and rejected, `.ignoresSafeArea` among them).
        .toolbar(removing: .title)
        // The tour's cards over the whole window (never a dim —
        // R-13s-12) and its spotlight in every door's environment (nil, and
        // so inert, whenever no tour runs).
        .tourLayer(tourSlot.engine, sources: tourSources, endLibrary: tourEndLibrary)
        .environment(theme)
        // The shared wings model reaches the note ▾ menus (both
        // bars render the cross-wing doors) without threading it through
        // every pane — the theme store's own road; consumers read it optional.
        .environment(wings)
        // AppKit's own key events, reported to the registry —
        // the ONE place key-ness is decided (and it is sticky there: a
        // resign never un-keys, so ⌘-tabbing to another app does not tear
        // this window's live surface down).
        .background {
            WindowKeyReporter(
                onWindow: { windows.attach($0, to: windowID) },
                onKey: { windows.noteKey(windowID) })
        }
        // VX-560: ⌘← / ⌘→ are Back and Forward in this window
        // while no text holds the keyboard (in text they stay line start/end)
        // — the registry's acts, or their declared refusal spoken.
        .background {
            BrowserNavKeyMonitor { direction in
                Self.navigate(direction, session: session, router: router)
            }
        }
        // VX-824: ⌘1–⌘9 go to wing N, landing on its
        // Bookcase, while no note holds the keys (inside a note they stay the
        // mode row) — the chord's refusal spoken where no wing answers.
        .background {
            WingNumberKeyMonitor { event, window in
                Self.wingNumberKey(event, window: window, session: session, wings: wings)
            }
        }
        .sheet(isPresented: $paletteOpen) {
            paletteComposition(deferPick: nil)
        }
        // THE iCLOUD DRIVE OFFER's sheet. It never opens at the first backup
        // run (no first-open greeting — R-13r-12); the ask is the calm-asks
        // cadence's OFFER toast — from the 5th day of use, once the library
        // holds her own writing, never on the update ask's day — whose Set Up…
        // opens this sheet and whose Not Now is the existing mark.
        .task(id: services != nil) {
            guard let services, iCloudOffer == nil else { return }
            let offer = ICloudDriveOfferModel(
                leaves: .live(services: services, posture: { [protectionFaces] in protectionFaces?.posture }))
            iCloudOffer = offer
            guard let calmAsks else { return }
            let ownWriting = OwnWritingProbe(session: session)
            let status = session.status
            calmAsks.register(.init(
                id: CalmAskScheduler.AskID.backupFolder, rank: 1,
                fromDay: calmAsks.numbers.backupAskFromDay,
                maxShows: 2, returnsAfterDays: calmAsks.numbers.backupReturnsAfterDays,
                host: windowID,
                wantsAsking: { [weak offer] in
                    guard let offer, offer.stillWantsAsking() else { return false }
                    return await ownWriting.holdsOwnWriting()
                },
                present: { [weak offer] in
                    guard let offer else { return }
                    status.offer(
                        CalmAskCopy.backupQuestion,
                        action: .init(label: CalmAskCopy.backupSetUpDoor) { offer.openSheet() },
                        secondary: .init(label: CalmAskCopy.backupNotNowDoor) { offer.notNow() })
                }))
        }
        .sheet(isPresented: Binding(
            get: { iCloudOffer?.isDue ?? false },
            set: { shown in if !shown { iCloudOffer?.notNow() } })
        ) {
            if let iCloudOffer { ICloudDriveOfferSheet(model: iCloudOffer) }
        }
        // WHAT'S NEW: once after a version CHANGE (the ledger's
        // launch decision; the first window to appear claims it), and on
        // demand from Help ▸ What's New. The sheet settles the version the
        // moment it is actually on screen, so a sheet that never appeared
        // (another sheet held the window) is not marked seen.
        .sheet(isPresented: $whatsNewShown) {
            WhatsNewSheet(
                version: WhatsNewLedger.thisAppsVersion,
                notes: ReleaseNotes.source(for: WhatsNewLedger.thisAppsVersion),
                onClose: { whatsNewShown = false })
                .environment(theme)
                .onAppear { whatsNew?.markShown() }
        }
        // THE GRANT SHEET, opened from a place in this window (a
        // row menu, the bulk bar, a popover's Change…, ⌥⌘A's no-history road,
        // a receipt's Change…). One request, one sheet.
        .sheet(item: $mcpGrantSheet) { opening in
            if let mcp {
                MCPGrantSheet(door: mcp, opening: opening) { mcpGrantSheet = nil }
                    .environment(theme)
                    .environment(\.mcpShareRoad, mcpRoad)
            }
        }
        .onChange(of: router.mcpGrantRequest) { _, request in
            guard let request else { return }
            mcpGrantSheet = request
            router.mcpGrantRequest = nil
        }
        // THE ASK her press opened here (a pending glyph), presented while it
        // still waits. Nothing else opens it — asks never present themselves.
        .mcpAskSheet(door: mcp, opening: $mcpAskSheetOpening, theme: theme)
        .onChange(of: router.mcpAskRequest) { _, request in
            guard let request else { return }
            // W-UX-1: THE raise waiting now — a later equal raise is never it.
            mcpAskSheetOpening = mcp?.opening(request)
            router.mcpAskRequest = nil
        }
        // ⌘L, THE WING SWITCHER (VX-157): opened in this window
        // by the menu's request; while it is up, the same request (the menu's
        // ⌘L before the sheet's monitor took the key) CYCLES it.
        .sheet(item: $wingSwitcher) { model in
            WingSwitcherSheet(
                model: model, tokens: theme.tokens(for: scheme),
                close: { wingSwitcher = nil })
                .environment(theme)
                .environment(\.mcpShareRoad, mcpRoad)
                .environment(\.mcpAskBoard, mcp?.askBoard ?? .empty)
        }
        .onChange(of: router.wingSwitcherRequested) { _, requested in
            guard requested else { return }
            router.wingSwitcherRequested = false
            if let open = wingSwitcher {
                open.tapL()
            } else {
                wingSwitcher = WingSwitcherModel(wings: wings)
            }
        }
        // VX-377 — ⌘K's MOVE / COPY TO WING: the keyboard wing selector, opened
        // in this window by the palette row's request; the model resolves the
        // note or book (or says why it can't — a race), and its choice runs the
        // shared acts and their confirms.
        .sheet(item: $wingDestination) { model in
            WingDestinationSheet(
                model: model, tokens: theme.tokens(for: scheme),
                close: { wingDestination = nil })
                .environment(theme)
        }
        .onChange(of: router.wingDestinationRequest) { _, request in
            guard let request else { return }
            router.wingDestinationRequest = nil
            Task { @MainActor in
                wingDestination = await WingDestinationModel.open(request, wings: wings, session: session)
            }
        }
        .environment(\.mcpShareRoad, mcpRoad)
        // The waiting asks, keyed by target — every pending glyph
        // in this window reads it (the door's ONE projection, P-4).
        .environment(\.mcpAskBoard, mcp?.askBoard ?? .empty)
        // VX-1109: the wing's live tag colours — every tag pill in this window
        // wears a colour chosen in Settings at once, one-shot rows included.
        .environment(\.tagColorBook, tags.colorBook)
        // VX-1041: the wing switchers' "All wings" — this window's Library.
        .environment(\.allWingsDoor, allWingsDoor)
        .workingCopyExport(session: session, router: router, windowID: windowID, theme: theme)
        .publishing(session: session, router: router, windowID: windowID, theme: theme)
        .onChange(of: router.whatsNewRequested) { _, requested in
            guard requested else { return }
            whatsNewShown = true
            router.whatsNewRequested = false
        }
        // Help ▸ Take the Tour: the same one entry the offer card's "yes"
        // calls.
        .onChange(of: router.tourRequested) { _, requested in
            guard requested else { return }
            router.tourRequested = false
            startTour()
        }
        .onChange(of: router.pendingSelection) { _, pending in
            guard let pending else { return }
            adopt(pending, in: router.workspace.focusedPane)
            router.pendingSelection = nil
        }
        // ONE place records that a navigation happened — every door in the
        // app already funnels through this selection (shelf, library, pool,
        // ⌘K, a book's open-post broadcast, Compare's click-through, the Open
        // strip itself), so the history and the Open list are complete by
        // construction rather than by instrumenting each door. P-4 exactly:
        // the doors name a destination, the shell decides what it means.
        .onChange(of: selection) { _, current in
            guard let current else { return }
            router.workspace.visit(current)
        }
        // Surfaces hand the shell a post to open (R67 — the chip's "Open the
        // Copy", and any minted-post moment).
        .onReceive(NotificationCenter.default.publisher(for: .variorumOpenPost)) { note in
            guard let id = note.userInfo?["postID"] as? String, claimBroadcast() else { return }
            router.pendingSelection = .post(id)
        }
        // R-440-2: a door names a saved moment to open FULL SIZE — its own
        // destination, never the editor (`NoteVersionPage`).
        .onReceive(NotificationCenter.default.publisher(for: .variorumOpenNoteVersion)) { note in
            guard let versionID = note.userInfo?["versionID"] as? String,
                  let noteID = note.userInfo?["noteID"] as? String,
                  claimBroadcast()
            else { return }
            router.pendingSelection = .noteVersion(versionID, of: noteID)
        }
        // THE ASCENT: the membership chip names a book and a post; the SHELL
        // decides that this means "navigate to the book, and hand it the post
        // to land on" (P-4).
        .onReceive(
            NotificationCenter.default.publisher(for: .variorumOpenBookAtPost)
        ) { note in
            guard let bookID = note.userInfo?["bookID"] as? String,
                  let postID = note.userInfo?["postID"] as? String,
                  claimBroadcast()
            else { return }
            openBook(bookID, at: postID, in: router.workspace.focusedPane)
        }
        // **THE NAVIGATE-AWAY covers EVERY pane and window showing the
        // note.** So this listener deliberately does NOT `claimBroadcast()`,
        // which every other app-wide notification here does: those are
        // NAVIGATIONS and exactly one window should perform them, while this
        // is a FACT each window must act on for its own panes. A second window
        // left standing on a tombstone is the failure this exists to prevent.
        .onReceive(NotificationCenter.default.publisher(for: .variorumNotesDeleted)) { note in
            guard let ids = note.userInfo?["postIDs"] as? [String] else { return }
            router.workspace.notesDeleted(ids)
        }
        .onChange(of: router.paletteRequested) { _, requested in
            guard requested else { return }
            router.paletteRequested = false
            adoptPaletteRequest()
        }
        // ⌘K's quick-note row. The pad is a singleton
        // window, so this opens the same one the menu-bar extra, ⌘⇧N and
        // the File-menu item open.
        .onChange(of: router.quickNoteRequested) { _, requested in
            guard requested else { return }
            summonQuickNote()
            router.quickNoteRequested = false
        }
        // The voice's text-surface half. The typography adoption lives in
        // `ThemeStore.start`, where the settings land — a view noticing a
        // change is one turn late and never fires at all when the loaded value
        // equals the default, and `SurfaceSizeMemory`'s records carry the type
        // they were measured in. What stays here is the markdown palette,
        // which depends on the color SCHEME too (the hook below) and so is
        // this view's question.
        .onChange(of: theme.settings) { _, _ in
            adoptMarkdownPalette()
        }
        // The markdown face's palette follows the voice AND
        // the appearance — the second is why it needs its own hook (the
        // settings value does not move when the Mac switches to dark).
        .onChange(of: scheme) { _, _ in adoptMarkdownPalette() }
        // The note box's facts — one read per selection (and one more when a
        // note stops being live), never an observation.
        .task(id: noteBoxFactsKey) {
            await noteBoxFacts.load(session: session, postID: noteBoxReport?.state.postID)
        }
        .shellConfirmAlert(router)
        // Help ▸ Send Feedback…'s pre-draft choice, asked of this window.
        .supportChoiceAlert(router.supportChoice)
        .task { await theme.start() }
        // VX-139: the first full shell restores the remembered Open strip —
        // at launch AND after every relock (the lock screen replaces this
        // view; the claim is per shell and the departing claimant releases
        // below, so the post-unlock shell restores the strip she just had).
        // Never under the test host: a suite mounting this shell must not
        // claim the launch or touch the dev app's real defaults (the model's
        // suites inject their own domains directly).
        .task {
            guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil
            else { return }
            await router.workspace.restoreRememberedOpenNotes(session: session)
        }
        .onDisappear { router.workspace.releaseOpenNotesClaimIfHeld() }
        // The wing is part of every scoped read's question, so a
        // switch restarts them (snippets — `pool` — are one shared room).
        .task(id: session.wing.currentID) { await library.start() }
        .task { await library.startJournal() }
        .task(id: session.wing.currentID) { await tags.start() }
        .task(id: session.wing.currentID) { await readings.start() }
        .task { await pool.start() }
        .task(id: session.wing.currentID) { await stars.start() }
        .task { await wings.track() }
        // VX-268: who reaches each wing — the switcher's rows (⌘L, the ▾ menu).
        .task { await wings.watchSharing() }
        .onChange(of: session.wing.currentID) { _, wing in
            shelf = ShelfViewModel(session: session, wingID: wing)
        }
        .onAppear {
            windows.register(windowID, router: router, kind: .full)
            wirePaletteCommands()
            wireWorkspace()
            adoptMarkdownPalette()
#if DEBUG
            publishBlockNamingDoor()
#endif
            // Ask the system for ⌃⌥⌘N. Here because this is
            // the one place holding BOTH the app-lifetime centre and the
            // `openWindow` a summon needs; idempotent, so the second window
            // asks for nothing new. The captured action outlives this window
            // deliberately — she can close every window and the pad still
            // answers her chord (the menu-bar extra's own promise).
            hotKeys.install { _ in summonQuickNote() }
            // The version-change show, claimed once per process (it waits after an adoption — VX-468).
            if whatsNew?.claimAutoShow(afterAdoption: whatsNewWaits) == true { whatsNewShown = true }
        }
        .onDisappear {
            windows.unregister(windowID)
#if DEBUG
            // This shell's own registration goes with this shell.
            ShellRouter.releaseBlockNamingDoor(owner: windowID)
            // …and so do its pane seams, under the same name.
            SeamGeometry.release(owner: windowID)
#endif
            // Closing the window is a leaving for every note its
            // panes were showing.
            SavepointOnLeave.windowClosing(workspace: router.workspace, session: session)
            // This window's backup-ask registration goes with it
            // (another window's is never touched).
            calmAsks?.unregister(id: CalmAskScheduler.AskID.backupFolder, host: windowID)
        }
    }

    /// **The AI section** (VX-679): the door's session trail as the
    /// sidebar's "From ‹client› · N" section, composed HERE and rendered by the
    /// column (`SidebarView.FooterSection` — the sidebar never holds the door).
    /// Its closures are read inside the column's own body, so a trail change
    /// re-renders the column, never this root. nil without a door (a harness).
    private var mcpTrailFooter: SidebarView.FooterSection? {
        guard let mcp else { return nil }
        let theme = theme
        // VX-874: the fit test counts what the section DRAWS under the trail
        // dial (notices off: the asks alone; fully off: nothing — the section
        // and its separator gone), read inside the column's body.
        return SidebarView.FooterSection(
            rows: { mcp.trail.trail.drawnRowCount(showing: mcp.trailDial) },
            headers: { mcp.trail.trail.groups(showing: mcp.trailDial).count },
            content: { rowHeight in
                AnyView(MCPTrailSection(door: mcp, rowHeight: rowHeight).environment(theme))
            })
    }

    /// The sidebar column's BOTTOM — the bottom-left family: the sync row.
    /// The flat column carries it as its own last region, on the column's
    /// opaque voiced `room`. nil until the services exist.
    private var statusRows: AnyView? {
        guard let services else { return nil }
        let tokens = theme.tokens(for: scheme)
        return AnyView(
            VStack(alignment: .leading, spacing: 0) {
                // VX-218: the family's words sit on the column's own content
                // edge — where every row and header above them sits
                // (`SidebarLayout.contentInset`) — never 6 pt from the
                // window's rounded corner.
                SyncStatusRow(services: services)
                    .padding(.horizontal, SidebarLayout.contentInset)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tokens.room))
    }

    /// Keep the markdown face's two colors on the current
    /// voice + appearance. The full-document editor's chrome application sets
    /// the same value; both writers resolve from the same tokens, so a surface
    /// created before either one still materializes in the right register.
    private func adoptMarkdownPalette() {
        MarkdownStyling.palette = MarkdownStyling.Palette(tokens: theme.tokens(for: scheme))
    }

    /// Whether THIS window mounts the live surface: the pane
    /// rule, gated on the window being key. Sticky key-ness, so an app
    /// switch changes nothing (`WindowRegistry`).
    private var windowIsKey: Bool { windows.isKey(windowID) }

    /// **Who acts on an app-wide navigation broadcast.** Those notifications
    /// (`.variorumOpenPost`, `.variorumOpenBookAtPost`) reach every window
    /// that listens, so with a
    /// second window on screen ONE click would navigate both — P-4's own
    /// class, arriving the moment windows do. The registry names a single
    /// target: the key window when it can navigate, otherwise the most
    /// recently key FULL window (a note-only window navigates nowhere, so
    /// making the rule "is key" would have turned a book link clicked there
    /// into a dead door — exactly what W20 exists to kill).
    ///
    /// A window that acts while it is NOT the one she is looking at raises
    /// itself, so the thing she asked for arrives in front of her.
    private func claimBroadcast() -> Bool {
        guard windows.isNavigationTarget(windowID) else { return false }
        if !windowIsKey { windows.bringForward(windowID) }
        return true
    }

    /// The navigation core's two wirings, both idempotent.
    ///
    /// (1) The registry context reads THIS window's workspace — the
    /// workspace is per-window state and the command router is the app's,
    /// so a closure is what keeps the two straight (the `undoAvailable`
    /// idiom); the focused-window refinement lives here and nowhere else.
    /// (2) The pane's history is SEEDED with what it is already showing,
    /// because `onChange` never fires for an initial value — and without
    /// the seed the first click out of the shelf would push nothing, so the
    /// very first back chip she could want would be the one that never
    /// appeared.
    private func wireWorkspace() {
        // The closures read the KEY WINDOW's workspace through the registry,
        // never this window's: the `CommandRouter` is the APP's, so a closure
        // over this window would let the last window to appear win every gate
        // — Back, Forward and ⌘⇧n answering for a window she is not in.
        // Reading the registry makes this wiring IDEMPOTENT across windows:
        // whoever runs it last installs the same closures.
        let windows = self.windows
        session.commandRouter.openNoteCount = {
            windows.activeRouter?.workspace.openNotes.ids.count ?? 0
        }
        session.commandRouter.canNavigateBack = {
            windows.activeRouter?.workspace.history().canGoBack ?? false
        }
        session.commandRouter.canNavigateForward = {
            windows.activeRouter?.workspace.history().canGoForward ?? false
        }
        // The split's two facts, and the router's own voice. `history()`
        // defaults to the FOCUSED pane, so the two navigation closures above
        // are focus-aware.
        session.commandRouter.paneCount = { windows.activeRouter?.workspace.panes.count ?? 1 }
        session.commandRouter.canOpenBeside = {
            windows.activeRouter?.workspace.openBesideCandidate != nil
        }
        // ⌘K's Toggle Star gate — is the key window's
        // focused pane showing a thing a star can point at?
        session.commandRouter.canStarCurrent = {
            StarTargeting.target(for: windows.activeRouter?.workspace.focusedSelection) != nil
        }
        // VX-287: Close Note's gate — is the key window's
        // focused pane showing a note it can close?
        session.commandRouter.focusedPaneShowsNote = {
            windows.activeRouter?.workspace.closeNoteTarget != nil
        }
        // VX-570: ⌥⌘N's gate — is the key window's focused
        // pane showing a book (any book mode)?
        session.commandRouter.focusedPaneShowsBook = {
            if case .reading = windows.activeRouter?.workspace.focusedSelection { return true }
            return false
        }
        // The key window's kind — the sidebar toggle's gate, a registry fact
        // the View-menu item reads back.
        session.commandRouter.windowKind = { windows.activeWindowKind }
        // The window whose surfaces are live — the one a take panel attaches
        // in, so only that window's ⌘K reaches it (A-982-9).
        session.commandRouter.activeWindowID = { windows.activeWindowID }
        // The first-edit note names its target
        // book by the chooser's own order, and that order floats what she
        // has visited — which lives per window, so it reads the key one too.
        session.recentBookIDs = { windows.activeRouter?.workspace.recentBookIDs ?? [] }
        let status = session.status
        router.refuse = { status.refuse($0) }
        // THIS window's workspace raises its departures to the
        // session's one savepoint entry. Per-window (unlike the gates above,
        // which read the key window through the registry) because leaving is
        // a fact about the panes that just changed, not about focus.
        SavepointOnLeave.wire(workspace: router.workspace, session: session)
        // THIS window's focused subject — an open, or a focus move between
        // its panes — carries the app's one wing with it (the cross-wing
        // follow; the receipt "Now in X").
        WingFollow.wire(workspace: router.workspace, session: session)
        // VX-833: THIS window's deliberate wing switches land on the Bookcase.
        Self.wireWingLanding(wings: wings, router: router)
        // VX-1041: …and end THIS window's All Wings Library.
        Self.wireAllWings(wings: wings, catalog: catalog)
        router.workspace.visit(selection ?? .shelf)
    }

    /// **What this window's wing switches do to its All Wings Library**
    /// (P-1086-A-6): any deliberate switch (the ▾ list, ⌘L, ⌘1–⌘9,
    /// a cycle — `WingsModel.goTo`) ends it, and the Library masthead's word,
    /// pressed while it reads "All wings", returns the Library to the wing she
    /// stands in and moves her nowhere; once the store holds Home alone the
    /// pick is let go, so a wing made later never brings it back. The
    /// cross-wing follow after opening a row never passes here. Static so a
    /// pin drives exactly what the window wires.
    static func wireAllWings(wings: WingsModel, catalog: LibraryCatalogModel) {
        wings.deliberateSwitchMade = { [weak catalog] in _ = catalog?.leaveAllWings() }
        wings.libraryWordLeavesAllWings = { [weak catalog] in catalog?.leaveAllWings() ?? false }
        wings.onlyHomeLeft = { [weak catalog] in _ = catalog?.leaveAllWings() }
    }

    /// **This window's All Wings Library door** (P-1086-A-5) — the
    /// masthead ▾ list's last entry on both hosts: the Library shows every
    /// wing taking part, in place where the focused pane shows the Library,
    /// else the focused pane opens the Library in it. The standing wing does
    /// not move.
    private var allWingsDoor: AllWingsDoor {
        AllWingsDoor(isShowing: catalog.showsAllWings) { [self] in
            catalog.showAllWings()
            if router.workspace.focusedSelection != .library {
                adopt(.library, in: router.workspace.focusedPane)
            }
        }
    }

    /// **Where this window's deliberate wing switch lands — the Bookcase,
    /// always** (VX-833): the wings model's one deliberate road
    /// (`WingsModel.goTo`) asks, and the shell's ONE request road answers —
    /// `pendingSelection = .shelf`, adopted into the focused pane exactly as
    /// ⌥⌘[ / ⌘⇧n's destinations are (P-4: the model names the moment, the
    /// shell decides what it means). Per window: the model and the router are
    /// this window's. Static so a pin drives exactly what the window wires.
    static func wireWingLanding(wings: WingsModel, router: ShellRouter) {
        wings.landInBookcase = { [weak router] in
            router?.pendingSelection = .shelf
        }
    }

    /// **VX-824 — ⌘1–⌘9's act** (the `WingNumberKeyMonitor`'s): the registry's
    /// gate (`.goToWing` — no note detail in the focused pane: the mode row's
    /// place), the window's keyboard holder (Q-B1 (a)), the switcher's order —
    /// one pure decision, answered by the wings model (the deliberate road, or
    /// the spoken refusal). Returns whether the key was the chord's. Static so
    /// a pin drives exactly what the key runs (`navigate`'s precedent).
    static func wingNumberKey(
        _ event: NSEvent, window: NSWindow, session: AppSession, wings: WingsModel
    ) -> Bool {
        wings.answer(WingNumberKeys.decision(
            for: event, available: session.commandRouter.isEnabled(.goToWing),
            responder: window.firstResponder, wings: wings.switcherRows))
    }

    // MARK: - Selection, per pane

    /// What the FOCUSED pane shows. The sidebar binds to this, so a sidebar
    /// click targets the focused pane by construction and the ONE recording
    /// point (`.onChange(of: selection)`) stays complete without knowing
    /// panes exist.
    private var selection: SidebarSelection? { router.workspace.focusedSelection }

    private var selectionBinding: Binding<SidebarSelection?> {
        Binding(
            get: { router.workspace.selections[router.workspace.focusedPane] },
            set: { picked in
                guard let picked else { return }
                adopt(picked, in: router.workspace.focusedPane)
            })
    }

    /// **VX-560 — ⌘← / ⌘→'s act** (the `BrowserNavKeyMonitor`'s): the pane's
    /// Back or Forward — the menu items' own calls — where the registry says
    /// the act can go, else its declared refusal SPOKEN (a door that did
    /// nothing speaks; a grey menu item would have swallowed the key). Static
    /// so a pin drives exactly what the key runs.
    static func navigate(
        _ direction: BrowserNavKeys.Direction, session: AppSession, router: ShellRouter
    ) {
        let act = direction.capability
        guard session.commandRouter.isEnabled(act) else {
            session.status.refuse(CapabilityRegistry.capability(act).unavailableNote)
            return
        }
        switch direction {
        case .back: router.goBack()
        case .forward: router.goForward()
        }
    }

    /// The ONE door a destination enters a pane through — so the rule that a
    /// split never shows one note twice cannot be bypassed by adding a door,
    /// and is spoken in one voice wherever it fires.
    private func adopt(
        _ destination: SidebarSelection, in pane: PaneID, landing blockID: String? = nil,
        offset offsetInBlock: Int? = nil, find: EditorFindSeed? = nil, mode: PostMode? = nil
    ) {
        // **A navigation expires a parked block landing and installs the one
        // it names — in ONE statement** (`ShellRouter.adopt`, where `park` is
        // private, so no door can park without navigating). Every ordinary
        // door lands here — `openHere`, the sidebar's own binding, ⌘K's rows,
        // the back/forward chips, the open-post broadcast — and none of them
        // names a block, so the park must not outlive them. The shell keeps
        // the outcome: saying the same-note refusal out loud is the shell's
        // job, not the router's (P-4).
        switch router.adopt(
            destination, in: pane, landing: blockID, offset: offsetInBlock, find: find,
            mode: mode) {
        case .adopted:
            break
        case .focusedExistingPane:
            session.status.refuse(
                WorkspaceNaming.sameNoteNote(router.workspace.label(for: destination)))
        }
    }

    /// A navigation door belonging to a particular pane: it focuses that
    /// pane and navigates it in one click, which is how a row click inside
    /// an UNFOCUSED list pane does the obvious thing.
    private func opener(_ pane: PaneID) -> (SidebarSelection) -> Void {
        // A list-row door names NO block, and says so through the one road
        // that knows how to write that (`open`'s nil).
        { destination in open(destination, blockID: nil, in: pane) }
    }

    // MARK: - The sidebar's note box (U-10)

    /// A book's publication, adopted for THIS window.
    ///
    /// A CLEAR is stamped with its publisher, and applies only when the box
    /// standing is that publisher's: SwiftUI mounts an arriving `.id` before
    /// it unmounts the departing one, so an unstamped clear would erase the
    /// box the next book just filled. A REPORT always wins — the focused
    /// pane's book is the only one that publishes a non-nil one (its own
    /// `paneFocused` gate), and `noteBoxView` re-checks against the focused
    /// pane's selection anyway, so nothing stale can reach the column.
    private func adoptNoteBox(
        _ bookID: String, _ report: NoteBoxReport?, _ door: NoteBoxDoor?
    ) {
        // VX-141: a nil from the book the focused pane SHOWS is its "no box"
        // word (Read); a nil from any other book is a departure (its
        // `.onDisappear`, or a pane that lost focus) and clears that book's
        // word. A report is always a "yes".
        if report == nil {
            if focusedReadingID == bookID {
                noteBoxDeclinedBy = bookID
            } else if noteBoxDeclinedBy == bookID {
                noteBoxDeclinedBy = nil
            }
        } else if noteBoxDeclinedBy == bookID {
            noteBoxDeclinedBy = nil
        }
        if report == nil, noteBoxReport != nil, noteBoxReport?.readingID != bookID {
            return
        }
        noteBoxReport = report
        noteBoxDoor = door
    }

    /// The book the FOCUSED pane is showing, if it is showing one.
    private var focusedReadingID: String? {
        guard case .reading(let showing)? =
                router.workspace.selections[router.workspace.focusedPane]
        else { return nil }
        return showing
    }

    /// The box's content, or nil when no book in an editing mode is showing —
    /// in which case the sidebar's column is exactly what it was.
    private var noteBoxView: AnyView? {
        // THE GATE: the box belongs to the book the FOCUSED pane is showing,
        // and to no other. Derived rather than remembered, so a report left
        // behind by a book that is no longer on screen — a pane switched to
        // the Library, a second window taking key — can never leak into the
        // one column this window has.
        guard let showing = focusedReadingID else { return nil }
        let tokens = theme.tokens(for: scheme)
        guard let report = noteBoxReport, report.readingID == showing else {
            // **THE SLOT IS HELD until the book has spoken** (VX-141). The
            // rail leaves in the very pass the selection changes, but the book
            // publishes its report from its own `.onAppear` — a later pass —
            // so without the hold the column draws a pass with NOTHING in the
            // slot: the rail's group fades, the Open strip starts up, and the
            // box's arrival sends it back down (a visible jump, note → book;
            // book → note never does this — the rail renders in the pass the
            // box leaves). So until the focused book speaks, the slot holds the
            // box's empty face at the rail's height — what an opening book
            // shows anyway — and the real report replaces it in place. A book
            // that has said "no box" (Read) gets none.
            guard noteBoxDeclinedBy != showing else { return nil }
            return AnyView(SidebarNoteBox(
                tokens: tokens, subjectKey: showing, state: .empty,
                identity: nil, facts: nil, caretLabel: nil))
        }
        // THE EDITOR UNDER THE CARET (`EditorRouter.editing` — its own
        // comment carries the measured reason it is not `active`). Gated on
        // the note the BOOK reported besides: an editor left standing on
        // another surface must never lend its doors to this box.
        let live = session.editorRouter.editing
        let barModel = report.state.isLive && live?.postID == report.state.postID
            ? live : nil
        return AnyView(SidebarNoteBox(
            tokens: tokens,
            subjectKey: report.readingID,
            state: report.state,
            identity: report.identity,
            facts: noteBoxFacts.facts(for: report.state.postID),
            // One label, from the bar's own brain (R5-4), so the box's
            // identity line and the bar can never disagree about where the
            // caret is.
            //
            // **A CLOSURE over the LOCAL model, never a value and never
            // `self`.** This body runs inside `ShellSplit`'s sidebar closure,
            // and `caretOrdinal` / `blockCount` are rewritten on every
            // keystroke — reading them HERE would register the shell against
            // the caret, so every keystroke in a book note would re-run the
            // sidebar column and the whole pane row (`BookView.init` minting
            // two view models per pass). The box evaluates the closure inside
            // its own body, so the observation lands on the smallest view in
            // the tree. The capture is the local `model` and it is STRONG: a
            // weak capture would let the where-line silently lose its "block
            // 3/41" in a teardown race, and the closure lives one render of the
            // box.
            caretLabel: barModel.map { model in
                { () -> String? in
                    BlockLineLabel.caret(ordinal: model.caretOrdinal, of: model.blockCount)
                }
            },
            onEditHere: noteBoxDoor?.editHere,
            // The box's book-context remove/release door.
            removeDoor: noteBoxDoor?.removeFromBook.map { (verb: $0.verb, act: $0.act) },
            // VX-304: the box's "open ↗" (every book mode) and the Index's
            // in-place "Takes" — the book's own acts, handed up as closures.
            onOpenInWrite: noteBoxDoor?.openInWrite,
            onOpenTakes: noteBoxDoor?.openTakes,
            bar: barModel.map { AnyView(CommitBar(model: $0, axis: .box)) }))
    }

    /// The facts read's key: the note, and whether it is live. Leaving the
    /// live state re-reads, which is what makes the counts honest again after
    /// a writing burst (the model's header says why they are not observed).
    private var noteBoxFactsKey: String {
        guard let state = noteBoxReport?.state, let postID = state.postID else { return "" }
        return "\(postID)|\(state.isLive)"
    }

    // MARK: - The pane row (W1/A25)

    /// The row NEVER frames itself to the size the `GeometryReader` reports
    /// (R5-5). A child hard-framed to `geo.size` goes stale the moment
    /// anything narrows the detail column mid-animation (a side panel
    /// opening), and the fed-back frame makes SwiftUI dirty its graph on
    /// every pass and ask AppKit for another Update-Constraints-in-Window
    /// pass until AppKit's own feedback guard throws and `_crashOnException`
    /// kills the app. Reading `geo` is fine; feeding it back as a hard frame
    /// is the loop. `.infinity` accepts whatever is proposed THIS pass, so
    /// the row settles in one.
    private var paneRow: some View {
        let panes = router.workspace.panes
        let tokens = theme.tokens(for: scheme)
        return GeometryReader { geo in
            HStack(spacing: 0) {
                let widths = PaneLayout.widths(
                    total: max(geo.size.width - Self.dividerWidth * CGFloat(panes.count - 1), 0),
                    fractions: router.workspace.splitFractions)
                ForEach(Array(panes.enumerated()), id: \.element) { index, pane in
                    if index > 0 {
                        // The divider rides above the host (`zIndex`):
                        // `paneHost` is its later HStack sibling and so
                        // hit-tests above it — without this the grip's right
                        // half is dead over a live editor's I-beam.
                        paneDivider(index: index - 1, rowWidth: geo.size.width, tokens: tokens)
                            .zIndex(1)
                    }
                    paneHost(pane, split: panes.count > 1, tokens: tokens)
                        .frame(width: panes.count > 1 ? widths[index] : nil)
                        .frame(maxWidth: panes.count > 1 ? nil : .infinity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .coordinateSpace(name: Self.paneRowSpace)
    }

    private static let dividerWidth: CGFloat = 1
    private static let paneRowSpace = "variorum-pane-row"

    /// The draggable seam — **the shared one** (`SeamGrip`, `Core/Views`).
    /// Its arithmetic is `PaneLayout`'s (clamped so a drag can never swallow
    /// a pane); its shape is `SeamGrip`'s. `paneHost` is drawn after it in
    /// the row and would take the grip's right half — over a live editor,
    /// the I-beam — hence the row's `zIndex`. **Layout-neutral:**
    /// `SeamGrip`'s own frame is `SeamGrip.lineWidth`, the same 1 pt this
    /// row's width math already subtracts (`Self.dividerWidth`, above).
    private func paneDivider(index: Int, rowWidth: CGFloat, tokens: VoiceTokens) -> some View {
        SeamGrip(
            tokens: tokens,
            space: Self.paneRowSpace,
            onDrag: { location in
                guard rowWidth > 0 else { return }
                router.workspace.setSplitFraction(at: index, to: location.x / rowWidth)
            },
            help: "Drag to resize the panes",
            frameSpace: .named(Self.paneRowSpace),
            onLineFrame: { frame in
                #if DEBUG
                // Registered under THIS window's id (the subject
                // already names this window's router; the owner makes the
                // teardown take only this shell's seams).
                SeamGeometry.recordLine(
                    SeamGeometry.key(
                        Self.paneSeamFamily,
                        subject: Self.paneSeamSubject(router: router, index: index)),
                    frame, owner: windowID)
                #endif
            },
            onGripFrame: { frame in
                #if DEBUG
                SeamGeometry.recordGrip(
                    SeamGeometry.key(
                        Self.paneSeamFamily,
                        subject: Self.paneSeamSubject(router: router, index: index)),
                    frame, owner: windowID)
                #endif
            })
    }

    // MARK: - The tour (R-13s-2)

    /// The offer CARD for the Bookcase's band (VX-559): handed whenever the
    /// app's one model exists, the words card's idiom — the card draws itself
    /// only while the rule has something to say (`TourOffer.line(in:)`: the
    /// offer, then the help-road sentence).
    private var tourOfferCard: AnyView? {
        guard let tourOffer else { return nil }
        return AnyView(TourOfferCard(model: tourOffer, onTakeTour: startTour))
    }

    /// The card above the quick entry for the Bookcase's band (VX-307): the card renders itself only while it has
    /// something to say; its ✕'s toast is a direction on this window's status seam.
    private var wordsBand: AnyView? {
        guard let standing = protectionFaces, let band = standing.band else { return nil }
        let session = session
        return AnyView(WordsBandCard(standing: standing, band: band, direct: { session.status.direct($0) }))
    }

    /// The tour's closing asks (rule 3: the passphrase, then the words — two cards of their own, VX-735): a fresh model
    /// each time the close first shows (nil while no protection faces stand — the cards are skipped).
    private var tourEndLibrary: (@MainActor () -> TourEndLibraryModel)? {
        guard let standing = protectionFaces else { return nil }
        return { TourEndLibraryModel(standing: standing) }
    }

    /// **THE TOUR'S ONE ENTRY** — the offer card's "yes" and Help ▸ Take the
    /// Onboarding Tutorial (through `router.tourRequested`). A start is
    /// ALWAYS step 1 (Q12 — a tour already running starts over; no resume),
    /// on the Bookcase, and the tour's layer releases the window's first
    /// responder the moment it arrives in the window (`TourOverlay` —
    /// otherwise "yes" leaves the caret in the quick entry, where a keystroke
    /// would mint a note). The card steps aside now; the engine retires it at
    /// the end (`TourOfferModel.tourEnded(completed:)` — completed at the end
    /// card, ended by End tour before it, nothing at all if the app quits
    /// mid-way).
    ///
    /// **A missing Prince, or one whose props deletions broke, is mended
    /// first** (R-292-11, R-292-17). When the landmarks find no
    /// seeded book, or find it with its toured chapter gone or no fan left
    /// and a chapter the road can mint back (`TourEngine.restoresLaunchBook`
    /// says exactly when), the start runs the book's own Help ▸ Restore road and
    /// AWAITS it — the door's latch, brain, Welcome arrangement, words and
    /// (absent) undo, all unchanged; only its opening of the book is left out
    /// (`opening: false` — the tour's step 1 stands on the Bookcase, where
    /// step 2 rings the restored row) — then reads the landmarks again. A
    /// refused or failed restore says so in the door's own words and the
    /// tour starts as it always has (no seeded book: "any book"). The window's
    /// place is read when the engine is made, after every await, so the
    /// start's "take her to the Bookcase" judges where she IS.
    private func startTour() {
        let slot = tourSlot
        // A press while a start is on its way is that same start.
        guard !slot.starting else { return }
        slot.starting = true
        tourOffer?.tourStarted()
        let session = session
        let router = router
        let doors = tourDoors
        Task {
            var landmarks = await TourEngine.landmarks(session: session)
            if TourEngine.restoresLaunchBook(
                landmarks: landmarks, wingID: session.wing.currentID,
                store: await TourEngine.launchBookFacts(session: session, landmarks: landmarks)) {
                await ShellActions(session: session, shell: router)
                    .restoreSeededBook(.launchBook, opening: false).value
                landmarks = await TourEngine.landmarks(session: session)
            }
            let place = TourPlaces.place(router.workspace.focusedSelection)
            slot.engine = TourEngine(
                session: session, landmarks: landmarks, facts: Tour.Facts(place: place),
                doors: doors)
            slot.starting = false
        }
    }

    /// What the tour's effects DO in this window — the shell's own roads.
    /// They hold the window's long-lived objects and the slot WEAKLY, never
    /// this view (a captured `RootView` would hold the slot that holds the
    /// engine that holds these closures).
    private var tourDoors: TourEngine.Doors {
        let router = router
        let session = session
        let openSettings = openSettings
        let offer = tourOffer
        let slot = tourSlot
        let pool = poolPosts
        return TourEngine.Doors(
            navigate: { place in
                guard let destination = TourPlaces.selection(place),
                      router.workspace.focusedSelection != destination
                else { return }
                // The ONE adoption door's own road (`adopt` above) — a tour
                // destination never names a block, and the same-note refusal
                // speaks exactly as it does for every other door.
                if case .focusedExistingPane = router.adopt(
                    destination, in: router.workspace.focusedPane) {
                    session.status.refuse(
                        WorkspaceNaming.sameNoteNote(router.workspace.label(for: destination)))
                }
            },
            openFieldGuide: {
                ShellActions(session: session, shell: router).openTutorial()
            },
            recordCompleted: { offer?.tourEnded(completed: true) },
            finished: { [weak slot] completed in
                offer?.tourEnded(completed: completed)
                slot?.engine = nil
            },
            // Leg 3 opens the Pool's "in gatherings" run — the masthead's own
            // "show", on this window's Pool model — so her starred (and so
            // tucked) note is on screen.
            showPoolTucked: { Task { await pool.showTucked() } },
            // THE TUTORIAL WINS BY DRIVING (R-292-11): a note that
            // arrived in a mode its step does not teach in (its remembered
            // Takes or Read, `Tour.drive`) is taken to the step's mode
            // through the roads that already force one — never erasing, the
            // only write being the one every mode switch makes.
            drive: { place, mode in
                guard case .note(let noteID) = place else { return }
                let postMode = TourPlaces.postMode(mode)
                if session.commandRouter.activePostID == noteID {
                    // The note's detail is mounted: the sidebar rail's own act
                    // (`SidebarView.railGroup`), which speaks if it cannot.
                    session.commandRouter.requestMode(postMode, postID: noteID)
                } else if case .focusedExistingPane = router.adopt(
                    .post(noteID), in: router.workspace.focusedPane, mode: postMode) {
                    // Not mounted (yet): the book open door's road (VX-303,
                    // `ShellRouter.ModeLanding`) parks the mode for the mount;
                    // the same-note rule speaks in its one voice.
                    session.status.refuse(
                        WorkspaceNaming.sameNoteNote(router.workspace.label(for: .post(noteID))))
                }
            },
            // Step 3's arrival in the seeded book lands the toured chapter's
            // Outline card through the book's own ASCENT road (`requestReveal`
            // → Outline's landing: the card at the page's top, no focus, no
            // expansion), naming Outline first so a book that arrived in Read is
            // turned to it. Parked only for the book the focused pane SHOWS, so
            // it can never land later on a book she left. Every other anchor has
            // no reveal road.
            reveal: { anchor, place in
                guard case .outlineCard(let noteID) = anchor, case .book(let bookID) = place,
                      router.workspace.focusedSelection == .reading(bookID)
                else { return }
                router.pendingBookAscent = ShellRouter.BookAscent(
                    bookID: bookID, postID: noteID, landsInOutline: true)
            },
            // The leg's Settings stop (R-292-8): Settings ON ITS
            // GENERAL PANE, through the shell's own road (⌘,'s — the scene's
            // `openSettings`), the pane asked for first so a window already up
            // on another pane turns to General (the ⌥⌘, MCP request's shape).
            // Settings is its own window; the tour's card stays in this one.
            openSettings: {
                session.commandRouter.requestGeneralSettings()
                openSettings()
            })
    }

    /// The window's facts, as readers the tour's overlay evaluates in ITS
    /// body (so the caret's observation never lands on this shell's — the
    /// note box's rule). The caret reading is composed HERE: the editor's
    /// model is a sibling feature's, and only the composition root reads it,
    /// handing the tour plain values.
    private var tourSources: TourFactSources {
        let router = router
        let session = session
        let stars = stars
        let bookNoteLive = tourBookNoteLive
        let bookNoteSelected = tourBookNoteSelected
        let bookMode = tourBookMode
        return TourFactSources(
            selection: { router.workspace.focusedSelection },
            noteDetail: {
                (session.commandRouter.activePostID, session.commandRouter.activeMode)
            },
            caret: {
                guard let editor = session.editorRouter.editing else { return nil }
                return TourCaretReading(
                    postID: editor.postID,
                    blockID: editor.caretBlockID,
                    ordinal: editor.caretOrdinal,
                    takeCounts: Dictionary(
                        editor.badges.map { ($0.blockID, $0.variantCount) },
                        uniquingKeysWith: { max($0, $1) }),
                    panelBlockID: editor.fanPanel?.blockID)
            },
            bookNoteLive: { bookNoteLive },
            bookNoteSelected: { bookNoteSelected },
            isStarred: { stars.isStarred(.post($0)) },
            // The focused book's mode and the mounted Lenses board's columns
            // (read in the overlay's body, so the observation lands there).
            bookMode: { bookMode },
            lensBoard: {
                session.commandRouter.lensBoard.map { ($0.postID, $0.columns) }
            },
            // What the closing cards still owe (R-736-5) — the open
            // library's protection faces (read in the overlay's body, so the
            // observation lands there); nil while none stand.
            closingAsks: { [protectionFaces] in protectionFaces.map(TourEndLibraryModel.asks) })
    }

    /// The focused pane's book's mode, in the tour's words: only
    /// the book the focused pane SHOWS (the note box's gate).
    private var tourBookMode: Tour.BookMode? {
        guard let showing = focusedReadingID, let report = bookModeReport,
              report.bookID == showing
        else { return nil }
        return BookView.tourMode(report.mode)
    }

    /// Whether the focused pane's BOOK has its note box live — the "edit
    /// here" door took (the same gate `noteBoxView` draws the box by).
    private var tourBookNoteLive: Bool {
        guard case .reading(let showing)? =
                router.workspace.selections[router.workspace.focusedPane],
              let report = noteBoxReport, report.readingID == showing
        else { return false }
        return report.state.isLive
    }

    /// Whether that box HOLDS a note at all — selected or live (the
    /// edit-here ring exists only then; an empty box re-anchors the ring on
    /// the toured note's Index row).
    private var tourBookNoteSelected: Bool {
        guard case .reading(let showing)? =
                router.workspace.selections[router.workspace.focusedPane],
              let report = noteBoxReport, report.readingID == showing
        else { return false }
        return report.state.postID != nil
    }

    /// The pane seam's family in the shared oracle.
    static let paneSeamFamily = "paneDivider"

    /// The pane seam's SUBJECT — THIS window's router and the seam's index in
    /// its row. The index alone would be `paneDivider|0` for every split in
    /// every suite and every window, so a pin polling for its own seam could
    /// exit on another suite's mounted shell and then compare two windows'
    /// rectangles. The router is per-window `@State`, so its identity is the
    /// window's; the view and the pin both call this one rule.
    static func paneSeamSubject(router: ShellRouter, index: Int) -> String {
        "\(ObjectIdentifier(router))|\(index)"
    }

    private func paneHost(_ pane: PaneID, split: Bool, tokens: VoiceTokens) -> some View {
        // THE MOUNT RULE, consulted as the one fork (with the key-window
        // gate on the same fork): exactly one
        // pane, in exactly one WINDOW, mounts a live surface — an authority
        // owner, a routed-command handler, a live editor. Everything else
        // renders read-cheap, which is why the app-scoped singletons that
        // assume one detail keep being correct with two windows open.
        let live = PaneMount.kind(
            of: pane, focused: router.workspace.focusedPane, windowIsKey: windowIsKey) == .live
        return PaneHost(
            tokens: tokens, session: session, workspace: router.workspace, pane: pane,
            focused: live, split: split,
            onBack: {
                router.workspace.focus(pane)
                router.goBack(in: pane)
            },
            // The → is ⌥⌘]'s face, on the pane it sits above —
            // focus first, exactly as the ← does, so the key and the icon
            // can never act on different panes.
            onForward: {
                router.workspace.focus(pane)
                router.goForward(in: pane)
            },
            onFocus: { router.workspace.focus(pane) },
            // The bar's in-line ascends exactly like the chip's
            // link does — one shell decision, two doors.
            onOpenBook: { bookID, postID in openBook(bookID, at: postID, in: pane) }
        ) {
            paneDetail(router.workspace.selections[pane], pane: pane, live: live)
        }
    }

    /// What ONE pane shows. `live` is `PaneMount`'s verdict: the focused
    /// pane mounts the full surface, the others render read-cheap — a NOTE
    /// as `ReadPostView` (whose standing click-to-focus door migrates the
    /// ring, exactly the Book spread's sibling page), a BOOK through its
    /// own focus authority, and every list surface unchanged, because a
    /// list owns no authority and registers no handler.
    @ViewBuilder
    private func paneDetail(
        _ selection: SidebarSelection?, pane: PaneID, live: Bool
    ) -> some View {
        let openHere = opener(pane)
        switch selection {
        case .shelf, nil:
            ShelfView(
                session: session, model: shelf, readings: readings,
                onOpen: openHere,
                onTodaysEntry: { openToday(in: pane) },
                starDoor: starDoor, wings: wings,
                // The tour offer's CARD — built HERE (composition) and
                // rendered by the Bookcase alone, in its band above the words
                // card.
                offerCard: tourOfferCard,
                wordsBand: wordsBand,
                // VX-332: the Bookcase's quick entry stands down during a tour.
                tourRunning: tourSlot.engine != nil)
                // A new wing is a new board (its tasks restart).
                .id("bookcase-\(shelf.wingID)")
        case .library:
            LibraryCatalogView(
                session: session, model: catalog, library: library, tags: tags,
                onOpen: openHere,
                // A search passage lands at its block with its
                // find seed — the same caret-precise road, one more value.
                onOpenBlock: { picked, blockID, find in
                    open(picked, blockID: blockID, find: find, in: pane)
                },
                onOpenBeside: { router.openBeside(.post($0)) },
                onOpenInNewWindow: openInNewWindow,
                // The panel's book outline opens the book AT a note — the
                // ascent's landing.
                onOpenBook: { bookID, postID in openBook(bookID, at: postID, in: pane) },
                // VX-1074: a chapter row opens the book's Outline at it.
                onOpenChapter: { bookID, sectionID in openBook(bookID, atChapter: sectionID, in: pane) },
                starDoor: starDoor, wings: wings,
                // VX-823: the place the Library remembers is this pane's.
                placeKey: pane.raw)
        case .poolPosts:
            PoolPostsView(
                session: session, model: poolPosts,
                // The PARENT owns the sibling and passes its acts down
                // (CLAUDE.md, Architecture).
                onDuplicateAsVersion: { await library.duplicateAsVersion(postID: $0, tags: $1) },
                onArchive: { await library.archive(postID: $0) },
                readings: readings, tags: tags,
                onOpen: openHere,
                onOpenBeside: { router.openBeside(.post($0)) },
                onOpenInNewWindow: openInNewWindow,
                starDoor: starDoor, wings: wings)
        case .blocks:
            // The Blocks AREA — standalone blocks live and are born here. The
            // door carries its own target — a CARD names its group AND the
            // snippet clicked, so the caret lands in it (the Stage C landing
            // road the Library's block hits use); the header's scope door
            // names the group alone and CLEARS a stale landing, which
            // `openHere` does not.
            BlocksAreaView(session: session, model: pool) { target in
                open(.pool(target.poolID), blockID: target.blockID, in: pane)
            }
        case .post(let postID):
            if live {
                // The mode switcher — Write / Takes / Compare over one post,
                // one store.
                PostDetailView(
                    session: session, postID: postID,
                    initialBlockID: target(for: postID),
                    // VX-303: a book door's caret inside that block — the
                    // same park, spent with it below.
                    initialOffsetInBlock: router.landingOffset(for: postID),
                    initialFind: router.landingFind(for: postID),
                    // VX-303 (R-U1a-2): the mode a book door named — the
                    // same park, spent with it below.
                    initialMode: router.landingMode(for: postID),
                    recentBookIDs: router.workspace.recentBookIDs)
                    // **The park is spent when it lands.** A re-mount is not
                    // a navigation — the shell re-creates this view whenever
                    // the pane stops being live (a split's other pane taking
                    // focus, a second window becoming key) — so an unspent
                    // park would re-throw her to the named block instead of
                    // the caret she left.
                    //
                    // `.id` comes LAST in this chain (a few lines down), so it
                    // identifies the `.onAppear` written here and a new
                    // identity re-fires the spend. Moving `.onAppear` AFTER
                    // the `.id` in the source makes it outlive the identity
                    // and it never fires again (measured: the park is then
                    // never spent).
                    .onAppear { router.spendLanding(for: postID) }
                    // A different post — or a NEW landing for this one — is a
                    // different editor. The key is the landing GENERATION, not
                    // the parked block: the mount above SPENDS the park, and
                    // an identity keyed on the block would then change under a
                    // view that has already landed and throw the caret away.
                    .id("\(postID)#\(router.landingGeneration(for: postID))")
            } else {
                readCheapNote(postID, pane: pane)
            }
        case .tag(let tagID):
            FolderView(session: session, tagID: tagID) { postID in
                openHere(.post(postID))
            }
            .id(tagID)
        case .reading(let readingID):
            // The book blurs through its OWN single focus authority
            // (`BookViewModel.focusedPostID`) when its pane is not focused —
            // a second reason for one mechanism to answer nil, never a second
            // mechanism.
            BookView(
                session: session, readingID: readingID, paneFocused: live,
                onPaneFocusRequest: { router.workspace.focus(pane) },
                // The ascent's landing, handed to the book it
                // named and to no other.
                revealPostID: router.pendingBookAscent?.bookID == readingID
                    ? router.pendingBookAscent?.postID : nil,
                // The tour's step-3 ascent shows the Outline first
                // (A-292-1); every other ascent leaves the mode alone.
                revealInOutline: router.pendingBookAscent?.bookID == readingID
                    && router.pendingBookAscent?.landsInOutline == true,
                onRevealConsumed: { router.pendingBookAscent = nil },
                // An agent's show / a receipt's "Open ›"
                // at a chapter — parked on the router, handed to its book.
                revealSectionID: router.pendingBookChapter?.bookID == readingID
                    ? router.pendingBookChapter?.sectionID : nil,
                onRevealSectionConsumed: { router.pendingBookChapter = nil },
                // VX-570: ⌥⌘N's request, handed to the book it
                // names in the LIVE (focused) pane only — a second pane on the
                // same book never mints twice.
                mintRequest: live && router.bookMintRequest?.bookID == readingID
                    ? router.bookMintRequest?.token : nil,
                onMintRequestConsumed: { router.bookMintRequest = nil },
                // VX-1038: the tagging act's request, the same live-pane
                // rule as ⌥⌘N's.
                tagRequest: live && router.bookTagRequest?.bookID == readingID
                    ? router.bookTagRequest?.token : nil,
                onTagRequestConsumed: { router.bookTagRequest = nil },
                // The book publishes what its sidebar box shows.
                onNoteBox: { bookID, report, door in
                    adoptNoteBox(bookID, report, door)
                },
                // The focused book says its mode (the tour reads it).
                onBookMode: { bookID, mode in
                    if let mode {
                        let report = BookModeReport(bookID: bookID, mode: mode)
                        if bookModeReport != report { bookModeReport = report }
                    } else if bookModeReport?.bookID == bookID {
                        bookModeReport = nil
                    }
                },
                // A book's search passage lands exactly as the Library's —
                // Write at its block, find seeded. The book's OPEN doors ride
                // the same road (VX-303), carrying her caret's block and offset
                // (no block when nothing of hers is live in that note) and the
                // mode the note arrives in (`BookOpenDoor.Landing`).
                onOpenSearchHit: { landing in
                    open(
                        .post(landing.postID), blockID: landing.blockID,
                        offset: landing.offsetInBlock, find: landing.find, mode: landing.mode,
                        in: pane)
                },
                // VX-1327: the book is gone, whatever the road — every pane of
                // this window showing it leaves for the Bookcase, focus kept.
                onBookDeleted: { readingID in router.workspace.booksDeleted([readingID]) },
                // VX-802: the note-title menu's roads beyond the book
                // — the Library rows' own (the union star, Open Beside, Open in
                // New Window).
                noteRoads: BookNoteRoads(
                    starDoor: starDoor,
                    openBeside: { router.openBeside(.post($0)) },
                    openInNewWindow: openInNewWindow))
                .id(readingID)
        case .pool(let poolID):
            if live {
                // A scraps container ("Blocks") opens in the ordinary detail
                // editor; the canvas is its second face.
                PoolDetailView(
                    session: session, poolID: poolID,
                    initialBlockID: target(for: poolID),
                    initialFind: router.landingFind(for: poolID))
                    .onAppear { router.spendLanding(for: poolID) }
                    .id("\(poolID)#\(router.landingGeneration(for: poolID))")
            } else {
                readCheapNote(poolID, pane: pane)
            }
        case .noteVersion(let versionID, let noteID):
            // A saved moment, full size (R-440-2) — read-only on Read's calm
            // page under its identity band; no detail, so no mode row, no ⌘⇧S,
            // no per-note memory. The band is its navigation: Back adopts the
            // note; a promote shows the new note AS a note, in this pane.
            NoteVersionPage(
                session: session, versionID: versionID, noteID: noteID,
                onBack: { adopt(.post(noteID), in: pane) },
                onPromoted: { adopt(.post(versionID), in: pane) })
                .id("version-\(versionID)")
        case .recovery:
            RecoveryView(
                session: session, library: library,
                openPost: { postID in openHere(.post(postID)) },
                // A scrap's row opens the SCRAPS area, not a note
                // pane over a pool container.
                openPool: { poolID in openHere(.pool(poolID)) })
        // Archived notes, in their own room, apart from the Trash's clock.
        case .archived:
            ArchivedView(
                session: session, library: library,
                openPost: { postID in openHere(.post(postID)) },
                // An archived book opens in the book view (R-13ie-1).
                openBook: { readingID in openHere(.reading(readingID)) },
                // The BOOKS group's row menu carries the star.
                starDoor: starDoor)
        }
    }

    /// An unfocused note pane: the read tier, in its own scroll (the read
    /// view is content-sized and never brings one — the `SpreadPage`
    /// precedent), with its click-to-focus door pointed at this pane.
    ///
    /// A pane she left in TAKES keeps showing takes while it waits its turn
    /// (R5-1), as a read-only projection that owns no authority and registers
    /// no handler (`ReadTakesView`). Lenses, Compare, Canvas and Blocks
    /// deliberately do NOT get one — they keep the mode LABEL and plain read
    /// text. The mode read is `PostDetailView.rememberedMode`, the same one
    /// source the pane's name line reads and the detail restores from, so the
    /// three can never disagree.
    @ViewBuilder
    private func readCheapNote(_ containerID: String, pane: PaneID) -> some View {
        if ReadTakesView.holdsTakes(postID: containerID, defaults: NoteMemoryDefaults.store) {
            ReadTakesView(session: session, postID: containerID)
                .id("pane-takes-\(containerID)")
        } else {
            readCheapProse(containerID, pane: pane)
        }
    }

    private func readCheapProse(_ containerID: String, pane: PaneID) -> some View {
        ScrollView {
            ReadPostView(
                session: session, postID: containerID,
                // The pane's own 20 pt padding is the surface's GUTTER — the
                // prose lands on the same point and keeps the same measure
                // (this pane never caps it), and a comment's face stands in
                // it, never on the words.
                gutter: .pane,
                onFocusRequest: { _ in router.workspace.focus(pane) },
                onBadgeTap: { _ in router.workspace.focus(pane) })
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
        }
        .id("pane-read-\(containerID)")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.tokens(for: scheme).surface)
    }

    /// The ascent, decided in ONE place. Both doors (the
    /// masthead chip's link and the context bar's in-line) name a book and a
    /// post; this parks the landing and navigates through the ONE adoption
    /// door, so the pane's history is pushed and ⌥⌘[ returns to the note.
    private func openBook(_ bookID: String, at postID: String, in pane: PaneID) {
        router.pendingBookAscent = ShellRouter.BookAscent(bookID: bookID, postID: postID)
        adopt(.reading(bookID), in: pane)
    }

    /// **VX-1074 — the book opened AT a chapter** (a Library search's chapter
    /// row): the chapter landing parked for the book it names, then the book
    /// adopted — `MCPNavigator`'s `.book` road exactly (the book, mounting or
    /// already showing, switches to Outline and lands the chapter at the top:
    /// `BookView.takeChapterRequest`).
    private func openBook(_ bookID: String, atChapter sectionID: String, in pane: PaneID) {
        router.pendingBookChapter = ShellRouter.BookChapterLanding(bookID: bookID, sectionID: sectionID)
        adopt(.reading(bookID), in: pane)
    }

    /// **⌘K's road to the rest** (R-13o-9): the Library's field
    /// takes the palette's words and its answer sheet asks them; the focused
    /// pane goes to the Library. `allWings`: pressed
    /// after the palette widened, the Library shows All wings; otherwise the
    /// Library answers in its own scope (PROVISIONAL P-1086-B3-2).
    private func searchLibrary(_ words: String, allWings: Bool = false) {
        if allWings { catalog.showAllWings() }
        catalog.query = words
        Task { await catalog.search() }
        adopt(.library, in: router.workspace.focusedPane)
    }

    /// **VX-822 — the sidebar field's three roads** (R-819-4: the field keeps
    /// the keyboard; one engine, one finder). Its words are the Library's ONE
    /// question, landed through the catalog's own sidebar door
    /// (`takeSidebarQuestion`) and asked as ⌘K's road above asks — the
    /// Library landed only where the focused pane is not already showing it,
    /// so a keystroke never re-navigates (and the catalog asks in its own
    /// scope — the wing she stands in, or the All Wings Library, VX-1041).
    /// Clearing ends the search and stays; ⏎ hands the keyboard to the
    /// Library's own field, the words carried.
    private var sidebarSearchDoor: SidebarSearchDoor {
        SidebarSearchDoor(
            ask: { [self] words, startsNewSearch in
                catalog.takeSidebarQuestion(words, startingANewSearch: startsNewSearch)
                Task { await catalog.search() }
                if router.workspace.focusedSelection != .library {
                    adopt(.library, in: router.workspace.focusedPane)
                }
            },
            end: { [self] in
                catalog.query = ""
                Task { await catalog.search() }
            },
            keyboardToLibrary: { [self] in
                if router.workspace.focusedSelection != .library {
                    adopt(.library, in: router.workspace.focusedPane)
                }
                catalog.askSearchFieldForKeyboard()
            },
            // The field drives nothing while this window's ⌘K palette is up
            // — its sheet, or over a take panel (its road asks its own words).
            inert: PaletteAdoption.paletteIsUp(
                router: session.commandRouter, window: windowID, rootPaletteOpen: paletteOpen),
            allWings: catalog.showsAllWings)
    }

    /// Navigation with an optional caret-precise block landing (Stage C) —
    /// and, for a search passage, its find seed; for a book's open door, her
    /// caret's offset inside that block and the mode the note arrives in
    /// (VX-303 — Write, R-U1a-2).
    private func open(
        _ picked: SidebarSelection, blockID: String?, offset offsetInBlock: Int? = nil,
        find: EditorFindSeed? = nil, mode: PostMode? = nil, in pane: PaneID? = nil
    ) {
        adopt(
            picked, in: pane ?? router.workspace.focusedPane, landing: blockID,
            offset: offsetInBlock, find: find, mode: mode)
    }

#if DEBUG
    /// Publishes THIS shell's block-naming door for its pin — see
    /// `ShellRouter.blockNamingDoor`.
    ///
    /// **It publishes under THIS shell's own `windowID` and releases it when
    /// this shell leaves**, so a torn-down mount can neither leave its closure
    /// standing over a live one nor take a live one down on its way out. The
    /// token is the window's own identity — the one the registry already
    /// keys on — rather than a second `@State` UUID beside it.
    private func publishBlockNamingDoor() {
        ShellRouter.publishBlockNamingDoor(owner: windowID) { destination, blockID in
            open(destination, blockID: blockID)
        }
    }
#endif

    private func target(for containerID: String) -> String? {
        router.landing(for: containerID)
    }

    /// The dated home's door (R38: the journal lives on the shelf;
    /// `JournalBooks.openToday` carries the ensure-membership half).
    private func openToday(in pane: PaneID? = nil) {
        Task {
            if let id = await library.openJournalEntry() {
                adopt(.post(id), in: pane ?? router.workspace.focusedPane)
            }
        }
    }

    /// **This window's ⌘K palette — ONE composition, whoever presents it.**
    /// The window's own sheet composes it with no deferral; over a take panel
    /// the window holds a picked row's act until the palette has gone.
    private func paletteComposition(deferPick: PalettePickDeferral?) -> some View {
        CommandPaletteView(
            model: palette,
            onOpen: { picked, blockID in open(picked, blockID: blockID) },
            // A passage lands at its match …
            onLand: { picked, blockID, find in open(picked, blockID: blockID, find: find) },
            // … and the road row opens the Library's answer sheet on the
            // same words (R-13o-9).
            onSearchLibrary: { words in searchLibrary(words) },
            // VX-1041: after widening, the same road into the All Wings
            // Library.
            onSearchAllWings: { words in searchLibrary(words, allWings: true) },
            deferPick: deferPick)
        .environment(theme)
    }

    /// ⌘K's one decision, made at the request from the router's state: over
    /// the take panel attached in THIS window when there is one, else this
    /// window's own sheet; nothing while this window's palette is up
    /// (`PaletteAdoption`).
    private func adoptPaletteRequest() {
        let presentation = PaletteAdoption.adopt(
            router: session.commandRouter, window: windowID, rootPaletteOpen: paletteOpen
        ) { deferPick in
            AnyView(paletteComposition(deferPick: deferPick))
        }
        if presentation == .root { paletteOpen = true }
    }

    /// The ⌘K vocabulary (R15): navigation rows here in composition, ACT rows
    /// from the capability registry (the same routed bodies as the menu
    /// doors; an act that can't work here speaks its honest note).
    private func wirePaletteCommands() {
        let actions = ShellActions(session: session, shell: router)
        var rows: [(title: String, action: @MainActor () -> Void)] = [
            // The section is the BOOKCASE.
            ("Go to Bookcase", { [self] in adopt(.shelf, in: router.workspace.focusedPane) }),
            ("Go to Library", { [self] in adopt(.library, in: router.workspace.focusedPane) }),
            ("Go to Pool", { [self] in adopt(.poolPosts, in: router.workspace.focusedPane) }),
            // The two recovery destinations, each with its own name. Both are
            // NAVIGATION rows, which is why they live in composition rather
            // than the registry (this method's own rule).
            (RecoveryPath.menuLabel,
                { [self] in adopt(.recovery, in: router.workspace.focusedPane) }),
            (RecoveryPath.archivedSurface,
                { [self] in adopt(.archived, in: router.workspace.focusedPane) }),
            // The one tutorial BOOK (find-or-seed, then open — fire-and-DO);
            // the Help menu's twin, named so (VX-602).
            (HelpMenuCopy.openFieldGuide, { actions.openTutorial() }),
            ("Settings — Appearance & Tags", { [self] in openSettings() }),
            ("Use Terminal Voice", { [self] in theme.setVoice(.terminal) }),
            ("Use Study Voice", { [self] in theme.setVoice(.study) }),
        ]
        let navigation = rows
        rows.append(contentsOf: actions.paletteEntries())
        palette.commands = rows
        // VX-377: each OPEN lists the act rows for what the focused pane shows
        // then (the wing rows only where they act — `WingPaletteDoors`).
        palette.commandSource = { navigation + (await actions.listedPaletteEntries()) }
    }

}


// MARK: - The shell's confirm

// **THE SHELL'S CONFIRM**: the tutorial's replace confirm, presented by the
// window rather than an app-modal `NSAlert.runModal()`. An act holds no view,
// so it ASKS (`ShellRouter.ask`) and the window presents — in the same
// `.alert` grammar every sibling confirm in the app uses. Dismissal is an
// ANSWER (`false`), never a silence: nothing may be left awaiting a question
// that is no longer on screen.
//
// Not every confirm rides this channel: `ShellActions.confirmDiscardingUndo`
// (the destructive-undo warning) and `CalloutMenu.promptEmoji` are still
// `NSAlert`s.

private extension View {
    /// **The tour's layer**: its cards over the whole window and
    /// its spotlight in every door's environment. Its own function for the
    /// confirm's reason below (the body's expression is at the type
    /// checker's budget). With no tour, the spotlight is nil — every
    /// `.tourAnchor` in the app is inert — and there is no overlay at all.
    func tourLayer(
        _ tour: TourEngine?, sources: TourFactSources,
        endLibrary: (@MainActor () -> TourEndLibraryModel)? = nil
    ) -> some View {
        overlay {
            if let tour {
                TourOverlay(engine: tour, sources: sources, endLibrary: endLibrary)
                    // A restarted tour is a NEW overlay: its first facts are
                    // delivered on appear (`onChange(initial:)`), never left
                    // waiting for the window to change.
                    .id(ObjectIdentifier(tour))
            }
        }
        .environment(tour?.spotlight)
    }

    /// Hosts whatever the shell is asking. Its own function for a mundane
    /// reason worth recording: inlined in `RootView.body` the presenting
    /// `.alert` pushed that already-enormous expression past the type
    /// checker's budget (`unable to type-check this expression in reasonable
    /// time`) — the one thing a big SwiftUI body reliably punishes.
    func shellConfirmAlert(_ router: ShellRouter) -> some View {
        alert(
            router.pendingConfirm?.question ?? "",
            isPresented: Binding(
                get: { router.pendingConfirm != nil },
                set: { shown in if !shown { router.answerPendingConfirm(false) } }),
            presenting: router.pendingConfirm
        ) { pending in
            Button(pending.verb, role: pending.destructive ? .destructive : nil) {
                router.answerPendingConfirm(true)
            }
            Button("Cancel", role: .cancel) { router.answerPendingConfirm(false) }
        } message: { pending in
            Text(pending.detail)
        }
    }
}
