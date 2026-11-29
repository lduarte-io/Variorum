//
//  VX1110FamilyScanTests.swift
//  VariorumCoreTests
//
//  VX-1110 Unit A, A2 — the family expansion reads the family, never a whole
//  table (notes/plans/vx-1110/batch-a.md; the traces are notes/plans/vx-1110/
//  trace-1-janitor-cost.md Q2 and measure-1-sweep-cost.md, "WHERE THE TIME GOES").
//
//  The mechanism (traced, measured at her shape): two statements inside
//  `PurgeFamily.expand` read a whole table for every family. (1) A block's
//  placements, `container_block WHERE block_id = ?`: both indexes leading with
//  `block_id` are PARTIAL (`uq_cblock_ownership` on live rows,
//  `idx_cblock_dead_block` on dead ones), and a query naming neither condition
//  can use neither — so the placement table is read once per block of every
//  family. (2) The stranded-originals ancestor query: stats-free, the planner
//  walks every block and only then consults the (usually empty) ancestor set —
//  so the block table is read once per family that holds a block, lineage or not.
//

import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// MARK: - The world

/// A store with lineage of every kind the expansion follows, live and dead
/// placements, stranded and archived originals, and a root of every kind.
private struct LineageWorld {
    var roots: [SyncPurgeTarget]
    var blocks: [String]
    var familyBlockSets: [Set<String>]

    static func build(_ ops: Operations, _ db: AppDatabase) throws -> LineageWorld {
        let note = try ops.createPost(title: "lineage", profile: .generic)
        let a = try ops.seedBlock(in: note.id, text: "Alpha one. Alpha two.")
        let b = try ops.seedBlock(in: note.id, text: "Beta one.")
        let c = try ops.seedBlock(in: note.id, text: "Gamma one.")
        let d = try ops.seedBlock(in: note.id, text: "Delta one. Delta two.")
        let x = try ops.seedBlock(in: note.id, text: "Kappa one. Kappa two.")
        _ = try ops.seedBlock(in: note.id, text: "Stays.")
        let a2 = try ops.divide(a.block.id, cut: 11)                      // a2 derived from a
        let merged = try ops.merge(b.block.id, c.block.id)                // b, c released: live, unplaced
        _ = try ops.branchVariant(d.block.id, from: d.variant.id)
        let w = try ops.divideW(d.block.id, cuts: [d.variant.id: 11])     // d released whole
        _ = try ops.divide(x.block.id, cut: 11)                           // x2 derived from x
        try ops.archiveBlock(x.block.id)                                  // an ARCHIVED ancestor
        let other = try ops.createPost(title: "elsewhere", profile: .generic)
        let e = try ops.seedBlock(in: other.id, text: "Epsilon.")
        try ops.deleteBlock(e.block.id)                                   // a dead placement…
        _ = try ops.restoreBlock(e.block.id)                              // …and a live one
        try ops.moveBlock(a2.block.id, to: other.id)
        _ = try ops.placeBlock(d.block.id, in: other.id)                 // the released original placed again:
                                                                          // a live AND a dead placement
        let kept = try ops.commit(a.variant.id, message: "kept")
        let spare = try ops.branchVariant(a.block.id, from: a.variant.id)
        try ops.deleteVariant(spare.id)
        try ops.deleteBlock(merged.block.id)                              // strands b and c
        try ops.deleteBlock(w.second.block.id)
        let doomed = try ops.createPost(title: "doomed", profile: .generic)
        let f = try ops.seedBlock(in: doomed.id, text: "Phi one. Phi two.")
        _ = try ops.divide(f.block.id, cut: 9)
        try ops.deleteContainer(doomed.id)
        let book = try ops.createReading(name: "a book", kind: .book)
        _ = try ops.deleteReading(book.id)

        let roots = [
            SyncPurgeTarget(table: "container", rowID: doomed.id),
            SyncPurgeTarget(table: "container", rowID: note.id),        // a LIVE root: the purge-wins roads
            SyncPurgeTarget(table: "block", rowID: merged.block.id),
            SyncPurgeTarget(table: "block", rowID: w.second.block.id),
            SyncPurgeTarget(table: "block", rowID: e.block.id),
            SyncPurgeTarget(table: "variant", rowID: spare.id),
            SyncPurgeTarget(table: "reading", rowID: book.id),
            SyncPurgeTarget(table: "commit_point", rowID: kept.id),
        ]
        let blocks = try db.read { try String.fetchAll($0, sql: "SELECT id FROM block ORDER BY id") }
        var sets: [Set<String>] = [Set(blocks)]
        for root in roots {
            let family = try db.read { try PurgeFamily.expand($0, roots: [root]) }
            sets.append(family.ids(in: "block"))
        }
        return LineageWorld(roots: roots, blocks: blocks, familyBlockSets: sets)
    }
}

