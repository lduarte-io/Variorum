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
            #expect(read.map(\.canNeverMatch) == [true, false, false, true, true, true, false])
            #expect(read.map(\.deletedTags) == [
                [.deleted(path: "outdoors/walk")], [], [], [.unknown], [.unknown],
                [.deleted(path: "outdoors/walk")], [.deleted(path: "outdoors/walk")],
            ])
            #expect(try db.read { try Queries.gatheringLaneNames($0, read.map(\.lane)) } == read.map(\.name),
                    "the wire's heading is the same read")
        }
    }

    // MARK: - A rule's standing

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
                    == .init(canNeverMatch: true, collects: false, deadTags: walkDead))
            #expect(try standing(.and([.tag(garden.id), .tag(walk.id)]))
                    == .init(canNeverMatch: true, collects: false, deadTags: walkDead))
            #expect(try standing(.or([.tag(garden.id), .tag(walk.id)]))
                    == .init(canNeverMatch: false, collects: true, deadTags: walkDead))
            #expect(try standing(.not(.tag(walk.id)))
                    == .init(canNeverMatch: false, collects: false, deadTags: walkDead),
                    "matches every note; no applying act brings one in (P-1323-D7)")
            #expect(try standing(.tag("hike-copy")) == .init(canNeverMatch: false, collects: true, deadTags: []),
                    "a retired copy is its survivor")
            #expect(try standing(.and([.tag("hike-copy"), .not(.tag(hike.id))]))
                    == .init(canNeverMatch: true, collects: false, deadTags: []),
                    "a copy and its survivor are one term")
            #expect(try standing(.or([.tag(""), .tag("nowhere")]))
                    == .init(canNeverMatch: true, collects: false, deadTags: [.unknown, .unknown]))
            #expect(try db.read { try Queries.ruleStanding($0, querySpec: nil) } == .none)
            #expect(try db.read { try Queries.ruleStanding($0, querySpec: "{not json") } == .none)
        }
    }
}
