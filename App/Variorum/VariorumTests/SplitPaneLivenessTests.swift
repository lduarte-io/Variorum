//
//  SplitPaneLivenessTests.swift
//  VariorumTests
//
//  Two notes side by side with BOTH surfaces mounted, one live and one waiting
//  (`PaneMount.Kind.waiting`, asked for through the workspace's own input). The
//  real shell, driven by the pane model's one focus door: whatever the app has
//  one of is the live pane's after every switch, nothing is rebuilt, and the
//  pane that waits takes no act.
//
//  `SplitShellHarness` mounts and reads; the workspace's input is set before the
//  shell mounts, so the panes are born in the arrangement under test.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Two panes mounted, exactly one of them live", .serialized, .leftWindowsLetGo)
struct SplitPaneLivenessTests {
    private static let roundTrips = 5

    // MARK: - What the app has one of

    /// The detail registration, the routed-command handler, the live editor's
    /// two places and the one text view that takes characters are the active
    /// pane's, with both editors on screen.
    @Test func whatTheAppHasOneOfFollowsTheActivePane() async throws {
        try await withBothMounted { shell in
            @MainActor func check(_ active: Int, _ when: String) {
                let editors = SplitShell.views(EditorTextView.self, in: shell.hosting).filter { $0.window != nil }
                let note = shell.note(in: active)
                #expect(editors.count == 2, "\(when): both panes hold their own editor")
                #expect(editors.filter(\.isEditable).map(ObjectIdentifier.init) == [shell.editor(in: active)].compactMap { $0 }.map(ObjectIdentifier.init),
                        "\(when): one text view takes characters, the active pane's")
                #expect(shell.commands.handlerCount == 1, "\(when)")
                #expect(shell.commands.activePostID == note.id, "\(when)")
                #expect(shell.commands.activeMode == .write, "\(when)")
                #expect(shell.session.editorRouter.active?.postID == note.id, "\(when)")
                #expect(shell.session.editorRouter.editing?.postID == note.id, "\(when)")
            }
            check(1, "the split opened")
            for trip in 1...Self.roundTrips {
                await shell.activate(0)
                check(0, "trip \(trip), A active")
                await shell.activate(1)
                check(1, "trip \(trip), B active")
            }
        }
    }

    /// Nothing is rebuilt by a change of pane.
    @Test func aPaneKeepsTheVeryViewsItHad() async throws {
        try await withBothMounted { shell in
            let texts = [try #require(shell.editor(in: 0)), try #require(shell.editor(in: 1))]
            let scrolls = [try #require(texts[0].enclosingScrollView), try #require(texts[1].enclosingScrollView)]
            for trip in 1...Self.roundTrips {
                for active in [0, 1] {
                    await shell.activate(active)
                    for pane in 0...1 {
                        #expect(shell.editor(in: pane) === texts[pane], "trip \(trip), pane \(shell.name(pane))")
                        #expect(shell.editor(in: pane)?.enclosingScrollView === scrolls[pane], "trip \(trip)")
                    }
                }
            }
        }
    }

    // MARK: - The keyboard

    @Test func theKeyboardIsTheActivePanesAndTypingLandsThere() async throws {
        try await withBothMounted { shell in
            for trip in 1...Self.roundTrips {
                for active in [0, 1] {
                    await shell.activate(active)
                    let text = try #require(shell.editor(in: active))
                    #expect(shell.window.firstResponder === text,
                            "trip \(trip): the keyboard is with \(String(describing: shell.window.firstResponder))")
                    let before = [shell.editor(in: 0)?.string.utf16.count, shell.editor(in: 1)?.string.utf16.count]
                    (shell.window.firstResponder as? NSTextView)?
                        .insertText("q", replacementRange: NSRange(location: NSNotFound, length: 0))
                    let after = [shell.editor(in: 0)?.string.utf16.count, shell.editor(in: 1)?.string.utf16.count]
                    #expect(after[active] == before[active].map { $0 + 1 }, "trip \(trip)")
                    #expect(after[1 - active] == before[1 - active], "trip \(trip): the waiting page did not move")
                }
            }
        }
    }

    /// A pane whose neighbour claims no keyboard — a list — still lets its own
    /// go: a key typed next must not land in the note she left.
    @Test func aPaneThatWaitsKeepsNoKeyboardEvenWhenNobodyTakesIt() async throws {
        try await withBothMounted { shell in
            shell.router.workspace.select(.archived, in: .primary)
            await shell.rest(0.8)
            shell.router.workspace.focus(shell.pane(1))
            await shell.rest(0.8)
            let text = try #require(shell.editor(in: 1))
            #expect(shell.window.firstResponder === text, "the premise: the note has the keyboard")
            shell.router.workspace.focus(.primary)
            await shell.wait("the note's pane waiting") { !text.isEditable }
            #expect(shell.window.firstResponder !== text)
            #expect(shell.commands.handlerCount == 0 && shell.commands.activePostID == nil,
                    "and with a list active, no note answers for the app")
        }
    }

    // MARK: - A waiting pane takes no act

    @Test func aRoutedActAndCommandZReachTheActivePaneAlone() async throws {
        try await withBothMounted { shell in
            await shell.activate(0)
            let a = try #require(shell.editor(in: 0)), b = try #require(shell.editor(in: 1))
            a.setSelectedRange(NSRange(location: shell.a.ranges[1].location + 9, length: 0))
            a.insertText("zebra ", replacementRange: a.selectedRange())
            try #require(a.undoManager?.canUndo == true, "the premise: A has something to undo")
            let typedInA = a.string

            await shell.activate(1)
            b.setSelectedRange(NSRange(location: shell.b.ranges[1].location + 14, length: 0))
            shell.window.firstResponder?.undoManager?.undo()
            #expect(a.string == typedInA, "⌘Z in B is B's")
            let blocks = [try blockCount(shell, 0), try blockCount(shell, 1)]
            #expect(shell.commands.dispatch(.structural(.divide)))
            await shell.wait("the divide in B") { (try? blockCount(shell, 1)) == blocks[1] + 1 }
            #expect(try blockCount(shell, 0) == blocks[0], "a routed divide never reaches the note that waits")
            #expect(a.string == typedInA)

            await shell.activate(0)
            try #require(a.undoManager?.canUndo == true, "and A's own ⌘Z is still there when she comes back")
            a.undoManager?.undo()
            #expect(!a.string.contains("zebra"))
        }
    }

    /// A tray asked for from the waiting pane's own bar opens on ITS note:
    /// the bar makes the pane the active one and leaves the request for its
    /// detail. Both ways round, because which pane hears its verdict first
    /// follows where it stands.
    @Test func aTrayAskedForFromTheWaitingPanesBarOpensOnItsNote() async throws {
        try await withBothMounted { shell in
            for asking in [0, 1, 0] {
                await shell.activate(1 - asking)
                let note = shell.note(in: asking).id
                #expect(!shell.commands.requestNoteTray(TrayRequest(postID: note)), "only the live pane's detail answers")
                // `PaneHost.openTray`'s own two steps.
                shell.router.workspace.focus(shell.pane(asking))
                shell.commands.pendingTrayRequest = TrayRequest(postID: note)
                await shell.wait("pane \(shell.name(asking)) registered") { shell.commands.activePostID == note }
                await shell.rest(0.8)
                #expect(shell.commands.pendingTrayRequest == nil)
                #expect(shell.hasSidePanel(in: asking), "the panel opened in pane \(shell.name(asking))")
            }
        }
    }

    /// Two doors read a fact about the registered note that its detail heard
    /// once: a note that has it still has it when its pane is live again.
    @Test func whatTheMenusKnowOfTheNoteComesBackWithItsPane() async throws {
        try await withBothMounted { shell in
            for (note, day) in [(shell.a, "2026-06-01"), (shell.b, "2026-06-02")] {
                try shell.session.operations.setEntryDate(note.id, entryDate: day)
                _ = try shell.session.operations.saveNoteVersion(note.id)
            }
            for active in [0, 1, 0, 1] {
                await shell.activate(active)
                let day = active == 0 ? "2026-06-01" : "2026-06-02"
                await shell.wait("the note's date") { shell.commands.activeNoteEntryDate == day }
                #expect(shell.commands.activeNoteLatestVersionID != nil, "Compare with Latest Version is still offered")
            }
        }
    }

    // MARK: - The other modes

    /// Every mode's own registrations go with the verdict and come back with
    /// it: the handler, the takes family's and Read's attachments, the lens
    /// report, and the one pane that takes characters.
    @Test(arguments: [PostMode.takes, .read, .lenses, .compare, .blocks, .canvas])
    func aBoardThatWaitsHoldsNothingAndTakesItUpAgain(_ mode: PostMode) async throws {
        try await withBothMounted(fanned: true) { shell in
            await shell.setMode(mode, in: 1)
            let live = Claims(shell)
            #expect(live.registered == shell.b.id && live.mode == mode)
            for trip in 1...3 {
                await shell.activate(0)
                let waiting = Claims(shell)
                #expect(waiting.registered == shell.a.id && waiting.mode == .write, "trip \(trip)")
                #expect(waiting.handlers == 1, "trip \(trip): Write's alone")
                #expect(!waiting.takesBoard && !waiting.readEdit && !waiting.lensReport, "trip \(trip): \(waiting)")
                #expect(waiting.panesTakingCharacters == 0, "trip \(trip): no pane of a waiting board is live")
                #expect(shell.window.firstResponder === shell.editor(in: 0), "trip \(trip)")

                await shell.activate(1)
                await shell.rest(0.6)
                #expect(Claims(shell) == live, "trip \(trip): \(Claims(shell)), and it was \(live)")
            }
        }
    }

    /// The board's ring: the words she had selected in a take are selected when
    /// she comes back, the keyboard with them.
    @Test func aBoardsRingIsWhereSheLeftIt() async throws {
        try await withBothMounted(fanned: true) { shell in
            await shell.setMode(.takes, in: 1)
            let pane = try #require(shell.livePanes(in: 1).first, "the board opens with a live pane")
            let selection = NSRange(location: 4, length: 11)
            pane.setSelectedRange(selection)
            for trip in 1...3 {
                await shell.activate(0)
                await shell.activate(1)
                await shell.rest(0.4)
                #expect(shell.livePanes(in: 1) == [pane], "trip \(trip): the same pane, live again")
                #expect(pane.selectedRange() == selection, "trip \(trip)")
                #expect(shell.window.firstResponder === pane, "trip \(trip)")
            }
        }
    }

    /// Paged Read turns its leaves on the window's arrow keys, so only the live
    /// pane's may listen. The pages stand alone here, in a window of ordinary
    /// width, with the verdict handed to them as the pane host hands it; the
    /// oracle is the words on the leaves, before and after a real arrow key.
    @Test func pagesTurnOnAnArrowOnlyWhileTheirPaneIsLive() async throws {
        try await SplitWorld.withStore(voice: .terminal) { session in
            let note = try SplitWorld.seed(session, title: "The first note", mark: "A", count: 60, fanned: false)
            defer { SplitWorld.forget([note], session) }
            let verdict = HandedVerdict()
            let size = CGSize(width: 1100, height: 750)
            let window = UnconstrainedWindow(
                contentRect: CGRect(origin: .zero, size: size),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let hosting = NSHostingView(rootView: PagesInAPane(session: session, postID: note.id, verdict: verdict)
                .environment(ThemeStore(session: session)))
            hosting.frame = NSRect(origin: .zero, size: size)
            // Holds the keyboard and is no text, so the arrows are the pages'
            // to take and an arrow nobody takes ends here.
            let content = QuietKeys(frame: hosting.frame)
            content.addSubview(hosting)
            window.contentView = content
            window.makeKeyAndOrderFront(nil)
            window.makeFirstResponder(content)
            defer {
                window.orderOut(nil)
                window.close()
            }
            @MainActor func leaves() -> [NSRange] {
                SplitShell.views(PageFrameNSView.self, in: hosting).map(\.visibleRange).filter { $0.length > 0 }
            }
            try #require(await HostedEventWait.until(window, hosting) { leaves().count == 2 }, "two leaves are drawn")

            for (step, mount) in [PaneMount.Kind.waiting, .live, .waiting, .live].enumerated() {
                verdict.mount = mount
                for _ in 1...5 { await HostedEventWait.turn(window, hosting) }
                let shown = leaves()
                NSApp.sendEvent(try #require(NSEvent.keyEvent(
                    with: .keyDown, location: .zero, modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                    context: nil, characters: "\u{F703}", charactersIgnoringModifiers: "\u{F703}",
                    isARepeat: false, keyCode: PageTurnKeys.rightArrowKeyCode)))
                for _ in 1...10 { await HostedEventWait.turn(window, hosting) }
                if mount.isLive {
                    #expect(leaves() != shown, "step \(step): live, the arrow turns the leaves")
                } else {
                    #expect(leaves() == shown, "step \(step): waiting, an arrow meant for the other pane turned them")
                }
            }
        }
    }

    /// The same beside a second note, where she would meet it: the arrows of the
    /// active pane turn nothing in the waiting one, which goes on showing the
    /// very leaves she left. Where a waiting pane does not keep its surface the
    /// pages go with it, and she presses for them again when she is back.
    @Test(arguments: [true, false])
    func aWaitingPanesPagesListenToNoArrow(_ keepsWaiting: Bool) async throws {
        // The pages are where a side column that never rests would hang the host.
        try await ColumnTurns.counted(ReadModeView.indexColumnWidthKey, least: Double(NoteIndexColumn.minimumWidth)) { turns in
            try await withBothMounted(keepsWaiting: keepsWaiting) { shell in
                turns.begin(in: shell.window)
                await shell.setMode(.read, in: 1)
                let monitors = { SplitShell.views(PageTurnKeyMonitor.MonitorView.self, in: shell.hosting).count }
                try shell.press(segment: 1, ofSwitch: 0, in: 1)
                try #require(await shell.wait("the page, with its own switch") { shell.segmented(in: 1).count == 2 })
                #expect(ReadModeView.rememberedFace(postID: shell.b.id) == .read, "the premise: `read` was pressed")
                @MainActor func showPages() async throws {
                    try shell.press(segment: 1, ofSwitch: 1, in: 1)
                    try #require(await shell.wait("the pages, drawn and listening") {
                        monitors() == 1 && !shell.leaves(in: 1).isEmpty
                    })
                }
                try await showPages()
                let left = shell.leaves(in: 1)
                for trip in 1...3 {
                    await shell.activate(0)
                    #expect(monitors() == 0, "trip \(trip): an arrow in the other pane turns nothing here")
                    #expect(shell.leaves(in: 1) == (keepsWaiting ? left : []), "trip \(trip): the waiting pane shows the leaves she left")
                    await shell.activate(1)
                    guard keepsWaiting else {
                        try #require(await shell.wait("the page again") { shell.segmented(in: 1).count == 2 })
                        try await showPages()
                        #expect(shell.leaves(in: 1).map(\.shows) == left.map(\.shows), "trip \(trip): the same words")
                        continue
                    }
                    #expect(monitors() == 1, "trip \(trip): and they listen again")
                    #expect(shell.leaves(in: 1) == left, "trip \(trip)")
                }
            }
            let endless = turns.endless, said = turns.said
            #expect(!endless, "the contents column never came to rest: \(said)")
        }
    }

    // MARK: - Born waiting

    /// The window stops being the key one (both panes draw the read tier, as
    /// they always have) and is key again: the pane she was in is live, and the
    /// other's surface is born in a pane that waits. It claims nothing, and its
    /// page is where she left it.
    @Test func aSurfaceBornInAWaitingPaneClaimsNothing() async throws {
        let registry = WindowRegistry()
        try await withBothMounted(blocks: 120, registry: registry) { shell in
            await shell.activate(0)
            await shell.scroll(0, by: 2_113)
            let left = shell.read(0).line
            await shell.activate(1)
            let mine = try #require(registry.activeWindowID)
            let other = UUID()
            registry.register(other, router: ShellRouter(), kind: .full)
            registry.noteKey(other)
            await shell.wait("no editor in a window that is not key") {
                SplitShell.views(EditorTextView.self, in: shell.hosting).filter { $0.window != nil }.isEmpty
            }
            #expect(shell.commands.handlerCount == 0 && shell.commands.activePostID == nil)

            registry.noteKey(mine)
            await shell.wait("both editors again") { shell.editor(in: 0) != nil && shell.editor(in: 1) != nil }
            await shell.rest(1)
            #expect(shell.commands.handlerCount == 1 && shell.commands.activePostID == shell.b.id)
            #expect(shell.session.editorRouter.active?.postID == shell.b.id)
            #expect(shell.window.firstResponder === shell.editor(in: 1))
            #expect(shell.editor(in: 0)?.isEditable == false)
            #expect(left != nil && shell.read(0).line == left,
                    "she left it at \(String(describing: left)); it came back at \(String(describing: shell.read(0).line))")
        }
    }

    // MARK: - The rig

    /// Two long notes side by side, B active, each pane keeping its own surface
    /// unless told otherwise.
    private func withBothMounted(
        blocks: Int = 24, fanned: Bool = false, keepsWaiting: Bool = true,
        registry: WindowRegistry = WindowRegistry(),
        _ body: @MainActor (SplitShell) async throws -> Void
    ) async throws {
        try await SplitWorld.withStore(voice: .terminal) { session in
            let a = try SplitWorld.seed(session, title: "The first note", mark: "A", count: blocks, fanned: fanned)
            let b = try SplitWorld.seed(session, title: "The second note", mark: "B", count: blocks, fanned: fanned)
            defer { SplitWorld.forget([a, b], session) }
            let router = ShellRouter()
            router.workspace.keepsWaitingSurfaces = keepsWaiting
            let (window, hosting) = SplitWorld.mount(
                session: session, router: router, registry: registry, size: SplitFit.laptop.size)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let shell = SplitShell(
                session: session, router: router, window: window, hosting: hosting,
                fit: .laptop, a: a, b: b)
            try await shell.openSplit()
            try await body(shell)
        }
    }

    private func blockCount(_ shell: SplitShell, _ pane: Int) throws -> Int {
        try shell.session.database.read {
            try Queries.renderPost($0, containerID: shell.note(in: pane).id).count
        }
    }

    /// What the app holds for pane B's surface right now.
    private struct Claims: Equatable, CustomStringConvertible {
        let registered: String?
        let mode: PostMode?
        let handlers: Int
        let takesBoard: Bool
        let readEdit: Bool
        let lensReport: Bool
        let panesTakingCharacters: Int

        @MainActor init(_ shell: SplitShell) {
            registered = shell.commands.activePostID
            mode = shell.commands.activeMode
            handlers = shell.commands.handlerCount
            takesBoard = shell.commands.takesBoardAttached
            readEdit = shell.commands.readEditAttached
            lensReport = shell.commands.lensBoard != nil
            panesTakingCharacters = shell.livePanes(in: 1).count
        }

        var description: String {
            "handlers \(handlers), takes board \(takesBoard), read edit \(readEdit), lens report \(lensReport), "
                + "live panes \(panesTakingCharacters), mode \(mode?.rawValue ?? "none")"
        }
    }
}

