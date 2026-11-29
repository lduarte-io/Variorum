import Foundation
import GRDB
import Testing
@testable import VariorumCore

// Ladder round 1, Fa-F1 (the VX-364 class, one file over) — a gathering whose
// `wing_id` names no live wing (written raw, as a sync apply can leave it) is
// read by every surface as Home's. Its assembly files notes by the rule's own
// tags (`ruleSQL` matches a term within the TERM tag's wing, the membership by
// the stored id), but the lane move's planner and the mint road called a tag
// "live" only when its STORED wing equalled the gathering's STORED id — so a
// Home-tag lane on such a gathering refused every move "needs #…, which no
// longer exists" (a false sentence) and greyed every "+", while the page filed
// notes under it. The reads now compare the two wings as surfaces READ them
// (the dangling-wing rule on BOTH sides — `applyTag`'s and VX-364's own).
@Suite("Ladder r1 Fa-F1 — a dangling-wing gathering's lanes take moves and mints")
struct DanglingWingLaneTests {
    private let gone = "wing-that-is-gone"

    private func lane(_ db: AppDatabase, _ gathering: String, _ note: String) throws -> Int? {
        try db.read { try Queries.assembleReading($0, readingID: gathering) }.first { $0.postID == note }?.laneIndex
    }

    private func reading(_ db: AppDatabase, _ id: String) throws -> Reading {
        try #require(try db.read { try Reading.fetchOne($0, key: id) })
    }

    /// RED ON OLD (the confirm): the gathering and its note stored under a
    /// wing id no wing row carries, the rule and the lanes on HOME tags — the
    /// page files the note under tuesday; moving it to monday, a lane's "+"
    /// and the gathering's own "+" all act.
    @Test func aHomeTagLaneOfADanglingGatheringTakesTheMoveAndTheMint() throws {
        try withOperations { ops, db in
            let week = try ops.createTag(name: "week")
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let g = try ops.createReading(name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
            try ops.setGatheringLanes(g.id, lanes: [.init(rule: .tag(mon.id)), .init(rule: .tag(tue.id))])
            let note = try ops.createPost(title: "plan")
            try ops.applyTag(week.id, toPost: note.id)
            try ops.applyTag(tue.id, toPost: note.id)
            try db.write {
                try $0.execute(sql: "UPDATE reading SET wing_id = ? WHERE id = ?", arguments: [gone, g.id])
                try $0.execute(sql: "UPDATE container SET wing_id = ? WHERE id = ?", arguments: [gone, note.id])
            }
            #expect(try lane(db, g.id, note.id) == 1, "the premise: the page files it under tuesday")

            let outcome = try db.read { try Queries.laneMoveOutcome($0, readingID: g.id, postID: note.id, to: .lane(0)) }
            #expect(outcome == .plan(.init(from: 1, to: .lane(0), add: [mon.id], remove: [tue.id], requiresRemoving: [])),
                    "the drop lights: \(String(describing: outcome))")
            let move = try? ops.moveNoteToLane(note.id, in: g.id, to: .lane(0))
            #expect(move?.addedPaths == ["monday"] && move?.removedPaths == ["tuesday"])
            #expect(try lane(db, g.id, note.id) == 0, "and the note files under monday")

            let gathering = try reading(db, g.id)
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: gathering, lane: 1) }
                    == .plan(.init(tagIDs: [week.id, tue.id], star: false)), "tuesday's \"+\" can land")
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: gathering) }
                    == .plan(.init(tagIDs: [week.id], star: false)), "the gathering's own \"+\" can land")
            let minted = try? ops.newPostInGathering(g.id, inLane: 1)
            let mintedLane = try minted.map { try lane(db, g.id, $0.post.id) } ?? nil
            #expect(mintedLane == 1, "a lane's mint lands in its lane")
        }
    }

    /// A GUARD, green on both sides — the other dangling world: the gathering,
    /// its tags and its note all stored under the SAME wing id whose row is
    /// gone (a wing's rows landed ahead of its wing's, or the wing tombstoned
    /// elsewhere). Reading only the GATHERING's wing as Home would call these
    /// tags foreign; the comparison on both sides keeps them its own.
    @Test func aGatheringWhoseTagsShareItsDanglingWingStillMovesAndMints() throws {
        try withOperations { ops, db in
            let studio = try ops.createWing(name: "Studio")
            let week = try ops.createTag(name: "week", wingID: studio.id)
            let mon = try ops.createTag(name: "monday", wingID: studio.id)
            let tue = try ops.createTag(name: "tuesday", wingID: studio.id)
            let g = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)), wingId: studio.id)
            try ops.setGatheringLanes(g.id, lanes: [.init(rule: .tag(mon.id)), .init(rule: .tag(tue.id))])
            let note = try ops.createPost(title: "plan", wingId: studio.id)
            try ops.applyTag(week.id, toPost: note.id)
            try ops.applyTag(tue.id, toPost: note.id)
            try db.write {
                try $0.execute(sql: "UPDATE wing SET deleted_at = '2026-11-29T00:00:00.000Z' WHERE id = ?",
                               arguments: [studio.id])
            }
            #expect(try lane(db, g.id, note.id) == 1, "the premise: the page files it under tuesday")
            let move = try? ops.moveNoteToLane(note.id, in: g.id, to: .lane(0))
            #expect(move?.addedPaths == ["monday"], "the move lands")
            let gathering = try reading(db, g.id)
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: gathering, lane: 1) }
                    == .plan(.init(tagIDs: [week.id, tue.id], star: false)))
        }
    }

    /// The boundary: a tag of another LIVE wing stays foreign to a
    /// dangling-wing gathering (its effective wing is Home, and a live wing's
    /// vocabulary is another library's — §9's total isolation), named as the
    /// tag the lane needs. (On the old tree this greyed one term earlier, at
    /// the gathering's own Home tag — "needs #week, which no longer exists" —
    /// the confirm's false sentence.)
    @Test func aLaneOnAnotherLiveWingsTagStaysUnmeetable() throws {
        try withOperations { ops, db in
            let kitchen = try ops.createWing(name: "Kitchen")
            let week = try ops.createTag(name: "week")
            let recipes = try ops.createTag(name: "recipes", wingID: kitchen.id)
            let g = try ops.createReading(name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
            try ops.setGatheringLanes(g.id, lanes: [.init(rule: .tag(recipes.id))])
            try db.write {
                try $0.execute(sql: "UPDATE reading SET wing_id = ? WHERE id = ?", arguments: [gone, g.id])
            }
            let gathering = try reading(db, g.id)
            // Bound first: an implicit member into an Optional parameter inside
            // `#expect` is not evaluated (batch 4's B4-S1 finding).
            let outcome = try db.read { try Queries.gatheringMintOutcome($0, reading: gathering, lane: 0) }
            let expected = GatheringMint.Outcome.blocked(.deadTag(path: "recipes"))
            #expect(outcome == expected, "\(outcome)")
        }
    }
}
