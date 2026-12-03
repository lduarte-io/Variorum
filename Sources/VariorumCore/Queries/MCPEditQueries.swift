import Foundation
import GRDB

// THE MCP DOOR's EDIT-RUNG READS (13n-b U3). The few facts the edit tools
// address by: which note a block or a take lives in right now (a released,
// pooled or dead one lives in none — the one-answer refusal), and which take
// a block SHOWS (the rule the structural ops cut and join by).
extension Queries {
    /// The note (or pool) a block is live-placed in now, else nil.
    public static func mcpContainerOf(block blockID: String, _ db: Database) throws -> String? {
        try String.fetchOne(
            db,
            sql: """
                SELECT cb.container_id FROM container_block cb
                JOIN block b ON b.id = cb.block_id AND b.deleted_at IS NULL
                WHERE cb.block_id = ? AND cb.deleted_at IS NULL
                """,
            arguments: [blockID])
    }

    /// The note (or pool) a take's block is live-placed in now, else nil.
    public static func mcpContainerOf(take variantID: String, _ db: Database) throws -> String? {
        try String.fetchOne(
            db,
            sql: """
                SELECT cb.container_id FROM variant v
                JOIN block b ON b.id = v.block_id AND b.deleted_at IS NULL
                JOIN container_block cb ON cb.block_id = v.block_id AND cb.deleted_at IS NULL
                WHERE v.id = ? AND v.deleted_at IS NULL
                """,
            arguments: [variantID])
    }

    /// **The note a LIVE lens belongs to** (VX-168 U2 — `adopt_lens`'s
    /// address), else nil: a tombstoned lens, a stranger's id and a lens whose
    /// note is gone all live in none — the one-answer refusal, decided on the
    /// note like every other act (`mcpNoteFacts` answers nil for a dead note).
    public static func mcpContainerOf(lens lensID: String, _ db: Database) throws -> String? {
        try String.fetchOne(
            db, sql: "SELECT container_id FROM lens WHERE id = ? AND deleted_at IS NULL", arguments: [lensID])
    }

    /// **The take a placed block SHOWS** — exactly the structural ops' own
    /// rendered-take rule (`Operations.renderedVariant`): the placement's
    /// chosen take while it is live, ACTIVE and on this block, else the
    /// block's default while it is live. Nil for an unplaced or dead block.
    /// (Named `mcpShownTake` until VX-827's ladder R1-F5: a rendered-take
    /// read, not an MCP fact — the MCP door's `divide` and the Commits face
    /// both read it.)
    public static func shownTake(_ db: Database, blockID: String) throws -> Variant? {
        guard let row = try Row.fetchOne(
            db,
            sql: """
                SELECT cb.chosen_variant_id, b.default_variant_id FROM container_block cb
                JOIN block b ON b.id = cb.block_id AND b.deleted_at IS NULL
                WHERE cb.block_id = ? AND cb.deleted_at IS NULL
                """,
            arguments: [blockID])
        else { return nil }
        if let chosenID: String = row["chosen_variant_id"],
           let chosen = try Variant.fetchOne(db, key: chosenID),
           chosen.blockId == blockID, chosen.deletedAt == nil, chosen.status == .active {
            return chosen
        }
        if let defaultID: String = row["default_variant_id"],
           let fallback = try Variant.fetchOne(db, key: defaultID), fallback.deletedAt == nil {
            return fallback
        }
        return nil
    }

    /// **A block's live ACTIVE takes in fan order** — the fan the structural
    /// ops compose over, read from the store (never a projection).
    public static func liveActiveFan(_ db: Database, blockID: String) throws -> [Variant] {
        try Variant.fetchAll(
            db,
            sql: """
                SELECT * FROM variant
                WHERE block_id = ? AND deleted_at IS NULL AND status = 'active'
                ORDER BY fan_position, id
                """,
            arguments: [blockID])
    }

    /// **Where a TRAY item belongs** (13n-b U4 — `put_back`'s address): a
    /// deleted block's `last_container_id` (the note it was deleted from — the
    /// tray's own key); nil for a live block or one that remembers no home.
    public static func mcpTrayHome(block blockID: String, _ db: Database) throws -> String? {
        try String.fetchOne(
            db, sql: "SELECT last_container_id FROM block WHERE id = ? AND deleted_at IS NOT NULL",
            arguments: [blockID])
    }

    /// A deleted TAKE's home — `trayTakes`' own rule: its live block's live
    /// placement, else (a released original) the block's `last_container_id`;
    /// nil for a live take, or one whose block died (it rides its block's
    /// row — restore the block).
    public static func mcpTrayHome(take variantID: String, _ db: Database) throws -> String? {
        try String.fetchOne(
            db,
            sql: """
                SELECT COALESCE(cb.container_id, b.last_container_id) FROM variant v
                JOIN block b ON b.id = v.block_id AND b.deleted_at IS NULL
                LEFT JOIN container_block cb ON cb.block_id = b.id AND cb.deleted_at IS NULL
                WHERE v.id = ? AND v.deleted_at IS NOT NULL
                """,
            arguments: [variantID])
    }
}
