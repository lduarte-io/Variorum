import Foundation
import GRDB
import Testing

@testable import VariorumCore

/// VX-1037 — THE LANES SOAK (P-7 "find bugs before she does"; the intake
/// soak's shape). Seeded-random sequences over every act that touches lanes —
/// tag / untag, star / unstar, set the lanes, move a note to a lane (with and
/// without the R-1036-32 ask), mint in a lane, structural undo and redo — with
/// the invariants asserted after EVERY step. Typed refusals are no-ops (the
/// guards ARE the product); anything else escaping an operation fails.
///
/// The invariants:
/// 1. THE TWO EVALUATORS AGREE: every assembled note's lane and `also` (the
///    assembly's SQL, `ruleSQL`) equal the pure evaluator's over the same
///    note's facts (`GatheringLanes.assignment`) — the planner's step 4 rests
///    on this;
/// 2. the page is grouped: lane indices never decrease, the unfiled last;
/// 3. lanes partition and never change membership: the assembled set is
///    exactly the notes the gathering's rule matches;
/// 4. a move the faces' read says lands, lands in its destination; a refused
///    move writes no application row;
/// 5. no duplicate live application (`uq_post_tag_live`'s promise);
/// 6. (ladder round 1, O-F1) a lane's mint does what its door says: a planned
///    "+" mints and lands in that lane, a greyed one refuses with the door's
///    words and leaves no stray note — the arm asserts, never swallows;
/// 7. (O-F1) NO FALSE GREY: a lane that holds a note can take a new one — a
///    note already files there, so a fresh note wearing what it needs could;
///    a greyed lane "+" on such a lane is a door that cannot act where it can.
///    True for every lane set the soak draws (tags, any-of groups of tags,
///    NOTs, the star — the planner's reach); a lane beyond it (a nested group,
///    a legacy term) can hold notes and grey honestly, so the invariant is the
///    soak's, not a law of every rule.
///    The quick path's lane set (one lane per option of the gathering's own
///    any-of rule, L-8) is among the sets, so the soak reaches the shape the
///    review measured — in the rule's option order AND reordered (R2-F1).
///    The NOT-COUPLED sets run on a gathering of their own, `#b OR #a OR #c`
///    (`notCoupledLaneSequencesPreserveTheInvariants`): lanes
///    `[#a AND NOT #c, NOT #a, #c AND NOT #b]`, where the third lane's own `#c`
///    meets the gathering's group, the plan it makes files under `NOT #a`, and
///    only the lane door's last resort plans `#a` and `#c` (VX-1138). The
///    `#week OR #a` gathering cannot hold that shape — it needs an option the
///    lane rules out standing before the tag the note must wear;
/// 8. (ladder round 2, R2-F1) a one-tag lane on an option of the gathering's
///    any-of plans that tag ALONE (or greys) — the walk's order never puts the
///    gathering's first option on a note her press did not ask for;
/// 9. (R2-F1, piece 2b; R3-F1) a lane's "+" plans nothing it could drop —
///    without any one planned tag, or the star, the note would not land in
///    that lane. The soak's claim over the lane sets it draws, never a law of
///    every rule: each of its mints meets at most two any-of groups, and the
///    pick counts both directions of the subtree (a later group's child that
///    meets this group — the `#a/x OR #c` lane, R3-F1, where the round-2
///    pick asked one direction only and the note wore `#week` beside
///    `#a/x`). The planner is greedy (P-1085-R2-2): a rule of three or more
///    groups coupled by NOTs can still plan more than the least. And the
///    soak's gatherings are any-of rules (`#week OR #a`, `#b OR #a OR #c`),
///    never a plain PARENT tag with
///    a family of child lanes (`#week` with lanes `#week/mon`, …): there a
///    plain parent conjunct beside its child plans both, `[week, week/mon]`
///    (a plain tag is always taken; the groups read through the subtree), so
///    this invariant would red — her call, R3-F4, outside the soak's claim.
@Suite("Lanes — the soak (randomized, invariants every step)")
struct LanesSoakTests {
    @Test(arguments: [1, 7, 42, 2026] as [UInt64])
    func randomLaneSequencesPreserveTheInvariants(seed: UInt64) throws {
        try soak(seed: seed, .weekOrA)
    }

