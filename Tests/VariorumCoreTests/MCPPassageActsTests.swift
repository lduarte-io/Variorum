import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// VX-1047 / VX-1048 — THE MCP DOOR's PASSAGE ACTS (the run record
// `notes/plans/vx-1166-execution-plan.md`, §3b and BATCH 1): `extract_block`'s
// act (`extractBlock` over her Extract) and `move_span_to_take`'s act
// (`moveSpanToNewTakeForClient` over her "Move into a New Take") — the exact
// rows each leaves, ONE client-named undo entry whose undo and redo land on the
// same rows, the measured-take guard refusing a text that moved, and the
// caller's guard running first inside the act's own transaction. Who may act
// is the server's per-call rule (`MCPPassageActsServerTests`). Features: no
// red-on-old owed (the acts did not exist on the wire).

private struct GuardRefused: Error, Equatable {}

@Suite("VX-1047 / VX-1048 — the passage acts: exact rows, one client-named undo, the measured guard")
struct MCPPassageActsTests {
    private let client = "claude-code"

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    private func label(_ act: Operations.MCPWriteAct) -> String { act.undoLabel(client: client) }

    private func text(_ db: AppDatabase, _ variantID: String) throws -> String? {
        try db.fetchString("SELECT working_text FROM variant WHERE id = ?", [variantID])
    }

    /// The note's live blocks in placement order.
    private func order(_ db: AppDatabase, _ noteID: String) throws -> [String] {
        try db.read { db in
            try String.fetchAll(
                db, sql: """
                    SELECT block_id FROM container_block
                    WHERE container_id = ? AND deleted_at IS NULL ORDER BY position, id
                    """, arguments: [noteID])
        }
    }

    private func rendered(_ db: AppDatabase, _ noteID: String) throws -> String {
        try db.read { try Queries.renderedText($0, containerID: noteID) }
    }

    // MARK: - extract_block

