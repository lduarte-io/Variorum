import Foundation
import GRDB
import MCP
import VariorumCore

/// **TAKES MADE BLOCKS at the edit rung** — `take_to_block`: with a take, her
/// Move Take into a Block Below (`Operations.takeToBlockForClient`); with a
/// block, her Turn All Takes into Blocks (`Operations.takesToBlocksForClient`).
/// Thin projections, decided twice as every edit-rung act is
/// (`MCPWriteTools+Edit`'s header): the snapshot speaks the refusal and raises
/// the ask, and the grant guard re-decides inside the act's own transaction and
/// spends any once grant there.
///
/// **The grant guard is the whole guard.** The wire hands the operations ids
/// alone, and each reads everything it acts on — the take, the fan, the take
/// the block shows — inside its own transaction, so nothing measured before
/// the act needs re-verifying. Their refusals (the block's only take, a take
/// with no text, an archived take, no other take holding text, a sealed note)
/// speak through the one chain in the author's own words, each true on the
/// wire.
extension MCPWriteTools {
    /// What `take_to_block` names: one take, or a block whose other takes all
    /// become blocks.
    enum TakeToBlockSource: Sendable, Equatable {
        case take(String)
        case block(String)
    }

    // MARK: - The words (one family; drafted for the author's wording pass)

    static let takeToBlockBothWords =
        "Pass take_id or block_id, not both: take_id makes that one take a block below its block; block_id "
        + "makes every other take of the block a block below it."
    static let takeToBlockNeitherWords =
        "Pass take_id (that take becomes a block right below its block) or block_id (every other take of "
        + "the block becomes a block below it)."

    // MARK: - Arguments (parsed BEFORE the executor)

    func parseTakeToBlock(_ args: [String: Value]) throws -> EditJob {
        switch (try optionalString(args, "take_id"), try optionalString(args, "block_id")) {
        case (.some, .some):
            throw ArgumentFailure(message: Self.takeToBlockBothWords)
        case (nil, nil):
            throw ArgumentFailure(message: Self.takeToBlockNeitherWords)
        case (.some, nil):
            return .takeToBlock(.take(try requiredString(args, "take_id")))
        case (nil, .some):
            return .takeToBlock(.block(try requiredString(args, "block_id")))
        }
    }

    // MARK: - The serial bodies

    func performTakeToBlock(
        _ source: TakeToBlockSource, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        switch source {
        case .take(let takeID):
            let noteID = try database.read { try Queries.mcpContainerOf(take: takeID, $0) } ?? ""
            return try onNote(noteID, rung: .edit, job: job, clientName: clientName,
                              logged: ("take", takeID), spendsAfter: false) { title in
                let moved = try ops.takeToBlockForClient(
                    takeID, undoLabel: Operations.MCPWriteAct.takeToBlock.undoLabel(client: clientName),
                    guardedBy: guardEdit(clientName) { db in [try Queries.mcpContainerOf(take: takeID, db)] })
                return ([
                    "note_id": noteID, "block_id": moved.edge.targetBlockId, "new_block_id": moved.block.id,
                    "new_take_id": moved.variant.id, "archived_take_id": moved.archivedVariantID,
                    "shown_take_id": moved.shownVariantID,
                ], MCPWriteReceipt(clientName: clientName, act: .takeToBlock, targetID: noteID, targetTitle: title,
                                   show: .note(noteID: noteID, blockID: moved.block.id, select: nil)))
            }

        case .block(let blockID):
            return try onBlock(blockID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { noteID, title in
                let converted = try ops.takesToBlocksForClient(
                    blockID, undoLabel: Operations.MCPWriteAct.takesToBlocks.undoLabel(client: clientName),
                    guardedBy: guardEdit(clientName) { db in [try Queries.mcpContainerOf(block: blockID, db)] })
                let blocks: [[String: Any]] = converted.converted.map {
                    ["block_id": $0.block.id, "take_id": $0.variant.id, "source_take_id": $0.sourceVariantID]
                }
                return ([
                    "note_id": noteID, "block_id": blockID, "kept_take_id": converted.keptVariantID,
                    "blocks": blocks, "skipped_blank_takes": converted.skippedBlankTakes,
                ], MCPWriteReceipt(clientName: clientName, act: .takesToBlocks, targetID: noteID, targetTitle: title,
                                   count: converted.converted.count,
                                   show: .note(noteID: noteID, blockID: blockID, select: nil)))
            }
        }
    }
}
