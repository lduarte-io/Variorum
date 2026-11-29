//
//  VX1110SweepSkipTests.swift
//  VariorumCoreTests
//
//  VX-1110 Unit A, A1 — the sweep costs nothing for what cannot purge
//  (notes/plans/vx-1110/batch-a.md; the design is the trace notes/plans/vx-1110/
//  trace-1-janitor-cost.md, Q3).
//
//  The mechanism (traced): `PurgeJanitor.collectRoots`' four tombstone arms
//  carried no seq or horizon term, so every 30-day tombstone came back every
//  sweep and was expanded whole and judged, even when its own publication sat
//  above the horizon and the verdict could only be `.deferred` — nothing
//  remembered it, and the next sweep did it again. On her library: 1,391 roots,
//  ~16 s in memory and ~50 s on the encrypted store, every clean round.
//
//  The counter (no production seam — the record's proposal): the in-memory store
//  is ONE `DatabaseQueue` connection, so a GRDB statement trace registered on it
//  sees every statement the sweep runs. An expansion of a root is counted by the
//  statement that opens its kind's expansion, with the root's own id bound; a
//  verdict by its per-row `sync_row_seq` read of the root. The existing
//  `afterFamily` seam (VX-657) is counted beside it. Pin (b) is the positive
//  control that proves the counter sees expansions.
//

import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// MARK: - Instruments

/// A fixed-horizon purge transport: the lockstep marker, a horizon, an empty
/// ledger page (floor 0), fresh nonces; it records every `executePurge`.
private actor FixedHorizonTransport: SyncTransport, SyncPurgeTransport {
    let horizon: Int64
    private(set) var executed: [[SyncPurgeTarget]] = []

    init(horizon: Int64) { self.horizon = horizon }

    func schemaVersion() async throws -> Int { SyncSchema.lockstepVersion }

    func fetchChallenges(_ count: Int) async throws -> [String] {
        (0..<count).map { _ in
            Data((0..<32).map { _ in UInt8.random(in: 0...255) }).base64EncodedString()
        }
    }

    func enrollKeyProof(legacyProof: String, macKey: String, activeKeyID: String) async throws {}

    func push(_ batch: [SyncRow], activeKeyID: String, keyProof: SyncKeyProof) async throws -> [SyncPushOutcome] {
        []
    }

    func pull(
        since: Int64, limit: Int, activeKeyID: String, keyProof: SyncKeyProof, deviceID: String?
    ) async throws -> [SyncPulledRow] { [] }

    func syncHorizon(activeKeyID: String, keyProof: SyncKeyProof) async throws -> Int64 { horizon }

    func purgeLedger(since: Int64, activeKeyID: String, keyProof: SyncKeyProof) async throws -> SyncPurgeLedgerPage {
        SyncPurgeLedgerPage(floor: 0, entries: [])
    }

    func executePurge(_ rows: [SyncPurgeTarget], activeKeyID: String, keyProof: SyncKeyProof) async throws -> Int64 {
        executed.append(rows)
        return 0
    }
}

/// Every statement the store's one connection ran, with its bound values
/// inlined (the trace closure is `@Sendable`, hence the lock).
private final class StatementLog: @unchecked Sendable {
    private let lock = NSLock()
    private var statements: [String] = []
    func append(_ sql: String) { lock.withLock { statements.append(sql) } }
    var all: [String] { lock.withLock { statements } }
}

private func traceStatements(_ db: AppDatabase) throws -> StatementLog {
    let log = StatementLog()
    try db.write { db in
        db.trace { event in
            if case .statement(let statement) = event { log.append(statement.expandedSQL) }
        }
    }
    return log
}

