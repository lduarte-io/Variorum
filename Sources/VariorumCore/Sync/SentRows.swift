import Foundation
import GRDB

/// **WHAT THIS DEVICE SENT** — `sync_sent`'s one reader and writer
/// (`SyncSentSchema` has the table's doc). The rule that reads it is
/// `SyncEngine.meetServerRow`.
///
/// THE INVARIANT: every entry names a row in `sync_outbox`, after every
/// engine call, thrown or not; so the table is empty once the outbox is.
/// `remember` writes only for rows still queued, and every road that learns
/// a row's version, or takes the row away, clears the row's entries in the
/// same transaction.
enum SentRows {
    /// One row as sent. The digest is taken when the entry is made, off the
    /// writer.
    struct Entry: Sendable {
        let table: String
        let rowID: String
        let digest: String

        init(sending row: SyncRow) {
            table = row.table
            rowID = row.rowID
            digest = row.contentDigest
        }
    }

    /// Adds each entry whose row is still queued. A row a purge took earlier
    /// in the same drain is not: its outbox entry left with it, and nothing
    /// would ever clear what was written for it.
    static func remember(_ db: Database, _ entries: [Entry]) throws {
        let insert = try db.cachedStatement(sql: """
            INSERT OR IGNORE INTO \(SyncSentSchema.table) (table_name, row_id, digest)
            SELECT ?1, ?2, ?3
            WHERE EXISTS (SELECT 1 FROM sync_outbox WHERE table_name = ?1 AND row_id = ?2)
            """)
        for entry in entries {
            try insert.execute(arguments: [entry.table, entry.rowID, entry.digest])
        }
    }

    /// Whether this device sent exactly these bytes of the row and has not
    /// learned what became of it.
    static func holds(_ db: Database, table: String, rowID: String, digest: String) throws -> Bool {
        try Bool.fetchOne(
            db,
            sql: """
                SELECT EXISTS (SELECT 1 FROM \(SyncSentSchema.table)
                WHERE table_name = ? AND row_id = ? AND digest = ?)
                """,
            arguments: [table, rowID, digest]) ?? false
    }

    /// Every sending of one row, gone: its version is learned, or the row is.
    static func clear(_ db: Database, table: String, rowID: String) throws {
        try db.execute(
            sql: "DELETE FROM \(SyncSentSchema.table) WHERE table_name = ? AND row_id = ?",
            arguments: [table, rowID])
    }

    /// The whole record, gone: every row's version was set back.
    static func clearAll(_ db: Database) throws {
        try db.execute(sql: "DELETE FROM \(SyncSentSchema.table)")
    }
}
