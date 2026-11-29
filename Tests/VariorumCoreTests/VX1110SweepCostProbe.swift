//
//  VX1110SweepCostProbe.swift
//  VariorumCoreTests
//
//  VX-1110 M1 — a THROWAWAY timing probe (not a pin, not part of any PR as
//  written; the record is notes/plans/vx-1110/measure-1-sweep-cost.md).
//
//  It times ONE `PurgeJanitor.sweep()` and ONE `reconcileLedger()` over a
//  store shaped like the record's E-4 backlog: every 30-day tombstone root's
//  family carries `sync_row_seq` entries ABOVE the horizon the probe's fake
//  transport answers, so every family's verdict is `.deferred` and nothing
//  purges. It asserts nothing a slow machine could fail: it prints.
//
//  Gated: runs only with VX1110_PROBE=1 in the environment, so a whole-suite
//  run never pays for it.
//

import Dependencies
import Foundation
import GRDB
import SQLCipher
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
    print("VX1110|\(tag)| \(text)")
}

// MARK: - The probe

@Suite(
    "VX-1110 M1 — the sweep's cost at her library's shape (throwaway probe)",
    .serialized,
    .enabled(if: ProcessInfo.processInfo.environment["VX1110_PROBE"] == "1"))
struct VX1110SweepCostProbe {
    enum StoreKind: String, Sendable { case inMemory, onDiskEncrypted }

    private func makeStore(_ kind: StoreKind) throws -> (AppDatabase, URL?) {
        switch kind {
        case .inMemory:
            return (try AppDatabase.inMemory(), nil)
        case .onDiskEncrypted:
            let dir = FileManager.default.temporaryDirectory
                .appendingPathComponent("variorum-vx1110-\(UUID().uuidString)", isDirectory: true)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let url = dir.appendingPathComponent("variorum.sqlite")
            return (try AppDatabase.onDisk(url: url, key: StoreKey.mint()), dir)
        }
    }

    private func fileSizes(_ dir: URL?) -> String {
        guard let dir else { return "n/a (in-memory)" }
        let names = ["variorum.sqlite", "variorum.sqlite-wal", "variorum.sqlite-shm"]
        return names.map { name -> String in
            let size = (try? FileManager.default.attributesOfItem(
                atPath: dir.appendingPathComponent(name).path)[.size] as? Int) ?? 0
            return "\(name.replacingOccurrences(of: "variorum.sqlite", with: "db"))=\(size / 1_048_576) MB"
        }.joined(separator: " ")
    }

    /// One store, seeded once (the live library + the young pool), then the
    /// OLD backlog grown through `shapes` in order, measured at each.
    private func probe(_ kind: StoreKind, _ shapes: [Shape], runs: Int = 3) async throws {
        let (store, dir) = try makeStore(kind)
        defer { if let dir { try? FileManager.default.removeItem(at: dir) } }
        let base = try Seeder.seedBase(store)
        var previous: Shape?
        for shape in shapes {
            let seeded = try Seeder.grow(store, base, from: previous, to: shape)
            previous = shape
            if dir != nil {
                // A long-lived store's WAL is small; fold the seed's into the file.
                try store.writeWithoutTransaction { db in
                    try db.execute(sql: "PRAGMA wal_checkpoint(TRUNCATE)")
                }
            }
            try await measure(kind, shape, store, dir, seeded, runs: runs)
        }
    }

