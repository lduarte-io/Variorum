import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THE TRASH'S PUT BACK on the wire — a book or a gathering, and a chapter: the
// acts (`notes/plans/vx-1168-execution-plan.md`, A-1168-10). A book's:
// `restoreBookForClient`, her Put back body (`restoreReadingRows` — chapters,
// memberships, a book deleted with its notes returning whole, the revival
// pass, the catch-up) run BEFORE the caller's guard inside one transaction, so
// the guard decides the RESTORED rows and any refusal rolls the whole act back;
// ONE entry whose inverse sends the book and the notes it brought back to the
// Trash on the ORIGINAL stamp. A chapter's: the guard first (its book is live),
// then her `restoreSectionRow`; ONE entry deleting it again on its own stamp.
// Who may act is the server's per-call rule (`MCPRestoreBookServerTests`).

private struct GuardRefused: Error, Equatable {}
private struct StandingRefused: Error, Equatable {}

/// The shared fixtures and readers of the two suites below.
private enum RestoreFixture {
    static let client = "claude-code"
    static let start = Date(timeIntervalSince1970: 1_782_864_000)
    static func day(_ n: Double) -> Date { start.addingTimeInterval(n * 86_400) }
    static func spelled(_ date: Date) -> String { DateFormatter.variorumISO8601.string(from: date) }

    static func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    /// `body` run while the clock stands at `date` (an undo pressed that much
    /// later).
    static func at<T>(_ date: Date, _ body: () throws -> T) rethrows -> T {
        try withDependencies { $0.date = .constant(date) } operation: { try body() }
    }

    static func deletedAt(_ db: AppDatabase, _ table: String, _ id: String) throws -> String? {
        try db.read { try String.fetchOne($0, sql: "SELECT deleted_at FROM \(table) WHERE id = ?", arguments: [id]) }
    }

    /// Every row a restore, its revival pass, its catch-up or a guard could
    /// write — for the rolled-back pins. `sync_outbox` and the search index
    /// included.
    static func everything(_ db: AppDatabase) throws -> [String] {
        try db.read { db in
            try ["container", "container_block", "block", "variant", "edge", "block_tag", "block_comment",
                 "reading_post", "post_tag", "reference", "lens", "lens_choice", "reading", "reading_section",
                 "wing", "shelf", "setting", "purge_intent", "sync_outbox", "search_doc"].flatMap { table in
                try Row.fetchAll(db, sql: "SELECT * FROM \(table) ORDER BY rowid").map { "\(table): \($0)" }
            }
        }
    }

    /// One book's membership rows for one note, tombstones included.
    static func row(_ db: AppDatabase, book: String, note: String) throws -> Row? {
        try db.read {
            try Row.fetchOne($0, sql: """
                SELECT status, deleted_at, arrival_provenance FROM reading_post
                WHERE reading_id = ? AND post_id = ? ORDER BY rowid DESC LIMIT 1
                """, arguments: [book, note])
        }
    }
}

@Suite("VX-1168 — put a book back from the Trash on the wire: the act")
struct MCPRestoreBookActsTests {
    private typealias F = RestoreFixture
    private var label: String { Operations.MCPWriteAct.bookRestore.undoLabel(client: F.client) }

    /// "Letters" — a chapter, two notes (one with a saved version) — deleted
    /// together with its notes on one stamp.
    private func trashedWithNotes(_ ops: Operations, _ db: AppDatabase) throws -> (
        book: String, chapter: String, first: String, second: String, version: String, stamp: String
    ) {
        let book = try ops.createReading(name: "Letters", kind: .book)
        let chapter = try ops.createSection(in: book.id, name: "Part one")
        let first = try ops.createPost(title: "first")
        _ = try ops.newBlock(in: first.id, text: "Dear reader.", registeringUndo: false)
        let second = try ops.createPost(title: "second")
        _ = try ops.newBlock(in: second.id, text: "Yours.", registeringUndo: false)
        _ = try ops.addPostToReading(first.id, to: book.id)
        _ = try ops.addPostToReading(second.id, to: book.id)
        try ops.assignPostToSection(first.id, in: book.id, section: chapter.id)
        let version = try ops.saveNoteVersion(first.id).post
        _ = try ops.deleteReadingWithNotes(book.id)
        let stamp = try #require(try F.deletedAt(db, "reading", book.id))
        return (book.id, chapter.id, first.id, second.id, version.id, stamp)
    }

