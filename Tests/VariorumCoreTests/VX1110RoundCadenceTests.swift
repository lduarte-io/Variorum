//
//  VX1110RoundCadenceTests.swift
//  VariorumCoreTests
//
//  VX-1110 Unit B, B1 — the sweep leaves every round and the "Syncing" span
//  (notes/plans/vx-1110/batch-b.md; the brief is notes/plans/fixes/vx-1110-mac-always-syncing.md, "The brief —
//  UNIT B").
//
//  The mechanism (traced): `SyncScheduler.runOneRound` held `status.isSyncing` true across the ledger pre-pass, the
//  pull, the push AND `janitor.sweep()`, which ran after EVERY clean round — so the row read "Syncing" through the
//  whole cleanup, every round (T2 §4, E-9). The fix: the round is over, and published, before any sweep starts; the
//  sweep still runs inside the scheduler's serialized loop, and only when the cadence (P-1110-1) says it is due —
//  the first clean round of a chain, an hour since the last sweep, the live purge intents changed, or the last sweep
//  left roots (A3). A cancelled ledger pre-pass now ends the round before the pull.
//

import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// MARK: - The instrument

/// Every call a round makes, by RPC name, in order — forwarded to the fake server. Any call can be held at a gate
/// (so a test can look at the status while it waits) or armed to fail once.
actor VX1110RoundLog: SyncTransport, SyncPurgeTransport {
    private let server: FakeSyncServer
    private(set) var calls: [String] = []
    private var gates: Set<String> = []
    private var parked: [String: [CheckedContinuation<Void, Never>]] = [:]
    private var arrivals: [String: [CheckedContinuation<Void, Never>]] = [:]
    private var faults: [String: any Error] = [:]

    init(server: FakeSyncServer) {
        self.server = server
    }

    func clearCalls() { calls = [] }
    func closeGate(_ rpc: String) { gates.insert(rpc) }
    func openGate(_ rpc: String) {
        gates.remove(rpc)
        let waiting = parked.removeValue(forKey: rpc) ?? []
        for continuation in waiting { continuation.resume() }
    }
    func failNext(_ rpc: String, with error: any Error) { faults[rpc] = error }

    /// Suspends until a call named `rpc` is held at its closed gate.
    func awaitParked(_ rpc: String) async {
        if !(parked[rpc] ?? []).isEmpty { return }
        await withCheckedContinuation { arrivals[rpc, default: []].append($0) }
    }

    private func enter(_ rpc: String) async throws {
        calls.append(rpc)
        if let fault = faults.removeValue(forKey: rpc) { throw fault }
        if gates.contains(rpc) {
            await withCheckedContinuation { continuation in
                parked[rpc, default: []].append(continuation)
                let waiting = arrivals.removeValue(forKey: rpc) ?? []
                for arrival in waiting { arrival.resume() }
            }
        }
    }

    func schemaVersion() async throws -> Int {
        try await enter("schema")
        return await server.schemaVersion()
    }
    func fetchChallenges(_ count: Int) async throws -> [String] {
        try await enter("challenge")
        return try await server.fetchChallenges(count)
    }
    func enrollKeyProof(legacyProof: String, macKey: String, activeKeyID: String) async throws {
        try await enter("enroll")
        try await server.enrollKeyProof(legacyProof: legacyProof, macKey: macKey, activeKeyID: activeKeyID)
    }
    func push(_ batch: [SyncRow], activeKeyID: String, keyProof: SyncKeyProof) async throws -> [SyncPushOutcome] {
        try await enter("push")
        return try await server.push(batch, activeKeyID: activeKeyID, keyProof: keyProof)
    }
    func pull(
        since: Int64, limit: Int, activeKeyID: String, keyProof: SyncKeyProof, deviceID: String?
    ) async throws -> [SyncPulledRow] {
        try await enter("pull")
        return try await server.pull(
            since: since, limit: limit, activeKeyID: activeKeyID, keyProof: keyProof, deviceID: deviceID)
    }
    func syncHorizon(activeKeyID: String, keyProof: SyncKeyProof) async throws -> Int64 {
        try await enter("horizon")
        return try await server.syncHorizon(activeKeyID: activeKeyID, keyProof: keyProof)
    }
    func purgeLedger(since: Int64, activeKeyID: String, keyProof: SyncKeyProof) async throws -> SyncPurgeLedgerPage {
        try await enter("ledger")
        return try await server.purgeLedger(since: since, activeKeyID: activeKeyID, keyProof: keyProof)
    }
    func executePurge(_ rows: [SyncPurgeTarget], activeKeyID: String, keyProof: SyncKeyProof) async throws -> Int64 {
        try await enter("execute")
        return try await server.executePurge(rows, activeKeyID: activeKeyID, keyProof: keyProof)
    }
}

