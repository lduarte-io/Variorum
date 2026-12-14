//
//  LeftoverReadsTests.swift
//  VariorumCoreTests
//
//  VX-1327 (notes/plans/vx-1323/design.md §8): what a leftover reads as in
//  the core — a lane's heading, its bind chapter name and whether it can
//  never match (`Queries.gatheringLanes`), and a stored rule's standing
//  (`Queries.ruleStanding`). Each arm of the name read: live, a copy a sync
//  fold retired, deleted, an id no row names, the dead term. Exact values.
//  Red on old: before this batch a deleted tag's lane read "(deleted tag)",
//  and neither read had a "can never match" or a plain chapter name.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

@Suite("VX-1327 — a leftover's reads: the lane heading and the rule's standing")
struct LeftoverReadsTests {
    private static func spec(_ term: RuleTerm) throws -> String? { try RuleGrammar.encode(term) }

    /// A copy a sync fold retired into `survivor` (the fold's own shape).
    private static func retiredCopy(_ db: AppDatabase, id: String, path: String, into survivor: String) throws {
        try db.write {
            try $0.execute(sql: """
                INSERT INTO tag (id, name, path, wing_id, created_at, updated_at, deleted_at, folded_into)
                VALUES (?, ?, ?, '', '2026-06-01T00:00:00.000Z',
                        '2026-06-01T00:00:00.000Z', '2026-06-02T00:00:00.000Z', ?)
                """, arguments: [id, path, path, survivor])
        }
    }

    private static func headings(_ db: AppDatabase, _ id: String) throws -> [Queries.LaneHeading] {
        try db.read { try Queries.gatheringLanes($0, readingID: id) }
    }

    // MARK: - A lane's heading, every arm

