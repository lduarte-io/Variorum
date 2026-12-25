//
//  BookcaseDropLightTests.swift
//  VariorumTests
//
//  **On the Bookcase a drag lights where its drop will land, in ink that can be
//  seen, and the landing is said** (VX-1357, VX-1337).
//
//  The mechanisms. A shelf's name, the starred word and All's section headers
//  lit in the hairline token, about 1.1 to 1 on the chip under it and the same
//  line as the row dividers; and the outline stood on the chip's edge, under
//  the title a dragged book carries at the pointer. A dragged shelf lit the
//  whole of the name it would land before, the one right after it included,
//  where the drop moves nothing. A book's row heard no hover, and no window
//  learned which note a drag carries. And a target standing on the board took
//  no file and left the board's import behind it unasked.
//
//  THE ORACLES. The real board, its drop targets driven through AppKit's steps
//  (`SwiftUIDropDrive`, which says what that does not show) and read as drawn
//  (`DropPicture`): a light counts at 3 to 1 over what it replaces.
//
//  RED ON OLD: every test here but the four guards,
//  `aNoteOverARowThatWouldOnlyRefuseIsDark`, `whatTheRuleReadsOfAHeldNote`,
//  `theNoteSaidLastIsTheOneJudged` and
//  `theOutlineStandsAsAFileCrossesFromARowToTheBareBoard`.
//

import AppKit
import CoreTransferable
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import UniformTypeIdentifiers
import VariorumCore
@testable import Variorum

@MainActor
private struct Board {
    let session: AppSession
    let model: ShelfViewModel
    let window: NSWindow
    let hosting: NSView

    /// Everything here is in ONE space, the hosting view's: the targets, the
    /// pictures and the points a drag is held at.
    func frame(_ target: NSView) -> CGRect { hosting.convert(target.bounds, from: target) }

    /// A frame the board reports of itself, in that space. SwiftUI's `.global`
    /// runs down from the WINDOW's top, title bar included
    /// (`IndexClickCaretTests` measured it), so a frame read as the hosting
    /// view's own stands a title bar low: a row's middle is then the next row.
    private func reported(_ frame: CGRect?, _ what: String) throws -> CGRect {
        let global = try #require(frame, "\(what) is drawn")
        let corner = hosting.convert(NSPoint(x: global.minX, y: window.frame.height - global.minY), from: nil)
        return CGRect(origin: corner, size: global.size)
    }

    func strip() throws -> CGRect {
        try reported(BookcaseRowOracle.frame(BookcaseRowOracle.stripKey, in: session), "the strip")
    }

    /// The strip's names that take a drop, left to right: the starred word,
    /// then each shelf.
    func names() throws -> [NSView] {
        let strip = try strip()
        return SwiftUIDropDrive.targets(in: hosting)
            .filter { strip.contains(CGPoint(x: frame($0).midX, y: frame($0).midY)) }
            .sorted { frame($0).minX < frame($1).minX }
    }

    func windowPoint(_ point: CGPoint) -> NSPoint { hosting.convert(point, to: nil) }

    /// The target AppKit asks at `point` of the board: the front one.
    func front(at point: CGPoint) throws -> NSView {
        try #require(SwiftUIDropDrive.targets(in: hosting, at: windowPoint(point)).first, "a target stands at \(point)")
    }

    func row(_ book: Reading) throws -> CGRect {
        try reported(BookcaseRowOracle.frame(book.id), "\(book.name)'s row")
    }

    /// The row's own target, and never a neighbour's: a drag held over the
    /// wrong thing can pass a pin that asks for darkness.
    func target(of book: Reading) throws -> NSView {
        let row = try row(book)
        let target = try front(at: CGPoint(x: row.midX, y: row.midY))
        let box = frame(target)
        try #require(abs(box.minY - row.minY) <= 1 && abs(box.maxY - row.maxY) <= 1,
                     "\(book.name)'s own target: \(box), its row \(row)")
        return target
    }

    /// The band a board's import outline draws in, under the strip.
    func boardEdge() throws -> CGRect {
        let strip = try strip()
        return CGRect(x: 0, y: strip.maxY + 40, width: 12, height: 80)
    }

    func info(_ board: NSPasteboard, over target: NSView) -> DrivenDraggingInfo {
        let box = frame(target)
        return DrivenDraggingInfo(board, in: window, at: windowPoint(CGPoint(x: box.midX, y: box.midY)))
    }

    /// The pasteboard a drag of `token` fills.
    static func pasteboard<T: Transferable>(_ token: T) async throws -> NSPasteboard {
        let type = try #require(T.exportedContentTypes().first)
        let data = try await token.exported(as: type)
        return SwiftUIDropDrive.board("bookcase") { $0.setData(data, forType: .init(type.identifier)) }
    }

    /// A note's row lifted: its drag says which note it carries, and fills a
    /// pasteboard with its token.
    static func lift(_ noteID: String) async throws -> NSPasteboard {
        NoteDragToken.announce(noteID)
        return try await pasteboard(NoteDragToken(noteID: noteID))
    }
}

