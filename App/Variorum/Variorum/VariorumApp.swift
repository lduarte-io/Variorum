//
//  VariorumApp.swift
//  Variorum
//
//  Root composition. The store opens through the recoverable path
//  (AppBootstrap) BEFORE any view exists; a failed open renders
//  StoreFailureView instead of ever reaching the package's headless
//  fatalError. The session's background services — the sync lifecycle,
//  the idle auto-commit sweep, rotating store backups — start here, over
//  the store variant `StoreLocation.resolve()` picks (Debug ⇒ the dev
//  store unless explicitly opted into the real one). SwiftUI does all
//  chrome; the editor core is AppKit.
//

import SwiftUI
import VariorumCore

@main
struct VariorumApp: App {
    @NSApplicationDelegateAdaptor(VariorumAppDelegate.self) private var appDelegate
    @State private var bootstrap = AppBootstrap()
    @State private var services: AppServices?
    /// The register of open windows and the one authority on which is key;
    /// the menu bar reads its active router from here. The router itself is
    /// per-WINDOW — it lives inside `RootView`, so each window has its own
    /// workspace (its own Open strip, its own histories, its own context-bar
    /// fold); an App-level `@State` router would be shared by every
    /// `WindowGroup` window.
    @State private var windows = WindowRegistry()
    /// The app's SYSTEM hot keys — ⌃⌥⌘N summons the quick-note
    /// pad while any app is frontmost. App-level like the window register and
    /// for the same reason: there is one of it, however many windows exist.
    /// `RootView` installs it (it holds the `openWindow` the summon needs);
    /// installing is idempotent, so a second window costs nothing.
    @State private var hotKeys = GlobalHotKeyCenter()
    /// The copy doors' presenters (VX-306): the MAIN scene's (File ▸ Open Library… + the
    /// lobby faces' doors) and SETTINGS' own (the Restore surface) — two instances so the two scenes' sheets can never
    /// both fire over one model.
    @State private var libraryOpen = LibraryOpenPresenter()
    @State private var settingsLibraryOpen = LibraryOpenPresenter()
    /// The hand-off door's presenters — the
    /// File menu's and Data Safety's twin, one per scene like the
    /// adoption pair above.
    @State private var handOff = LibraryHandOffPresenter()
    @State private var settingsHandOff = LibraryHandOffPresenter()
    /// The restore-hold's observable state (the marker
    /// beside the store, projected): the banner renders it, the sync
    /// session's gate reads it. Built at the first task (it needs the
    /// bootstrap's store home).
    @State private var restoreHold: RestoreHoldModel?

    var body: some Scene {
        // A sane fresh-window size (an inherited frame taller than the screen
        // hides the shelf's bottom bars and the navigator's doors), and an id
        // so File ▸ New Window can open another one by name.
        WindowGroup(id: EditorCommands.mainWindowGroupID) {
            mainWindowContent
                // VX-306: a picked copy's doors, Make this my library (the File door and the lobby faces all drive
                // this presenter).
                .sheet(isPresented: Binding(
                    get: { libraryOpen.roadDoors != nil },
                    set: { if !$0 { libraryOpen.dismissRoad() } })
                ) {
                    if let doors = libraryOpen.roadDoors {
                        CopyDoorsSheet(model: doors) { libraryOpen.dismissRoad() }
                    }
                }
                // The hand-off sheet — the File door's progress/done/refusal
                // face, beside the adoption sheet.
                .sheet(isPresented: Binding(
                    get: { handOff.model != nil },
                    set: { if !$0 { handOff.dismiss() } })
                ) {
                    if let model = handOff.model {
                        LibraryHandOffSheet(model: model) { handOff.dismiss() }
                    }
                }
                // No scene hosts the MCP ask sheet: an ask WAITS at its
                // pending glyph on the thing it names and in Settings ▸ MCP ▸
                // Waiting, and its sheet opens only on HER press, in the
                // window she pressed in (`RootView`'s / `NoteWindowView`'s
                // `mcpAskSheet`) — pinned by
                // `MCPAsksWaitTests.noSceneHostsTheAskSheet`.
        }
        // VX-737: the sidebar's width + its seam + the detail's measured room.
        .defaultSize(ShellSplit<EmptyView, EmptyView>.defaultWindowSize)
        // The detail pane's top edge is flush (WT-3/WT-4): the word across
        // the top is the WINDOW TITLE (measured — the sidebar `Section` header
        // renders nothing on macOS 26), and `RootView`'s `.toolbar(removing:
        // .title)` takes it and its divider. What remains is the toolbar row
        // (traffic lights, New Note, the sidebar toggle); `.unifiedCompact` is
        // its shortest honest form. Measured and rejected:
        // `.ignoresSafeArea(.container, edges: .top)` on the detail (the band
        // is opaque — the pane's first row slides under it) and
        // `.windowStyle(.hiddenTitleBar)` (no visible difference once the
        // title is removed; the floating sidebar card is simply the
        // key-window appearance).
        .windowToolbarStyle(.unifiedCompact)
        .commands {
            // The update channel rides in for the app menu's
            // Check for Updates… door (rendered only where it can act).
            EditorCommands(
                bootstrap: bootstrap, windows: windows, updates: appDelegate.updates,
                openDoor: libraryOpen, handOffDoor: handOff, mcp: appDelegate.mcp)
        }
        noteWindows
    }

