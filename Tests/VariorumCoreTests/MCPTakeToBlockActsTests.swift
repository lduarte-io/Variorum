import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THE MCP DOOR's TAKES-INTO-BLOCKS ACTS (`notes/plans/vx-1166-execution-plan.md`
// §3b, `take_to_block`): `takeToBlockForClient` over her Move Take into a Block
// Below and `takesToBlocksForClient` over her Turn All Takes into Blocks — the
// exact rows each leaves (the minted blocks and takes, the lineage edges, the
// archived sources, the comments copied, the take the source block shows after),
// ONE client-named undo entry whose undo and redo land on the same rows, and the
// caller's guard running first inside the act's own transaction. Who may act is
// the server's per-call rule (`MCPTakeToBlockServerTests`). Features: no
// red-on-old owed (the acts did not exist on the wire).

private struct GuardRefused: Error, Equatable {}

/// A note with one three-take block: V1 ("One.", chosen and default), V2
/// ("Two.", labelled "bolder", with a commit), V3 ("Three."); a comment on the
/// block.
private struct Fan {
    let note: Container
    let seeded: Operations.NewBlockResult
    let v2: Variant
    let v3: Variant
    var block: String { seeded.block.id }
    var v1: String { seeded.variant.id }

    init(_ ops: Operations) throws {
        note = try ops.createPost(title: "ch 1")
        seeded = try ops.seedBlock(in: note.id, text: "One.")
        v2 = try ops.branchVariant(seeded.block.id, from: seeded.variant.id)
        try ops.autosave(v2.id, text: "Two.", charDelta: 0)
        try ops.setTakeLabel(v2.id, label: "bolder")
        _ = try ops.commit(v2.id, message: "before")
        v3 = try ops.newBlankVariant(seeded.block.id)
        try ops.autosave(v3.id, text: "Three.", charDelta: 0)
        _ = try ops.addBlockComment(to: seeded.block.id, text: "keep an eye on this")
    }
}

@Suite("VX-1049 — take_to_block's acts: exact rows, one client-named undo, the guard first")
struct MCPTakeToBlockActsTests {
    private let client = "claude-code"

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    private func label(_ act: Operations.MCPWriteAct) -> String { act.undoLabel(client: client) }

    private func order(_ db: AppDatabase, _ noteID: String) throws -> [String] {
        try db.read { db in
            try String.fetchAll(db, sql: """
                SELECT block_id FROM container_block
                WHERE container_id = ? AND deleted_at IS NULL ORDER BY position, id
                """, arguments: [noteID])
        }
    }

    private func page(_ db: AppDatabase, _ noteID: String) throws -> [String?] {
        try db.read { try Queries.renderPost($0, containerID: noteID).map(\.text) }
    }

    private func status(_ db: AppDatabase, _ id: String) throws -> String? {
        try db.fetchString("SELECT status FROM variant WHERE id = ?", [id])
    }

    private func shown(_ db: AppDatabase, _ blockID: String) throws -> String? {
        try db.read { try Queries.shownTake($0, blockID: blockID)?.id }
    }

    private func comments(_ db: AppDatabase, _ blockID: String) throws -> Int {
        try db.fetchInt("SELECT COUNT(*) FROM block_comment WHERE block_id = ? AND deleted_at IS NULL", [blockID]) ?? 0
    }

    // MARK: - One take

    /// A take the block does not show becomes the block right BELOW: its words,
    /// its label (never its lock or commits), the block's comments copied, the
    /// edge to the source; the take ARCHIVED on its block with its commit; the
    /// source still shows what it showed (named); ONE entry under the client's
    /// name, its undo and redo on the SAME rows.
    @Test func aTakeBecomesTheBlockBelowAndUndoesAndRedoesOnTheSameRows() throws {
        try withUndo { ops, stack, db in
            let fan = try Fan(ops)
            try ops.lockVariant(fan.v2.id)
            let depth = stack.depth
            let result = try ops.takeToBlockForClient(fan.v2.id, undoLabel: label(.takeToBlock))

            #expect(try order(db, fan.note.id) == [fan.block, result.block.id], "right below")
            #expect(result.variant.workingText == "Two." && result.variant.label == "bolder" && !result.variant.locked)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM commit_point WHERE variant_id = ?", [result.variant.id]) == 0)
            #expect(result.edge.sourceBlockId == result.block.id && result.edge.targetBlockId == fan.block)
            #expect(result.edge.type == .derivedFrom && result.edge.originOp == "manual")
            #expect(try comments(db, result.block.id) == 1, "the comment is copied onto the new block")
            #expect(try comments(db, fan.block) == 1, "and the source keeps its own")
            #expect(result.archivedVariantID == fan.v2.id)
            #expect(try status(db, fan.v2.id) == "archived")
            #expect(try db.fetchInt("SELECT locked FROM variant WHERE id = ?", [fan.v2.id]) == 1, "the lock stays")
            #expect(try db.fetchInt("SELECT COUNT(*) FROM commit_point WHERE variant_id = ?", [fan.v2.id]) == 1)
            #expect(result.shownVariantID == fan.v1, "it shows what it showed")
            #expect(try shown(db, fan.block) == fan.v1)
            #expect(try page(db, fan.note.id) == ["One.", "Two."])
            #expect(stack.depth == depth + 1 && stack.topLabel == "claude-code's move into a block below")

            #expect(try stack.undo(with: ops) == "claude-code's move into a block below")
            #expect(try order(db, fan.note.id) == [fan.block])
            #expect(try db.deletedAt("block", result.block.id) != nil)
            #expect(try status(db, fan.v2.id) == "active")
            #expect(try stack.redo(with: ops) == "claude-code's move into a block below")
            #expect(try db.deletedAt("block", result.block.id) == nil, "the SAME block returns")
            #expect(try order(db, fan.note.id) == [fan.block, result.block.id])
            #expect(try status(db, fan.v2.id) == "archived")
            #expect(try db.fetchString("SELECT working_text FROM variant WHERE id = ?", [result.variant.id]) == "Two.")
        }
    }

