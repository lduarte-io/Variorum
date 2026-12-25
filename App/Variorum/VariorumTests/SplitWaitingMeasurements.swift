//
//  SplitWaitingMeasurements.swift
//  VariorumTests
//
//  What a pane that waits does to the pane she is in, and what it costs.
//  Measurements, printed with the prefix `[VX-1397]`: a case fails only when
//  the instrument could not read. The pins are elsewhere.
//

import AppKit
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// Two readings the split's rules are decided on
/// (`notes/plans/fixes/vx-1397-split-holds-still.md`, the ruling on what stands
/// over a waiting page, row 10 and the table's last paragraph).
@MainActor
@Suite("What stands over a waiting page, measured (VX-1397)", .serialized, .leftWindowsLetGo)
struct SplitStandingMeasurements {
    private func say(_ words: String) { print("[VX-1397] \(words)") }

    /// A find bar in each pane, each searching for its own word. macOS keeps the
    /// words searched for on one pasteboard: does searching in one pane change
    /// the word, the match or the count the other shows?
    @Test func aFindBarInEachPane() async throws {
        try await SplitWorld.keepingTheFindPasteboard {
            try await SplitWorld.withSplit(.laptop) { shell in
                var models: [EditorViewModel?] = [nil, nil]
                for i in [0, 1] {
                    await shell.activate(i)
                    models[i] = shell.session.editorRouter.active
                }
                @MainActor func find(_ action: NSTextFinder.Action, in i: Int) async {
                    let item = NSMenuItem()
                    item.tag = action.rawValue
                    shell.editor(in: i)?.performTextFinderAction(item)
                    await shell.rest(0.3)
                }
                @MainActor func field(in i: Int) -> NSTextField? {
                    guard let bar = shell.editor(in: i)?.enclosingScrollView?.findBarView else { return nil }
                    return SplitShell.views(NSTextField.self, in: bar).first(where: \.isEditable)
                }
                /// Her word, typed into the bar's own field and sent as ⏎ sends it.
                @MainActor func search(_ word: String, in i: Int) async throws {
                    let field = try #require(field(in: i), "pane \(shell.name(i)) has its find bar's field")
                    field.stringValue = word
                    field.sendAction(field.action, to: field.target)
                    await shell.rest(0.4)
                }
                @MainActor func tell(_ when: String) {
                    let board = NSPasteboard(name: .find).string(forType: .string) ?? "nothing"
                    for i in 0...1 {
                        let r = shell.read(i)
                        let text = (shell.editor(in: i)?.string ?? "") as NSString
                        let selected = r.selection.length > 0 && r.selection.upperBound <= text.length
                            ? "\"\(text.substring(with: r.selection))\" at \(r.selection.location)" : "nothing"
                        say("find · \(when) · pane \(shell.name(i)): bar \(r.findBarShown ? "up" : "no") · its field says \"\(field(in: i)?.stringValue ?? "-")\" · selected \(selected) · its count says \(models[i]?.findReadout ?? "nothing") · line \(r.line?.description ?? "-")")
                    }
                    say("find · \(when) · the pasteboard holds \"\(board)\"")
                }

                await shell.activate(0)
                await find(.showFindInterface, in: 0)
                try await search("harbor", in: 0)
                for _ in 1...2 { await find(.nextMatch, in: 0) }
                tell("A searched for harbor")
                await shell.activate(1)
                tell("then B active")
                await find(.showFindInterface, in: 1)
                tell("then B's bar shown")
                try await search("light", in: 1)
                for _ in 1...2 { await find(.nextMatch, in: 1) }
                tell("B searched for light")
                await shell.activate(0)
                tell("then A active again")
                await find(.nextMatch, in: 0)
                tell("then \u{2318}G in A")
                await find(.nextMatch, in: 0)
                tell("then \u{2318}G in A once more")
                await shell.activate(1)
                await find(.nextMatch, in: 1)
                tell("then B active and \u{2318}G in B")
                shell.picture("two-find-bars")
                #expect(shell.read(0).findBarShown && shell.read(1).findBarShown, "the instrument had a bar in each pane")
            }
        }
    }