// MARK: - The plan reader

private final class StatementCapture: @unchecked Sendable {
    private let lock = NSLock()
    private var statements: [String] = []
    func append(_ sql: String) { lock.withLock { statements.append(sql) } }
    var all: [String] { lock.withLock { statements } }
}

/// Every distinct statement `expand` ran for these roots (bound values
/// inlined), each with its plan's details.
private func plans(
    _ db: AppDatabase, _ roots: [SyncPurgeTarget]
) throws -> [(sql: String, details: [String])] {
    try db.read { db in
        let capture = StatementCapture()
        db.trace { event in
            if case .statement(let statement) = event { capture.append(statement.expandedSQL) }
        }
        _ = try PurgeFamily.expand(db, roots: roots)
        db.trace(options: [], nil)
        var seen: Set<String> = []
        var out: [(String, [String])] = []
        for sql in capture.all where seen.insert(sql).inserted {
            let details = try Row.fetchAll(db, sql: "EXPLAIN QUERY PLAN " + sql)
                .map { ($0["detail"] as String?) ?? "" }
            out.append((sql, details))
        }
        return out
    }
}

/// The same statements, each with the names its plan SCANs.
private func scans(
    _ db: AppDatabase, _ roots: [SyncPurgeTarget]
) throws -> [(sql: String, scanned: [String])] {
    try plans(db, roots).map { statement in
        (statement.sql, statement.details.compactMap { detail -> String? in
            guard detail.hasPrefix("SCAN ") else { return nil }
            return detail.dropFirst(5).split(separator: " ").first.map(String.init)
        })
    }
}

/// What an expansion may scan: the recursive CTEs' own work tables, the
/// `json_each` lists the statements are handed, a constant row — and the two
/// small tables A2 leaves (no index serves their dead half and V-3 forbids a
/// new one: `canvas_layout WHERE container_id`, `lens_choice WHERE variant_id` /
/// `WHERE lens_id IN`). Never `block` or `container_block`, under any alias.
private let allowedScans: Set<String> = [
    "anc", "a", "fam", "f", "json_each", "CONSTANT", "canvas_layout", "lens_choice",
]

@Suite("VX-1110 A2 — a family's expansion reads the family, never a whole table")
struct VX1110FamilyScanTests {
    /// **THE PLAN PIN — RED ON OLD.** For a root of every kind (and all of them
    /// at once, the ledger reconciliation's shape), every statement the
    /// expansion runs is asked for its plan on the app's own SQLite: none scans
    /// `container_block` or `block`.
    @Test func noStatementAnExpansionRunsScansTheBlockOrPlacementTable() throws {
        try withOperations { ops, db in
            let world = try LineageWorld.build(ops, db)
            for roots in world.roots.map({ [$0] }) + [world.roots] {
                for statement in try scans(db, roots) {
                    let forbidden = statement.scanned.filter { !allowedScans.contains($0) }
                    #expect(forbidden.isEmpty,
                            "expanding \(roots.map(\.table)) scans \(forbidden): \(statement.sql)")
                }
            }
        }
    }

    /// The two statements A2 rewrote, read off a real expansion (the merged
    /// block's, which carries two stranded originals): the placement read
    /// SEEKS both partial indexes, and the ancestor read seeks `block` by its
    /// key from the ancestor set. Their plans are printed for the record.
    @Test func theTwoRewrittenStatementsSeekTheirIndexes() throws {
        try withOperations { ops, db in
            let world = try LineageWorld.build(ops, db)
            let merged = try #require(world.roots.first { $0.table == "block" })
            let statements = try plans(db, [merged])
            let placements = statements.filter { $0.sql.hasPrefix("SELECT id FROM container_block WHERE block_id") }
            let ancestors = statements.filter { $0.sql.hasPrefix("WITH RECURSIVE anc") }
            try #require(!placements.isEmpty && !ancestors.isEmpty, "both statements ran")
            for statement in placements + ancestors.prefix(1) {
                print("VX1110-PLAN \(statement.sql.prefix(48).replacingOccurrences(of: "\n", with: " ")) → \(statement.details.joined(separator: " | "))")
            }
            for statement in placements {
                #expect(statement.details.contains { $0.contains("USING INDEX uq_cblock_ownership") }
                        && statement.details.contains { $0.contains("USING INDEX idx_cblock_dead_block") },
                        "the placement read seeks both halves: \(statement.details)")
            }
            for statement in ancestors {
                #expect(statement.details.contains { $0.hasPrefix("SEARCH b USING") },
                        "the ancestor read seeks block by key: \(statement.details)")
            }
        }
    }
}

