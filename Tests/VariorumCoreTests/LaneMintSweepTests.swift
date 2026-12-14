import Foundation
import GRDB
import Testing

@testable import VariorumCore

/// THE LANE DOOR'S ANSWERS, SWEPT (VX-1138). A lane's "+" asks the one planner
/// (`Queries.gatheringMintOutcome(lane:)`) over the gathering's and the lane's
/// rules together; where that plan files under another lane, again with each
/// earlier lane as a NOT; and only where neither files the note in the lane, a
/// LAST RESORT that tells the planner's belt which plans the door can use.
///
/// The sweep draws seeded random gatherings and lane sets — NOT-coupled lanes
/// most of all — and asks every lane's door on both planners (her door; the
/// wire's `starringOnlyWhereNeeded`) two ways: through the door itself, and
/// through the door's first two asks alone (`twoAsks`, composed here over the
/// same planner and the same filing — the door without its last resort).
/// THE ORACLE: every answer is the same, except a door the two asks grey
/// `filesUnderLane` that now plans a note the gathering's rule matches and the
/// lanes file in that lane (the pure evaluator — and the first such doors on
/// her door are minted and assembled, so the assembly's own predicate files
/// them).
///
/// The shape the last resort exists for is rare in a uniform draw (a must
/// that meets the gathering's group makes a plan an earlier NOT lane catches,
/// and the steered ask has no way in), so a share of the draws are that
/// shape relabelled over random tags, with a random option or lane added —
/// and the sweep must meet it at least once, or it measures nothing.
///
/// It also counts, for the record and never asserted, the `filesUnderLane`
/// greys some note COULD land past (a search over the live tags, up to three,
/// starred or not) — before and after — and how many of those after need a
/// tag the gathering's and the lane's rules name only under a NOT or not at
/// all. Those are the steering's own reach (an earlier NOT lane, doubled in
/// the steered ask, is a need the planner never takes a tag for), not the
/// belt's: the last resort closes only the greys the walk without the
/// planner's decisions files.
@Suite("Lanes — the lane door's answers, swept (VX-1138)")
struct LaneMintSweepTests {
    @Test(arguments: [1, 7, 42, 2026] as [UInt64])
    func theLastResortChangesOnlyAFalseGrey(seed: UInt64) throws {
        try withOperations(seed: seed) { ops, db in
            var sweep = try LaneDoorSweep(ops: ops, db: db, rng: SeededGenerator(seed: seed &* 0x2545_F491))
            try sweep.run(gatherings: LaneDoorSweep.gatherings)
            print("[vx1138-sweep] seed \(seed): \(sweep.summary)")
            for example in sweep.examples { print("[vx1138-sweep]   \(example)") }
            #expect(sweep.changed > 0, "the sweep met no false grey the last resort closes (seed \(seed))")
        }
    }
}

private struct LaneDoorSweep {
    static let gatherings = 500

    let ops: Operations
    let db: AppDatabase
    var rng: SeededGenerator
    /// The live tags the rules draw from (`b/x` inside `b`), and one dead tag.
    let live: [RuleTerm]
    let dead: RuleTerm
    let base: Reading
    /// Every tag row the rules can name, live or dead — the pure evaluator's
    /// `ruleTags` (a missing id matches nothing).
    let ruleTags: [String: VariorumCore.Tag]

    var doors = 0, unchanged = 0, changed = 0, changedOnTheWire = 0, assembled = 0
    var greysBefore = 0, falseGreysBefore = 0, falseGreysAfter = 0, falseGreysAfterBeyondTheRules = 0
    var examples: [String] = []

