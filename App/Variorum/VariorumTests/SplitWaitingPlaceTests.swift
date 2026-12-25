//
//  SplitWaitingPlaceTests.swift
//  VariorumTests
//
//  Two more of the split's places that hold still. Where she scrolls a pane
//  while it waits is where it opens, in every mode (Write's own case is
//  `SplitFocusStabilityTests`'); and a pane that holds no note — a list, a
//  book — keeps its page's place in the pane too, whichever pane is the active
//  one.
//

import AppKit
import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("A waiting pane opens where she scrolled it, and a list beside her note stands still",
       .serialized, .leftWindowsLetGo)
struct SplitWaitingPlaceTests {
    @Test(arguments: [PostMode.takes, .read, .lenses, .compare, .blocks])
    func aBoardSheScrolledWhileItWaitedOpensThere(_ mode: PostMode) async throws {
        try await opens(mode, after: .steps) { waiting, active in
            #expect(active.stands(where: waiting, within: 1),
                    "\(mode.rawValue): waiting, she scrolled it to \(waiting); active, it stands at \(active)")
        }
    }

    /// The same, after one jump far into a waiting Compare whose columns are
    /// narrow: it lands among rows that were never drawn.
    @Test func aCompareSheJumpedFarIntoWhileItWaitedOpensThere() async throws {
        try await opens(.compare, after: .jump) { waiting, active in
            #expect(active.stands(where: waiting, within: 1),
                    "Compare, after a jump: waiting, she scrolled it to \(waiting); active, it stands at \(active)")
        }
    }

    private func opens(
        _ mode: PostMode, after how: SplitShell.HerScroll,
        _ judge: @MainActor (_ waiting: SplitModeStabilityTests.Page, _ active: SplitModeStabilityTests.Page) -> Void
    ) async throws {
        try await SplitWorld.withSplit(.laptop, fanned: true) { shell in
            await shell.setMode(mode, in: 1)
            await shell.activate(0)
            let page = try #require(shell.mainPage(in: 1), "the waiting board's page scrolls")
            let range = max(0, (page.documentView?.frame.height ?? 0) - page.contentView.bounds.height)
            await shell.scroll(page, by: min(range * 0.4, 1_811).rounded(), how)
            await shell.rest(1.2)
            let waiting = SplitModeStabilityTests.Page(shell, 1)
            #expect(waiting.offset > 100, "the instrument scrolled the waiting board: \(waiting)")
            if how == .jump { shell.sayTopPane(in: 1, beside: waiting, "laptop, \(mode.rawValue), jumped while it waited") }
            await shell.activate(1)
            await shell.rest(1)
            let active = SplitModeStabilityTests.Page(shell, 1)
            #expect(shell.commands.activeMode == mode)
            judge(waiting, active)
            #expect(active.fills(sameRectangleAs: waiting, within: 1),
                    "\(mode.rawValue): \(waiting.rectangle) → \(active.rectangle)")
        }
    }

    /// A door into a note at a block is spent when it lands. The shell makes a
    /// note's surface again when its window is the key one again, and that is
    /// not a navigation: she comes back to the caret she left, never to the block
    /// the door had named.
    @Test func aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock() async throws {
        try await SplitWorld.withStore(voice: .terminal) { session in
            let note = try SplitWorld.seed(session, title: "The note", mark: "A", count: 12, fanned: false)
            defer { SplitWorld.forget([note], session) }
            let registry = WindowRegistry(), router = ShellRouter()
            let (window, hosting) = SplitWorld.mount(
                session: session, router: router, registry: registry, size: SplitFit.laptop.size)
            defer {
                window.orderOut(nil)
                window.close()
            }
            @MainActor func editor() -> EditorTextView? {
                SplitShell.views(EditorTextView.self, in: hosting).first {
                    $0.window != nil && $0.string.utf16.count >= note.length
                }
            }
            @MainActor func until(_ what: String, _ predicate: () -> Bool) async throws {
                try #require(await HostedEventWait.until(window, hosting, predicate), "\(what)")
            }
            try await until("the shell at the Bookcase") { router.workspace.history().current == .shelf }
            router.adopt(.post(note.id), in: .primary, landing: note.blocks[5])
            try await until("the door's block has the caret") {
                editor()?.selectedRange().location == note.ranges[5].location
            }
            #expect(router.landing(for: note.id) == nil, "the landing is spent")
            let hers = NSRange(location: note.ranges[0].location + 4, length: 0)
            try #require(editor()).setSelectedRange(hers)
            try await until("her caret's block is remembered") {
                session.commandRouter.currentBlock(for: note.id)?.blockID == note.blocks[0]
            }

            let mine = try #require(registry.activeWindowID), other = UUID()
            registry.register(other, router: ShellRouter(), kind: .full)
            registry.noteKey(other)
            try await until("no editor in a window that is not key") { editor() == nil }
            registry.noteKey(mine)
            let back = await HostedEventWait.until(window, hosting) { editor()?.selectedRange() == hers }
            #expect(back, "she left her caret at \(hers); the surface made again has it at \(editor().map { "\($0.selectedRange())" } ?? "nowhere, there is no editor")")
        }
    }

    enum Place: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case library, bookcase, book
        var testDescription: String { rawValue }
    }

    /// The page of a list, and of a book, begins at the same height of its pane
    /// while the note beside it is the active one and while it is itself.
    @Test(arguments: Place.allCases)
    func aPageThatIsNoNotesStandsStillToo(_ place: Place) async throws {
        try await SplitWorld.withSplit(.laptop) { shell in
            let operations = shell.session.operations
            let book = try operations.createReading(name: "A book beside it", kind: .book)
            for note in [shell.a.id, shell.b.id] { _ = try operations.addPostToReading(note, to: book.id) }
            let selection: SidebarSelection = switch place {
            case .library: .library
            case .bookcase: .shelf
            case .book: .reading(book.id)
            }
            shell.router.workspace.select(selection, in: shell.pane(1))
            await shell.rest(2)
            @MainActor func top() -> CGFloat? {
                shell.mainPage(in: 1).map { $0.convert($0.bounds, to: shell.hosting).minY - shell.paneRect(1).minY }
            }
            let active = try #require(top(), "the \(place.rawValue)'s page is on screen")
            for trip in 1...3 {
                shell.router.workspace.focus(.primary)
                await shell.wait("the note active") { shell.editor(in: 0)?.isEditable == true }
                await shell.rest(0.6)
                let beside = try #require(top())
                #expect(abs(beside - active) <= 1,
                        "trip \(trip): active, the \(place.rawValue)'s page begins \(pt(active)) pt down its pane; beside the note she is in, \(pt(beside))")
                shell.router.workspace.focus(shell.pane(1))
                await shell.rest(0.8)
                let back = try #require(top())
                #expect(abs(back - active) <= 1, "trip \(trip): and back, \(pt(back))")
            }
        }
    }
}

