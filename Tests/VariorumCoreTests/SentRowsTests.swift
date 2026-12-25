import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// `sync_sent`'s life (SyncSentSchema, `SentRows`): written before the call,
/// kept while the outcome is unknown, gone when it is learned or the row is.
/// `SyncClient` checks after every call that each entry names a queued row;
/// these pins say WHICH entries stand, and where.
@Suite("What this device sent — written before the call, gone when it is learned")
struct SentRowsTests {
    /// Forwards everything; loses the reply of the pushes named, by call
    /// (1-based), after the server has applied them.
    private actor LosesReplies: SyncTransport {
        let server: FakeSyncServer
        let losing: Set<Int>
        private(set) var pushes = 0

        init(_ server: FakeSyncServer, losing: Set<Int>) {
            self.server = server
            self.losing = losing
        }

        func push(
            _ batch: [SyncRow], activeKeyID: String, keyProof: SyncKeyProof
        ) async throws -> [SyncPushOutcome] {
            pushes += 1
            let lost = losing.contains(pushes)
            let outcomes = try await server.push(batch, activeKeyID: activeKeyID, keyProof: keyProof)
            if lost { throw InjectedNetworkFault() }
            return outcomes
        }
        func pull(
            since: Int64, limit: Int, activeKeyID: String, keyProof: SyncKeyProof, deviceID: String?
        ) async throws -> [SyncPulledRow] {
            try await server.pull(
                since: since, limit: limit, activeKeyID: activeKeyID, keyProof: keyProof, deviceID: deviceID)
        }
        func schemaVersion() async throws -> Int { await server.schemaVersion() }
        func fetchChallenges(_ count: Int) async throws -> [String] { await server.fetchChallenges(count) }
        func enrollKeyProof(legacyProof: String, macKey: String, activeKeyID: String) async throws {
            try await server.enrollKeyProof(legacyProof: legacyProof, macKey: macKey, activeKeyID: activeKeyID)
        }
    }

    /// The digests of every queued row as it stands.
    private func queuedDigests(_ client: SyncClient) throws -> Set<[String]> {
        try client.db.read { db in
            Set(try Row.fetchAll(db, sql: "SELECT table_name, row_id FROM sync_outbox").map { entry in
                let table = try #require(SyncSchema.table(named: entry["table_name"]))
                let row = try #require(try SyncRow.fetch(db, table: table, rowID: entry["row_id"]))
                return [row.table, row.rowID, row.contentDigest]
            })
        }
    }

    /// The upload dies, before the server saw a row or after it took them
    /// all: the device cannot tell, so what it sent stands either way. When
    /// the retry's answers arrive, nothing is left.
    @Test(arguments: [0, 200])
    func anUploadThatThrowsLeavesWhatItSent(rowsThatLanded: Int) async throws {
        let server = FakeSyncServer()
        let faults = FaultInjectingTransport(server: server)
        let device = try SyncClient(name: "A", prefix: "AA", transport: WireShapedTransport(faults))
        try device.with { ops, _ in
            let post = try ops.createPost(title: "n", profile: .journal)
            _ = try ops.newBlock(in: post.id, text: "Words.", at: .end)
        }
        #expect(try device.sentRows().isEmpty, "nothing was sent yet")

        await faults.armFailNextPush(afterRows: rowsThatLanded)
        await #expect(throws: InjectedNetworkFault.self) { try await device.push() }
        let queued = try queuedDigests(device)
        #expect(queued.count > 4, "positive activity: the note's family and the seeded settings")
        #expect(try device.sentRows() == queued, "one digest per row sent, of the row as sent")

        let retry = try await device.push()
        #expect(retry.accepted + retry.rejected == queued.count)
        #expect(try device.sentRows().isEmpty && device.outboxCount() == 0)
    }