    init(ops: Operations, db: AppDatabase, rng: SeededGenerator) throws {
        self.ops = ops
        self.db = db
        self.rng = rng
        var ids: [String] = []
        for name in ["a", "b", "c", "d"] { ids.append(try ops.createTag(name: name).id) }
        ids.append(try ops.createTag(parent: ids[1], name: "x").id)
        let gone = try ops.createTag(name: "gone")
        try ops.deleteTag(gone.id, removing: .empty)
        live = ids.map { .tag($0) }
        dead = .tag(gone.id)
        base = try ops.createReading(
            name: "sweep", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(ids[0])))
        ruleTags = try db.read { db in
            Dictionary(uniqueKeysWithValues: try VariorumCore.Tag.fetchAll(db).map { ($0.id, $0) })
        }
    }

    var summary: String {
        "\(doors) lane doors (\(doors / 2) her door, \(doors / 2) the wire) · \(unchanged) unchanged · "
            + "\(changed) changed (\(changed - changedOnTheWire) her door, \(changedOnTheWire) the wire; "
            + "\(assembled) minted and assembled) · \(greysBefore) filesUnderLane greys before · "
            + "a note could land past \(falseGreysBefore) of them before, \(falseGreysAfter) after "
            + "(\(falseGreysAfterBeyondTheRules) of those needing a tag the two rules name only under a NOT or not at all)"
    }

    // MARK: - The draw

    private mutating func roll(_ n: Int) -> Int { Int.random(in: 0..<n, using: &rng) }
    private mutating func tag() -> RuleTerm { live[roll(live.count)] }
    private mutating func atom() -> RuleTerm {
        switch roll(100) {
        case 0..<84: tag()
        case 84..<94: .star
        default: dead
        }
    }
    private mutating func anyOf(_ range: ClosedRange<Int>) -> RuleTerm {
        let count = Int.random(in: range, using: &rng)
        var options: [RuleTerm] = []
        while options.count < count {
            let option = atom()
            if !options.contains(option) { options.append(option) }
        }
        return .or(options)
    }
    private mutating func gatheringRule() -> RuleTerm {
        switch roll(100) {
        case 0..<50: anyOf(2...4)
        case 50..<58: tag()
        case 58..<68: .and([tag(), anyOf(2...3)])
        case 68..<84: .and([anyOf(2...4), .not(tag())])
        default: .and([anyOf(2...3), anyOf(2...3)])
        }
    }
    private mutating func laneRule() -> RuleTerm {
        switch roll(100) {
        case 0..<18: tag()
        case 18..<38: .not(tag())
        case 38..<62: .and([tag(), .not(tag())])
        case 62..<74: .or([tag(), tag()])
        case 74..<84: .and([tag(), tag()])
        case 84..<90: .or([tag(), .star])
        case 90..<95: .not(.and([tag(), tag()]))
        default: atom()
        }
    }
    /// The measured shape (gathering `#z OR #x OR #y`, lanes
    /// `[#x AND NOT #y, NOT #x, #y AND NOT #z]`, lane 2's door) over three
    /// distinct random tags — `b` and `b/x` may both be drawn, so the subtree
    /// bends some — the two earlier lanes in either order, and half the time
    /// one more gathering option or one more lane after it.
    private mutating func theMeasuredShape() -> (RuleTerm, [GatheringLanes.Lane]) {
        let picked = live.shuffled(using: &rng)
        let (z, x, y) = (picked[0], picked[1], picked[2])
        var options = [z, x, y]
        if roll(2) == 0 { options.append(atom()) }
        var earlier: [RuleTerm] = [.and([x, .not(y)]), .not(x)]
        if roll(2) == 0 { earlier.reverse() }
        var lanes = (earlier + [.and([y, .not(z)])]).map { GatheringLanes.Lane(rule: $0) }
        if roll(2) == 0 { lanes.append(.init(rule: laneRule())) }
        return (.or(options), lanes)
    }

    mutating func run(gatherings count: Int) throws {
        for n in 0..<count {
            let (rule, lanes): (RuleTerm, [GatheringLanes.Lane])
            if roll(100) < 12 {
                (rule, lanes) = theMeasuredShape()
            } else {
                rule = gatheringRule()
                lanes = (0..<Int.random(in: 1...4, using: &rng)).map { _ in GatheringLanes.Lane(rule: laneRule()) }
            }
            var reading = base
            reading.querySpec = try RuleGrammar.encode(rule)
            reading.lanes = try GatheringLanes.encode(lanes)
            for lane in lanes.indices {
                for wire in [false, true] {
                    try compare(reading, rule: rule, lanes: lanes, lane: lane, wire: wire, draw: n)
                }
            }
        }
    }

    // MARK: - The comparison

    private mutating func compare(
        _ reading: Reading, rule: RuleTerm, lanes: [GatheringLanes.Lane], lane: Int, wire: Bool, draw: Int
    ) throws {
        let (before, after) = try db.read { db -> (GatheringMint.Outcome, GatheringMint.Outcome) in
            func asks(_ starrable: Bool) throws -> GatheringMint.Outcome {
                try twoAsks(db, reading, rule: rule, lanes: lanes, lane: lane, starrable: starrable)
            }
            return wire
                ? (try GatheringMint.starringOnlyWhereNeeded(asks),
                   try Queries.gatheringWireMintOutcome(db, reading: reading, lane: lane))
                : (try asks(true), try Queries.gatheringMintOutcome(db, reading: reading, lane: lane))
        }
        doors += 1
        let grey: Bool = if case .blocked(.filesUnderLane) = before { true } else { false }
        if grey {
            greysBefore += 1
            let landings = notesThatLand(rule: rule, lanes: lanes, lane: lane)
            if !landings.isEmpty { falseGreysBefore += 1 }
            if !landings.isEmpty, case .blocked = after {
                falseGreysAfter += 1
                let named = positivelyNamed(RuleGrammar.conjoin(rule, lanes[lane].rule))
                if !landings.contains(where: { $0.allSatisfy(named.contains) }) { falseGreysAfterBeyondTheRules += 1 }
            }
        }
        if before == after {
            unchanged += 1
            return
        }
        let place = "\(wire ? "the wire" : "her door"), \(describe(rule)) with lanes "
            + "[\(lanes.map { describe($0.rule) }.joined(separator: ", "))], lane \(lane)"
        guard grey, case .plan(let plan) = after, lands(plan.tagIDs, star: plan.star, rule: rule, lanes: lanes) == lane
        else {
            Issue.record("an answer moved that was no false grey — \(place): \(before) → \(after)")
            return
        }
        changed += 1
        if wire { changedOnTheWire += 1 }
        if examples.count < 6 {
            examples.append("\(place): \(before) → plan [\(plan.tagIDs.map(path).joined(separator: ", "))]"
                + (plan.star ? " ★" : ""))
        }
        // The assembly's own predicate, for the first such doors on her door.
        guard !wire, assembled < 4 else { return }
        let gathering = try ops.createReading(
            name: "sweep \(draw)/\(lane)", kind: .gathering, querySpec: reading.querySpec)
        try ops.setGatheringLanes(gathering.id, lanes: lanes)
        let result = try ops.newPostInGathering(gathering.id, inLane: lane)
        let entry = try db.read { try Queries.assembleReading($0, readingID: gathering.id) }
            .first { $0.postID == result.post.id }
        #expect(entry?.laneIndex == lane, "the assembly files the minted note in lane \(lane) — \(place)")
        assembled += 1
    }

    /// The door's first two asks alone — `Queries.gatheringMintOutcome(lane:)`
    /// without its last resort, over the same planner and the same filing.
    private func twoAsks(
        _ db: Database, _ reading: Reading, rule: RuleTerm, lanes: [GatheringLanes.Lane], lane: Int,
        starrable: Bool
    ) throws -> GatheringMint.Outcome {
        func ask(_ term: RuleTerm) throws -> GatheringMint.Outcome {
            var alone = reading
            alone.querySpec = try RuleGrammar.encode(term)
            return try Queries.gatheringMintOutcome(db, reading: alone, starrable: starrable)
        }
        func files(_ plan: GatheringMint.Plan) -> Int? { filed(plan.tagIDs, star: plan.star, lanes: lanes) }
        let composed = RuleGrammar.conjoin(rule, lanes[lane].rule)
        let outcome = try ask(composed)
        guard case .plan(let plan) = outcome else { return outcome }
        let first = files(plan)
        if first == lane { return outcome }
        if lane > 0 {
            let firstLaneWins = lanes[..<lane].reduce(composed) { RuleGrammar.conjoin($0, .not($1.rule)) }
            if case .plan(let steered) = try ask(firstLaneWins), files(steered) == lane { return .plan(steered) }
        }
        let names = try Queries.gatheringLaneNames(db, lanes)
        return .blocked(.filesUnderLane(name: first.map { names[$0] } ?? names[lane]))
    }

    // MARK: - The pure evaluator

    private func facts(_ tagIDs: [String], star: Bool) -> GatheringLanes.NoteFacts {
        GatheringLanes.NoteFacts(worn: tagIDs.compactMap { ruleTags[$0] }, ruleTags: ruleTags, starred: star)
    }

    private func filed(_ tagIDs: [String], star: Bool, lanes: [GatheringLanes.Lane]) -> Int? {
        GatheringLanes.assignment(lanes, note: facts(tagIDs, star: star)).lane
    }

    /// The lane a note wearing these files in, where the gathering shows it.
    private func lands(_ tagIDs: [String], star: Bool, rule: RuleTerm, lanes: [GatheringLanes.Lane]) -> Int? {
        GatheringLanes.matches(rule, note: facts(tagIDs, star: star)) ? filed(tagIDs, star: star, lanes: lanes) : nil
    }

    /// Every wearing of up to three live tags that lands in the lane, starred
    /// or not (every live tag a rule here names is one of the five).
    private func notesThatLand(rule: RuleTerm, lanes: [GatheringLanes.Lane], lane: Int) -> [[String]] {
        let ids = live.compactMap { if case .tag(let id) = $0 { id } else { nil } }
        var wearings: [[String]] = [[]]
        for id in ids { wearings += wearings.filter { $0.count < 3 }.map { $0 + [id] } }
        return wearings.filter { worn in [false, true].contains { lands(worn, star: $0, rule: rule, lanes: lanes) == lane } }
    }

    /// The tags a term names outside any NOT (under an even number of them).
    private func positivelyNamed(_ term: RuleTerm, negated: Bool = false) -> Set<String> {
        switch term {
        case .tag(let id): negated ? [] : [id]
        case .not(let inner): positivelyNamed(inner, negated: !negated)
        case .and(let terms), .or(let terms):
            terms.reduce(into: Set<String>()) { $0.formUnion(positivelyNamed($1, negated: negated)) }
        default: []
        }
    }

    private func path(_ id: String) -> String { ruleTags[id].map { "#" + $0.path } ?? "#\"\(id)\"" }

    private func describe(_ term: RuleTerm) -> String {
        switch term {
        case .tag(let id): path(id)
        case .star: "★"
        case .not(let inner): "NOT " + describe(inner)
        case .and(let terms): "(" + terms.map(describe).joined(separator: " AND ") + ")"
        case .or(let terms): "(" + terms.map(describe).joined(separator: " OR ") + ")"
        default: "\(term)"
        }
    }
}