    /// One press in the other pane while a popover is up: does it close the
    /// popover AND make that pane the active one AND put the caret where it fell?
    /// The commit's name (its bar owns it) and the note's books (a view owns it).
    @Test(arguments: ["the commit's name", "the note's books"])
    func onePressWhileAPopoverIsUp(_ which: String) async throws {
        try await SplitWorld.withSplit(.laptop) { shell in
            await shell.activate(0)
            let editor = try #require(shell.editor(in: 0))
            editor.setSelectedRange(NSRange(location: shell.a.ranges[1].location + 9, length: 0))
            editor.insertText("zebra ", replacementRange: editor.selectedRange())
            await shell.rest(0.6)
            @MainActor func popovers() -> [NSWindow] {
                NSApp.windows.filter { $0.isVisible && String(describing: type(of: $0)).contains("Popover") }
            }
            @MainActor func commits() throws -> Int {
                try shell.session.database.read {
                    try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM commit_point") ?? -1
                }
            }
            let before = popovers().count
            if which == "the commit's name" {
                #expect(shell.commands.dispatch(.commit))
            } else {
                // The path chip leads the masthead's second row.
                let pane = shell.paneRect(0), page = shell.read(0).pageTop
                try await shell.click(CGPoint(x: pane.minX + 40, y: pane.minY + page - 21), in: 0)
            }
            let up = await HostedEventWait.until(shell.window, shell.hosting, within: 4) { popovers().count > before }
            say("popover · \(which) · up: \(up) (\(popovers().count) on screen) · commits \(try commits())")
            guard up else {
                Issue.record("the instrument never put \(which) on screen")
                return
            }
            let waiting = try #require(shell.editor(in: 1))
            let clicked = shell.b.ranges[2].location + 12
            let heard = try #require(shell.catcher(in: 1)).focusRequests
            let at = try shell.point(ofCharacter: clicked, in: waiting)
            try #require(NSApp.isActive, "a queued click reaches its view only in the app that is in front")
            NSApp.postEvent(try shell.event(.leftMouseDown, at: at), atStart: false)
            NSApp.postEvent(try shell.event(.leftMouseUp, at: at, after: 0.06), atStart: false)
            await shell.rest(1.2)
            say("popover · \(which) · one press in pane B: the pane heard \((shell.catcher(in: 1)?.focusRequests ?? 0) - heard) · active pane \(shell.router.workspace.focusedPane == shell.pane(1) ? "B" : "A") · popovers on screen \(popovers().count - before) · caret in B \(waiting.selectedRange()), clicked \(clicked) · the keyboard is B's: \(shell.window.firstResponder === waiting) · commits \(try commits())")
        }
    }
}

/// What a keystroke costs beside a waiting note, what a change of pane lays out,
/// and which arrangement makes SwiftUI complain. **Condition (ii) of the ruling
/// on P3 is read from the first**: a keystroke must not slow with the length of
/// the note that waits beside it. Asked of a quiet Mac; the load is printed.
@MainActor
@Suite("What a waiting pane costs, measured (VX-1397)", .serialized, .leftWindowsLetGo)
struct WaitingPaneCostMeasurements {
    private static let rounds = 3
    private static let keys = 40

    private func say(_ words: String) { print("[VX-1397] \(words)") }