    // MARK: - The act

    @Test func aBookDeletedWithItsNotesComesBackWholeCountingThem() throws {
        try F.withUndo { ops, stack, db in
            let w = try trashedWithNotes(ops, db)
            let depth = stack.depth
            let landed = try ops.restoreBookForClient(w.book, undoLabel: label)
            #expect(landed == Operations.MCPBookRestore(
                bookID: w.book, isGathering: false, memberIDs: [w.first, w.second], notesBack: 2))
            for (table, id) in [("reading", w.book), ("reading_section", w.chapter), ("container", w.first),
                                ("container", w.second), ("container", w.version)] {
                #expect(try F.deletedAt(db, table, id) == nil, "\(table) \(id) is back")
            }
            #expect(try db.read {
                try String.fetchOne($0, sql: "SELECT section_id FROM reading_post WHERE post_id = ? AND deleted_at IS NULL",
                                    arguments: [w.first])
            } == w.chapter, "filed under its chapter again")
            #expect(stack.depth == depth + 1 && stack.topLabel == "claude-code's book put back from the Trash",
                    "ONE client-named entry")
        }
    }

    @Test func aGatheringComesBackAsAGatheringHoldingNone() throws {
        try F.withUndo { ops, _, db in
            let tag = try ops.createTag(name: "kept")
            let gathering = try ops.createReading(
                name: "Kept", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let note = try ops.createPost(title: "kept note")
            _ = try ops.applyTag(tag.id, toPost: note.id)
            try ops.deleteReading(gathering.id)
            let landed = try ops.restoreBookForClient(gathering.id, undoLabel: label)
            #expect(landed == Operations.MCPBookRestore(
                bookID: gathering.id, isGathering: true, memberIDs: [], notesBack: 0))
            #expect(try F.deletedAt(db, "reading", gathering.id) == nil)
        }
    }

    /// The guard runs AFTER her body, so it decides the restored rows: the
    /// book live again, in Home after its wing died, its memberships back.
    @Test func theGuardDecidesTheRestoredRows() throws {
        try F.withUndo { ops, _, db in
            let studio = try ops.createWing(name: "Studio")
            let book = try ops.createReading(name: "Studio book", kind: .book, wingId: studio.id)
            let note = try ops.createPost(title: "page", wingId: studio.id)
            _ = try ops.addPostToReading(note.id, to: book.id)
            try ops.deleteReading(book.id)
            try ops.deleteContainer(note.id)
            try ops.deleteWing(studio.id)
            let seen = LockIsolated<MCPGrantRule.BookFacts?>(nil)
            _ = try ops.restoreBookForClient(book.id, undoLabel: label, guardedBy: { db in
                let facts = try Queries.mcpBookFacts(db, readingID: book.id)
                seen.setValue(facts)
            })
            let facts = try #require(seen.value, "the decision read a live book")
            #expect(facts.wingID == "", "re-homed to Home before it was decided")
            #expect(try db.read {
                try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND deleted_at IS NULL",
                                 arguments: [book.id])
            } == 0, "its note is still in the Trash, so its row stays dead")
        }
    }

    /// **The rollback pin** (A-1168-10): a guard that refuses after her body —
    /// here after writing a row of its own, as a once grant's spend does —
    /// leaves EVERY row as it was: the notes that came back with the book,
    /// the revival pass's demotion in another book, the catch-up's arrival,
    /// the outbox, the search index, the guard's own write; and no undo entry.
    @Test func aRefusalAfterTheBodyRollsTheWholeActBack() throws {
        try F.withUndo { ops, stack, db in
            let work = try ops.createTag(name: "work")
            let book = try ops.createReading(name: "Living", kind: .book, querySpec: try RuleGrammar.encode(.tag(work.id)))
            let kept = try ops.createPost(title: "kept")
            let away = try ops.createPost(title: "away")
            for note in [kept, away] {
                _ = try ops.newBlock(in: note.id, text: "\(note.title ?? "") words.", registeringUndo: false)
                _ = try ops.addPostToReading(note.id, to: book.id)
            }
            _ = try ops.deleteReadingWithNotes(book.id)
            // `kept` comes back alone and joins an OWNED book meanwhile, so the
            // revival pass will demote that later owned-side row; `away` comes
            // back with the book; `gap` matches the rule meanwhile, so the
            // catch-up will ring it.
            try ops.restoreContainer(kept.id)
            let owner = try ops.createReading(name: "Owner", kind: .book)
            _ = try ops.setReadingOwned(owner.id, owned: true)
            _ = try ops.addPostToReading(kept.id, to: owner.id)
            let gap = try ops.createPost(title: "gap")
            _ = try ops.applyTag(work.id, toPost: gap.id)
            let before = try F.everything(db)
            let depth = stack.depth
            #expect(throws: GuardRefused.self) {
                try ops.restoreBookForClient(book.id, undoLabel: label, guardedBy: { db in
                    try db.execute(sql: "INSERT INTO setting (key, value) VALUES ('guard-wrote', '1')")
                    throw GuardRefused()
                })
            }
            #expect(try F.everything(db) == before, "every row as before")
            #expect(stack.depth == depth, "no entry")
            // The same fixture lands without the refusal — the body really wrote all of it.
            let landed = try ops.restoreBookForClient(book.id, undoLabel: label)
            #expect(landed.notesBack == 1 && landed.memberIDs.sorted() == [kept.id, away.id].sorted())
            #expect(try F.deletedAt(db, "container", away.id) == nil, "the note deleted with it came back")
            #expect(try F.row(db, book: owner.id, note: kept.id)?["status"] == "arrival", "the pass demoted")
            #expect(try F.row(db, book: book.id, note: gap.id)?["status"] == "arrival", "the catch-up rang")
        }
    }

    /// The catch-up's arrivals carry the client's name when the act is heard
    /// as the wire client (the MCP door's one call site hands it so).
    @Test func theCatchUpsArrivalsCarryTheClientsName() throws {
        try F.withUndo { ops, _, db in
            let work = try ops.createTag(name: "work")
            let book = try ops.createReading(name: "Living", kind: .book, querySpec: try RuleGrammar.encode(.tag(work.id)))
            try ops.deleteReading(book.id)
            let gap = try ops.createPost(title: "gap")
            _ = try ops.applyTag(work.id, toPost: gap.id)
            _ = try ops.heardAsWireClient(named: F.client).restoreBookForClient(book.id, undoLabel: label)
            let row = try #require(try F.row(db, book: book.id, note: gap.id))
            #expect(row["status"] == "arrival")
            let provenance: String = try #require(row["arrival_provenance"])
            #expect(provenance.contains("\"client\":\"claude-code\"") && provenance.contains("\"kind\":\"catchup\""),
                    "\(provenance)")
        }
    }

    // MARK: - What is not in the Trash

    /// Past the window, Delete Now'd, an id naming nothing — and THE daily
    /// Journal, deleted by her (the deleted-Journal mark) or retired wearing
    /// the marker: each is `notRestorable`, nothing decided or written.
    @Test func anythingNotATrashRowIsNotRestorableAndWritesNothing() throws {
        try F.withUndo { ops, stack, db in
            let old = try ops.createReading(name: "Old", kind: .book)
            try db.write { db in
                var reading = try #require(try Reading.fetchOne(db, key: old.id))
                try ops.tombstoneReadingRow(db, &reading, now: F.day(0), deletedAt: F.day(-31))
            }
            let purged = try ops.createReading(name: "Delete Now'd", kind: .book)
            try ops.deleteReading(purged.id)
            _ = try ops.requestPurge([SyncPurgeTarget(table: "reading", rowID: purged.id)])
            let journal = try ops.createReading(name: "Journal", kind: .book)
            try ops.setDailyJournalBook(journal.id)
            try ops.deleteReading(journal.id)
            #expect(try db.read { try Reading.fetchOne($0, key: journal.id)?.profile } == Queries.dailyJournalDeletedProfile)
            let retired = try ops.createReading(name: "Retired", kind: .book)
            try ops.deleteReading(retired.id)
            try db.write { try $0.execute(sql: "UPDATE reading SET profile = 'daily' WHERE id = ?", arguments: [retired.id]) }
            let ran = LockIsolated(0)
            let before = try F.everything(db)
            let depth = stack.depth
            for id in [old.id, purged.id, journal.id, retired.id, "nothing"] {
                #expect(throws: Operations.MCPRestoreRefusal.notRestorable, "\(id)") {
                    try ops.restoreBookForClient(id, undoLabel: label, guardedBy: { _ in ran.withValue { $0 += 1 } })
                }
            }
            #expect(ran.value == 0, "nothing was decided")
            #expect(try F.everything(db) == before && stack.depth == depth)
        }
    }

    @Test func theStandingIsAskedFirstWhateverTheID() throws {
        try F.withUndo { ops, _, db in
            let book = try ops.createReading(name: "Gone", kind: .book)
            try ops.deleteReading(book.id)
            for id in [book.id, "nothing"] {
                #expect(throws: StandingRefused.self) {
                    try ops.restoreBookForClient(id, undoLabel: label, standing: { _ in throw StandingRefused() })
                }
            }
        }
    }

    /// A LIVE book (A-1168-16): decided first, then `notInTrash` — so only a
    /// client the guard allows hears that it is not in the Trash.
    @Test func aLiveBookIsDecidedThenSaidNotInTheTrash() throws {
        try F.withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Here", kind: .book)
            let before = try F.everything(db)
            let depth = stack.depth
            #expect(throws: GuardRefused.self) {
                try ops.restoreBookForClient(book.id, undoLabel: label, guardedBy: { _ in throw GuardRefused() })
            }
            #expect(throws: Operations.MCPRestoreRefusal.notInTrash) {
                try ops.restoreBookForClient(book.id, undoLabel: label, guardedBy: { _ in })
            }
            #expect(try F.everything(db) == before && stack.depth == depth)
        }
    }

    // MARK: - The undo pair (A-1168-10)

    /// The inverse sends the book AND the notes it brought back to the Trash
    /// on the original stamp — the chapter, the memberships, a note's saved
    /// version with them — so the Trash shows the book where it stood; the
    /// redo is her Put back again, keyed on that stamp.
    @Test func theUndoSendsTheBookAndItsNotesBackOnTheOriginalStamp() throws {
        try F.withUndo { ops, stack, db in
            let w = try trashedWithNotes(ops, db)
            let profile = try db.read { try Reading.fetchOne($0, key: w.book)?.profile }
            _ = try ops.restoreBookForClient(w.book, undoLabel: label)

            #expect(try stack.undo(with: ops) == label)
            for (table, id) in [("reading", w.book), ("reading_section", w.chapter), ("container", w.first),
                                ("container", w.second), ("container", w.version)] {
                #expect(try F.deletedAt(db, table, id) == w.stamp, "\(table) \(id) on the ORIGINAL stamp")
            }
            #expect(try db.read {
                try String.fetchAll($0, sql: "SELECT deleted_at FROM reading_post WHERE reading_id = ?", arguments: [w.book])
            } == [w.stamp, w.stamp])
            #expect(try db.read { try Reading.fetchOne($0, key: w.book)?.profile } == profile, "no mark written")
            let row = try #require(try db.read { try Queries.trash($0, now: F.day(1), kinds: [.book]) }
                .first { $0.id == w.book })
            #expect(row.deletedAt == w.stamp, "the Trash shows it where it stood")
            #expect(try db.read { try Queries.trashBookNoteCount($0, readingID: w.book) } == 2,
                    "her Put back would return it whole")

            #expect(try stack.redo(with: ops) == label)
            #expect(try F.deletedAt(db, "reading", w.book) == nil && F.deletedAt(db, "container", w.second) == nil)
            #expect(try stack.undo(with: ops) == label)
            #expect(try F.deletedAt(db, "reading", w.book) == w.stamp, "again on the original stamp")
        }
    }

    /// The redo revives the act's own catch-up arrival with the book (the
    /// inverse sent it down on the stamp) and rings no second row for it.
    @Test func theRedoBringsBackTheActsArrivalAndRingsNoSecond() throws {
        try F.withUndo { ops, stack, db in
            let work = try ops.createTag(name: "work")
            let book = try ops.createReading(name: "Living", kind: .book, querySpec: try RuleGrammar.encode(.tag(work.id)))
            try ops.deleteReading(book.id)
            let gap = try ops.createPost(title: "gap")
            _ = try ops.applyTag(work.id, toPost: gap.id)
            _ = try ops.restoreBookForClient(book.id, undoLabel: label)
            func rows() throws -> [Row] {
                try db.read { try Row.fetchAll($0, sql: "SELECT id, status, deleted_at FROM reading_post WHERE reading_id = ?",
                                               arguments: [book.id]) }
            }
            let rung = try rows()
            #expect(rung.count == 1 && rung.first?["status"] == "arrival")
            _ = try stack.undo(with: ops)
            _ = try stack.redo(with: ops)
            let again = try rows()
            #expect(again.count == 1 && again.first?["id"] as String? == rung.first?["id"] as String?
                    && again.first?["deleted_at"] as String? == nil, "the same row, revived")
        }
    }

    /// GUARD (one rule, `Queries.notesDeletedWithBook`): the undo sends back
    /// EXACTLY the notes her Put back body revived — two deleted with the
    /// book; not one put back alone before (live already), one deleted on its
    /// own before the book (its own stamp), or one outside the book — and her
    /// receipt counts that same set.
    @Test func theUndoSendsBackExactlyTheNotesHerBodyRevived() throws {
        try F.withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Letters", kind: .book)
            var notes: [String] = []
            for title in ["with one", "with two", "alone", "before"] {
                let note = try ops.createPost(title: title)
                _ = try ops.newBlock(in: note.id, text: "\(title) words.", registeringUndo: false)
                _ = try ops.addPostToReading(note.id, to: book.id)
                notes.append(note.id)
            }
            let outside = try ops.createPost(title: "outside")
            try ops.deleteContainer(notes[3])
            _ = try ops.deleteReadingWithNotes(book.id)
            try ops.restoreContainer(notes[2])
            let stamp = try #require(try F.deletedAt(db, "reading", book.id))
            func live() throws -> Set<String> {
                try db.read {
                    Set(try String.fetchAll($0, sql: "SELECT id FROM container WHERE kind = 'post' AND deleted_at IS NULL"))
                }
            }

            let before = try live()
            let landed = try ops.restoreBookForClient(book.id, undoLabel: label)
            let restored = try live()
            let revived = restored.subtracting(before)
            #expect(revived == [notes[0], notes[1]], "her body revived the two deleted with the book")
            #expect(landed.notesBack == revived.count, "her receipt counts that set")

            #expect(try stack.undo(with: ops) == label)
            let reDeleted = restored.subtracting(try live())
            #expect(reDeleted == revived, "the undo re-deleted exactly what her body revived")
            for id in reDeleted { #expect(try F.deletedAt(db, "container", id) == stamp, "on the original stamp") }
            #expect(try live().isSuperset(of: [notes[2], outside.id]), "the rest untouched")
            #expect(try F.deletedAt(db, "container", notes[3]) != stamp, "the one deleted before keeps its own stamp")
        }
    }

    /// An undo must never end a book's recovery: past the window the inverse
    /// writes its own clock — the book and its notes together — and the redo
    /// keys on it.
    @Test func pastTheWindowTheUndoWritesItsOwnClock() throws {
        try F.withUndo { ops, stack, db in
            let w = try trashedWithNotes(ops, db)
            _ = try ops.restoreBookForClient(w.book, undoLabel: label)
            let later = F.day(45)
            #expect(try F.at(later) { try stack.undo(with: ops) } == label)
            #expect(try F.deletedAt(db, "reading", w.book) == F.spelled(later), "its own clock")
            #expect(try F.deletedAt(db, "container", w.first) == F.spelled(later), "its notes with it")
            #expect(try db.read { try Queries.isTrashRow($0, book: w.book, now: later) }, "still in the Trash")
            #expect(try F.at(later) { try stack.redo(with: ops) } == label, "the redo keys on the stamp the inverse wrote")
            #expect(try F.deletedAt(db, "reading", w.book) == nil && F.deletedAt(db, "container", w.first) == nil)
            #expect(try F.at(F.day(29)) { try stack.undo(with: ops) } == label)
            #expect(try F.deletedAt(db, "reading", w.book) == w.stamp, "inside the window the original stands")
        }
    }

    /// Compare-and-set (VX-276): a book she deleted herself since is hers —
    /// the undo is quiet, the notes it brought back untouched, and its entry
    /// retires.
    @Test func theUndoIsQuietWhenSheDeletedTheBookSince() throws {
        try F.withUndo { ops, stack, db in
            let w = try trashedWithNotes(ops, db)
            let depth = stack.depth
            _ = try ops.restoreBookForClient(w.book, undoLabel: label)
            try ops.deleteReading(w.book)
            let hers = try F.deletedAt(db, "reading", w.book)
            #expect(try stack.undoReporting(with: ops)?.changed == false, "quiet")
            #expect(try F.deletedAt(db, "reading", w.book) == hers, "her delete's stamp stands")
            #expect(try F.deletedAt(db, "container", w.first) == nil, "the notes are untouched")
            #expect(stack.depth == depth && stack.redoDepth == 0, "the entry retired")
        }
    }

    /// A note the act brought back and she deleted herself since keeps her
    /// stamp when the undo sends the rest back; once she puts the book back
    /// herself, the redo is quiet.
    @Test func aReturnedNoteSheDeletedSinceStaysHersAndTheRedoYieldsToHerPutBack() throws {
        try F.withUndo { ops, stack, db in
            let w = try trashedWithNotes(ops, db)
            _ = try ops.restoreBookForClient(w.book, undoLabel: label)
            try ops.deleteContainer(w.second)
            let herNote = try F.deletedAt(db, "container", w.second)
            #expect(try stack.undo(with: ops) == label)
            #expect(try F.deletedAt(db, "container", w.second) == herNote, "a returned note she deleted stays hers")
            #expect(try F.deletedAt(db, "container", w.first) == w.stamp)
            try ops.restoreReading(w.book)
            #expect(try stack.redoReporting(with: ops)?.changed == false, "the redo is quiet")
            #expect(try F.deletedAt(db, "reading", w.book) == nil, "her Put back stands")
        }
    }

    /// **RED ON OLD.** A note the act brought back that she then deleted and
    /// Delete Now'd is physically GONE once the purge runs: the undo skips it,
    /// sends the book and the other note back on the original stamp, and the
    /// entry leaves the undo stack. (Old: the inverse read the missing row as
    /// live, her note delete body threw `containerNotFound`, and the throwing
    /// entry stayed on top, so every later ⌥⌘Z threw.)
    @Test func aReturnedNoteSincePurgedIsSkippedAndTheUndoLands() async throws {
        try await withOperationsAsync { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try trashedWithNotes(ops, db)
            _ = try ops.restoreBookForClient(w.book, undoLabel: label)
            try ops.deleteContainer(w.second)
            _ = try ops.requestPurge([SyncPurgeTarget(table: "container", rowID: w.second)])
            _ = try await LocalPurge(database: db).sweep()
            #expect(try await db.read { try Container.fetchOne($0, key: w.second) } == nil,
                    "non-vacuity: the purge removed the note's row")
            let depth = stack.depth

            #expect(try stack.undo(with: ops) == label, "RED ON OLD: the undo lands")
            for (table, id) in [("reading", w.book), ("reading_section", w.chapter), ("container", w.first),
                                ("container", w.version)] {
                #expect(try F.deletedAt(db, table, id) == w.stamp, "\(table) \(id) on the ORIGINAL stamp")
            }
            #expect(try await db.read {
                try String.fetchAll($0, sql: "SELECT deleted_at FROM reading_post WHERE reading_id = ?", arguments: [w.book])
            } == [w.stamp], "the purged note's membership went with it")
            #expect(stack.depth == depth - 1 && stack.redoDepth == 1, "RED ON OLD: the entry left the undo stack")
        }
    }

    /// A book that became THE daily Journal since is never sent to the Trash
    /// by the undo — the wire's delete fence, `redeleteBook`'s own — and the
    /// entry stays for after she moves the Journal.
    @Test func aBookThatBecameTheDailyJournalSinceRefusesTheUndoAndKeepsTheEntry() throws {
        try F.withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Days", kind: .book)
            try ops.deleteReading(book.id)
            _ = try ops.restoreBookForClient(book.id, undoLabel: label)
            try ops.setDailyJournalBook(book.id)
            let depth = stack.depth
            #expect(throws: OperationError.dailyJournalCannotBeDeleted(id: book.id)) { try stack.undo(with: ops) }
            #expect(stack.depth == depth, "the entry stays")
            #expect(try db.read { try Reading.fetchOne($0, key: book.id) }.map { [$0.deletedAt == nil, $0.profile == "daily"] }
                    == [true, true])
        }
    }
}

