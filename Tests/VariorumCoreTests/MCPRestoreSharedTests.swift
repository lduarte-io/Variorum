import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THE TRASH'S PUT BACK on the wire — the shared pieces
// (`notes/plans/vx-1168-execution-plan.md`, A-1168-14 · -15 · -17 · -19 · -20):
// the Trash's own row predicate asked of one id (and the listing still reading
// the same text), the delete bodies' original-stamp parameter, the restores'
// fail-closed road, the restore fence on THE daily Journal, and a deleted
// chapter's book.

private struct Refused: Error, Equatable {}

@Suite("VX-1168 — the Trash's put back: the shared pieces")
struct MCPRestoreSharedTests {
    /// The harness clock's start (`withOperations`): every stamp below sits a
    /// few seconds after it.
    private let start = Date(timeIntervalSince1970: 1_782_864_000)
    private func day(_ n: Double) -> Date { start.addingTimeInterval(n * 86_400) }

    private func stamp(_ db: AppDatabase, _ table: String, _ id: String) throws -> String? {
        try db.read { try String.fetchOne($0, sql: "SELECT deleted_at FROM \(table) WHERE id = ?", arguments: [id]) }
    }

    private func updated(_ db: AppDatabase, _ table: String, _ id: String) throws -> String? {
        try db.read { try String.fetchOne($0, sql: "SELECT updated_at FROM \(table) WHERE id = ?", arguments: [id]) }
    }

    private func spelled(_ date: Date) -> String { DateFormatter.variorumISO8601.string(from: date) }

    // MARK: - The Trash row, by key (A-1168-20)

    /// The note arm's rule, one id at a time: inside the window and fenced by
    /// no intent covering the tombstone. The oracle is the listing itself —
    /// `isTrashRow` answers true exactly where `trash` rows the note.
    @Test func aNoteIsATrashRowExactlyWhereTheListingRowsIt() throws {
        try withOperations { ops, db in
            let note = try ops.createPost(title: "gone")
            _ = try ops.newBlock(in: note.id, text: "words", registeringUndo: false)
            let live = try ops.createPost(title: "here")
            let pool = try ops.createPool(title: "scraps")
            let block = try ops.newBlock(in: live.id, text: "a block", registeringUndo: false)
            try ops.deleteContainer(note.id)
            try ops.deleteContainer(pool.id)
            try ops.deleteBlock(block.block.id)
            func asked(_ id: String, at now: Date) throws -> Bool {
                try db.read { try Queries.isTrashRow($0, note: id, now: now) }
            }
            func listed(_ id: String, at now: Date) throws -> Bool {
                try db.read { try Queries.trash($0, now: now, kinds: [.note]).contains { $0.id == id } }
            }
            for now in [day(0), day(29), day(31)] {
                #expect(try asked(note.id, at: now) == listed(note.id, at: now))
            }
            #expect(try asked(note.id, at: day(29)), "day 29: in the window")
            #expect(try !asked(note.id, at: day(31)), "day 31: past it")
            #expect(try !asked(live.id, at: day(1)), "a live note")
            #expect(try !asked(pool.id, at: day(1)), "a snippet group (the listing's other arm)")
            #expect(try !asked(block.block.id, at: day(1)), "a block's id")
            #expect(try !asked("nothing", at: day(1)), "an id naming nothing")

            // A live intent (Delete Now) fences the row; a completed one fences
            // what it covered; a VOIDED one from before a re-delete never does.
            _ = try ops.requestPurge([SyncPurgeTarget(table: "container", rowID: note.id)])
            #expect(try !asked(note.id, at: day(1)) && !listed(note.id, at: day(1)), "a live intent")
            try ops.restoreContainer(note.id)  // voids the intent
            try ops.deleteContainer(note.id)
            #expect(try asked(note.id, at: day(1)) && listed(note.id, at: day(1)), "a voided intent before a re-delete")
            try db.write { db in
                try db.execute(sql: """
                    INSERT INTO purge_intent (id, table_name, row_id, requested_at, created_at, updated_at, deleted_at)
                    SELECT 'completed', 'container', id, deleted_at, deleted_at, deleted_at, deleted_at
                    FROM container WHERE id = ?
                    """, arguments: [note.id])
            }
            #expect(try !asked(note.id, at: day(1)) && !listed(note.id, at: day(1)), "a completed intent covering it")
        }
    }

    @Test func aSavedVersionIsATrashRowAsTheListingRowsIt() throws {
        try withOperations { ops, db in
            let note = try ops.createPost(title: "with a past")
            _ = try ops.newBlock(in: note.id, text: "words", registeringUndo: false)
            let version = try ops.saveNoteVersion(note.id).post
            try ops.deleteContainer(note.id)  // the version rides the note's stamp
            #expect(try db.read { try Queries.isTrashRow($0, note: version.id, now: day(1)) })
            #expect(try db.read { try Queries.trash($0, now: day(1), kinds: [.note]).contains { $0.id == version.id } })
        }
    }

