import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// HER DUPLICATE BOOK… on the wire — the act (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-8, R-1168-2): `duplicateReadingForClient`, her door's body behind the
// caller's guard and the wire's name check, one transaction, ONE entry under
// the client's label where her door has none. Exact state transitions: the
// configuration copied, never the state; a plain duplicate pointing at every
// member; a duplicate with copies holding copies of the members the filter
// keeps and nothing of the rest; the copies' tags riding as rows no book
// hears; the undo taking exactly what the act minted and the redo returning
// exactly that; the guard first, and a refusal anywhere rolling the whole
// transaction back. Who may act, and which members a client's duplicate with
// copies keeps, is the server's per-call rule (`MCPDuplicateBookServerTests`).
// Her own suites run unmodified as the extracted body's parity proof.

private struct GuardRefused: Error, Equatable {}

@Suite("VX-1168 — duplicate a book on the wire: the act")
struct MCPDuplicateBookActsTests {
    private let client = "claude-code"

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    private func label(_ deep: Bool) -> String {
        (deep ? Operations.MCPWriteAct.bookDuplicateWithCopies : .bookDuplicate).undoLabel(client: client)
    }

    private func reading(_ db: AppDatabase, _ id: String) throws -> Reading {
        try #require(try db.read { try Reading.fetchOne($0, key: id) })
    }

    /// The live member rows of a book, in its order.
    private func memberRows(_ db: AppDatabase, _ bookID: String) throws -> [ReadingPost] {
        try db.read { db in
            try ReadingPost.fetchAll(
                db,
                sql: """
                    SELECT * FROM reading_post WHERE reading_id = ? AND deleted_at IS NULL AND status = 'member'
                    ORDER BY position, id
                    """,
                arguments: [bookID])
        }
    }

    private func liveChapters(_ db: AppDatabase, _ bookID: String) throws -> [String] {
        try db.read { db in
            try String.fetchAll(
                db, sql: "SELECT name FROM reading_section WHERE reading_id = ? AND deleted_at IS NULL ORDER BY position, id",
                arguments: [bookID])
        }
    }

    private func liveNoteCount(_ db: AppDatabase) throws -> Int {
        try db.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM container WHERE deleted_at IS NULL") ?? 0 }
    }

    private func isLive(_ db: AppDatabase, _ postID: String) throws -> Bool {
        try db.read { db in
            try Bool.fetchOne(
                db, sql: "SELECT EXISTS (SELECT 1 FROM container WHERE id = ? AND deleted_at IS NULL)",
                arguments: [postID]) ?? false
        }
    }

    /// Every row the act could write, for the rolled-back pins.
    private func everything(_ db: AppDatabase) throws -> [String] {
        try db.read { db in
            try ["reading", "reading_section", "reading_post", "container", "container_block", "block", "variant",
                 "edge", "block_comment", "post_tag", "tag", "sync_outbox"].flatMap { table in
                try Row.fetchAll(db, sql: "SELECT * FROM \(table) ORDER BY rowid").map { "\(table): \($0)" }
            }
        }
    }

    /// A configured book in a wing — a rule, an outflow, the arrivals dial,
    /// extents, the journal trait, a sort, starred, finished, on a shelf — with
    /// a chapter, three members (the middle one filed in the chapter and
    /// pinned, the last tagged), and a waiting arrival.
    private func world(_ ops: Operations) throws -> (book: String, members: [String], chapter: String, wing: String,
                                                     tag: String, waiting: String) {
        let wing = try ops.createWing(name: "Studio")
        let tag = try ops.createTag(name: "letters", wingID: wing.id)
        let shelf = try ops.createShelf(name: "Front", wingID: wing.id)
        let book = try ops.createReading(
            name: "Letters", kind: .book, profile: Queries.journalTraitProfile, sortField: .entryDate, sortDir: .desc,
            querySpec: try RuleGrammar.encode(.tag(tag.id)), maxPosts: 10, wordTarget: 5000, wingId: wing.id,
            intakeSeating: .arrivals, autoTagIDs: [tag.id], shelfId: shelf.id)
        let chapter = try ops.createSection(in: book.id, name: "Part one")
        var members: [String] = []
        for name in ["first", "second", "third"] {
            let note = try ops.createPost(title: name, wingId: wing.id)
            _ = try ops.newBlock(in: note.id, text: "\(name) words.", registeringUndo: false)
            _ = try ops.addPostToReading(note.id, to: book.id)
            members.append(note.id)
        }
        try ops.assignPostToSection(members[1], in: book.id, section: chapter.id)
        try ops.setMembershipPinned(members[1], in: book.id, pinned: true)
        let waiting = try ops.createPost(title: "waiting", wingId: wing.id)
        _ = try ops.newBlock(in: waiting.id, text: "Waiting words.", registeringUndo: false)
        _ = try ops.applyTag(tag.id, toPost: waiting.id)
        try ops.setShelfPinned(book.id, pinned: true)
        try ops.lockReading(book.id)
        return (book.id, members, chapter.id, wing.id, tag.id, waiting.id)
    }