    /// Two uploads of one row go unanswered with a change between them: both
    /// sendings stand, and leave together.
    @Test func everySendingOfARowStandsUntilItsVersionIsLearned() async throws {
        let server = FakeSyncServer()
        let faults = FaultInjectingTransport(server: server)
        let device = try SyncClient(name: "A", prefix: "AA", transport: WireShapedTransport(faults))
        let note = try device.with { ops, _ in try ops.createPost(title: "one", profile: .generic).id }
        _ = try await device.push()
        for title in ["two", "three"] {
            try device.with { ops, _ in try ops.renameContainer(note, title: title) }
            await faults.armFailNextPush(afterRows: 0)
            await #expect(throws: InjectedNetworkFault.self) { try await device.push() }
        }
        #expect(try device.sentRows().map { $0[1] } == [note, note], "a set per row, not one value")

        let landed = try await device.push()
        #expect(landed.accepted == 1)
        #expect(try device.sentRows().isEmpty)
    }

    /// The record is written BEFORE the call: if it cannot be, the chunk is
    /// not sent, and the queue keeps everything.
    @Test func aChunkWhoseRecordCannotBeWrittenIsNotSent() async throws {
        let server = FakeSyncServer()
        let faults = FaultInjectingTransport(server: server)
        let device = try SyncClient(name: "A", prefix: "AA", transport: faults)
        _ = try device.with { ops, _ in try ops.createPost(title: "n", profile: .generic) }
        let queued = try device.outboxCount()
        try await device.db.write { try $0.execute(sql: "DROP TABLE sync_sent") }
        await #expect(throws: (any Error).self) { try await device.push() }
        #expect(await faults.pushCalls == 0, "nothing reached the server")
        #expect(try device.outboxCount() == queued)
    }

    /// The store closes with the reply still out and opens again: the record
    /// is on disk.
    @Test func aReopenedStoreStillHoldsWhatWasSent() async throws {
        let scratch = try RestoreScratch()
        defer { scratch.cleanUp() }
        let server = FakeSyncServer()
        let faults = FaultInjectingTransport(server: server)
        var device = try SyncClient(name: "A", prefix: "AA", transport: faults, storeURL: scratch.url("a.sqlite"))
        _ = try device.with { ops, _ in try ops.createPost(title: "n", profile: .generic) }
        await faults.armDropAckOnNextPush()
        await #expect(throws: InjectedNetworkFault.self) { try await device.push() }
        let sent = try device.sentRows()
        #expect(!sent.isEmpty)

        #expect(device.db.asRebindable().binding.lock().closedCleanly, "the store is closed")
        device = try SyncClient(
            name: "A", prefix: "AB", transport: faults, seed: 3, storeURL: scratch.url("a.sqlite"))
        #expect(try device.sentRows() == sent)
    }

    // MARK: The row went away

