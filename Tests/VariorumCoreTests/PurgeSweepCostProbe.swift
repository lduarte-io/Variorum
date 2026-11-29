//
//  PurgeSweepCostProbe.swift
//  VariorumCoreTests
//
//  A GATED timing measure of the purge janitor at her library's shape (VX-1110; the records are
//  notes/plans/vx-1110/measure-1-sweep-cost.md, batch-a.md and batch-a3.md). Not a pin: it asserts
//  nothing a slow machine could fail; it prints. Runs only with VX1110_PROBE=1 in the environment.
//
//  Three measures, each in memory and on the app's own on-disk encrypted store:
//   - the sweep with NOTHING eligible: E-4's 1,391 tombstone roots, every one published above the
//     horizon (since A1, none is expanded);
//   - the eligible DRAIN: the same backlog with the horizon at the account head, drained to quiescence
//     by bounded sweeps (A3: 16 families a sweep) with a fake `executePurge` (local work only — the
//     real one adds one server call a family);
//   - the ledger RECONCILIATION: the page another device's drain of the same families would hand this
//     one — ONE seq per family, as the server grants them — dropped by one `reconcileLedger()` (A3: one
//     write transaction a seq group).
//  The seed is direct SQL for the live library and the real delete operations for every tombstone.
//  The scaling runs, page-read counts and per-statement breakdown that M1 used are recorded in
//  measure-1-sweep-cost.md and not kept here.
//

import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// MARK: - The fake purge transport

/// Answers the janitor's doors with fixed facts: the lockstep marker, a
/// fixed horizon, an empty ledger page (floor 0), fresh nonces. Counts every
/// call. Never verifies a proof — the probe times local work, not the wire.
private actor ProbeTransport: SyncTransport, SyncPurgeTransport {
    let horizon: Int64
    private(set) var calls: [String: Int] = [:]
    /// The ledger page `purgeLedger` answers (batch A's reconciliation measure).
    private var ledgerPage = SyncPurgeLedgerPage(floor: 0, entries: [])

    init(horizon: Int64) { self.horizon = horizon }

    func setLedgerPage(_ page: SyncPurgeLedgerPage) { ledgerPage = page }

    private func bump(_ name: String) { calls[name, default: 0] += 1 }
    func resetCalls() { calls = [:] }

    func schemaVersion() async throws -> Int {
        bump("schemaVersion")
        return SyncSchema.lockstepVersion
    }

    func fetchChallenges(_ count: Int) async throws -> [String] {
        bump("sync_challenge")
        return (0..<count).map { _ in
            Data((0..<32).map { _ in UInt8.random(in: 0...255) }).base64EncodedString()
        }
    }

    func enrollKeyProof(legacyProof: String, macKey: String, activeKeyID: String) async throws {
        bump("enroll")
    }

    func push(_ batch: [SyncRow], activeKeyID: String, keyProof: SyncKeyProof) async throws -> [SyncPushOutcome] {
        bump("push")
        return []
    }

    func pull(
        since: Int64, limit: Int, activeKeyID: String, keyProof: SyncKeyProof, deviceID: String?
    ) async throws -> [SyncPulledRow] {
        bump("pull")
        return []
    }

    func syncHorizon(activeKeyID: String, keyProof: SyncKeyProof) async throws -> Int64 {
        bump("sync_horizon")
        return horizon
    }

    func purgeLedger(since: Int64, activeKeyID: String, keyProof: SyncKeyProof) async throws -> SyncPurgeLedgerPage {
        bump("sync_purge_ledger")
        return ledgerPage
    }

    func executePurge(_ rows: [SyncPurgeTarget], activeKeyID: String, keyProof: SyncKeyProof) async throws -> Int64 {
        bump("sync_purge_execute")
        return 0
    }
}

// MARK: - The shape

private enum Probe {
    /// E-2's horizon (the oldest abandoned cursor), the account counter, the
    /// ledger's newest entry (E-5) — the store's own scan point sits there.
    static let horizon: Int64 = 124_789
    static let head: Int64 = 404_662
    static let ledgerScanPoint: Int64 = 383_080