/// The pane's verdict, handed to a view that stands alone.
@MainActor
@Observable
private final class HandedVerdict {
    var mount = PaneMount.Kind.live
}

private struct PagesInAPane: View {
    let session: AppSession
    let postID: String
    let verdict: HandedVerdict

    var body: some View {
        NotePagesView(session: session, postID: postID)
            .environment(\.paneMount, verdict.mount)
    }
}

private final class QuietKeys: NSView {
    override var acceptsFirstResponder: Bool { true }
    override func keyDown(with event: NSEvent) {}
}

@MainActor
extension SplitShell {
    func inPane<V: NSView>(_ type: V.Type, _ index: Int) -> [V] {
        let pane = paneRect(index)
        return Self.views(type, in: hosting).filter {
            let r = $0.convert($0.bounds, to: hosting)
            return $0.window != nil && r.midX > pane.minX && r.midX < pane.maxX
        }
    }

    /// The panes of a board that take characters.
    func livePanes(in index: Int) -> [PaneTextView] {
        inPane(PaneTextView.self, index).filter(\.isEditable)
    }

    /// The leaves of paper a pane has words drawn on: each page's own view and
    /// what it shows of the note.
    struct Leaf: Equatable {
        let view: ObjectIdentifier
        let shows: NSRange
    }