    @Test func aBookIsATrashRowExactlyWhereTheListingRowsIt() throws {
        try withOperations { ops, db in
            let book = try ops.createReading(name: "Gone", kind: .book)
            let gathering = try ops.createReading(
                name: "Gathered", kind: .gathering, querySpec: try RuleGrammar.encode(.star))
            let live = try ops.createReading(name: "Here", kind: .book)
            try ops.deleteReading(book.id)
            try ops.deleteReading(gathering.id)
            func asked(_ id: String, at now: Date) throws -> Bool {
                try db.read { try Queries.isTrashRow($0, book: id, now: now) }
            }
            #expect(try asked(book.id, at: day(29)) && asked(gathering.id, at: day(29)))
            #expect(try !asked(book.id, at: day(31)), "past the window")
            #expect(try !asked(live.id, at: day(1)) && !asked("nothing", at: day(1)))
            _ = try ops.requestPurge([SyncPurgeTarget(table: "reading", rowID: book.id)])
            #expect(try !asked(book.id, at: day(1)), "a live intent")
            #expect(try db.read { try !Queries.trash($0, now: day(1), kinds: [.book]).contains { $0.id == book.id } })
        }
    }

    /// The listing interpolates the fragments, so the two drivers read ONE
    /// text (the run record shows the listing's SQL byte-identical across the
    /// change).
    @Test func theListingRunsTheSharedPredicates() throws {
        try withOperations { _, db in
            let statements = LockIsolated<[String]>([])
            try db.write { db in
                db.trace(options: .statement) { event in
                    if case .statement(let statement) = event {
                        let sql = statement.sql
                        statements.withValue { $0.append(sql) }
                    }
                }
                _ = try Queries.trash(db, now: day(0))
                db.trace(options: .statement, nil)
            }
            #expect(statements.value.contains { $0.contains("WHERE " + Queries.trashNoteRowSQL()) })
            #expect(statements.value.contains { $0.contains("WHERE " + Queries.trashBookRowSQL()) })
        }
    }

    // MARK: - The original stamp (A-1168-14)