@Suite("VX-1168 — bring back a deleted chapter on the wire: the act")
struct MCPRestoreChapterActsTests {
    private typealias F = RestoreFixture
    private var label: String { Operations.MCPWriteAct.chapterRestore.undoLabel(client: F.client) }

    /// A book with a chapter holding a note, the chapter deleted.
    private func deletedChapter(_ ops: Operations, _ db: AppDatabase) throws -> (
        book: String, chapter: String, note: String, stamp: String
    ) {
        let book = try ops.createReading(name: "Letters", kind: .book)
        let chapter = try ops.createSection(in: book.id, name: "Part one")
        let note = try ops.createPost(title: "first")
        _ = try ops.addPostToReading(note.id, to: book.id)
        try ops.assignPostToSection(note.id, in: book.id, section: chapter.id)
        try ops.deleteSection(chapter.id)
        return (book.id, chapter.id, note.id, try #require(try F.deletedAt(db, "reading_section", chapter.id)))
    }

    private func filing(_ db: AppDatabase, _ noteID: String) throws -> String? {
        try db.read {
            try String.fetchOne($0, sql: "SELECT section_id FROM reading_post WHERE post_id = ? AND deleted_at IS NULL",
                                arguments: [noteID])
        }
    }

    @Test func aDeletedChapterComesBackWithItsNotesFiledUnderIt() throws {
        try F.withUndo { ops, stack, db in
            let w = try deletedChapter(ops, db)
            let depth = stack.depth
            #expect(try ops.restoreChapterForClient(w.chapter, undoLabel: label) == w.book, "its book")
            #expect(try F.deletedAt(db, "reading_section", w.chapter) == nil)
            #expect(try filing(db, w.note) == w.chapter, "the pointer reattached")
            #expect(stack.depth == depth + 1 && stack.topLabel == "claude-code's chapter restore", "ONE client-named entry")
        }
    }

    /// Chapters are never Trash rows: any deleted chapter of a live book comes
    /// back, however long ago, not only the newest.
    @Test func anyDeletedChapterComesBackWithNoWindow() throws {
        try F.withUndo { ops, _, db in
            let w = try deletedChapter(ops, db)
            let newer = try ops.createSection(in: w.book, name: "Part two")
            try ops.deleteSection(newer.id)
            try db.write { db in
                try db.execute(sql: "UPDATE reading_section SET deleted_at = ? WHERE id = ?",
                               arguments: [F.spelled(F.day(-400)), w.chapter])
            }
            _ = try ops.restoreChapterForClient(w.chapter, undoLabel: label)
            #expect(try F.deletedAt(db, "reading_section", w.chapter) == nil)
            #expect(try F.deletedAt(db, "reading_section", newer.id) != nil, "the newer one stays deleted")
        }
    }

    /// The guard runs FIRST (its book is live): a refusal there speaks before
    /// her body, a live chapter included, and writes nothing.
    @Test func theGuardRunsFirstAndARefusalWritesNothing() throws {
        try F.withUndo { ops, stack, db in
            let w = try deletedChapter(ops, db)
            let live = try ops.createSection(in: w.book, name: "Standing")
            let before = try F.everything(db)
            let depth = stack.depth
            for id in [w.chapter, live.id] {
                #expect(throws: GuardRefused.self) {
                    try ops.restoreChapterForClient(id, undoLabel: label, guardedBy: { _ in throw GuardRefused() })
                }
            }
            #expect(try F.everything(db) == before && stack.depth == depth)
        }
    }

