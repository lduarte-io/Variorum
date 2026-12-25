import Foundation
import Testing
@testable import VariorumCore

/// The wire-shaped road's own check (`WireShapedTransport`): the numbers it
/// hands the engine are the real wire's, by the wrapper itself and not by
/// what sits below it.
@Suite("The wire-shaped road (test support)")
struct WireShapedTransportTests {
    /// Answers both roads with one row exactly as it was given, so a value
    /// that changed shape was changed above it.
    private struct HandsBackUntouched: SyncTransport {
        let item: SyncPulledRow

        func push(
            _ batch: [SyncRow], activeKeyID: String, keyProof: SyncKeyProof
        ) async throws -> [SyncPushOutcome] {
            batch.map { _ in .rejected(current: item) }
        }
        func pull(
            since: Int64, limit: Int, activeKeyID: String, keyProof: SyncKeyProof, deviceID: String?
        ) async throws -> [SyncPulledRow] { [item] }
        func schemaVersion() async throws -> Int { SyncSchema.lockstepVersion }
        func fetchChallenges(_ count: Int) async throws -> [String] { [] }
        func enrollKeyProof(legacyProof: String, macKey: String, activeKeyID: String) async throws {}
    }

    private let proof = SyncKeyProof(challenge: "nonce", proof: "proof")

    /// The one row on both roads: a refused upload's current row and a
    /// downloaded row. Only the whole-valued REAL (and the negative zero a
    /// canvas position can hold) changes its shape; every value stands.
    @Test func aWholeValuedRealComesBackAsAnIntegerOnBothRoads() async throws {
        let columns: [String: SyncValue] = [
            "churn_accumulator": .real(5), "x": .real(-0.0), "y": .real(12.625),
            "baseline_length": .integer(24), "title": .text("5"), "deleted_at": .null,
        ]
        let row = SyncRow(table: "container", rowID: "n", columns: columns, syncVersion: 2)
        let below = HandsBackUntouched(item: SyncPulledRow(row: row, serverSeq: 7))
        let wire = WireShapedTransport(below)

        let outcomes = try await wire.push([row], activeKeyID: "k", keyProof: proof)
        guard case .rejected(let current?) = outcomes.first else {
            Issue.record("the refused upload lost its current row"); return
        }
        let pulled = try await wire.pull(since: 0, limit: 1, activeKeyID: "k", keyProof: proof, deviceID: nil)

        var expected = columns
        expected["churn_accumulator"] = .integer(5)
        expected["x"] = .integer(0)
        for (road, arrived) in [("the refused upload", current), ("the download", try #require(pulled.first))] {
            #expect(arrived.row.columns == expected, "\(road)")
            #expect(arrived.row.columns != columns, "\(road): the same row reads unequal column by column")
            #expect(arrived.row.syncVersion == 2 && arrived.serverSeq == 7, "\(road)")
        }
    }

    /// The fake server alone already answers in the wire's numbers: it passes
    /// each accepted row through JSON as it stores it, so its refused row and
    /// its downloaded row carry the integer the device sent as a REAL.
    @Test func theFakeServerStoresTheNumbersTheWireWouldCarry() async throws {
        let server = FakeSyncServer()
        let client = try SyncClient(name: "A", prefix: "AA", transport: server)
        let note = try client.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        let held = try #require(try client.syncRow("container", note))
        #expect(held.columns["churn_accumulator"] == .real(0), "the store holds a REAL")
        _ = try await client.push()

        let answer = try await server.push(
            [try SyncTestKeys.sealedForWire(held)], activeKeyID: SyncTestKeys.corpusKeyID,
            keyProof: server.mintProof(rpc: "sync_push"))
        guard case .rejected(let current?) = answer.first else {
            Issue.record("a stale base was not refused with the current row"); return
        }
        #expect(current.row.columns["churn_accumulator"] == .integer(0))
        let window = try await server.pull(
            since: 0, limit: 200, activeKeyID: SyncTestKeys.corpusKeyID,
            keyProof: server.mintProof(rpc: "sync_pull"), deviceID: nil)
        let pulled = try #require(window.first { $0.row.rowID == note })
        #expect(pulled.row.columns["churn_accumulator"] == .integer(0))
    }
}

extension SyncClient {
    /// One row as this device would send it.
    func syncRow(_ table: String, _ id: String) throws -> SyncRow? {
        guard let registered = SyncSchema.table(named: table) else { return nil }
        return try db.read { try SyncRow.fetch($0, table: registered, rowID: id) }
    }
}
