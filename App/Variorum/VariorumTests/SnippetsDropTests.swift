//
//  SnippetsDropTests.swift
//  VariorumTests
//
//  **A drop on Snippets lights where it is held, and is said where the page
//  says its other acts** (VX-1358).
//
//  The mechanism. The listing's target and the dashed zone's heard no hover,
//  and the import's outcome was handed to nobody: a file or words landed, or
//  did not, with nothing lit and nothing said. With no group at all the drop
//  answered no and said nothing either.
//
//  And the words, once said, had no end of their own: nothing but the page's
//  next act cleared its line, so ⌥⌘Z took the snippet back and left "Added to
//  scraps." standing.
//
//  THE ORACLES. The real page, its two targets driven through AppKit's steps
//  (`SwiftUIDropDrive`) and read as drawn (`DropPicture`); the words are the
//  page's own model's, which its one message line draws (`SnippetsPage.line`).
//  The clock a receipt passes on is held, so that no pin races it; a pin about
//  the clock sets its own.
//
//  RED ON OLD: every test here but the two guards,
//  `aSnippetsOwnDragLightsNothing` and `whatDidNotLandStands`.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private struct SnippetsPage {
    let session: AppSession
    let area: SnippetsAreaModel
    /// The cards' own acts, which speak on the same line.
    let cards: PoolViewModel
    let view: BlocksAreaView
    let window: NSWindow
    let hosting: NSView

    /// What the page draws on its message line.
    var line: (words: String, refusing: Bool)? { view.messageLine(area) }

    func frame(_ target: NSView) -> CGRect { hosting.convert(target.bounds, from: target) }

    /// The listing and, under it, the dashed zone.
    func targets() throws -> (listing: NSView, zone: NSView) {
        let found = SwiftUIDropDrive.targets(in: hosting).sorted { frame($0).minY < frame($1).minY }
        try #require(found.count == 2, "the listing and the dashed zone (\(found.count))")
        return (found[0], found[1])
    }

    func info(_ board: NSPasteboard, over target: NSView) -> DrivenDraggingInfo {
        let box = frame(target)
        return DrivenDraggingInfo(board, in: window, at: hosting.convert(CGPoint(x: box.midX, y: box.midY), to: nil))
    }

    /// Held over `target`, and released there.
    func drop(_ board: NSPasteboard, on target: NSView) async -> Bool {
        let info = self.info(board, over: target)
        _ = await SwiftUIDropDrive.hold(info, over: target)
        return await SwiftUIDropDrive.drop(info, on: target)
    }

    /// ⌥⌘Z through its own door, to the door's end. Whoever hears the undo on
    /// the main actor was sent there before the door closed.
    func undo() async throws {
        ShellActions(session: session, shell: ShellRouter()).structuralUndo { _ in true }
        try #require(
            await SwiftUIDropDrive.wait(upTo: 20) { !session.structuralUndoDoorInFlight }, "the undo is over")
    }

    /// A card's own "delete", through the door its menu calls.
    func deleteFromItsCard(_ blockID: String) async {
        await view.cardActs(area) { await cards.deleteScrap(blockID) }.value
    }

    func texts() async throws -> [String] {
        try await session.database.read { try String.fetchAll($0, sql: "SELECT working_text FROM variant") }
    }

    /// The texts that are not in the Trash.
    func standing() async throws -> [String] {
        try await session.database.read {
            try String.fetchAll($0, sql: "SELECT working_text FROM variant WHERE deleted_at IS NULL")
        }
    }
}

