# VX-1232 BATCH 6 — the lane door's steering: a design memo (VX-1183)

*The memo writer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 6 BRIEF". The deliverable is `notes/plans/vx-1232/memo-lane-door-steering.md`. Nothing in this record is canon; what another file should say is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no product or test code changes (the planner is read, never edited — A-1232-4); no app build, no hosted run, no stage claim, no walk (the memo's evidence is headless). Nothing is decided: the memo's options and recommendation wait for her sitting. The general "+" and ⌥⌘N greying with the lane's face is from reading the code (`BookLanes.generalMintFace`), not from a run in the app (the probe's line saying "(and the general + on it)" is a label, not a check).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: CLAUDE.md and its canon; the plan's ROSTER row for VX-1183, A-1232-4, A-1232-8, ENVIRONMENT TRAPS, the BATCH 6 BRIEF; `notes/plans/vx-1151-execution-plan.md` BATCH 2 (brief, record, the trace, "Found outside the batch"); `notes/plans/vx-1085-execution-plan.md` FOR A LATER READER and its planner PROVISIONALs (P-1085-R1-1, P-1085-R2-1/R2-2 as amended); SurfaceContracts "Lanes in a gathering"; the code, read only — `Domain/GatheringMint.swift` whole, `Queries/GatheringMintQueries.swift` whole, `Domain/GatheringLanes.swift`, the op `newPostInGathering(inLane:)`, the faces `GatheringNoteDoor.swift` and `BookLanes.swift` (`LaneMintDoor`, `mintHelp`, `mintLane`, `generalMintFace`), `BookView.generalMintLane`; the suites `LaneMintSweepTests`, `LanesSoakTests` (invariant 7), `MintInLaneTests` | DONE |
| 1 | The memo's prose, all six parts, examples traced by hand against the code | DONE (`5720f5795`, `1761a7fd7`) |
| 2 | The probe (ignored scratch, `Tests/VariorumCoreTests/scratchpad/ZZVX1183SteeringProbeTests.swift`): the worked examples asked of the real door and op; the sweep's draw replayed, split by door, classified; four simulated options asked only where today's door greys | DONE — built and run headless after the quiet lifted (one compile fix: an escaping closure captured `self` in a mutating method); text kept below; the file deleted |
| 3 | The ticket's count reproduced | DONE — exactly, both by the committed suite and by the probe's replay (below) |
| 4 | The memo's PENDINGs filled from the probe's output, its DRAFT mark taken off; `git status --porcelain` empty | DONE (this commit) |

## Runs (headless, no stage; logs in the session's scratch, not tracked)

- `swift build --build-tests` — complete (after the probe's one compile fix).
- `swift test --skip-build --filter LaneMintSweepTests` — "Test run with 1 test in 1 suite passed after 18.503 seconds." Its four lines:
  - seed 42: 2594 lane doors · 595 filesUnderLane greys before · a note could land past 275 of them before, **157 after (94** of those needing a tag the two rules name only under a NOT or not at all)
  - seed 1: 2642 · 673 · 283 before, **181 after (100)**
  - seed 2026: 2620 · 634 · 286 before, **198 after (120)**
  - seed 7: 2624 · 659 · 263 before, **167 after (106)**
  - Sums: 10,480 doors · 2,561 greys · 1,107 false before · **703 after = 420 + 283**. The ticket's count reproduces with no difference (the planner has had only comment passes since VX-1151's batch 2 measured it).
- `swift test --skip-build --filter ZZVX1183SteeringProbeTests` — "Test run with 2 tests in 1 suite passed after 18.889 seconds." Then the replay alone again with one more counter (`…/sweepReplayed`) — "Test run with 1 test in 1 suite passed after 9.211 seconds."

## What the probe found (summed over seeds 1 · 7 · 42 · 2026)