    private func measure(
        _ kind: StoreKind, _ shape: Shape, _ store: AppDatabase, _ dir: URL?, _ seeded: Seeded, runs: Int
    ) async throws {
        let tag = "\(kind.rawValue) x\(shape.scale)"
        #if DEBUG
        line(tag, "build: DEBUG")
        #else
        line(tag, "build: RELEASE")
        #endif
        line(tag, "shape: \(shape)")
        line(tag, "seed: SQL \(ms(seeded.seedSQL)) · ops deletes \(seeded.opsDeletes) in \(ms(seeded.seedOps)) · seqs+outbox \(ms(seeded.seedSeqs))")
        line(tag, "rows: \(seeded.rowCounts.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: " "))")
        line(tag, "files: \(fileSizes(dir))")

        let transport = ProbeTransport(horizon: Probe.horizon)
        let keyProvider = FixedSyncKeyProvider()
        let world = Seeder.deps(store, at: Probe.now)

        for run in 1...runs {
            let clock = ContinuousClock()

            // A. The whole sweep, exactly as the scheduler calls it.
            await transport.resetCalls()
            let sweepStart = clock.now
            let report = try await withDependencies(world) {
                try await PurgeJanitor(transport: transport, keyProvider: keyProvider).sweep()
            }
            let sweepTime = clock.now - sweepStart
            let sweepCalls = await transport.calls
            line(tag, "run \(run) SWEEP: \(ms(sweepTime)) · deferred=\(report.familiesDeferred) purged=\(report.familiesPurged) stale=\(report.staleIntentsCompleted) pruneMinted=\(report.pruneIntentsMinted) ledgerDropped=\(report.ledgerRowsDropped) noHorizon=\(report.skippedNoHorizon) · calls \(sweepCalls.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: " "))")

            // B. reconcileLedger alone (an empty page above the scan point).
            await transport.resetCalls()
            let ledgerStart = clock.now
            let dropped = try await withDependencies(world) {
                try await PurgeJanitor(transport: transport, keyProvider: keyProvider).reconcileLedger()
            }
            let ledgerTime = clock.now - ledgerStart
            line(tag, "run \(run) RECONCILE_LEDGER: \(ms(ledgerTime)) · dropped=\(dropped) · calls \(await transport.calls.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: " "))")

            // C. collectRoots alone (its own read, as the sweep's step 3).
            let collectStart = clock.now
            let roots = try await store.read { db in
                try PurgeJanitor.collectRoots(db, horizon: Probe.horizon, now: Probe.now)
            }
            let collectTime = clock.now - collectStart
            var rootsByKind: [String: Int] = [:]
            for root in roots { rootsByKind[root.root.table, default: 0] += 1 }
            line(tag, "run \(run) COLLECT_ROOTS: \(ms(collectTime)) · roots=\(roots.count) (expected \(shape.expectedRoots)) by kind \(rootsByKind.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: " "))")

            // D. The sweep's step 4 replayed root by root (one read each, as the
            // sweep does), timed by kind: expansion and verdict separately.
            var perKind: [String: (n: Int, expand: Duration, verdict: Duration, rows: Int, maxRows: Int)] = [:]
            var verdicts: [String: Int] = [:]
            let loopStart = clock.now
            for (root, _) in roots {
                let outcome = try await store.read { db -> (String, Duration, Duration, Int, String?) in
                    let inner = ContinuousClock()
                    let t0 = inner.now
                    let family = try PurgeFamily.expand(db, roots: [root])
                    let t1 = inner.now
                    let verdict = try PurgeJanitor.familyVerdict(
                        db, family, horizon: Probe.horizon, road: .transported)
                    let t2 = inner.now
                    var diagnosis: String?
                    if verdict == .stale {
                        // Which live rows of a tombstoned kind does the family hold?
                        var live: [String] = []
                        for target in family.orderedRows
                        where ["container", "reading", "block", "variant", "block_comment"].contains(target.table) {
                            let isLive = try Bool.fetchOne(
                                db, sql: "SELECT deleted_at IS NULL FROM \(target.table) WHERE id = ?",
                                arguments: [target.rowID]) ?? false
                            if isLive { live.append("\(target.table):\(target.rowID)") }
                        }
                        diagnosis = "root \(root.table):\(root.rowID) · family \(family.rows.count) rows · stranded originals \(family.strandedOriginals.sorted()) · live rows of tombstoned kinds \(live)"
                    }
                    return ("\(verdict)", t1 - t0, t2 - t1, family.rows.count, diagnosis)
                }
                if let diagnosis = outcome.4, run == 1 { line(tag, "STALE \(diagnosis)") }
                verdicts[outcome.0, default: 0] += 1
                var entry = perKind[root.table] ?? (0, .zero, .zero, 0, 0)
                entry.n += 1
                entry.expand += outcome.1
                entry.verdict += outcome.2
                entry.rows += outcome.3
                entry.maxRows = max(entry.maxRows, outcome.3)
                perKind[root.table] = entry
            }
            let loopTime = clock.now - loopStart
            line(tag, "run \(run) ROOT_LOOP: \(ms(loopTime)) · verdicts \(verdicts.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: " "))")
            for (kindName, e) in perKind.sorted(by: { $0.key < $1.key }) {
                let total = msValue(e.expand + e.verdict)
                line(tag, String(
                    format: "run %ld PER_KIND %@: n=%ld · expand %.1f ms + verdict %.1f ms = %.1f ms · per root %.3f ms · family rows total %ld (avg %.1f, max %ld)",
                    run, kindName, e.n, msValue(e.expand), msValue(e.verdict), total,
                    total / Double(max(e.n, 1)), e.rows, Double(e.rows) / Double(max(e.n, 1)), e.maxRows))
            }

            // E. Step 5's pruning candidate read alone.
            let pruneStart = clock.now
            let prunable = try await store.read { db in
                try PurgeJanitor.prunableSavepoints(db, takesPerPass: 64, now: Probe.now)
            }
            line(tag, "run \(run) PRUNABLE_SAVEPOINTS: \(ms(clock.now - pruneStart)) · prunable=\(prunable.count)")

            // F. The four tombstone arms of collectRoots, each alone (the SQL
            // copied verbatim from PurgeJanitor.collectRoots).
            let cutoff = TrashWindow.cutoffStamp(now: Probe.now)
            let arms: [(String, String)] = [
                ("container", "SELECT id FROM container WHERE deleted_at IS NOT NULL AND deleted_at < :cutoff ORDER BY id"),
                ("reading", "SELECT id FROM reading WHERE deleted_at IS NOT NULL AND deleted_at < :cutoff ORDER BY id"),
                ("block", """
                    SELECT b.id FROM block b
                    WHERE b.deleted_at IS NOT NULL AND b.deleted_at < :cutoff
                      AND NOT EXISTS (
                        SELECT 1 FROM container_block cb
                        JOIN container cc ON cc.id = cb.container_id
                        WHERE cb.block_id = b.id
                          AND cb.deleted_at = b.deleted_at
                          AND cc.deleted_at = b.deleted_at)
                    ORDER BY b.id
                    """),
                ("variant", """
                    SELECT v.id FROM variant v
                    JOIN block b ON b.id = v.block_id AND b.deleted_at IS NULL
                    WHERE v.deleted_at IS NOT NULL AND v.deleted_at < :cutoff
                    ORDER BY v.id
                    """),
            ]
            var armLines: [String] = []
            for (name, sql) in arms {
                let start = clock.now
                let count = try await store.read { db in
                    try String.fetchAll(db, sql: sql, arguments: ["cutoff": cutoff]).count
                }
                armLines.append("\(name)=\(count) in \(ms(clock.now - start))")
            }
            line(tag, "run \(run) COLLECT_ARMS: \(armLines.joined(separator: " · "))")
            if run == 1 {
                for (name, sql) in arms {
                    let plan = try await store.read { db in
                        try Row.fetchAll(db, sql: "EXPLAIN QUERY PLAN " + sql, arguments: ["cutoff": cutoff])
                            .map { $0["detail"] as String? ?? "" }
                    }
                    line(tag, "plan \(name): \(plan.joined(separator: " | "))")
                }
                try await statementBreakdown(tag, store, roots)
            }
        }

        // After three sweeps: nothing was purged, nothing written to the outbox.
        let after = try await store.read { db in
            (try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM sync_outbox") ?? 0,
             try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM block") ?? 0,
             try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM purge_intent") ?? 0)
        }
        line(tag, "after: outbox=\(after.0) blocks=\(after.1) (seeded \(seeded.rowCounts["block"] ?? -1)) purge_intent=\(after.2)")
    }

    /// G. `PurgeFamily.expand`'s statements one at a time (SQL copied verbatim
    /// from `PurgeFamily.swift`), over the first 200 block roots and every
    /// container root's own statements: total and per-call time, and each
    /// statement's plan. Run 1 only.
    private func statementBreakdown(
        _ tag: String, _ store: AppDatabase,
        _ roots: [(root: SyncPurgeTarget, localOnlyIntent: Bool)]
    ) async throws {
        @Sendable func json(_ ids: [String]) -> String {
            String(data: try! JSONEncoder().encode(ids), encoding: .utf8)!
        }
        let blockStatements: [(String, String, @Sendable (String) -> StatementArguments)] = [
            ("variant by block", "SELECT id FROM variant WHERE block_id = ?", { [$0] }),
            ("commit_point by block's takes",
             "SELECT id FROM commit_point WHERE variant_id IN (SELECT id FROM variant WHERE block_id = ?)", { [$0] }),
            ("container_block by block", "SELECT id FROM container_block WHERE block_id = ?", { [$0] }),
            ("edge either side", "SELECT id FROM edge WHERE source_block_id = ? OR target_block_id = ?", { [$0, $0] }),
            ("block_tag by block", "SELECT id FROM block_tag WHERE block_id = ?", { [$0] }),
            ("block_comment by block", "SELECT id FROM block_comment WHERE block_id = ?", { [$0] }),
            ("canvas_layout by block", "SELECT id FROM canvas_layout WHERE block_id = ?", { [$0] }),
            ("lens_choice by block", "SELECT id FROM lens_choice WHERE block_id = ?", { [$0] }),
            ("stranded: ancestors (one-block family)", """
                WITH RECURSIVE anc(id) AS (
                  SELECT e.target_block_id FROM edge e
                  WHERE e.source_block_id IN (SELECT value FROM json_each(?))
                    AND e.type = 'derived_from'
                  UNION
                  SELECT e.target_block_id FROM edge e
                  JOIN anc a ON e.source_block_id = a.id
                  WHERE e.type = 'derived_from'
                )
                SELECT DISTINCT b.id FROM anc
                JOIN block b ON b.id = anc.id
                WHERE b.deleted_at IS NULL AND b.archived_at IS NULL
                  AND NOT EXISTS (
                    SELECT 1 FROM container_block placed
                    WHERE placed.block_id = b.id AND placed.deleted_at IS NULL)
                """, { [json([$0])] }),
            ("verdict: sync_row_seq by row",
             "SELECT server_seq FROM sync_row_seq WHERE table_name = 'block' AND row_id = ?", { [$0] }),
            ("verdict: outbox by row",
             "SELECT EXISTS (SELECT 1 FROM sync_outbox WHERE table_name = 'block' AND row_id = ?)", { [$0] }),
        ]
        let containerStatements: [(String, String, @Sendable (String) -> StatementArguments)] = [
            ("lens by container", "SELECT id FROM lens WHERE container_id = ?", { [$0] }),
            ("canvas_layout by container", "SELECT id FROM canvas_layout WHERE container_id = ?", { [$0] }),
            ("reference by container", "SELECT id FROM reference WHERE container_id = ?", { [$0] }),
            ("post_tag by post", "SELECT id FROM post_tag WHERE post_id = ?", { [$0] }),
            ("reading_post by post", "SELECT id FROM reading_post WHERE post_id = ?", { [$0] }),
            ("container_block by container", "SELECT id FROM container_block WHERE container_id = ?", { [$0] }),
            ("member blocks", """
                SELECT DISTINCT b.id FROM block b
                JOIN container_block cb ON cb.block_id = b.id AND cb.container_id = ?
                JOIN container c ON c.id = ?
                WHERE (c.deleted_at IS NOT NULL
                       AND b.deleted_at IS NOT NULL AND b.deleted_at = c.deleted_at)
                   OR (c.deleted_at IS NULL
                       AND b.deleted_at IS NULL AND cb.deleted_at IS NULL)
                """, { [$0, $0] }),
        ]
        let pageFacts = try await store.read { db in
            try ["page_size", "cache_size", "page_count", "freelist_count"].map { pragma in
                "\(pragma)=\(try Int.fetchOne(db, sql: "PRAGMA \(pragma)") ?? -1)"
            }.joined(separator: " ")
        }
        line(tag, "pages: \(pageFacts)")
        let blockIDs = Array(roots.filter { $0.root.table == "block" }.prefix(200).map(\.root.rowID))
        let containerIDs = roots.filter { $0.root.table == "container" }.map(\.root.rowID)
        for (label, ids, statements) in [
            ("block", blockIDs, blockStatements), ("container", containerIDs, containerStatements),
        ] {
            for (name, sql, args) in statements {
                let result = try await store.read { db -> (Duration, Int, [String], Int, Int) in
                    let clock = ContinuousClock()
                    var total = Duration.zero
                    var rows = 0
                    // Page-cache misses and hits on this connection across the
                    // calls (SQLITE_DBSTATUS_CACHE_MISS / _HIT, reset first).
                    var current: Int32 = 0, high: Int32 = 0
                    _ = sqlite3_db_status(db.sqliteConnection, SQLITE_DBSTATUS_CACHE_MISS, &current, &high, 1)
                    _ = sqlite3_db_status(db.sqliteConnection, SQLITE_DBSTATUS_CACHE_HIT, &current, &high, 1)
                    for id in ids {
                        let start = clock.now
                        rows += try String.fetchAll(db, sql: sql, arguments: args(id)).count
                        total += clock.now - start
                    }
                    _ = sqlite3_db_status(db.sqliteConnection, SQLITE_DBSTATUS_CACHE_MISS, &current, &high, 1)
                    let misses = Int(current)
                    _ = sqlite3_db_status(db.sqliteConnection, SQLITE_DBSTATUS_CACHE_HIT, &current, &high, 1)
                    let hits = Int(current)
                    let plan = try Row.fetchAll(
                        db, sql: "EXPLAIN QUERY PLAN " + sql, arguments: args(ids.first ?? ""))
                        .map { $0["detail"] as String? ?? "" }
                    return (total, rows, plan, misses, hits)
                }
                let calls = Double(max(ids.count, 1))
                line(tag, String(
                    format: "STMT %@ roots × %ld · %@: total %.1f ms · per call %.3f ms · rows %ld · cache misses/call %.0f hits/call %.0f · plan %@",
                    label, ids.count, name, msValue(result.0), msValue(result.0) / calls,
                    result.1, Double(result.3) / calls, Double(result.4) / calls,
                    result.2.joined(separator: " | ")))
            }
        }
    }

    @Test func inMemoryAtHerShape() async throws {
        try await probe(.inMemory, [Shape(scale: 1)])
    }

    @Test func onDiskEncryptedAtHerShape() async throws {
        try await probe(.onDiskEncrypted, [Shape(scale: 1)])
    }

    /// The page-read diagnostic: a FRESH on-disk store at her shape, the
    /// statement breakdown three times (no sweeps), with cache-miss counts.
    @Test func onDiskEncryptedPageReads() async throws {
        let (store, dir) = try makeStore(.onDiskEncrypted)
        defer { if let dir { try? FileManager.default.removeItem(at: dir) } }
        let seeded = try Seeder.seed(store, Shape(scale: 1))
        try store.writeWithoutTransaction { db in
            try db.execute(sql: "PRAGMA wal_checkpoint(TRUNCATE)")
        }
        let tag = "pageReads onDiskEncrypted x1.0"
        line(tag, "seed: SQL \(ms(seeded.seedSQL)) · ops deletes \(seeded.opsDeletes) in \(ms(seeded.seedOps)) · files: \(fileSizes(dir))")
        let roots = try await store.read { db in
            try PurgeJanitor.collectRoots(db, horizon: Probe.horizon, now: Probe.now)
        }
        for pass in 1...3 {
            var loads = [Double](repeating: 0, count: 3)
            _ = getloadavg(&loads, 3)
            line(tag, String(format: "pass %ld · load average %.2f %.2f %.2f", pass, loads[0], loads[1], loads[2]))
            try await statementBreakdown("\(tag) pass \(pass)", store, roots)
        }
    }

    /// The halve-and-double runs: ONE seeded store, the old backlog grown
    /// 696 → 1,391 → 2,782 roots, measured at each step.
    @Test func inMemoryScaling() async throws {
        try await probe(.inMemory, [Shape(scale: 0.5), Shape(scale: 1), Shape(scale: 2)])
    }

    @Test func onDiskEncryptedScaling() async throws {
        try await probe(.onDiskEncrypted, [Shape(scale: 0.5), Shape(scale: 1), Shape(scale: 2)])
    }

    // MARK: - VX-1110 Unit A's measure (notes/plans/vx-1110/batch-a.md)

    /// THE DRAIN: the 1,391-root backlog made ELIGIBLE — the fake answers a
    /// horizon at the account head, so every family's publication has crossed
    /// it — and one sweep drains it with a fake `executePurge` (no network: the
    /// real one adds one server call per family). Timed once; a drain is
    /// destructive.
    @Test func inMemoryEligibleDrain() async throws { try await eligibleDrain(.inMemory) }
    @Test func onDiskEncryptedEligibleDrain() async throws { try await eligibleDrain(.onDiskEncrypted) }

    private func eligibleDrain(_ kind: StoreKind) async throws {
        let (store, dir) = try makeStore(kind)
        defer { if let dir { try? FileManager.default.removeItem(at: dir) } }
        let seeded = try Seeder.seed(store, Shape(scale: 1))
        if dir != nil {
            try store.writeWithoutTransaction { db in try db.execute(sql: "PRAGMA wal_checkpoint(TRUNCATE)") }
        }
        let tag = "drain \(kind.rawValue) x1.0"
        line(tag, "seed: SQL \(ms(seeded.seedSQL)) · ops deletes \(seeded.opsDeletes) in \(ms(seeded.seedOps))")
        let transport = ProbeTransport(horizon: Probe.head)
        let world = Seeder.deps(store, at: Probe.now)
        let clock = ContinuousClock()
        let start = clock.now
        let report = try await withDependencies(world) {
            try await PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider()).sweep()
        }
        let time = clock.now - start
        let calls = await transport.calls
        line(tag, String(
            format: "SWEEP (drain): %@ · purged=%ld rows=%ld deferred=%ld stale=%ld · per purged family %.3f ms",
            ms(time), report.familiesPurged, report.rowsPurgedLocally, report.familiesDeferred,
            report.staleIntentsCompleted, msValue(time) / Double(max(report.familiesPurged, 1))))
        line(tag, "calls \(calls.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }.joined(separator: " "))")
        let left = try await store.read { db in
            try PurgeJanitor.collectRoots(db, horizon: Probe.head, now: Probe.now).count
        }
        line(tag, "after: roots still collected \(left)")
    }