    func leaves(in index: Int) -> [Leaf] {
        inPane(PageFrameNSView.self, index)
            .filter { $0.visibleRange.length > 0 }
            .map { Leaf(view: ObjectIdentifier($0), shows: NSRange(location: $0.visibleRange.location, length: $0.visibleRange.length)) }
    }

    /// Her press on a segmented switch, by the control's own action. The segment
    /// is named by its PLACE: SwiftUI gives its segments no tags, so
    /// `selectSegment(withTag:)` finds none and presses nothing.
    func press(segment: Int, ofSwitch switchIndex: Int, in index: Int) throws {
        let switches = segmented(in: index)
        let control = try #require(
            switches.indices.contains(switchIndex) ? switches[switchIndex] : nil,
            "pane \(name(index)) shows \(switches.count) segmented switches")
        control.selectedSegment = segment
        _ = control.sendAction(control.action, to: control.target)
    }

    func segmented(in index: Int) -> [NSSegmentedControl] {
        inPane(NSSegmentedControl.self, index).sorted {
            $0.convert($0.bounds, to: hosting).minX < $1.convert($1.bounds, to: hosting).minX
        }
    }

    /// The pane's page has given room to a side panel.
    func hasSidePanel(in index: Int) -> Bool {
        guard let page = mainPage(in: index) else { return false }
        let pane = paneRect(index)
        return page.convert(page.bounds, to: hosting).maxX < pane.maxX - 120
    }
}