| Count | Value |
|---|---|
| Draws · doors (her door / the wire) | 2,000 · 10,480 (5,240 / 5,240) |
| False greys after VX-1138 (the replay) | 703 = kind 1 420 + kind 2 283 — equal to the committed suite |
| Her door | 318 (kind 1 210, kind 2 108) of 5,240 — about 1 in 16.5 |
| The wire (no tool passes a lane today) | 385 (kind 1 210, kind 2 175) |
| Her door's `filesUnderLane` greys after | 1,045 = 318 false + 727 where no note the sweep tried lands |
| Draws with only one-tag lanes | 125 — 0 false greys |
| Her false greys with an earlier lane holding a NOT | 318 of 318 |
| The lane that catches the first plan (her door) | bare `NOT #x` 187 · `#x AND NOT #y` 61 · `NOT (#x AND #y)` 62 · no NOT of its own 8 (another earlier NOT lane blocks) |
| "Plausible" draws (no deleted tag in a rule, no rule naming one tag twice, no two lanes alike) | 895 of 2,000; her doors 2,275; her false greys 172 (kind 1 110, kind 2 62) — about 1 in 13 |
| The VX-1138 shape draws | 251 of 2,000; 61 of her 318 |
| Option b2 — bare `NOT #x` lane as a need, only where #x is named positively (the ticket's literal proposal) | closes 32 of her 108 kind 2 (19 of 62 plausible); the wire 100 of 175 |
| Option b2+ — every earlier lane's NOT pushed inward, kept only where every tag it asks for is named positively | closes 102 of her 108 kind 2 (61 of 62 plausible); the wire 165 of 175 |
| Option b1 — bare `NOT #x` as a need, no guard | her kind 1 123 of 210, kind 2 32 |
| Option b1+ — every earlier NOT pushed inward, no guard | her kind 1 209 of 210, kind 2 107 of 108 — 316 of 318 (plausible 172 of 172) |

Each option was asked only at a door today's door greys, over the same planner as the door (`Queries.gatheringMintOutcome` on the rule alone, as the sweep's `twoAsks` does), and counted as closing only where its plan lands in the lane by the pure evaluator. That shape is a no-op elsewhere by construction, as VX-1138's last resort is. A build would still owe the sweep's real no-op proof.

The worked examples' lines (her door; `op` is `newPostInGathering(inLane:)`):

- **L1** "Week days" = #week, lanes [Monday = #monday, Tuesday = #tuesday], press Tuesday: `LIVE — A new note tagged #week #tuesday, in Tuesday`; op minted `["week", "tuesday"]`.
- **K1a** "Essays" = #essay, [Not yet edited = NOT #edited, Long reads = #long], press Long reads: `GREY — A new note here would file under Not yet edited, which comes first.`; op refused with the same words; first ask `#essay #long` files under "Not yet edited"; b2 grey, b1 `#essay #long #edited` → "Long reads", b2+ grey, b1+ the same as b1; `a note tagged #essay #long #edited files under "Long reads"`; with it there, still GREY.
- **K1b** "Recipes" = #recipe, [To try = #quick AND NOT #tried, Weeknight = #quick], press Weeknight: `GREY — … under To try …`; first ask `#recipe #quick` → "To try"; b2, b1, b2+ grey; b1+ `#recipe #quick #tried` → "Weeknight"; the hand-made note `#recipe #quick #tried` files under "Weeknight".
- **K2a** "Travel" = #travel OR #food, [Food at home = #food AND NOT #travel, Everything else = NOT #food, Trips to plan = #travel AND NOT #booked], press Trips to plan: `GREY — … under Everything else …`; first ask `#travel` → "Everything else"; all four options `#travel #food` → "Trips to plan"; the hand-made `#travel #food` files under "Trips to plan".
- **K2b** "Writing" = #book OR #essay, [Unpublished = NOT #published, Out in the world = #published OR #book], press Out in the world: `GREY — … under Unpublished …`; first ask `#book` → "Unpublished"; all four options `#book #published` → "Out in the world"; the hand-made note files there.
- **T1** "Mail" = #letter OR #postcard, [All mail = #letter OR #postcard, Postcards = #postcard], press Postcards: `GREY — … under All mail …`; every option grey; `a note tagged #postcard files under "All mail"` (an honest grey).
- **N1** "Essays2" = #essay, [Quick reads = (#short AND #finished) OR #poem], press Quick reads: `GREY — Its rule can't match a new note.`; every option grey; `a note tagged #essay #poem files under "Quick reads"`. (The memo calls this gathering "Essays"; the probe needed a second name.)
- **Q1** "Week" = #monday OR #tuesday OR #gym, one-tag lanes [gym, monday, tuesday], press tuesday: `LIVE — A new note tagged #tuesday, in tuesday`.

## The mechanism, traced by hand (the code as read on this branch)