    static let now = iso("2026-11-28T12:00:00Z")

    static func iso(_ text: String) -> Date {
        ISO8601DateFormatter().date(from: text)!
    }

    static func stamp(_ date: Date) -> String {
        DateFormatter.variorumISO8601.string(from: date)
    }

    static func uid(_ kind: UInt32, _ n: Int) -> String {
        String(format: "%08x-0000-4000-8000-%012lx", kind, n)
    }

    static let sentences = [
        "The light came in low over the harbour and the boats sat still.",
        "She wrote the first line three times before it would hold.",
        "Nothing in the drawer was what the letter had promised.",
        "By evening the rain had turned the road into a slow brown river.",
        "He kept the receipt folded inside the cover of the old atlas.",
        "There is a version of this paragraph that says less and means more.",
        "The kettle clicked off and the kitchen went quiet again.",
        "Every morning the same three birds argued on the fence.",
        "It was not the ending she wanted, but it was the true one.",
        "The map showed a bridge where there had never been a bridge.",
        "Somewhere a radio was playing a song nobody remembered the name of.",
        "Write it badly first; the second pass is where it gets honest.",
    ]

    /// ~250–330 characters of prose, varied by `n`.
    static func text(_ n: Int) -> String {
        (0..<5).map { sentences[(n &* 7 &+ $0 &* 5) % sentences.count] }.joined(separator: " ")
            + " (\(n))"
    }
}

/// How large the deferred backlog is: `scale` 1 is E-4 exactly (172
/// containers, 8 readings, 1,192 lone blocks, 19 takes = 1,391 roots).
private struct Shape: Sendable, CustomStringConvertible {
    var scale: Double
    var oldContainers: Int { Int((172 * scale).rounded()) }
    var oldReadings: Int { Int((8 * scale).rounded()) }
    var oldLoneBlocks: Int { Int((1192 * scale).rounded()) }
    var oldLoneTakes: Int { Int((19 * scale).rounded()) }
    var expectedRoots: Int { oldContainers + oldReadings + oldLoneBlocks + oldLoneTakes }
    var description: String {
        "scale \(scale): \(oldContainers) containers + \(oldReadings) readings + \(oldLoneBlocks) blocks + \(oldLoneTakes) takes = \(expectedRoots) roots"
    }
}

private struct Seeded: Sendable {
    var rowCounts: [String: Int]
    var opsDeletes: Int
    var seedSQL: Duration
    var seedOps: Duration
    var seedSeqs: Duration
}

// MARK: - The seed

private enum Seeder {
    // Library constants (held fixed across scales — only WHICH rows are
    // tombstoned changes with the backlog size).
    static let containers = 1_300
    static let oldCandidateSmall = 344   // c in 0..<344: 8 blocks each
    static let youngSmall = 192          // c in 344..<536: 6 blocks each
    static let placedBlocks = 26_000
    static let releasedOriginals = 1_000 // live, unplaced (merge sources)
    static let readings = 64
    static let tags = 30

