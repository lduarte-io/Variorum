import Dependencies
import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The read side's entry points beside the fold resolver
/// (notes/plans/vx-1186/design.md §7; batch 2's deliverable 2): a stored tag
/// id, a stored rule, a stored lanes value and a stored list are each read
/// through the id's fold class — a retired copy as its live survivor, a
/// deleted or unresolved class exactly as stored (a dead term). Rows are
/// written raw so each answer of the resolver is reached deliberately.
@Suite("VX-1186 — reading a stored tag id through its fold class")
struct TagFoldReadThroughTests {
    private static let stamp = "2026-12-01T00:00:00.000Z"
    private static let dead = "2026-12-02T00:00:00.000Z"

    /// k live · r retired into k · s retired into r (a chain) · d deleted ·
    /// x retired into d (a deleted class) · l1 ⇄ l2 (a loop).
    private func world() throws -> AppDatabase {
        let store = try AppDatabase.inMemory()
        try store.write { (db: Database) throws in
            for (id, path) in [("k", "monday"), ("r", "monday-r"), ("s", "monday-s"), ("d", "walk"),
                               ("x", "walk-x"), ("l1", "loop-1"), ("l2", "loop-2"), ("g", "garden")] {
                try db.execute(
                    sql: "INSERT INTO tag (id, name, path, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
                    arguments: [id, path, path, Self.stamp, Self.stamp])
            }
            for (id, into) in [("r", "k" as String?), ("s", "r"), ("d", nil), ("x", "d"), ("l1", "l2"), ("l2", "l1")] {
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = ?, folded_into = ? WHERE id = ?",
                    arguments: [Self.dead, into, id])
            }
        }
        return store
    }

    @Test func liveRootsNameOnlyTheIdsWhoseClassIsLive() throws {
        let store = try world()
        let roots = try store.read { try Queries.liveRootIDs($0, ids: ["k", "r", "s", "d", "x", "l1", "nowhere", ""]) }
        #expect(roots == ["k": "k", "r": "k", "s": "k"],
                "a live id is itself, a retired copy (and a chain) its survivor; deleted, unresolved and \"\" are absent")
    }

    @Test func aRuleNamesTheSurvivorWhereItsClassIsLiveAndKeepsEveryOtherTermAsStored() throws {
        let store = try world()
        let stored: RuleTerm = .and([
            .or([.tag("r"), .tag("g")]),
            .not(.tag("s")),
            .tag("x"), .tag("l1"), .tag("nowhere"), .tag(""),
            .star, .legacyProfile("journal"),
        ])
        let read = try store.read { try Queries.ruleReadThroughFolds($0, stored) }
        #expect(read == .and([
            .or([.tag("k"), .tag("g")]),
            .not(.tag("k")),
            .tag("x"), .tag("l1"), .tag("nowhere"), .tag(""),
            .star, .legacyProfile("journal"),
        ]), "the shape is untouched; only a term whose class is live is renamed")
        let untouched: RuleTerm = .and([.tag("k"), .not(.tag("d"))])
        #expect(try store.read { try Queries.ruleReadThroughFolds($0, untouched) } == untouched)
        #expect(try store.read { try Queries.ruleReadThroughFolds($0, nil as RuleTerm?) } == nil)
    }

    @Test func aStoredRuleKeepsItsThreeStates() throws {
        let store = try world()
        #expect(try store.read { try Queries.storedRule($0, nil) } == .none)
        #expect(try store.read { try Queries.storedRule($0, "{not json") } == .malformed)
        let spec = try RuleGrammar.encode(.and([.tag("r"), .not(.tag("d"))]))
        #expect(try store.read { try Queries.storedRule($0, spec) } == .rule(.and([.tag("k"), .not(.tag("d"))])))
    }

    @Test func storedLanesKeepTheirNamesAndReadEachRuleThroughFolds() throws {
        let store = try world()
        let json = try GatheringLanes.encode([
            GatheringLanes.Lane(name: "first", rule: .tag("r")),
            GatheringLanes.Lane(rule: .or([.tag("g"), .tag("x")])),
        ])
        let lanes = try store.read { try Queries.storedLanes($0, json) }
        #expect(lanes == [
            GatheringLanes.Lane(name: "first", rule: .tag("k")),
            GatheringLanes.Lane(rule: .or([.tag("g"), .tag("x")])),
        ])
        #expect(try store.read { try Queries.storedLanes($0, nil) }.isEmpty)
    }

    @Test func aStoredListActsWithRootsInOrderOnce() throws {
        let store = try world()
        #expect(try store.read { try Queries.tagIDsReadThroughFolds($0, ["g", "r", "k", "d", "s"]) }
                == ["g", "k", "d"], "the survivor once, at the first place it is named; a deleted id as stored")
        #expect(try store.read { try Queries.tagIDsReadThroughFolds($0, []) }.isEmpty)
    }

    @Test func theSurvivorMapNamesEveryRetiredCopyWhoseClassIsLive() throws {
        let store = try world()
        #expect(try store.read { try Queries.foldedTagSurvivors($0) } == ["r": "k", "s": "k"],
                "x (a deleted class) and the loop are absent; live and deleted rows carry no pointer")
    }

    /// P1: a rule's ids are resolved by primary-key seeks, one per id and
    /// hop — never a scan of the vocabulary, however many tags the store holds.
    @Test func resolvingARuleCostsItsIdsNeverTheVocabulary() throws {
        let store = try world()
        try store.write { (db: Database) throws in
            for index in 0..<300 {
                try db.execute(
                    sql: "INSERT INTO tag (id, name, path, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
                    arguments: ["v\(index)", "v\(index)", "v\(index)", Self.stamp, Self.stamp])
            }
        }
        let rule: RuleTerm = .or([.tag("s"), .tag("g"), .not(.tag("d"))])
        let statements: [String] = try store.read { db in
            let captured = LockIsolated<[String]>([])
            db.trace(options: .statement) { event in
                if case .statement(let statement) = event {
                    let sql = statement.sql
                    captured.withValue { $0.append(sql) }
                }
            }
            _ = try Queries.ruleReadThroughFolds(db, rule)
            db.trace(options: .statement, nil)
            return captured.value
        }
        // s → r → k is three reads; g and d one each: five, whatever the
        // vocabulary holds.
        #expect(statements.count == 5, "one primary-key read per id and per hop; got \(statements)")
        let plan = try store.read { db in
            try Row.fetchAll(db, sql: "EXPLAIN QUERY PLAN SELECT deleted_at, folded_into FROM tag WHERE id = ?",
                             arguments: ["s"]).map { ($0["detail"] as String?) ?? "" }.joined(separator: "\n")
        }
        #expect(!plan.contains("SCAN"), "the resolver's read is a key seek; plan was:\n\(plan)")
        let survivorsPlan = try store.read { db in
            try Row.fetchAll(db, sql: "EXPLAIN QUERY PLAN SELECT id FROM tag WHERE folded_into IS NOT NULL AND deleted_at IS NOT NULL")
                .map { ($0["detail"] as String?) ?? "" }.joined(separator: "\n")
        }
        #expect(survivorsPlan.contains("idx_tag_folded_into"),
                "the survivor map reads the retired rows through the pointer's own index; plan was:\n\(survivorsPlan)")
    }
}
