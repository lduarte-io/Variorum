import GRDB

/// **THE HEAL** (`v1_41_heal_past_tag_folds`; notes/plans/vx-1186/design.md
/// §8). A fold made before the fold pointer existed left its retired copy as
/// a plain tombstone — DELETED to every reader — so a rule, a lane or a list
/// naming it reads as a dead term. Once per store, a DELETED tag T (dead, no
/// pointer) is given its survivor — `folded_into = S` — only when ALL four
/// hold, each evidence of a fold; a pair that fails any is left exactly as
/// it is:
/// 1. a LIVE tag S stands at T's `(wing_id, path)`;
/// 2. S's `created_at` is earlier than T's `deleted_at`;
/// 3. the server has accepted both rows and S's recorded `server_seq` is
///    BELOW T's: S stood on the server before T's death reached it. A tag
///    made again after a delete — on any device, under any clock, a sample
///    tag restored with its fixed stamp, a same-named tag made offline
///    elsewhere — reaches the server after the delete did;
/// 4. no application of T that died on T's own `deleted_at` lacks a live
///    application of S on the same note or block. Her delete takes every
///    wearing on that stamp; a fold moved them and tombstoned only the ones
///    whose target already wore the keeper.
///
/// Colour rule 1 runs for the pair: an uncoloured S takes T's stored colour
/// (T's taken in K's order, so the first coloured copy carries). No
/// `updated_at` is touched, so two devices write the same bytes; the writes
/// are ordinary local writes the outbox triggers enqueue. Cost ∝ the store's
/// dead tags — the vocabulary, author-scale — once.
func healPastTagFolds(_ db: Database) throws {
    let pairs = try Row.fetchAll(
        db,
        sql: """
            SELECT t.id AS retired, s.id AS survivor, t.color AS colour
            FROM tag t
            JOIN tag s ON s.wing_id = t.wing_id AND s.path = t.path AND s.deleted_at IS NULL
            JOIN sync_row_seq ts ON ts.table_name = 'tag' AND ts.row_id = t.id
            JOIN sync_row_seq ss ON ss.table_name = 'tag' AND ss.row_id = s.id
            WHERE t.deleted_at IS NOT NULL AND t.folded_into IS NULL
              AND s.created_at < t.deleted_at
              AND ss.server_seq < ts.server_seq
              AND NOT EXISTS (
                  SELECT 1 FROM post_tag a
                  WHERE a.tag_id = t.id AND a.deleted_at = t.deleted_at
                    AND NOT EXISTS (
                        SELECT 1 FROM post_tag b
                        WHERE b.tag_id = s.id AND b.post_id = a.post_id AND b.deleted_at IS NULL))
              AND NOT EXISTS (
                  SELECT 1 FROM block_tag a
                  WHERE a.tag_id = t.id AND a.deleted_at = t.deleted_at
                    AND NOT EXISTS (
                        SELECT 1 FROM block_tag b
                        WHERE b.tag_id = s.id AND b.block_id = a.block_id AND b.deleted_at IS NULL))
            ORDER BY t.created_at, t.id
            """)
    for pair in pairs {
        let retired: String = pair["retired"]
        let survivor: String = pair["survivor"]
        try db.execute(
            sql: "UPDATE tag SET folded_into = ? WHERE id = ?", arguments: [survivor, retired])
        if let colour: String = pair["colour"] {
            try db.execute(
                sql: "UPDATE tag SET color = ? WHERE id = ? AND color IS NULL",
                arguments: [colour, survivor])
        }
    }
}