@MainActor
@Suite("VX-1357, VX-1337 — a drag on the Bookcase lights where it lands, and says what landed", .serialized, .leftWindowsLetGo)
struct BookcaseDropLightTests {
    /// What a light must reach over the ground it is drawn on.
    private static let seen = 3.0
    private static let atAll = 1.01

    private func withBoard(
        _ dress: (Operations) throws -> Void, _ body: @MainActor (Board) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        let suite = "bookcase-drop-light-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1357))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            session.status.receiptStyle = .quiet
            try dress(session.operations)
            let model = ShelfViewModel(session: session, defaults: defaults)
            model.censusOpen = false
            model.scope = .all
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 900, height: 860),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            let hosting = NSHostingView(rootView: ShelfView(
                session: session, model: model, readings: ReadingsViewModel(session: session),
                onOpen: { _ in }, onTodaysEntry: {}, tourRunning: true)
                .environment(ThemeStore(session: session)))
            window.contentView = hosting
            window.orderFront(nil)
            let wanted = try await db.read { try Queries.bookcase($0, wingID: "").books.count }
            _ = await SwiftUIDropDrive.wait(upTo: 5) {
                model.books.count == wanted && model.books.allSatisfy { BookcaseRowOracle.frame($0.reading.id) != nil }
            }
            await SwiftUIDropDrive.turn(0.4)
            try await body(Board(session: session, model: model, window: window, hosting: hosting))
        }
    }

    /// What changes on the board while `board` is held over `target`.
    private func held(
        _ pasteboard: NSPasteboard, over target: NSView, on board: Board, in region: CGRect,
        contrast: Double, wait: Bool = false
    ) async throws -> (operation: NSDragOperation, changed: [CGPoint]) {
        let before = try DropPicture(board.hosting)
        let info = board.info(pasteboard, over: target)
        let operation = await SwiftUIDropDrive.hold(info, over: target)
        if wait { await SwiftUIDropDrive.turn(0.4) }
        let changed = try DropPicture(board.hosting).changes(since: before, in: region, contrast: contrast)
        await SwiftUIDropDrive.leave(info, target)
        #expect(try DropPicture(board.hosting).changes(since: before, in: region, contrast: Self.atAll).isEmpty,
                "the drag left without a drop: as it was")
        return (operation, changed)
    }

    // MARK: A book over a shelf's name

    /// **RED ON OLD** (the outline was the hairline's ink, and all of it stood
    /// under the dragged book's title). Another shelf's name, the starred word
    /// and another shelf's header light for a book, and the name's light
    /// reaches past the title held at its middle.
    @Test func aBookHeldOverAShelfsNameLightsItWhereItCanBeSeen() async throws {
        var book: Reading!
        try await withBoard { ops in
            let work = try ops.createShelf(name: "Work")
            _ = try ops.createShelf(name: "Ideas")
            book = try ops.createReading(name: "a book with a long title", kind: .book, shelfId: work.id)
        } _: { board in
            let names = try board.names()
            try #require(names.count == 3, "starred, Work, Ideas (\(names.count))")
            let pasteboard = try await Board.pasteboard(board.model.beginDrag(.book(book.id)))
            defer { pasteboard.releaseGlobally() }

            let row = try #require(board.model.books.first)
            let title = try BookcaseDragFaceTests.inkBox(BookDragChip(book: row, tokens: .studyLight)).size
            for (word, target) in [("starred", names[0]), ("Ideas", names[2])] {
                let chip = board.frame(target)
                let reach = chip.insetBy(dx: -8, dy: -9)
                let light = try await held(pasteboard, over: target, on: board, in: reach, contrast: Self.seen)
                #expect(light.operation == .copy, "\(word) takes the book")
                #expect(!light.changed.isEmpty, "\(word) lights in ink that can be seen")
                let under = CGRect(x: chip.midX - title.width / 2, y: chip.midY - title.height / 2,
                                   width: title.width, height: title.height)
                #expect(title.width > chip.width, "the premise: the title is wider than the name")
                #expect(light.changed.contains { !under.contains($0) },
                        "\(word)'s light reaches past the title at the pointer: \(String(describing: light.changed.box)) under \(under)")
            }
            let own = try await held(
                pasteboard, over: names[1], on: board, in: board.frame(names[1]).insetBy(dx: -8, dy: -9),
                contrast: Self.atAll)
            #expect(own.changed.isEmpty, "its own shelf's name: the drop would do nothing")

            // All's headers: Unshelved, then each shelf in strip order.
            let first = try board.row(book)
            let headers = SwiftUIDropDrive.targets(in: board.hosting).map(board.frame)
                .filter { $0.minY > first.maxY && $0.width > 400 && $0.height < 60 }
                .sorted { $0.minY < $1.minY }
            let ideas = try #require(headers.first, "Ideas' header stands under Work's one book")
            let header = try board.front(at: CGPoint(x: ideas.midX, y: ideas.midY))
            let line = try await held(pasteboard, over: header, on: board, in: ideas.insetBy(dx: 0, dy: -3), contrast: Self.seen)
            #expect(!line.changed.isEmpty, "a header's line can be told from the dividers")
        }
    }

    /// **RED ON OLD** (the board had never heard of the drag, so its rule said
    /// no). A book lifted from another window's Bookcase files here too, so it
    /// lights here too.
    @Test func aBookLiftedInAnotherWindowLightsHereToo() async throws {
        var book: Reading!
        try await withBoard { ops in
            let work = try ops.createShelf(name: "Work")
            _ = try ops.createShelf(name: "Ideas")
            book = try ops.createReading(name: "essays", kind: .book, shelfId: work.id)
        } _: { board in
            let other = ShelfViewModel(session: board.session)
            let pasteboard = try await Board.pasteboard(other.beginDrag(.book(book.id)))
            defer { pasteboard.releaseGlobally() }
            await SwiftUIDropDrive.turn(0.1)
            let ideas = try #require(try board.names().last)
            let light = try await held(
                pasteboard, over: ideas, on: board, in: board.frame(ideas).insetBy(dx: -8, dy: -9), contrast: Self.seen)
            #expect(light.operation == .copy && !light.changed.isEmpty, "the drop files it, and the name says so")
        }
    }

    // MARK: A shelf along the strip

    /// **RED ON OLD** (the whole name was outlined, in the hairline's ink, and
    /// the one right after the dragged shelf lit too; a drop there rewrote the
    /// shelf's place for the same order). The line stands in the gap the shelf
    /// lands in.
    ///
    /// The shelf that MOVES is landed from the pin's own task, through
    /// `ShelfViewModel.drop(_:onShelfName:)`, the one entry a name's drop action
    /// calls: SwiftUI runs that action in a task of its own, where the test's
    /// random source does not reach the position the move mints. The action
    /// itself is driven by the two drops that mint nothing, a shelf where it
    /// already stands and a book onto a name.
    @Test func aShelfDraggedAlongTheStripShowsTheLineItLandsAt() async throws {
        var shelves: [Shelf] = []
        var book: Reading!
        try await withBoard { ops in
            shelves = try ["Work", "Ideas", "Later"].map { try ops.createShelf(name: $0) }
            book = try ops.createReading(name: "essays", kind: .book)
        } _: { board in
            let names = try board.names()
            try #require(names.count == 4, "starred and the three shelves (\(names.count))")
            let pasteboard = try await Board.pasteboard(board.model.beginDrag(.shelf(shelves[0].id)))
            defer { pasteboard.releaseGlobally() }
            let strip = try board.strip()

            let later = board.frame(names[3])
            let line = try await held(pasteboard, over: names[3], on: board, in: strip, contrast: Self.seen)
            let box = try #require(line.changed.box, "a line stands where the shelf will land")
            #expect(box.maxX <= later.minX && box.minX >= board.frame(names[2]).maxX,
                    "in the gap before the name it lands before: \(box), \(later)")
            #expect(box.height > later.height, "taller than the name, so the dragged one does not cover it")

            for (word, target) in [("the name right after it", names[2]), ("its own name", names[1])] {
                let dark = try await held(pasteboard, over: target, on: board, in: strip, contrast: Self.atAll)
                #expect(dark.changed.isEmpty, "\(word): the drop would move nothing, so nothing lights")
            }

            func stored() async throws -> [Shelf] { try await board.session.database.read { try Queries.shelves($0, wingID: "") } }
            let before = try await stored()
            let still = board.info(pasteboard, over: names[2])
            _ = await SwiftUIDropDrive.hold(still, over: names[2])
            _ = await SwiftUIDropDrive.drop(still, on: names[2])
            await SwiftUIDropDrive.turn(0.4)
            #expect(try await stored() == before, "a drop there writes nothing")

            // The action, driven: it hands what was dropped, and its own name,
            // to that entry.
            let lifted = try await Board.pasteboard(board.model.beginDrag(.book(book.id)))
            defer { lifted.releaseGlobally() }
            let filing = board.info(lifted, over: names[3])
            _ = await SwiftUIDropDrive.hold(filing, over: names[3])
            #expect(await SwiftUIDropDrive.drop(filing, on: names[3]))
            let (bookID, laterID) = (book.id, shelves[2].id)
            let filed = await SwiftUIDropDrive.wait(upTo: 3) {
                (try? await board.session.database.read { try Queries.reading($0, id: bookID)?.shelfId }) == laterID
            }
            #expect(filed, "a book dropped on Later's name is on Later")

            // Where the line stood.
            #expect(board.model.drop(.shelf(shelves[0].id), onShelfName: laterID))
            _ = await SwiftUIDropDrive.wait(upTo: 3) { board.model.shelves.map(\.name) == ["Ideas", "Work", "Later"] }
            #expect(board.model.shelves.map(\.name) == ["Ideas", "Work", "Later"], "it landed at the line")

            // One rule: every shelf over every name lights exactly where its
            // drop moves it, and lands right before that name.
            for dragged in shelves {
                for name in shelves {
                    let order = board.model.shelves.map(\.id)
                    var wanted = order.filter { $0 != dragged.id }
                    wanted.insert(dragged.id, at: wanted.firstIndex(of: name.id) ?? order.firstIndex(of: name.id) ?? 0)
                    _ = board.model.beginDrag(.shelf(dragged.id))
                    let lights = board.model.shelfNameDropLights(shelfID: name.id)
                    let acts = board.model.drop(.shelf(dragged.id), onShelfName: name.id)
                    #expect(lights == (wanted != order) && acts == lights,
                            "\(dragged.name) over \(name.name): lights \(lights), acts \(acts), moves \(wanted != order)")
                    if acts { _ = await SwiftUIDropDrive.wait(upTo: 3) { board.model.shelves.map(\.id) == wanted } }
                    #expect(try await stored().map(\.id) == wanted, "\(dragged.name) before \(name.name)")
                }
            }
        }
    }

    // MARK: A note over a book's row

    /// The books a note is held over, by what a drop there does.
    private struct Notes {
        var note: Container!
        /// Another note, in "e full" alone.
        var other: Container!
        var garden: VariorumCore.Tag!
        var lit: [Reading] = []
        var dark: [Reading] = []
    }

    private static func dress(_ ops: Operations) throws -> Notes {
        var world = Notes()
        let garden = try ops.createTag(name: "garden")
        world.garden = garden
        let gone = try ops.createTag(name: "gone")
        world.note = try ops.createPost(title: "floating")
        let other = try ops.createPost(title: "another")
        world.other = other
        let home = try ops.createReading(name: "b holds it", kind: .book)
        _ = try ops.addPostToReading(world.note.id, to: home.id)
        let owned = try ops.createReading(name: "c owned", kind: .book)
        _ = try ops.setReadingOwned(owned.id, owned: true)
        let finished = try ops.createReading(name: "d finished", kind: .book)
        try ops.lockReading(finished.id)
        let full = try ops.createReading(name: "e full", kind: .book, maxPosts: 1)
        _ = try ops.addPostToReading(other.id, to: full.id)
        let collects = try ops.createReading(
            name: "f collects", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(garden.id)))
        let shows = try ops.createReading(
            name: "g shows it", kind: .gathering, querySpec: try RuleGrammar.encode(.star))
        try ops.setStarred(.post(world.note.id), starred: true)
        let dead = try ops.createReading(
            name: "h dead", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(gone.id)))
        try ops.deleteTag(gone.id, removing: .empty)
        world.lit = [try ops.createReading(name: "a plain", kind: .book), owned, collects]
        world.dark = [home, finished, full, shows, dead]
        return world
    }

    /// **RED ON OLD** (the row heard no hover, and nothing told the board which
    /// note was in flight). A plain book, an owned one that will ask, and a
    /// gathering that will tag it.
    @Test func aNoteHeldOverABooksRowLightsWhereItWouldAct() async throws {
        var world = Notes()
        try await withBoard { world = try Self.dress($0) } _: { board in
            let pasteboard = try await Board.lift(world.note.id)
            defer { pasteboard.releaseGlobally() }
            for book in world.lit {
                let row = try board.row(book)
                let target = try board.target(of: book)
                let light = try await held(
                    pasteboard, over: target, on: board, in: row.insetBy(dx: -12, dy: -1), contrast: Self.seen, wait: true)
                #expect(light.operation == .copy)
                let box = try #require(light.changed.box, "\(book.name) lights: the drop acts")
                #expect(box.width > row.width * 0.9 && box.height > row.height * 0.8, "the whole row: \(box) in \(row)")
            }
        }
    }

    /// The guard: the same note over a book that holds it, a finished one, a
    /// full one, a gathering that shows it and one whose tag was deleted.
    /// Nothing lights, and the drop still runs, so the refusal is said.
    @Test func aNoteOverARowThatWouldOnlyRefuseIsDark() async throws {
        var world = Notes()
        try await withBoard { world = try Self.dress($0) } _: { board in
            let pasteboard = try await Board.lift(world.note.id)
            defer { pasteboard.releaseGlobally() }
            for book in world.dark {
                let row = try board.row(book)
                let target = try board.target(of: book)
                let dark = try await held(
                    pasteboard, over: target, on: board, in: row.insetBy(dx: -12, dy: -1), contrast: Self.atAll, wait: true)
                #expect(dark.changed.isEmpty, "\(book.name) stays dark")
                #expect(dark.operation == .copy, "\(book.name) still takes the drop")
            }
            let finished = try #require(world.dark.first { $0.name == "d finished" })
            let target = try board.target(of: finished)
            let info = board.info(pasteboard, over: target)
            _ = await SwiftUIDropDrive.hold(info, over: target)
            _ = await SwiftUIDropDrive.drop(info, on: target)
            _ = await SwiftUIDropDrive.wait(upTo: 3) { board.session.status.current != nil }
            #expect(board.session.status.current?.kind == .refusal, "the finished book refuses in words")
        }
    }

    /// The guard: what the rule reads of a note, straight from the store.
    @Test func whatTheRuleReadsOfAHeldNote() async throws {
        var world = Notes()
        try await withBoard { world = try Self.dress($0) } _: { board in
            let id = world.note.id
            let standing = try await board.session.database.read { try NoteStanding.read($0, noteID: id, boardWing: "") }
            for book in board.model.books {
                let lights = NoteRowDropRule.lights(book, boardWing: "", note: standing)
                #expect(lights == world.lit.contains { $0.id == book.reading.id }, "\(book.reading.name): \(lights)")
                #expect(!NoteRowDropRule.lights(book, boardWing: "elsewhere", note: standing), "a book never spans wings")
                #expect(!NoteRowDropRule.lights(book, boardWing: "", note: nil), "nothing in flight lights nothing")
            }
            let missing = try await board.session.database.read { try NoteStanding.read($0, noteID: "no-such-note", boardWing: "") }
            #expect(missing == nil, "an id that names no live note")
            try board.session.operations.archiveContainer(id)
            let archived = try await board.session.database.read { try NoteStanding.read($0, noteID: id, boardWing: "") }
            for book in board.model.books where world.lit.contains(where: { $0.id == book.reading.id }) {
                #expect(NoteRowDropRule.lights(book, boardWing: "", note: archived) == (book.reading.kind == .book),
                        "\(book.reading.name): a book takes an archived note, a gathering refuses it")
            }
        }
    }

    /// **RED ON OLD** (a gathering that hides owned notes lit for one its rule
    /// already matched, and the drop wrote nothing). The oracle is the drop's
    /// own operation, asked after the lights are read: a gathering's row lights
    /// exactly where the drop writes something, whether or not the gathering
    /// shows a note that an owned book holds.
    @Test func aGatheringLightsOnlyWhereTheDropWouldWrite() async throws {
        var note: Container!
        var asked: [Reading] = []
        try await withBoard { ops in
            let (garden, tide, ebb) = (try ops.createTag(name: "garden"), try ops.createTag(name: "tide"),
                                       try ops.createTag(name: "ebb"))
            note = try ops.createPost(title: "owned")
            let home = try ops.createReading(name: "home", kind: .book)
            _ = try ops.setReadingOwned(home.id, owned: true)
            _ = try ops.addPostToReading(note.id, to: home.id)
            try ops.applyTag(garden.id, toPost: note.id)
            try ops.setStarred(.post(note.id), starred: true)
            // The two that write come last: what they write, the others would read.
            let rules: [(String, RuleTerm, hides: Bool)] = [
                ("its tag, hidden", .tag(garden.id), true),
                ("its tag, shown", .tag(garden.id), false),
                ("the star, hidden", .star, true),
                ("either tag, hidden", .or([.tag(tide.id), .tag(garden.id)]), true),
                ("its tag and not another, hidden", .and([.tag(garden.id), .not(.tag(tide.id))]), true),
                ("another tag, hidden", .tag(tide.id), true),
                ("a third tag, shown", .tag(ebb.id), false),
            ]
            asked = try rules.map { name, rule, hides in
                let made = try ops.createReading(name: name, kind: .gathering, querySpec: try RuleGrammar.encode(rule))
                try ops.setReadingHideOwned(made.id, hides)
                return made
            }
        } _: { board in
            let id = note.id
            let standing = try await board.session.database.read { try NoteStanding.read($0, noteID: id, boardWing: "") }
            let lit = Set(board.model.books.filter { NoteRowDropRule.lights($0, boardWing: "", note: standing) }.map(\.reading.id))

            let hidden = try #require(asked.first)
            let pasteboard = try await Board.lift(id)
            defer { pasteboard.releaseGlobally() }
            let row = try board.row(hidden)
            let dark = try await held(
                pasteboard, over: try board.target(of: hidden), on: board, in: row.insetBy(dx: -12, dy: -1),
                contrast: Self.atAll, wait: true)
            #expect(dark.changed.isEmpty, "\(hidden.name): the row stays dark")
            #expect(dark.operation == .copy, "and still takes the drop")

            for gathering in asked {
                let wrote = try !board.session.operations.collectPostIntoSmartReading(id, into: gathering.id).alreadyMatched
                #expect(lit.contains(gathering.id) == wrote,
                        "\(gathering.name): lights \(lit.contains(gathering.id)), the drop writes \(wrote)")
            }
        }
    }

    /// **RED ON OLD** (the plain add cleared the last error and said nothing).
    @Test func aNoteThatJoinsABookIsSaid() async throws {
        var world = Notes()
        try await withBoard { world = try Self.dress($0) } _: { board in
            let pasteboard = try await Board.lift(world.note.id)
            defer { pasteboard.releaseGlobally() }
            let target = try board.target(of: world.lit[0])
            let info = board.info(pasteboard, over: target)
            _ = await SwiftUIDropDrive.hold(info, over: target)
            #expect(await SwiftUIDropDrive.drop(info, on: target))
            let (note, book) = (world.note.id, world.lit[0].id)
            let joined = await SwiftUIDropDrive.wait(upTo: 3) {
                ((try? await board.session.database.read { try Queries.noteMemberships($0, postID: note) }) ?? [])
                    .contains { $0.book.id == book }
            }
            #expect(joined, "the note joined the book")
            _ = await SwiftUIDropDrive.wait(upTo: 2) { board.session.status.spoken != nil }
            #expect(board.session.status.quietLine?.text == "Added to \u{201C}a plain\u{201D}.")
            #expect(board.session.status.quietLine?.kind == .receipt)
        }
    }

    // MARK: The same row, dragged again

    /// Whether `book`'s row lights under the note `pasteboard` carries. The
    /// dark row still takes the drop.
    private func lights(_ book: Reading, under pasteboard: NSPasteboard, on board: Board) async throws -> Bool {
        let row = try board.row(book)
        let light = try await held(
            pasteboard, over: try board.target(of: book), on: board, in: row.insetBy(dx: -12, dy: -1),
            contrast: Self.atAll, wait: true)
        #expect(light.operation == .copy, "\(book.name) takes the drop, lit or dark")
        return !light.changed.isEmpty
    }

    /// **RED ON OLD** (the note's facts were read once, as its row's payload
    /// was first made, and SwiftUI may keep that payload for the row's next
    /// drag (`NoteDragToken`): the row lit for the book its own first drop had
    /// put the note in). Nothing is said between the two drags, so what is
    /// asked is the board's own reading.
    @Test func aBookTheNoteWasJustDroppedInIsDarkForItsNextDrag() async throws {
        var world = Notes()
        try await withBoard { world = try Self.dress($0) } _: { board in
            let plain = world.lit[0]
            let pasteboard = try await Board.lift(world.note.id)
            defer { pasteboard.releaseGlobally() }
            #expect(try await lights(plain, under: pasteboard, on: board), "\(plain.name) does not hold the note: lit")

            let target = try board.target(of: plain)
            let info = board.info(pasteboard, over: target)
            _ = await SwiftUIDropDrive.hold(info, over: target)
            #expect(await SwiftUIDropDrive.drop(info, on: target))
            let joined = await SwiftUIDropDrive.wait(upTo: 3) {
                board.model.books.first { $0.reading.id == plain.id }?.postCount == 1
            }
            try #require(joined, "the note joined the book, and the row counts it")
            await SwiftUIDropDrive.turn(0.4)

            #expect(try await !lights(plain, under: pasteboard, on: board), "\(plain.name) holds the note now: dark")
        }
    }

    /// **RED ON OLD** (the same reading, made before the change). Between two
    /// drags of one row the note is taken out of a book, and tagged so that a
    /// gathering shows it, by doors that are not the board's: the book lights
    /// again, and the gathering is dark.
    @Test func aNoteChangedElsewhereIsJudgedByWhatItIsNow() async throws {
        var world = Notes()
        try await withBoard { world = try Self.dress($0) } _: { board in
            let home = try #require(world.dark.first { $0.name == "b holds it" })
            let collects = try #require(world.lit.first { $0.name == "f collects" })
            let pasteboard = try await Board.lift(world.note.id)
            defer { pasteboard.releaseGlobally() }
            #expect(try await !lights(home, under: pasteboard, on: board), "\(home.name) holds the note: dark")
            #expect(try await lights(collects, under: pasteboard, on: board), "\(collects.name) would tag it: lit")

            try board.session.operations.removePostFromReading(world.note.id, from: home.id)
            try board.session.operations.applyTag(world.garden.id, toPost: world.note.id)
            _ = await SwiftUIDropDrive.wait(upTo: 3) {
                board.model.books.first { $0.reading.id == home.id }?.postCount == 0
            }
            await SwiftUIDropDrive.turn(0.4)

            #expect(try await lights(home, under: pasteboard, on: board), "\(home.name) no longer holds it: lit")
            #expect(try await !lights(collects, under: pasteboard, on: board), "\(collects.name) shows it already: dark")
        }
    }

    /// The guard: one note's drag, another's, then the first one's again. Each
    /// is judged by its own facts. That a real drag says its note every time
    /// is `DragPayloadTests.aNotesRowSaysItsNoteWheneverItIsDragged`'s to read
    /// and a walk's to show.
    @Test func theNoteSaidLastIsTheOneJudged() async throws {
        var world = Notes()
        try await withBoard { world = try Self.dress($0) } _: { board in
            let home = try #require(world.dark.first { $0.name == "b holds it" })
            for (note, lit) in [(world.note!, false), (world.other!, true), (world.note!, false)] {
                let pasteboard = try await Board.lift(note.id)
                defer { pasteboard.releaseGlobally() }
                #expect(try await lights(home, under: pasteboard, on: board) == lit,
                        "\(note.title ?? "") over \(home.name): \(lit ? "lit" : "dark")")
            }
        }
    }

    // MARK: A file over what stands on the board

    /// **RED ON OLD** (the row and the header refused the file, and nothing
    /// behind them was asked). The board lights whole, as it does beside them,
    /// and the file becomes the note it becomes there. Dropped, the outline is
    /// out, on the bare board too: SwiftUI sends a target one more update after
    /// its drop, and a light set on an update would stand from then on. That
    /// line guards the lit target's own rule and is not red on old.
    @Test(arguments: ["a book's row", "a section's header", "the bare board"])
    func aFileOverWhatStandsOnTheBoardIsTheBoardsImport(_ place: String) async throws {
        var book: Reading!
        try await withBoard { ops in
            book = try ops.createReading(name: "essays", kind: .book)
        } _: { board in
            let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: folder) }
            let file = folder.appendingPathComponent("harbour.md")
            try Data("The lamp is lit.".utf8).write(to: file)
            let pasteboard = SwiftUIDropDrive.board("bookcase-file") { $0.writeObjects([file as NSURL]) }
            defer { pasteboard.releaseGlobally() }

            let row = try board.row(book)
            let y = place == "a book's row" ? row.midY : place == "a section's header" ? row.minY - 10 : row.maxY + 80
            let target = try board.front(at: CGPoint(x: row.midX, y: y))
            let box = board.frame(target)
            let itself = switch place {
            case "a book's row": abs(box.minY - row.minY) <= 1 && abs(box.maxY - row.maxY) <= 1
            case "a section's header": box.maxY <= row.minY + 1 && box.height < 60
            default: box.minY < row.minY && box.maxY > row.maxY + 80
            }
            try #require(itself, "\(place) is what the file is held over: \(box), the row \(row)")
            let edge = try board.boardEdge()
            let before = try DropPicture(board.hosting)
            let light = try await held(pasteboard, over: target, on: board, in: edge, contrast: 1.5)
            #expect(light.operation == .copy, "\(place) takes the file")
            #expect(!light.changed.isEmpty, "the board's own outline lights over \(place)")

            let info = board.info(pasteboard, over: target)
            _ = await SwiftUIDropDrive.hold(info, over: target)
            #expect(await SwiftUIDropDrive.drop(info, on: target))
            #expect(try DropPicture(board.hosting).changes(since: before, in: edge, contrast: Self.atAll).isEmpty,
                    "dropped on \(place): the outline is out")
            let landed = await SwiftUIDropDrive.wait(upTo: 4) {
                ((try? await board.session.database.read {
                    try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM container WHERE kind = 'post'")
                }) ?? 0) == 1
            }
            #expect(landed, "one note, from the file")
            let id = book.id
            let members = try await board.session.database.read {
                try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM reading_post WHERE reading_id = ?", arguments: [id])
            }
            #expect(members == 0, "in the Pool, never in the book under the pointer")
            _ = await SwiftUIDropDrive.wait(upTo: 2) { board.session.status.spoken != nil }
            #expect(board.session.status.quietLine?.kind == .receipt, "\(String(describing: board.session.status.spoken))")
        }
    }

    /// The guard: a file carried off a row onto the bare board keeps the
    /// board's outline, whichever of the two targets hears of it first.
    @Test(arguments: ["the board is entered first", "the row is left first"])
    func theOutlineStandsAsAFileCrossesFromARowToTheBareBoard(_ order: String) async throws {
        var book: Reading!
        try await withBoard { ops in
            book = try ops.createReading(name: "essays", kind: .book)
        } _: { board in
            let pasteboard = SwiftUIDropDrive.board("bookcase-crossing") {
                $0.writeObjects([URL(fileURLWithPath: "/tmp/harbour.md") as NSURL])
            }
            defer { pasteboard.releaseGlobally() }
            let row = try board.row(book)
            let onRow = try board.target(of: book)
            let bare = CGPoint(x: row.midX, y: row.maxY + 80)
            let onBoard = try board.front(at: bare)
            #expect(onRow !== onBoard, "the row's target and the board's are two")
            let edge = try board.boardEdge()
            let before = try DropPicture(board.hosting)

            let leaving = board.info(pasteboard, over: onRow)
            _ = await SwiftUIDropDrive.hold(leaving, over: onRow)
            let entering = DrivenDraggingInfo(pasteboard, in: board.window, at: board.windowPoint(bare))
            if order == "the row is left first" { onRow.draggingExited(leaving) }
            entering._lastDragDestinationOperation = onBoard.draggingEntered(entering).rawValue
            if order != "the row is left first" { onRow.draggingExited(leaving) }
            await SwiftUIDropDrive.turn()
            entering._lastDragDestinationOperation = onBoard.draggingUpdated(entering).rawValue
            await SwiftUIDropDrive.turn()
            #expect(try !DropPicture(board.hosting).changes(since: before, in: edge, contrast: 1.5).isEmpty,
                    "\(order): the outline stands over the bare board")
            await SwiftUIDropDrive.leave(entering, onBoard)
            #expect(try DropPicture(board.hosting).changes(since: before, in: edge, contrast: Self.atAll).isEmpty, "dark again")
        }
    }
}