    @Test func theNoteDeleteBodyTakesTheStampItIsGiven() throws {
        try withOperations { ops, db in
            let book = try ops.createReading(name: "Shelf", kind: .book)
            let tag = try ops.createTag(name: "kept")
            let note = try ops.createPost(title: "back again")
            let block = try ops.newBlock(in: note.id, text: "words", registeringUndo: false)
            _ = try ops.addPostToReading(note.id, to: book.id)
            _ = try ops.applyTag(tag.id, toPost: note.id)
            let version = try ops.saveNoteVersion(note.id).post
            let original = day(-3)
            try db.write { db in try ops.tombstoneNoteFamily(db, id: note.id, now: day(0), deletedAt: original) }
            let want = spelled(original)
            #expect(try stamp(db, "container", note.id) == want)
            #expect(try stamp(db, "container", version.id) == want, "the version rides it")
            #expect(try stamp(db, "block", block.block.id) == want, "the cascade copies it")
            #expect(try stamp(db, "variant", block.variant.id) == want)
            #expect(try db.read {
                try String.fetchAll($0, sql: "SELECT deleted_at FROM reading_post WHERE post_id = ?", arguments: [note.id])
            } == [want])
            #expect(try db.read {
                try String.fetchAll($0, sql: "SELECT deleted_at FROM post_tag WHERE post_id = ?", arguments: [note.id])
            } == [want])
            #expect(try updated(db, "container", note.id) == spelled(day(0)), "updated_at is the write's clock")
        }
    }

    @Test func theBookAndChapterDeleteBodiesTakeTheStampTheyAreGiven() throws {
        try withOperations { ops, db in
            let book = try ops.createReading(name: "Kept", kind: .book)
            let chapter = try ops.createSection(in: book.id, name: "One")
            let other = try ops.createSection(in: book.id, name: "Two")
            let note = try ops.createPost(title: "member")
            _ = try ops.addPostToReading(note.id, to: book.id)
            let original = day(-5)
            try db.write { db in _ = try ops.deleteSectionRow(db, other.id, deletedAt: original) }
            #expect(try stamp(db, "reading_section", other.id) == spelled(original))
            try db.write { db in
                var reading = try #require(try Reading.fetchOne(db, key: book.id))
                try ops.tombstoneReadingRow(db, &reading, now: day(0), deletedAt: day(-2))
            }
            #expect(try stamp(db, "reading", book.id) == spelled(day(-2)))
            #expect(try stamp(db, "reading_section", chapter.id) == spelled(day(-2)), "its chapters ride it")
            #expect(try db.read {
                try String.fetchAll($0, sql: "SELECT deleted_at FROM reading_post WHERE reading_id = ?", arguments: [book.id])
            } == [spelled(day(-2))])
            #expect(try updated(db, "reading", book.id) == spelled(day(0)))
        }
    }

    // MARK: - Fail closed before the decision (A-1168-15)

    @Test func theRoadAsksStandingFirstAndFailsClosedUntilTheGuardDecides() throws {
        try withOperations { ops, db in
            let ran = LockIsolated<[String]>([])
            func road(standing: Bool, inTrash: Bool, restore: Error?, guarded: Error?) throws -> Int {
                try db.write { db in
                    try ops.restoreFromTrash(
                        db,
                        standing: { _ in ran.withValue { $0.append("standing") }; if !standing { throw Refused() } },
                        isTrashRow: { _ in ran.withValue { $0.append("trash") }; return inTrash },
                        restore: { _ in
                            ran.withValue { $0.append("restore") }
                            if let restore { throw restore }
                            return 7
                        },
                        guardedBy: { _ in ran.withValue { $0.append("guard") }; if let guarded { throw guarded } })
                }
            }
            #expect(throws: Refused.self) { try road(standing: false, inTrash: false, restore: nil, guarded: nil) }
            #expect(ran.value == ["standing"], "standing first: its words never depend on the id")
            ran.setValue([])
            #expect(throws: Operations.MCPRestoreRefusal.notRestorable) {
                try road(standing: true, inTrash: false, restore: nil, guarded: nil)
            }
            #expect(ran.value == ["standing", "trash"], "not a Trash row: nothing restored, nothing decided")
            ran.setValue([])
            #expect(throws: Operations.MCPRestoreRefusal.notRestorable) {
                try road(standing: true, inTrash: true, restore: OperationError.containerNotFound(id: "x"), guarded: nil)
            }
            #expect(throws: Operations.MCPRestoreRefusal.notRestorable) {
                try road(standing: true, inTrash: true, restore: DatabaseError(resultCode: .SQLITE_CONSTRAINT), guarded: nil)
            }
            ran.setValue([])
            #expect(throws: Refused.self) { try road(standing: true, inTrash: true, restore: nil, guarded: Refused()) }
            #expect(ran.value == ["standing", "trash", "restore", "guard"], "the guard decides the restored rows, its own words")
            let restored = try road(standing: true, inTrash: true, restore: nil, guarded: nil)
            #expect(restored == 7)
        }
    }

    // MARK: - THE daily Journal is never put back on the wire (A-1168-19)

    @Test func theRestoreFenceKeysOnTheDeadRowsJournalMark() throws {
        try withOperations { ops, db in
            func fenced(_ id: String) throws -> Bool {
                do {
                    try db.read { try Operations.refuseRestoringTheDailyJournalOnTheWire($0, readingID: id) }
                    return false
                } catch Operations.MCPRestoreRefusal.notRestorable {
                    return true
                }
            }
            let entry = try ops.createOrOpenJournalEntry(entryDate: "2026-07-01").container
            _ = ops.shelveInDailyJournalBook(entry.id)
            let journal = try #require(try db.read { try Queries.dailyJournalBookID($0) })
            #expect(try !fenced(journal), "a live Journal passes (the act's own checks speak)")
            try ops.deleteReading(journal)  // her delete stamps 'daily_deleted'
            #expect(try fenced(journal), "her deleted Journal")
            let retired = try ops.createReading(name: "Retired", kind: .book)
            try db.write { db in
                try db.execute(
                    sql: "UPDATE reading SET profile = 'daily', deleted_at = ? WHERE id = ?",
                    arguments: [spelled(day(0)), retired.id])
            }
            #expect(try fenced(retired.id), "a dead row still wearing the marker")
            let trait = try ops.createReading(name: "Notebook", kind: .book, profile: Queries.journalTraitProfile)
            try ops.deleteReading(trait.id)
            #expect(try !fenced(trait.id), "the journal trait is no Journal")
            #expect(try !fenced("nothing"))
        }
    }

    // MARK: - A deleted chapter's book (A-1168-17)

    @Test func aDeletedChaptersBookIsReadWhereTheLiveReadSeesNothing() throws {
        try withOperations { ops, db in
            let book = try ops.createReading(name: "Chaptered", kind: .book)
            let chapter = try ops.createSection(in: book.id, name: "Gone")
            try ops.deleteSection(chapter.id)
            #expect(try db.read { try Queries.mcpBookOf(anySection: chapter.id, $0) } == book.id)
            #expect(try db.read { try Queries.mcpBookOf(section: chapter.id, $0) } == nil)
            #expect(try db.read { try Queries.mcpBookOf(anySection: "nothing", $0) } == nil)
        }
    }
}
