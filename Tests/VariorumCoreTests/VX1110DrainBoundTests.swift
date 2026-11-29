//
//  VX1110DrainBoundTests.swift
//  VariorumCoreTests
//
//  VX-1110 Unit A, A3 — the drain bounded (notes/plans/vx-1110/batch-a3.md; the ruling is
//  notes/plans/fixes/vx-1110-mac-always-syncing.md, "A3 — RULED" items 1, 3, 4, 6, 8 as amended by
//  "A3 — RE-RULED").
//
//  The mechanism (traced): `PurgeJanitor.sweep` purged every eligible family it collected in ONE
//  pass — one server call and one local write each — so the day the horizon moves (E-8's dated
//  steps, or her cursor rows removed at once) the first round after it is many minutes long. The
//  bound: at most 16 families purged a transported sweep, stopping BETWEEN families in TODAY's
//  collection order; the next sweep re-collects the rest in the same order. A family's outcome
//  depends on what was purged before it (batch-a3.md, E1–E4), so the order is never changed and a
//  drain run to quiescence ends exactly where today's unbounded sweep ends (V-1 for A3).
//

import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// MARK: - Shared instruments (the reconciliation pins use them too)

/// A fixed-horizon purge transport: the lockstep marker, fresh nonces, a horizon, a settable ledger
/// page answered `since`-filtered as the server does (entries above the caller's scan point), and
/// every `executePurge` recorded, each granted the next seq.
actor VX1110RecordingPurgeTransport: SyncTransport, SyncPurgeTransport {
    let horizon: Int64
    private(set) var executed: [[SyncPurgeTarget]] = []
    private(set) var ledgerCalls = 0
    private var entries: [SyncPurgedRecord] = []
    private var granted: Int64

    init(horizon: Int64, firstGrantedSeq: Int64 = 5_000) {
        self.horizon = horizon
        self.granted = firstGrantedSeq - 1
    }

    func setLedger(_ entries: [SyncPurgedRecord]) { self.entries = entries }

    func schemaVersion() async throws -> Int { SyncSchema.lockstepVersion }
    func fetchChallenges(_ count: Int) async throws -> [String] {
        (0..<count).map { _ in Data((0..<32).map { _ in UInt8.random(in: 0...255) }).base64EncodedString() }
    }
    func enrollKeyProof(legacyProof: String, macKey: String, activeKeyID: String) async throws {}
    func push(_ batch: [SyncRow], activeKeyID: String, keyProof: SyncKeyProof) async throws -> [SyncPushOutcome] { [] }
    func pull(
        since: Int64, limit: Int, activeKeyID: String, keyProof: SyncKeyProof, deviceID: String?
    ) async throws -> [SyncPulledRow] { [] }
    func syncHorizon(activeKeyID: String, keyProof: SyncKeyProof) async throws -> Int64 { horizon }
    func purgeLedger(since: Int64, activeKeyID: String, keyProof: SyncKeyProof) async throws -> SyncPurgeLedgerPage {
        ledgerCalls += 1
        return SyncPurgeLedgerPage(floor: 0, entries: entries.filter { $0.purgedSeq > since })
    }
    func executePurge(_ rows: [SyncPurgeTarget], activeKeyID: String, keyProof: SyncKeyProof) async throws -> Int64 {
        executed.append(rows)
        granted += 1
        return granted
    }
}

/// Every synced row plus the local sync bookkeeping, as text: "the store ends the same" made checkable.
/// The outbox is compared by membership: its `queued_at` is the capture trigger's own SQLite clock,
/// which no date dependency holds constant.
func vx1110StoreDump(_ db: AppDatabase) throws -> [String] {
    try db.read { db in
        var lines: [String] = []
        for table in SyncSchema.tables {
            for row in try Row.fetchAll(db, sql: "SELECT * FROM \(table.name) ORDER BY \(table.primaryKey)") {
                lines.append("\(table.name) \(row)")
            }
        }
        for local in [
            "* FROM sync_row_seq ORDER BY table_name, row_id",
            "table_name, row_id FROM sync_outbox ORDER BY table_name, row_id",
            "* FROM sync_state ORDER BY key",
        ] {
            for row in try Row.fetchAll(db, sql: "SELECT \(local)") { lines.append("\(local) \(row)") }
        }
        return lines
    }
}