/// How many times this root's own expansion opened: the first statement
/// `PurgeFamily.expand` runs for its kind, bound to its id.
private func expansions(_ log: StatementLog, of root: SyncPurgeTarget) -> Int {
    let opener: String
    switch root.table {
    case "container": opener = "SELECT id FROM lens WHERE container_id = "
    case "reading": opener = "SELECT id FROM reading_section WHERE reading_id = "
    case "block": opener = "SELECT id FROM variant WHERE block_id = "
    case "variant": opener = "SELECT id FROM commit_point WHERE variant_id = "
    default: return -1
    }
    let statement = opener + "'\(root.rowID)'"
    return log.all.filter { $0 == statement }.count
}

/// How many times the verdict read this root's own seq.
private func verdictReads(_ log: StatementLog, of root: SyncPurgeTarget) -> Int {
    let statement = "SELECT server_seq FROM sync_row_seq WHERE table_name = '\(root.table)' AND row_id = '\(root.rowID)'"
    return log.all.filter { $0 == statement }.count
}

/// Every synced row plus the local sync bookkeeping, as text — "the store ends
/// byte-identical" made checkable.
private func storeDump(_ db: AppDatabase) throws -> [String] {
    try db.read { db in
        var lines: [String] = []
        for table in SyncSchema.tables {
            for row in try Row.fetchAll(
                db, sql: "SELECT * FROM \(table.name) ORDER BY \(table.primaryKey)") {
                lines.append("\(table.name) \(row)")
            }
        }
        for local in [
            "sync_row_seq ORDER BY table_name, row_id", "sync_outbox ORDER BY table_name, row_id",
            "sync_state ORDER BY key",
        ] {
            for row in try Row.fetchAll(db, sql: "SELECT * FROM \(local)") {
                lines.append("\(local) \(row)")
            }
        }
        return lines
    }
}

// MARK: - The world

/// A 30-day backlog of every root kind: two deleted notes (two blocks each),
/// two deleted books, two blocks deleted alone from a live note, two takes
/// deleted alone from live blocks — eight roots — plus the live note they came
/// from. Every tombstone is backdated past the window, one old stamp per
/// deletion event so the cascade-victim discriminator (stamp equality) holds.
private struct Backlog {
    var containers: [String] = []
    var readings: [String] = []
    var blocks: [String] = []
    var takes: [String] = []

    var roots: [SyncPurgeTarget] {
        containers.map { SyncPurgeTarget(table: "container", rowID: $0) }
            + readings.map { SyncPurgeTarget(table: "reading", rowID: $0) }
            + blocks.map { SyncPurgeTarget(table: "block", rowID: $0) }
            + takes.map { SyncPurgeTarget(table: "variant", rowID: $0) }
    }

    static func build(_ ops: Operations, _ db: AppDatabase, tag: String = "") throws -> Backlog {
        var backlog = Backlog()
        let home = try ops.createPost(title: "home\(tag)", profile: .generic)
        _ = try ops.seedBlock(in: home.id, text: "A block that stays\(tag).")
        for index in 0..<2 {
            let note = try ops.createPost(title: "doomed note \(index)\(tag)", profile: .generic)
            _ = try ops.seedBlock(in: note.id, text: "First words \(index)\(tag).")
            _ = try ops.seedBlock(in: note.id, text: "Second words \(index)\(tag).")
            try ops.deleteContainer(note.id)
            backlog.containers.append(note.id)
        }
        for index in 0..<2 {
            let book = try ops.createReading(name: "doomed book \(index)\(tag)", kind: .book)
            _ = try ops.deleteReading(book.id)
            backlog.readings.append(book.id)
        }
        for index in 0..<2 {
            let made = try ops.seedBlock(in: home.id, text: "A lone block \(index)\(tag).")
            try ops.deleteBlock(made.block.id)
            backlog.blocks.append(made.block.id)
        }
        for index in 0..<2 {
            let made = try ops.seedBlock(in: home.id, text: "A fanned block \(index)\(tag).")
            let spare = try ops.branchVariant(made.block.id, from: made.variant.id)
            try ops.deleteVariant(spare.id)
            backlog.takes.append(spare.id)
        }
        return backlog
    }
}