    /// The passage at the take's END becomes the block right AFTER the
    /// source: the source keeps its id and the text before the cut, the new
    /// block one take holding the passage, the lineage edge `extract`; ONE
    /// entry under the client's name, whose undo and redo land on the SAME rows.
    @Test func anExtractOfTheEndMintsTheBlockAfterAndUndoesAndRedoesOnTheSameRows() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "ch 1")
            let seeded = try ops.seedBlock(in: note.id, text: "Keep this. Move this away.")
            let start = "Keep this. ".utf16.count
            let result = try ops.extractBlock(
                seeded.block.id, span: start..<"Keep this. Move this away.".utf16.count,
                shownTakeID: seeded.variant.id, expectedText: "Keep this. Move this away.",
                undoLabel: label(.extract))
            #expect(!result.placedBefore && result.otherTakesUntouched == 0)
            #expect(try text(db, seeded.variant.id) == "Keep this.", "the seam's space is kept on neither side")
            #expect(try text(db, result.takeID) == "Move this away.")
            #expect(try order(db, note.id) == [seeded.block.id, result.blockID], "the new block stands AFTER")
            #expect(try db.fetchString("""
                SELECT origin_op FROM edge
                WHERE source_block_id = ? AND target_block_id = ? AND type = 'derived_from' AND deleted_at IS NULL
                """, [result.blockID, seeded.block.id]) == "extract", "the passage is derived from the source")
            #expect(try db.fetchString("SELECT block_id FROM variant WHERE id = ?", [result.takeID]) == result.blockID)
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's extract")

            #expect(try stack.undo(with: ops) == "claude-code's extract")
            #expect(try text(db, seeded.variant.id) == "Keep this. Move this away.")
            #expect(try db.deletedAt("block", result.blockID) != nil)
            #expect(try order(db, note.id) == [seeded.block.id])
            #expect(try stack.redo(with: ops) == "claude-code's extract")
            #expect(try db.deletedAt("block", result.blockID) == nil, "the SAME block returns")
            #expect(try text(db, result.takeID) == "Move this away.")
            #expect(try text(db, seeded.variant.id) == "Keep this.")
            #expect(try order(db, note.id) == [seeded.block.id, result.blockID])
        }
    }

    /// The passage at the take's START becomes the block right BEFORE the
    /// source, and only the SHOWN take is cut: another take keeps its copy of
    /// the passage (counted). A blank line at the cut stays with the earlier
    /// block, so the page reads byte for byte as it did.
    @Test func anExtractOfTheStartMintsTheBlockBeforeAndCutsOnlyTheShownTake() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "ch 1")
            let seeded = try ops.seedBlock(in: note.id, text: "Para one.\n\nPara two.")
            let other = try ops.branchVariant(seeded.block.id, from: seeded.variant.id)
            try ops.autosave(other.id, text: "Para one, otherwise.\n\nPara two.", charDelta: 11)
            let page = try rendered(db, note.id)

            let result = try ops.extractBlock(
                seeded.block.id, span: 0..<"Para one.".utf16.count, shownTakeID: seeded.variant.id,
                expectedText: "Para one.\n\nPara two.", undoLabel: label(.extract))
            #expect(result.placedBefore && result.otherTakesUntouched == 1)
            #expect(try order(db, note.id) == [result.blockID, seeded.block.id], "the new block stands BEFORE")
            #expect(try text(db, result.takeID) == "Para one.\n", "the blank line stays with the earlier block")
            #expect(try text(db, seeded.variant.id) == "Para two.")
            #expect(try text(db, other.id) == "Para one, otherwise.\n\nPara two.", "the other take keeps its own")
            #expect(try rendered(db, note.id) == page, "the page reads as it did")
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's extract")
        }
    }

    // MARK: - move_span_to_take

    /// The quiet savepoint of the take as it stood, the passage leaving it
    /// exactly as given (nothing trimmed), a new take at the fan's end holding
    /// it — parented on the take it left, unlabelled, never chosen, never the
    /// default; ONE entry under the client's name, its undo and redo on the
    /// SAME rows, the savepoint staying (I5).
    @Test func aPassageMovesIntoANewTakeAfterAQuietSavepointInOneClientNamedEntry() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "ch 1")
            let seeded = try ops.seedBlock(in: note.id, text: "Keep. Move me.")
            let touched = try db.fetchString("SELECT last_touched_at FROM container WHERE id = ?", [note.id])
            let moved = try ops.moveSpanToNewTakeForClient(
                seeded.variant.id, span: "Keep. ".utf16.count..<"Keep. Move me.".utf16.count,
                expectedText: "Keep. Move me.", undoLabel: label(.spanMove))
            #expect(moved.source.id == seeded.variant.id && moved.source.workingText == "Keep. ",
                    "exactly as given — the seam's space is the author's")
            #expect(try text(db, seeded.variant.id) == "Keep. ")
            #expect(moved.take.workingText == "Move me.")
            #expect(try text(db, moved.take.id) == "Move me.")
            #expect(moved.take.blockId == seeded.block.id && moved.take.parentVariantId == seeded.variant.id)
            #expect(moved.take.label == nil && !moved.take.locked)
            #expect(try db.fetchString("SELECT chosen_variant_id FROM container_block WHERE block_id = ?",
                                       [seeded.block.id]) == seeded.variant.id, "never chosen")
            #expect(try db.fetchString("SELECT default_variant_id FROM block WHERE id = ?",
                                       [seeded.block.id]) == seeded.variant.id, "never the default")
            let savepoint = try #require(moved.insuranceSavepoint)
            #expect(savepoint.text == "Keep. Move me." && savepoint.kind == .auto && savepoint.message == nil)
            #expect(try db.fetchString("SELECT last_touched_at FROM container WHERE id = ?", [note.id]) != touched,
                    "the take's edit touches the note")
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's move into a new take")

            #expect(try stack.undo(with: ops) == "claude-code's move into a new take")
            #expect(try text(db, seeded.variant.id) == "Keep. Move me.")
            #expect(try db.deletedAt("variant", moved.take.id) != nil)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM commit_point WHERE variant_id = ?", [seeded.variant.id]) == 1,
                    "the savepoint stays (I5)")
            #expect(try stack.redo(with: ops) == "claude-code's move into a new take")
            #expect(try db.deletedAt("variant", moved.take.id) == nil, "the SAME take returns")
            #expect(try text(db, seeded.variant.id) == "Keep. ")
        }
    }

    /// The savepoint dedupes: when the take's latest commit already holds its
    /// words, none is written — the cover holds either way.
    @Test func theSavepointIsDedupedWhenTheTakesLatestCommitAlreadyHoldsIt() throws {
        try withUndo { ops, _, db in
            let note = try ops.createPost(title: "ch 1")
            let seeded = try ops.seedBlock(in: note.id, text: "Keep. Move me.")
            try ops.commit(seeded.variant.id, message: "hers")
            let moved = try ops.moveSpanToNewTakeForClient(
                seeded.variant.id, span: 0..<"Keep. ".utf16.count, expectedText: "Keep. Move me.",
                undoLabel: label(.spanMove))
            #expect(moved.insuranceSavepoint == nil)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM commit_point WHERE variant_id = ?", [seeded.variant.id]) == 1)
            #expect(moved.source.workingText == "Move me." && moved.take.workingText == "Keep. ")
        }
    }

    // MARK: - THE GUARDS: the caller's first, then the measured take

    /// The caller's guard runs FIRST inside each act's own transaction: a
    /// guard that writes and then refuses rolls the whole act back with it.
    @Test func theCallersGuardRunsInsideEachActsTransactionAndItsThrowRollsTheActBack() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "ch 1")
            let seeded = try ops.seedBlock(in: note.id, text: "Keep. Move me.")
            let refusing: Operations.WriteGuard = { db in
                try db.execute(sql: "UPDATE container SET title = 'moved by the guard' WHERE id = ?", arguments: [note.id])
                throw GuardRefused()
            }
            #expect(throws: GuardRefused()) {
                try ops.extractBlock(
                    seeded.block.id, span: 6..<14, shownTakeID: seeded.variant.id, expectedText: "Keep. Move me.",
                    undoLabel: label(.extract), guardedBy: refusing)
            }
            #expect(throws: GuardRefused()) {
                try ops.moveSpanToNewTakeForClient(
                    seeded.variant.id, span: 6..<14, expectedText: "Keep. Move me.", undoLabel: label(.spanMove),
                    guardedBy: refusing)
            }
            #expect(try db.fetchString("SELECT title FROM container WHERE id = ?", [note.id]) == "ch 1")
            #expect(try text(db, seeded.variant.id) == "Keep. Move me.")
            #expect(try order(db, note.id) == [seeded.block.id])
            #expect(try db.fetchInt("SELECT COUNT(*) FROM variant WHERE block_id = ?", [seeded.block.id]) == 1)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM commit_point") == 0)
            #expect(stack.depth == 0, "a refused act registers nothing")
        }
    }

    /// The span was measured in a text read BEFORE the act's transaction; only
    /// a sync apply can land between (the serial body). Each guardian below
    /// plays it, inside the act's own transaction: the shown take's words
    /// changed, or another take now shown — the act refuses as the
    /// `expectedText` class and rolls back whole, the sync's write included.
    @Test func aTextThatMovedSinceItWasMeasuredRefusesInsteadOfCuttingElsewhere() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "ch 1")
            let seeded = try ops.seedBlock(in: note.id, text: "Keep. Move me.")
            let other = try ops.branchVariant(seeded.block.id, from: seeded.variant.id)
            let rewrites: Operations.WriteGuard = { db in
                try db.execute(sql: "UPDATE variant SET working_text = 'Synced words, longer now.' WHERE id = ?",
                               arguments: [seeded.variant.id])
            }
            #expect(throws: OperationError.bufferChangedSinceGesture(variantID: seeded.variant.id)) {
                try ops.extractBlock(
                    seeded.block.id, span: 6..<14, shownTakeID: seeded.variant.id, expectedText: "Keep. Move me.",
                    undoLabel: label(.extract), guardedBy: rewrites)
            }
            #expect(throws: OperationError.bufferChangedSinceGesture(variantID: seeded.variant.id)) {
                try ops.moveSpanToNewTakeForClient(
                    seeded.variant.id, span: 6..<14, expectedText: "Keep. Move me.", undoLabel: label(.spanMove),
                    guardedBy: rewrites)
            }
            let swaps: Operations.WriteGuard = { db in
                try db.execute(sql: "UPDATE container_block SET chosen_variant_id = ? WHERE block_id = ?",
                               arguments: [other.id, seeded.block.id])
            }
            #expect(throws: OperationError.bufferChangedSinceGesture(variantID: seeded.variant.id)) {
                try ops.extractBlock(
                    seeded.block.id, span: 6..<14, shownTakeID: seeded.variant.id, expectedText: "Keep. Move me.",
                    undoLabel: label(.extract), guardedBy: swaps)
            }
            #expect(try text(db, seeded.variant.id) == "Keep. Move me.", "rolled back whole, the sync's write too")
            #expect(try db.fetchString("SELECT chosen_variant_id FROM container_block WHERE block_id = ?",
                                       [seeded.block.id]) == seeded.variant.id)
            #expect(try order(db, note.id) == [seeded.block.id])
            #expect(stack.depth == 0)

            // The span move's own precondition: a text read stale refuses too.
            #expect(throws: OperationError.bufferChangedSinceGesture(variantID: seeded.variant.id)) {
                try ops.moveSpanToNewTakeForClient(
                    seeded.variant.id, span: 0..<5, expectedText: "What the client read.", undoLabel: label(.spanMove))
            }
            #expect(stack.depth == 0)
        }
    }

    /// The ops' own refusals ride: a sealed note, a locked take, an archived take.
    @Test func theOpsOwnRefusalsRide() throws {
        try withUndo { ops, stack, _ in
            let note = try ops.createPost(title: "ch 1")
            let seeded = try ops.seedBlock(in: note.id, text: "Keep. Move me.")
            let spare = try ops.branchVariant(seeded.block.id, from: seeded.variant.id)
            try ops.lockVariant(seeded.variant.id)
            #expect(throws: OperationError.lockedVariant(id: seeded.variant.id)) {
                try ops.extractBlock(
                    seeded.block.id, span: 6..<14, shownTakeID: seeded.variant.id, expectedText: "Keep. Move me.",
                    undoLabel: label(.extract))
            }
            #expect(throws: OperationError.lockedVariant(id: seeded.variant.id)) {
                try ops.moveSpanToNewTakeForClient(
                    seeded.variant.id, span: 6..<14, expectedText: "Keep. Move me.", undoLabel: label(.spanMove))
            }
            try ops.archiveVariant(spare.id)  // her archive registers its own entry
            let depth = stack.depth
            #expect(throws: OperationError.archivedVariant(id: spare.id)) {
                try ops.moveSpanToNewTakeForClient(
                    spare.id, span: 6..<14, expectedText: "Keep. Move me.", undoLabel: label(.spanMove))
            }
            try ops.unlockVariant(seeded.variant.id)
            try ops.lockPost(note.id)
            #expect(throws: OperationError.lockedPost(id: note.id)) {
                try ops.extractBlock(
                    seeded.block.id, span: 6..<14, shownTakeID: seeded.variant.id, expectedText: "Keep. Move me.",
                    undoLabel: label(.extract))
            }
            #expect(throws: OperationError.lockedPost(id: note.id)) {
                try ops.moveSpanToNewTakeForClient(
                    seeded.variant.id, span: 6..<14, expectedText: "Keep. Move me.", undoLabel: label(.spanMove))
            }
            #expect(stack.depth == depth, "no refused act registered an entry")
        }
    }
}