    /// The NOT-coupled lane sets on their own gathering (invariant 7's note).
    @Test(arguments: [1, 7, 42, 2026] as [UInt64])
    func notCoupledLaneSequencesPreserveTheInvariants(seed: UInt64) throws {
        try soak(seed: seed, .notCoupled)
    }

    private func soak(seed: UInt64, _ shape: LaneSoak.Shape) throws {
        try withOperations(seed: seed) { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            var soak = try LaneSoak(
                ops: ops, stack: stack, db: db, rng: SeededGenerator(seed: seed &* 0x9E37_79B9), shape: shape)
            for step in 0..<220 { try soak.step(step) }
            #expect(soak.seen.contains("moved"), "no lane move landed (seed \(seed))")
            #expect(soak.seen.contains("refused"), "no lane move was refused (seed \(seed))")
            switch shape {
            case .weekOrA:
                #expect(soak.seen.contains("undone"), "no undo ran (seed \(seed))")
            case .notCoupled:
                // Invariant 7 looked at the measured shape's third lane.
                #expect(soak.seen.contains("lane 2 held a note"), "the third lane never held a note (seed \(seed))")
            }
        }
    }
}

private struct LaneSoak {
    /// The gathering and the lane sets it draws from.
    enum Shape {
        case weekOrA
        case notCoupled
    }

    let ops: Operations
    let stack: UndoStack
    let db: AppDatabase
    var rng: SeededGenerator
    var seen: Set<String> = []
    var tags: [String: String] = [:]
    var notes: [String] = []
    let gathering: String
    var laneSets: [[GatheringLanes.Lane]] = []

    init(ops: Operations, stack: UndoStack, db: AppDatabase, rng: SeededGenerator, shape: Shape) throws {
        self.ops = ops
        self.stack = stack
        self.db = db
        self.rng = rng
        for name in ["week", "a", "b", "c", "done"] { tags[name] = try ops.createTag(name: name).id }
        tags["a/x"] = try ops.createTag(parent: tags["a"]!, name: "x").id
        let t = tags
        let rule: RuleTerm = switch shape {
        case .weekOrA: .or([.tag(t["week"]!), .tag(t["a"]!)])
        case .notCoupled: .or([.tag(t["b"]!), .tag(t["a"]!), .tag(t["c"]!)])
        }
        gathering = try ops.createReading(name: "soak", kind: .gathering, querySpec: try RuleGrammar.encode(rule)).id
        switch shape {
        case .weekOrA: laneSets = Self.weekOrALaneSets(t)
        case .notCoupled: laneSets = Self.notCoupledLaneSets(t)
        }
        for i in 0..<10 {
            let note = try ops.createPost(title: "n\(i)").id
            notes.append(note)
            try ops.applyTag(t["week"]!, toPost: note)
        }
        try ops.setGatheringLanes(gathering, lanes: laneSets[0])
    }

    private static func notCoupledLaneSets(_ t: [String: String]) -> [[GatheringLanes.Lane]] {
        let (a, b, c) = (RuleTerm.tag(t["a"]!), RuleTerm.tag(t["b"]!), RuleTerm.tag(t["c"]!))
        return [
            // The measured shape, and its two earlier lanes swapped: the
            // third lane's "+" plans by the last resort alone.
            [.init(name: "a not c", rule: .and([a, .not(c)])), .init(name: "not a", rule: .not(a)),
             .init(name: "c not b", rule: .and([c, .not(b)]))],
            [.init(name: "not a", rule: .not(a)), .init(name: "a not c", rule: .and([a, .not(c)])),
             .init(name: "c not b", rule: .and([c, .not(b)]))],
            // A guard the steered ask already plans: without the lane that
            // blocks #a before #c is planned, the walk without the decisions
            // keeps #a.
            [.init(name: "not a", rule: .not(a)), .init(name: "c not b", rule: .and([c, .not(b)]))],
        ]
    }