    /// A two-chunk upload whose rows are one family, purged by another device
    /// after this one built its batch. The first chunk's answer takes the
    /// whole family away here; the second still carries rows of it, and its
    /// reply is lost. Nothing is written down for rows that are no longer
    /// queued: no road would ever clear it.
    @Test func aChunkSentAfterItsFamilyWasPurgedLeavesNothingBehind() async throws {
        let server = FakeSyncServer()
        let transport = LosesReplies(server, losing: [6])
        let device = try SyncClient(name: "B", prefix: "BB", transport: transport)
        let family = try device.with { ops, _ in
            let post = try ops.createPost(title: "doomed", profile: .generic)
            let minted = try ops.newBlock(in: post.id, text: "Words.", at: .end)
            return [
                SyncPurgeTarget(table: "container", rowID: post.id),
                SyncPurgeTarget(table: "block", rowID: minted.block.id),
                SyncPurgeTarget(table: "variant", rowID: minted.variant.id),
                SyncPurgeTarget(table: "container_block", rowID: minted.placement.id),
            ]
        }
        _ = try await device.push(batchSize: 2)
        #expect(await transport.pushes == 4, "the first upload: the family's four rows and three settings")
        #expect(try device.outboxCount() == 0)
        try device.with { ops, _ in
            try ops.renameContainer(family[0].rowID, title: "still doomed")
            try ops.autosave(family[2].rowID, text: "Words, more.", charDelta: 6)
        }
        #expect(try device.outboxCount() == 2, "the note's row and the take's")
        _ = try await server.executePurge(
            family, activeKeyID: SyncTestKeys.corpusKeyID,
            keyProof: server.mintProof(rpc: "sync_purge_execute"))

        await #expect(throws: InjectedNetworkFault.self) { try await device.push(batchSize: 1) }
        #expect(await transport.pushes == 6, "both chunks were sent: the note's, then the take's")
        #expect(try device.db.fetchInt("SELECT COUNT(*) FROM variant WHERE id = ?", [family[2].rowID]) == 0,
                "the first chunk's answer took the family away")
        #expect(try device.sentRows().isEmpty, "nothing is remembered for a row that is gone")
    }

    /// A purge learned from the ledger before the round takes the family's
    /// record with it.
    @Test func aPurgedFamilysRecordLeavesWithIt() async throws {
        let server = FakeSyncServer()
        let faults = FaultInjectingTransport(server: server)
        let device = try SyncClient(name: "B", prefix: "BB", transport: faults)
        let note = try device.with { ops, _ in try ops.createPost(title: "doomed", profile: .generic).id }
        _ = try await device.push()
        try device.with { ops, _ in try ops.renameContainer(note, title: "still doomed") }
        await faults.armDropAckOnNextPush()
        await #expect(throws: InjectedNetworkFault.self) { try await device.push() }
        #expect(try device.sentRows().map { $0[1] } == [note])
        _ = try await server.executePurge(
            [SyncPurgeTarget(table: "container", rowID: note)], activeKeyID: SyncTestKeys.corpusKeyID,
            keyProof: server.mintProof(rpc: "sync_purge_execute"))

        try await device.withAsync { _ in
            try await PurgeJanitor(transport: server, keyProvider: device.keyProvider).reconcileLedger()
        }
        #expect(try device.db.fetchInt("SELECT COUNT(*) FROM container WHERE id = ?", [note]) == 0)
        #expect(try device.sentRows().isEmpty)
    }

    // MARK: The versions were set back

    /// The reload sets every row's version back, so what was sent before it
    /// says nothing about what the server holds after it.
    @Test func theReloadForgetsWhatWasSent() async throws {
        let server = FakeSyncServer()
        let faults = FaultInjectingTransport(server: server)
        let device = try SyncClient(name: "B", prefix: "BB", transport: faults)
        _ = try device.with { ops, _ in try ops.createPost(title: "n", profile: .generic) }
        await faults.armDropAckOnNextPush()
        await #expect(throws: InjectedNetworkFault.self) { try await device.push() }
        #expect(try !device.sentRows().isEmpty)
        try await device.withAsync { _ in try await device.engine().resyncReinitialize() }
        #expect(try device.sentRows().isEmpty)
        #expect(try device.outboxCount() > 0, "and every row is queued")
    }

    /// The server holds nothing at a version this device knows (its tables
    /// were emptied): the refusal carries no row, the version goes back to 0
    /// and the record goes; the same call uploads the row afresh.
    @Test func aRefusalWithNoRowForgetsWhatWasSent() async throws {
        let server = FakeSyncServer()
        let faults = FaultInjectingTransport(server: server)
        let device = try SyncClient(name: "B", prefix: "BB", transport: faults)
        let note = try device.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        _ = try await device.push()
        try device.with { ops, _ in try ops.renameContainer(note, title: "m") }
        await faults.armFailNextPush(afterRows: 0)
        await #expect(throws: InjectedNetworkFault.self) { try await device.push() }
        #expect(try device.sentRows().count == 1)

        await server.wipe()
        let once = try await device.push(maxIterations: 1)
        #expect(once.rejected == 1 && once.accepted == 0)
        #expect(try device.syncRow("container", note)?.syncVersion == 0)
        #expect(try device.sentRows().isEmpty, "refused with no row: nothing of it is on the server")
        _ = try await device.push()
        #expect(try device.outboxCount() == 0 && device.sentRows().isEmpty)
    }
}