/// Every deletion event moved to its own old stamp (2026-05-01 onward, one second apart, order kept)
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

/// Quiescent and fully synced: every synced row published at or below `horizon`, the cursor far
/// ahead, the outbox empty.
func vx1110LaySeqs(_ db: AppDatabase, horizon: Int64) throws {
    try db.write { db in
        try db.execute(sql: "DELETE FROM sync_row_seq")
        for table in SyncSchema.tables {
            try db.execute(sql: """
                INSERT INTO sync_row_seq (table_name, row_id, server_seq)
                SELECT '\(table.name)', \(table.primaryKey), 1 + (rowid % \(horizon)) FROM \(table.name)
                """)
        }
        try db.execute(
            sql: "INSERT OR REPLACE INTO sync_state (key, value) VALUES ('last_server_seq', ?)",
            arguments: [String(horizon * 10)])
        try db.execute(sql: "DELETE FROM sync_outbox")
    }
}

// MARK: - The pins

@Suite("VX-1110 A3 — a transported sweep purges at most 16 families, in today's order")
struct VX1110DrainBoundTests {
    static let horizon: Int64 = 1_000
    static let bound = 16

    private static func sweep(_ janitor: PurgeJanitor) async throws -> PurgeJanitor.SweepReport {
        try await withDependencies { $0.date = .constant(harnessNow) } operation: {
            try await janitor.sweep()
        }
    }

    /// Sweeps until one purges nothing and leaves nothing.
    private static func drain(_ janitor: PurgeJanitor) async throws -> [PurgeJanitor.SweepReport] {
        var reports: [PurgeJanitor.SweepReport] = []
        for _ in 0..<12 {
            let report = try await sweep(janitor)
            reports.append(report)
            if report.familiesPurged == 0 && report.rootsLeftForNextSweep == 0 { break }
        }
        return reports
    }

