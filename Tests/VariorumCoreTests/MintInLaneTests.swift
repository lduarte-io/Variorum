import Foundation
import Dependencies
import GRDB
import Testing
@testable import VariorumCore

// VX-1037 — L-7, a lane's own "+": the note is born wearing what the
// gathering's rule AND the lane's rule need, lands in that lane, and where the
// two cannot both hold — or an earlier lane would catch it — the door greys
// and the op refuses with the same words, before anything is minted.
@Suite("Lanes — a new note in a lane (VX-1037, L-7)")
struct MintInLaneTests {
    private func liveNotes(_ db: AppDatabase) throws -> Int {
        try db.fetchInt("SELECT COUNT(*) FROM container WHERE kind = 'post' AND deleted_at IS NULL") ?? -1
    }

    private func gathering(
        _ ops: Operations, rule: RuleTerm, lanes: [GatheringLanes.Lane]
    ) throws -> Reading {
        let reading = try ops.createReading(name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(rule))
        try ops.setGatheringLanes(reading.id, lanes: lanes)
        @Dependency(\.database) var database
        return try #require(try database.read { try Reading.fetchOne($0, key: reading.id) })
    }

    @Test func aLanesMintWearsTheGatheringsTagsAndTheLanesAndFilesThere() throws {
        try withOperations { ops, db in
            let week = try ops.createTag(name: "week")
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let g = try gathering(ops, rule: .tag(week.id), lanes: [.init(rule: .tag(mon.id)), .init(rule: .tag(tue.id))])
            let result = try ops.newPostInGathering(g.id, inLane: 1)
            #expect(result.appliedTagPaths == ["week", "tuesday"])
            let entry = try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == result.post.id }
            #expect(entry?.laneIndex == 1 && entry?.sectionPath == "tuesday")
            #expect(try ops.newPostInGathering(g.id).appliedTagPaths == ["week"],
                    "no lane: the gathering's rule alone, as before")
        }
    }

    @Test func aPlanAnEarlierLaneWouldCatchGreysAndRefusesBeforeTheMint() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a"), b = try ops.createTag(name: "b")
            let g = try gathering(ops, rule: .or([.tag(a.id), .tag(b.id)]),
                                  lanes: [.init(name: "either", rule: .or([.tag(a.id), .tag(b.id)])),
                                          .init(rule: .tag(b.id))])
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 1) }
                    == .blocked(.filesUnderLane(name: "either")))
            let before = try liveNotes(db)
            #expect(throws: OperationError.smartFilterUnsatisfiable(
                readingID: g.id, reason: GatheringMint.Blocker.filesUnderLane(name: "either").reason)) {
                try ops.newPostInGathering(g.id, inLane: 1)
            }
            #expect(try liveNotes(db) == before, "no stray note")
        }
    }

    @Test func aLaneTheGatheringContradictsOrThatIsGoneGreys() throws {
        try withOperations { ops, db in
            let week = try ops.createTag(name: "week"), done = try ops.createTag(name: "done")
            let g = try gathering(ops, rule: .and([.tag(week.id), .not(.tag(done.id))]),
                                  lanes: [.init(rule: .tag(done.id))])
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 0) }
                    == .blocked(.unreachableTerm), "the gathering leaves out what the lane needs")
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 3) } == .blocked(.noSuchLane))
            let book = try ops.createReading(name: "b", kind: .book)
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: book, lane: 0) } == .blocked(.noSuchLane))
        }
    }

    // MARK: - Ladder round 1, O-F1 (BLOCKER): the quick path's lanes

    /// THE QUICK PATH (L-8): a gathering that gathers ANY of its lanes' tags,
    /// one lane per tag. A lane's mint must plan exactly that lane's tag and
    /// land there (L-7) — never the gathering's first any-of option, which an
    /// earlier lane catches (first lane wins, R-1036-6). The app's road
    /// (`gatheringMintOutcome` + `newPostInGathering(inLane:)`) and the wire's
    /// planner (`gatheringWireMintOutcome(lane:)`) alike.
    @Test func theQuickPathsEveryLaneMintsWearingOnlyItsOwnTag() throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let wed = try ops.createTag(name: "wednesday")
            let days = [mon, tue, wed]
            let g = try gathering(ops, rule: .or(days.map { .tag($0.id) }),
                                  lanes: days.map { .init(rule: .tag($0.id)) })
            for (index, day) in days.enumerated() {
                let app = try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: index) }
                #expect(app == .plan(.init(tagIDs: [day.id], star: false)), "lane \(index), her door: \(app)")
                let wire = try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: index) }
                #expect(wire == .plan(.init(tagIDs: [day.id], star: false)), "lane \(index), the wire: \(wire)")
            }
            let before = try liveNotes(db)
            let result = try? ops.newPostInGathering(g.id, inLane: 1)
            #expect(result?.appliedTagPaths == ["tuesday"], "tuesday's \"+\" wears #tuesday alone")
            let filed = try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == result?.post.id }?.laneIndex
            #expect(filed == 1, "and lands under tuesday")
            #expect(try liveNotes(db) == before + (result == nil ? 0 : 1))
        }
    }

    /// The same class with the LANE'S rule an any-of: "gym" gathers tuesday
    /// or thursday, after monday — its mint wears #tuesday (never #monday).
    @Test func anAnyOfLaneAfterAnotherMintsIntoItself() throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let thu = try ops.createTag(name: "thursday")
            let g = try gathering(ops, rule: .or([.tag(mon.id), .tag(tue.id), .tag(thu.id)]),
                                  lanes: [.init(rule: .tag(mon.id)),
                                          .init(name: "gym", rule: .or([.tag(tue.id), .tag(thu.id)]))])
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 1) }
                    == .plan(.init(tagIDs: [tue.id], star: false)))
            let result = try? ops.newPostInGathering(g.id, inLane: 1)
            #expect(result?.appliedTagPaths == ["tuesday"])
        }
    }

    /// The same class through the SUBTREE: a lane on a child tag of an
    /// any-of option comes after monday — its mint files under it and never
    /// wears #monday.
    @Test func aLaneOnAChildTagMintsIntoItself() throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let morning = try ops.createTag(parent: tue.id, name: "morning")
            let g = try gathering(ops, rule: .or([.tag(mon.id), .tag(tue.id)]),
                                  lanes: [.init(rule: .tag(mon.id)), .init(rule: .tag(morning.id))])
            let outcome = try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 1) }
            guard case .plan(let plan) = outcome else {
                Issue.record("tuesday/morning's \"+\" greyed: \(outcome)")
                return
            }
            #expect(plan.tagIDs.contains(morning.id) && !plan.tagIDs.contains(mon.id))
            let result = try ops.newPostInGathering(g.id, inLane: 1)
            let filed = try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == result.post.id }?.laneIndex
            #expect(filed == 1)
        }
    }

    /// THE MOVE, confirmed unaffected (the review's ask): an UNFILED note
    /// moved into lane 1 of an any-of gathering whose FIRST option is lane
    /// 0's tag — the note already meets the gathering's group by what it
    /// wears, so only tuesday goes on. A guard, green before and after.
    @Test func anUnfiledNoteMovesIntoALaneTheGatheringsFirstOptionDoesNotCatch() throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let extra = try ops.createTag(name: "extra")
            let g = try gathering(ops, rule: .or([.tag(mon.id), .tag(tue.id), .tag(extra.id)]),
                                  lanes: [.init(rule: .tag(mon.id)), .init(rule: .tag(tue.id))])
            let note = try ops.createPost(title: "loose")
            try ops.applyTag(extra.id, toPost: note.id)
            #expect(try db.read { try Queries.laneMoveOutcome($0, readingID: g.id, postID: note.id, to: .lane(1)) }
                    == .plan(.init(from: nil, to: .lane(1), add: [tue.id], remove: [], requiresRemoving: [])))
            let move = try ops.moveNoteToLane(note.id, in: g.id, to: .lane(1), allowRemoving: [])
            #expect(move.addedPaths == ["tuesday"] && move.removedPaths.isEmpty)
            #expect(try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == note.id }?.laneIndex == 1)
        }
    }

    @Test func aStarLanesMintIsBornStarredAndTheWireStarsOnlyWhereNeeded() throws {
        try withOperations { ops, db in
            let week = try ops.createTag(name: "week"), mon = try ops.createTag(name: "monday")
            let g = try gathering(ops, rule: .tag(week.id),
                                  lanes: [.init(name: "starred", rule: .star), .init(rule: .tag(mon.id))])
            let starred = try ops.newPostInGathering(g.id, inLane: 0)
            #expect(starred.starred && starred.appliedTagPaths == ["week"])
            #expect(try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: 1) }
                    == .plan(.init(tagIDs: [week.id, mon.id], star: false)), "a tag lane: tags, no star")
            #expect(try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: 0) }
                    == .plan(.init(tagIDs: [week.id], star: true)), "the star where the lane needs it")
        }
    }
}
