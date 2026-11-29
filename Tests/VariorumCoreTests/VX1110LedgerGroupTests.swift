//
//  VX1110LedgerGroupTests.swift
//  VariorumCoreTests
//
//  VX-1110 Unit A, A3 — the ledger reconciliation takes one seq group a write (notes/plans/vx-1110/
//  batch-a3.md; the ruling is "A3 — RE-RULED" item 5 in notes/plans/fixes/vx-1110-mac-always-syncing.md).
//
//  The mechanism (traced, measured): `reconcileLedger` dropped a whole page in ONE write transaction,
//  expanding every present entry as one family — 24 s of writer hold on the encrypted store for a
//  1,389-family page — and, because the stranded-original join is computed over everything expanded
//  together, it could drop originals the purging device itself kept (E3 in the record). One seq group
//  is one `executePurge`, one family, in the purger's own order: taking the groups one write each, in
//  ascending seq, replays the purger's drain family by family. All groups still run inside the one
//  call, so a returner's outbox is screened against the whole page before anything pushes (13j ladder
//  B, B2); a cancel between groups throws, so no partial screen ever reads as a finished one.
//

import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// MARK: - The worlds

/// `count` notes, two blocks each, deleted one by one; synced, 30 days old, eligible.
private func notesWorld(_ ops: Operations, _ db: AppDatabase, count: Int) throws -> [String] {
    let home = try ops.createPost(title: "home", profile: .generic)
    _ = try ops.seedBlock(in: home.id, text: "Stays.")
    var notes: [String] = []
    for index in 0..<count {
        let note = try ops.createPost(title: "doomed \(index)", profile: .generic)
        _ = try ops.seedBlock(in: note.id, text: "First words \(index).")
        _ = try ops.seedBlock(in: note.id, text: "Second words \(index).")
        try ops.deleteContainer(note.id)
        notes.append(note.id)
    }
    try vx1110Backdate(db)
    try vx1110LaySeqs(db, horizon: 1_000)
    return notes
}

/// E3's world: O and P merged into M (O and P released — live, unplaced originals), M divided (M2
/// derived from M), M2 deleted alone, then M. Both block roots eligible; M's id sorts first.
private func lineageWorld(_ ops: Operations, _ db: AppDatabase) throws -> (o: String, p: String) {
    let note = try ops.createPost(title: "lineage", profile: .generic)
    let o = try ops.seedBlock(in: note.id, text: "Alpha one.")
    let p = try ops.seedBlock(in: note.id, text: "Beta one.")
    _ = try ops.seedBlock(in: note.id, text: "Stays.")
    let m = try ops.merge(o.block.id, p.block.id)
    let m2 = try ops.divide(m.block.id, cut: 11)
    try ops.deleteBlock(m2.block.id)
    try ops.deleteBlock(m.block.id)
    try vx1110Backdate(db)
    try vx1110LaySeqs(db, horizon: 1_000)
    return (o.block.id, p.block.id)
}

/// Every synced row present, as "table|id".
private func presentRows(_ db: AppDatabase) throws -> Set<String> {
    try db.read { db in
        var rows: Set<String> = []
        for table in SyncSchema.tables {
            for id in try String.fetchAll(db, sql: "SELECT \(table.primaryKey) FROM \(table.name)") {
                rows.insert("\(table.name)|\(id)")
            }
        }
        return rows
    }
}

/// The purging device: the world drained by today's unbounded sweep. Its `executePurge` calls ARE the
/// ledger's seq groups (one granted seq a call, 5000 onward, as the server grants them).
private func purgersPage(
    _ build: @escaping (Operations, AppDatabase) throws -> Void
) async throws -> (page: [SyncPurgedRecord], groups: Int, kept: Set<String>) {
    try await withOperationsAsync { ops, db in
        try build(ops, db)
        let transport = VX1110RecordingPurgeTransport(horizon: 1_000)
        var janitor = PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider())
        janitor.familiesPerSweep = .max
        _ = try await withDependencies { $0.date = .constant(harnessNow) } operation: { try await janitor.sweep() }
        let calls = await transport.executed
        var page: [SyncPurgedRecord] = []
        for (index, rows) in calls.enumerated() {
            page += rows.map { SyncPurgedRecord(table: $0.table, rowID: $0.rowID, purgedSeq: 5_000 + Int64(index)) }
        }
        return (page, calls.count, try presentRows(db))
    }
}