    private static func weekOrALaneSets(_ t: [String: String]) -> [[GatheringLanes.Lane]] {
        [
            [.init(rule: .tag(t["a"]!)), .init(rule: .tag(t["b"]!)), .init(rule: .tag(t["c"]!))],
            [.init(rule: .tag(t["a/x"]!)), .init(rule: .or([.tag(t["a"]!), .tag(t["c"]!)])),
             .init(rule: .and([.tag(t["b"]!), .not(.tag(t["done"]!))]))],
            [.init(name: "starred", rule: .star), .init(rule: .tag(t["b"]!)), .init(rule: .not(.tag(t["c"]!)))],
            [.init(rule: .tag(t["c"]!)), .init(rule: .tag(t["a"]!)), .init(rule: .tag(""))],
            // O-F1: the quick path — one lane per option of the gathering's rule.
            [.init(rule: .tag(t["week"]!)), .init(rule: .tag(t["a"]!))],
            // R2-F1: the quick path's lanes REORDERED against the rule's options.
            [.init(rule: .tag(t["a"]!)), .init(rule: .tag(t["week"]!))],
            // R2-F1 piece 2b: an any-of lane standing FIRST, the gathering's
            // first option a later lane.
            [.init(name: "a or c", rule: .or([.tag(t["a"]!), .tag(t["c"]!)])), .init(rule: .tag(t["week"]!))],
            // Ladder round 3 (R3-F1): an any-of lane over a CHILD of the
            // gathering's option (#a/x inside #a), standing first.
            [.init(name: "ax or c", rule: .or([.tag(t["a/x"]!), .tag(t["c"]!)])), .init(rule: .tag(t["week"]!))],
        ]
    }

    private mutating func pick<T>(_ xs: [T]) -> T { xs[Int.random(in: 0..<xs.count, using: &rng)] }

    private func liveNotes() throws -> Int {
        try db.fetchInt("SELECT COUNT(*) FROM container WHERE kind = 'post' AND deleted_at IS NULL") ?? -1
    }

    /// A lane's "+" as the door reads it (`Queries.gatheringMintOutcome(lane:)`).
    private func mintOutcome(lane: Int) throws -> GatheringMint.Outcome {
        try db.read { db in
            let reading = try #require(try Reading.fetchOne(db, key: gathering))
            return try Queries.gatheringMintOutcome(db, reading: reading, lane: lane)
        }
    }

    private func applications() throws -> [String: Bool] {
        try db.read {
            Dictionary(uniqueKeysWithValues: try Row.fetchAll(
                $0, sql: "SELECT id, deleted_at IS NULL AS live FROM post_tag").map { ($0["id"] as String, $0["live"] as Bool) })
        }
    }