/// A server fault the sweep meets (anything but the offline class).
struct VX1110SweepFault: Error, CustomStringConvertible {
    var description: String { "the horizon call failed (a test fault)" }
}

/// One device, its scheduler over the logging transport, and the scheduler's controlled clock.
struct VX1110RoundWorld {
    let server: FakeSyncServer
    let log: VX1110RoundLog
    let a: SyncClient
    let scheduler: SyncScheduler
    let clock: LockIsolated<Date>

    init() throws {
        server = FakeSyncServer()
        log = VX1110RoundLog(server: server)
        a = try SyncClient(name: "A", prefix: "AA", transport: log)
        scheduler = SyncScheduler(
            engine: a.engine(), janitor: PurgeJanitor(transport: log, keyProvider: a.keyProvider))
        clock = LockIsolated(harnessNow)
    }

    /// The same device and server with a fresh scheduler built from the client as it now stands (its account
    /// binding, its keys).
    init(reusing world: VX1110RoundWorld) {
        server = world.server
        log = world.log
        a = world.a
        scheduler = SyncScheduler(
            engine: a.engine(), janitor: PurgeJanitor(transport: log, keyProvider: a.keyProvider))
        clock = world.clock
    }

    /// One trigger under the device's world, the scheduler's clock bound to `clock` (no wait).
    func trigger() async throws {
        let clock = clock
        let scheduler = scheduler
        try await a.withAsync { _ in
            await withDependencies {
                $0.date = DateGenerator { clock.value }
            } operation: {
                await scheduler.trigger()
            }
        }
    }

    /// One scheduled round, run to the scheduler's idle.
    func round() async throws {
        try await trigger()
        await scheduler.awaitIdle()
    }

    /// One raw engine round with no janitor (push, pull, pull): the second pull's first window reports the advanced
    /// cursor, which is what the fake server's horizon reads (the PurgeConvergenceTests idiom). It moves no cadence.
    func settle() async throws {
        try await a.push()
        try await a.pull()
        try await a.pull()
    }

    func callCount(_ rpc: String) async -> Int {
        await log.calls.filter { $0 == rpc }.count
    }

    func blockStands(_ id: String) throws -> Bool {
        try a.db.fetchInt("SELECT COUNT(*) FROM block WHERE id = ?", [id]) == 1
    }

    /// `count` blocks deleted alone from one live note (block-arm roots), each family whole.
    func deleteLoneBlocks(_ count: Int, title: String = "home") throws -> [String] {
        try a.with { ops, _ in
            let home = try ops.createPost(title: title, profile: .generic)
            _ = try ops.seedBlock(in: home.id, text: "Stays.")
            var ids: [String] = []
            for index in 0..<count {
                let made = try ops.seedBlock(in: home.id, text: "Doomed \(index).")
                try ops.deleteBlock(made.block.id)
                ids.append(made.block.id)
            }
            return ids
        }
    }

    /// `count` lone blocks deleted 30+ days ago, published and seen at the horizon: eligible at the next sweep.
    func eligibleLoneBlocks(_ count: Int) async throws -> [String] {
        let ids = try deleteLoneBlocks(count)
        try vx1110Backdate(a.db)
        try await settle()
        return ids
    }
}

// MARK: - The pins

@Suite("VX-1110 B1 — the sweep runs after the round is over, on a cadence", .serialized)
struct VX1110RoundCadenceTests {
    /// **B1-1 — RED ON OLD.** A clean round is OVER, and the status says so (not syncing, counted, stamped), while
    /// the sweep it is followed by is still running. Today the sweep ran inside `isSyncing`: the row read "Syncing"
    /// through the whole cleanup.
    @Test func aCleanRoundReadsOverWhileItsSweepStillRuns() async throws {
        let world = try VX1110RoundWorld()
        await world.log.closeGate("horizon")
        try await world.trigger()
        await world.log.awaitParked("horizon")

        let during = await world.scheduler.status
        #expect(during.isSyncing == false, "the round is over before its sweep")
        #expect(during.roundsCompleted == 1, "and counted")
        #expect(during.lastSuccessAt != nil, "and stamped")
        #expect(during.lastError == nil)

        await world.log.openGate("horizon")
        await world.scheduler.awaitIdle()
        let after = await world.scheduler.status
        #expect(after.isSyncing == false && after.roundsCompleted == 1, "the sweep counts no round of its own")
        #expect(await world.callCount("horizon") == 1, "the first clean round of a chain sweeps")
    }

