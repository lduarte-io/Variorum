import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// HER DIVERGE FOR THIS BOOK on the wire — the act (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-9): `divergePostForReadingForClient`, her door's body behind the
// caller's guard, one transaction, ONE entry under the client's label whose
// halves are her door's. Exact state transitions: the copy in the original's
// exact slot, chapter and pin; the original out of this book alone; her undo
// and redo under the client's label; the guard first, and a refusal anywhere
// rolling the whole transaction back. Who may act is the server's per-call
// rule (`MCPDivergeServerTests`). Her own suite runs unmodified as the
// extracted body's parity proof (`DivergeForBookTests`).

private struct GuardRefused: Error, Equatable {}

@Suite("VX-1168 — diverge a note for one book on the wire: the act")
struct MCPDivergeActsTests {
    private let client = "claude-code"

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    private var label: String { Operations.MCPWriteAct.diverge.undoLabel(client: client) }

    /// The pair's live row of either status (the row the op swaps).
    private func membership(_ db: AppDatabase, book: String, post: String) throws -> ReadingPost? {
        try db.read { db in
            try ReadingPost
                .filter(Column("reading_id") == book && Column("post_id") == post && Column("deleted_at") == nil)
                .fetchOne(db)
        }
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
            try ["container", "container_block", "block", "variant", "edge", "block_comment", "reading_post",
                 "setting", "sync_outbox"].flatMap { table in
                try Row.fetchAll(db, sql: "SELECT * FROM \(table) ORDER BY rowid").map { "\(table): \($0)" }
            }
        }
    }

    /// A book with a chapter; a member with a fan, a comment and a block
    /// name, filed in the chapter and pinned; another member before it; and a
    /// second book also holding the member, so the original provably lives on.
    private func world(_ ops: Operations) throws -> (book: String, post: String, section: String, other: String) {
        let book = try ops.createReading(name: "Orbit", kind: .book)
        let section = try ops.createSection(in: book.id, name: "One")
        let first = try ops.createPost(title: "first")
        _ = try ops.newBlock(in: first.id, text: "Opening block.", registeringUndo: false)
        let post = try ops.createPost(title: "shared")
        let block = try ops.newBlock(in: post.id, text: "Alpha beta.", registeringUndo: false)
        _ = try ops.branchVariant(block.block.id, from: block.variant.id)
        _ = try ops.addBlockComment(to: block.block.id, text: "a working note")
        try ops.setBlockName(block.block.id, name: "the opening")
        _ = try ops.addPostToReading(first.id, to: book.id)
        _ = try ops.addPostToReading(post.id, to: book.id)
        try ops.assignPostToSection(post.id, in: book.id, section: section.id)
        try ops.setMembershipPinned(post.id, in: book.id, pinned: true)
        let other = try ops.createReading(name: "Field Notes", kind: .book)
        _ = try ops.addPostToReading(post.id, to: other.id)
        return (book.id, post.id, section.id, other.id)
    }

    // MARK: - The act

    @Test func theCopyTakesTheExactSlotChapterAndPinAndTheOriginalLeavesThisBookAlone() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let before = try #require(try membership(db, book: w.book, post: w.post))
            #expect(before.pinnedAt != nil && before.sectionId == w.section, "the fixture pinned and filed it")

            let landed = try ops.divergePostForReadingForClient(w.post, in: w.book, undoLabel: label)

            let copyID = landed.diverge.copy.post.id
            let copyRow = try #require(try membership(db, book: w.book, post: copyID))
            #expect(copyRow.id == landed.diverge.copyMembershipID)
            #expect(copyRow.position == before.position, "the same slot, not the end")
            #expect(copyRow.sectionId == w.section && landed.sectionID == w.section, "the same chapter, answered")
            #expect(copyRow.pinnedAt == before.pinnedAt, "the same pin")
            #expect(copyRow.status == .member)
            #expect(try membership(db, book: w.book, post: w.post) == nil, "the original left THIS book")
            #expect(landed.diverge.originalMembershipID == before.id)
            #expect(try membership(db, book: w.other, post: w.post) != nil, "and only this one")
            #expect(try isLive(db, w.post), "a membership swap, never a delete")
            // Her copy: the whole fan, its comment and its block name ride.
            #expect(landed.diverge.copy.blocks.count == 1)
            #expect(landed.diverge.copy.blocks.first?.takes.count == 2, "the whole fan rides")
            let (comments, names) = try db.read { db in
                (try String.fetchAll(
                    db,
                    sql: """
                        SELECT bc.text FROM block_comment bc
                        JOIN container_block cb ON cb.block_id = bc.block_id AND cb.deleted_at IS NULL
                        WHERE cb.container_id = ? AND bc.deleted_at IS NULL
                        """,
                    arguments: [copyID]),
                 try String.fetchAll(
                    db,
                    sql: """
                        SELECT b.name FROM block b
                        JOIN container_block cb ON cb.block_id = b.id AND cb.deleted_at IS NULL
                        WHERE cb.container_id = ? AND b.name IS NOT NULL
                        """,
                    arguments: [copyID]))
            }
            #expect(comments == ["a working note"] && names == ["the opening"])
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's diverge for a book", "ONE client-named entry")
        }
    }

    @Test func herUndoAndRedoRunUnderTheClientsLabel() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let before = try #require(try membership(db, book: w.book, post: w.post))
            let landed = try ops.divergePostForReadingForClient(w.post, in: w.book, undoLabel: label)
            let copyID = landed.diverge.copy.post.id

            #expect(try stack.undo(with: ops) == label)
            let restored = try #require(try membership(db, book: w.book, post: w.post))
            #expect(restored.id == before.id, "the SAME row, out of its tombstone")
            #expect(restored.position == before.position && restored.sectionId == before.sectionId
                    && restored.pinnedAt == before.pinnedAt, "its slot, chapter and pin with it")
            #expect(try membership(db, book: w.book, post: copyID) == nil)
            #expect(try !isLive(db, copyID), "the copy is gone too — a whole undo")

            #expect(try stack.redo(with: ops) == label)
            #expect(try membership(db, book: w.book, post: w.post) == nil)
            let back = try #require(try membership(db, book: w.book, post: copyID))
            #expect(back.id == landed.diverge.copyMembershipID, "exact-row: the SAME membership row")
            #expect(back.position == before.position && back.sectionId == before.sectionId)
            #expect(try isLive(db, copyID))
            let rendered = try db.read { try Queries.renderPost($0, containerID: copyID) }
            #expect(rendered.first?.text == "Alpha beta.", "the copy came back with its words")
        }
    }

    /// Her door registers her own label still — the one body, two labels.
    @Test func herDoorKeepsItsOwnLabel() throws {
        try withUndo { ops, stack, _ in
            let w = try world(ops)
            _ = try ops.divergePostForReading(w.post, in: w.book)
            #expect(stack.depth == 1 && stack.topLabel == "Diverge for This Book")
        }
    }

    @Test func aMembershipInNoChapterOrADanglingOneAnswersNoSection() throws {
        try withUndo { ops, _, db in
            let book = try ops.createReading(name: "Loose", kind: .book)
            let plain = try ops.createPost(title: "plain")
            _ = try ops.newBlock(in: plain.id, text: "Plain words.", registeringUndo: false)
            _ = try ops.addPostToReading(plain.id, to: book.id)
            let filed = try ops.createPost(title: "filed")
            _ = try ops.newBlock(in: filed.id, text: "Filed words.", registeringUndo: false)
            _ = try ops.addPostToReading(filed.id, to: book.id)
            let chapter = try ops.createSection(in: book.id, name: "Gone soon")
            try ops.assignPostToSection(filed.id, in: book.id, section: chapter.id)
            try ops.deleteSection(chapter.id)

            #expect(try ops.divergePostForReadingForClient(plain.id, in: book.id, undoLabel: label).sectionID == nil)
            let dangling = try ops.divergePostForReadingForClient(filed.id, in: book.id, undoLabel: label)
            #expect(dangling.sectionID == nil, "a dangling chapter reads as unsectioned")
            let row = try #require(try membership(db, book: book.id, post: dangling.diverge.copy.post.id))
            #expect(row.sectionId == chapter.id, "her body carries the pointer verbatim")
        }
    }

    @Test func herRefusalsComeThroughAsHerOpsOwnAndWriteNothing() throws {
        try withUndo { ops, stack, db in
            let tag = try ops.createTag(name: "letters")
            let gathering = try ops.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let living = try ops.createReading(
                name: "Letters", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag.id)), intakeSeating: .arrivals)
            let waiting = try ops.createPost(title: "waiting")
            _ = try ops.newBlock(in: waiting.id, text: "Waiting words.", registeringUndo: false)
            _ = try ops.applyTag(tag.id, toPost: waiting.id)
            #expect(try membership(db, book: living.id, post: waiting.id)?.status == .arrival, "the fixture bells it")
            let loose = try ops.createPost(title: "loose")
            _ = try ops.newBlock(in: loose.id, text: "Loose words.", registeringUndo: false)
            let finished = try ops.createReading(name: "Done", kind: .book)
            let finishedMember = try ops.createPost(title: "finished member")
            _ = try ops.newBlock(in: finishedMember.id, text: "Done words.", registeringUndo: false)
            _ = try ops.addPostToReading(finishedMember.id, to: finished.id)
            try ops.lockReading(finished.id)
            let sealed = try ops.createReading(name: "Kept", kind: .book)
            let sealedMember = try ops.createPost(title: "sealed member")
            _ = try ops.newBlock(in: sealedMember.id, text: "Kept words.", registeringUndo: false)
            _ = try ops.addPostToReading(sealedMember.id, to: sealed.id)
            _ = try ops.sealReading(sealed.id)
            let before = try everything(db)

            #expect(throws: OperationError.wrongReadingKind(id: gathering.id, expected: .book)) {
                try ops.divergePostForReadingForClient(waiting.id, in: gathering.id, undoLabel: label)
            }
            #expect(throws: OperationError.postNotInReading(postID: waiting.id, readingID: living.id),
                    "an arrival is not a member") {
                try ops.divergePostForReadingForClient(waiting.id, in: living.id, undoLabel: label)
            }
            #expect(throws: OperationError.postNotInReading(postID: loose.id, readingID: living.id)) {
                try ops.divergePostForReadingForClient(loose.id, in: living.id, undoLabel: label)
            }
            #expect(throws: OperationError.lockedReading(id: finished.id)) {
                try ops.divergePostForReadingForClient(finishedMember.id, in: finished.id, undoLabel: label)
            }
            #expect(throws: OperationError.lockedReading(id: sealed.id)) {
                try ops.divergePostForReadingForClient(sealedMember.id, in: sealed.id, undoLabel: label)
            }
            #expect(try everything(db) == before && stack.depth == 0)
        }
    }

    // MARK: - The guard

    /// The guard speaks first — before her body's own refusals — and a
    /// refusal anywhere in the transaction rolls back every row the act and
    /// its guard wrote (a guard's write stands in for a once grant's spend).
    @Test func theGuardRunsFirstAndARefusalRollsEverythingBack() throws {
        try withUndo { ops, stack, db in
            let w = try world(ops)
            let tag = try ops.createTag(name: "board")
            let gathering = try ops.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let finished = try ops.createReading(name: "Done", kind: .book)
            _ = try ops.addPostToReading(w.post, to: finished.id)
            try ops.lockReading(finished.id)
            let before = try everything(db)

            let refuse: Operations.WriteGuard = { _ in throw GuardRefused() }
            #expect(throws: GuardRefused()) {
                try ops.divergePostForReadingForClient(w.post, in: w.book, undoLabel: label, guardedBy: refuse)
            }
            #expect(throws: GuardRefused(), "before her own refusal") {
                try ops.divergePostForReadingForClient(w.post, in: gathering.id, undoLabel: label, guardedBy: refuse)
            }
            // A guard that wrote, then refused: its write goes with the act.
            let writesThenRefuses: Operations.WriteGuard = { db in
                try db.execute(sql: "INSERT INTO setting (key, value) VALUES ('guard-wrote', '1')")
                throw GuardRefused()
            }
            #expect(throws: GuardRefused()) {
                try ops.divergePostForReadingForClient(w.post, in: w.book, undoLabel: label, guardedBy: writesThenRefuses)
            }
            // A guard that wrote and passed, then her body refused: both go.
            let writes: Operations.WriteGuard = { db in
                try db.execute(sql: "INSERT INTO setting (key, value) VALUES ('guard-wrote', '1')")
            }
            #expect(throws: OperationError.lockedReading(id: finished.id)) {
                try ops.divergePostForReadingForClient(w.post, in: finished.id, undoLabel: label, guardedBy: writes)
            }
            #expect(try everything(db) == before, "every row as it was, no outbox row")
            #expect(stack.depth == 0)

            // A guard that passes: the act lands, its guard's write with it.
            let landed = try ops.divergePostForReadingForClient(w.post, in: w.book, undoLabel: label, guardedBy: writes)
            #expect(try membership(db, book: w.book, post: landed.diverge.copy.post.id) != nil)
            let wrote = try db.read { try String.fetchOne($0, sql: "SELECT value FROM setting WHERE key = 'guard-wrote'") }
            #expect(wrote == "1" && stack.depth == 1)
        }
    }
}
