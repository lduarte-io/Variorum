//
//  VX1110RoundCallsTests.swift
//  VariorumCoreTests
//
//  VX-1110 Unit B, B2 — about five calls a round (notes/plans/vx-1110/batch-b.md; the brief is
//  notes/plans/fixes/vx-1110-mac-always-syncing.md, "The brief — UNIT B").
//
//  The mechanism (traced, T3 Q1d): every half of a scheduled round opened with its own preflight — its own
//  `sync_schema_version` check and its own challenge signer (one nonce batch fetched per half) — so an idle round
//  made thirteen sequential calls where five carry the work. The fix: the scheduler makes ONE round context at the
//  round's start (the keys read first, ONE schema check, ONE signer) and hands it to the ledger pre-pass, the pull,
//  the push and the sweep; every other caller passes none and runs exactly as before.
//

import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

/// The keys answer one key id for the first `switchAfter` reads, another after — a half's own read can then
/// disagree with what the round's context was made from. The identity never reads the keys.
private struct SwitchingKeyProvider: SyncKeyProviding {
    let reads = LockIsolated(0)
    let switchAfter: Int
    let deviceID = "vx1110-switching-device"
    static let other = SyncEncryptionKeys(
        corpusKey: SyncTestKeys.corpusKey, corpusKeyID: "test-corpus-key-0000000000000002",
        keyProof: SyncTestKeys.proofMaterial)

    func currentKeys() throws -> SyncEncryptionKeys {
        let read = reads.withValue { value -> Int in
            value += 1
            return value
        }
        return read <= switchAfter ? SyncTestKeys.keys : Self.other
    }
    func deviceIdentity() throws -> String { deviceID }
}

@Suite("VX-1110 B2 — one round context: about five calls a round", .serialized)
struct VX1110RoundCallsTests {
    /// A world whose seeded settings are already pushed and whose chain has had its first (sweeping) round.
    private func quietWorld() async throws -> VX1110RoundWorld {
        let world = try VX1110RoundWorld()
        try await world.settle()
        try await world.round()
        await world.log.clearCalls()
        return world
    }

    /// **B2-1 — RED ON OLD.** An idle round inside the hour (no sweep due): the schema check, one challenge batch,
    /// the ledger pre-pass and the pull — exactly, in that order.
    @Test func anIdleRoundMakesExactlySchemaChallengeLedgerPull() async throws {
        let world = try await quietWorld()
        try await world.round()
        let calls = await world.log.calls
        #expect(calls == ["schema", "challenge", "ledger", "pull"], "\(calls)")
        #expect(await world.scheduler.status.lastError == nil)
    }

    /// **B2-2 — RED ON OLD.** A round whose sweep runs adds only `sync_horizon` — and, when families are eligible,
    /// their purges and nothing else.
    @Test func aRoundWhoseSweepRunsAddsOnlyTheHorizonAndItsPurges() async throws {
        let world = try VX1110RoundWorld()
        try await world.settle()
        await world.log.clearCalls()
        try await world.round()
        let first = await world.log.calls
        #expect(first == ["schema", "challenge", "ledger", "pull", "horizon"],
                "the chain's first round sweeps: one more call — \(first)")

