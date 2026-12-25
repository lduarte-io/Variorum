//
//  NoteWindowView.swift
//  Variorum (Mac)
//
//  THE NOTE-ONLY WINDOW — "Open in New Window" on a note (File ▸ New Window
//  is a full app window; W2). It carries the note's own detail — masthead,
//  mode row, inspector — and the CONTEXT BAR (`ContextBar` renders only what
//  it has, so its empty back half needs no special case); it lacks the
//  sidebar, the Open strip and the split. Every app-scope act is grey here
//  through the gates that already exist: the workspace is set with
//  `showOnly`, which records NOTHING (no open-note chords, no Back/Forward,
//  no Open Beside, no Close Split), while every editing-scoped act routes
//  through the app's `CommandRouter` and works whenever this window is key.
//  Note-only history is deliberately absent.
//

import SwiftUI
import VariorumCore

struct NoteWindowView: View {
    let session: AppSession
    let windows: WindowRegistry
    let postID: String
    /// The app's MCP door — this window composes its own
    /// `MCPShareRoad` (the in-note indicator and the note ▾ menus' share
    /// faces render here too — R118), and presents its own grant sheet.
    var mcp: MCPDoor? = nil

    /// Its own router — and therefore its own workspace, its own context-bar
    /// fold: the same per-window ownership as `RootView`'s.
    @State private var router = ShellRouter()
    @State private var windowID = UUID()
    @State private var theme: ThemeStore
    /// This window's own wings model, so the note ▾ menu's
    /// cross-wing doors render here too (R118 — no surface is behind
    /// another); `RootView` hands its own to the main windows.
    @State private var wings: WingsModel
    /// Its own AppKit window, so a delete of the one note
    /// it shows can close it. Handed over by `WindowKeyReporter`, which
    /// already reports it to the registry.
    @State private var window: NSWindow?
    @Environment(\.colorScheme) private var scheme
    @State private var mcpGrantSheet: MCPGrantOpening?
    /// The ask HER press opened in this window (RootView's twin).
    @State private var mcpAskSheetOpening: MCPAskOpening?

    init(session: AppSession, windows: WindowRegistry, postID: String, mcp: MCPDoor? = nil) {
        self.session = session
        self.windows = windows
        self.postID = postID
        self.mcp = mcp
        _theme = State(initialValue: ThemeStore(session: session))
        _wings = State(initialValue: WingsModel(session: session))
    }

    /// This window's `MCPShareRoad` (`RootView.mcpRoad`'s twin).
    private var mcpRoad: MCPShareRoad? {
        guard let mcp else { return nil }
        let router = router
        let theme = theme
        return MCPShareRoad(
            canShare: mcp.hasApprovedClient,
            // VX-900: the switch itself — it dims the marks, gates none.
            serverOn: mcp.serverOn,
            // VX-934: her AI-pair switch (synced, this window's theme store).
            aiMarksOn: theme.settings.aiMarks,
            open: { router.mcpGrantRequest = $0 },
            sheet: { opening, done in
                AnyView(MCPGrantSheet(door: mcp, opening: opening, done: done).environment(theme))
            },
            revoke: { await mcp.revokeFromReceipt($0) },
            // A pending glyph's press opens its ask here.
            answerAsk: { router.mcpAskRequest = $0 })
    }

    /// THE MOUNT RULE, the same one fork the shell consults — with the
    /// window's key-ness as its second input. A note-only window beside the
    /// one she is typing in mounts NOTHING live.
    private var live: Bool {
        PaneMount.kind(
            of: .primary, focused: router.workspace.focusedPane,
            windowIsKey: windows.isKey(windowID)) == .live
    }