    /// THE LEDGER RECONCILIATION: the page another device's drain of the same
    /// backlog would hand this one — every row of every eligible family, once,
    /// above the scan point — dropped by ONE `reconcileLedger()` (one write
    /// transaction, one `PurgeFamily.expand` over every present entry).
    @Test func inMemoryLedgerReconciliation() async throws { try await ledgerReconciliation(.inMemory) }
    @Test func onDiskEncryptedLedgerReconciliation() async throws {
        try await ledgerReconciliation(.onDiskEncrypted)
    }

    private func ledgerReconciliation(_ kind: StoreKind) async throws {
        let (store, dir) = try makeStore(kind)
        defer { if let dir { try? FileManager.default.removeItem(at: dir) } }
        let seeded = try Seeder.seed(store, Shape(scale: 1))
        if dir != nil {
            try store.writeWithoutTransaction { db in try db.execute(sql: "PRAGMA wal_checkpoint(TRUNCATE)") }
        }
        let tag = "ledger \(kind.rawValue) x1.0"
        line(tag, "seed: SQL \(ms(seeded.seedSQL)) · ops deletes \(seeded.opsDeletes) in \(ms(seeded.seedOps))")
        let clock = ContinuousClock()
        let pageStart = clock.now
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
                for row in family.orderedRows where seen.insert(row).inserted {
                    seq += 1
                    out.append(SyncPurgedRecord(table: row.table, rowID: row.rowID, purgedSeq: seq))
                }
            }
            return (families, out)
        }
        line(tag, "page: \(families) families · \(entries.count) entries (built in \(ms(clock.now - pageStart)))")
        let transport = ProbeTransport(horizon: Probe.horizon)
        await transport.setLedgerPage(SyncPurgeLedgerPage(floor: 0, entries: entries))
        let world = Seeder.deps(store, at: Probe.now)
        let start = clock.now
        let dropped = try await withDependencies(world) {
            try await PurgeJanitor(transport: transport, keyProvider: FixedSyncKeyProvider()).reconcileLedger()
        }
        let time = clock.now - start
        line(tag, String(
            format: "RECONCILE_LEDGER (1 write): %@ · rows dropped=%ld · per family %.3f ms",
            ms(time), dropped, msValue(time) / Double(max(families, 1))))
        let left = try await store.read { db in
            try PurgeJanitor.collectRoots(db, horizon: Probe.head, now: Probe.now).count
        }
        line(tag, "after: roots still collected \(left)")
    }
}
