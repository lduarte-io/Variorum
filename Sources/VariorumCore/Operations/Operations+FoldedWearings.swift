import Foundation
import GRDB

// PUTTING A WEARING BACK AFTER A FOLD (notes/plans/vx-1186/design.md §7). A
// dead application row keeps the tag id it died under. When a sync fold has
// retired that tag since, every road that puts the row back — a note's or a
// block's Put back, and the undo and redo halves that revive a tag
// application by its id — files it under the retired copy's live survivor in
// the same write, so the note comes back wearing the tag it wore. A row whose
// tag is deleted, or whose class is unresolved, stays dead, as it always did.
// Whichever road it is, one live wearing per tag and target stands
// (`uq_post_tag_live`, `uq_block_tag_live`): a target already wearing the
// survivor keeps the row it has.
extension Operations {
    /// **Puts one dead application row back** under the tag it is read as —
    /// its own while live, a retired copy's survivor (rewriting `tag_id` in
    /// the same write) — unless that tag is already worn on the target.
    /// Returns whether it did. The caller has proved the row dead on the
    /// stamp it revives from and its target live.
    func reviveApplication(
        _ db: Database, table: String, targetColumn: String,
        id: String, tagID: String, targetID: String
    ) throws -> Bool {
        guard let wearing = try Queries.resolveTag(db, id: tagID).liveRootID,
              try liveApplication(db, table: table, tagID: wearing, targetColumn: targetColumn, targetID: targetID) == nil
        else { return false }
        try db.execute(
            sql: "UPDATE \(table) SET deleted_at = NULL, tag_id = ? WHERE id = ?",
            arguments: [wearing, id])
        return true
    }

    /// **A Put back's second pass**: the target's applications still dead on
    /// `stamp` whose tag a fold RETIRED since (the first pass revived every
    /// application of a live tag), each put back under its survivor — the
    /// smallest id first, so two copies of one class revive one wearing. ∝
    /// the target's rows on the stamp, each tag a primary-key seek.
    func reviveWearingsOfRetiredTags(
        _ db: Database, table: String, targetColumn: String, targetID: String, stamp: String
    ) throws {
        let rows = try Row.fetchAll(
            db,
            sql: """
                SELECT a.id, a.tag_id FROM \(table) a
                WHERE a.\(targetColumn) = ? AND a.deleted_at = ?
                  AND EXISTS (SELECT 1 FROM tag t WHERE t.id = a.tag_id AND t.folded_into IS NOT NULL)
                ORDER BY a.id
                """,
            arguments: [targetID, stamp])
        for row in rows {
            _ = try reviveApplication(
                db, table: table, targetColumn: targetColumn,
                id: row["id"], tagID: row["tag_id"], targetID: targetID)
        }
    }
}