// MARK: - Windows, as they are

/// **A window that stops being the key one is untouched by any of this**: its
/// panes draw the read tier and come back where they were, whether or not its
/// workspace keeps waiting surfaces. A characterization of today's numbers — the
/// words 72 pt higher with no masthead above them, the page at its top, the
/// column the pane's whole width — so a change to it is a change somebody
/// made on purpose.
@MainActor
@Suite("A window that is not the key one, as it is today", .serialized, .leftWindowsLetGo)
struct SplitWindowsUnchangedTests {
    @Test(arguments: SplitFit.allCases, [false, true])
    func theOtherWindowBecomingKeyReadsAsItDoes(_ fit: SplitFit, _ keepsWaiting: Bool) async throws {
        try await SplitWorld.withStore(voice: .terminal) { session in
            let notes = [
                try SplitWorld.seed(session, title: "The first note", mark: "A", count: 120, fanned: false),
                try SplitWorld.seed(session, title: "The second note", mark: "B", count: 120, fanned: false),
            ]
            defer { SplitWorld.forget(notes, session) }
            let registry = WindowRegistry()
            let routers = [ShellRouter(), ShellRouter()]
            for router in routers { router.workspace.keepsWaitingSurfaces = keepsWaiting }
            let mounts = routers.map {
                SplitWorld.mount(session: session, router: $0, registry: registry, size: fit.size)
            }
            defer { for (window, _) in mounts { window.orderOut(nil); window.close() } }
            @MainActor func rest(_ seconds: TimeInterval) async {
                let deadline = Date().addingTimeInterval(seconds)
                repeat { for (window, hosting) in mounts { await HostedEventWait.turn(window, hosting) } }
                    while Date() < deadline
            }
            @MainActor func read(_ i: Int) -> SplitPaneReading {
                SplitShell.read(
                    pane: SplitShell.paneRects(in: mounts[i].1).first ?? .null, of: mounts[i].1, note: notes[i])
            }
            @MainActor func makeKey(_ i: Int) async {
                NotificationCenter.default.post(name: NSWindow.didBecomeKeyNotification, object: mounts[i].0)
                await rest(1.6)
            }
            await rest(1)
            for i in 0...1 { routers[i].pendingSelection = .post(notes[i].id) }
            await rest(2)
            await makeKey(0)
            if let page = SplitShell.wholeNoteView(
                in: SplitShell.paneRects(in: mounts[0].1).first ?? .null, of: mounts[0].1, note: notes[0])?
                .enclosingScrollView {
                SplitShell.scroll(page, by: 2_113)
            }
            await rest(0.8)
            let before = read(0)
            #expect(before.surface == .write && (before.line?.block ?? 0) > 5, "the premise: \(before)")
            #expect(session.commandRouter.activePostID == notes[0].id && session.commandRouter.handlerCount == 1)

            await makeKey(1)
            let away = read(0)
            #expect(away.surface == .readProse)
            #expect(abs(before.firstLineTop - away.firstLineTop - 72) <= 1,
                    "\(pt(before.firstLineTop)) → \(pt(away.firstLineTop))")
            #expect(away.line?.offset == 0, "its page is at the top: \(String(describing: away.line))")
            #expect(abs(away.columnWidth - (away.pane.width - 56)) <= 1,
                    "a column of \(pt(away.columnWidth)) in a pane of \(pt(away.pane.width))")
            #expect(read(1).surface == .write)
            #expect(session.commandRouter.activePostID == notes[1].id && session.commandRouter.handlerCount == 1)

            await makeKey(0)
            let back = read(0)
            #expect(back.surface == .write && back.line == before.line,
                    "\(String(describing: before.line)) → \(String(describing: back.line))")
            #expect(abs(back.firstLineTop - before.firstLineTop) <= 1 && abs(back.columnWidth - before.columnWidth) <= 1)
            #expect(read(1).surface == .readProse)
            #expect(session.commandRouter.activePostID == notes[0].id && session.commandRouter.handlerCount == 1)
        }
    }
}