    static func deps(_ store: AppDatabase, at date: Date) -> (inout DependencyValues) -> Void {
        { values in
            values.database = store
            values.uuid = UUIDGenerator { UUID() }
            values.date = .constant(date)
            values.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1110))
            values.ownerIdentity = OwnerIdentity { nil }
        }
    }

    struct Base: Sendable {
        var readingIDs: [String]
        var variantIDsOfBlock: [[String]]
        var seedSQL: Duration
        var youngOps: Duration
        var youngDeletes: Int
    }

    static func seed(_ store: AppDatabase, _ shape: Shape) throws -> Seeded {
        try grow(store, try seedBase(store), from: nil, to: shape)
    }

    /// The live library (SQL) + the young pool (ops). No old backlog yet.
    static func seedBase(_ store: AppDatabase) throws -> Base {
        let clock = ContinuousClock()
        let created = Probe.iso("2026-07-02T00:00:00Z")

        // 1. Readings through the operation (64 books).
        let sqlStart = clock.now
        let readingIDs: [String] = try withDependencies(deps(store, at: created)) {
            let ops = Operations()
            return try (0..<readings).map { r in
                try ops.createReading(name: String(format: "Book %02ld", r), kind: .book).id
            }
        }

        // 2. The library by direct SQL, one write transaction, FKs deferred.
        // Block layout (global index b):
        //   0..<2,752      old-candidate small notes (c 0..<344, 8 blocks each)
        //   2,752..<3,904  young small notes (c 344..<536, 6 blocks each)
        //   3,904..<26,000 big live notes (c 536..<1,300, 29 or 28 blocks each)
        //   26,000..<27,000 released originals (live, unplaced; merge sources)
        var containerOfBlock = [Int](repeating: -1, count: placedBlocks + releasedOriginals)
        var firstInContainer = [Bool](repeating: false, count: placedBlocks)
        var b = 0
        for c in 0..<containers {
            let size: Int
            if c < oldCandidateSmall { size = 8 }
            else if c < oldCandidateSmall + youngSmall { size = 6 }
            else { size = (c - (oldCandidateSmall + youngSmall)) < 704 ? 29 : 28 }
            for k in 0..<size {
                containerOfBlock[b] = c
                firstInContainer[b] = (k == 0)
                b += 1
            }
        }
        precondition(b == placedBlocks, "layout: \(b) placed blocks")
        // Merges: placed block m (b % 52 == 7, 500 of them) is derived from
        // two released originals, whose tombstoned placements sat in m's note.
        var merges: [(merged: Int, sources: (Int, Int))] = []
        for m in stride(from: 7, to: placedBlocks, by: 52) {
            let j = merges.count
            let r1 = placedBlocks + 2 * j, r2 = placedBlocks + 2 * j + 1
            merges.append((m, (r1, r2)))
            containerOfBlock[r1] = containerOfBlock[m]
            containerOfBlock[r2] = containerOfBlock[m]
        }
        precondition(merges.count == 500)

        let blockCount = placedBlocks + releasedOriginals
        var variantIDsOfBlock = [[String]](repeating: [], count: blockCount)

        try store.write { db in
            try db.execute(sql: "PRAGMA defer_foreign_keys = ON")
            let tagStmt = try db.makeStatement(sql: """
                INSERT INTO tag (id, name, path, created_at, updated_at) VALUES (?, ?, ?, ?, ?)
                """)
            let containerStmt = try db.makeStatement(sql: """
                INSERT INTO container (id, kind, title, profile, entry_date, last_touched_at,
                  last_major_revision_at, created_at, updated_at)
                VALUES (?, 'post', ?, 'generic', ?, ?, ?, ?, ?)
                """)
            let blockStmt = try db.makeStatement(sql: """
                INSERT INTO block (id, default_variant_id, last_container_id, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?)
                """)
            let variantStmt = try db.makeStatement(sql: """
                INSERT INTO variant (id, block_id, working_text, fan_position, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?)
                """)
            let commitStmt = try db.makeStatement(sql: """
                INSERT INTO commit_point (id, variant_id, text, kind, created_at) VALUES (?, ?, ?, ?, ?)
                """)
            let placementStmt = try db.makeStatement(sql: """
                INSERT INTO container_block (id, container_id, block_id, position, chosen_variant_id,
                  created_at, updated_at, deleted_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """)
            let edgeStmt = try db.makeStatement(sql: """
                INSERT INTO edge (id, source_block_id, target_block_id, type, origin_op, created_at)
                VALUES (?, ?, ?, 'derived_from', ?, ?)
                """)
            let postTagStmt = try db.makeStatement(sql: """
                INSERT INTO post_tag (id, tag_id, post_id, created_at) VALUES (?, ?, ?, ?)
                """)
            let memberStmt = try db.makeStatement(sql: """
                INSERT INTO reading_post (id, reading_id, post_id, position, created_at) VALUES (?, ?, ?, ?, ?)
                """)
            let commentStmt = try db.makeStatement(sql: """
                INSERT INTO block_comment (id, block_id, text, created_at, updated_at) VALUES (?, ?, ?, ?, ?)
                """)

            let base = Probe.iso("2026-07-03T00:00:00Z")
            func at(_ seconds: Int) -> String { Probe.stamp(base.addingTimeInterval(Double(seconds))) }

            for t in 0..<tags {
                let s = at(t)
                try tagStmt.execute(arguments: [Probe.uid(0x7a90_0000, t), "tag\(t)", "topic/tag\(t)", s, s])
            }
            for c in 0..<containers {
                let s = at(600 + c * 5_000)
                try containerStmt.execute(arguments: [
                    Probe.uid(0x0c00_0000, c), "Note \(c)", String(s.prefix(10)), s, s, s, s,
                ])
                for tag in [c % tags, (c + 7) % tags] {
                    try postTagStmt.execute(arguments: [
                        Probe.uid(0x0970_0000, c * 2 + (tag == c % tags ? 0 : 1)),
                        Probe.uid(0x7a90_0000, tag), Probe.uid(0x0c00_0000, c), s,
                    ])
                }
            }
            var v = 0
            var commitN = 0
            let heavyBase = Probe.iso("2026-09-10T00:00:00Z")
            for blockIndex in 0..<blockCount {
                let blockID = Probe.uid(0x0b10_0000, blockIndex)
                let c = containerOfBlock[blockIndex]
                let s = at(700 + blockIndex * 240)
                let takes = (blockIndex % 9 < 5) ? 1 : 2
                var ids: [String] = []
                for k in 0..<takes {
                    let variantID = Probe.uid(0x0a20_0000, v)
                    ids.append(variantID)
                    try variantStmt.execute(arguments: [
                        variantID, blockID, Probe.text(v), String(format: "a%05ld", k), s, s,
                    ])
                    // Savepoints: 150 heavy takes carry 30 quiet ones each, all
                    // inside the 90-day window (nothing prunable); others carry
                    // at most one.
                    if k == 0 && blockIndex % 180 == 11 {
                        for n in 0..<30 {
                            try commitStmt.execute(arguments: [
                                Probe.uid(0x0c90_0000, commitN), variantID, Probe.text(v + n), "auto",
                                Probe.stamp(heavyBase.addingTimeInterval(Double(n) * 2.5 * 86_400)),
                            ])
                            commitN += 1
                        }
                    } else if v % 25 < 20 {
                        try commitStmt.execute(arguments: [
                            Probe.uid(0x0c90_0000, commitN), variantID, Probe.text(v + 1),
                            v % 10 < 7 ? "auto" : "manual", s,
                        ])
                        commitN += 1
                    }
                    v += 1
                }
                variantIDsOfBlock[blockIndex] = ids
                let isReleased = blockIndex >= placedBlocks
                try blockStmt.execute(arguments: [
                    blockID, ids[0], isReleased ? Probe.uid(0x0c00_0000, c) : nil, s, s,
                ])
                try placementStmt.execute(arguments: [
                    Probe.uid(0x0cb0_0000, blockIndex), Probe.uid(0x0c00_0000, c), blockID,
                    String(format: "a%07ld", blockIndex), ids[0], s, s,
                    // A released original's placement was tombstoned by its merge.
                    isReleased ? Probe.stamp(Probe.iso("2026-09-15T00:00:00Z")
                        .addingTimeInterval(Double(blockIndex - placedBlocks) * 60)) : nil,
                ])
                if blockIndex % 54 == 5 {
                    try commentStmt.execute(arguments: [
                        Probe.uid(0x0cc0_0000, blockIndex), blockID, "check this", s, s,
                    ])
                }
            }
            var edgeN = 0
            for merge in merges {
                for source in [merge.sources.0, merge.sources.1] {
                    try edgeStmt.execute(arguments: [
                        Probe.uid(0x0ed0_0000, edgeN), Probe.uid(0x0b10_0000, merge.merged),
                        Probe.uid(0x0b10_0000, source), "merge", at(800 + merge.merged * 240),
                    ])
                    edgeN += 1
                }
            }
            for blockIndex in stride(from: 3, to: placedBlocks, by: 17) where !firstInContainer[blockIndex] {
                try edgeStmt.execute(arguments: [
                    Probe.uid(0x0ed0_0000, edgeN), Probe.uid(0x0b10_0000, blockIndex),
                    Probe.uid(0x0b10_0000, blockIndex - 1), "divide", at(800 + blockIndex * 240),
                ])
                edgeN += 1
            }
            for (r, readingID) in readingIDs.enumerated() {
                for j in 0..<25 {
                    let c = (r * 20 + j) % containers
                    try memberStmt.execute(arguments: [
                        Probe.uid(0x0e90_0000, r * 25 + j), readingID, Probe.uid(0x0c00_0000, c),
                        String(format: "a%04ld", j), at(900 + r * 100 + j),
                    ])
                }
            }
        }
        let seedSQL = clock.now - sqlStart


        // 3. The YOUNG pool's tombstones (never collected — inside the 30-day
        // window), through the REAL delete operations, each on its own stamp
        // (the cascade triggers and the ops' own row work exactly as the app
        // produces them).
        let opsStart = clock.now
        var opsDeletes = 0
        let youngContainerBase = Probe.iso("2026-11-01T00:00:00Z")
        for i in 0..<youngSmall {
            try deleteOp(store, at: youngContainerBase.addingTimeInterval(Double(i) * 3_600)) {
                try $0.deleteContainer(Probe.uid(0x0c00_0000, oldCandidateSmall + i))
            }
            opsDeletes += 1
        }
        let youngReadingBase = Probe.iso("2026-11-10T00:00:00Z")
        for i in 0..<8 {
            try deleteOp(store, at: youngReadingBase.addingTimeInterval(Double(i) * 3_600)) {
                _ = try $0.deleteReading(readingIDs[16 + i])
            }
            opsDeletes += 1
        }
        let youngLone = Array(stride(from: bigFirst, to: placedBlocks, by: 1).filter { $0 % 7 == 4 }
            .prefix(899))
        let youngBlockBase = Probe.iso("2026-10-31T00:00:30Z")
        for (i, blockIndex) in youngLone.enumerated() {
            try deleteOp(store, at: youngBlockBase.addingTimeInterval(Double(i) * 1_800)) {
                try $0.deleteBlock(Probe.uid(0x0b10_0000, blockIndex))
            }
            opsDeletes += 1
        }
        return Base(
            readingIDs: readingIDs, variantIDsOfBlock: variantIDsOfBlock,
            seedSQL: seedSQL, youngOps: clock.now - opsStart, youngDeletes: opsDeletes)
    }

    static let bigFirst = 3_904

    static func deleteOp(_ store: AppDatabase, at date: Date, _ body: (Operations) throws -> Void) throws {
        try withDependencies(deps(store, at: date)) { try body(Operations()) }
    }

    /// Grows the OLD backlog from `previous` (nil = none yet) to `shape` —
    /// the candidates are prefix-selected and stamped by index, so a store
    /// grown 0.5 → 1 → 2 holds exactly the tombstones a fresh seed at each
    /// scale would — then re-lays the sync bookkeeping.
    static func grow(_ store: AppDatabase, _ base: Base, from previous: Shape?, to shape: Shape) throws -> Seeded {
        let clock = ContinuousClock()
        let opsStart = clock.now
        var opsDeletes = 0
        let minute = 60.0
        let oldContainerBase = Probe.iso("2026-10-08T00:00:00Z")
        for i in (previous?.oldContainers ?? 0)..<shape.oldContainers {
            try deleteOp(store, at: oldContainerBase.addingTimeInterval(Double(i) * 47 * minute)) {
                try $0.deleteContainer(Probe.uid(0x0c00_0000, i))
            }
            opsDeletes += 1
        }
        let oldReadingBase = Probe.iso("2026-10-10T00:00:00Z")
        for i in (previous?.oldReadings ?? 0)..<shape.oldReadings {
            try deleteOp(store, at: oldReadingBase.addingTimeInterval(Double(i) * 60 * minute)) {
                _ = try $0.deleteReading(base.readingIDs[i])
            }
            opsDeletes += 1
        }
        let oldLone = Array(stride(from: bigFirst, to: placedBlocks, by: 1).filter { $0 % 7 == 2 }
            .prefix(shape.oldLoneBlocks))
        precondition(oldLone.count == shape.oldLoneBlocks)
        let oldBlockBase = Probe.iso("2026-10-08T00:00:30Z")
        for i in (previous?.oldLoneBlocks ?? 0)..<shape.oldLoneBlocks {
            try deleteOp(store, at: oldBlockBase.addingTimeInterval(Double(i) * 7 * minute)) {
                try $0.deleteBlock(Probe.uid(0x0b10_0000, oldLone[i]))
            }
            opsDeletes += 1
        }
        let oldTakes = Array(stride(from: bigFirst, to: placedBlocks, by: 1)
            .filter { $0 % 7 == 6 && $0 % 9 >= 5 }.prefix(shape.oldLoneTakes))
        precondition(oldTakes.count == shape.oldLoneTakes)
        let oldTakeBase = Probe.iso("2026-10-12T00:00:15Z")
        for i in (previous?.oldLoneTakes ?? 0)..<shape.oldLoneTakes {
            try deleteOp(store, at: oldTakeBase.addingTimeInterval(Double(i) * 60 * minute)) {
                try $0.deleteVariant(base.variantIDsOfBlock[oldTakes[i]][1])
            }
            opsDeletes += 1
        }
        let seedOps = clock.now - opsStart

        // 4. The device is QUIESCENT and fully synced: every synced row has a
        // `sync_row_seq` (tombstoned rows ABOVE the horizon — every deletion
        // since 2026-10-07 published above it; other rows at or below it),
        // the cursor at the account head, the ledger scan point at the
        // ledger's newest entry, and the outbox EMPTY.
        let seqStart = clock.now
        try store.write { db in
            try db.execute(sql: "DELETE FROM sync_row_seq")
            for table in SyncSchema.tables {
                let liveSeq = "1 + (rowid % \(Probe.horizon))"
                let deadSeq = "\(Probe.horizon + 1) + (rowid % \(Probe.head - Probe.horizon - 1))"
                let seq = table.hasTombstone
                    ? "CASE WHEN deleted_at IS NOT NULL THEN \(deadSeq) ELSE \(liveSeq) END"
                    : liveSeq
                try db.execute(sql: """
                    INSERT INTO sync_row_seq (table_name, row_id, server_seq)
                    SELECT '\(table.name)', \(table.primaryKey), \(seq) FROM \(table.name)
                    """)
            }
            try db.execute(
                sql: "INSERT OR REPLACE INTO sync_state (key, value) VALUES ('last_server_seq', ?), ('last_purge_seq', ?)",
                arguments: [String(Probe.head), String(Probe.ledgerScanPoint)])
            try db.execute(sql: "DELETE FROM sync_outbox")
        }
        let seedSeqs = clock.now - seqStart

        var counts: [String: Int] = [:]
        try store.read { db in
            for table in ["container", "block", "variant", "commit_point", "container_block", "edge",
                          "reading", "reading_post", "post_tag", "block_comment", "sync_row_seq",
                          "sync_outbox", "purge_intent", "search_doc"] {
                counts[table] = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM \(table)") ?? 0
            }
            for table in ["container", "block", "variant", "reading", "container_block"] {
                counts["\(table).tombstoned"] = try Int.fetchOne(
                    db, sql: "SELECT COUNT(*) FROM \(table) WHERE deleted_at IS NOT NULL") ?? 0
            }
        }
        return Seeded(
            rowCounts: counts, opsDeletes: base.youngDeletes + opsDeletes, seedSQL: base.seedSQL,
            seedOps: base.youngOps + seedOps, seedSeqs: seedSeqs)
    }
}

