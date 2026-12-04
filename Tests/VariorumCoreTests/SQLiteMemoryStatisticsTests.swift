import CSQLiteMemoryStatistics
import Foundation
import GRDB
import SQLCipher
import Testing

@testable import VariorumCore

/// SQLite's memory statistics are off for the whole process: `CSQLiteMemoryStatistics`'s
/// load-time constructor calls `sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0)` before any connection
/// opens (VX-941; the measurement and the reasons are notes/plans/fixes/vx-984-test-hygiene-flakes.md).
///
/// Two readings, because a call can answer OK and still not be the setting the process runs
/// with: the code the constructor recorded, and SQLite's own allocation counters after real
/// connections did real work. With statistics on, those counters count every live allocation of
/// every connection in the process; with them off, SQLite stops counting and both read zero.
@Suite("SQLite's memory statistics are off for the whole process (VX-941)")
struct SQLiteMemoryStatisticsTests {
    /// Read from the C accessor itself and compared with SQLCipher's own constant, so the
    /// expectation does not lean on the store's mapping; the mapping only words the failure.
    @Test("the load-time call recorded SQLITE_OK")
    func theLoadTimeCallTook() {
        let code = variorum_sqlite_memstatus_config_rc()
        #expect(
            code == SQLITE_OK,
            "\(SQLiteMemoryStatistics.problem(forConfigCode: code) ?? "recorded \(code)")")
    }

    /// The store's check speaks only on a code other than SQLITE_OK, and names each failure
    /// class by its code: initialized first (SQLITE_MISUSE), never asked (the sentinel), or
    /// anything else.
    @Test("the store's check is silent on SQLITE_OK and names every other code")
    func theCheckNamesEachCode() throws {
        #expect(SQLiteMemoryStatistics.problem(forConfigCode: SQLITE_OK) == nil)

        let misuse = try #require(SQLiteMemoryStatistics.problem(forConfigCode: SQLITE_MISUSE))
        #expect(misuse.contains("returned 21 (SQLITE_MISUSE)"))
        #expect(misuse.contains("initialized before"))

        let notAsked = try #require(
            SQLiteMemoryStatistics.problem(forConfigCode: VARIORUM_SQLITE_MEMSTATUS_NOT_ASKED))
        #expect(notAsked.contains("recorded -1"))
        #expect(notAsked.contains("never made the call"))

        let other = try #require(SQLiteMemoryStatistics.problem(forConfigCode: SQLITE_ERROR))
        #expect(other.contains("returned 1, an unexpected code"))

        for sentence in [misuse, notAsked, other] {
            #expect(sentence.hasPrefix("SQLite's memory statistics stay on"))
        }
    }

    /// The store's own keying (`AppDatabase.configuration(key:)`) and migrations on a pool of
    /// GRDB connections, a write on the writer and reads on several readers at once. Opened
    /// through GRDB rather than `AppDatabase.onDisk` because the store's open runs
    /// `SQLiteMemoryStatistics.checkedOnce`, which stops a DEBUG process when the call failed:
    /// this pin must still reach the counters then and read them non-zero.
    @Test("after a keyed on-disk store's write and concurrent reads, SQLite's allocation counters read zero")
    func theCountersReadZero() async throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("variorum-memstat-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        let pool = try DatabasePool(
            path: folder.appendingPathComponent("store.sqlite").path,
            configuration: AppDatabase.configuration(key: StoreKey.mint()))
        try AppDatabase.migrator.migrate(pool)
        try await pool.write { db in
            try db.execute(
                sql: "INSERT INTO setting (key, value) VALUES ('memstat_pin', ?) "
                    + "ON CONFLICT(key) DO UPDATE SET value = excluded.value",
                arguments: [String(repeating: "x", count: 4096)])
        }
        async let blocks = pool.read { try Int.fetchOne($0, sql: "SELECT count(*) FROM block") }
        async let value = pool.read {
            try String.fetchOne($0, sql: "SELECT value FROM setting WHERE key = 'memstat_pin'")
        }
        async let tables = pool.read {
            try Int.fetchOne($0, sql: "SELECT count(*) FROM sqlite_master WHERE type = 'table'")
        }
        let (blockCount, stored, tableCount) = try await (blocks, value, tables)
        #expect(blockCount == 0)
        #expect(stored?.count == 4096)
        #expect((tableCount ?? 0) > 10, "the migrations ran")

        // Read while every connection of the pool is still open and holding its caches.
        var used: Int64 = -1, usedHighWater: Int64 = -1
        var allocations: Int64 = -1, allocationsHighWater: Int64 = -1
        withExtendedLifetime(pool) {
            _ = sqlite3_status64(SQLITE_STATUS_MEMORY_USED, &used, &usedHighWater, 0)
            _ = sqlite3_status64(SQLITE_STATUS_MALLOC_COUNT, &allocations, &allocationsHighWater, 0)
        }
        #expect(used == 0, "bytes SQLite counts as in use: \(used)")
        #expect(usedHighWater == 0, "the high-water mark of those bytes: \(usedHighWater)")
        #expect(allocations == 0, "allocations SQLite counts as outstanding: \(allocations)")
    }
}
