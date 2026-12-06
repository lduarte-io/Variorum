//
//  LaneTagUsesTests.swift
//  VariorumCoreTests
//
//  VX-1157 — the read behind the Delete Unused Tags confirm's lane sentence
//  (`Queries.laneTagUses`): every live gathering of the wing whose lanes name
//  a tag, each with those lanes in lane order — their heading names, every tag
//  id the rule names (a `not` term too), and the one tag of a one-tag lane.
//  Exact values throughout. An Improvement: the old tree had no such read.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

@Suite("VX-1157 — the lanes a swept tag is named by")
struct LaneTagUsesTests {
    private typealias Use = Queries.LaneTagUse

    @Test func everyLiveGatheringsTagNamingLanesInLaneOrder() throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday")
            let tue = try ops.createTag(name: "tuesday")
            let wed = try ops.createTag(name: "wednesday")

            let week = try ops.createReading(name: "week", kind: .gathering,
                                             querySpec: try RuleGrammar.encode(.tag(mon.id)))
            try ops.setGatheringLanes(week.id, lanes: [
                .init(rule: .tag(mon.id)),
                .init(name: "starred ones", rule: .star),
                .init(name: "midweek", rule: .or([.tag(tue.id), .tag(wed.id)])),
            ])
            let errands = try ops.createReading(name: "errands", kind: .gathering,
                                                querySpec: try RuleGrammar.encode(.star))
            try ops.setGatheringLanes(errands.id, lanes: [.init(name: "not monday", rule: .not(.tag(mon.id)))])
            // An archived gathering keeps its lanes and is read.
            let kept = try ops.createReading(name: "archive me", kind: .gathering,
                                             querySpec: try RuleGrammar.encode(.tag(tue.id)))
            try ops.setGatheringLanes(kept.id, lanes: [.init(name: "chores", rule: .tag(tue.id))])
            try ops.archiveReading(kept.id)
            // Never read: a gathering without lanes, a lane-less star rule, a
            // deleted gathering.
            _ = try ops.createReading(name: "plain", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(mon.id)))
            let starOnly = try ops.createReading(name: "stars", kind: .gathering,
                                                 querySpec: try RuleGrammar.encode(.star))
            try ops.setGatheringLanes(starOnly.id, lanes: [.init(name: "all", rule: .star)])
            let gone = try ops.createReading(name: "gone", kind: .gathering,
                                             querySpec: try RuleGrammar.encode(.tag(mon.id)))
            try ops.setGatheringLanes(gone.id, lanes: [.init(rule: .tag(mon.id))])
            _ = try ops.deleteReading(gone.id)

            let uses = try db.read { try Queries.laneTagUses($0, wingID: "") }
            #expect(uses == [
                Use(gatheringID: kept.id, gatheringName: "archive me", lanes: [
                    .init(name: "chores", tagIDs: [tue.id], oneTagID: tue.id),
                ]),
                Use(gatheringID: errands.id, gatheringName: "errands", lanes: [
                    .init(name: "not monday", tagIDs: [mon.id], oneTagID: nil),
                ]),
                Use(gatheringID: week.id, gatheringName: "week", lanes: [
                    .init(name: "monday", tagIDs: [mon.id], oneTagID: mon.id),
                    .init(name: "midweek", tagIDs: [tue.id, wed.id], oneTagID: nil),
                ]),
            ])
        }
    }

    /// Each wing reads its own gatherings; a book never reads, even one bound
    /// from a laned gathering (its lanes value is kept-as-dead).
    @Test func eachWingReadsItsOwnAndABookNever() throws {
        try withOperations { ops, db in
            let away = try ops.createWing(name: "away")
            let homeTag = try ops.createTag(name: "home thing")
            let awayTag = try ops.createTag(name: "away thing", wingID: away.id)
            let homeGathering = try ops.createReading(name: "at home", kind: .gathering,
                                                      querySpec: try RuleGrammar.encode(.tag(homeTag.id)))
            try ops.setGatheringLanes(homeGathering.id, lanes: [.init(rule: .tag(homeTag.id))])
            let awayGathering = try ops.createReading(name: "out", kind: .gathering,
                                                      querySpec: try RuleGrammar.encode(.tag(awayTag.id)),
                                                      wingId: away.id)
            try ops.setGatheringLanes(awayGathering.id, lanes: [.init(rule: .tag(awayTag.id))])

            #expect(try db.read { try Queries.laneTagUses($0, wingID: "") }.map(\.gatheringID) == [homeGathering.id])
            #expect(try db.read { try Queries.laneTagUses($0, wingID: away.id) }
                    == [Use(gatheringID: awayGathering.id, gatheringName: "out", lanes: [
                        .init(name: "away thing", tagIDs: [awayTag.id], oneTagID: awayTag.id),
                    ])])

            _ = try ops.convertSmartReadingToCurated(homeGathering.id)
            let bound = try #require(try db.read { try Reading.fetchOne($0, key: homeGathering.id) })
            #expect(bound.kind == .book)
            #expect(try db.read { try Queries.laneTagUses($0, wingID: "") }.isEmpty, "a book's lanes are never read")
        }
    }
}