    mutating func step(_ index: Int) throws {
        let roll = Int.random(in: 0..<100, using: &rng)
        let note = pick(notes)
        let tag = pick(Array(tags.values).sorted())
        do {
            switch roll {
            case 0..<18: try ops.applyTag(tag, toPost: note)
            case 18..<30: try ops.removeTag(tag, fromPost: note)
            case 30..<35: try ops.setStarred(.post(note), starred: Bool.random(using: &rng))
            case 35..<40: try ops.setGatheringLanes(gathering, lanes: pick(laneSets))
            case 40..<75:
                let count = try db.read { try Queries.gatheringLanes($0, readingID: gathering) }.count
                guard count > 0 else { break }
                let destination: GatheringLanes.Destination =
                    Int.random(in: 0..<5, using: &rng) == 0 ? .unfiled : .lane(Int.random(in: 0..<count, using: &rng))
                let predicted = try db.read {
                    try Queries.laneMoveOutcome($0, readingID: gathering, postID: note, to: destination)
                }
                let before = try applications()
                let allow: Set<String> = Bool.random(using: &rng) ? [tags["done"]!, tags["c"]!] : []
                do {
                    let move = try ops.moveNoteToLane(note, in: gathering, to: destination, allowRemoving: allow)
                    let filed = try db.read { try Queries.assembleReading($0, readingID: gathering) }
                        .first { $0.postID == note }?.laneIndex
                    #expect(filed == {
                        if case .lane(let i) = destination { return i } else { return nil }
                    }(), "a landed move files in its destination (step \(index))")
                    if !move.alreadyThere {
                        seen.insert("moved")
                        guard case .plan? = predicted else {
                            Issue.record("the op landed where the faces' read said it could not (step \(index))")
                            break
                        }
                    }
                } catch let error as OperationError {
                    seen.insert("refused")
                    #expect(try applications() == before, "a refused move writes nothing (step \(index)): \(error)")
                    if case .laneMoveRemovesTags = error {} else if case .plan? = predicted {
                        Issue.record("the faces' read said it lands; the op refused \(error) (step \(index))")
                    }
                }
            case 75..<82:
                let count = try db.read { try Queries.gatheringLanes($0, readingID: gathering) }.count
                guard count > 0 else { break }
                let lane = Int.random(in: 0..<count, using: &rng)
                // O-F1: the door's own read first — the arm asserts it, never
                // swallows the op's refusal.
                let predicted = try mintOutcome(lane: lane)
                let before = try liveNotes()
                do {
                    let result = try ops.newPostInGathering(gathering, inLane: lane)
                    notes.append(result.post.id)
                    seen.insert("minted")
                    guard case .plan = predicted else {
                        Issue.record("lane \(lane)'s \"+\" greyed (\(String(describing: predicted))); the op minted (step \(index))")
                        break
                    }
                    let filed = try db.read { try Queries.assembleReading($0, readingID: gathering) }
                        .first { $0.postID == result.post.id }?.laneIndex
                    #expect(filed == lane, "a lane's mint lands in its lane (step \(index))")
                } catch let error as OperationError {
                    seen.insert("mint refused")
                    #expect(try liveNotes() == before, "a refused mint leaves no stray note (step \(index))")
                    guard case .blocked(let blocker) = predicted else {
                        Issue.record("lane \(lane)'s \"+\" was offered; the op refused \(error) (step \(index))")
                        break
                    }
                    #expect(error == .smartFilterUnsatisfiable(readingID: gathering, reason: blocker.reason),
                            "the op refuses with the door's words (step \(index))")
                }
            case 82..<92:
                if try stack.undoReporting(with: ops)?.changed == true { seen.insert("undone") }
            default:
                _ = try stack.redoReporting(with: ops)
            }
        } catch is OperationError {
            // A typed refusal is a guard working.
        }
        for held in try assertInvariants(index) { seen.insert("lane \(held) held a note") }
    }

    /// Asserts every invariant; returns the lanes holding a note.
    private func assertInvariants(_ index: Int) throws -> Set<Int> {
        try db.read { db -> Set<Int> in
            guard let reading = try Reading.fetchOne(db, key: gathering) else { return [] }
            let lanes = GatheringLanes.decode(reading.lanes)
            let page = try Queries.assembleReading(db, readingID: gathering)
            // 1. the two evaluators agree
            let rule = try #require(RuleGrammar.decode(reading.querySpec))
            for entry in page {
                let post = try #require(try Container.fetchOne(db, key: entry.postID))
                let facts = try Queries.laneNoteFacts(db, rules: [rule] + lanes.map(\.rule), post: post)
                let pure = GatheringLanes.assignment(lanes, note: facts)
                #expect(entry.laneIndex == pure.lane && entry.alsoLanes == pure.also,
                        "SQL and the pure evaluator disagree on \(entry.postID) (step \(index))")
            }
            // 2. grouped
            let order = page.map { $0.laneIndex ?? Int.max }
            #expect(order == order.sorted(), "the page is not grouped lane by lane (step \(index))")
            // 3. membership unchanged by lanes
            var stars = Queries.StarContext()
            let starred = try stars.ids(db, for: rule)
            let members = try String.fetchAll(db, sql: "SELECT id FROM container WHERE kind = 'post' AND deleted_at IS NULL")
                .filter { try Queries.postMatchesRule(db, postID: $0, term: rule, wingID: "", starredNoteIDs: starred) }
            #expect(Set(page.map(\.postID)) == Set(members), "lanes changed who is in the gathering (step \(index))")
            // 7. no false grey: a lane holding a note plans its "+" (O-F1)
            for held in Set(page.compactMap(\.laneIndex)).sorted() {
                let outcome = try Queries.gatheringMintOutcome(db, reading: reading, lane: held)
                if case .blocked = outcome {
                    Issue.record("lane \(held) holds a note but its \"+\" greys: \(outcome) (step \(index))")
                }
            }
            // 8. a one-tag lane on an option of the gathering's any-of plans
            // that tag ALONE (R2-F1) — or greys; never the gathering's first
            // option beside it, whatever order the lanes stand in.
            if case .or(let options) = rule {
                for (i, lane) in lanes.enumerated() {
                    guard case .tag(let id) = lane.rule, options.contains(.tag(id)) else { continue }
                    if case .plan(let plan) = try Queries.gatheringMintOutcome(db, reading: reading, lane: i),
                       plan != .init(tagIDs: [id], star: false) {
                        Issue.record("lane \(i)'s \"+\" plans \(plan) beyond its own tag (step \(index))")
                    }
                }
            }
            // 9. a lane's "+" plans nothing it could drop (R2-F1 piece 2b):
            // without any one planned tag, or the star, the note would not
            // land in that lane — the walk's order never adds what the rest
            // of the plan already meets.
            let ruleIDs = ([rule] + lanes.map(\.rule)).reduce(into: Set<String>()) {
                $0.formUnion(RuleGrammar.tagIDs(of: $1))
            }
            var ruleTags: [String: VariorumCore.Tag] = [:]
            for tag in try VariorumCore.Tag.fetchAll(db, keys: Array(ruleIDs)) { ruleTags[tag.id] = tag }
            func lands(_ tagIDs: [String], star: Bool, in lane: Int) -> Bool {
                let facts = GatheringLanes.NoteFacts(
                    worn: tagIDs.compactMap { ruleTags[$0] }, ruleTags: ruleTags, starred: star)
                return GatheringLanes.matches(rule, note: facts)
                    && GatheringLanes.assignment(lanes, note: facts).lane == lane
            }
            for i in lanes.indices {
                guard case .plan(let plan) = try Queries.gatheringMintOutcome(db, reading: reading, lane: i)
                else { continue }
                for dropped in plan.tagIDs where lands(plan.tagIDs.filter { $0 != dropped }, star: plan.star, in: i) {
                    Issue.record("lane \(i)'s \"+\" plans \(dropped), which it could drop: \(plan) (step \(index))")
                }
                if plan.star, lands(plan.tagIDs, star: false, in: i) {
                    Issue.record("lane \(i)'s \"+\" stars where it could not: \(plan) (step \(index))")
                }
            }
            // 5. no duplicate live application
            #expect(try Int.fetchOne(db, sql: """
                SELECT COUNT(*) FROM (SELECT 1 FROM post_tag WHERE deleted_at IS NULL
                GROUP BY tag_id, post_id HAVING COUNT(*) > 1)
                """) == 0)
            return Set(page.compactMap(\.laneIndex))
        }
    }
}