    /// Blocks of the note beside, nil for no split. The arrangements are taken in
    /// turn, three times over, so a drift of the machine falls on all of them.
    /// Every row says what the other pane holds, read off the screen: the same
    /// test measures a waiting surface and the read tier.
    @Test func aKeystrokeBesideAWaitingNote() async throws {
        let arrangements: [Int?] = [nil, 120, 1_200]
        var typed: [[Double]] = [[], [], []], drawn = typed, whole = typed, idle = typed
        var wholeOfAll = typed, idleOfAll = typed, net = typed
        var held: [Set<String>] = [[], [], []]
        for round in 1...Self.rounds {
            for (k, beside) in arrangements.enumerated() {
                try await withNote(beside: beside) { shell, editor in
                    editor.setSelectedRange(NSRange(location: shell.a.ranges[60].location + 20, length: 0))
                    editor.scrollRangeToVisible(editor.selectedRange())
                    await shell.rest(1)
                    // The key itself, and the display pass that shows it.
                    var each: (key: [Double], draw: [Double]) = ([], [])
                    for i in 0..<Self.keys {
                        let start = Self.wall()
                        editor.insertText(i % 6 == 5 ? " " : "a", replacementRange: NSRange(location: NSNotFound, length: 0))
                        let mid = Self.wall()
                        HostedEventWait.draw(shell.window, shell.hosting)
                        each.key.append(Self.ms(start, mid))
                        each.draw.append(Self.ms(mid, Self.wall()))
                        await HostedEventWait.turn(shell.window, shell.hosting)
                    }
                    await shell.rest(2)
                    // Everything the main thread does for one key: the key, its
                    // display, the save that follows and every read the save
                    // wakes. Then the same stretch with no key. The database
                    // reads on threads of its own, so both stretches are read a
                    // second time over every thread of the process; `more` is a
                    // key's stretch less the one at rest that follows it.
                    var all: [Double] = [], none: [Double] = []
                    var every: (whole: [Double], rest: [Double], more: [Double]) = ([], [], [])
                    for _ in 1...6 {
                        let start = Self.mainThread(), startOfAll = Self.everyThread()
                        editor.insertText("b", replacementRange: NSRange(location: NSNotFound, length: 0))
                        await shell.rest(1.5)
                        let end = Self.mainThread(), endOfAll = Self.everyThread()
                        await shell.rest(1.5)
                        all.append(Self.ms(start, end))
                        none.append(Self.ms(end, Self.mainThread()))
                        let whole = Self.ms(startOfAll, endOfAll), rest = Self.ms(endOfAll, Self.everyThread())
                        every.whole.append(whole)
                        every.rest.append(rest)
                        every.more.append(whole - rest)
                    }
                    typed[k] += each.key
                    drawn[k] += each.draw
                    whole[k] += all
                    idle[k] += none
                    wholeOfAll[k] += every.whole
                    idleOfAll[k] += every.rest
                    net[k] += every.more
                    let holds = beside == nil ? "no other pane" : "the other pane holds \(Self.held(beside: shell) ?? "neither")"
                    held[k].insert(holds)
                    say("typing · round \(round) · \(Self.name(beside)) · \(holds) · key \(Self.row(each.key)) · display \(Self.row(each.draw)) · whole \(Self.row(all)) · the same stretch at rest \(Self.row(none)) · every thread, whole \(Self.row(every.whole)) · every thread, at rest \(Self.row(every.rest)) · every thread, whole less rest \(Self.row(every.more)) · load \(Self.load())")
                }
            }
        }
        for (k, beside) in arrangements.enumerated() {
            say("TYPING · \(Self.name(beside)) · \(held[k].sorted().joined(separator: ", then ")) · key \(Self.row(typed[k])) · display \(Self.row(drawn[k])) · whole \(Self.row(whole[k])) · at rest \(Self.row(idle[k])) · every thread, whole \(Self.row(wholeOfAll[k])) · every thread, at rest \(Self.row(idleOfAll[k])) · every thread, whole less rest \(Self.row(net[k]))")
        }
        #expect(typed.allSatisfy { $0.count == Self.rounds * Self.keys }
                    && (whole + wholeOfAll).allSatisfy { $0.count == Self.rounds * 6 },
                "the instrument read every arrangement")
    }

    /// The text a waiting pane has laid out, before a change of pane and after:
    /// a paragraph laid out again is a new fragment. For a board, the passes its
    /// text panes were given and the heights they published.
    @Test(arguments: [PostMode.write, .takes, .read, .lenses, .compare, .blocks])
    func whatAChangeOfPaneLaysOut(_ mode: PostMode) async throws {
        try await SplitWorld.withSplit(.laptop, fanned: true) { shell in
            if mode != .write { await shell.setMode(mode, in: 1) }
            if let page = shell.mainPage(in: 1) { SplitShell.scroll(page, by: 1_507) }
            await shell.rest(1.2)
            for (what, target) in [("starts to wait", 0), ("is live again", 1), ("starts to wait", 0), ("is live again", 1)] {
                let fragments = Self.fragments(shell.editor(in: 1)), panes = Self.passes(shell.inPane(PaneTextView.self, 1))
                let thread = Self.mainThread()
                await shell.activate(target)
                let spent = Self.ms(thread, Self.mainThread())
                let now = Self.fragments(shell.editor(in: 1)), after = Self.passes(shell.inPane(PaneTextView.self, 1))
                say("switch · B in \(mode.rawValue) \(what) · \(now.count) paragraphs drawn, \(now.subtracting(fragments).count) of them laid out again · \(after.panes) text panes, \(after.passes - panes.passes) layout passes, \(after.widths - panes.widths) at a new width, \(after.heights - panes.heights) heights published · main thread \(String(format: "%.0f", spent)) ms with \(String(format: "%.1f", 0.8)) s of rest in it")
            }
        }
    }

    /// SwiftUI's own complaints ("tried to update multiple times per frame",
    /// "Geometry action is cycling between duplicate values") go to the console;
    /// each act here is bracketed by a line of its own, so the log says which act
    /// each belongs to. The arrangements take one suspect away at a time: the
    /// read tier (a waiting surface instead), the sidebar's lists (hidden).
    @Test(arguments: [true, false], [true, false])
    func whichActMakesSwiftUIComplain(_ keepsWaiting: Bool, _ sidebar: Bool) async throws {
        try await SplitWorld.withStore(voice: .terminal) { session in
            let a = try SplitWorld.seed(session, title: "The first note", mark: "A", count: 60, fanned: false)
            let b = try SplitWorld.seed(session, title: "The second note", mark: "B", count: 60, fanned: false)
            defer { SplitWorld.forget([a, b], session) }
            let router = ShellRouter()
            router.workspace.keepsWaitingSurfaces = keepsWaiting
            router.sidebarShown = sidebar
            let tag = "complaints · the other pane \(keepsWaiting ? "keeps its surface" : "draws the read tier") · sidebar \(sidebar ? "shown" : "hidden")"
            say("\(tag) · ACT the shell opens")
            let (window, hosting) = SplitWorld.mount(session: session, router: router, size: SplitFit.laptop.size)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let shell = SplitShell(
                session: session, router: router, window: window, hosting: hosting, fit: .laptop, a: a, b: b)
            await shell.wait("the shell at the Bookcase") { router.workspace.history().current == .shelf }
            await shell.rest(1)
            say("\(tag) · ACT the first note opens")
            router.pendingSelection = .post(a.id)
            await shell.wait("A's editor") { !SplitShell.views(EditorTextView.self, in: hosting).isEmpty }
            await shell.rest(1.5)
            say("\(tag) · ACT the second opens beside it")
            router.openBeside(.post(b.id))
            await shell.rest(2)
            let other = try #require(router.workspace.panes.last)
            for (word, pane) in [("A", PaneID.primary), ("B", other), ("A", .primary)] {
                say("\(tag) · ACT pane \(word) made active")
                router.workspace.focus(pane)
                await shell.rest(2)
            }
            say("\(tag) · ACT the waiting pane scrolled")
            if let page = SplitShell.wholeNoteView(
                in: SplitShell.paneRects(in: hosting).last ?? .null, of: hosting, note: b)?.enclosingScrollView {
                SplitShell.scroll(page, by: 900)
            }
            await shell.rest(1.5)
            say("\(tag) · ACT over")
        }
    }

    // MARK: - The instrument

    private func withNote(
        beside: Int?, _ body: @MainActor (SplitShell, EditorTextView) async throws -> Void
    ) async throws {
        try await SplitWorld.withStore(voice: .terminal) { session in
            let a = try SplitWorld.seed(session, title: "The first note", mark: "A", count: 120, fanned: false)
            let b = try SplitWorld.seed(session, title: "The second note", mark: "B", count: beside ?? 1, fanned: false)
            defer { SplitWorld.forget([a, b], session) }
            let router = ShellRouter()
            // One pane has the width it has in the split, so the same lines wrap.
            let whole = SplitFit.laptop.size
            let size = beside == nil ? CGSize(width: whole.width - 519, height: whole.height) : whole
            let (window, hosting) = SplitWorld.mount(session: session, router: router, size: size)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let shell = SplitShell(
                session: session, router: router, window: window, hosting: hosting, fit: .laptop, a: a, b: b)
            if beside == nil {
                await shell.wait("the shell at the Bookcase") { router.workspace.history().current == .shelf }
                router.pendingSelection = .post(a.id)
                await shell.wait("the note on screen") { (shell.editor(in: 0)?.string.utf16.count ?? 0) >= a.length }
                await shell.rest(1)
            } else {
                try await shell.openSplit()
                await shell.activate(0)
                #expect(Self.held(beside: shell) != nil, "the instrument read what the pane beside holds")
            }
            try await body(shell, try #require(shell.editor(in: 0)))
        }
    }

    /// What the pane beside the active one holds, off the view that draws its
    /// note: nil where that is neither of the two (an editor that takes edits).
    private static func held(beside shell: SplitShell) -> String? {
        guard let view = shell.wholeNoteView(in: 1) else { return nil }
        guard let editor = view as? EditorTextView else { return "the read tier" }
        return editor.isEditable ? nil : "a waiting surface"
    }

    /// The fragments standing in the viewport, by identity.
    private static func fragments(_ view: NSTextView?) -> Set<ObjectIdentifier> {
        guard let layout = view?.textLayoutManager,
              let range = layout.textViewportLayoutController.viewportRange else { return [] }
        var found = Set<ObjectIdentifier>()
        layout.enumerateTextLayoutFragments(from: range.location, options: []) { fragment in
            guard fragment.rangeInElement.location.compare(range.endLocation) == .orderedAscending else { return false }
            found.insert(ObjectIdentifier(fragment))
            return true
        }
        return found
    }

    private static func passes(_ panes: [PaneTextView]) -> (panes: Int, passes: Int, widths: Int, heights: Int) {
        var heights = 0
        #if DEBUG
        heights = panes.map(\.heightsPublished).reduce(0, +)
        #endif
        return (panes.count, panes.map(\.sameWidthPassesRun).reduce(0, +) + panes.map(\.widthPassesRun).reduce(0, +),
                panes.map(\.widthPassesRun).reduce(0, +), heights)
    }

    private static func name(_ beside: Int?) -> String { beside.map { "beside \($0) blocks" } ?? "no split" }

    private static func wall() -> UInt64 { clock_gettime_nsec_np(CLOCK_UPTIME_RAW) }
    /// Time this thread has computed: a wait costs it nothing.
    private static func mainThread() -> UInt64 { clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID) }
    /// Time every thread of the process has computed, this one included.
    private static func everyThread() -> UInt64 { clock_gettime_nsec_np(CLOCK_PROCESS_CPUTIME_ID) }
    private static func ms(_ from: UInt64, _ to: UInt64) -> Double { Double(to - from) / 1_000_000 }

    /// The middle, the quarter above it and the worst, in milliseconds.
    private static func row(_ all: [Double]) -> String {
        let s = all.sorted()
        guard let worst = s.last else { return "nothing" }
        return String(format: "%.2f · %.2f · %.2f ms", s[s.count / 2], s[s.count * 3 / 4], worst)
    }

    private static func load() -> String {
        var loads = [Double](repeating: 0, count: 3)
        return getloadavg(&loads, 3) > 0 ? String(format: "%.1f", loads[0]) : "?"
    }
}
