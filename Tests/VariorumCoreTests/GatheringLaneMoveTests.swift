import Foundation
import Testing
@testable import VariorumCore

// VX-1037 — the lane-move planner (`GatheringLanes.planMove`): §4d's four
// steps as R-1036-31 confirmed them, R-1036-32's ask, the star-lane
// PROVISIONAL, step 4's belt, and L-6's edges — each pinned on the pure layer.
@Suite("Lanes — the move planner (VX-1037, R-1036-31/-32)")
struct GatheringLaneMoveTests {
    private static let stamp = Date(timeIntervalSince1970: 1_782_864_000)
    private static func tag(_ path: String, dead: Bool = false) -> VariorumCore.Tag {
        VariorumCore.Tag(
            id: "t-" + path, name: String(path.split(separator: "/").last ?? ""), path: path,
            createdAt: stamp, updatedAt: stamp, deletedAt: dead ? stamp : nil)
    }
    private static let paths = [
        "week", "monday", "tuesday", "wednesday", "thursday", "friday", "variorum", "todo",
        "done", "waiting", "work", "urgent", "later", "mon", "inbox",
    ]
    private let all: [String: VariorumCore.Tag] = Dictionary(
        uniqueKeysWithValues: GatheringLaneMoveTests.paths.map { ("t-" + $0, GatheringLaneMoveTests.tag($0)) })
    private func t(_ path: String) -> RuleTerm { .tag("t-" + path) }
    private func id(_ path: String) -> String { "t-" + path }

    private func note(_ paths: [String], starred: Bool = false, entryDate: String? = nil) -> GatheringLanes.NoteFacts {
        GatheringLanes.NoteFacts(
            worn: paths.map { all["t-" + $0]! }, ruleTags: all, starred: starred, entryDate: entryDate)
    }

    private func move(
        _ worn: [String], rule: RuleTerm? = nil, lanes: [RuleTerm], to destination: GatheringLanes.Destination,
        starred: Bool = false, archived: Bool = false, entryDate: String? = nil
    ) -> GatheringLanes.MoveOutcome {
        let laneList = lanes.map { GatheringLanes.Lane(rule: $0) }
        let names = laneList.enumerated().map { index, lane in
            GatheringLanes.displayName(lane, at: index) { all[$0]?.name }
        }
        return GatheringLanes.planMove(
            archived: archived, finished: false, gatheringRule: rule ?? t("week"), lanes: laneList,
            laneNames: names, gatheringWing: "", note: note(worn, starred: starred, entryDate: entryDate),
            to: destination)
    }

    private var days: [RuleTerm] { ["monday", "tuesday", "wednesday", "thursday", "friday"].map(t) }

    // MARK: - The four steps

