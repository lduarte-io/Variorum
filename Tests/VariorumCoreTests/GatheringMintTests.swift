import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-217 — a new note born inside a gathering (option (A) as ruled, her
// R-VX214-3/4; the run record `notes/plans/fixes/vx-214-settings-launch-polish.md`).
// The planner is pure and the op's transitions are exact: the note is born
// in the gathering's wing wearing what the rule needs, the gathering shows
// it, no membership row exists, and every refusal leaves nothing behind.

@Suite("Gathering mint — the planner (VX-217)")
struct GatheringMintPlannerTests {
    /// `parent` names each child tag's parent (the tag tree, for subtree
    /// coverage: a note wearing a child matches its ancestors' terms).
    private func outcome(
        _ term: RuleTerm?, archived: Bool = false, finished: Bool = false,
        dead: Set<String> = [], parent: [String: String] = [:], starrable: Bool = true
    ) -> GatheringMint.Outcome {
        GatheringMint.outcome(
            archived: archived, finished: finished,
            rule: term.map { .rule($0) } ?? .none,
            tagIsLive: { !dead.contains($0) },
            deadTagPath: { "path-of-\($0)" },
            tagCovers: { ruleTag, worn in
                var at: String? = worn
                while let tag = at {
                    if tag == ruleTag { return true }
                    at = parent[tag]
                }
                return false
            },
            starrable: starrable)
    }

    /// The wire's planner (`starringOnlyWhereNeeded`) over the same facts.
    private func wireOutcome(_ term: RuleTerm, parent: [String: String] = [:]) -> GatheringMint.Outcome {
        GatheringMint.starringOnlyWhereNeeded { outcome(term, parent: parent, starrable: $0) }
    }

    @Test func aTagRulePlansItsTagsInRuleOrderOnce() {
        #expect(outcome(.and([.tag("b"), .tag("a"), .tag("b")]))
                == .plan(.init(tagIDs: ["b", "a"], star: false)))
        #expect(outcome(.tag("a")) == .plan(.init(tagIDs: ["a"], star: false)))
    }

    /// R-VX214-4 — her "autostar a note at creation".
    @Test func aStarTermIsSatisfiableAtMint() {
        #expect(outcome(.star) == .plan(.init(tagIDs: [], star: true)))
        #expect(outcome(.and([.tag("a"), .star])) == .plan(.init(tagIDs: ["a"], star: true)))
    }

    @Test func anAnyOfGroupTakesItsFirstSatisfiableOption() {
        #expect(outcome(.or([.tag("a"), .tag("b")])) == .plan(.init(tagIDs: ["a"], star: false)))
        #expect(outcome(.or([.tag("a"), .tag("b")]), dead: ["a"])
                == .plan(.init(tagIDs: ["b"], star: false)),
                "a dead first option need not grey a door another option opens")
        #expect(outcome(.or([.star, .tag("b")])) == .plan(.init(tagIDs: [], star: true)))
        #expect(outcome(.and([.tag("b"), .or([.tag("a"), .tag("b")])]))
                == .plan(.init(tagIDs: ["b"], star: false)),
                "a group another conjunct already meets adds nothing")
    }

    /// Ladder round 2 (R2-F1): a group a LATER conjunct meets adds nothing
    /// either — the walk's order is never the note's. A lane's mint is
    /// `gathering AND lane`, so the lane's own tag comes AFTER the gathering's
    /// any-of group; the group took its first option before the tag was
    /// planned and the note wore both. The subtree form too (a child of an
    /// option meets the group), and no star the rule does not need. What
    /// stays: the tags in rule order, and a dead later conjunct named.
    @Test func aGroupALaterConjunctMeetsAddsNothing() {
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .tag("b")]))
                == .plan(.init(tagIDs: ["b"], star: false)))
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .tag("b/x")]), parent: ["b/x": "b"])
                == .plan(.init(tagIDs: ["b/x"], star: false)), "the subtree form")
        #expect(outcome(.and([.or([.star, .tag("a")]), .tag("a")]))
                == .plan(.init(tagIDs: ["a"], star: false)), "no star the rule does not need")
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .tag("c")]))
                == .plan(.init(tagIDs: ["a", "c"], star: false)), "rule order: the group's pick, then the tag")
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .tag("b")]), dead: ["b"])
                == .blocked(.deadTag(path: "path-of-b")), "a dead later tag meets nothing and is named")
    }

    /// R2-F1's other half: a group's PICK sees what the note must wear — its
    /// plain tags, wherever they stand — so a NOT over the pick and a later
    /// tag steers it (the round-1 lane steering's own shape: an earlier lane
    /// `#a AND #c` as a NOT, before the lane's #c). The pick used to see only
    /// what came before it, took #a, and the final check greyed the door.
    @Test func aGroupsPickSeesTheTagsTheNoteMustWear() {
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .tag("c"), .not(.and([.tag("a"), .tag("c")]))]))
                == .plan(.init(tagIDs: ["b", "c"], star: false)))
    }

    /// R2-F1's remainder (piece 2b): TWO any-of groups — a group's pick
    /// prefers an option a LATER group also takes, so the later group then
    /// adds nothing (an any-of lane standing before the gathering's own
    /// group, or after it). The NOTs still outrank the preference, and with
    /// no shared option each group takes its first, in rule order.
    @Test func aGroupsPickPrefersAnOptionALaterGroupAlsoTakes() {
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .or([.tag("b"), .tag("c")])]))
                == .plan(.init(tagIDs: ["b"], star: false)))
        #expect(outcome(.and([.or([.star, .tag("a")]), .or([.tag("a"), .tag("b")])]))
                == .plan(.init(tagIDs: ["a"], star: false)), "no star the rule does not need")
        #expect(outcome(.and([.or([.tag("a"), .tag("b/x")]), .or([.tag("b"), .tag("c")])]), parent: ["b/x": "b"])
                == .plan(.init(tagIDs: ["b/x"], star: false)), "the subtree form")
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .or([.tag("c"), .tag("d")])]))
                == .plan(.init(tagIDs: ["a", "c"], star: false)), "nothing shared: each its first, rule order")
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .or([.tag("b"), .tag("c")]), .not(.tag("b"))]))
                == .plan(.init(tagIDs: ["a", "c"], star: false)), "the NOT outranks the preference")
    }

    /// Ladder round 3 (R3-F1): the preference asks BOTH directions of the
    /// subtree. A child meets its parent's term but a parent never meets its
    /// child's, so when the LATER group holds a child of this group's option,
    /// no option of this group meets it — and the later group's child, taken
    /// here, meets both: `(#a OR #b) AND (#b/x OR #c)` plans `[b/x]`, never
    /// `[a, b/x]` (an any-of lane over child tags of the gathering's options:
    /// the gathering's first option rode beside the lane's pick). Three-group
    /// chains (parent · child · grandchild, in every order but the one already
    /// minimal) plan the grandchild alone, which meets all three.
    @Test func aGroupsPickTakesALaterGroupsChildThatMeetsItToo() {
        let tree = ["b/x": "b", "b/x/y": "b/x"]
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .or([.tag("b/x"), .tag("c")])]), parent: tree)
                == .plan(.init(tagIDs: ["b/x"], star: false)), "the later group's child meets this group")
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .or([.tag("b/x"), .tag("c")]),
                              .or([.tag("b/x/y"), .tag("d")])]), parent: tree)
                == .plan(.init(tagIDs: ["b/x/y"], star: false)), "parent · child · grandchild")
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .or([.tag("b/x/y"), .tag("d")]),
                              .or([.tag("b/x"), .tag("c")])]), parent: tree)
                == .plan(.init(tagIDs: ["b/x/y"], star: false)), "parent · grandchild · child")
        #expect(outcome(.and([.or([.tag("b/x"), .tag("c")]), .or([.tag("a"), .tag("b")]),
                              .or([.tag("b/x/y"), .tag("d")])]), parent: tree)
                == .plan(.init(tagIDs: ["b/x/y"], star: false)), "child · parent · grandchild")
        #expect(outcome(.and([.or([.tag("b/x/y"), .tag("d")]), .or([.tag("b/x"), .tag("c")]),
                              .or([.tag("a"), .tag("b")])]), parent: tree)
                == .plan(.init(tagIDs: ["b/x/y"], star: false)), "grandchild first: minimal already (a guard)")
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .or([.tag("b/x"), .tag("c")]), .not(.tag("b/x"))]),
                        parent: tree)
                == .plan(.init(tagIDs: ["a", "c"], star: false)), "the NOT outranks it (a guard)")
    }

    /// Ladder round 3 (R3-F2) — THE BELT. The walk's reading-ahead decisions
    /// (the musts, the scored pick) are greedy: a smaller earlier pick can
    /// leave a later group, coupled to it by a NOT, with no keeper. Where the
    /// walk with them GREYS a door the walk without them opens, or STARS
    /// where it lands unstarred, the walk without them is the answer (where
    /// they star, since ladder round 4 the walk with them and the star
    /// refused first — R4-F1) — so the decisions never trade a door for a
    /// grey or a tag for a star the walk without them avoids (VX-596: "a
    /// client spends one only where nothing else gets the note in"; her door
    /// likewise spends no star the walk without them did not). The traced
    /// shapes:
    @Test func theBeltKeepsTheWalkWithoutTheDecisionsWhereTheyGreyOrStar() {
        let tree = ["b/x": "b"]
        // The star: the pick takes #b/x (it meets (#d OR #b) through the
        // subtree), the last group's #d then breaks NOT (#d AND #b), so the
        // walk took the star — on the wire too (its tags-first walk greyed,
        // and the re-walk starred). #a then #d gets the note in.
        let starShape: RuleTerm = .and([
            .not(.and([.tag("d"), .tag("b")])), .or([.tag("a"), .tag("b/x")]),
            .or([.tag("d"), .tag("b")]), .or([.tag("d"), .star]),
        ])
        #expect(outcome(starShape, parent: tree) == .plan(.init(tagIDs: ["a", "d"], star: false)), "her door")
        #expect(wireOutcome(starShape, parent: tree) == .plan(.init(tagIDs: ["a", "d"], star: false)), "the wire")
        #expect(outcome(starShape, parent: tree, starrable: false) == .plan(.init(tagIDs: ["a", "d"], star: false)),
                "the tags-first walk plans, so it never needs the star")
        // The false grey: the must #d meets the first group, so (#b/x OR #c)
        // took #b/x and the last group's #a then broke NOT (#a AND #b) — "Its
        // rule can't match a new note.", where #c · #d · #a lands.
        let greyShape: RuleTerm = .and([
            .or([.tag("c"), .tag("d"), .tag("a")]), .tag("d"), .or([.tag("b/x"), .tag("c")]),
            .not(.and([.tag("a"), .tag("b")])), .or([.tag("a"), .tag("a")]),
        ])
        #expect(outcome(greyShape, parent: tree) == .plan(.init(tagIDs: ["c", "d", "a"], star: false)), "her door")
        #expect(wireOutcome(greyShape, parent: tree) == .plan(.init(tagIDs: ["c", "d", "a"], star: false)), "the wire")
        // The growth (closed by the scored pick, R3-F1 — the belt never sees
        // a plan's size): the round-2 pick planned #a, #b and #b/x where #b/x
        // meets both (#c OR #b) and (#b/x OR #c).
        let growShape: RuleTerm = .and([
            .or([.tag("d"), .tag("a"), .tag("a")]), .or([.tag("b/x"), .tag("a"), .tag("b")]), .not(.tag("c")),
            .or([.tag("c"), .tag("b")]), .or([.tag("b/x"), .tag("c")]),
        ])
        #expect(outcome(growShape, parent: tree) == .plan(.init(tagIDs: ["a", "b/x"], star: false)), "two tags")
        // Her door's shared star: two groups that share only the star — the
        // pick takes it; the walk without the decisions wears #a and #b. (Not
        // "no star the tags did not need" in general — R4-F4, measured:
        // (#b OR #a) AND (#b/x/y OR #d OR ★) AND (#d OR #b OR #c) AND
        // (★ OR #a OR #d) plans [b/x/y] ★ on her door where [b, d] gets the
        // note in unstarred; the walk without the decisions stars there too,
        // so the belt keeps the star.)
        #expect(outcome(.and([.or([.tag("a"), .star]), .or([.tag("b"), .star])]))
                == .plan(.init(tagIDs: ["a", "b"], star: false)),
                "her door spends no star the walk without the decisions did not spend")
        // Guards: where the walk without the decisions stars too, or greys
        // too, the walk with them stands.
        #expect(outcome(.and([.or([.star, .tag("a")]), .or([.star, .tag("b")])]))
                == .plan(.init(tagIDs: [], star: true)), "both star: the smaller plan")
        #expect(outcome(.and([.or([.star, .tag("a")]), .or([.tag("a"), .tag("b")])]))
                == .plan(.init(tagIDs: ["a"], star: false)), "no star the rule does not need (round 2's line)")
        #expect(outcome(.and([.tag("a"), .not(.tag("a"))])) == .blocked(.unreachableTerm), "both grey")
    }

    /// Ladder round 4 (R4-F1) — the belt's STAR arm. Where the walk with the
    /// decisions stars and the walk without them plans unstarred, the answer
    /// is the walk with the decisions and the star refused (the wire's own
    /// tags-first plan) wherever it plans — never the walk without them,
    /// whose any-of group takes its first keeper blind to what a later group
    /// needs: `(#a OR ★ OR #d) AND (#d OR ★)` births #d alone, which meets
    /// both groups (the walk without them planned [a, d]).
    @Test func theBeltsStarArmAnswersWithTheTagsOnlyWalkWithTheDecisions() {
        let shape: RuleTerm = .and([.or([.tag("a"), .star, .tag("d")]), .or([.tag("d"), .star])])
        #expect(outcome(shape) == .plan(.init(tagIDs: ["d"], star: false)), "her door")
        #expect(wireOutcome(shape) == .plan(.init(tagIDs: ["d"], star: false)), "the wire (a guard)")
    }

    @Test func nestedConjunctionsFlatten() {
        #expect(outcome(.and([.tag("a"), .and([.star, .tag("c")])]))
                == .plan(.init(tagIDs: ["a", "c"], star: true)))
    }

    /// What remains of her ruling's unsatisfiable class: legacy date/profile
    /// terms, no rule / malformed rule, dead tags — plus the shapes a mint
    /// cannot aim at (an empty any-of group, one with a nested group or a
    /// legacy term). (A JUSTIFIED EDIT at VX-250 (3): the two NOT shapes this
    /// slot pinned as blocking — `#a AND NOT #b`, `#a OR NOT ★` — a fresh note
    /// meets, so they now PLAN; `aNotTermAFreshNoteMeetsNowPlans` pins them.)
    @Test func theUnsatisfiableClassBlocks() {
        #expect(outcome(nil) == .blocked(.noRule))
        #expect(GatheringMint.outcome(
            archived: false, finished: false, rule: .malformed, tagIsLive: { _ in true })
                == .blocked(.malformedRule))
        #expect(outcome(.legacyEntryDateFrom("2026-01-01")) == .blocked(.datedRule))
        #expect(outcome(.legacyEntryDateTo("2026-01-01")) == .blocked(.datedRule))
        #expect(outcome(.legacyProfile("journal")) == .blocked(.kindRule))
        #expect(outcome(.tag("a"), dead: ["a"]) == .blocked(.deadTag(path: "path-of-a")))
        #expect(outcome(.or([.tag("a"), .tag("b")]), dead: ["a", "b"])
                == .blocked(.deadTag(path: "path-of-a")))
        #expect(outcome(.or([])) == .blocked(.unreachableTerm))
        #expect(outcome(.or([.tag("a"), .and([.tag("b"), .tag("c")])])) == .blocked(.unreachableTerm),
                "a nested group inside an any-of is still not a mint's to aim at")
        #expect(outcome(.or([.legacyProfile("journal"), .not(.tag("b"))])) == .blocked(.unreachableTerm))
    }

    // MARK: - VX-250 (3): NOT terms (her "ALLOW NOT terms", QUESTIONS #217)

    /// RED ON OLD: every one of these blocked as `unreachableTerm`. A fresh
    /// note wears only what the plan gives it, so it meets a NOT over
    /// anything the plan doesn't apply.
    @Test func aNotTermAFreshNoteMeetsNowPlans() {
        #expect(outcome(.not(.tag("b"))) == .plan(.init(tagIDs: [], star: false)),
                "a NOT-only rule plans nothing — the new note matches as it is")
        #expect(outcome(.and([.tag("a"), .not(.tag("b"))])) == .plan(.init(tagIDs: ["a"], star: false)))
        #expect(outcome(.and([.star, .not(.tag("b"))])) == .plan(.init(tagIDs: [], star: true)))
        #expect(outcome(.not(.star)) == .plan(.init(tagIDs: [], star: false)))
        #expect(outcome(.and([.tag("a"), .not(.tag("b"))]), dead: ["b"])
                == .plan(.init(tagIDs: ["a"], star: false)),
                "a NOT over a dead tag holds for every note (a dead term matches nothing)")
        #expect(outcome(.and([.tag("a"), .not(.or([.tag("b"), .tag("c")]))]))
                == .plan(.init(tagIDs: ["a"], star: false)), "a NOT over a group")
        #expect(outcome(.and([.tag("a"), .not(.tag("a/b"))]), parent: ["a/b": "a"])
                == .plan(.init(tagIDs: ["a"], star: false)),
                "wearing the parent never matches a child's term, so NOT child holds")
    }

    /// An any-of group with a NOT option: met as planned when the note
    /// already satisfies the NOT; otherwise it takes its first positive option.
    @Test func anAnyOfGroupWithANotOptionIsMetOrTakesAPositiveOption() {
        #expect(outcome(.or([.tag("a"), .not(.star)])) == .plan(.init(tagIDs: [], star: false)),
                "the note isn't starred, so NOT ★ already meets the group")
        #expect(outcome(.and([.tag("b"), .or([.not(.tag("b")), .tag("a")])]))
                == .plan(.init(tagIDs: ["b", "a"], star: false)),
                "b is planned, so NOT b fails; the group takes #a")
        #expect(outcome(.and([.star, .or([.not(.star)])])) == .blocked(.unreachableTerm),
                "no positive option left to take")
    }

    /// An any-of pick is a choice, never a must: the planner takes the first
    /// option that keeps the rule's NOTs holding, so a door a new note CAN
    /// open never greys over the order of the options.
    @Test func anAnyOfPickAvoidsAnOptionANotForbids() {
        #expect(outcome(.and([.or([.tag("a"), .tag("c")]), .not(.tag("a"))]))
                == .plan(.init(tagIDs: ["c"], star: false)))
        #expect(outcome(.and([.not(.star), .or([.star, .tag("c")])]))
                == .plan(.init(tagIDs: ["c"], star: false)),
                "the NOT may come first in the rule")
        #expect(outcome(.and([.or([.tag("a/b"), .tag("c")]), .not(.tag("a"))]), parent: ["a/b": "a"])
                == .plan(.init(tagIDs: ["c"], star: false)), "the subtree form")
    }

    /// A NOT contradicting what the plan MUST apply still greys — her
    /// `#a AND NOT #a`, and the subtree form (a planned child inside the
    /// NOT's tag), and the star's twin.
    @Test func aNotContradictingWhatThePlanAppliesStillBlocks() {
        #expect(outcome(.and([.tag("a"), .not(.tag("a"))])) == .blocked(.unreachableTerm))
        #expect(outcome(.and([.tag("a/b"), .not(.tag("a"))]), parent: ["a/b": "a"])
                == .blocked(.unreachableTerm),
                "a note wearing #a/b matches #a's subtree, so NOT #a fails")
        #expect(outcome(.and([.star, .not(.star)])) == .blocked(.unreachableTerm))
        #expect(outcome(.and([.or([.tag("a"), .tag("b")]), .not(.tag("a")), .not(.tag("b"))]))
                == .blocked(.unreachableTerm),
                "every option the group could take contradicts a NOT")
        #expect(outcome(.not(.legacyProfile("journal"))) == .blocked(.unreachableTerm),
                "a legacy comparison is UNKNOWN for a fresh note, as in SQL — never a match")
    }

    @Test func theGatheringsOwnStateBlocksFirst() {
        #expect(outcome(.tag("a"), archived: true) == .blocked(.archived))
        #expect(outcome(nil, archived: true) == .blocked(.archived))
        #expect(outcome(.tag("a"), finished: true) == .blocked(.finished))
    }

    /// VX-250 (2) — her SHORTER hovers (QUESTIONS #217), byte for byte, and
    /// her fallback for a dead tag no row remembers. (A JUSTIFIED EDIT: this
    /// slot pinned the long lowercase fragments that followed "This gathering
    /// can't take a new note: " — her answer retired both.)
    @Test func herShorterHoversLandVerbatim() {
        #expect(GatheringMint.Blocker.archived.reason
                == "Archived \u{2014} unarchive it to add notes.")
        #expect(GatheringMint.Blocker.deadTag(path: "essays").reason
                == "Its rule needs #essays, which no longer exists.")
        #expect(GatheringMint.Blocker.unreachableTerm.reason == "Its rule can't match a new note.")
        #expect(GatheringMint.Blocker.deadTag(path: nil).reason
                == "Its rule needs a tag that no longer exists.")
        #expect(GatheringMint.unmatchedReason == GatheringMint.Blocker.unreachableTerm.reason,
                "the belt says what the greyed door would have")
    }

    /// The rest, drafted into her register: one terse sentence each —
    /// capitalized, closed with a period, no shouting (no all-caps word).
    @Test func everyReasonIsATerseSentenceInHerRegister() {
        let all: [GatheringMint.Blocker] = [
            .archived, .finished, .noRule, .malformedRule, .deadTag(path: "x/y"),
            .deadTag(path: nil), .datedRule, .kindRule, .unreachableTerm,
        ]
        for blocker in all {
            let reason = blocker.reason
            #expect(reason.first?.isUppercase == true, "\(blocker): \(reason)")
            #expect(reason.hasSuffix("."), "\(blocker): \(reason)")
            #expect(reason.count <= 64, "terse: \(blocker): \(reason)")
            let shouted = reason.split(whereSeparator: { !$0.isLetter })
                .filter { $0.count > 1 && $0.allSatisfy(\.isUppercase) }
            #expect(shouted.isEmpty, "\(blocker): \(reason)")
        }
        #expect(Set(all.map(\.reason)).count == all.count, "each says its own thing")
    }
}