@MainActor
@Suite("VX-1358 — a drop on Snippets lights where it is held and says what it did", .serialized, .leftWindowsLetGo)
struct SnippetsDropTests {
    private func withPage(
        groups: [String] = ["scraps"], _ body: @MainActor (SnippetsPage) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1358))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            session.status.dismissAfter = .seconds(600)
            for group in groups { _ = try session.operations.createPool(title: group) }
            let area = SnippetsAreaModel(session: session)
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 760, height: 640),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            let cards = PoolViewModel(session: session)
            let view = BlocksAreaView(session: session, model: cards, area: area) { _ in }
            let hosting = NSHostingView(rootView: view.environment(ThemeStore(session: session)))
            window.contentView = hosting
            window.orderFront(nil)
            _ = await SwiftUIDropDrive.wait(upTo: 4) { area.pools.count == groups.count }
            await SwiftUIDropDrive.turn(0.6)
            try await body(SnippetsPage(
                session: session, area: area, cards: cards, view: view, window: window, hosting: hosting))
        }
    }

    private static func words(_ text: String) -> NSPasteboard {
        SwiftUIDropDrive.board("snippets-words") { $0.setString(text, forType: .string) }
    }

    /// **RED ON OLD** (neither target heard the hover). Held over the listing,
    /// the listing is outlined; held over the dashed zone, the zone's own edge
    /// is. Each goes when the drag leaves.
    @Test(arguments: ["words", "a file"])
    func theTargetUnderTheDragLights(_ held: String) async throws {
        try await withPage { page in
            let board = held == "words" ? Self.words("A loose line.") : SwiftUIDropDrive.board("snippets-file") {
                $0.writeObjects([URL(fileURLWithPath: "/tmp/a-scrap.md") as NSURL])
            }
            defer { board.releaseGlobally() }
            let targets = try page.targets()
            for (name, target, other) in [("the listing", targets.listing, targets.zone), ("the zone", targets.zone, targets.listing)] {
                let (box, dark) = (page.frame(target), page.frame(other))
                let before = try DropPicture(page.hosting)
                let info = page.info(board, over: target)
                #expect(await SwiftUIDropDrive.hold(info, over: target) == .copy)
                let after = try DropPicture(page.hosting)
                let light = after.changes(since: before, in: box.insetBy(dx: -2, dy: -2), contrast: 1.5)
                let edge = try #require(light.box, "\(name) lights while \(held) is held over it")
                #expect(edge.width > box.width * 0.9 && edge.height > box.height * 0.7, "around all of it: \(edge) in \(box)")
                #expect(after.changes(since: before, in: dark.insetBy(dx: 2, dy: 2), contrast: 1.01).isEmpty,
                        "and only it")
                await SwiftUIDropDrive.leave(info, target)
                #expect(try DropPicture(page.hosting)
                    .changes(since: before, in: box.insetBy(dx: -2, dy: -2), contrast: 1.01).isEmpty, "dark again")
            }
            #expect(try await page.texts().isEmpty, "nothing was dropped")
        }
    }

    /// The guard: a snippet's own drag is refused by both and lights neither.
    @Test func aSnippetsOwnDragLightsNothing() async throws {
        try await withPage { page in
            let board = SwiftUIDropDrive.board("snippets-own") {
                $0.setData(Data("b".utf8), forType: EditorTextView.poolBlockType)
            }
            defer { board.releaseGlobally() }
            let targets = try page.targets()
            for target in [targets.listing, targets.zone] {
                let before = try DropPicture(page.hosting)
                let info = page.info(board, over: target)
                #expect(await SwiftUIDropDrive.hold(info, over: target) == [])
                #expect(try DropPicture(page.hosting)
                    .changes(since: before, in: page.frame(target), contrast: 1.01).isEmpty)
                await SwiftUIDropDrive.leave(info, target)
            }
        }
    }

    /// **RED ON OLD** (the page said nothing). Words dropped with no group
    /// picked land in the first, and the page's line names it.
    @Test func whatLandedIsSaidOnThePagesOwnLine() async throws {
        try await withPage { page in
            let board = Self.words("A loose line.")
            defer { board.releaseGlobally() }
            let zone = try page.targets().zone
            let info = page.info(board, over: zone)
            _ = await SwiftUIDropDrive.hold(info, over: zone)
            #expect(await SwiftUIDropDrive.drop(info, on: zone))
            _ = await SwiftUIDropDrive.wait(upTo: 3) { page.area.receipt != nil }
            #expect(page.area.receipt == "Added to scraps." && page.area.lastError == nil,
                    "\(String(describing: page.area.receipt)), \(String(describing: page.area.lastError))")
            #expect(try await page.texts() == ["A loose line."])
            #expect(page.session.status.spoken == nil, "once, here: the seam is not told too")
        }
    }

    /// **RED ON OLD** (silence). A file that is not plain text is skipped by
    /// name, as an error of the page's, and leaves no snippet.
    @Test func whatDidNotLandIsSaidToo() async throws {
        try await withPage { page in
            let board = SwiftUIDropDrive.board("snippets-picture") {
                $0.writeObjects([URL(fileURLWithPath: "/tmp/Photo.png") as NSURL])
            }
            defer { board.releaseGlobally() }
            let listing = try page.targets().listing
            let info = page.info(board, over: listing)
            _ = await SwiftUIDropDrive.hold(info, over: listing)
            #expect(await SwiftUIDropDrive.drop(info, on: listing))
            _ = await SwiftUIDropDrive.wait(upTo: 3) { page.area.lastError != nil }
            #expect(page.area.lastError == "Skipped: Photo.png (not plain text)." && page.area.receipt == nil)
            #expect(try await page.texts().isEmpty)
        }
    }

    /// **RED ON OLD**, by its last question (the words stood on with the snippet
    /// gone). "Added to ‹group›." is said of a drop that stands: ⌥⌘Z of a later
    /// act leaves it there, ⌥⌘Z of the drop takes it away.
    @Test func undoingTheDropTakesItsWordsOffTheLine() async throws {
        try await withPage { page in
            let board = Self.words("A loose line.")
            defer { board.releaseGlobally() }
            let zone = try page.targets().zone
            #expect(await page.drop(board, on: zone))
            try #require(await SwiftUIDropDrive.wait(upTo: 10) { page.line != nil }, "the drop is said")
            #expect(page.line?.words == "Added to scraps." && page.line?.refusing == false)
            let group = try #require(page.area.pools.first?.id)
            _ = try page.session.operations.newBlock(in: group, text: "Typed after it.")

            try await page.undo()
            #expect(try await page.standing() == ["A loose line."], "the later act is undone")
            #expect(page.line?.words == "Added to scraps.", "and the drop, which stands, is still said")

            try await page.undo()
            #expect(try await page.standing().isEmpty, "the drop is undone")
            #expect(page.session.status.spoken?.text == "Undid: Import", "and the undo's own door says so")
            _ = await SwiftUIDropDrive.wait(upTo: 4) { page.line == nil }
            #expect(page.line == nil, "with the snippet gone the line says: \(page.line?.words ?? "")")
        }
    }

    /// **RED ON OLD** (the words stood until the page's next act). What landed
    /// passes as a receipt does on the status seam, on the seam's clock, and a
    /// card's older words do not come up in its place. Told through the entry
    /// the drop's own answer goes through, so that the words are read before
    /// any clock can run.
    @Test func whatLandedPassesAsAReceiptDoes() async throws {
        try await withPage { page in
            let group = try #require(page.area.pools.first?.id)
            let block = try page.session.operations.newBlock(in: group, text: "An older one.")
            await page.deleteFromItsCard(block.block.id)
            #expect(page.line != nil, "the card's own act is said")

            page.session.status.dismissAfter = .milliseconds(40)
            page.area.say(ImportModel.Outcome(words: "Added to scraps.", refusing: false))
            #expect(page.line?.words == "Added to scraps.")
            _ = await SwiftUIDropDrive.wait(upTo: 4) { page.line == nil }
            #expect(page.line == nil, "past the clock the line says: \(page.line?.words ?? "")")
        }
    }

    /// **RED ON OLD** (the page's next silent act let them up again). The line
    /// draws the last act's words, the page's or a card's. A card's older ones,
    /// which the window keeps, do not come back once a drop has spoken; they are
    /// drawn again when a card acts again.
    @Test func aCardsOlderWordsStayDown() async throws {
        try await withPage { page in
            let group = try #require(page.area.pools.first?.id)
            let first = try page.session.operations.newBlock(in: group, text: "An older one.")
            let second = try page.session.operations.newBlock(in: group, text: "A later one.")
            await page.deleteFromItsCard(first.block.id)
            let older = try #require(page.line?.words, "the card's own act is said")

            page.session.status.dismissAfter = .milliseconds(40)
            page.area.say(ImportModel.Outcome(words: "Added to scraps.", refusing: false))
            #expect(page.line?.words == "Added to scraps.")
            try #require(
                await SwiftUIDropDrive.wait(upTo: 10) { page.line?.words != "Added to scraps." }, "the drop's words have passed")
            await page.area.renameGroup(group, to: "loose")
            #expect(page.area.pools.first?.title == "loose", "a page act that says nothing")
            #expect(page.line == nil, "after it the line says: \(page.line?.words ?? "")")

            await page.deleteFromItsCard(second.block.id)
            #expect(page.line?.words == older && page.line?.refusing == false, "a card's next act is said")
        }
    }

    /// **RED ON OLD** (the card's words were on the line again). She leaves the
    /// page and comes back: the page's own model is a new one, the cards' is the
    /// window's and still holds what it said.
    @Test func comingBackToThePageSaysNothing() async throws {
        try await withPage { page in
            let group = try #require(page.area.pools.first?.id)
            let block = try page.session.operations.newBlock(in: group, text: "An older one.")
            await page.deleteFromItsCard(block.block.id)
            #expect(page.line != nil, "the card's own act is said")

            let line = page.view.messageLine(SnippetsAreaModel(session: page.session))
            #expect(line == nil, "back on the page the line says: \(line?.words ?? "")")
        }
    }

    /// The guard: a refusal is not lost. It outlasts the clock a receipt passes
    /// on, and an undo of what landed before it.
    @Test func whatDidNotLandStands() async throws {
        try await withPage { page in
            let words = Self.words("A loose line.")
            let picture = SwiftUIDropDrive.board("snippets-picture") {
                $0.writeObjects([URL(fileURLWithPath: "/tmp/Photo.png") as NSURL])
            }
            defer {
                words.releaseGlobally()
                picture.releaseGlobally()
            }
            let targets = try page.targets()
            #expect(await page.drop(words, on: targets.zone))
            try #require(await SwiftUIDropDrive.wait(upTo: 10) { page.line != nil }, "the first drop is said")

            page.session.status.dismissAfter = .milliseconds(40)
            #expect(await page.drop(picture, on: targets.listing))
            try #require(await SwiftUIDropDrive.wait(upTo: 10) { page.line?.refusing == true }, "the refusal is said")
            // A receipt said after it on the same clock has come and gone.
            page.session.status.receipt("Later.")
            #expect(page.session.status.spoken?.text == "Later.")
            try #require(await SwiftUIDropDrive.wait(upTo: 10) { page.session.status.spoken == nil }, "the clock has run")
            #expect(page.line?.words == "Skipped: Photo.png (not plain text)." && page.line?.refusing == true)

            try await page.undo()
            #expect(try await page.standing().isEmpty, "what landed is undone")
            #expect(page.line?.words == "Skipped: Photo.png (not plain text)." && page.line?.refusing == true)
        }
    }

    /// **RED ON OLD** (the drop answered no in silence). With no group there is
    /// nowhere to add it: nothing lights, and the drop says so.
    @Test func withNoGroupTheDropIsDarkAndSaysWhy() async throws {
        try await withPage(groups: []) { page in
            let board = Self.words("A loose line.")
            defer { board.releaseGlobally() }
            let zone = try page.targets().zone
            let before = try DropPicture(page.hosting)
            let info = page.info(board, over: zone)
            _ = await SwiftUIDropDrive.hold(info, over: zone)
            #expect(try DropPicture(page.hosting)
                .changes(since: before, in: page.frame(zone), contrast: 1.01).isEmpty, "a drop there adds nothing")
            _ = await SwiftUIDropDrive.drop(info, on: zone)
            await SwiftUIDropDrive.turn(0.3)
            #expect(page.area.lastError?.isEmpty == false, "and it says so")
            #expect(try await page.texts().isEmpty)
        }
    }

    /// **RED ON OLD** (the sentence stood over a group). That there is no group
    /// to add to is said only while there is none. A group she types a snippet
    /// into is heard in the page's own listing; one made EMPTY elsewhere leaves
    /// that listing as it was, and only the window's list of groups hears of it
    /// (handed to it here). Neither touches any other refusal.
    @Test(arguments: ["a typed snippet", "an empty group"])
    func thatThereIsNoGroupIsSaidOnlyWhileThereIsNone(_ made: String) async throws {
        try await withPage(groups: []) { page in
            let board = Self.words("A loose line.")
            defer { board.releaseGlobally() }
            let zone = try page.targets().zone
            #expect(await page.drop(board, on: zone) == false)
            try #require(await SwiftUIDropDrive.wait(upTo: 10) { page.line != nil }, "the drop says why")
            #expect(page.line?.words == SnippetsCopy.noGroupToAddTo && page.line?.refusing == true)

            let group = try #require(await page.cards.createPool())
            if made == "a typed snippet" {
                _ = try page.session.operations.newBlock(in: group, text: "Typed.")
                try #require(await SwiftUIDropDrive.wait(upTo: 10) { page.area.activePool != nil }, "the page hears of it")
            } else {
                page.cards.adopt(pools: try await page.session.database.read { try Queries.pools($0) }, items: [])
            }
            #expect(page.line == nil, "with a group there the line says: \(page.line?.words ?? "")")

            page.area.say(ImportModel.Outcome(words: "Skipped: Photo.png (not plain text).", refusing: true))
            let before = page.area.items.count
            _ = try page.session.operations.newBlock(in: group, text: "Typed after it.")
            try #require(await SwiftUIDropDrive.wait(upTo: 10) { page.area.items.count > before }, "the page hears of it")
            #expect(page.line?.words == "Skipped: Photo.png (not plain text)." && page.line?.refusing == true)
        }
    }
}
