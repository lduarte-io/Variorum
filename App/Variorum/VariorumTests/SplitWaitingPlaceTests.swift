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
        try await SplitWorld.withSplit(.laptop, fanned: true) { shell in
            await shell.setMode(mode, in: 1)
            await shell.activate(0)
            let page = try #require(shell.mainPage(in: 1), "the waiting board's page scrolls")
            let range = max(0, (page.documentView?.frame.height ?? 0) - page.contentView.bounds.height)
            SplitShell.scroll(page, by: min(range * 0.4, 1_811).rounded())
            await shell.rest(1.2)
            let waiting = SplitModeStabilityTests.Page(shell, 1)
            #expect(waiting.offset > 100, "the instrument scrolled the waiting board: \(waiting)")
            await shell.activate(1)
            await shell.rest(1)
            let active = SplitModeStabilityTests.Page(shell, 1)
            #expect(shell.commands.activeMode == mode)
            #expect(active.stands(where: waiting, within: 1),
                    "\(mode.rawValue): waiting, she scrolled it to \(waiting); active, it stands at \(active)")
            #expect(active.fills(sameRectangleAs: waiting, within: 1),
                    "\(mode.rawValue): \(waiting.rectangle) → \(active.rectangle)")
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