/// Moves every deletion event's exact stamp to its own old stamp (2026-05-01
/// onward, one second apart, order kept) across every tombstoned table.
private func backdateEveryDeletion(_ db: AppDatabase) throws {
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
                try db.execute(
                    sql: "UPDATE \(table.name) SET deleted_at = ? WHERE deleted_at = ?",
                    arguments: [old, stamp])
            }
        }
    }
}

/// The device quiescent and fully synced: every synced row carries a seq —
/// tombstoned rows at `dead`'s, every other row at or below the horizon — the
/// cursor at the head, the outbox empty. `nil` for `dead` lays NO seq rows at
/// all (the never-synced store).
private func laySeqs(_ db: AppDatabase, horizon: Int64, dead: String?) throws {
    try db.write { db in
        try db.execute(sql: "DELETE FROM sync_row_seq")
        if let dead {
            for table in SyncSchema.tables {
                let live = "1 + (rowid % \(horizon))"
                let seq = table.hasTombstone
                    ? "CASE WHEN deleted_at IS NOT NULL THEN \(dead) ELSE \(live) END" : live
                try db.execute(sql: """
                    INSERT INTO sync_row_seq (table_name, row_id, server_seq)
                    SELECT '\(table.name)', \(table.primaryKey), \(seq) FROM \(table.name)
                    """)
            }
        }
        try db.execute(
            sql: "INSERT OR REPLACE INTO sync_state (key, value) VALUES ('last_server_seq', ?)",
            arguments: [String(horizon * 10)])
        try db.execute(sql: "DELETE FROM sync_outbox")
    }
}

private enum Road: String, CaseIterable, Sendable {
    case transported, local
}

/// One sweep on the named road, counting `afterFamily` calls.
private func sweep(
    _ road: Road, _ db: AppDatabase, _ transport: FixedHorizonTransport
) async throws -> (purged: Int, deferred: Int?, stale: Int, judged: Int) {
    let judged = LockIsolated(0)
    switch road {
    case .transported:
        let report = try await PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider())
            .sweep(afterFamily: { _ in judged.withValue { $0 += 1 } })
        return (report.familiesPurged, report.familiesDeferred, report.staleIntentsCompleted, judged.value)
    case .local:
        let report = try await LocalPurge(database: db)
            .sweep(afterFamily: { _ in judged.withValue { $0 += 1 } })
        return (report.familiesPurged, nil, report.staleIntentsCompleted, judged.value)
    }
}

// MARK: - The pins

@Suite("VX-1110 A1 — a tombstone whose own publication is above the horizon is never expanded")
struct VX1110SweepSkipTests {
    static let horizon: Int64 = 1_000