    // MARK: - Plain: the same notes

    @Test func aPlainDuplicateCarriesTheConfigurationNeverTheStateAndPointsAtEveryMember() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let notesBefore = try liveNoteCount(db)
            let sourceRows = try memberRows(db, w.book)

            let landed = try ops.duplicateReadingForClient(
                w.book, name: "  Letters again  ", deep: false, keeping: nil, namesCountedBy: nil,
                undoLabel: label(false))

            let source = try reading(db, w.book)
            let copy = try reading(db, landed.duplicate.reading.id)
            #expect(copy.name == "Letters again", "the name trimmed, as create_book's")
            #expect(copy.kind == .book && copy.wingId == w.wing)
            #expect(copy.profile == source.profile && copy.sortField == source.sortField && copy.sortDir == source.sortDir)
            #expect(copy.querySpec == source.querySpec && copy.autoTagIds == source.autoTagIds
                    && copy.intakeSeating == source.intakeSeating)
            #expect(copy.maxPosts == 10 && copy.wordTarget == 5000)
            #expect(copy.shelfId == nil && !copy.starred && !copy.locked && !copy.owned && copy.sealedAt == nil
                    && copy.archivedAt == nil, "born unshelved, unstarred, open, not owned, unsealed, unarchived")
            #expect(try liveChapters(db, copy.id) == ["Part one"])
            let rows = try memberRows(db, copy.id)
            #expect(rows.map(\.postId) == w.members && landed.memberIDs == w.members, "the same notes, in order")
            #expect(rows.map(\.position) == sourceRows.map(\.position) && rows.map(\.pinnedAt) == sourceRows.map(\.pinnedAt))
            let copyChapter = try #require(try db.read { db in
                try String.fetchOne(db, sql: "SELECT id FROM reading_section WHERE reading_id = ?", arguments: [copy.id])
            })
            #expect(rows.map(\.sectionId) == [nil, copyChapter, nil], "re-pointed at the copied chapter")
            #expect(try db.read { db in
                try Int.fetchOne(
                    db, sql: "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND post_id = ?",
                    arguments: [copy.id, w.waiting])
            } == 0, "an arrival is the source's judgment, never its contents")
            #expect(landed.duplicate.copied.isEmpty && landed.leftOut == 0)
            #expect(try liveNoteCount(db) == notesBefore, "nothing copied")
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's book duplicate", "ONE client-named entry")
        }
    }

    /// Her door's duplicate registers no entry (the Trash is its road) — the
    /// one body, the wire's entry its own.
    @Test func herDoorStaysUndoLess() throws {
        try withUndo { ops, stack, _ in
            let w = try world(ops)
            _ = try ops.duplicateReading(w.book, name: "Hers", deep: false)
            _ = try ops.duplicateReading(w.book, name: "Hers too", deep: true)
            #expect(stack.depth == 0)
        }
    }

    // MARK: - With copies: only what the filter keeps

    @Test func aDuplicateWithCopiesHoldsCopiesOfTheKeptMembersAndNothingOfTheRest() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let notesBefore = try liveNoteCount(db)
            let asked = LockIsolated<[String]>([])
            let landed = try ops.duplicateReadingForClient(
                w.book, name: "Letters copied", deep: true,
                keeping: { _, postID in
                    asked.withValue { $0.append(postID) }
                    return postID != w.members[1]
                },
                namesCountedBy: nil, undoLabel: label(true))

            #expect(asked.value == w.members, "asked of every member, in the book's order")
            #expect(landed.leftOut == 1)
            let forks = landed.duplicate.copied
            #expect(forks.map(\.originalID) == [w.members[0], w.members[2]], "the kept members alone are copied")
            #expect(landed.memberIDs == forks.map(\.copyID))
            #expect(try liveNoteCount(db) == notesBefore + 2, "no copy of the member left out")
            let rows = try memberRows(db, landed.duplicate.reading.id)
            #expect(rows.map(\.postId) == forks.map(\.copyID), "the copies are the members; the left-out one is absent")
            #expect(!rows.contains { $0.postId == w.members[1] }, "never pointed at either")
            for fork in forks { #expect(fork.copyID != fork.originalID) }
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's book duplicate with copies")
        }
    }

    /// The copies' tags ride as her deep duplicate's do — rows copied, no
    /// applying act — so no living book seats or bells a copy.
    @Test func theCopiesTagsRideAsRowsNoBookHears() throws {
        try withUndo { ops, _, db in
            let tag = try ops.createTag(name: "board")
            let living = try ops.createReading(
                name: "Board book", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let book = try ops.createReading(name: "Source", kind: .book)
            let note = try ops.createPost(title: "tagged")
            _ = try ops.newBlock(in: note.id, text: "Tagged words.", registeringUndo: false)
            _ = try ops.addPostToReading(note.id, to: book.id)
            _ = try ops.applyTag(tag.id, toPost: note.id)
            let landed = try ops.duplicateReadingForClient(
                book.id, name: "Copied", deep: true, keeping: { _, _ in true }, namesCountedBy: nil,
                undoLabel: label(true))
            let copyID = try #require(landed.duplicate.copied.first?.copyID)
            let (tags, rows) = try db.read { db in
                (try String.fetchAll(
                    db, sql: "SELECT tag_id FROM post_tag WHERE post_id = ? AND deleted_at IS NULL", arguments: [copyID]),
                 try Int.fetchOne(
                    db, sql: "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND post_id = ?",
                    arguments: [living.id, copyID]) ?? 0)
            }
            #expect(tags == [tag.id], "the copy wears the source's tag")
            #expect(rows == 0, "the living book neither seats nor bells the copy")
        }
    }

    // MARK: - Undo and redo

    @Test func theUndoTakesExactlyWhatTheActMintedAndTheRedoReturnsExactlyThat() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let landed = try ops.duplicateReadingForClient(
                w.book, name: "Letters copied", deep: true, keeping: { _, _ in true }, namesCountedBy: nil,
                undoLabel: label(true))
            let copyID = landed.duplicate.reading.id
            let copies = landed.duplicate.copied.map(\.copyID)
            let rowsBefore = try memberRows(db, copyID).map(\.id)
            let notesAfterAct = try liveNoteCount(db)

            #expect(try stack.undo(with: ops) == label(true))
            #expect(try db.read { try Reading.fetchOne($0, key: copyID)?.deletedAt } != nil, "the book in the Trash")
            #expect(try liveChapters(db, copyID).isEmpty)
            #expect(try memberRows(db, copyID).isEmpty)
            for copy in copies { #expect(try !isLive(db, copy), "each copy with it") }
            for member in w.members { #expect(try isLive(db, member), "the source's notes untouched") }
            #expect(try memberRows(db, w.book).map(\.postId) == w.members, "the source book untouched")
            let stamps = try db.read { db in
                try Set(String.fetchAll(
                    db,
                    sql: """
                        SELECT deleted_at FROM reading WHERE id = ?
                        UNION SELECT deleted_at FROM reading_section WHERE reading_id = ?
                        UNION SELECT deleted_at FROM reading_post WHERE reading_id = ?
                        """,
                    arguments: [copyID, copyID, copyID]))
            }
            #expect(stamps.count == 1, "one stamp for the whole act")

            #expect(try stack.redo(with: ops) == label(true))
            #expect(try db.read { try Reading.fetchOne($0, key: copyID)?.deletedAt } == nil)
            #expect(try memberRows(db, copyID).map(\.id) == rowsBefore, "the SAME membership rows")
            #expect(try liveChapters(db, copyID) == ["Part one"])
            #expect(try liveNoteCount(db) == notesAfterAct, "every copy back")
        }
    }

    /// The redo revives exactly the rows its undo took and rings nothing. A
    /// duplicate carries its source's rule but none of its arrivals or
    /// dismissals, so a resume catch-up at the revived book would ring every
    /// rule match it holds no row for — a dismissed arrival of the source, one
    /// finishing dismissed, a match the finished source never rang, and (with
    /// copies) the source's own member — rows the act never wrote
    /// (`notes/plans/vx-1168-execution-plan.md`, A-1168-13).
    @Test(arguments: [false, true])
    func theRedoRevivesExactlyWhatTheUndoTookAndRingsNoArrival(deep: Bool) throws {
        try withUndo { ops, stack, db in
            let tag = try ops.createTag(name: "letters")
            let book = try ops.createReading(
                name: "Letters", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag.id)), intakeSeating: .arrivals)
            func note(_ title: String) throws -> String {
                let note = try ops.createPost(title: title)
                _ = try ops.newBlock(in: note.id, text: "\(title) words.", registeringUndo: false)
                return note.id
            }
            func arrivalRow(_ postID: String) throws -> String {
                try #require(try db.read { db in
                    try String.fetchOne(
                        db,
                        sql: """
                            SELECT id FROM reading_post
                            WHERE reading_id = ? AND post_id = ? AND status = 'arrival' AND deleted_at IS NULL
                            """,
                        arguments: [book.id, postID])
                })
            }
            let member = try note("member")
            _ = try ops.addPostToReading(member, to: book.id)
            _ = try ops.applyTag(tag.id, toPost: member)
            let dismissed = try note("dismissed")
            _ = try ops.applyTag(tag.id, toPost: dismissed)
            try ops.dismissArrival(try arrivalRow(dismissed))
            let waiting = try note("waiting")
            _ = try ops.applyTag(tag.id, toPost: waiting)
            _ = try arrivalRow(waiting)
            try ops.lockReading(book.id)  // finishing dismisses the waiting arrival
            let unrung = try note("unrung")
            _ = try ops.applyTag(tag.id, toPost: unrung)  // a finished book's intake is paused: no row

            let landed = try ops.duplicateReadingForClient(
                book.id, name: "Letters again", deep: deep, keeping: deep ? { _, _ in true } : nil,
                namesCountedBy: nil, undoLabel: label(deep))
            let duplicateID = landed.duplicate.reading.id
            func pairRows() throws -> [Row] {
                try db.read { db in
                    try Row.fetchAll(
                        db, sql: "SELECT * FROM reading_post WHERE reading_id = ? ORDER BY id", arguments: [duplicateID])
                }
            }
            func arrivals() throws -> Int {
                try db.read { db in
                    try Int.fetchOne(
                        db, sql: "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND status = 'arrival'",
                        arguments: [duplicateID]) ?? 0
                }
            }
            let written = try pairRows()
            #expect(written.count == 1, "the act writes one member row")
            #expect(try arrivals() == 0, "and rings nothing")
            let chapters = try liveChapters(db, duplicateID)
            let notesAfterAct = try liveNoteCount(db)

            #expect(try stack.undo(with: ops) == label(deep))
            #expect(try stack.redo(with: ops) == label(deep))
            #expect(try pairRows() == written, "the redo revives exactly the rows the act wrote")
            #expect(try arrivals() == 0, "and rings no arrival at the duplicate")
            #expect(try liveChapters(db, duplicateID) == chapters)
            #expect(try liveNoteCount(db) == notesAfterAct)
            for source in [member, dismissed, waiting, unrung] {
                #expect(try db.read { db in
                    try Int.fetchOne(
                        db, sql: "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND post_id = ?",
                        arguments: [duplicateID, source]) ?? 0
                } == (source == member && !deep ? 1 : 0), "\(source)")
            }
        }
    }

    /// A plain duplicate's undo leaves the shared notes alone (it minted none),
    /// and a copy she deleted by hand stays deleted through undo and redo —
    /// the undo passes over what is already dead.
    @Test func theUndoPassesOverWhatIsAlreadyDeadAndNeverTouchesTheSharedNotes() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let plain = try ops.duplicateReadingForClient(
                w.book, name: "Plain", deep: false, keeping: nil, namesCountedBy: nil, undoLabel: label(false))
            let copied = try ops.duplicateReadingForClient(
                w.book, name: "Copied", deep: true, keeping: { _, _ in true }, namesCountedBy: nil,
                undoLabel: label(true))
            let gone = try #require(copied.duplicate.copied.first?.copyID)
            try ops.deleteContainer(gone)

            #expect(try stack.undo(with: ops) == label(true))
            #expect(try stack.redo(with: ops) == label(true))
            #expect(try !isLive(db, gone), "her delete stands")
            #expect(try memberRows(db, copied.duplicate.reading.id).count == 2)

            #expect(try stack.undo(with: ops) == label(true))
            #expect(try stack.undo(with: ops) == label(false))
            #expect(try db.read { try Reading.fetchOne($0, key: plain.duplicate.reading.id)?.deletedAt } != nil)
            for member in w.members { #expect(try isLive(db, member), "the shared notes stay") }
        }
    }

    // MARK: - The name

    @Test func theNameIsCheckedInTheSourcesWingAmongTheReadingsTheReachCounts() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let twin = try ops.createReading(name: "Taken", kind: .book, wingId: w.wing)
            _ = try ops.createReading(name: "Elsewhere", kind: .book)  // Home: never in the Studio's way
            let before = try everything(db)

            #expect(throws: OperationError.duplicateBookName(name: "Taken")) {
                try ops.duplicateReadingForClient(
                    w.book, name: "taken", deep: false, keeping: nil, namesCountedBy: { _, _ in true },
                    undoLabel: label(false))
            }
            #expect(try everything(db) == before && stack.depth == 0)

            let passed = try ops.duplicateReadingForClient(
                w.book, name: "taken", deep: false, keeping: nil,
                namesCountedBy: { _, id in id != twin.id }, undoLabel: label(false))
            #expect(try reading(db, passed.duplicate.reading.id).name == "taken", "a reading it doesn't count is passed by")
            let otherWing = try ops.duplicateReadingForClient(
                w.book, name: "Elsewhere", deep: false, keeping: nil, namesCountedBy: nil, undoLabel: label(false))
            #expect(try reading(db, otherWing.duplicate.reading.id).name == "Elsewhere", "another wing's name is free")
            let blank = try ops.duplicateReadingForClient(
                w.book, name: "\u{0}\u{0}", deep: false, keeping: nil, namesCountedBy: nil, undoLabel: label(false))
            #expect(try reading(db, blank.duplicate.reading.id).name == DisplayTitle.placeholder,
                    "a name holding nothing once stripped reads as the placeholder")
        }
    }

    // MARK: - Refusals and the guard

    @Test func herRefusalsComeThroughAsHerOpsOwnAndWriteNothing() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let gathering = try ops.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(w.tag)), wingId: w.wing)
            let owned = try ops.createReading(name: "Vault", kind: .book)
            _ = try ops.setReadingOwned(owned.id, owned: true)
            let before = try everything(db)

            #expect(throws: OperationError.wrongReadingKind(id: gathering.id, expected: .book)) {
                try ops.duplicateReadingForClient(
                    gathering.id, name: "Board copy", deep: false, keeping: nil, namesCountedBy: nil,
                    undoLabel: label(false))
            }
            #expect(throws: OperationError.ownedBookDuplicatesDeep(id: owned.id)) {
                try ops.duplicateReadingForClient(
                    owned.id, name: "Vault copy", deep: false, keeping: nil, namesCountedBy: nil, undoLabel: label(false))
            }
            #expect(throws: OperationError.readingNotFound(id: "no-such-book")) {
                try ops.duplicateReadingForClient(
                    "no-such-book", name: "x", deep: false, keeping: nil, namesCountedBy: nil, undoLabel: label(false))
            }
            #expect(try everything(db) == before && stack.depth == 0)
            let deep = try ops.duplicateReadingForClient(
                owned.id, name: "Vault copy", deep: true, keeping: nil, namesCountedBy: nil, undoLabel: label(true))
            #expect(try !reading(db, deep.duplicate.reading.id).owned, "an owned book duplicates deep, born not owned")
        }
    }

    /// The guard runs FIRST, inside the act's transaction: a refusal there
    /// writes nothing, and a refusal later in the act rolls back the guard's
    /// own write with it.
    @Test func theGuardRunsFirstAndARefusalAnywhereRollsTheWholeActBack() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let owned = try ops.createReading(name: "Vault", kind: .book)
            _ = try ops.setReadingOwned(owned.id, owned: true)
            let before = try everything(db)
            let order = LockIsolated<[String]>([])

            #expect(throws: GuardRefused()) {
                try ops.duplicateReadingForClient(
                    w.book, name: "Never", deep: true,
                    keeping: { _, _ in order.withValue { $0.append("filter") }; return true },
                    namesCountedBy: nil, undoLabel: label(true),
                    guardedBy: { _ in
                        order.withValue { $0.append("guard") }
                        throw GuardRefused()
                    })
            }
            #expect(order.value == ["guard"], "the guard first; nothing after it ran")
            #expect(try everything(db) == before && stack.depth == 0)

            #expect(throws: OperationError.ownedBookDuplicatesDeep(id: owned.id)) {
                try ops.duplicateReadingForClient(
                    owned.id, name: "Vault copy", deep: false, keeping: nil, namesCountedBy: nil,
                    undoLabel: label(false),
                    guardedBy: { db in
                        try db.execute(sql: "UPDATE reading SET name = 'guard wrote' WHERE id = ?", arguments: [w.book])
                    })
            }
            #expect(try everything(db) == before, "the guard's own write rolled back with the act")
        }
    }
}