// MARK: - Her scroll

@MainActor
extension SplitShell {
    /// How a page is scrolled: as a wheel or a trackpad does it, in steps
    /// shorter than a page with a display pass after each, so every row she
    /// passes is drawn; or in one jump, as a press in the scroller's track does,
    /// which lands among rows that never were.
    enum HerScroll { case steps, jump }

    func scroll(_ page: NSScrollView, by points: CGFloat, _ how: HerScroll) async {
        guard how == .steps else { return Self.scroll(page, by: points) }
        let step = (page.contentView.bounds.height / 2).rounded()
        var left = points
        while left > 0 {
            Self.scroll(page, by: min(step, left))
            left -= step
            await HostedEventWait.turn(window, hosting)
        }
    }

    /// The topmost text pane of a page with the hidden ones counted, printed
    /// beside what a pin read there. It asserts nothing: the log says whether
    /// what the column has hidden stands above what it shows.
    func sayTopPane(in index: Int, beside read: SplitModeStabilityTests.Page, _ act: String) {
        let pane = paneRect(index)
        let top = mainPage(in: index).flatMap { page -> (view: PaneTextView, frame: CGRect)? in
            let shown = page.convert(page.bounds, to: hosting)
            return Self.views(PaneTextView.self, in: page)
                .filter { $0.window != nil && !$0.string.isEmpty }
                .map { (view: $0, frame: $0.convert($0.bounds, to: hosting)) }
                .filter { $0.frame.maxY > shown.minY + 1 && $0.frame.minY < shown.maxY }
                .min { ($0.frame.minY, $0.frame.minX) < ($1.frame.minY, $1.frame.minX) }
        }
        let words = top.map {
            "\"\($0.view.string.prefix(24))\" at \(pt($0.frame.minY - pane.minY)), \($0.view.isHiddenOrHasHiddenAncestor ? "hidden" : "not hidden")"
        } ?? "none"
        print("[VX-1397] \(act) · topmost pane, the hidden ones counted: \(words) · the pin reads: \(read)")
    }
}