    var body: some View {
        let tokens = theme.tokens(for: scheme)
        PaneHost(
            tokens: tokens, session: session, workspace: router.workspace, pane: .primary,
            focused: live, split: false,
            // No history here, so the ← and → are grey and neither can be
            // reached — VISIBLE-and-grey rather than absent, the same honesty
            // the window's app-scope greys carry.
            onBack: {},
            onForward: {},
            onFocus: {},
            // The ascent from a note-only window: it names the book, and the
            // app's navigation TARGET — a full window — opens it and raises
            // itself (`RootView.claimBroadcast`). A lightweight window shows
            // no books itself; it must not therefore hold a dead door.
            onOpenBook: { bookID, postID in
                MembershipChip.ascend(bookID: bookID, postID: postID)
            }
        ) {
            if live {
                // This window has no sidebar, so the mode row rides the
                // masthead here (and only here — R5-12).
                PostDetailView(session: session, postID: postID, showsModeSwitcher: true)
                    .id(postID)
            } else {
                ScrollView {
                    // The workspace pane's twin — the 20 pt padding is the
                    // surface's gutter; the prose does not move.
                    ReadPostView(session: session, postID: postID, gutter: .pane)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(tokens.surface)
            }
        }
        .environment(theme)
        .environment(wings)
        .workingCopyExport(session: session, router: router, windowID: windowID, theme: theme)
        .publishing(session: session, router: router, windowID: windowID, theme: theme)
        // This window's road and its grant sheet (RootView's shape).
        .environment(\.mcpShareRoad, mcpRoad)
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
        // The waiting asks (the in-note indicator's pending leg and
        // the bar's note ▾ glyph read them) and the ask her press opened.
        .environment(\.mcpAskBoard, mcp?.askBoard ?? .empty)
        .mcpAskSheet(door: mcp, opening: $mcpAskSheetOpening, theme: theme)
        .onChange(of: router.mcpAskRequest) { _, request in
            guard let request else { return }
            // W-UX-1: THE raise waiting now — a later equal raise is never it.
            mcpAskSheetOpening = mcp?.opening(request)
            router.mcpAskRequest = nil
        }
        .overlay(alignment: .bottom) {
            if let item = session.status.current {
                StatusToast(
                    item: item, tokens: tokens,
                    onDismiss: { session.status.clear() })
                    .padding(.bottom, 24)
            }
        }
        .background {
            WindowKeyReporter(
                onWindow: {
                    window = $0
                    windows.attach($0, to: windowID)
                },
                onKey: { windows.noteKey(windowID) })
        }
        // The navigate-away, in the one shape this window has. It shows
        // exactly one note and navigates NOWHERE, so "get off the deleted
        // note" can only mean CLOSING:
        // there is no other destination, and a lightweight window rendering a
        // tombstone is the standing-on-a-tombstone failure with no way out of
        // it. `onDisappear` still runs, so its teardown savepoint is
        // unaffected — and `closeAutoCommit` no-ops on a dead container by
        // its own guard, so the leaving writes nothing for a note that just
        // went.
        .onReceive(NotificationCenter.default.publisher(for: .variorumNotesDeleted)) { note in
            guard let ids = note.userInfo?["postIDs"] as? [String],
                  ids.contains(postID)
            else { return }
            window?.close()
        }
        .task { await theme.start() }
        .task { await wings.track() }
        .onAppear {
            // `showOnly` and not `select`: this window shows one note and
            // records nothing, which is what makes the greys above honest.
            router.workspace.showOnly(.post(postID))
            windows.register(windowID, router: router, kind: .noteOnly)
            let status = session.status
            router.refuse = { status.refuse($0) }
        }
        .onDisappear {
            windows.unregister(windowID)
            // This window shows exactly one note and never
            // navigates, so its whole leaving story is its teardown.
            SavepointOnLeave.leaving([postID], session: session)
        }
    }
}

// MARK: - The first pass
//
// The context bar is on screen in this window's FIRST pass. A bar inserted one
// runloop late — after the note's books load — lands above a masthead whose
// pixels are already presented and clips its top until a resize repaints
// (R5-11). `ContextBar.hasContent` carries the rule (`isNote`), and
// `NoteWindowFirstPassTests` is the guard.