- The lane door (`Queries.gatheringMintOutcome(lane:)`) makes up to three asks of the one planner (`GatheringMint.outcome`): the gathering's rule and the lane's together; the same with every earlier lane conjoined as a NOT (first lane wins); and VX-1138's last resort, the first composition with `accepts: files in this lane`. A plan that files in the lane is returned; else `filesUnderLane(name:)`, named after the lane the first ask's plan files under.
- The planner takes a tag only for a positive need — a top-level tag conjunct, or one option of an any-of group. A top-level NOT conjunct is only checked at the end, and a NOT only steers which option a group takes (`keepsNegations`). So the steered ask's `NOT (NOT #x)` — an earlier lane that is itself `NOT #x` — is a need no walk takes a tag for; and a compound earlier lane (`#x AND NOT #y`) turns into `NOT (#x AND NOT #y)`, which is met by wearing #y, which no walk takes either. `RuleGrammar.conjoin` only spreads top-level ANDs; nothing simplifies a double negation.
- The general doors (the foot's "+ new note", ⌥⌘N) mint into the lane of the note she is on (`BookView.generalMintLane` → `BookLanes.mintLane`) and wear that lane's face (`BookLanes.generalMintFace`), so a false grey on a lane holding a note greys them too while she is on that note.
- The MCP door calls `gatheringWireMintOutcome` without a lane (`Operations+MCPWrites.swift`); the lane parameter exists, no tool passes it. The phone has no lane mint (no `newPostInGathering` in `VariorumMobile/` or `Shared/`).

## FOR THE ORCHESTRATOR

1. **The memo is done** (`notes/plans/vx-1232/memo-lane-door-steering.md`); its count reproduces exactly (703 = 420 + 283), and every example and number in it is quoted from the runs above. It is VX-1183's deliverable (A-1232-4); its three questions belong in HER BUNDLE and on VX-1286, and the ticket waits for her call.
2. **A finding for any later build brief:** the ticket's own proposal (an earlier bare `NOT #x` lane as a need for #x, where a rule names #x positively) closes only 32 of her door's 108 kind-2 greys. Pushing every earlier lane's NOT inward (De Morgan; a double negation becomes a need, `NOT (#x AND NOT #y)` an any-of `NOT #x OR #y`) closes 102. A build should take the full form. The steered composition lives in `Queries/GatheringMintQueries.swift`, and a negation helper is `RuleGrammar`-shaped; both are the tag fold's ground this wave.
3. **Outside VX-1183, seen while writing it:** a lane whose rule has an any-of with an all-of inside (`(#short AND #finished) OR #poem`) greys "Its rule can't match a new note." while a note matching it sits in the lane (probe N1). That is the planner's known unaimable class (`GatheringMint.walk`: "an any-of group with a nested group … is not something a mint can aim at"), so it is not a new bug. The memo names it in part 4 and question 3. Whether it wants its own ticket is the orchestrator's call; this batch files nothing.
4. The memo's draft sentences for option A's hover and option D's receipt are drafts, the words hers. The memo's "plausible" filter is this batch's own definition, said in the memo. It removes only accidents and is not a model of real lane sets.
5. `git status --porcelain` is empty at the end; the probe is deleted and its text is below.

## THE PROBE (the throwaway's text, as run; deleted from the tree)

```swift
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THROWAWAY (VX-1183's design memo, batch 6 of VX-1232). Ignored scratch; never
// committed as code. Its text is kept in notes/plans/vx-1232/batch-6-memo.md.
//
// 1. The memo's worked examples, asked of the real lane door
//    (`Queries.gatheringMintOutcome(lane:)`) and the real op, with a note that
//    could have landed made and assembled.
// 2. The VX-1138 sweep's draw, replayed exactly (the same seeds, the same
//    generator, the same oracle), split by door and classified, plus four
//    simulated steering options asked ONLY where today's door greys.

@Suite("ZZ VX-1183 steering probe")
struct ZZVX1183SteeringProbeTests {
    // MARK: - 1. The worked examples

    @Test func workedExamples() throws {
        try withOperations { ops, db in
            var t: [String: String] = [:]
            func tag(_ path: String) throws -> RuleTerm {
                if let id = t[path] { return .tag(id) }
                let parts = path.split(separator: "/").map(String.init)
                var parent: String?
                var built = ""
                for part in parts {
                    built = built.isEmpty ? part : built + "/" + part
                    if let id = t[built] { parent = id; continue }
                    let made = try ops.createTag(parent: parent, name: part)
                    t[built] = made.id
                    parent = made.id
                }
                return .tag(t[path]!)
            }
            func show(
                _ label: String, gathering name: String, rule: RuleTerm,
                lanes: [(String, RuleTerm)], press: Int, couldWear: [String]
            ) throws {
                let reading = try ops.createReading(name: name, kind: .gathering, querySpec: try RuleGrammar.encode(rule))
                let laneRows = lanes.map { GatheringLanes.Lane(name: $0.0, rule: $0.1) }
                try ops.setGatheringLanes(reading.id, lanes: laneRows)
                let g = try db.read { try #require(try Reading.fetchOne($0, key: reading.id)) }
                let paths = try db.read { try Queries.tagPaths($0, ids: Array(t.values)) }
                func say(_ term: RuleTerm) -> String { ZZDescribe.term(term) { paths[$0].map { "#" + $0 } ?? "?" } }
                print("[vx1183-ex] \(label): gathering \"\(name)\" = \(say(rule))")
                for (i, lane) in lanes.enumerated() { print("[vx1183-ex]   lane \(i + 1) \"\(lane.0)\" = \(say(lane.1))") }
                // What the door says today (her door; the hover is blocker.reason or mintHelp's sentence).
                let outcome = try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: press) }
                switch outcome {
                case .plan(let plan):
                    print("[vx1183-ex]   press \"\(lanes[press].0)\" +: LIVE — A new note tagged "
                          + plan.tagIDs.map { "#" + (paths[$0] ?? "?") }.joined(separator: " ")
                          + (plan.star ? " and starred" : "") + ", in \(lanes[press].0)")
                case .blocked(let blocker):
                    print("[vx1183-ex]   press \"\(lanes[press].0)\" +: GREY — \(blocker.reason)")
                }
                // The op refuses with the same words, and leaves no note.
                do {
                    let made = try ops.newPostInGathering(g.id, inLane: press)
                    print("[vx1183-ex]   op: minted, tags \(made.appliedTagPaths)")
                } catch {
                    print("[vx1183-ex]   op: refused — \(error)")
                }
                // The first ask alone (where option (c) would put the note).
                var alone = g
                alone.querySpec = try RuleGrammar.encode(RuleGrammar.conjoin(rule, lanes[press].1))
                alone.lanes = nil
                if case .plan(let first) = try db.read({ try Queries.gatheringMintOutcome($0, reading: alone) }) {
                    let probe = try ops.createPost(title: "first ask")
                    for id in first.tagIDs { _ = try ops.applyTag(id, toPost: probe.id) }
                    let entry = try db.read { try Queries.assembleReading($0, readingID: g.id) }.first { $0.postID == probe.id }
                    print("[vx1183-ex]   the first ask plans " + first.tagIDs.map { "#" + (paths[$0] ?? "?") }.joined(separator: " ")
                          + " — such a note files under " + (entry?.sectionPath.map { "\"\($0)\"" } ?? "nothing"))
                    try ops.deleteContainer(probe.id)
                }
                // Simulated options, asked of the planner over the rule alone.
                let named = ZZDescribe.positivelyNamed(RuleGrammar.conjoin(rule, lanes[press].1))
                for (option, transform) in ZZOption.all {
                    let earlier = laneRows[..<press].map { transform($0.rule, named) }
                    var variant = g
                    variant.querySpec = try RuleGrammar.encode(earlier.reduce(RuleGrammar.conjoin(rule, lanes[press].1)) {
                        RuleGrammar.conjoin($0, $1)
                    })
                    variant.lanes = nil
                    let answer = try db.read { try Queries.gatheringMintOutcome($0, reading: variant) }
                    switch answer {
                    case .plan(let plan):
                        let note = GatheringLanes.NoteFacts(
                            worn: try db.read { db in try plan.tagIDs.map { try #require(try VariorumCore.Tag.fetchOne(db, key: $0)) } },
                            ruleTags: try db.read { db in Dictionary(uniqueKeysWithValues: try VariorumCore.Tag.fetchAll(db).map { ($0.id, $0) }) },
                            starred: plan.star)
                        let lane = GatheringLanes.assignment(laneRows, note: note).lane
                        print("[vx1183-ex]   option \(option): plans " + plan.tagIDs.map { "#" + (paths[$0] ?? "?") }.joined(separator: " ")
                              + " → files in " + (lane.map { "\"\(lanes[$0].0)\"" } ?? "nothing"))
                    case .blocked(let blocker):
                        print("[vx1183-ex]   option \(option): grey — \(blocker.reason)")
                    }
                }
                // A note that could have landed, made by hand and assembled.
                let note = try ops.createPost(title: "could have")
                for path in couldWear { _ = try ops.applyTag(t[path]!, toPost: note.id) }
                let entry = try db.read { try Queries.assembleReading($0, readingID: g.id) }.first { $0.postID == note.id }
                print("[vx1183-ex]   a note tagged \(couldWear.map { "#" + $0 }.joined(separator: " ")) files under "
                      + (entry?.sectionPath.map { "\"\($0)\"" } ?? "nothing"))
                // With that note in the lane, the door still says the same.
                let again = try db.read { try Queries.gatheringMintOutcome($0, reading: g, lane: press) }
                if case .blocked(let blocker) = again {
                    print("[vx1183-ex]   with it there, the lane's + (and the general + on it) still: GREY — \(blocker.reason)")
                } else {
                    print("[vx1183-ex]   with it there, the lane's +: \(again)")
                }
            }

            // A live door's hover (part 1).
            try show("L1", gathering: "Week days", rule: try tag("week"),
                     lanes: [("Monday", try tag("monday")), ("Tuesday", try tag("tuesday"))],
                     press: 1, couldWear: ["week", "tuesday"])
            // Kind 1 — the way past the earlier lane is a tag only a NOT names.
            try show("K1a", gathering: "Essays", rule: try tag("essay"),
                     lanes: [("Not yet edited", .not(try tag("edited"))), ("Long reads", try tag("long"))],
                     press: 1, couldWear: ["essay", "long", "edited"])
            try show("K1b", gathering: "Recipes", rule: try tag("recipe"),
                     lanes: [("To try", .and([try tag("quick"), .not(try tag("tried"))])), ("Weeknight", try tag("quick"))],
                     press: 1, couldWear: ["recipe", "quick", "tried"])
            // Kind 2 — the way past is a tag the gathering or the lane names positively.
            try show("K2a", gathering: "Travel", rule: .or([try tag("travel"), try tag("food")]),
                     lanes: [("Food at home", .and([try tag("food"), .not(try tag("travel"))])),
                             ("Everything else", .not(try tag("food"))),
                             ("Trips to plan", .and([try tag("travel"), .not(try tag("booked"))]))],
                     press: 2, couldWear: ["travel", "food"])
            try show("K2b", gathering: "Writing", rule: .or([try tag("book"), try tag("essay")]),
                     lanes: [("Unpublished", .not(try tag("published"))),
                             ("Out in the world", .or([try tag("published"), try tag("book")]))],
                     press: 1, couldWear: ["book", "published"])
            // Contrast — an honest grey: no note can ever file there.
            try show("T1", gathering: "Mail", rule: .or([try tag("letter"), try tag("postcard")]),
                     lanes: [("All mail", .or([try tag("letter"), try tag("postcard")])), ("Postcards", try tag("postcard"))],
                     press: 1, couldWear: ["postcard"])
            // Beyond the ticket — a group inside a group.
            try show("N1", gathering: "Essays2", rule: try tag("essay"),
                     lanes: [("Quick reads", .or([.and([try tag("short"), try tag("finished")]), try tag("poem")]))],
                     press: 0, couldWear: ["essay", "poem"])
            // The one-click lanes — a lane per tag, in and out of the rule's order.
            try show("Q1", gathering: "Week", rule: .or([try tag("monday"), try tag("tuesday"), try tag("gym")]),
                     lanes: [("gym", try tag("gym")), ("monday", try tag("monday")), ("tuesday", try tag("tuesday"))],
                     press: 2, couldWear: ["tuesday"])
        }
    }

    // MARK: - 2. The sweep, replayed and classified

    @Test(arguments: [1, 7, 42, 2026] as [UInt64])
    func sweepReplayed(seed: UInt64) throws {
        try withOperations(seed: seed) { ops, db in
            var sweep = try ZZSweep(ops: ops, db: db, rng: SeededGenerator(seed: seed &* 0x2545_F491))
            try sweep.run(gatherings: 500)
            print("[vx1183-sweep] seed \(seed): " + sweep.counts.map { "\($0.key)=\($0.value)" }.sorted().joined(separator: " "))
            for example in sweep.examples { print("[vx1183-sweep]   \(example)") }
        }
    }
}

// MARK: - Simulated options (each asked only where today's door greys)

enum ZZOption {
    /// (b2) the ticket's literal proposal: an earlier lane that is a bare
    /// `NOT #x` steers as a need for #x, where the gathering's or the lane's
    /// rule names #x positively; else as today.
    static func bareGuarded(_ lane: RuleTerm, _ named: Set<String>) -> RuleTerm {
        if case .not(.tag(let x)) = lane, named.contains(x) { return .tag(x) }
        return .not(lane)
    }
    /// (b1-literal) the same with no guard: #x taken whatever names it.
    static func bareAny(_ lane: RuleTerm, _ named: Set<String>) -> RuleTerm {
        if case .not(.tag(let x)) = lane { return .tag(x) }
        return .not(lane)
    }
    /// (b2-full) every earlier lane's NOT pushed inward (a double negation
    /// becomes a need, NOT (x AND NOT y) a choice "not x, or y"), kept only
    /// where every tag it would ask a note to wear is positively named.
    static func pushedGuarded(_ lane: RuleTerm, _ named: Set<String>) -> RuleTerm {
        let pushed = ZZDescribe.pushNot(lane, negate: true)
        return ZZDescribe.positivelyNamed(pushed).isSubset(of: named) ? pushed : .not(lane)
    }
    /// (b1-full) every earlier lane's NOT pushed inward, no guard.
    static func pushedAny(_ lane: RuleTerm, _ named: Set<String>) -> RuleTerm {
        ZZDescribe.pushNot(lane, negate: true)
    }
    static var all: [(String, (RuleTerm, Set<String>) -> RuleTerm)] {
        [
        ("b2 (bare not, named)", bareGuarded), ("b1 (bare not, any)", bareAny),
        ("b2+ (all nots, named)", pushedGuarded), ("b1+ (all nots, any)", pushedAny),
        ]
    }
}

