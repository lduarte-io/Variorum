import Foundation
import GRDB

// THE LOCAL-ONLY TABLES, RECREATED, in a plaintext export opened as a store.
// The export (`StorePlaintextExport`) copies the WHOLE schema — the outbox
// triggers included — and then drops the registry's local-only tables
// (`SyncSchema.localOnlyTables`), so such a file cannot take a single write
// until they exist again (every synced-table INSERT/UPDATE fires a trigger
// that names `sync_outbox`, and SQLite refuses the statement whole). A store
// opened from an export needs this run BEFORE any open, so no migration,
// housekeeping or seeding write can meet the broken triggers. The app does
// not open one: it brings an export in by minting its content fresh
// (`Operations+PlaintextExportImport.swift`).
//
// Freshly recreated tables are the state a device's first round expects: an
// empty outbox, no cursor (`sync_state` empty ⇒ pull from 0), no per-row seqs
// (never-accepted ranks 0) — so a round on the export's own account pulls
// everything and pushes nothing.
//
// The DDL below is one SHARED value where the table has a schema file of its
// own, and RESTATED from the migrations (v1, v1_3) where it has none —
// Migrations.swift is append-only and this file must not depend on running
// it. The `LocalMachineryRecreationTests` schema-equality pin compares the
// recreated tables' structure against a freshly MIGRATED store's, so a
// restatement cannot drift silently.

public enum LocalMachineryRecreation {
    /// The exact DDL per local-only table (the registry's set).
    static let ddl: [String: String] = [
        "sync_outbox": """
            CREATE TABLE sync_outbox (
              table_name TEXT NOT NULL,
              row_id     TEXT NOT NULL,
              queued_at  TEXT NOT NULL,
              PRIMARY KEY (table_name, row_id)
            );
            """,
        "sync_state": """
            CREATE TABLE sync_state (
              key   TEXT PRIMARY KEY,
              value TEXT NOT NULL
            );
            """,
        "sync_row_seq": """
            CREATE TABLE sync_row_seq (
              table_name TEXT NOT NULL,
              row_id     TEXT NOT NULL,
              server_seq INTEGER NOT NULL,
              PRIMARY KEY (table_name, row_id)
            );
            """,
        "_sync_applying": """
            CREATE TABLE _sync_applying (
              applying INTEGER NOT NULL
            );
            """,
        // v1_31: the protection record's table — the ONE shared value, re-created EMPTY (an export carries no
        // record, and a library with no record is not handled: rule 26).
        ProtectionRecordSchema.table: ProtectionRecordSchema.ddl,
        // v1_32: the pull stage — the ONE shared value, re-created EMPTY (an export carries no download in
        // progress).
        SyncPullStageSchema.table: SyncPullStageSchema.ddl,
        // v1_41: what this device sent — the ONE shared value, re-created EMPTY (an export has no upload in flight).
        SyncSentSchema.table: SyncSentSchema.ddl,
    ]

    public struct RecreationError: Error, CustomStringConvertible, Equatable {
        public let reason: String
        public var description: String { "LocalMachineryRecreation: \(reason)" }
    }

    /// Recreate whichever of the registry's local-only tables are missing,
    /// inside the PLAINTEXT store at `url` (an export, before it is ever
    /// opened through `openStore`). Returns the names created, sorted; an
    /// already-whole store returns []. Never runs the migrator.
    @discardableResult
    public static func recreateIfMissing(inPlaintextStoreAt url: URL) throws -> [String] {
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw RecreationError(reason: "no store at \(url.path)")
        }
        let queue = try DatabaseQueue(path: url.path, configuration: AppDatabase.configuration())
        defer { try? queue.close() }
        var created: [String] = []
        try queue.write { db in
            // The registry's set, never a hand list that drifts — the DDL
            // map above must cover it exactly, and says so loudly if a
            // table joins the registry without a row here.
            for table in SyncSchema.localOnlyTables.sorted() {
                guard try !db.tableExists(table) else { continue }
                guard let statement = ddl[table] else {
                    throw RecreationError(reason:
                        "the registry names \(table) but no DDL is restated for it — "
                        + "add the migration's CREATE here (the schema-equality pin guards it)")
                }
                try db.execute(sql: statement)
                created.append(table)
            }
        }
        return created.sorted()
    }
}
