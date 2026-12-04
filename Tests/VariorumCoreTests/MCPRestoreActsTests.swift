import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THE TRASH'S PUT BACK on the wire — a note, the act
// (`notes/plans/vx-1168-execution-plan.md`, A-1168-10, -14, -15, -16):
// `restoreNoteForClient`, her Put back body (`restoreNoteFamily` and the
// ownership revival pass) run BEFORE the caller's guard inside one
// transaction, so the guard decides the RESTORED rows; any refusal rolls the
// whole act back. ONE entry under the client's label: the inverse sends the
// note back on its ORIGINAL stamp (its own clock once that stamp has left the
// window), the redo is `delete_note`'s inverse keyed on the stamp it wrote.
// Who may act is the server's per-call rule (`MCPRestoreServerTests`).

private struct GuardRefused: Error, Equatable {}
private struct StandingRefused: Error, Equatable {}

@Suite("VX-1168 — put a note back from the Trash on the wire: the act")
struct MCPRestoreActsTests {
    private let client = "claude-code"
    private let start = Date(timeIntervalSince1970: 1_782_864_000)
    private func day(_ n: Double) -> Date { start.addingTimeInterval(n * 86_400) }
    private func spelled(_ date: Date) -> String { DateFormatter.variorumISO8601.string(from: date) }
    private var label: String { Operations.MCPWriteAct.noteRestore.undoLabel(client: client) }

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    /// `body` run while the clock stands at `date` (an undo pressed that much
    /// later).
    private func at<T>(_ date: Date, _ body: () throws -> T) rethrows -> T {
        try withDependencies { $0.date = .constant(date) } operation: { try body() }
    }

    private func deletedAt(_ db: AppDatabase, _ table: String, _ id: String) throws -> String? {
        try db.read { try String.fetchOne($0, sql: "SELECT deleted_at FROM \(table) WHERE id = ?", arguments: [id]) }
    }

    /// Every row a restore, its revival pass or a guard could write — for the
    /// rolled-back pins. `sync_outbox` and the search index included.
    private func everything(_ db: AppDatabase) throws -> [String] {
        try db.read { db in
            try ["container", "container_block", "block", "variant", "edge", "block_tag", "block_comment",
                 "reading_post", "post_tag", "reference", "lens", "lens_choice", "reading", "reading_section",
                 "setting", "purge_intent", "sync_outbox", "search_doc"].flatMap { table in
                try Row.fetchAll(db, sql: "SELECT * FROM \(table) ORDER BY rowid").map { "\(table): \($0)" }
            }
        }
    }

    /// A note in two books, tagged, with two blocks, a comment, a reference
    /// and a saved version — then deleted (the version riding its stamp).
    private func trashed(_ ops: Operations, _ db: AppDatabase) throws -> (
        note: String, alpha: String, beta: String, version: String, block: String, stamp: String
    ) {
        let alpha = try ops.createReading(name: "Alpha", kind: .book)
        let beta = try ops.createReading(name: "Beta", kind: .book)
        let tag = try ops.createTag(name: "kept")
        let note = try ops.createPost(title: "letter")
        let block = try ops.newBlock(in: note.id, text: "Dear reader.", registeringUndo: false)
        _ = try ops.newBlock(in: note.id, text: "Yours.", registeringUndo: false)
        _ = try ops.addBlockComment(to: block.block.id, text: "a working note")
        _ = try ops.addPostToReading(note.id, to: beta.id)
        _ = try ops.addPostToReading(note.id, to: alpha.id)
        _ = try ops.applyTag(tag.id, toPost: note.id)
        let version = try ops.saveNoteVersion(note.id).post
        try ops.deleteContainer(note.id)
        let stamp = try #require(try deletedAt(db, "container", note.id))
        return (note.id, alpha.id, beta.id, version.id, block.block.id, stamp)
    }

    // MARK: - The act