    /// **B1-2 — RED ON OLD.** Inside the hour, later clean rounds make no `sync_horizon` call and leave an eligible
    /// family standing (no collection ran); the first round past the hour sweeps and purges it. Today every clean
    /// round swept.
    @Test func roundsInsideTheHourSweepNothingAndThePastTheHourRoundSweeps() async throws {
        let world = try VX1110RoundWorld()
        try await world.round()
        #expect(await world.callCount("horizon") == 1, "round 1 — the chain's first — sweeps")

        let blocks = try world.deleteLoneBlocks(1)
        try vx1110Backdate(world.a.db)
        // Three scheduled rounds: push the tombstone, pull its echo, report the advanced cursor — the family is now
        // eligible, and still inside the hour.
        for _ in 0..<3 { try await world.round() }
        #expect(await world.callCount("horizon") == 1, "rounds two to four inside the hour make no horizon call")
        #expect(try world.blockStands(blocks[0]), "…and no collection: the eligible family stands")
        #expect(await world.scheduler.status.lastError == nil)

        world.clock.withValue { $0 = $0.addingTimeInterval(3_600) }
        try await world.round()
        #expect(await world.callCount("horizon") == 2, "the first round past the hour sweeps")
        #expect(try !world.blockStands(blocks[0]), "…and purges the eligible family")
    }

    /// **B1-3 — RED ON OLD through its control.** A purge intent minted here makes the next clean round sweep, inside
    /// the hour; the round before it (nothing changed) does not.
    @Test func aPurgeIntentMintedHereMakesTheNextCleanRoundSweep() async throws {
        let world = try VX1110RoundWorld()
        let blocks = try world.deleteLoneBlocks(1)
        try await world.round()
        try await world.round()
        #expect(await world.callCount("horizon") == 1, "control: a quiet round inside the hour does not sweep")

        try world.a.with { ops, _ in
            _ = try ops.requestPurge([SyncPurgeTarget(table: "block", rowID: blocks[0])])
        }
        try await world.round()
        #expect(await world.callCount("horizon") == 2, "her Delete forever makes the next clean round sweep")
        try await world.round()
        try await world.round()
        let afterQuiet = await world.callCount("horizon")
        try await world.round()
        #expect(await world.callCount("horizon") == afterQuiet, "and once the intents are quiet again, no more")
    }

    /// **B1-4 — RED ON OLD through its last round.** A sweep stopped at A3's bound (16 families) is followed by a
    /// sweep at the next clean round, inside the hour, until it leaves nothing; then the rounds stop sweeping.
    @Test func aSweepThatLeftRootsIsFollowedBySweepsUntilNoneAreLeft() async throws {
        let world = try VX1110RoundWorld()
        let blocks = try await world.eligibleLoneBlocks(20)
        await world.log.clearCalls()

        try await world.round()
        #expect(await world.callCount("execute") == 16, "the first sweep purges the bound")
        #expect(try blocks.filter { try world.blockStands($0) }.count == 4)

        try await world.round()
        #expect(await world.callCount("horizon") == 2, "the roots it left make the next clean round sweep")
        #expect(await world.callCount("execute") == 20)
        #expect(try blocks.allSatisfy { try !world.blockStands($0) }, "…until none are left")

        try await world.round()
        #expect(await world.callCount("horizon") == 2, "a drained backlog leaves the next round alone")
    }