// MARK: - Timing helpers

private func ms(_ d: Duration) -> String {
    let value = Double(d.components.seconds) * 1_000 + Double(d.components.attoseconds) / 1e15
    return String(format: "%.1f ms", value)
}

private func msValue(_ d: Duration) -> Double {
    Double(d.components.seconds) * 1_000 + Double(d.components.attoseconds) / 1e15
}

private func line(_ tag: String, _ text: String) {
    print("PURGE-PROBE|\(tag)| \(text)")
}

// MARK: - The probe

@Suite(
    "Purge janitor cost at her library's shape (gated measure)",
    .serialized,
    .enabled(if: ProcessInfo.processInfo.environment["VX1110_PROBE"] == "1"))
struct PurgeSweepCostProbe {
    enum StoreKind: String, Sendable { case inMemory, onDiskEncrypted }

    /// A seeded store at scale 1 (E-4's backlog); an on-disk store's WAL folded into the file, as a
    /// long-lived store's would be.
    private func seededStore(_ kind: StoreKind) throws -> (store: AppDatabase, dir: URL?, seeded: Seeded) {
        let store: AppDatabase
        var dir: URL?
        switch kind {
        case .inMemory:
            store = try AppDatabase.inMemory()
        case .onDiskEncrypted:
            let folder = FileManager.default.temporaryDirectory
                .appendingPathComponent("variorum-purge-probe-\(UUID().uuidString)", isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            store = try AppDatabase.onDisk(url: folder.appendingPathComponent("variorum.sqlite"), key: StoreKey.mint())
            dir = folder
        }
        let seeded = try Seeder.seed(store, Shape(scale: 1))
        if dir != nil {
            try store.writeWithoutTransaction { db in try db.execute(sql: "PRAGMA wal_checkpoint(TRUNCATE)") }
        }
        return (store, dir, seeded)
    }

    private func calls(_ transport: ProbeTransport) async -> String {
        await transport.calls.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: " ")
    }