    /// HER EXAMPLE (§4d, R-1036-31): variorum · todo · tuesday dragged to
    /// monday — #monday on, #tuesday off, #variorum and #todo untouched.
    @Test func herExampleAddsMondayRemovesTuesdayAndTouchesNothingElse() {
        #expect(move(["week", "variorum", "todo", "tuesday"], lanes: days, to: .lane(0))
                == .plan(.init(from: 1, to: .lane(0), add: [id("monday")], remove: [id("tuesday")],
                               requiresRemoving: [])))
    }

    /// any of: leaving takes off whichever it wears; arriving adds the first.
    @Test func anAnyOfLaneTakesOffWhicheverItWearsAndAddsItsFirst() {
        let lanes: [RuleTerm] = [.or([t("mon"), t("monday")]), t("tuesday")]
        #expect(move(["week", "monday", "mon"], lanes: lanes, to: .lane(1))
                == .plan(.init(from: 0, to: .lane(1), add: [id("tuesday")],
                               remove: [id("mon"), id("monday")], requiresRemoving: [])),
                "leaving: whichever (here both) of the any-of's tags it wears")
        #expect(move(["week", "tuesday"], lanes: lanes, to: .lane(0))
                == .plan(.init(from: 1, to: .lane(0), add: [id("mon")], remove: [id("tuesday")],
                               requiresRemoving: [])),
                "arriving: the any-of's first option")
    }

    /// all of: leaving takes off both, except one the destination needs.
    @Test func anAllOfLaneLeavesBehindTheTagTheDestinationAlsoAsksFor() {
        let lanes: [RuleTerm] = [.and([t("work"), t("urgent")]), .and([t("urgent"), t("later")])]
        #expect(move(["week", "work", "urgent"], lanes: lanes, to: .lane(1))
                == .plan(.init(from: 0, to: .lane(1), add: [id("later")], remove: [id("work")],
                               requiresRemoving: [])))
    }

    /// L-6(b) read as NECESSITY: a source tag that keeps the note in the
    /// gathering stays; one another tag already keeps it in comes off.
    @Test func aTagThatKeepsTheNoteInTheGatheringStaysAndOneThatDoesntComesOff() {
        // The quick path (L-8): the gathering gathers any of its lanes' tags.
        let quick: RuleTerm = .or(["monday", "tuesday", "wednesday"].map(t))
        let lanes = ["monday", "tuesday", "wednesday"].map(t)
        #expect(move(["monday"], rule: quick, lanes: lanes, to: .lane(1))
                == .plan(.init(from: 0, to: .lane(1), add: [id("tuesday")], remove: [id("monday")],
                               requiresRemoving: [])),
                "in a quick-path gathering a move swaps the tags — #tuesday keeps it in")
        // A destination the gathering does not gather: #monday is what keeps
        // it in, so it stays — and monday comes before waiting (the drawn edge b).
        let narrow: RuleTerm = .or([t("monday"), t("tuesday")])
        #expect(move(["monday"], rule: narrow, lanes: [t("monday"), t("tuesday"), t("waiting")], to: .lane(2))
                == .blocked(.filesElsewhere(lane: "monday")))
    }

    /// Step 3: a tag no lane names is never touched, even when the source
    /// lane's rule is satisfied by more than one tag.
    @Test func nothingElseIsTouched() {
        guard case .plan(let plan) = move(["week", "inbox", "friday", "todo"], lanes: days, to: .lane(2))
        else { Issue.record("expected a plan"); return }
        #expect(plan.add == [id("wednesday")])
        #expect(plan.remove == [id("friday")])
        #expect(!(plan.add + plan.remove).contains(id("inbox")) && !(plan.add + plan.remove).contains(id("todo")))
    }

    // MARK: - R-1036-32: the destination leaves out a tag the note wears

    @Test func aDestinationThatLeavesOutAWornTagAsksToRemoveIt() {
        let lanes: [RuleTerm] = [t("monday"), .and([t("tuesday"), .not(t("done"))])]
        #expect(move(["week", "monday", "done"], lanes: lanes, to: .lane(1))
                == .plan(.init(from: 0, to: .lane(1), add: [id("tuesday")], remove: [id("monday")],
                               requiresRemoving: [id("done")])),
                "tuesday leaves out #done — the plan names it, off only on her yes")
        #expect(move(["week", "monday"], lanes: lanes, to: .lane(1))
                == .plan(.init(from: 0, to: .lane(1), add: [id("tuesday")], remove: [id("monday")],
                               requiresRemoving: [])),
                "a note not wearing it is asked nothing")
    }

    /// Ladder round 3 (R3-F3) — the R-1036-32 re-plan where the left-out tag
    /// was what met the GATHERING's group: a gathering of #done OR #monday OR
    /// #tuesday, lanes [#monday, #tuesday AND NOT #done], an unfiled note
    /// wearing #done alone, dropped on tuesday. Re-planned without #done, the
    /// destination's own #tuesday meets the gathering's group, so the move
    /// adds #tuesday alone and asks before taking #done off. The walk before
    /// ladder round 2 filled the group with its first option keeping the NOT
    /// — #monday, a tag the destination does not name (R-1036-31 licenses only
    /// the destination lane's) — and refused "it would still file under
    /// monday", where a note wearing #tuesday lands.
    @Test func aLeftOutTagThatMetTheGatheringIsReplannedByTheDestinationsOwnTag() {
        let rule: RuleTerm = .or([t("done"), t("monday"), t("tuesday")])
        let lanes: [RuleTerm] = [t("monday"), .and([t("tuesday"), .not(t("done"))])]
        #expect(move(["done"], rule: rule, lanes: lanes, to: .lane(1))
                == .plan(.init(from: nil, to: .lane(1), add: [id("tuesday")], remove: [],
                               requiresRemoving: [id("done")])))
    }

    @Test func aNotTheDestinationsOtherBranchSatisfiesAsksNothing() {
        let lanes: [RuleTerm] = [t("monday"), .or([t("tuesday"), .not(t("done"))])]
        guard case .plan(let plan) = move(["week", "monday", "done"], lanes: lanes, to: .lane(1))
        else { Issue.record("expected a plan"); return }
        #expect(plan.requiresRemoving.isEmpty)
        #expect(plan.add == [id("tuesday")])
    }

    // MARK: - Star lanes (PROVISIONAL): neither source nor destination

    @Test func aLaneThatCollectsByTheStarIsNeitherSourceNorDestination() {
        let lanes: [RuleTerm] = [.star, t("monday")]
        #expect(move(["week", "monday"], lanes: lanes, to: .lane(0))
                == .blocked(.starLane(name: "Lane 1")))
        #expect(move(["week"], lanes: lanes, to: .lane(1), starred: true)
                == .blocked(.starLane(name: "Lane 1")),
                "a starred note in the star lane cannot be moved out by tagging")
    }

    // MARK: - Step 4's belt

    @Test func aMoveTheNoteWouldStillFileAheadOfRefusesNamingTheLane() {
        // Wears monday AND thursday: files under monday, also thursday. A move
        // to friday takes #monday off — thursday then catches it.
        #expect(move(["week", "monday", "thursday"], lanes: days, to: .lane(4))
                == .blocked(.filesElsewhere(lane: "thursday")))
        // …while a move to tuesday lands: tuesday comes before thursday.
        #expect(move(["week", "monday", "thursday"], lanes: days, to: .lane(1))
                == .plan(.init(from: 0, to: .lane(1), add: [id("tuesday")], remove: [id("monday")],
                               requiresRemoving: [])))
    }

    @Test func aMoveToUnfiledRemovesTheSourcesTagsAndRefusesWhenAnotherLaneCatchesIt() {
        #expect(move(["week", "tuesday"], lanes: days, to: .unfiled)
                == .plan(.init(from: 1, to: .unfiled, add: [], remove: [id("tuesday")], requiresRemoving: [])))
        #expect(move(["week", "tuesday", "friday"], lanes: days, to: .unfiled)
                == .blocked(.filesElsewhere(lane: "friday")), "L-6(c): another lane catches it — named")
        let quick: RuleTerm = .or(["monday", "tuesday"].map(t))
        #expect(move(["monday"], rule: quick, lanes: ["monday", "tuesday"].map(t), to: .unfiled)
                == .blocked(.filesElsewhere(lane: "monday")),
                "a quick-path gathering has no unfiled: #monday is what keeps it in")
    }

    @Test func anUnfiledNoteMovesIntoALaneByTheLanesTags() {
        #expect(move(["week", "inbox"], lanes: days, to: .lane(3))
                == .plan(.init(from: nil, to: .lane(3), add: [id("thursday")], remove: [], requiresRemoving: [])))
    }

    /// The R-1036-32 set's walk: a tag under an ODD number of NOTs, first
    /// appearance, deduplicated; the dead term never nominates.
    @Test func theLeftOutTagsAreTheOnesUnderAnOddNumberOfNots() {
        #expect(RuleGrammar.negativeTagIDs(of: .and([
            .not(.tag("a")), .not(.not(.tag("b"))), .tag("c"), .not(.or([.tag("d"), .tag(""), .tag("a")])),
        ])) == ["a", "d"])
        #expect(RuleGrammar.negativeTagIDs(of: nil).isEmpty)
    }

    // MARK: - The blockers

    @Test func theRefusalsSayTheirOwnThing() {
        #expect(move(["week", "monday"], lanes: days, to: .lane(0)) == .alreadyThere)
        #expect(move(["week", "inbox"], lanes: days, to: .unfiled) == .alreadyThere)
        #expect(move(["inbox"], lanes: days, to: .lane(0)) == .blocked(.notInGathering))
        #expect(move(["week", "monday"], lanes: days, to: .lane(9)) == .blocked(.noSuchLane))
        #expect(move(["week", "monday"], lanes: days, to: .lane(1), archived: true) == .blocked(.archived))
        #expect(move(["week", "monday"], lanes: [t("monday"), .legacyEntryDateFrom("2027-01-01")], to: .lane(1))
                == .blocked(.unmeetable(lane: "Lane 2", .datedRule)),
                "a destination tagging cannot meet refuses in the planner's own sentence (L-6(a))")
        #expect(move(["week", "monday"], rule: .and([t("week"), .not(t("done"))]),
                     lanes: [t("monday"), t("done")], to: .lane(1))
                == .blocked(.unmeetable(lane: "done", .unreachableTerm)),
                "a lane the gathering's own rule leaves out can't be met")
        let reasons: [GatheringLanes.MoveBlocker] = [
            .archived, .finished, .noSuchLane, .notInGathering, .starLane(name: "x"),
            .unmeetable(lane: "x", .unreachableTerm), .unmeetable(lane: "x", .deadTag(path: "y")),
            .filesElsewhere(lane: "x"), .filesElsewhere(lane: nil), .leavesGathering,
        ]
        #expect(Set(reasons.map(\.reason)).count == reasons.count, "each says its own thing")
    }
}