    /// **B1-5 — GUARD (VX-657 kept).** `retire()` while the sweep is held at its first mirror purge ends it and
    /// `awaitIdle()` returns; no family is half-done locally, the families after it are untouched on both sides, and
    /// a fresh chain finishes the drain. (The sweep still runs in the loop's task: the retire's cancel reaches it.)
    @Test func retireDuringASweepEndsItAndAwaitIdleReturns() async throws {
        let world = try VX1110RoundWorld()
        let blocks = try await world.eligibleLoneBlocks(3)
        await world.log.closeGate("execute")
        try await world.trigger()
        await world.log.awaitParked("execute")
        await world.scheduler.retire()
        // The sweep is still in flight (held at the gate): the scheduler is not idle until it ends.
        let idled = LockIsolated(false)
        let scheduler = world.scheduler
        let waiter = Task {
            await scheduler.awaitIdle()
            idled.setValue(true)
        }
        try await Task.sleep(for: .milliseconds(100))
        #expect(!idled.value, "awaitIdle waits for the sweep still in flight")
        await world.log.openGate("execute")
        await waiter.value
        #expect(idled.value)

        #expect(await world.callCount("execute") == 1, "no family starts after the retire")
        let standing = try blocks.filter { try world.blockStands($0) }
        #expect(standing.count >= 2, "the families after the cancelled one stand")
        for blockID in standing {
            #expect(try world.a.db.fetchInt("SELECT COUNT(*) FROM variant WHERE block_id = ?", [blockID]) == 1,
                    "a standing family stands whole")
        }