    // MARK: Nothing eligible

    @Test func inMemoryNothingEligible() async throws { try await nothingEligible(.inMemory) }
    @Test func onDiskEncryptedNothingEligible() async throws { try await nothingEligible(.onDiskEncrypted) }

    private func nothingEligible(_ kind: StoreKind) async throws {
        let (store, dir, seeded) = try seededStore(kind)
        defer { if let dir { try? FileManager.default.removeItem(at: dir) } }
        let tag = "nothing-eligible \(kind.rawValue)"
        line(tag, "seed: SQL \(ms(seeded.seedSQL)) · ops deletes \(seeded.opsDeletes) in \(ms(seeded.seedOps))")
        let transport = ProbeTransport(horizon: Probe.horizon)
        let world = Seeder.deps(store, at: Probe.now)
        for run in 1...3 {
            await transport.resetCalls()
            let clock = ContinuousClock()
            let start = clock.now
            let report = try await withDependencies(world) {
                try await PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider()).sweep()
            }
            line(tag, "run \(run) SWEEP: \(ms(clock.now - start)) · deferred=\(report.familiesDeferred) purged=\(report.familiesPurged) left=\(report.rootsLeftForNextSweep) · calls \(await calls(transport))")
        }
    }

    // MARK: The eligible drain

    @Test func inMemoryEligibleDrain() async throws { try await eligibleDrain(.inMemory) }
    @Test func onDiskEncryptedEligibleDrain() async throws { try await eligibleDrain(.onDiskEncrypted) }

    private func eligibleDrain(_ kind: StoreKind) async throws {
        let (store, dir, seeded) = try seededStore(kind)
        defer { if let dir { try? FileManager.default.removeItem(at: dir) } }
        let tag = "drain \(kind.rawValue)"
        line(tag, "seed: SQL \(ms(seeded.seedSQL)) · ops deletes \(seeded.opsDeletes) in \(ms(seeded.seedOps))")
        let transport = ProbeTransport(horizon: Probe.head)
        let world = Seeder.deps(store, at: Probe.now)
        let clock = ContinuousClock()
        let start = clock.now
        var sweeps = 0, purged = 0, rows = 0, longest = Duration.zero
        while sweeps < 500 {
            let sweepStart = clock.now
            let report = try await withDependencies(world) {
                try await PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider()).sweep()
            }
            longest = max(longest, clock.now - sweepStart)
            sweeps += 1
            purged += report.familiesPurged
            rows += report.rowsPurgedLocally
            if report.familiesPurged == 0 && report.rootsLeftForNextSweep == 0 { break }
        }
        let total = clock.now - start
        line(tag, String(
            format: "DRAIN to quiescence: %@ in %ld sweeps (the longest %@) · purged=%ld rows=%ld · per purged family %.3f ms",
            ms(total), sweeps, ms(longest), purged, rows, msValue(total) / Double(max(purged, 1))))
        line(tag, "calls \(await calls(transport))")
    }

    // MARK: The ledger reconciliation

    @Test func inMemoryLedgerReconciliation() async throws { try await ledgerReconciliation(.inMemory) }
    @Test func onDiskEncryptedLedgerReconciliation() async throws { try await ledgerReconciliation(.onDiskEncrypted) }

    private func ledgerReconciliation(_ kind: StoreKind) async throws {
        let (store, dir, seeded) = try seededStore(kind)
        defer { if let dir { try? FileManager.default.removeItem(at: dir) } }
        let tag = "ledger \(kind.rawValue)"
        line(tag, "seed: SQL \(ms(seeded.seedSQL)) · ops deletes \(seeded.opsDeletes) in \(ms(seeded.seedOps))")
        let clock = ContinuousClock()
        let pageStart = clock.now
        // ONE seq per FAMILY (one `executePurge` is one family and one granted seq); a row an earlier
        // family already named is named once.
        let (families, entries): (Int, [SyncPurgedRecord]) = try await store.read { db in
            var seen: Set<SyncPurgeTarget> = []
            var out: [SyncPurgedRecord] = []
            var families = 0
            var seq = Probe.ledgerScanPoint
            for (root, _) in try PurgeJanitor.collectRoots(db, horizon: Probe.head, now: Probe.now) {
                let family = try PurgeFamily.expand(db, roots: [root])
                guard try PurgeJanitor.familyVerdict(db, family, horizon: Probe.head, road: .transported)
                    == .eligibleSynced else { continue }
                families += 1
                seq += 1
                for row in family.orderedRows where seen.insert(row).inserted {
                    out.append(SyncPurgedRecord(table: row.table, rowID: row.rowID, purgedSeq: seq))
                }
            }
            return (families, out)
        }
        line(tag, "page: \(families) families (seq groups) · \(entries.count) entries (built in \(ms(clock.now - pageStart)))")
        let transport = ProbeTransport(horizon: Probe.horizon)
        await transport.setLedgerPage(SyncPurgeLedgerPage(floor: 0, entries: entries))
        let world = Seeder.deps(store, at: Probe.now)
        let start = clock.now
        let dropped = try await withDependencies(world) {
            try await PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider()).reconcileLedger()
        }
        let time = clock.now - start
        line(tag, String(
            format: "RECONCILE_LEDGER (one write a seq group): %@ · rows dropped=%ld · per family %.3f ms",
            ms(time), dropped, msValue(time) / Double(max(families, 1))))
        let left = try await store.read { db in
            try PurgeJanitor.collectRoots(db, horizon: Probe.head, now: Probe.now).count
        }
        line(tag, "after: roots still collected \(left)")
    }
}