    /// The launch seed's REAL gate — the one production body the DEBUG walk
    /// override in the window's `.task` falls through to: captured strongly,
    /// deliberately — the closures outlive nothing, and a nil'd weak
    /// reference would read as "no account", which is the unsafe direction.
    private func productionSeedGate(_ fresh: AppServices) -> SampleLibrarySeeder.SyncGate {
        SampleLibrarySeeder.SyncGate(
            belongsToAnAccount: {
                fresh.sync.isConfigured || fresh.account.variorum != nil
            },
            hasSyncedCleanly: { fresh.sync.status.lastSuccessAt != nil })
    }

    @ViewBuilder
    private var mainWindowContent: some View {
            switch bootstrap.state {
            case .ready(let session):
                RootView(
                    session: session, services: services,
                    windows: windows,
                    hotKeys: hotKeys, whatsNew: appDelegate.whatsNew,
                    // VX-468: a copy door landed a library in this process — What's New waits for the next launch.
                    whatsNewWaits: bootstrap.adoptedALibraryThisProcess,
                    calmAsks: appDelegate.calmAsks,
                    // The first-open tour offer's one model.
                    tourOffer: appDelegate.tourOffer,
                    // The share faces' road is built from the door.
                    mcp: appDelegate.mcp,
                    // VX-307: the card above the quick entry and the tour's last card.
                    protectionFaces: bootstrap.roadStanding)
                    .onAppear {
                        appDelegate.session = session
                        #if DEBUG
                        // The large fixture — a no-op unless the walk
                        // launched this process with `VARIORUM_SCALE_FIXTURE`.
                        ScaleFixture.seedIfRequested(session: session)
                        #endif
                    }
                    // R-13r-13: the sync row's Check for Updates…
                    // door, from the ONE update channel; nil unless it is
                    // live (never in a Debug build), and then no door shows.
                    .environment(\.checkForUpdatesDoor, appDelegate.updates.syncRowDoor)
                    // VX-486: the locked sync row's door to Settings ▸
                    // Protection — the bootstrap's one pane ask (the
                    // crossings' own road), adopted by the Settings window.
                    .environment(\.protectionPaneDoor, ProtectionPaneDoor.settings(bootstrap.protection))
                    // VX-506: whether the OPEN library has joined an account — the sync row's keys refusal
                    // over a library that has not reads a not-yet, never "locked" (the record's fact, re-read when an
                    // account act lands — the hold banner's own read, below).
                    .environment(\.librarySyncsWithAnAccount, bootstrap.roadStanding?.syncsWithAnAccount)
                    .task {
                        // The hold's projection — fresh per
                        // ready (this task re-runs after every adoption's
                        // reopen), BEFORE the services guard so a re-ready
                        // always re-reads the marker.
                        // The MCP door follows the open store — EVERY ready,
                        // before the services guard (an adoption's reopen
                        // re-readies with the services standing, and the door
                        // must not keep watching the old writer); idempotent
                        // per session, so a window re-appearing never drops a
                        // live connection. It serves iff its toggle is ON; a
                        // lock suspends it with its connections alive (VX-818);
                        // the library closing and the quit stop it. The
                        // store's path rides in so an adopted library's
                        // restore hold lands the server OFF before it could
                        // start (R-13nb-6).
                        appDelegate.mcp.attach(
                            session: session, storeURL: bootstrap.liveStoreURL, windows: windows)
                        // VX-306: the road's receipts (rule 1's restore, the offer's *Use it*, the
                        // passphrase set) are spoken on this window's status seam — `receipt_style` governs them as
                        // every receipt; the receipts the open owes are spoken once, here.
                        bootstrap.roadStanding?.speak = { text in session.status.receipt(text) }
                        if restoreHold == nil {
                            restoreHold = RestoreHoldModel(storeURL: bootstrap.liveStoreURL)
                        } else {
                            restoreHold?.refresh()
                        }
                        guard services == nil else { return }
                        let fresh = AppServices(
                            session: session,
                            storeVariant: bootstrap.storeVariant,
                            backupEnabled: true,
                            // The Mac's own restore recipe, dropped into
                            // every backup folder.
                            backupRunbookText: DataSafetyCopy.runbook,
                            // VX-423: the process's one refresh authority —
                            // the vault leaf rides the same one.
                            auth: bootstrap.auth,
                            // VX-307: the engine's keys come from the
                            // protection core's custody (rule 15).
                            makeSyncKeyProvider: { [newRoadSyncKeys = bootstrap.newRoadSyncKeys] in newRoadSyncKeys },
                            // VX-314: the engine's account-binding gate — the
                            // bound account from the SAME truth the key
                            // provider reads (the protection record's).
                            boundAccountRead: { @Sendable [newRoadSyncKeys = bootstrap.newRoadSyncKeys] in
                                newRoadSyncKeys.boundAccount
                            },
                            // The Mac's furniture-fold facts = the shared
                            // half + the GUIDE's (the engine's pairwise fold;
                            // the phone wires the shared half alone), composed
                            // in ONE named, pinnable place, with the readme
                            // and the example snippet (the birth furniture's
                            // facts; the born-starred readme folds only once
                            // neither copy is starred — VX-711).
                            furnitureFacts: MacFurnitureFacts.compose(),
                            // The retired-credential sweep — REQUIRED at the
                            // seam; production names the real one.
                            legacyCleanup: { LegacyPasteInCleanup.clear() })
                        services = fresh
                        // VX-657: the quit door's quiesce reaches the
                        // services through the delegate (wired beside
                        // `appDelegate.session`; weak, so a re-lock's fresh
                        // services replace it here on the next ready).
                        appDelegate.services = fresh
                        // The services-held roads, wired in ONE bootstrap function so a test drives what ships
                        // (VX-510): the Account sheet's Delete Account also runs the protection half (the open
                        // library stops naming the deleted account — rule 16's local leave), and the account
                        // section's *Sign out…* signs out through this one session.
                        bootstrap.attach(services: fresh)
                        // The backup clock's writer is the open library's pair road (rule 5's pair — the library +
                        // its key file), per services instance (every reopen rebuilds them).
                        ProtectionBackupHook.attach(to: fresh.backup, session: bootstrap.roadSession)
                        // The restore-hold's gate — wired
                        // BEFORE start() so no first round outruns it; the
                        // one Resume press clears the hold and catches up
                        // (QD: the kept outbox pushes in that round).
                        if let hold = restoreHold {
                            // The round gate reads the MARKER, never the
                            // projection this `.task` refreshes
                            // (`RestoreHoldModel.markerGate`).
                            hold.wireGates(sync: fresh.sync)
                            hold.onResume = { [weak fresh] in
                                await fresh?.resumeSync()
                            }
                        }
                        // The re-lock teardown, in its ruled order: a lock
                        // FLUSHES and SAVEPOINTS every open note (⌘Q's
                        // leaving doctrine — the same registry), STOPS the
                        // services, and lets them go — the next unlock
                        // composes fresh ones over the fresh session
                        // ("deferred starts begin only after the stack
                        // exists"). Via the factory, which ALSO runs the
                        // active editor's full finalize — a registry-only
                        // flush would drop the open tail and a pending
                        // cross-block compound (see MacWillLock.swift).
                        // The MCP door's half, composed in ONE named, pinnable
                        // place (`macLockTeardown`), reads which road runs it:
                        // the lock and a re-keying reopen SUSPEND the server
                        // while the store is still open and keep it held, its
                        // connections alive (VX-818); every other road says
                        // each live connection's end while the store is still
                        // open and detaches the door after the services stop.
                        bootstrap.onWillLock = macLockTeardown(
                            session: session, door: appDelegate.mcp, bootstrap: bootstrap
                        ) {
                            services?.stop()
                            services = nil
                        }
                        await fresh.start()
                        // THE LAUNCH'S FURNITURE — the sample books, the
                        // starred-notes gathering and, at a fresh store's
                        // birth, the Welcome arrangement. HERE, inside the
                        // window's own `.task` and after `start()`: first
                        // paint is done and the sign-in question is settled
                        // (the gate reads facts). The body is
                        // `LaunchFurniture.seed`, so the pins drive this exact
                        // composition — its header carries every seed's
                        // reasons.
                        let seedGate: SampleLibrarySeeder.SyncGate
                        #if DEBUG
                        // The DEV scope carries a persisted device-bound
                        // session that a store reset never clears, so EVERY
                        // fresh dev store takes the arrive-by-sync road and —
                        // dev sync being off by the A4 fence — waits forever,
                        // seeding nothing and marking nothing (QUESTIONS
                        // #183). A WALK of the fresh seed therefore needs this
                        // launch treated as unowned: the env key below does
                        // exactly that, DEBUG-only (walk machinery, zero
                        // Release bytes, zero store state).
                        // A REAL fresh install is signed out (the session
                        // is device-bound), takes Road 1 and seeds — the
                        // production pin `aFreshLaunchSeedsTheFinalSet`
                        // drives that composition headlessly.
                        if ProcessInfo.processInfo
                            .environment["VARIORUM_SEED_GATE_UNOWNED"] == "1" {
                            seedGate = .unowned
                        } else {
                            seedGate = productionSeedGate(fresh)
                        }
                        #else
                        seedGate = productionSeedGate(fresh)
                        #endif
                        await LaunchFurniture.seed(
                            session: session,
                            storeVariant: bootstrap.storeVariant,
                            gate: seedGate)
                    }
                    // The restore-hold banner — a standing bar until the one
                    // Resume press — above rule 27's banner.
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        VStack(spacing: 0) {
                            if let restoreHold {
                                // VX-473: the account clause reads
                                // whether the OPEN LIBRARY syncs with an
                                // account — its standing faces' record fact,
                                // observable, re-read when an account act
                                // lands — never whether this Mac is signed in
                                // (Make this my library while signed in lands
                                // a library that names no account). Unknown
                                // (no faces) keeps the shipped wording.
                                RestoreHoldBar(
                                    model: restoreHold,
                                    hasAccount: bootstrap.roadStanding?.syncsWithAnAccount ?? true)
                            }
                            // Rule 27's banner (VX-306); rule 3's reminder lives in the card above the quick entry.
                            ProtectionRoadBar(model: bootstrap.roadStanding)
                        }
                    }
                    // The became-active sync round is the app's, never a
                    // window's: the delegate's one `BecameActiveSync` (two
                    // windows would ask for two rounds a click). No window's
                    // content may subscribe to the app becoming active to sync
                    // — pinned by `BecameActiveOneRoundTests`.
            case .opening:
                // The store opens off the main thread, so there is a first
                // frame with no session. Quiet by design — see
                // StoreOpeningView.
                StoreOpeningView()
            case .libraryMissing(let lobby):
                // The three-door face. "Open an Existing Library…" leads to
                // the picked flow — filed, then Look inside (Make this my
                // library needs a library open; the empty-slot landing is
                // VX-309's).
                LibraryMissingView(
                    lobby: lobby, openDoor: { libraryOpen.openPanel(bootstrap: bootstrap) },
                    // VX-309: Restore from a Backup… is the doors over this Mac's copies (rule 17).
                    restoreDoor: { libraryOpen.openRestoreList(bootstrap: bootstrap) })
            case .failed(let error):
                StoreFailureView(error: error) { bootstrap.retry() }
            case .roadLobby(let lobby):
                // The road's lobby (VX-306) — roads only, before unlock; rule 27's face carries the missing face's
                // doors.
                RoadLockView(
                    lobby: lobby,
                    // The door leads to the picked flow — filed, then Look inside (VX-306).
                    openDoor: { libraryOpen.openPanel(bootstrap: bootstrap) },
                    // VX-309: Restore from Backup… is the doors over this Mac's copies (rule 17).
                    restoreDoor: { libraryOpen.openRestoreList(bootstrap: bootstrap) },
                    copiesHome: bootstrap.liveStoreURL.map(RoadLockView.copiesHome(besideStore:)) ?? false)
            case .newLibraryWords(let card):
                // The Mac shows no creation-time words card (VX-412): `ProtectionRoad.showsWordsAtCreation` is false
                // here, so the bootstrap never lands on this state on the Mac (the phone keeps its card). Should it
                // ever arrive, the open goes straight on: the words forgotten unseen (nothing stores them) — the card
                // above the quick entry offers fresh ones when she asks.
                StoreOpeningView()
                    .onAppear { card.iveWrittenThemDown() }
            case .roadInterlude(let interlude):
                // Rule 21's notice, then the key-file offer — once, before the library shows.
                RoadInterludeCard(model: interlude)
            case .hostingTests:
                // VX-604: this process is a test runner's host — nothing was opened (`AppBootstrap.Launch`); the
                // suites mount their own worlds, and the menus and scenes stand as ever.
                Text(AppBootstrap.Launch.hostFace)
                    .padding(24)
            }
    }

    /// The scenes beside the main window.
    @SceneBuilder
    private var noteWindows: some Scene {
        // The lightweight NOTE-ONLY window (W2): one note, its detail and its
        // context bar, and deliberately no sidebar, no Open strip and no
        // split. Every app-scope act is honestly grey there through the
        // gates that already exist (see `WorkspaceModel.showOnly`).
        WindowGroup(id: EditorCommands.noteWindowGroupID, for: String.self) { $postID in
            switch (bootstrap.state, postID) {
            case (.ready(let session), .some(let postID)):
                NoteWindowView(session: session, windows: windows, postID: postID, mcp: appDelegate.mcp)
            case (.failed(let error), _):
                // The note window shows the failure plainly; the MAIN
                // window carries the recovery roads (one unlock surface,
                // not two competing ones).
                StoreFailureView(error: error) { bootstrap.retry() }
            case (.opening, _):
                StoreOpeningView()
            case (.roadLobby, _), (.newLibraryWords, _), (.roadInterlude, _):
                // Note windows never outlive a lock (the whole
                // `.ready` tree tears down); a restored one says so.
                Text("Variorum is locked — unlock it in the main window.")
                    .padding(24)
            case (.libraryMissing, _):
                Text("\(ProtectionCopy.libraryMissingTitle) See the main window.")
                    .padding(24)
            case (.hostingTests, _):
                // VX-604: a test runner's host opens nothing.
                Text(AppBootstrap.Launch.hostFace)
                    .padding(24)
            default:
                // No note handed over (a restored window whose value did not
                // come back): honest, not a blank pane.
                Text("Open a note from the main window.")
                    .padding(24)
            }
        }
        .defaultSize(width: 760, height: 720)
        // The quick-note pad (W5): a SINGLETON floating `Window` — one pad,
        // floating so it stays above the writing it is a note about.
        // `.windowLevel(.floating)` needs no `NSPanel` bridge (measured at
        // macOS 26), so there is no second window mechanism beside the two
        // groups above.
        //
        // It is a CAPTURE surface — no text surface of its own, so P-3 is
        // not extended here, it is simply not engaged (see QuickNoteView).
        Window(QuickNoteCopy.verb, id: EditorCommands.quickNoteWindowGroupID) {
            if case .ready(let session) = bootstrap.state {
                QuickNoteView(session: session, windows: windows)
            } else {
                Text("Open the main window first.")
                    .padding(24)
            }
        }
        .defaultSize(width: 340, height: 260)
        .windowLevel(.floating)
        .windowResizability(.contentSize)
        // The menu-bar icon — a summon-from-anywhere door, clicked whatever
        // app is frontmost. It opens the same one pad the quick note's other
        // doors do (⌃⌥⌘N, File with ⌘⇧N, ⌘K).
        MenuBarExtra(QuickNoteCopy.verb, systemImage: "square.and.pencil") {
            QuickNoteMenuBarContent()
        }
        // The shortcut helper + dictionary window (⌘/, Help menu, the status
        // bars' "?") — R73.
        Window("Shortcuts & Dictionary", id: "variorum-helper") {
            // The window's content lives in `HelperSceneContent` so a pin mounts exactly this.
            HelperSceneContent(state: bootstrap.state)
        }
        // VX-572 (PROVISIONAL P-572-2): wider and taller by default — the
        // chord column is a fixed 190 pt now, and the descriptions read in
        // the voice's own face (the minimum stays 640 × 480).
        .defaultSize(width: 760, height: 620)
        // The About window (R-13s-24) — the mark, the
        // lowercase serif wordmark, the version (`AboutView`). A singleton,
        // sized to its content, like the system panel it replaces.
        Window(AboutCopy.menuTitle, id: AboutCopy.windowID) {
            AboutView()
        }
        .windowResizability(.contentSize)
        .defaultPosition(.center)
        // The Settings window (R52) — the panes of `SettingsPane`, the TAG
        // MANAGER's home among them.
        Settings {
            // The scene's content lives in `SettingsSceneContent` so a pin
            // mounts exactly what this window shows (VX-224).
            SettingsSceneContent(
                bootstrap: bootstrap, services: services,
                appearance: appDelegate.appearance,
                updates: appDelegate.updates,
                crashReports: appDelegate.crashReports,
                mcp: appDelegate.mcp,
                libraryOpen: settingsLibraryOpen,
                handOff: settingsHandOff)
        }
    }
}