enum ZZDescribe {
    static func term(_ t: RuleTerm, _ path: (String) -> String) -> String {
        switch t {
        case .tag(let id): path(id)
        case .star: "★"
        case .not(let inner): "NOT " + term(inner, path)
        case .and(let ts): "(" + ts.map { term($0, path) }.joined(separator: " AND ") + ")"
        case .or(let ts): "(" + ts.map { term($0, path) }.joined(separator: " OR ") + ")"
        default: "\(t)"
        }
    }
    static func positivelyNamed(_ t: RuleTerm, negated: Bool = false) -> Set<String> {
        switch t {
        case .tag(let id): negated ? [] : [id]
        case .not(let inner): positivelyNamed(inner, negated: !negated)
        case .and(let ts), .or(let ts): ts.reduce(into: Set<String>()) { $0.formUnion(positivelyNamed($1, negated: negated)) }
        default: []
        }
    }
    /// Negation pushed to the atoms (De Morgan); meaning unchanged.
    static func pushNot(_ t: RuleTerm, negate: Bool) -> RuleTerm {
        switch t {
        case .not(let inner): pushNot(inner, negate: !negate)
        case .and(let ts): negate ? .or(ts.map { pushNot($0, negate: true) }) : .and(ts.map { pushNot($0, negate: false) })
        case .or(let ts): negate ? .and(ts.map { pushNot($0, negate: true) }) : .or(ts.map { pushNot($0, negate: false) })
        default: negate ? .not(t) : t
        }
    }
    static func ids(_ t: RuleTerm) -> [String] {
        switch t {
        case .tag(let id): [id]
        case .not(let inner): ids(inner)
        case .and(let ts), .or(let ts): ts.flatMap(ids)
        default: []
        }
    }
}