// MARK: - The old statements, kept as test-only oracles (today's text, verbatim — PurgeFamily.swift before A2)

private let oldPlacementsSQL = "SELECT id FROM container_block WHERE block_id = ?"

private let oldAncestorsSQL = """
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
    """

private func jsonList(_ ids: some Collection<String>) -> String {
    String(data: try! JSONEncoder().encode(ids.sorted()), encoding: .utf8)!
}

extension VX1110FamilyScanTests {
    /// **EQUIVALENCE, the placements (the parity proof — green on both sides;
    /// its teeth: dropping either half reds it).** For every block in the
    /// lineage store, and an id no row carries, the split read answers the old
    /// read's rows exactly, live and dead.
    @Test func theSplitPlacementReadAnswersExactlyTheOldOne() throws {
        try withOperations { ops, db in
            let world = try LineageWorld.build(ops, db)
            try db.read { db in
                var both = 0
                var deadOnly = 0
                for blockID in world.blocks + ["no-such-block"] {
                    let old = try String.fetchAll(db, sql: oldPlacementsSQL, arguments: [blockID]).sorted()
                    let new = try PurgeFamily.placementIDs(db, blockID: blockID).sorted()
                    #expect(new == old, "block \(blockID): the same placement rows, live and dead")
                    let live = try Int.fetchOne(
                        db,
                        sql: "SELECT COUNT(*) FROM container_block WHERE block_id = ? AND deleted_at IS NULL",
                        arguments: [blockID]) ?? 0
                    if live > 0, old.count > live { both += 1 }
                    if live == 0, !old.isEmpty { deadOnly += 1 }
                }
                #expect(both > 0, "non-vacuous: a block with a live AND a dead placement")
                #expect(deadOnly > 0, "non-vacuous: a block with dead placements only")
            }
        }
    }

    /// **EQUIVALENCE, the stranded-original candidates (the parity proof —
    /// green on both sides; its teeth: dropping the archived or the placed
    /// fence reds it).** Over every family the store's roots expand to, every
    /// single block, every pair and the whole store, the read driven from the
    /// ancestors answers the old read's candidates exactly.
    @Test func theAncestorReadDrivenFromTheAncestorsAnswersExactlyTheOldOne() throws {
        try withOperations { ops, db in
            let world = try LineageWorld.build(ops, db)
            var sets = world.familyBlockSets + world.blocks.map { Set([$0]) }
            for (index, first) in world.blocks.enumerated() {
                for second in world.blocks[(index + 1)...] { sets.append([first, second]) }
            }
            try db.read { db in
                var withCandidates = 0
                for set in sets {
                    let old = try String.fetchAll(db, sql: oldAncestorsSQL, arguments: [jsonList(set)]).sorted()
                    let new = try PurgeFamily.strandedOriginalCandidates(db, familyBlocks: set).sorted()
                    #expect(new == old, "family \(set.sorted()): the same candidates")
                    if !old.isEmpty { withCandidates += 1 }
                }
                #expect(withCandidates > 0, "non-vacuous: families with live, unplaced originals behind them")
                #expect(try Int.fetchOne(db, sql: """
                    SELECT COUNT(*) FROM block b
                    JOIN edge e ON e.target_block_id = b.id AND e.type = 'derived_from'
                    WHERE b.archived_at IS NOT NULL
                    """) ?? 0 > 0, "non-vacuous: an ARCHIVED ancestor the fence must keep out")
                #expect(try Int.fetchOne(db, sql: """
                    SELECT COUNT(*) FROM block b
                    JOIN edge e ON e.target_block_id = b.id AND e.type = 'derived_from'
                    WHERE b.deleted_at IS NULL AND b.archived_at IS NULL
                      AND EXISTS (SELECT 1 FROM container_block cb
                                  WHERE cb.block_id = b.id AND cb.deleted_at IS NULL)
                    """) ?? 0 > 0, "non-vacuous: a PLACED ancestor the fence must keep out")
            }
        }
    }
}