    @Test func aLaneHeadingNamesEveryArmOfTheNameRead() throws {
        try withOperations { ops, db in
            let outdoors = try ops.createTag(name: "outdoors")
            let walk = try ops.createTag(parent: outdoors.id, name: "walk")
            let garden = try ops.createTag(name: "garden")
            let hike = try ops.createTag(name: "hike")
            try Self.retiredCopy(db, id: "hike-copy", path: "hike", into: hike.id)
            let gathering = try ops.createReading(
                name: "outdoors", kind: .gathering, querySpec: Self.spec(.star),
                lanes: [
                    .init(rule: .tag(walk.id)),
                    .init(rule: .tag(garden.id)),
                    .init(rule: .tag("hike-copy")),
                    .init(rule: .tag("nowhere")),
                    .init(rule: .tag("")),
                    .init(name: "walks", rule: .tag(walk.id)),
                    .init(name: "either", rule: .or([.tag(walk.id), .tag(garden.id)])),
                ])
            try ops.deleteTag(walk.id, removing: .empty)
            let read = try Self.headings(db, gathering.id)
            #expect(read.map(\.name) == [
                "walk (deleted)", "garden", "hike", "(deleted tag)", "(deleted tag)", "walks", "either",
            ])
            #expect(read.map(\.chapterName) == [
                "walk", "garden", "hike", "(deleted tag)", "(deleted tag)", "walks", "either",
            ], "the bind's chapter: the name the tag had, plain (P-1323-D4)")
            #expect(read.map(\.isLeftover) == [true, false, false, true, true, true, false])
            #expect(read.map(\.deletedTags) == [
                [.deleted(path: "outdoors/walk")], [], [], [.unknown], [.unknown],
                [.deleted(path: "outdoors/walk")], [.deleted(path: "outdoors/walk")],
            ])
            #expect(try db.read { try Queries.gatheringLaneNames($0, read.map(\.lane)) } == read.map(\.name),
                    "the wire's heading is the same read")
        }
    }

    // MARK: - A rule's standing

    /// **The cause must be the cause** (notes/plans/vx-1323-execution-plan.md,
    /// THE LADDER). A dead tag under
    /// an odd number of `not`s reads TRUE and can never make a rule unable to
    /// match, so it is never named as the cause; and a rule that could never
    /// match even with its dead tags alive (a contradiction) is not a deleted
    /// tag's leftover. The lane heading's flag reads the same rule. The dead
    /// term `""` stays a cause. Red on old: the first listed walk AND hike, the
    /// second called the contradiction a leftover.
    @Test func onlyADeadTagThatIsTheCauseIsNamed() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let hike = try ops.createTag(name: "hike")
            let garden = try ops.createTag(name: "garden")
            try ops.deleteTag(hike.id, removing: .empty)
            try ops.deleteTag(walk.id, removing: .empty)
            func standing(_ term: RuleTerm) throws -> Queries.RuleStanding {
                try db.read { try Queries.ruleStanding($0, term) }
            }
            let excluded = try standing(.and([.tag(walk.id), .not(.tag(hike.id))]))
            #expect(excluded.deadTags == [.deleted(path: "walk")], "the rule never needed hike")
            #expect(excluded.isLeftover)
            let contradiction = try standing(.and([.not(.tag(walk.id)), .star, .not(.star)]))
            #expect(contradiction.canNeverMatch)
            #expect(!contradiction.isLeftover, "it could never match with walk alive either")
            #expect(contradiction.deadTags == [])
            #expect(try standing(.tag("")).isLeftover, "the dead term stays a cause")
            #expect(try standing(.and([.tag(garden.id), .not(.not(.tag(walk.id)))])).deadTags
                    == [.deleted(path: "walk")], "two nots: positive again")

            let gathering = try ops.createReading(
                name: "trails", kind: .gathering, querySpec: try RuleGrammar.encode(.star),
                lanes: [
                    .init(name: "walk not hike", rule: .and([.tag(walk.id), .not(.tag(hike.id))])),
                    .init(name: "never", rule: .and([.not(.tag(walk.id)), .star, .not(.star)])),
                ])
            let read = try db.read { try Queries.gatheringLanes($0, readingID: gathering.id) }
            #expect(read.map(\.isLeftover) == [true, false])
            #expect(read.map(\.deletedTags) == [[.deleted(path: "walk")], []])
        }
    }

    @Test func aRulesStandingReadsThroughFolds() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            let hike = try ops.createTag(name: "hike")
            try Self.retiredCopy(db, id: "hike-copy", path: "hike", into: hike.id)
            try ops.deleteTag(walk.id, removing: .empty)
            func standing(_ term: RuleTerm) throws -> Queries.RuleStanding {
                try db.read { try Queries.ruleStanding($0, term) }
            }
            let walkDead = [StoredTagName.deleted(path: "walk")]
            #expect(try standing(.tag(walk.id))
                    == .init(canNeverMatch: true, collects: false, deadTags: walkDead, isLeftover: true))
            #expect(try standing(.and([.tag(garden.id), .tag(walk.id)]))
                    == .init(canNeverMatch: true, collects: false, deadTags: walkDead, isLeftover: true))
            #expect(try standing(.or([.tag(garden.id), .tag(walk.id)]))
                    == .init(canNeverMatch: false, collects: true, deadTags: walkDead, isLeftover: false))
            #expect(try standing(.not(.tag(walk.id)))
                    == .init(canNeverMatch: false, collects: false, deadTags: [], isLeftover: false),
                    "matches every note; no applying act brings one in (P-1323-D7); a dead tag under a not is no cause")
            #expect(try standing(.tag("hike-copy")) == .init(canNeverMatch: false, collects: true, deadTags: [], isLeftover: false),
                    "a retired copy is its survivor")
            #expect(try standing(.and([.tag("hike-copy"), .not(.tag(hike.id))]))
                    == .init(canNeverMatch: true, collects: false, deadTags: [], isLeftover: false),
                    "a copy and its survivor are one term")
            #expect(try standing(.or([.tag(""), .tag("nowhere")]))
                    == .init(canNeverMatch: true, collects: false, deadTags: [.unknown, .unknown], isLeftover: true))
            #expect(try db.read { try Queries.ruleStanding($0, querySpec: nil) } == .none)
            #expect(try standing(.tag(walk.id)).isLeftover && !(try standing(.not(.tag(walk.id))).isLeftover))
            #expect(try db.read { try Queries.ruleStanding($0, querySpec: "{not json") } == .none)
        }
    }
}