    /// **P3-1 — RED ON OLD.** 2N+3 = 35 eligible lone-block families (30 synced, 5 local-only) and a
    /// take with prunable quiet history. One sweep purges exactly 16, calls the mirror 16 times,
    /// reports the 19 it did not reach, leaves each of them whole, and mints no pruning intent; the
    /// next two take 16 and 3, and only the last, which ran to the end, prunes.
    @Test func oneSweepPurgesAtMostTheBoundAndLeavesTheRestWhole() async throws {
        try await withOperationsAsync { ops, db in
            let home = try ops.createPost(title: "home", profile: .generic)
            _ = try ops.seedBlock(in: home.id, text: "Stays.")
            let kept = try ops.seedBlock(in: home.id, text: "Kept, with a long quiet history.")
            for index in 0..<12 { _ = try ops.commit(kept.variant.id, message: "sp\(index)") }
            try await db.write { db in
                try db.execute(
                    sql: "UPDATE commit_point SET kind = 'auto', created_at = '2026-01-01T00:00:00.000Z' WHERE variant_id = ?",
                    arguments: [kept.variant.id])
            }
            var synced: [String] = []
            for index in 0..<30 {
                let made = try ops.seedBlock(in: home.id, text: "Synced and deleted \(index).")
                try ops.deleteBlock(made.block.id)
                synced.append(made.block.id)
            }
            try vx1110LaySeqs(db, horizon: Self.horizon)
            // Five more, minted after the seqs were laid: the server never saw any row of them.
            let other = try ops.createPost(title: "never synced", profile: .generic)
            var local: [String] = []
            for index in 0..<5 {
                let made = try ops.seedBlock(in: other.id, text: "Local and deleted \(index).")
                try ops.deleteBlock(made.block.id)
                local.append(made.block.id)
            }
            try vx1110Backdate(db)
            try db.clearOutbox()
            let roots = synced + local
            let transport = VX1110RecordingPurgeTransport(horizon: Self.horizon)
            let janitor = PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider())

            let first = try await Self.sweep(janitor)

            #expect(first.familiesPurged == Self.bound, "one sweep purges at most the bound")
            #expect(await transport.executed.count == Self.bound, "…and calls the mirror once per purged family")
            #expect(first.rootsLeftForNextSweep == roots.count - Self.bound, "the roots not reached are reported")
            #expect(first.pruneIntentsMinted == 0, "a sweep stopped at the bound runs no pruning")
            let standing = try roots.filter { try db.fetchInt("SELECT COUNT(*) FROM block WHERE id = ?", [$0]) == 1 }
            #expect(standing.count == roots.count - Self.bound)
            for blockID in standing {
                let takes = try db.fetchInt("SELECT COUNT(*) FROM variant WHERE block_id = ?", [blockID])
                let placements = try db.fetchInt("SELECT COUNT(*) FROM container_block WHERE block_id = ?", [blockID])
                #expect(takes == 1 && placements == 1, "an unreached family stands whole")
            }

            let second = try await Self.sweep(janitor)
            let third = try await Self.sweep(janitor)
            #expect(second.familiesPurged == Self.bound && third.familiesPurged == 3)
            #expect(second.rootsLeftForNextSweep == 3 && third.rootsLeftForNextSweep == 0)
            #expect(second.pruneIntentsMinted == 0)
            #expect(third.pruneIntentsMinted > 0, "the sweep that ran to the end prunes")
            #expect(await transport.executed.count == 30, "every synced family went through the mirror, once")
            #expect(try roots.allSatisfy { try db.fetchInt("SELECT COUNT(*) FROM block WHERE id = ?", [$0]) == 0 })
        }
    }

    /// The parity world: E1's shape (a block deleted from a note, then the note deleted — the note's
    /// purge re-dirties the block, so today's drain leaves it deferred), deleted notes, books, lone
    /// blocks and takes, and a note with a member written after the horizon (deferred).
    private struct ParityWorld {
        var e1Note = ""
        var e1Block = ""
        var late = ""
        var eligible: [SyncPurgeTarget] = []

        static func build(_ ops: Operations, _ db: AppDatabase) throws -> ParityWorld {
            var world = ParityWorld()
            let home = try ops.createPost(title: "home", profile: .generic)
            _ = try ops.seedBlock(in: home.id, text: "Stays.")
            let e1 = try ops.createPost(title: "a note losing a block, then itself", profile: .generic)
            _ = try ops.seedBlock(in: e1.id, text: "Stays with the note.")
            let b = try ops.seedBlock(in: e1.id, text: "Deleted first, alone.")
            try ops.deleteBlock(b.block.id)
            try ops.deleteContainer(e1.id)
            world.e1Note = e1.id
            world.e1Block = b.block.id
            world.eligible.append(SyncPurgeTarget(table: "container", rowID: e1.id))
            for index in 0..<2 {
                let note = try ops.createPost(title: "doomed note \(index)", profile: .generic)
                _ = try ops.seedBlock(in: note.id, text: "First words \(index).")
                _ = try ops.seedBlock(in: note.id, text: "Second words \(index).")
                try ops.deleteContainer(note.id)
                world.eligible.append(SyncPurgeTarget(table: "container", rowID: note.id))
                let book = try ops.createReading(name: "doomed book \(index)", kind: .book)
                _ = try ops.deleteReading(book.id)
                world.eligible.append(SyncPurgeTarget(table: "reading", rowID: book.id))
                let fanned = try ops.seedBlock(in: home.id, text: "A fanned block \(index).")
                let spare = try ops.branchVariant(fanned.block.id, from: fanned.variant.id)
                try ops.deleteVariant(spare.id)
                world.eligible.append(SyncPurgeTarget(table: "variant", rowID: spare.id))
            }
            for index in 0..<30 {
                let made = try ops.seedBlock(in: home.id, text: "A lone block \(index).")
                try ops.deleteBlock(made.block.id)
                world.eligible.append(SyncPurgeTarget(table: "block", rowID: made.block.id))
            }
            let late = try ops.createPost(title: "a member written late", profile: .generic)
            let lateBlock = try ops.seedBlock(in: late.id, text: "Written late.")
            try ops.deleteContainer(late.id)
            world.late = late.id
            try vx1110Backdate(db)
            try vx1110LaySeqs(db, horizon: VX1110DrainBoundTests.horizon)
            try db.write { db in
                try db.execute(
                    sql: "UPDATE sync_row_seq SET server_seq = ? WHERE table_name = 'variant' AND row_id = ?",
                    arguments: [VX1110DrainBoundTests.horizon + 7, lateBlock.variant.id])
            }
            return world
        }
    }

    private struct Drained {
        var dump: [String]
        var executed: [[SyncPurgeTarget]]
        var purgedPerSweep: [Int]
        var world: ParityWorld
        var facts: (e1NoteGone: Bool, e1BlockStands: Bool, e1BlockOwesAPush: Bool, lateStands: Bool, eligibleGone: Bool)
    }

    private static func drainTwin(bounded: Bool) async throws -> Drained {
        try await withOperationsAsync { ops, db in
            let world = try ParityWorld.build(ops, db)
            let transport = VX1110RecordingPurgeTransport(horizon: horizon)
            var janitor = PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider())
            if !bounded { janitor.familiesPerSweep = .max }
            let reports = try await drain(janitor)
            let others = world.eligible.filter { $0.rowID != world.e1Note }
            return Drained(
                dump: try vx1110StoreDump(db), executed: await transport.executed,
                purgedPerSweep: reports.map(\.familiesPurged), world: world,
                facts: (
                    try db.fetchInt("SELECT COUNT(*) FROM container WHERE id = ?", [world.e1Note]) == 0,
                    try db.fetchInt("SELECT COUNT(*) FROM block WHERE id = ?", [world.e1Block]) == 1,
                    try db.outboxContains("block", world.e1Block),
                    try db.fetchInt("SELECT COUNT(*) FROM container WHERE id = ?", [world.late]) == 1,
                    try others.allSatisfy {
                        try db.fetchInt("SELECT COUNT(*) FROM \($0.table) WHERE id = ?", [$0.rowID]) == 0
                    }))
        }
    }

    /// **P3-2 — drain parity against today's code (green on both sides; its teeth: any change of the
    /// order reds E1's facts).** Twin stores, a constant clock: one drained by unbounded sweeps, one
    /// by bounded sweeps, each to quiescence, end byte-identical with identical mirror calls in the
    /// identical order — and both end where TODAY's drain ends on E1's shape: the note purged, its
    /// earlier-deleted block left deferred and owing the push the note's purge gave it.
    @Test func aBoundedDrainEndsWhereTodaysUnboundedDrainEnds() async throws {
        let unbounded = try await Self.drainTwin(bounded: false)
        let bounded = try await Self.drainTwin(bounded: true)
        print("VX1110-P3-2 purged per sweep: unbounded \(unbounded.purgedPerSweep) · bounded \(bounded.purgedPerSweep)")
        #expect(bounded.world.eligible.count > 2 * Self.bound, "non-vacuous: the drain needs three bounded sweeps")
        if bounded.dump != unbounded.dump {
            let a = Set(bounded.dump), b = Set(unbounded.dump)
            for line in a.subtracting(b).sorted().prefix(6) { print("VX1110-DIFF bounded-only \(line.prefix(300))") }
            for line in b.subtracting(a).sorted().prefix(6) { print("VX1110-DIFF unbounded-only \(line.prefix(300))") }
        }
        #expect(bounded.dump == unbounded.dump, "the stores end byte-identical")
        #expect(bounded.executed == unbounded.executed, "the same mirror purges, in the same order")
        for drained in [unbounded, bounded] {
            #expect(drained.facts.e1NoteGone, "E1's note purges")
            #expect(drained.facts.e1BlockStands, "today's order: E1's block is left, deferred")
            #expect(drained.facts.e1BlockOwesAPush, "…owing the push the note's purge gave it")
            #expect(drained.facts.lateStands, "the family with a late member waits")
            #expect(drained.facts.eligibleGone, "every other eligible family purges")
        }
    }

    /// **P3-3 — deferred and stale families never spend the bound (green on both sides; its teeth:
    /// counting every judged family against the bound reds it).** Two stale intent roots (the intent
    /// arm, first) and two notes with a late member (the container arm, before blocks) stand ahead of
    /// exactly 16 eligible lone blocks: one sweep still purges all 16 and leaves nothing.
    @Test func deferredAndStaleFamiliesNeverSpendTheBound() async throws {
        try await withOperationsAsync { ops, db in
            let home = try ops.createPost(title: "home", profile: .generic)
            _ = try ops.seedBlock(in: home.id, text: "Stays.")
            var revived: [String] = []
            for index in 0..<2 {
                let made = try ops.seedBlock(in: home.id, text: "Deleted, asked for, put back \(index).")
                try ops.deleteBlock(made.block.id)
                revived.append(made.block.id)
            }
            _ = try ops.requestPurge(revived.map { SyncPurgeTarget(table: "block", rowID: $0) })
            var lateTakes: [String] = []
            for index in 0..<2 {
                let note = try ops.createPost(title: "late member \(index)", profile: .generic)
                lateTakes.append(try ops.seedBlock(in: note.id, text: "Written late \(index).").variant.id)
                try ops.deleteContainer(note.id)
            }
            var eligible: [String] = []
            for index in 0..<Self.bound {
                let made = try ops.seedBlock(in: home.id, text: "Eligible \(index).")
                try ops.deleteBlock(made.block.id)
                eligible.append(made.block.id)
            }
            try vx1110Backdate(db)
            try vx1110LaySeqs(db, horizon: Self.horizon)
            let late = lateTakes
            let putBack = revived
            try await db.write { db in
                for take in late {
                    try db.execute(
                        sql: "UPDATE sync_row_seq SET server_seq = ? WHERE table_name = 'variant' AND row_id = ?",
                        arguments: [Self.horizon + 7, take])
                }
                // Put back on the exact stamp (block, takes, placement) WITHOUT voiding the intents —
                // the revival `PurgeConvergenceTests` 10c models.
                for blockID in putBack {
                    let stamp = try String.fetchOne(
                        db, sql: "SELECT deleted_at FROM block WHERE id = ?", arguments: [blockID])!
                    for table in SyncSchema.tables where table.hasTombstone && table.name != "purge_intent" {
                        try db.execute(sql: "UPDATE \(table.name) SET deleted_at = NULL WHERE deleted_at = ?",
                                       arguments: [stamp])
                    }
                }
                try db.execute(sql: "DELETE FROM sync_outbox")
            }
            let transport = VX1110RecordingPurgeTransport(horizon: Self.horizon)

            let report = try await Self.sweep(PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider()))

            print("VX1110-P3-3 report \(report)")
            #expect(report.staleIntentsCompleted == 2, "the two stale intents complete")
            #expect(report.familiesDeferred >= 2, "the two late-member notes defer")
            #expect(report.familiesPurged == Self.bound, "all sixteen eligible families still purge")
            #expect(report.rootsLeftForNextSweep == 0)
            #expect(try eligible.allSatisfy { try db.fetchInt("SELECT COUNT(*) FROM block WHERE id = ?", [$0]) == 0 })
        }
    }
}