        let purging = try VX1110RoundWorld()
        let blocks = try await purging.eligibleLoneBlocks(2)
        await purging.log.clearCalls()
        try await purging.round()
        let purgingCalls = await purging.log.calls
        #expect(purgingCalls == ["schema", "challenge", "ledger", "pull", "horizon", "execute", "execute"],
                "\(purgingCalls)")
        #expect(try blocks.allSatisfy { try !purging.blockStands($0) })
    }

    /// **B2-3 — RED ON OLD.** A round with one row to push adds only the push.
    @Test func aRoundWithARowToPushAddsOnlyThePush() async throws {
        let world = try await quietWorld()
        try world.a.with { ops, _ in _ = try ops.createPost(title: "one more", profile: .generic) }
        try await world.round()
        let calls = await world.log.calls
        #expect(calls == ["schema", "challenge", "ledger", "pull", "push"], "\(calls)")
        #expect(try world.a.outboxCount() == 0)
    }

    /// **B2-4 — RED ON OLD.** A lockstep mismatch refuses the round before any other call — today's error and
    /// face (a real refusal, never offline), the outbox intact, the cursor unmoved.
    @Test func aLockstepMismatchRefusesBeforeAnyOtherCall() async throws {
        let world = try await quietWorld()
        try world.a.with { ops, _ in _ = try ops.createPost(title: "written while skewed", profile: .generic) }
        let outbox = try world.a.outboxCount()
        let cursor = try world.a.cursor()
        await world.server.setDeployedLockstepVersion(SyncSchema.lockstepVersion + 1)
        try await world.round()

        let calls = await world.log.calls
        #expect(calls == ["schema"], "the one schema check, and nothing after it — \(calls)")
        let status = await world.scheduler.status
        #expect(status.lastError == String(describing: SyncError.schemaLockstepMismatch(
            client: SyncSchema.lockstepVersion, server: SyncSchema.lockstepVersion + 1)))
        #expect(status.lastErrorIsOffline == false)
        #expect(try world.a.outboxCount() == outbox && world.a.cursor() == cursor)
    }

    /// **B2-5 — PARITY.** Every entry point other than the scheduler's round makes exactly today's calls: each half
    /// runs its own preflight.
    @Test func theStandaloneEntryPointsMakeTodaysCalls() async throws {
        let world = try VX1110RoundWorld()
        try await world.settle()
        let janitor = PurgeJanitor(transport: world.log, keyProvider: world.a.keyProvider)

        await world.log.clearCalls()
        _ = try await world.a.pull()
        #expect(await world.log.calls == ["schema", "challenge", "pull"], "engine.pull")

        await world.log.clearCalls()
        _ = try await world.a.push()
        #expect(await world.log.calls == ["schema"], "engine.push, nothing to send")

        try world.a.with { ops, _ in _ = try ops.createPost(title: "standalone", profile: .generic) }
        await world.log.clearCalls()
        _ = try await world.a.push()
        #expect(await world.log.calls == ["schema", "challenge", "push"], "engine.push, a row to send")

        await world.log.clearCalls()
        _ = try await world.a.withAsync { _ in try await janitor.reconcileLedger() }
        #expect(await world.log.calls == ["schema", "challenge", "ledger"], "reconcileLedger")

        await world.log.clearCalls()
        _ = try await world.a.withAsync { _ in
            try await withDependencies { $0.date = .constant(harnessNow) } operation: { try await janitor.sweep() }
        }
        #expect(await world.log.calls == ["schema", "schema", "challenge", "ledger", "challenge", "horizon"],
                "sweep: its preflight, its own reconciliation, its horizon")
    }

    /// **B2-6 — PARITY.** Keys locked or absent refuse the round before any network contact, with today's error.
    @Test func lockedKeysRefuseBeforeAnyCall() async throws {
        let server = FakeSyncServer()
        let log = VX1110RoundLog(server: server)
        let a = try SyncClient(name: "A", prefix: "AA", transport: log)
        let scheduler = SyncScheduler(
            engine: SyncEngine(transport: log, keyProvider: LockedSyncKeyProvider()),
            janitor: PurgeJanitor(transport: log, keyProvider: LockedSyncKeyProvider()))
        try await a.withAsync { _ in await scheduler.trigger() }
        await scheduler.awaitIdle()
        #expect(await log.calls == [], "keys first: no call at all")
        #expect(await scheduler.status.lastError == String(describing: SyncError.encryptionKeysUnavailable))
    }

    /// **B2-7 — the new clause.** A half whose own key read disagrees with the key id the round's context was made
    /// from refuses the round — no half runs on a mix of keys; the outbox stays intact, the cursor unmoved, and the
    /// next round (a fresh context) is the road back.
    @Test func aHalfWhoseKeysDisagreeWithTheContextRefusesTheRound() async throws {
        let server = FakeSyncServer()
        let log = VX1110RoundLog(server: server)
        let a = try SyncClient(name: "A", prefix: "AA", transport: log)
        try await a.push()
        let keys = SwitchingKeyProvider(switchAfter: 1)
        let scheduler = SyncScheduler(
            engine: SyncEngine(transport: log, keyProvider: keys),
            janitor: PurgeJanitor(transport: log, keyProvider: keys))
        try a.with { ops, _ in _ = try ops.createPost(title: "waits for the next round", profile: .generic) }
        let outbox = try a.outboxCount()
        let cursor = try a.cursor()
        await log.clearCalls()

        try await a.withAsync { _ in await scheduler.trigger() }
        await scheduler.awaitIdle()
        let calls = await log.calls
        #expect(calls == ["schema"], "the context's check, then no half runs — \(calls)")
        let lastError = await scheduler.status.lastError
        #expect(lastError == String(describing: SyncError.keyProofChallengeStale), "\(lastError ?? "nil")")
        #expect(try a.outboxCount() == outbox && a.cursor() == cursor)
    }

    /// **B2-8 — GUARD.** A challenge gone stale between the halves (the stash the pre-pass fetched outlives its TTL
    /// before the pull spends it) still gets its one fresh retry; the round is clean.
    @Test func aChallengeGoneStaleBetweenTheHalvesGetsItsOneRetry() async throws {
        let world = try await quietWorld()
        await world.server.setChallengeTTLTicks(5)
        await world.log.closeGate("pull")
        try await world.trigger()
        await world.log.awaitParked("pull")
        await world.server.advanceClock(by: 10)
        await world.log.openGate("pull")
        await world.scheduler.awaitIdle()

        let calls = await world.log.calls
        #expect(await world.scheduler.status.lastError == nil, "the round is clean: \(calls)")
        let retried = calls.indices.dropLast(2).contains { Array(calls[$0...($0 + 2)]) == ["pull", "challenge", "pull"] }
        #expect(retried, "the stale pull, a fresh batch, the retry: \(calls)")
    }
}