private final class StatementLog: @unchecked Sendable {
    private let lock = NSLock()
    private var statements: [String] = []
    func append(_ sql: String) { lock.withLock { statements.append(sql) } }
    var all: [String] { lock.withLock { statements } }
}

private func scanPoint(_ db: AppDatabase) throws -> Int64 {
    Int64(try db.fetchString("SELECT value FROM sync_state WHERE key = 'last_purge_seq'") ?? "0") ?? 0
}

private func reconcile(
    _ transport: VX1110RecordingPurgeTransport, afterGroup: (@Sendable (Int64) -> Void)? = nil
) async throws -> Int {
    try await withDependencies { $0.date = .constant(harnessNow) } operation: {
        try await PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider())
            .reconcileLedger(afterGroup: afterGroup)
    }
}

// MARK: - The pins

@Suite("VX-1110 A3 — the ledger reconciliation takes one seq group a write")
struct VX1110LedgerGroupTests {
    /// **P3-5 — RED ON OLD.** A page of five seq groups (five notes another device purged) drops in five
    /// write transactions, ascending, each advancing the scan point to its own group's seq.
    @Test func eachSeqGroupIsItsOwnWriteAdvancingTheScanPoint() async throws {
        let purger = try await purgersPage { ops, db in _ = try notesWorld(ops, db, count: 5) }
        try #require(purger.groups == 5)
        try await withOperationsAsync { ops, db in
            let notes = try notesWorld(ops, db, count: 5)
            let log = StatementLog()
            try await db.write { db in
                db.trace { event in if case .statement(let s) = event { log.append(s.expandedSQL) } }
            }
            let transport = VX1110RecordingPurgeTransport(horizon: 1_000)
            await transport.setLedger(purger.page)

            _ = try await reconcile(transport)

            var deletingWrites = 0
            var deletedInThisTransaction = false
            var scanWrites: [String] = []
            for sql in log.all {
                if sql.hasPrefix("BEGIN") { deletedInThisTransaction = false }
                if sql.hasPrefix("DELETE FROM") { deletedInThisTransaction = true }
                if sql.hasPrefix("COMMIT"), deletedInThisTransaction { deletingWrites += 1 }
                if sql.contains("INTO sync_state"), sql.contains("'last_purge_seq'") { scanWrites.append(sql) }
            }
            #expect(deletingWrites == 5, "one write transaction per seq group")
            #expect(scanWrites.count == 5 && zip(scanWrites, 5_000...).allSatisfy { $0.contains("'\($1)'") },
                    "each write advances the scan point to its own group's seq, ascending: \(scanWrites)")
            #expect(try scanPoint(db) == 5_004)
            #expect(try notes.allSatisfy { try db.fetchInt("SELECT COUNT(*) FROM container WHERE id = ?", [$0]) == 0 })
        }
    }

    /// **P3-6 — a cancel between groups throws, keeps what it finished, and resumes to the same end.**
    /// Four groups: cancelled after the first, the call throws `CancellationError` (never a count that
    /// could read as a finished screen), the scan point stands at the first group's seq and the other
    /// three notes stand whole; a second call completes; the store then equals an uncut run's.
    @Test func aReconciliationCancelledBetweenGroupsThrowsAndResumesToTheSameEnd() async throws {
        let purger = try await purgersPage { ops, db in _ = try notesWorld(ops, db, count: 4) }
        try #require(purger.groups == 4)
        let uncut = try await withOperationsAsync { ops, db in
            _ = try notesWorld(ops, db, count: 4)
            let transport = VX1110RecordingPurgeTransport(horizon: 1_000)
            await transport.setLedger(purger.page)
            _ = try await reconcile(transport)
            return try vx1110StoreDump(db)
        }
        try await withOperationsAsync { ops, db in
            let notes = try notesWorld(ops, db, count: 4)
            let transport = VX1110RecordingPurgeTransport(horizon: 1_000)
            await transport.setLedger(purger.page)
            let cancels = LockIsolated(0)
            let task = Task { () -> Result<Int, any Error> in
                do {
                    return .success(try await reconcile(transport, afterGroup: { _ in
                        if cancels.withValue({ $0 += 1; return $0 }) == 1 { withUnsafeCurrentTask { $0?.cancel() } }
                    }))
                } catch { return .failure(error) }
            }
            let outcome = await task.value
            switch outcome {
            case .success(let count):
                Issue.record("a cancelled reconciliation must throw, never return a count (\(count))")
            case .failure(let error):
                #expect(error is CancellationError, "the cancel throws CancellationError: \(error)")
            }
            #expect(try scanPoint(db) == 5_000, "the scan point stands at the last finished group")
            let standing = try notes.filter { try db.fetchInt("SELECT COUNT(*) FROM container WHERE id = ?", [$0]) == 1 }
            #expect(standing.count == 3, "the groups after the cancel stand whole")

            _ = try await reconcile(transport)
            #expect(try vx1110StoreDump(db) == uncut, "the resumed run ends exactly where an uncut one does")
        }
    }

    /// **P3-6's sweep half — the sweep catches the reconciliation's cancel and returns its report so far**
    /// (VX-657's contract): the rows the finished group dropped are reported, no family is judged, no
    /// mirror call is made.
    @Test func aSweepWhoseReconciliationIsCancelledReturnsItsReportSoFar() async throws {
        let purger = try await purgersPage { ops, db in _ = try notesWorld(ops, db, count: 3) }
        try await withOperationsAsync { ops, db in
            _ = try notesWorld(ops, db, count: 3)
            let transport = VX1110RecordingPurgeTransport(horizon: 1_000)
            await transport.setLedger(purger.page)
            let janitor = PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider())
            let task = Task { () -> Result<PurgeJanitor.SweepReport, any Error> in
                do {
                    return .success(try await withDependencies { $0.date = .constant(harnessNow) } operation: {
                        try await janitor.sweep(afterFamily: nil, afterLedgerGroup: { _ in
                            withUnsafeCurrentTask { $0?.cancel() }
                        })
                    })
                } catch { return .failure(error) }
            }
            switch await task.value {
            case .failure(let error):
                Issue.record("the sweep returns its report so far, never the reconciliation's throw: \(error)")
            case .success(let report):
                #expect(report.ledgerRowsDropped > 0, "the finished group's rows are reported")
                #expect(report.familiesPurged == 0 && report.familiesDeferred == 0)
            }
            #expect(await transport.executed.isEmpty, "no family was judged, no mirror call made")
            #expect(try scanPoint(db) == 5_000)
        }
    }

    /// **P3-9 — RED ON OLD: the receiver ends holding what the purger holds.** E3's world: the purger's
    /// drain kept O and P (live originals whose descendants went in two families), so the mirror keeps
    /// them; today's one write judged the join over the whole page and dropped them. Group by group,
    /// the receiver replays the purger's drain: it keeps them, its rows equal the purger's, and what
    /// it dropped is a subset of what today's write drops.
    @Test func theReceiverEndsHoldingWhatThePurgerHolds() async throws {
        let purger = try await purgersPage { ops, db in _ = try lineageWorld(ops, db) }
        try #require(purger.groups == 2)
        try await withOperationsAsync { ops, db in
            let world = try lineageWorld(ops, db)
            let before = try presentRows(db)
            let todays: Set<String> = try await db.read { db in
                let present = try purger.page.filter { try PurgeJanitor.rowExists(db, table: $0.table, rowID: $0.rowID) }
                return Set(try PurgeFamily.expand(
                    db, roots: present.map { SyncPurgeTarget(table: $0.table, rowID: $0.rowID) }
                ).rows.map { "\($0.table)|\($0.rowID)" })
            }
            let transport = VX1110RecordingPurgeTransport(horizon: 1_000)
            await transport.setLedger(purger.page)

            _ = try await reconcile(transport)

            let after = try presentRows(db)
            let dropped = before.subtracting(after)
            #expect(after.contains("block|\(world.o)") && after.contains("block|\(world.p)"),
                    "the originals the purger kept are kept")
            #expect(after == purger.kept, "the receiver holds exactly what the purger holds")
            #expect(dropped.isSubset(of: todays), "nothing is dropped that today's one write would keep")
            #expect(!dropped.isEmpty && dropped.count < todays.count, "non-vacuous: today's write drops more")
        }
    }

    // MARK: - P3-7 (B2 under groups): two devices on the fake server

    private func round(_ client: SyncClient) async throws {
        try await client.push()
        try await client.pull()
        try await client.pull()
    }

    /// **P3-7 — the whole page is screened inside the one call before anything can push (green on both
    /// sides; its teeth: returning after the first group reds it).** The 13j B2 road, with the page in
    /// three seq groups and the returner's never-pushed comment under a block of the LAST group's note:
    /// the scheduler's pre-pass drops it with its family before the round pushes, so it never lands on
    /// the mirror as an orphan.
    @Test func aReturnersUnpushedChildUnderTheLastGroupNeverLandsAsAMirrorOrphan() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 90, seed: 2)
        let notes: [(post: String, block: String)] = try a.with { ops, _ in
            try (0..<3).map { index in
                let post = try ops.createPost(title: "shared \(index)", profile: .generic)
                return (post.id, try ops.newBlock(in: post.id, text: "prose \(index)", at: .end).block.id)
            }
        }
        try await syncToQuiescence(a, b, server: server)
        try await round(a)
        try await round(b)
        // The container arm purges by id, so the greatest id is the last group.
        let last = try #require(notes.max { $0.post < $1.post })
        let commentID: String = try b.with { ops, db in
            _ = try ops.addBlockComment(to: last.block, text: "typed while away")
            return try db.fetchString("SELECT id FROM block_comment WHERE block_id = ?", [last.block])!
        }
        #expect(try b.outboxContains("block_comment", commentID))

        try a.with { ops, _ in for note in notes { try ops.deleteContainer(note.post) } }
        try await a.db.write { db in
            for note in notes {
                let stamp = try String.fetchOne(
                    db, sql: "SELECT deleted_at FROM container WHERE id = ?", arguments: [note.post])!
                for table in SyncSchema.tables where table.hasTombstone {
                    try db.execute(sql: "UPDATE \(table.name) SET deleted_at = '2026-05-01T00:00:00.000Z' WHERE deleted_at = ?",
                                   arguments: [stamp])
                }
            }
        }
        try await round(a)
        await server.setHorizonDropoutTicks(10)
        await server.advanceClock(by: 100)
        try await round(a)
        let purged = try await a.withAsync { _ in
            try await PurgeJanitor(transport: server, keyProvider: a.keyProvider).sweep()
        }
        #expect(purged.familiesPurged == 3)
        let page = try await server.purgeLedger(
            since: 0, activeKeyID: SyncTestKeys.corpusKeyID, keyProof: server.mintProof(rpc: "sync_purge_ledger"))
        #expect(Set(page.entries.map(\.purgedSeq)).count == 3, "non-vacuous: the page holds three seq groups")

        try await b.withAsync { _ in
            let scheduler = SyncScheduler(
                engine: b.engine(), janitor: PurgeJanitor(transport: server, keyProvider: b.keyProvider))
            await scheduler.trigger()
            await scheduler.awaitIdle()
        }
        #expect(await server.currentRow(table: "block_comment", rowID: commentID) == nil,
                "the unpushed child under the last group died with its family — never a mirror orphan")
        #expect(try b.outboxContains("block_comment", commentID) == false)
        #expect(try b.db.fetchInt("SELECT COUNT(*) FROM block_comment WHERE id = ?", [commentID]) == 0)
        try await round(a)
        try await round(b)
        try await round(a)
        #expect(try a.syncedDump() == b.syncedDump())
    }
}