    /// **PIN (a) — RED ON OLD.** Eight 30-day roots, two of every kind, each
    /// published above the horizon and named by no intent: the sweep expands
    /// none of them, judges none of them, runs no `afterFamily`, writes nothing,
    /// and (on the transported road) still counts all eight as deferred — the
    /// report's own meaning ("its publication had not crossed the horizon").
    /// On the local road (horizon 0) the same eight, each once accepted by the
    /// server, are left exactly the same way.
    @Test(arguments: Road.allCases)
    fileprivate func anAboveHorizonBacklogIsNeverExpanded(_ road: Road) async throws {
        try await withOperationsAsync { ops, db in
            let backlog = try Backlog.build(ops, db)
            try backdateEveryDeletion(db)
            try laySeqs(db, horizon: Self.horizon, dead: "\(Self.horizon + 1) + rowid")
            let before = try storeDump(db)
            let log = try traceStatements(db)
            let transport = FixedHorizonTransport(horizon: Self.horizon)

            let outcome = try await sweep(road, db, transport)

            #expect(backlog.roots.count == 8)
            for root in backlog.roots {
                #expect(expansions(log, of: root) == 0,
                        "\(road): \(root.table) \(root.rowID) was expanded although it cannot purge")
                #expect(verdictReads(log, of: root) == 0,
                        "\(road): \(root.table) \(root.rowID) was judged although it cannot purge")
            }
            #expect(outcome.judged == 0, "\(road): no root reached expand-and-judge")
            #expect(outcome.purged == 0 && outcome.stale == 0)
            if road == .transported {
                #expect(outcome.deferred == 8, "every waiting root still counts as deferred")
            }
            #expect(await transport.executed.isEmpty)
            #expect(try storeDump(db) == before, "\(road): the store is byte-identical")
        }
    }

    /// **PIN (b) — the boundary, green on both sides (its teeth: the `>=`
    /// mutation reds it).** The same eight roots published AT the horizon are
    /// collected, expanded, judged and purged exactly as before; a ninth root at
    /// the horizon whose member was written later is collected, expanded and
    /// deferred (the root's seq is sufficient for deferral, never necessary).
    @Test func rootsAtOrBelowTheHorizonAreCollectedAndJudgedAsBefore() async throws {
        try await withOperationsAsync { ops, db in
            let backlog = try Backlog.build(ops, db)
            let late = try ops.createPost(title: "a note with a late member", profile: .generic)
            let lateBlock = try ops.seedBlock(in: late.id, text: "Written late.")
            try ops.deleteContainer(late.id)
            try backdateEveryDeletion(db)
            try laySeqs(db, horizon: Self.horizon, dead: "\(Self.horizon) - (rowid % 3)")
            try await db.write { db in
                // Every root published exactly AT the horizon; the late note's
                // one take published above it.
                for root in backlog.roots + [SyncPurgeTarget(table: "container", rowID: late.id)] {
                    try db.execute(
                        sql: "UPDATE sync_row_seq SET server_seq = ? WHERE table_name = ? AND row_id = ?",
                        arguments: [Self.horizon, root.table, root.rowID])
                }
                try db.execute(
                    sql: "UPDATE sync_row_seq SET server_seq = ? WHERE table_name = 'variant' AND row_id = ?",
                    arguments: [Self.horizon + 7, lateBlock.variant.id])
            }
            let log = try traceStatements(db)
            let transport = FixedHorizonTransport(horizon: Self.horizon)

            let outcome = try await sweep(.transported, db, transport)

            for root in backlog.roots {
                #expect(expansions(log, of: root) >= 1, "\(root.table) \(root.rowID) is judged as before")
                #expect(verdictReads(log, of: root) >= 1)
            }
            let lateRoot = SyncPurgeTarget(table: "container", rowID: late.id)
            #expect(expansions(log, of: lateRoot) >= 1, "a root at the horizon with a late member is expanded")
            #expect(outcome.purged == 8, "the eight eligible families purge")
            #expect(outcome.deferred == 1, "the late member defers its family")
            #expect(outcome.judged == 9)
            #expect(await transport.executed.count == 8)
            for root in backlog.roots {
                #expect(try db.fetchInt(
                    "SELECT COUNT(*) FROM \(root.table) WHERE id = ?", [root.rowID]) == 0,
                        "\(root.table) \(root.rowID) is physically gone")
            }
            #expect(try db.fetchInt("SELECT COUNT(*) FROM container WHERE id = ?", [late.id]) == 1)
        }
    }

    /// **PIN (c) — the intent exception, green on both sides (its teeth: dropping
    /// the intent clause reds it).** Two lone blocks above the horizon, each named
    /// by a live intent that was itself published above the horizon — so the
    /// intent arm cannot collect them and only the tombstone arm reaches them.
    /// The first is collected, expanded and deferred, its intent left standing.
    /// The second's take was revived under it (a revival that could not void its
    /// intent — `PurgeConvergenceTests` 10c's idiom): its family reads `.stale`
    /// and the intent completes WITHOUT a purge, so it can never claim a later
    /// re-delete.
    @Test(arguments: Road.allCases)
    fileprivate func anAboveHorizonRootNamedByALiveIntentIsStillJudged(_ road: Road) async throws {
        try await withOperationsAsync { ops, db in
            let home = try ops.createPost(title: "home", profile: .generic)
            let waiting = try ops.seedBlock(in: home.id, text: "Waits for the horizon.")
            let revived = try ops.seedBlock(in: home.id, text: "Its take came back.")
            _ = try ops.seedBlock(in: home.id, text: "Stays.")
            try ops.deleteBlock(waiting.block.id)
            try ops.deleteBlock(revived.block.id)
            try backdateEveryDeletion(db)
            _ = try ops.requestPurge([
                SyncPurgeTarget(table: "block", rowID: waiting.block.id),
                SyncPurgeTarget(table: "block", rowID: revived.block.id),
            ])
            try laySeqs(db, horizon: Self.horizon, dead: "\(Self.horizon + 1) + rowid")
            try await db.write { db in
                try db.execute(
                    sql: "UPDATE sync_row_seq SET server_seq = ? WHERE table_name = 'purge_intent'",
                    arguments: [Self.horizon + 500])
                try db.execute(
                    sql: "UPDATE variant SET deleted_at = NULL WHERE id = ?",
                    arguments: [revived.variant.id])
                try db.execute(sql: "DELETE FROM sync_outbox")
            }
            let log = try traceStatements(db)
            let transport = FixedHorizonTransport(horizon: Self.horizon)

            let outcome = try await sweep(road, db, transport)

            let waitingRoot = SyncPurgeTarget(table: "block", rowID: waiting.block.id)
            let revivedRoot = SyncPurgeTarget(table: "block", rowID: revived.block.id)
            #expect(expansions(log, of: waitingRoot) >= 1, "\(road): an intent-named root is still collected")
            #expect(expansions(log, of: revivedRoot) >= 1, "\(road): an intent-named root is still collected")
            #expect(outcome.purged == 0)
            #expect(outcome.stale == 1, "\(road): the revived family's intent completes as stale")
            func liveIntents(_ blockID: String) throws -> Int? {
                try db.fetchInt(
                    "SELECT COUNT(*) FROM purge_intent WHERE table_name = 'block' AND row_id = ? AND deleted_at IS NULL",
                    [blockID])
            }
            #expect(try liveIntents(waiting.block.id) == 1, "\(road): the waiting family's intent stands")
            #expect(try liveIntents(revived.block.id) == 0,
                    "\(road): no live intent is left to claim a later re-delete")
            #expect(try db.fetchInt("SELECT COUNT(*) FROM block WHERE id IN (?, ?)",
                                    [waiting.block.id, revived.block.id]) == 2, "\(road): nothing purged")
            #expect(await transport.executed.isEmpty)
        }
    }

    /// **PIN (d) — the local-only families, green on both sides (its teeth:
    /// reading an absent seq as above the horizon reds it).** The same eight
    /// roots with NO `sync_row_seq` row anywhere — the server never saw any of
    /// it — purge locally on both roads, with no mirror call.
    @Test(arguments: Road.allCases)
    fileprivate func localOnlyFamiliesPurgeAsBefore(_ road: Road) async throws {
        try await withOperationsAsync { ops, db in
            let backlog = try Backlog.build(ops, db)
            try backdateEveryDeletion(db)
            try laySeqs(db, horizon: Self.horizon, dead: nil)
            let transport = FixedHorizonTransport(horizon: Self.horizon)

            let outcome = try await sweep(road, db, transport)

            #expect(outcome.purged == 8, "\(road): every local-only family purges")
            #expect(await transport.executed.isEmpty, "\(road): no mirror contact")
            for root in backlog.roots {
                #expect(try db.fetchInt(
                    "SELECT COUNT(*) FROM \(root.table) WHERE id = ?", [root.rowID]) == 0,
                        "\(road): \(root.table) \(root.rowID) is physically gone")
            }
        }
    }
}