    @Test func herPutBackLandsWholeAndNamesTheBooksItReturnedInto() throws {
        try withUndo { ops, stack, db in
            let w = try trashed(ops, db)
            let depth = stack.depth
            let landed = try ops.restoreNoteForClient(w.note, undoLabel: label)
            #expect(landed.noteID == w.note)
            #expect(landed.bookIDs == [w.alpha, w.beta], "the live books it is a member of, by name")
            #expect(try deletedAt(db, "container", w.note) == nil)
            #expect(try deletedAt(db, "container", w.version) == nil, "its version came back with it")
            #expect(try deletedAt(db, "block", w.block) == nil)
            #expect(try db.read {
                try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM post_tag WHERE post_id = ? AND deleted_at IS NULL",
                                 arguments: [w.note])
            } == 1)
            #expect(stack.depth == depth + 1 && stack.topLabel == "claude-code's put back from the Trash",
                    "ONE client-named entry")
        }
    }

    /// The guard runs AFTER her body, so it decides the restored rows: the note
    /// is live and its memberships are back when the decision reads them.
    @Test func theGuardDecidesTheRestoredRows() throws {
        try withUndo { ops, _, db in
            let w = try trashed(ops, db)
            let seen = LockIsolated<MCPGrantRule.NoteFacts?>(nil)
            _ = try ops.restoreNoteForClient(w.note, undoLabel: label, guardedBy: { db in
                let facts = try Queries.mcpNoteFacts(db, noteID: w.note)
                seen.setValue(facts)
            })
            let facts = try #require(seen.value, "the decision read a live note")
            #expect(facts.bookIDs == Set([w.alpha, w.beta]))
        }
    }

    /// **The rollback pin** (A-1168-10): a guard that refuses after her body —
    /// here after writing a row of its own, as a once grant's spend does —
    /// leaves EVERY row as it was: the note's family, the revival pass's
    /// demotion in another book, the outbox, the search index, the guard's own
    /// write; and no undo entry.
    @Test func aRefusalAfterTheBodyRollsTheWholeActBack() throws {
        try withUndo { ops, stack, db in
            let w = try trashed(ops, db)
            // The revival pass will have work: Alpha turns OWNED while the note
            // lies in the Trash, so her body demotes the later owned-side row.
            _ = try ops.setReadingOwned(w.alpha, owned: true)
            let before = try everything(db)
            let depth = stack.depth
            #expect(throws: GuardRefused.self) {
                try ops.restoreNoteForClient(w.note, undoLabel: label, guardedBy: { db in
                    try db.execute(sql: "INSERT INTO setting (key, value) VALUES ('guard-wrote', '1')")
                    throw GuardRefused()
                })
            }
            #expect(try everything(db) == before, "every row as before")
            #expect(stack.depth == depth, "no entry")
            // The same fixture lands without the refusal — the pass really ran.
            _ = try ops.restoreNoteForClient(w.note, undoLabel: label)
            #expect(try db.read {
                try String.fetchOne($0, sql: "SELECT status FROM reading_post WHERE post_id = ? AND reading_id = ? AND deleted_at IS NULL",
                                    arguments: [w.note, w.alpha])
            } == "arrival", "the owned-side row demoted (the pass the refusal rolled back)")
        }
    }

    // MARK: - What is not in the Trash

    @Test func anythingNotATrashRowIsNotRestorableAndWritesNothing() throws {
        try withUndo { ops, stack, db in
            let old = try ops.createPost(title: "old")
            _ = try ops.newBlock(in: old.id, text: "long gone", registeringUndo: false)
            try db.write { db in try ops.tombstoneNoteFamily(db, id: old.id, now: day(0), deletedAt: day(-31)) }
            let purged = try ops.createPost(title: "delete now'd")
            try ops.deleteContainer(purged.id)
            _ = try ops.requestPurge([SyncPurgeTarget(table: "container", rowID: purged.id)])
            let pool = try ops.createPool(title: "scraps")
            try ops.deleteContainer(pool.id)
            let ran = LockIsolated(0)
            let before = try everything(db)
            let depth = stack.depth
            for id in [old.id, purged.id, pool.id, "nothing"] {
                #expect(throws: Operations.MCPRestoreRefusal.notRestorable, "\(id)") {
                    try ops.restoreNoteForClient(id, undoLabel: label, guardedBy: { _ in ran.withValue { $0 += 1 } })
                }
            }
            #expect(ran.value == 0, "nothing was decided")
            #expect(try everything(db) == before && stack.depth == depth)
        }
    }

    @Test func theStandingIsAskedFirstWhateverTheID() throws {
        try withUndo { ops, _, db in
            let w = try trashed(ops, db)
            for id in [w.note, "nothing"] {
                #expect(throws: StandingRefused.self) {
                    try ops.restoreNoteForClient(id, undoLabel: label, standing: { _ in throw StandingRefused() })
                }
            }
        }
    }

    /// A LIVE note (A-1168-16): decided first, then `notInTrash` — so only a
    /// client the guard allows hears that it is not in the Trash.
    @Test func aLiveNoteIsDecidedThenSaidNotInTheTrash() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "here")
            let before = try everything(db)
            let depth = stack.depth
            #expect(throws: GuardRefused.self) {
                try ops.restoreNoteForClient(note.id, undoLabel: label, guardedBy: { _ in throw GuardRefused() })
            }
            #expect(throws: Operations.MCPRestoreRefusal.notInTrash) {
                try ops.restoreNoteForClient(note.id, undoLabel: label, guardedBy: { _ in })
            }
            #expect(try everything(db) == before && stack.depth == depth)
        }
    }

    // MARK: - The undo pair (A-1168-14)

    @Test func theUndoSendsTheNoteBackOnItsOriginalStampAndTheRedoKeysOnIt() throws {
        try withUndo { ops, stack, db in
            let w = try trashed(ops, db)
            _ = try ops.restoreNoteForClient(w.note, undoLabel: label)

            #expect(try stack.undo(with: ops) == label)
            #expect(try deletedAt(db, "container", w.note) == w.stamp, "the ORIGINAL stamp")
            #expect(try deletedAt(db, "container", w.version) == w.stamp, "its version with it")
            #expect(try deletedAt(db, "block", w.block) == w.stamp, "the cascade copies it")
            #expect(try db.read {
                try String.fetchAll($0, sql: "SELECT deleted_at FROM reading_post WHERE post_id = ?", arguments: [w.note])
            } == [w.stamp, w.stamp])
            let row = try #require(try db.read { try Queries.trash($0, now: day(1), kinds: [.note]) }
                .first { $0.id == w.note })
            #expect(row.deletedAt == w.stamp, "the Trash shows it where it stood")

            #expect(try stack.redo(with: ops) == label)
            #expect(try deletedAt(db, "container", w.note) == nil && deletedAt(db, "container", w.version) == nil)
            #expect(try stack.undo(with: ops) == label)
            #expect(try deletedAt(db, "container", w.note) == w.stamp, "again on the original stamp")
        }
    }

    /// A family the restore could not wholly revive stays together: the
    /// membership in a book that was itself in the Trash keeps the note's
    /// stamp, so once that book is back her own Put back of the note returns
    /// it there. (A fresh stamp on the undo would strand that row.)
    @Test func aRowTheRestoreCouldNotReviveStaysWithItsFamily() throws {
        try withUndo { ops, stack, db in
            let w = try trashed(ops, db)
            try ops.deleteReading(w.alpha)  // after the note: its row there is on the note's stamp
            let landed = try ops.restoreNoteForClient(w.note, undoLabel: label)
            #expect(landed.bookIDs == [w.beta], "Alpha is in the Trash: its row stays dead")
            _ = try stack.undo(with: ops)
            try ops.restoreReading(w.alpha)
            try ops.restoreContainer(w.note)
            #expect(try db.read {
                try String.fetchAll($0, sql: "SELECT reading_id FROM reading_post WHERE post_id = ? AND deleted_at IS NULL ORDER BY reading_id",
                                    arguments: [w.note])
            } == [w.alpha, w.beta].sorted(), "her Put back returns it to Alpha too")
        }
    }

    /// An undo must never end a note's recovery: past the window the inverse
    /// writes its own clock (A-1168-14's fallback), and the redo keys on it.
    @Test func pastTheWindowTheUndoWritesItsOwnClock() throws {
        try withUndo { ops, stack, db in
            let w = try trashed(ops, db)
            _ = try ops.restoreNoteForClient(w.note, undoLabel: label)
            let later = day(45)
            #expect(try at(later) { try stack.undo(with: ops) } == label)
            #expect(try deletedAt(db, "container", w.note) == spelled(later), "its own clock")
            #expect(try deletedAt(db, "container", w.version) == spelled(later))
            #expect(try db.read { try Queries.isTrashRow($0, note: w.note, now: later) }, "still in the Trash")
            #expect(try at(later) { try stack.redo(with: ops) } == label, "the redo keys on the stamp the inverse wrote")
            #expect(try deletedAt(db, "container", w.note) == nil)
            // Inside the window the original stands.
            #expect(try at(day(29)) { try stack.undo(with: ops) } == label)
            #expect(try deletedAt(db, "container", w.note) == w.stamp)
        }
    }

    /// Compare-and-set both ways (VX-276): a note she deleted herself since is
    /// hers — the undo is quiet and its entry retires; a note she put back
    /// herself since makes the redo quiet.
    @Test func eachHalfIsQuietWhenSheMovedTheNoteSince() throws {
        try withUndo { ops, stack, db in
            let w = try trashed(ops, db)
            let depth = stack.depth
            _ = try ops.restoreNoteForClient(w.note, undoLabel: label)
            try ops.deleteContainer(w.note)
            let hers = try deletedAt(db, "container", w.note)
            #expect(try stack.undoReporting(with: ops)?.changed == false, "quiet")
            #expect(try deletedAt(db, "container", w.note) == hers, "her delete's stamp stands")
            #expect(stack.depth == depth && stack.redoDepth == 0, "the entry retired")

            try ops.restoreContainer(w.note)
            try ops.deleteContainer(w.note)
            _ = try ops.restoreNoteForClient(w.note, undoLabel: label)
            #expect(try stack.undo(with: ops) == label)
            try ops.restoreContainer(w.note)
            #expect(try stack.redoReporting(with: ops)?.changed == false, "the redo is quiet")
            #expect(try deletedAt(db, "container", w.note) == nil, "her Put back stands")
        }
    }
}