@Suite("Gathering mint — newPostInGathering (VX-217)")
struct GatheringMintOperationTests {
    private func gathering(
        _ ops: Operations, _ term: RuleTerm, wingID: String = ""
    ) throws -> Reading {
        try ops.createReading(
            name: "the gathering", kind: .gathering,
            querySpec: try RuleGrammar.encode(term), wingId: wingID)
    }

    private func shown(_ db: AppDatabase, _ readingID: String) throws -> [String] {
        try db.read { try Queries.assembleReading($0, readingID: readingID).map(\.postID) }
    }

    private func liveNotes(_ db: AppDatabase) throws -> Int {
        try db.fetchInt(
            "SELECT COUNT(*) FROM container WHERE kind = 'post' AND deleted_at IS NULL") ?? -1
    }

    @Test func aTagRuleMintsATaggedNoteTheGatheringShows() throws {
        try withOperations { ops, db in
            let poems = try ops.createTag(name: "poems")
            let reading = try gathering(ops, .tag(poems.id))

            let result = try ops.newPostInGathering(reading.id)
            #expect(result.appliedTagPaths == ["poems"])
            #expect(result.starred == false)
            #expect(result.post.title == nil)
            #expect(try shown(db, reading.id) == [result.post.id],
                    "the gathering shows the new note — its rule matches")
            #expect(try db.fetchInt(
                "SELECT COUNT(*) FROM post_tag WHERE post_id = ? AND tag_id = ? AND deleted_at IS NULL",
                [result.post.id, poems.id]) == 1)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM reading_post") == 0,
                    "a gathering holds nothing — no membership row is minted")
            let starred = try db.read { try Queries.starredNoteIDs($0) }
            #expect(!starred.contains(result.post.id), "a tag rule stars nothing")
        }
    }

    /// R-VX214-4 — the star arm: a star rule's new note is born starred.
    @Test func aStarRuleMintsAStarredNote() throws {
        try withOperations { ops, db in
            let reading = try gathering(ops, .star)

            let result = try ops.newPostInGathering(reading.id)
            #expect(result.starred)
            #expect(result.appliedTagPaths.isEmpty)
            let starred = try db.read { try Queries.starredNoteIDs($0) }
            #expect(starred.contains(result.post.id))
            #expect(try shown(db, reading.id) == [result.post.id])
        }
    }

    @Test func aTagAndStarRuleDoesBoth() throws {
        try withOperations { ops, db in
            let drafts = try ops.createTag(name: "drafts")
            let reading = try gathering(ops, .and([.tag(drafts.id), .star]))

            let result = try ops.newPostInGathering(reading.id)
            #expect(result.appliedTagPaths == ["drafts"])
            #expect(result.starred)
            #expect(try shown(db, reading.id) == [result.post.id])
        }
    }

    /// Ladder round 3 (R3-F2) — the belt, through the store: the star shape
    /// (`NOT (#d AND #b) AND (#a OR #b/x) AND (#d OR #b) AND (#d OR ★)`)
    /// mints #a and #d, unstarred, on her door and the wire alike — never a
    /// star where tags get the note in (VX-596).
    @Test func theStarShapeMintsByTagsOnBothDoors() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a"), b = try ops.createTag(name: "b")
            let bx = try ops.createTag(parent: b.id, name: "x"), d = try ops.createTag(name: "d")
            let reading = try gathering(ops, .and([
                .not(.and([.tag(d.id), .tag(b.id)])), .or([.tag(a.id), .tag(bx.id)]),
                .or([.tag(d.id), .tag(b.id)]), .or([.tag(d.id), .star]),
            ]))
            let tags = GatheringMint.Outcome.plan(.init(tagIDs: [a.id, d.id], star: false))
            let app = try db.read { try Queries.gatheringMintOutcome($0, reading: reading) }
            #expect(app == tags, "her door: \(app)")
            let wire = try db.read { try Queries.gatheringWireMintOutcome($0, reading: reading) }
            #expect(wire == tags, "the wire: \(wire)")
            let result = try ops.newPostInGathering(reading.id)
            #expect(result.appliedTagPaths == ["a", "d"] && !result.starred)
            #expect(try shown(db, reading.id) == [result.post.id])
        }
    }

    /// The born-starred mints' precedent (P-13id-U2-1 — PROVISIONAL here):
    /// a mint never fails on a star. JUSTIFIED EDIT (VX-643): the cap it was
    /// exempt from is retired, so the pin keeps the mint starring past fifteen
    /// stars (the old cap's number, as a literal) rather than naming the gone
    /// `Operations.starLimit`.
    @Test func theStarIsCapExemptAtMint() throws {
        try withOperations { ops, db in
            for i in 0..<15 {
                let note = try ops.createPost(title: "starred \(i)")
                try ops.setStarred(.post(note.id), starred: true)
            }
            let reading = try gathering(ops, .star)
            let result = try ops.newPostInGathering(reading.id)
            #expect(result.starred)
            #expect(try shown(db, reading.id).contains(result.post.id))
        }
    }

    @Test func theNoteIsBornInTheGatheringsWing() throws {
        try withOperations { ops, db in
            let wing = try ops.createWing(name: "elsewhere")
            let tag = try ops.createTag(name: "letters", wingID: wing.id)
            let reading = try gathering(ops, .tag(tag.id), wingID: wing.id)

            let result = try ops.newPostInGathering(reading.id)
            #expect(result.post.wingId == wing.id)
            #expect(try shown(db, reading.id) == [result.post.id])
        }
    }

    /// The applying act is heard: a living book whose rule hears the tag
    /// seats the new note, exactly as R98's tagging would.
    @Test func theTaggingIsAnApplyingActEveryLivingBookHears() throws {
        try withOperations { ops, db in
            let poems = try ops.createTag(name: "poems")
            let living = try ops.createReading(
                name: "the living book", kind: .book,
                querySpec: try RuleGrammar.encode(.tag(poems.id)))
            let reading = try gathering(ops, .tag(poems.id))

            let result = try ops.newPostInGathering(reading.id)
            let members = try db.read {
                try Queries.assembleReading($0, readingID: living.id).map(\.postID)
            }
            #expect(members == [result.post.id])
        }
    }

    // MARK: - Refusals leave nothing behind

    private func expectRefusal(
        _ ops: Operations, _ db: AppDatabase, _ readingID: String,
        reasonContains needle: String
    ) throws {
        let notes = try liveNotes(db)
        let tags = try db.fetchInt("SELECT COUNT(*) FROM post_tag") ?? -1
        let stars = try db.read { try Queries.starredNoteIDs($0) }
        #expect {
            try ops.newPostInGathering(readingID)
        } throws: { error in
            guard case .smartFilterUnsatisfiable(_, let reason) = error as? OperationError
            else { return false }
            return reason.contains(needle)
        }
        #expect(try liveNotes(db) == notes, "a refusal mints no stray note")
        #expect(try db.fetchInt("SELECT COUNT(*) FROM post_tag") == tags)
        #expect(try db.read { try Queries.starredNoteIDs($0) } == stars)
    }

    /// VX-250 (3) — RED ON OLD (this slot pinned the refusal; a JUSTIFIED
    /// EDIT by her "ALLOW NOT terms"): a NOT rule's new note lands, and the
    /// gathering's own assembly shows it — the belt agrees with the planner.
    @Test func aNotRuleMintsANoteTheGatheringShows() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a")
            let b = try ops.createTag(name: "b")
            let reading = try gathering(ops, .and([.tag(a.id), .not(.tag(b.id))]))
            let result = try ops.newPostInGathering(reading.id)
            #expect(result.appliedTagPaths == ["a"])
            #expect(!result.starred)
            #expect(try shown(db, reading.id) == [result.post.id])

            let notOnly = try gathering(ops, .not(.tag(b.id)))
            let bare = try ops.newPostInGathering(notOnly.id)
            #expect(bare.appliedTagPaths.isEmpty && !bare.starred,
                    "a NOT-only rule's note wears nothing")
            #expect(try shown(db, notOnly.id).contains(bare.post.id))
        }
    }

    /// Her `#a AND NOT #a` still greys — and refuses at the op, leaving
    /// nothing behind.
    @Test func aContradictoryNotRefusesBeforeTheMint() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a")
            let reading = try gathering(ops, .and([.tag(a.id), .not(.tag(a.id))]))
            let read = try db.read { try Queries.gatheringMintOutcome($0, reading: reading) }
            #expect(read == .blocked(.unreachableTerm), "the door greys")
            try expectRefusal(
                ops, db, reading.id,
                reasonContains: GatheringMint.Blocker.unreachableTerm.reason)
        }
    }

    /// The store's tag tree reaches the planner: a planned child inside the
    /// NOT's subtree greys (not just the belt's refusal), and an any-of
    /// group steers around it when another option can open the door.
    @Test func theSubtreeReachesThePlannerFromTheStore() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a")
            let child = try ops.createTag(parent: a.id, name: "b")
            let c = try ops.createTag(name: "c")
            let blocked = try gathering(ops, .and([.tag(child.id), .not(.tag(a.id))]))
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: blocked) }
                    == .blocked(.unreachableTerm))

            let steered = try gathering(
                ops, .and([.or([.tag(child.id), .tag(c.id)]), .not(.tag(a.id))]))
            #expect(try db.read { try Queries.gatheringMintOutcome($0, reading: steered) }
                    == .plan(.init(tagIDs: [c.id], star: false)))
            let result = try ops.newPostInGathering(steered.id)
            #expect(result.appliedTagPaths == ["c"])
            #expect(try shown(db, steered.id) == [result.post.id])
        }
    }

    @Test func anArchivedGatheringRefuses() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a")
            let reading = try gathering(ops, .and([.tag(a.id), .star]))
            try ops.archiveReading(reading.id)
            // (JUSTIFIED EDIT at VX-250 (2): her sentence, "Archived — …".)
            try expectRefusal(
                ops, db, reading.id, reasonContains: GatheringMint.Blocker.archived.reason)
        }
    }

    @Test func aDeadTagRefusesByName() throws {
        try withOperations { ops, db in
            let ghost = try ops.createTag(name: "ghost")
            let reading = try gathering(ops, .and([.star, .tag(ghost.id)]))
            try ops.deleteTag(ghost.id, removing: .empty)
            try expectRefusal(ops, db, reading.id, reasonContains: "#ghost")
        }
    }

    @Test func aLegacyDateRuleRefuses() throws {
        try withOperations { ops, db in
            let reading = try gathering(ops, .legacyEntryDateFrom("2026-01-01"))
            try expectRefusal(ops, db, reading.id, reasonContains: "entry date")
        }
    }

    @Test func aBookIsTheWrongKind() throws {
        try withOperations { ops, _ in
            let book = try ops.createReading(name: "a book", kind: .book)
            #expect {
                try ops.newPostInGathering(book.id)
            } throws: { error in
                guard case .wrongReadingKind(_, let expected) = error as? OperationError
                else { return false }
                return expected == .gathering
            }
        }
    }

    /// The ONE authority: what the door reads is what the op does.
    @Test func theDoorsReadIsTheOpsPlan() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a")
            let reading = try gathering(ops, .and([.tag(a.id), .star]))
            let read = try db.read { try Queries.gatheringMintOutcome($0, reading: reading) }
            #expect(read == .plan(.init(tagIDs: [a.id], star: true)))
            let result = try ops.newPostInGathering(reading.id)
            #expect(result.appliedTagPaths == ["a"] && result.starred)
        }
    }
}