        // A fresh chain (the next unlock's) takes the rest.
        let fresh = SyncScheduler(
            engine: world.a.engine(),
            janitor: PurgeJanitor(transport: world.log, keyProvider: world.a.keyProvider))
        let clock = world.clock
        try await world.a.withAsync { _ in
            await withDependencies { $0.date = DateGenerator { clock.value } } operation: {
                await fresh.trigger()
            }
        }
        await fresh.awaitIdle()
        #expect(try blocks.allSatisfy { try !world.blockStands($0) }, "the drain resumes, never partial")
    }

    /// **B1-6 — GUARD.** A sweep fault reaches `lastError` and leaves the round's success standing; the next clean
    /// round tries the sweep again (a fault moves no cadence — PROVISIONAL, batch-b.md).
    @Test func aSweepFaultLeavesTheRoundsSuccessStanding() async throws {
        let world = try VX1110RoundWorld()
        await world.log.failNext("horizon", with: VX1110SweepFault())
        try await world.round()
        let status = await world.scheduler.status
        #expect(status.lastError?.contains("horizon call failed") == true, "the fault reaches the status")
        #expect(status.lastSuccessAt != nil, "…without un-succeeding the round")
        #expect(status.roundsCompleted == 1 && status.isSyncing == false)
        #expect(status.lastErrorIsOffline == false)

        try await world.round()
        #expect(await world.callCount("horizon") == 2, "a sweep that failed is tried again at the next clean round")
        #expect(await world.scheduler.status.lastError == nil, "and the clean sweep clears the fault")
    }

    /// **B1-7 — GUARD.** A trigger arriving while the sweep runs is the one follow-up round, and it runs after the
    /// sweep returns — never beside it.
    @Test func aTriggerDuringTheSweepIsTheOneFollowUpRunAfterIt() async throws {
        let world = try VX1110RoundWorld()
        await world.log.closeGate("horizon")
        try await world.trigger()
        await world.log.awaitParked("horizon")
        let parkedAt = await world.log.calls.count
        try await world.trigger()
        try await world.trigger()
        // Give any overlapping round every chance to reach the transport.
        for _ in 0..<20 { await Task.yield() }
        try await Task.sleep(for: .milliseconds(50))
        #expect(await world.log.calls.count == parkedAt, "nothing runs beside the sweep")

        await world.log.openGate("horizon")
        await world.scheduler.awaitIdle()
        let status = await world.scheduler.status
        #expect(status.roundsCompleted == 2, "two triggers during the sweep coalesce into ONE follow-up")
        let calls = await world.log.calls
        #expect(calls[parkedAt...].contains("pull"), "the follow-up ran after the sweep returned")
    }

    /// **B1-8 — RED ON OLD.** A ledger pre-pass cancelled between its seq groups (A3 made that cancel throw) ends
    /// the round there: no other call follows — no pull, no push — the outbox stays intact, the cursor unmoved, and
    /// the round reads failed. Today the pre-pass's error was swallowed and the pull half began (its schema check
    /// reached the wire). The pull half's FIRST act is the account-binding check (no network), so a counting
    /// binding sees whether the half began at all — the tooth that survives B2 (after B2 the half makes no call before
    /// its own cancellation stops it, so the call list alone cannot tell; batch-b.md, B2's checks).
    @Test func aCancelledPrePassIsFollowedByNoPullAndNoPush() async throws {
        var world = try VX1110RoundWorld()
        let bindingReads = LockIsolated(0)
        world.a.accountBinding = SyncAccountBinding(
            boundAccount: {
                bindingReads.withValue { $0 += 1 }
                return nil
            },
            signedInAccount: { nil })
        world = VX1110RoundWorld(reusing: world)
        let notes: [String] = try world.a.with { ops, _ in
            try (0..<2).map { index in
                let note = try ops.createPost(title: "purged elsewhere \(index)", profile: .generic)
                _ = try ops.seedBlock(in: note.id, text: "Words \(index).")
                return note.id
            }
        }
        try await world.settle()
        // Another device purged both notes: two seq groups on the ledger, both above this store's scan point.
        for note in notes {
            _ = try await world.server.executePurge(
                [SyncPurgeTarget(table: "container", rowID: note)],
                activeKeyID: SyncTestKeys.corpusKeyID,
                keyProof: world.server.mintProof(rpc: "sync_purge_execute"))
        }
        try world.a.with { ops, _ in _ = try ops.createPost(title: "unpushed", profile: .generic) }
        let outboxBefore = try world.a.outboxCount()
        let cursorBefore = try world.a.cursor()
        #expect(outboxBefore > 0)
        await world.log.clearCalls()

        await world.log.closeGate("ledger")
        try await world.trigger()
        await world.log.awaitParked("ledger")
        let readsAtThePrePass = bindingReads.value
        await world.scheduler.retire()
        await world.log.openGate("ledger")
        await world.scheduler.awaitIdle()

        let calls = await world.log.calls
        let ledgerAt = try #require(calls.lastIndex(of: "ledger"))
        #expect(Array(calls[(ledgerAt + 1)...]) == [], "no call follows the cancelled pre-pass: \(calls)")
        #expect(bindingReads.value == readsAtThePrePass,
                "no half begins after the cancelled pre-pass (the pull's first act never ran)")
        #expect(try world.a.outboxCount() == outboxBefore, "the outbox stays intact")
        #expect(try world.a.cursor() == cursorBefore, "the cursor never moves")
        for note in notes {
            #expect(try world.a.db.fetchInt("SELECT COUNT(*) FROM container WHERE id = ?", [note]) == 1,
                    "the cancel landed before the first group: nothing dropped")
        }
        let status = await world.scheduler.status
        #expect(status.lastError != nil && status.lastSuccessAt == nil, "the round reads failed")
        #expect(status.isSyncing == false && status.roundsCompleted == 1)
    }

    /// **B1-9 — the cadence rule itself** (`SyncScheduler.SweepCadence.isDue`): each of the four reasons alone, and
    /// a round that has none of them.
    @Test func theCadenceRuleRuleByRule() {
        let base = harnessNow
        let mark = PurgeJanitor.IntentMark(count: 2, latestRequestedAt: "2026-07-01T00:00:00.000Z")
        let never = SyncScheduler.SweepCadence()
        #expect(never.isDue(now: base, intents: mark), "(1) a chain's first clean round sweeps")

        let swept = SyncScheduler.SweepCadence(
            lastSweepAt: base, intentsAtLastSweep: mark, lastSweepLeftRoots: false)
        #expect(!swept.isDue(now: base.addingTimeInterval(3_599), intents: mark), "nothing changed, inside the hour")
        #expect(swept.isDue(now: base.addingTimeInterval(3_600), intents: mark), "(2) an hour since the last sweep")
        #expect(swept.isDue(now: base.addingTimeInterval(-1), intents: mark), "(2) a clock set back counts as the hour")
        #expect(swept.isDue(now: base, intents: .init(count: 3, latestRequestedAt: mark.latestRequestedAt)),
                "(3) an intent more")
        #expect(swept.isDue(now: base, intents: .init(count: 2, latestRequestedAt: "2026-07-01T00:00:01.000Z")),
                "(3) a newer intent at the same count")
        #expect(swept.isDue(now: base, intents: nil), "(3) an unreadable mark reads as changed")

        var left = swept
        left.lastSweepLeftRoots = true
        #expect(left.isDue(now: base, intents: mark), "(4) the last sweep left roots")
    }
}
