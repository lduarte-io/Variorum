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
    /// wears #monday. Ladder round 2 (R2-F1) tightened it: the child already
    /// meets the gathering's group (`tuesday/morning` is inside `#tuesday`),
    /// so the note wears the child ALONE — no redundant #tuesday beside it.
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
            #expect(plan.tagIDs == [morning.id], "the child alone: \(plan)")
            let wire = try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: 1) }
            #expect(wire == .plan(.init(tagIDs: [morning.id], star: false)), "the wire: \(wire)")
            let result = try ops.newPostInGathering(g.id, inLane: 1)
            #expect(result.appliedTagPaths == ["tuesday/morning"])
            let filed = try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == result.post.id }?.laneIndex
            #expect(filed == 1)
        }
    }

    // MARK: - Ladder round 2, R2-F1: whatever order the lanes stand in

    /// THE QUICK PATH, LANES REORDERED (R2-F1). The lanes' order is hers (Move
    /// Up/Down, the sheet's drag, "+ add lane" in another order, the wire's
    /// `create_gathering`), so a lane's mint plans exactly that lane's tag
    /// whatever order the lanes stand in against the gathering's options —
    /// never the gathering's first option beside it (`[wed, tue, mon]`: the
    /// walk took #monday first, "also: monday" on every new note), never a
    /// steered stray (`[mon, wed, tue]`: wednesday's "+" steered off #monday
    /// onto #tuesday). A tag she never asked for is a tag intake hears: a
    /// living book collecting #monday holds no row for any other lane's note.
    @Test(arguments: [[2, 1, 0], [0, 2, 1]])
    func theQuickPathInAnyLaneOrderMintsEachLaneWearingOnlyItsTag(order: [Int]) throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let wed = try ops.createTag(name: "wednesday")
            let days = [mon, tue, wed]
            let mondays = try ops.createReading(
                name: "mondays", kind: .book, querySpec: try RuleGrammar.encode(.tag(mon.id)))
            let laned = order.map { days[$0] }
            let g = try gathering(ops, rule: .or(days.map { .tag($0.id) }),
                                  lanes: laned.map { .init(rule: .tag($0.id)) })
            for (index, day) in laned.enumerated() {
                let app = try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: index) }
                #expect(app == .plan(.init(tagIDs: [day.id], star: false)), "\(day.path)'s lane, her door: \(app)")
                let wire = try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: index) }
                #expect(wire == .plan(.init(tagIDs: [day.id], star: false)), "\(day.path)'s lane, the wire: \(wire)")
                let before = try liveNotes(db)
                let result = try? ops.newPostInGathering(g.id, inLane: index)
                #expect(result?.appliedTagPaths == [day.path], "\(day.path)'s \"+\" wears #\(day.path) alone")
                let filed = try db.read { try Queries.assembleReading($0, readingID: g.id) }
                    .first { $0.postID == result?.post.id }?.laneIndex
                #expect(filed == index, "and lands under \(day.path)")
                #expect(try liveNotes(db) == before + (result == nil ? 0 : 1))
                if let result, day.id != mon.id {
                    #expect(try db.fetchInt(
                        "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND post_id = ?",
                        [mondays.id, result.post.id]) == 0,
                        "the #monday book heard no #monday on \(day.path)'s note")
                }
            }
        }
    }

    /// R2-F1's must-first half, through the round-1 steering: an earlier lane
    /// "both" (#a AND #c), then a lane on #c, in a gathering of #a OR #b. The
    /// c lane's note must wear #b (never #a — "both" would catch it), so the
    /// group's pick has to see the #c the lane needs. The tip's pick saw only
    /// what came before it, took #a, the steered plan failed its own NOT, and
    /// the door greyed where a note wearing #b and #c lands.
    @Test func aLaneAfterATwoTagLaneTakesTheOptionThatKeepsItOut() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a"), b = try ops.createTag(name: "b")
            let c = try ops.createTag(name: "c")
            let g = try gathering(ops, rule: .or([.tag(a.id), .tag(b.id)]),
                                  lanes: [.init(name: "both", rule: .and([.tag(a.id), .tag(c.id)])),
                                          .init(rule: .tag(c.id))])
            let app = try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 1) }
            #expect(app == .plan(.init(tagIDs: [b.id, c.id], star: false)), "her door: \(app)")
            let wire = try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: 1) }
            #expect(wire == .plan(.init(tagIDs: [b.id, c.id], star: false)), "the wire: \(wire)")
            let result = try? ops.newPostInGathering(g.id, inLane: 1)
            #expect(result?.appliedTagPaths == ["b", "c"])
            #expect(try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == result?.post.id }?.laneIndex == 1)
        }
    }

    /// R2-F1's remainder (piece 2b): an any-of LANE standing FIRST — "gym"
    /// (#tue OR #thu) before monday, in a gathering of #mon OR #tue OR #wed.
    /// Two groups and no plain tag, so no must reaches them: the gathering's
    /// group picked #monday before the lane's group was reached, and gym's
    /// "+" made a note wearing #monday and #tuesday — monday's tag, "also:
    /// monday", and a seat in a book collecting #monday. #tuesday meets both.
    @Test func anAnyOfLaneStandingFirstMintsWearingOnlyWhatItNeeds() throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let wed = try ops.createTag(name: "wednesday"), thu = try ops.createTag(name: "thursday")
            let mondays = try ops.createReading(
                name: "mondays", kind: .book, querySpec: try RuleGrammar.encode(.tag(mon.id)))
            let g = try gathering(ops, rule: .or([.tag(mon.id), .tag(tue.id), .tag(wed.id)]),
                                  lanes: [.init(name: "gym", rule: .or([.tag(tue.id), .tag(thu.id)])),
                                          .init(rule: .tag(mon.id))])
            let tuesday = GatheringMint.Outcome.plan(.init(tagIDs: [tue.id], star: false))
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 0) } == tuesday)
            #expect(try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: 0) } == tuesday)
            let result = try? ops.newPostInGathering(g.id, inLane: 0)
            #expect(result?.appliedTagPaths == ["tuesday"])
            let entry = try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == result?.post.id }
            #expect(entry?.laneIndex == 0 && entry?.alsoLanes == [], "gym's note, no \"also: monday\"")
            if let result {
                #expect(try db.fetchInt(
                    "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND post_id = ?",
                    [mondays.id, result.post.id]) == 0, "the #monday book heard nothing")
            }
        }
    }

    /// Ladder round 3 (R3-F1): an any-of lane over CHILD tags of the
    /// gathering's options — "mornings" (#tuesday/morning OR
    /// #wednesday/morning) in a gathering of #mon OR #tue OR #wed. A parent
    /// never meets its child's term, so no option of the gathering's group
    /// met the lane's; the group took #monday and the note wore it beside
    /// #tuesday/morning — "also: monday" and a seat in a book collecting
    /// #monday (lanes [mornings, monday]); with monday first, the steered plan
    /// wore a redundant #tuesday. The child alone meets both groups.
    @Test(arguments: [true, false])
    func anAnyOfLaneOverChildTagsMintsWearingTheChildAlone(morningsFirst: Bool) throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let wed = try ops.createTag(name: "wednesday")
            let tueMorning = try ops.createTag(parent: tue.id, name: "morning")
            let wedMorning = try ops.createTag(parent: wed.id, name: "morning")
            let mondays = try ops.createReading(
                name: "mondays", kind: .book, querySpec: try RuleGrammar.encode(.tag(mon.id)))
            let mornings = GatheringLanes.Lane(name: "mornings", rule: .or([.tag(tueMorning.id), .tag(wedMorning.id)]))
            let monday = GatheringLanes.Lane(rule: .tag(mon.id))
            let g = try gathering(ops, rule: .or([.tag(mon.id), .tag(tue.id), .tag(wed.id)]),
                                  lanes: morningsFirst ? [mornings, monday] : [monday, mornings])
            let lane = morningsFirst ? 0 : 1
            let child = GatheringMint.Outcome.plan(.init(tagIDs: [tueMorning.id], star: false))
            let app = try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: lane) }
            #expect(app == child, "her door: \(app)")
            let wire = try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: lane) }
            #expect(wire == child, "the wire: \(wire)")
            let result = try? ops.newPostInGathering(g.id, inLane: lane)
            #expect(result?.appliedTagPaths == ["tuesday/morning"])
            let entry = try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == result?.post.id }
            #expect(entry?.laneIndex == lane && entry?.alsoLanes == [], "files under mornings, no \"also\"")
            if let result {
                #expect(try db.fetchInt(
                    "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND post_id = ?",
                    [mondays.id, result.post.id]) == 0, "the #monday book heard nothing")
            }
        }
    }

    /// Ladder round 4 (R4-F1): the belt's STAR arm — a gathering of #a OR ★ OR
    /// #d, lanes [soon = #d OR ★, #a], lane 0's "+". The walk with the
    /// decisions takes the star the two groups share; the walk without them
    /// plans [a, d] unstarred, and the belt answered with it — the gathering's
    /// first option beside the lane's #d: "also: a", and a seat in a book
    /// collecting #a. The walk with the decisions and the star refused (the
    /// wire's own tags-first plan) wears #d alone, which meets both groups.
    @Test func theStarArmOnALanesPlusWearsTheWiresTagsNotTheEarlierWalksStray() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a"), d = try ops.createTag(name: "d")
            let tagA = try ops.createReading(
                name: "as", kind: .book, querySpec: try RuleGrammar.encode(.tag(a.id)))
            let g = try gathering(ops, rule: .or([.tag(a.id), .star, .tag(d.id)]),
                                  lanes: [.init(name: "soon", rule: .or([.tag(d.id), .star])),
                                          .init(rule: .tag(a.id))])
            let dAlone = GatheringMint.Outcome.plan(.init(tagIDs: [d.id], star: false))
            let app = try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 0) }
            #expect(app == dAlone, "her door: \(app)")
            let wire = try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: 0) }
            #expect(wire == dAlone, "the wire (a guard — it planned [d] before): \(wire)")
            let result = try? ops.newPostInGathering(g.id, inLane: 0)
            #expect(result?.appliedTagPaths == ["d"])
            #expect(result?.starred == false, "unstarred")
            let entry = try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == result?.post.id }
            #expect(entry?.laneIndex == 0 && entry?.alsoLanes == [], "files under soon, no \"also: a\"")
            if let result {
                #expect(try db.fetchInt(
                    "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND post_id = ?",
                    [tagA.id, result.post.id]) == 0, "the #a book heard nothing")
            }
        }
    }

    /// VX-1138 — a NOT-coupled lane set where a must meets the gathering's
    /// group: a gathering of #b OR #a OR #c, lanes [a not c = #a AND NOT #c,
    /// not a = NOT #a, c not b = #c AND NOT #b], lane 2's "+". The lane's own
    /// #c meets the gathering's group, so the first ask plans #c alone, which
    /// files under "not a"; the steered ask (each earlier lane as a NOT) has no
    /// way in on either walk; the door greyed "would file under not a" while a
    /// note wearing #a and #c sits in lane 2. The only notes that land there
    /// wear #a and #c and not #b — the walk without the decisions plans
    /// exactly that over the first ask.
    @Test func aLaneWhoseFirstPlanFilesUnderAnEarlierNotLaneStillPlansIntoItself() throws {
        try withOperations { ops, db in
            let b = try ops.createTag(name: "b"), a = try ops.createTag(name: "a")
            let c = try ops.createTag(name: "c")
            let g = try gathering(ops, rule: .or([.tag(b.id), .tag(a.id), .tag(c.id)]),
                                  lanes: [.init(name: "a not c", rule: .and([.tag(a.id), .not(.tag(c.id))])),
                                          .init(name: "not a", rule: .not(.tag(a.id))),
                                          .init(name: "c not b", rule: .and([.tag(c.id), .not(.tag(b.id))]))])
            let held = try ops.createPost(title: "already there")
            try ops.applyTag(a.id, toPost: held.id)
            try ops.applyTag(c.id, toPost: held.id)
            #expect(try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == held.id }?.laneIndex == 2, "the premise: a note wearing #a and #c files in lane 2")
            let both = GatheringMint.Outcome.plan(.init(tagIDs: [a.id, c.id], star: false))
            let app = try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 2) }
            #expect(app == both, "her door: \(app)")
            let wire = try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: 2) }
            #expect(wire == both, "the wire: \(wire)")
            let before = try liveNotes(db)
            let result = try? ops.newPostInGathering(g.id, inLane: 2)
            #expect(result?.appliedTagPaths == ["a", "c"] && result?.starred == false)
            let entry = try db.read { try Queries.assembleReading($0, readingID: g.id) }
                .first { $0.postID == result?.post.id }
            #expect(entry?.laneIndex == 2 && entry?.alsoLanes == [], "files under c not b")
            #expect(try liveNotes(db) == before + (result == nil ? 0 : 1))
        }
    }

    /// The star re-walk KEPT (R2-F1's fix moves the walk's order): ★ OR #a
    /// with lanes [★, #a] — the #a lane plans #a alone and unstarred on both
    /// planners (the wire spends no star where a tag gets the note in); the
    /// star lane stars and wears nothing. A guard, green before and after.
    @Test func aStarOrTagGatheringsLanesEachPlanTheirOwnWayIn() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a")
            let g = try gathering(ops, rule: .or([.star, .tag(a.id)]),
                                  lanes: [.init(name: "starred", rule: .star), .init(rule: .tag(a.id))])
            let tagged = GatheringMint.Outcome.plan(.init(tagIDs: [a.id], star: false))
            let starred = GatheringMint.Outcome.plan(.init(tagIDs: [], star: true))
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 1) } == tagged)
            #expect(try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: 1) } == tagged)
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: 0) } == starred)
            #expect(try db.read { try Queries.gatheringWireMintOutcome($0, reading: g, lane: 0) } == starred)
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