    /// Past the guard, her op's own refusals: a live chapter, a finished book,
    /// a chapter that died with its book (put the book back first).
    @Test func herOpsRefusalsSpeakPastTheGuard() throws {
        try F.withUndo { ops, stack, db in
            let w = try deletedChapter(ops, db)
            let live = try ops.createSection(in: w.book, name: "Standing")
            #expect(throws: OperationError.sectionNotDeleted(id: live.id)) {
                try ops.restoreChapterForClient(live.id, undoLabel: label)
            }
            try ops.lockReading(w.book)
            #expect(throws: OperationError.lockedReading(id: w.book)) {
                try ops.restoreChapterForClient(w.chapter, undoLabel: label)
            }
            try ops.unlockReading(w.book)
            let other = try ops.createReading(name: "Gone", kind: .book)
            let withIt = try ops.createSection(in: other.id, name: "With it")
            try ops.deleteReading(other.id)
            #expect(throws: OperationError.readingNotFound(id: other.id)) {
                try ops.restoreChapterForClient(withIt.id, undoLabel: label)
            }
            #expect(stack.depth == 0)
        }
    }

    @Test func theUndoDeletesItAgainOnItsOriginalStampAndTheRedoKeysOnIt() throws {
        try F.withUndo { ops, stack, db in
            let w = try deletedChapter(ops, db)
            _ = try ops.restoreChapterForClient(w.chapter, undoLabel: label)
            #expect(try F.at(F.day(400)) { try stack.undo(with: ops) } == label)
            #expect(try F.deletedAt(db, "reading_section", w.chapter) == w.stamp,
                    "the ORIGINAL stamp — a chapter has no window to fall out of")
            #expect(try filing(db, w.note) == w.chapter, "the note keeps its pointer, unfiled while it is gone")
            #expect(try stack.redo(with: ops) == label)
            #expect(try F.deletedAt(db, "reading_section", w.chapter) == nil)
            #expect(try stack.undo(with: ops) == label)
            #expect(try F.deletedAt(db, "reading_section", w.chapter) == w.stamp)
        }
    }

    /// A finished book refuses the undo and KEEPS the entry; reopened, the
    /// same press lands.
    @Test func aFinishedBooksChapterKeepsItsEntry() throws {
        try F.withUndo { ops, stack, db in
            let w = try deletedChapter(ops, db)
            _ = try ops.restoreChapterForClient(w.chapter, undoLabel: label)
            try ops.lockReading(w.book)
            let depth = stack.depth
            #expect(throws: OperationError.lockedReading(id: w.book)) { try stack.undo(with: ops) }
            #expect(try stack.depth == depth && F.deletedAt(db, "reading_section", w.chapter) == nil,
                    "kept, nothing written")
            try ops.unlockReading(w.book)
            #expect(try stack.undo(with: ops) == label)
            #expect(try F.deletedAt(db, "reading_section", w.chapter) == w.stamp)
        }
    }

    /// Compare-and-set both ways: a chapter she deleted herself since keeps
    /// her stamp (the undo quiet, the entry retired); one she brought back
    /// herself since makes the redo quiet.
    @Test func eachHalfIsQuietWhenSheMovedTheChapterSince() throws {
        try F.withUndo { ops, stack, db in
            let w = try deletedChapter(ops, db)
            let depth = stack.depth
            _ = try ops.restoreChapterForClient(w.chapter, undoLabel: label)
            try db.write { db in _ = try ops.deleteSectionRow(db, w.chapter, deletedAt: F.day(3)) }
            #expect(try stack.undoReporting(with: ops)?.changed == false, "quiet")
            #expect(try F.deletedAt(db, "reading_section", w.chapter) == F.spelled(F.day(3)), "her stamp stands")
            #expect(stack.depth == depth && stack.redoDepth == 0, "the entry retired")

            _ = try ops.restoreChapterForClient(w.chapter, undoLabel: label)
            #expect(try stack.undo(with: ops) == label)
            try ops.restoreSection(w.chapter)
            #expect(try stack.redoReporting(with: ops)?.changed == false, "the redo is quiet")
            #expect(try F.deletedAt(db, "reading_section", w.chapter) == nil, "her restore stands")
        }
    }
}
