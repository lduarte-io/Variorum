import Foundation
import GRDB

@testable import VariorumCore

/// Every deletion event moved to its own old stamp (one second apart from a fixed base, order kept)
/// across every tombstoned table, so the cascade-victim discriminator (stamp equality) holds.
func vx1110Backdate(_ db: AppDatabase) throws {
    try db.write { db in
        var stamps: Set<String> = []
        for table in SyncSchema.tables where table.hasTombstone {
            stamps.formUnion(try String.fetchAll(
                db, sql: "SELECT DISTINCT deleted_at FROM \(table.name) WHERE deleted_at IS NOT NULL"))
        }
        let base = ISO8601DateFormatter().date(from: "2026-05-01T00:00:00Z")!
        for (index, stamp) in stamps.sorted().enumerated() {
            let old = DateFormatter.variorumISO8601.string(from: base.addingTimeInterval(Double(index)))
            for table in SyncSchema.tables where table.hasTombstone {
                try db.execute(sql: "UPDATE \(table.name) SET deleted_at = ? WHERE deleted_at = ?",
                               arguments: [old, stamp])
            }
        }
    }
}

/// Which synced rows `vx1110LaySeqs` gives a seq.
enum VX1110Publication {
    /// Every synced row, at or below the horizon.
    case everyRow
    /// Tombstoned rows at this seq (an SQL expression over the row), every other row at or below the
    /// horizon.
    case tombstonesAt(String)
    /// No row at all: the never-synced store.
    case nothing
}

/// Quiescent: every synced row published as `publication` says (`.everyRow` is the fully synced
/// store), the cursor far ahead, the outbox empty.
func vx1110LaySeqs(_ db: AppDatabase, horizon: Int64, publication: VX1110Publication = .everyRow) throws {
    try db.write { db in
        try db.execute(sql: "DELETE FROM sync_row_seq")
        let live = "1 + (rowid % \(horizon))"
        for table in SyncSchema.tables {
            let seq: String
            switch publication {
            case .nothing: continue
            case .everyRow: seq = live
            case .tombstonesAt(let dead):
                seq = table.hasTombstone ? "CASE WHEN deleted_at IS NOT NULL THEN \(dead) ELSE \(live) END" : live
            }
            try db.execute(sql: """
                INSERT INTO sync_row_seq (table_name, row_id, server_seq)
                SELECT '\(table.name)', \(table.primaryKey), \(seq) FROM \(table.name)
                """)
        }
        try db.execute(
            sql: "INSERT OR REPLACE INTO sync_state (key, value) VALUES ('last_server_seq', ?)",
            arguments: [String(horizon * 10)])
        try db.execute(sql: "DELETE FROM sync_outbox")
    }
}
