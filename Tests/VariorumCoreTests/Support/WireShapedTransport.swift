import Foundation
@testable import VariorumCore

/// The real wire's JSON coding, laid over any in-process transport: a pushed
/// batch, the outcomes that answer it and a pulled window each pass through
/// JSON as `SupabaseTransport`'s own wire types (`PushItem`, `PushResult`,
/// `PulledItem`), so the engine above it reads a row exactly as production's
/// does.
///
/// What it changes is a number's shape, never its value: `SyncValue` decodes
/// a whole number as `.integer`, so a whole-valued REAL column (the note's
/// `churn_accumulator`, the canvas's `x` and `y`) leaves the device as
/// `.real(5)` and comes back as `.integer(5)`. A rule that compares a row the
/// server hands back with a row this device holds meets the two spellings.
///
/// `FakeSyncServer` stores every row through the same value coding, so its
/// own answers already carry the wire's numbers; this wrapper makes a pin's
/// road rest on the real transport's types instead of on that detail of the
/// fake. Errors from the transport below pass through untouched, so it goes
/// OVER a `FaultInjectingTransport`.
struct WireShapedTransport: SyncTransport {
    let inner: any SyncTransport

    init(_ inner: any SyncTransport) { self.inner = inner }

    func push(
        _ batch: [SyncRow], activeKeyID: String, keyProof: SyncKeyProof
    ) async throws -> [SyncPushOutcome] {
        let sent = try overTheWire(batch.map(PushItem.init(row:))).map {
            SyncRow(table: $0.table, rowID: $0.rowID, columns: $0.columns, syncVersion: $0.baseVersion)
        }
        let outcomes = try await inner.push(sent, activeKeyID: activeKeyID, keyProof: keyProof)
        return try overTheWire(outcomes.map(Self.result(for:))).map { try $0.outcome() }
    }

    func pull(
        since: Int64, limit: Int, activeKeyID: String, keyProof: SyncKeyProof, deviceID: String?
    ) async throws -> [SyncPulledRow] {
        let window = try await inner.pull(
            since: since, limit: limit, activeKeyID: activeKeyID, keyProof: keyProof, deviceID: deviceID)
        return try overTheWire(window.map(Self.item(for:))).map(\.pulledRow)
    }

    func schemaVersion() async throws -> Int { try await inner.schemaVersion() }

    func fetchChallenges(_ count: Int) async throws -> [String] {
        try await inner.fetchChallenges(count)
    }

    func enrollKeyProof(legacyProof: String, macKey: String, activeKeyID: String) async throws {
        try await inner.enrollKeyProof(
            legacyProof: legacyProof, macKey: macKey, activeKeyID: activeKeyID)
    }

    private func overTheWire<Wire: Codable>(_ value: Wire) throws -> Wire {
        try JSONDecoder().decode(Wire.self, from: JSONEncoder().encode(value))
    }

    private static func item(for pulled: SyncPulledRow) -> PulledItem {
        PulledItem(
            table: pulled.row.table, rowID: pulled.row.rowID, syncVersion: pulled.row.syncVersion,
            serverSeq: pulled.serverSeq, columns: pulled.row.columns)
    }

    private static func result(for outcome: SyncPushOutcome) -> PushResult {
        switch outcome {
        case .accepted(let newVersion, let serverSeq):
            PushResult(status: "accepted", newVersion: newVersion, serverSeq: serverSeq, current: nil)
        case .rejected(let current):
            PushResult(status: "rejected", newVersion: nil, serverSeq: nil, current: current.map(item(for:)))
        case .purged:
            PushResult(status: "purged", newVersion: nil, serverSeq: nil, current: nil)
        }
    }
}
