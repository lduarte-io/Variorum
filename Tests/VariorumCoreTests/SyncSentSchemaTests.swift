import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// `sync_sent` (v1_41): the local-only record of what this device sent and
/// has not heard back about. The registry walk (`SyncSchemaTests`), the
/// restated-DDL pins (`LocalMachineryRecreationTests`) and the migrated
/// store's table list (`MigrationTests`) cover its registration; these are
/// the migration over a store in use and the doors a library file leaves by.
@Suite("sync_sent — v1_41, local-only")
struct SyncSentSchemaTests {
    private static let previous = "v1_40_tag_fold_pointer"

    private func sent(_ db: Database) throws -> [[String]] {
        try Row.fetchAll(db, sql: "SELECT table_name, row_id, digest FROM sync_sent ORDER BY 1, 2, 3")
            .map { [$0["table_name"], $0["row_id"], $0["digest"]] }
    }

    /// A store at v1_40 holding a note, a queue, a cursor and a seq migrates:
    /// the table arrives empty, and no row, queue entry or cursor moves.
    @Test func theMigrationLandsOnAStoreThatHoldsRows() throws {
        let queue = try DatabaseQueue()
        try AppDatabase.migrator.migrate(queue, upTo: Self.previous)
        func state() throws -> [String] {
            try queue.read { db in
                try ["container", "sync_outbox", "sync_state", "sync_row_seq", "setting"].map { table in
                    try Row.fetchAll(db, sql: "SELECT * FROM \(table) ORDER BY 1, 2").description
                }
            }
        }
        try queue.write { db in
            try Fixture.container(db, id: "n1")
            try db.execute(sql: "UPDATE container SET title = 'kept', sync_version = 7 WHERE id = 'n1'")
            try db.execute(sql: "INSERT INTO sync_state (key, value) VALUES ('last_server_seq', '42')")
            try db.execute(
                sql: "INSERT INTO sync_row_seq (table_name, row_id, server_seq) VALUES ('container', 'n1', 41)")
        }
        #expect(try queue.read { try !$0.tableExists("sync_sent") }, "a v1_40 store has no such table")
        let before = try state()

        try AppDatabase.migrator.migrate(queue, upTo: "v1_41_sync_sent")
        #expect(try state() == before, "no row, queue entry, cursor or seq moved")
        #expect(try queue.read { try sent($0) }.isEmpty, "born empty: a store holds no record of older uploads")
        #expect(try queue.read { try $0.primaryKey("sync_sent").columns } == ["table_name", "row_id", "digest"],
                "a set per row: the digest is part of the key")
        #expect(throws: (any Error).self, "a digest is never absent") {
            try queue.write { try $0.execute(
                sql: "INSERT INTO sync_sent (table_name, row_id, digest) VALUES ('container', 'n1', NULL)") }
        }
    }

    /// The plaintext export drops the table with the rest of the local-only
    /// set; the recreation gives a landed export an empty one; the source
    /// keeps its entries.
    @Test func thePlaintextExportLeavesWhatWasSentBehind() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("variorum-sync-sent-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let database = try AppDatabase.openStore(
            at: dir.appendingPathComponent("library/variorum.sqlite"), custody: .inMemory(initial: StoreKey.mint()))
        let entry = ["container", "n1", "d1"]
        try database.write { db in
            try Fixture.container(db, id: "n1")
            try db.execute(
                sql: "INSERT INTO sync_sent (table_name, row_id, digest) VALUES (?, ?, ?)",
                arguments: StatementArguments(entry))
        }

        let destination = dir.appendingPathComponent("Variorum-unencrypted.sqlite")
        try StorePlaintextExport.export(from: database, to: destination)
        let plain = try DatabaseQueue(path: destination.path)
        #expect(try plain.read { try !$0.tableExists("sync_sent") }, "the export leaves it behind")
        #expect(try plain.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM container WHERE id = 'n1'") } == 1)
        try plain.close()

        #expect(try LocalMachineryRecreation.recreateIfMissing(inPlaintextStoreAt: destination).contains("sync_sent"))
        let landed = try DatabaseQueue(path: destination.path)
        #expect(try landed.read { try sent($0) }.isEmpty, "a landed export has no upload in flight")
        try landed.close()
        #expect(try database.read { try sent($0) } == [entry], "the source is untouched")
    }

    /// A copy of the library carries it, like the queue it belongs to: the
    /// backup is the whole file.
    @Test func aBackupCarriesWhatWasSent() throws {
        let scratch = try RestoreScratch()
        defer { scratch.cleanUp() }
        let source = try SyncClient(
            name: "A", prefix: "AA", transport: FakeSyncServer(), storeURL: scratch.url("a.sqlite"))
        try source.db.write { db in
            try db.execute(
                sql: "INSERT INTO sync_sent (table_name, row_id, digest) VALUES ('container', 'n1', 'd1')")
        }
        let copy = try scratch.restore(
            scratch.snapshot(source, as: "snap.sqlite"), as: "copy", prefix: "BB", transport: FakeSyncServer())
        #expect(try copy.db.read { try sent($0) } == [["container", "n1", "d1"]])
    }
}
