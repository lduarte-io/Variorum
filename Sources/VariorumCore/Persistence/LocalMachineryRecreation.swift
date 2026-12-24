import Foundation
import GRDB

// Phase 13x, U2 row 8 — THE LOCAL-ONLY TABLES, RECREATED (corner
// 14.13 + pre-13x ledger 22, the recorded consequence on
// `StorePlaintextExport`): the export copies the WHOLE schema — the
// outbox triggers included — and then drops the registry's local-only
// tables (`SyncSchema.localOnlyTables`), so a re-opened export cannot take
// a single write until they exist again (every synced-table INSERT/UPDATE
// fires a trigger that names `sync_outbox`, and SQLite refuses the
// statement whole). A store opened from an export needs this run BEFORE any
// open, so no migration, housekeeping or seeding write can meet the broken
// triggers. The app does not open one: it brings an export in by minting its
// content fresh (`Operations+PlaintextExportImport.swift`).
//
// Freshly recreated tables ARE §14.13's reconciliation state: an empty
// outbox, no cursor (`sync_state` empty ⇒ pull from 0), no per-row seqs
// (never-accepted ranks 0) — so a same-account re-open enrolls and pulls
// with ZERO pushes, exactly the ruled corner, with nothing built beside
// the shipped machinery.
//
// The DDL is RESTATED from the migration (v1 + v1_3) — Migrations.swift
// is append-only and this file must not depend on running it — and the
// `LocalMachineryRecreationTests` schema-equality pin compares the
// recreated tables' structure against a freshly MIGRATED store's, so the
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
        // VX-306 U1a (v1_31): the protection record's table — the ONE shared value, not a restatement,
        // so it cannot drift; re-created EMPTY (an export carries no record — rule 26: a library with no
        // record is not handled on the new road).
        ProtectionRecordSchema.table: ProtectionRecordSchema.ddl,
        // VX-494 (v1_32): the pull stage — the ONE shared value, re-created EMPTY (an export carries no download
        // in progress; the landed library's first round fetches from its cursor).
        SyncPullStageSchema.table: SyncPullStageSchema.ddl,
        // v1_41: what this device sent — the ONE shared value, re-created EMPTY (an export has no upload in flight).
        SyncSentSchema.table: SyncSentSchema.ddl,
    ]

    public struct RecreationError: Error, CustomStringConvertible, Equatable {
        public let reason: String
        public var description: String { "LocalMachineryRecreation: \(reason)" }
    }

    /// Recreate whichever of the registry's local-only tables are missing, inside the
    /// PLAINTEXT store at `url` (a landed export, before it is ever opened
    /// through `openStore`). Returns the
    /// names created, sorted; an already-whole store returns []. Never
    /// runs the migrator.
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
            // future table joins the registry without a row here.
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