// MARK: - The sweep's draw, replayed (LaneMintSweepTests' LaneDoorSweep, verbatim draw)

private struct ZZSweep {
    let ops: Operations
    let db: AppDatabase
    var rng: SeededGenerator
    let live: [RuleTerm]
    let dead: RuleTerm
    let base: Reading
    let ruleTags: [String: VariorumCore.Tag]
    var counts: [String: Int] = [:]
    var examples: [String] = []
    var shown: [String: Int] = [:]

    init(ops: Operations, db: AppDatabase, rng: SeededGenerator) throws {
        self.ops = ops
        self.db = db
        self.rng = rng
        var ids: [String] = []
        for name in ["a", "b", "c", "d"] { ids.append(try ops.createTag(name: name).id) }
        ids.append(try ops.createTag(parent: ids[1], name: "x").id)
        let gone = try ops.createTag(name: "gone")
        try ops.deleteTag(gone.id)
        live = ids.map { .tag($0) }
        dead = .tag(gone.id)
        base = try ops.createReading(name: "sweep", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(ids[0])))
        ruleTags = try db.read { db in
            Dictionary(uniqueKeysWithValues: try VariorumCore.Tag.fetchAll(db).map { ($0.id, $0) })
        }
    }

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

    private mutating func bump(_ key: String, _ by: Int = 1) { counts[key, default: 0] += by }

    mutating func run(gatherings count: Int) throws {
        for _ in 0..<count {
            let (rule, lanes): (RuleTerm, [GatheringLanes.Lane])
            let shaped = roll(100) < 12
            if shaped {
                (rule, lanes) = theMeasuredShape()
            } else {
                rule = gatheringRule()
                lanes = (0..<Int.random(in: 1...4, using: &rng)).map { _ in GatheringLanes.Lane(rule: laneRule()) }
            }
            var reading = base
            reading.querySpec = try RuleGrammar.encode(rule)
            reading.lanes = try GatheringLanes.encode(lanes)
            let plausible = isPlausible(rule, lanes)
            let oneTagLanes = lanes.allSatisfy { if case .tag(let id) = $0.rule { id != idOf(dead) } else { false } }
            bump("draws")
            if shaped { bump("draws.shape") }
            if plausible { bump("draws.plausible") }
            if oneTagLanes { bump("draws.oneTagLanes") }
            for lane in lanes.indices {
                for wire in [false, true] {
                    try compare(reading, rule: rule, lanes: lanes, lane: lane, wire: wire,
                                shaped: shaped, plausible: plausible, oneTagLanes: oneTagLanes)
                }
            }
        }
    }

    private func idOf(_ t: RuleTerm) -> String { if case .tag(let id) = t { id } else { "" } }

    /// No rule names a deleted tag; no rule names one tag twice; no two lanes alike.
    private func isPlausible(_ rule: RuleTerm, _ lanes: [GatheringLanes.Lane]) -> Bool {
        let rules = [rule] + lanes.map(\.rule)
        if rules.contains(where: { ZZDescribe.ids($0).contains(idOf(dead)) }) { return false }
        if rules.contains(where: { Set(ZZDescribe.ids($0)).count != ZZDescribe.ids($0).count }) { return false }
        for i in lanes.indices { for j in lanes.indices where j > i && lanes[i].rule == lanes[j].rule { return false } }
        return true
    }

    private mutating func compare(
        _ reading: Reading, rule: RuleTerm, lanes: [GatheringLanes.Lane], lane: Int, wire: Bool,
        shaped: Bool, plausible: Bool, oneTagLanes: Bool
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
        let door = wire ? "wire" : "her"
        bump("doors")
        bump("doors.\(door)")
        if plausible { bump("doors.\(door).plausible") }
        let greyBefore: Bool = if case .blocked(.filesUnderLane) = before { true } else { false }
        let greyAfter: Bool = if case .blocked(.filesUnderLane) = after { true } else { false }
        if greyBefore { bump("greysBefore") }
        if greyAfter { bump("greysAfter.\(door)") }
        guard greyBefore else { return }
        let landings = notesThatLand(rule: rule, lanes: lanes, lane: lane)
        if !landings.isEmpty { bump("falseBefore") }
        guard !landings.isEmpty, case .blocked = after else {
            if greyAfter { bump("trueGreyAfter.\(door)") }
            return
        }
        // A false grey after the fix — the ticket's 703.
        let composed = RuleGrammar.conjoin(rule, lanes[lane].rule)
        let named = ZZDescribe.positivelyNamed(composed)
        let kind = landings.contains(where: { $0.allSatisfy(named.contains) }) ? 2 : 1
        bump("false")
        bump("false.kind\(kind)")
        bump("false.\(door)")
        bump("false.\(door).kind\(kind)")
        if shaped { bump("false.\(door).shape") }
        if plausible { bump("false.\(door).plausible"); bump("false.\(door).plausible.kind\(kind)") }
        if oneTagLanes { bump("false.\(door).oneTagLanes") }
        // The lane the first ask's note files under, and its shape.
        let catching = try db.read { db -> Int? in
            var alone = reading
            alone.querySpec = try RuleGrammar.encode(composed)
            alone.lanes = nil
            guard case .plan(let plan) = try Queries.gatheringMintOutcome(db, reading: alone, starrable: !wire) else { return nil }
            return filed(plan.tagIDs, star: plan.star, lanes: lanes)
        }
        if !wire, let catching {
            let shape: String = switch lanes[catching].rule {
            case .not(.tag): "bareNot"
            case .and(let ts) where ts.contains(where: { if case .not = $0 { true } else { false } }): "andNot"
            case .not: "notGroup"
            default: "other"
            }
            bump("false.her.catching.\(shape)")
            bump("false.her.kind\(kind).catching.\(shape)")
            func hasNot(_ t: RuleTerm) -> Bool {
                switch t {
                case .not: true
                case .and(let ts), .or(let ts): ts.contains(where: hasNot)
                default: false
                }
            }
            if lanes[..<lane].contains(where: { hasNot($0.rule) }) { bump("false.her.earlierLaneHasNot") }
            if shape == "other" {
                let known = ruleTags
                let path: (String) -> String = { id in known[id].map { "#" + $0.path } ?? "#?" }
                examples.append("other catcher: \(ZZDescribe.term(rule, path)) lanes ["
                    + lanes.map { ZZDescribe.term($0.rule, path) }.joined(separator: ", ") + "] lane \(lane), caught by \(catching)")
            }
        }
        // The simulated options, each asked only here (today's grey).
        for (option, transform) in ZZOption.all {
            let steered = try db.read { db -> GatheringMint.Outcome in
                func ask(_ starrable: Bool) throws -> GatheringMint.Outcome {
                    var alone = reading
                    alone.querySpec = try RuleGrammar.encode(lanes[..<lane].reduce(composed) {
                        RuleGrammar.conjoin($0, transform($1.rule, named))
                    })
                    alone.lanes = nil
                    return try Queries.gatheringMintOutcome(db, reading: alone, starrable: starrable)
                }
                return wire ? try GatheringMint.starringOnlyWhereNeeded(ask) : try ask(true)
            }
            if case .plan(let plan) = steered, lands(plan.tagIDs, star: plan.star, rule: rule, lanes: lanes) == lane {
                bump("closed.\(option).\(door).kind\(kind)")
                if plausible { bump("closed.\(option).\(door).plausible.kind\(kind)") }
            }
        }
        // The simplest of each kind on her door, for the memo's examples.
        if !wire, plausible, lanes.count <= 3, shown["k\(kind)", default: 0] < 8 {
            shown["k\(kind)", default: 0] += 1
            let known = ruleTags
            let path: (String) -> String = { id in known[id].map { "#" + $0.path } ?? "#?" }
            examples.append("kind \(kind): \(ZZDescribe.term(rule, path)) lanes ["
                + lanes.map { ZZDescribe.term($0.rule, path) }.joined(separator: ", ")
                + "] lane \(lane) — lands e.g. [" + (landings.min { $0.count < $1.count } ?? []).map(path).joined(separator: ", ") + "]")
        }
    }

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

    private func facts(_ tagIDs: [String], star: Bool) -> GatheringLanes.NoteFacts {
        GatheringLanes.NoteFacts(worn: tagIDs.compactMap { ruleTags[$0] }, ruleTags: ruleTags, starred: star)
    }
    private func filed(_ tagIDs: [String], star: Bool, lanes: [GatheringLanes.Lane]) -> Int? {
        GatheringLanes.assignment(lanes, note: facts(tagIDs, star: star)).lane
    }
    private func lands(_ tagIDs: [String], star: Bool, rule: RuleTerm, lanes: [GatheringLanes.Lane]) -> Int? {
        GatheringLanes.matches(rule, note: facts(tagIDs, star: star)) ? filed(tagIDs, star: star, lanes: lanes) : nil
    }
    private func notesThatLand(rule: RuleTerm, lanes: [GatheringLanes.Lane], lane: Int) -> [[String]] {
        let ids = live.compactMap { if case .tag(let id) = $0 { id } else { nil } }
        var wearings: [[String]] = [[]]
        for id in ids { wearings += wearings.filter { $0.count < 3 }.map { $0 + [id] } }
        return wearings.filter { worn in [false, true].contains { lands(worn, star: $0, rule: rule, lanes: lanes) == lane } }
    }
}
```