    /// The SHOWN take moved: the slot's pointer still names it and the block
    /// renders the default the archive reassigned — the take the result names,
    /// read in the act's own transaction. Undo puts the default back.
    @Test func theShownTakeMovedAndTheResultNamesTheTakeTheBlockShowsNow() throws {
        try withUndo { ops, stack, db in
            let fan = try Fan(ops)
            let result = try ops.takeToBlockForClient(fan.v1, undoLabel: label(.takeToBlock))
            let defaultID = try db.fetchString("SELECT default_variant_id FROM block WHERE id = ?", [fan.block])
            #expect(result.shownVariantID != fan.v1 && [fan.v2.id, fan.v3.id].contains(result.shownVariantID))
            #expect(result.shownVariantID == defaultID)
            #expect(try shown(db, fan.block) == defaultID)
            #expect(try db.fetchString("SELECT chosen_variant_id FROM container_block WHERE block_id = ?",
                                       [fan.block]) == fan.v1, "the pointer is left alone")
            let shownText = try db.fetchString("SELECT working_text FROM variant WHERE id = ?", [result.shownVariantID])
            #expect(try page(db, fan.note.id) == [shownText, "One."])
            _ = try stack.undo(with: ops)
            #expect(try db.fetchString("SELECT default_variant_id FROM block WHERE id = ?", [fan.block]) == fan.v1)
            #expect(try page(db, fan.note.id) == ["One."])
        }
    }

    // MARK: - The whole fan

    /// Every OTHER take with text becomes a block below the source in fan
    /// order (each with the comments copied and an edge to the source), each
    /// archived on the block; the shown take stays; a blank take is skipped and
    /// counted and an archived one rides nowhere; ONE entry, its undo and redo
    /// on the SAME rows.
    @Test func theFanBecomesBlocksInFanOrderAndUndoesAndRedoesOnTheSameRows() throws {
        try withUndo { ops, stack, db in
            let fan = try Fan(ops)
            let blank = try ops.newBlankVariant(fan.block)
            let setAside = try ops.branchVariant(fan.block, from: fan.v1)
            try ops.autosave(setAside.id, text: "Set aside.", charDelta: 0)
            try ops.archiveVariant(setAside.id)  // her archive registers its own entry
            let depth = stack.depth

            let result = try ops.takesToBlocksForClient(fan.block, undoLabel: label(.takesToBlocks))
            #expect(result.keptVariantID == fan.v1 && result.skippedBlankTakes == 1)
            #expect(result.converted.map(\.sourceVariantID) == [fan.v2.id, fan.v3.id])
            let minted = result.converted.map(\.block.id)
            #expect(try order(db, fan.note.id) == [fan.block] + minted)
            #expect(try page(db, fan.note.id) == ["One.", "Two.", "Three."])
            #expect(result.converted.map(\.variant.label) == ["bolder", nil])
            for block in minted {
                #expect(try comments(db, block) == 1)
                #expect(try db.fetchInt("""
                    SELECT COUNT(*) FROM edge WHERE source_block_id = ? AND target_block_id = ?
                    AND type = 'derived_from' AND origin_op = 'manual' AND deleted_at IS NULL
                    """, [block, fan.block]) == 1)
            }
            #expect(try status(db, fan.v2.id) == "archived")
            #expect(try status(db, fan.v3.id) == "archived")
            #expect(try status(db, blank.id) == "active", "the blank take is left alone")
            #expect(try status(db, setAside.id) == "archived", "the archived take rides nowhere")
            #expect(stack.depth == depth + 1 && stack.topLabel == "claude-code's conversion of takes into blocks")

            #expect(try stack.undo(with: ops) == "claude-code's conversion of takes into blocks")
            #expect(try order(db, fan.note.id) == [fan.block])
            #expect(try status(db, fan.v2.id) == "active")
            #expect(try status(db, fan.v3.id) == "active")
            #expect(try stack.redo(with: ops) == "claude-code's conversion of takes into blocks")
            #expect(try order(db, fan.note.id) == [fan.block] + minted, "the SAME blocks return")
            #expect(try page(db, fan.note.id) == ["One.", "Two.", "Three."])
            #expect(try status(db, fan.v3.id) == "archived")
        }
    }

    /// A blank SHOWN take stays on its block — the act lands, the block keeps
    /// showing nothing, and every other take with text becomes a block.
    @Test func aBlankShownTakeStaysAndTheOthersStillBecomeBlocks() throws {
        try withUndo { ops, _, db in
            let fan = try Fan(ops)
            let blank = try ops.newBlankVariant(fan.block)
            try ops.chooseVariant(fan.block, variantID: blank.id)
            let result = try ops.takesToBlocksForClient(fan.block, undoLabel: label(.takesToBlocks))
            #expect(result.keptVariantID == blank.id && result.skippedBlankTakes == 0)
            #expect(result.converted.map(\.sourceVariantID) == [fan.v1, fan.v2.id, fan.v3.id])
            #expect(try page(db, fan.note.id) == ["", "One.", "Two.", "Three."])
        }
    }

    // MARK: - The guard first, the ops' own refusals

    /// The caller's guard runs FIRST inside each act's own transaction: a guard
    /// that writes and then refuses rolls the whole act back with it.
    @Test func theCallersGuardRunsInsideEachActsTransactionAndItsThrowRollsTheActBack() throws {
        try withUndo { ops, stack, db in
            let fan = try Fan(ops)
            let depth = stack.depth
            let refusing: Operations.WriteGuard = { db in
                try db.execute(sql: "UPDATE container SET title = 'moved by the guard' WHERE id = ?",
                               arguments: [fan.note.id])
                throw GuardRefused()
            }
            #expect(throws: GuardRefused()) {
                try ops.takeToBlockForClient(fan.v2.id, undoLabel: label(.takeToBlock), guardedBy: refusing)
            }
            #expect(throws: GuardRefused()) {
                try ops.takesToBlocksForClient(fan.block, undoLabel: label(.takesToBlocks), guardedBy: refusing)
            }
            #expect(try db.fetchString("SELECT title FROM container WHERE id = ?", [fan.note.id]) == "ch 1")
            #expect(try order(db, fan.note.id) == [fan.block])
            #expect(try [fan.v1, fan.v2.id, fan.v3.id].map { try status(db, $0) } == ["active", "active", "active"])
            #expect(try db.fetchInt("SELECT COUNT(*) FROM block") == 1)
            #expect(stack.depth == depth, "a refused act registers nothing")
        }
    }

    /// The ops' own refusals ride, nothing written and no entry: the block's
    /// only take; a blank take; an archived take; no other take with text; a
    /// sealed note — for whichever form meets each.
    @Test func theOpsOwnRefusalsRide() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "ch 1")
            let lone = try ops.seedBlock(in: note.id, text: "The only take.")
            #expect(stack.depth == 0)
            #expect(throws: OperationError.lastActiveVariant(id: lone.variant.id)) {
                try ops.takeToBlockForClient(lone.variant.id, undoLabel: label(.takeToBlock))
            }
            #expect(throws: OperationError.noConvertibleTakes(blockID: lone.block.id)) {
                try ops.takesToBlocksForClient(lone.block.id, undoLabel: label(.takesToBlocks))
            }
            #expect(stack.depth == 0)
            let blank = try ops.newBlankVariant(lone.block.id)
            #expect(throws: OperationError.emptyTakeCannotBecomeABlock(variantID: blank.id)) {
                try ops.takeToBlockForClient(blank.id, undoLabel: label(.takeToBlock))
            }
            #expect(throws: OperationError.noConvertibleTakes(blockID: lone.block.id)) {
                try ops.takesToBlocksForClient(lone.block.id, undoLabel: label(.takesToBlocks))
            }
            try ops.autosave(blank.id, text: "Filled in.", charDelta: 0)
            try ops.archiveVariant(blank.id)
            var depth = stack.depth
            #expect(throws: OperationError.archivedVariant(id: blank.id)) {
                try ops.takeToBlockForClient(blank.id, undoLabel: label(.takeToBlock))
            }
            try ops.unarchiveVariant(blank.id)
            #expect(stack.depth == depth)
            try ops.lockPost(note.id)
            depth = stack.depth
            #expect(throws: OperationError.lockedPost(id: note.id)) {
                try ops.takeToBlockForClient(blank.id, undoLabel: label(.takeToBlock))
            }
            #expect(throws: OperationError.lockedPost(id: note.id)) {
                try ops.takesToBlocksForClient(lone.block.id, undoLabel: label(.takesToBlocks))
            }
            #expect(try order(db, note.id) == [lone.block.id])
            #expect(stack.depth == depth, "no refused act registered an entry")
        }
    }
}
