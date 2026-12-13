import Foundation
import GRDB

// VX-217 — the ONE read behind a gathering's "+ new note" door. The book
// view calls it to decide whether the door can act (and what its hover
// says); `Operations.newPostInGathering` calls it inside its own write
// transaction to decide what to write. One authority (the architect's rider
// 2): the planner is `GatheringMint.outcome`, fed here from the store.
//
// VX-249 — R98's collect-EXISTING door (`collectPostIntoSmartReading`) plans
// through the same planner (`gatheringCollectOutcome`), fed the note as it
// stands, so the mint and the collect can never disagree about what a rule
// needs a note to wear.
extension Queries {
    /// What minting a note inside this gathering would take, or why it can't.
    /// `reading` must be a live GATHERING (the caller's guard — a book's
    /// door is `newPostInReading`'s, never this).
    ///
    /// `starrable` (VX-549): `false` for a walk that may not star the note
    /// (`GatheringMint.outcome`'s own parameter; her doors keep the default).
    ///
    /// `lane` (VX-1037 — L-7, a lane's own "+"): the note is born wearing what
    /// the gathering's rule needs AND what the lane's rule needs — the ONE
    /// planner over `RuleGrammar.conjoin(gathering rule, lane rule)` — and must
    /// FILE in that lane. **First lane wins (R-1036-6) as the grammar says it**
    /// (ladder round 1, O-F1): landing in lane k is matching it and NO earlier
    /// lane, so where that plan would file under an earlier lane, the planner
    /// is asked again over the same composition with each earlier lane's rule
    /// as a NOT — its own NOT preference (an any-of group takes the option that
    /// keeps every top-level NOT holding, VX-250 (3)) then steers the pick off
    /// the earlier lanes (an any-of LANE after another: "gym" = `#tue OR #thu`
    /// after monday). The quick path itself (L-8: a gathering of ANY of its
    /// lanes' tags, one lane per tag) needs no steering since ladder round 2
    /// (R2-F1): the planner reads the gathering's any-of group as met by the
    /// lane's own tag, wherever it stands (`GatheringMint.outcome` — the walk's
    /// order is never the note's), so each lane plans its tag ALONE in any lane
    /// order, where the gathering's first option rode beside it (a stray tag
    /// intake heard). A plan that files in the lane at the first ask is
    /// returned. Where neither ask files there, the LAST RESORT asks the first
    /// composition again telling the planner which plans this door can use
    /// (`accepts`: files in this lane), so its belt asks the walk without the
    /// decisions where the smaller plan files under an earlier lane — an
    /// earlier NOT lane catching the plan a must made smaller, whose NOT,
    /// doubled in the steered ask, is a need no walk takes a tag for
    /// (VX-1138). Only where that too fails does the door grey
    /// `filesUnderLane`, named after the first plan's lane; an index the
    /// gathering does not carry greys `noSuchLane`. nil = the gathering's rule
    /// alone.
    public static func gatheringMintOutcome(
        _ db: Database, reading: Reading, lane: Int? = nil, starrable: Bool = true
    ) throws -> GatheringMint.Outcome {
        // The rule and the lanes read through folds (design §7): the plan
        // names a retired copy's survivor, the tag the note is born wearing.
        let rule = try storedRule(db, reading.querySpec)
        guard let lane else { return try mintOutcome(db, reading: reading, rule: rule, starrable: starrable) }
        let lanes = reading.kind == .gathering ? try storedLanes(db, reading.lanes) : []
        guard lanes.indices.contains(lane) else { return .blocked(.noSuchLane) }
        guard case .rule(let term) = rule else {
            return try mintOutcome(db, reading: reading, rule: rule, starrable: starrable)
        }
        let composed = RuleGrammar.conjoin(term, lanes[lane].rule)
        let outcome = try mintOutcome(db, reading: reading, rule: .rule(composed), starrable: starrable)
        guard case .plan(let plan) = outcome else { return outcome }
        let files = try filedLane(db, lanes, plan)
        if files == lane { return outcome }
        if lane > 0 {
            let firstLaneWins = lanes[..<lane].reduce(composed) { RuleGrammar.conjoin($0, .not($1.rule)) }
            if case .plan(let steered) = try mintOutcome(
                db, reading: reading, rule: .rule(firstLaneWins), starrable: starrable),
               try filedLane(db, lanes, steered) == lane {
                return .plan(steered)
            }
        }
        // The last resort: every tag a plan of `composed` can wear is one it
        // names, so these rows file any of them.
        let ruleTags = try laneRuleTags(db, lanes, RuleGrammar.tagIDs(of: composed))
        if case .plan(let usable) = try mintOutcome(
            db, reading: reading, rule: .rule(composed), starrable: starrable,
            accepts: { filedLane(lanes, $0, ruleTags) == lane }),
           filedLane(lanes, usable, ruleTags) == lane {
            return .plan(usable)
        }
        let names = try gatheringLaneNames(db, lanes)
        return .blocked(.filesUnderLane(name: files.map { names[$0] } ?? names[lane]))
    }

    /// The ONE planner over a rule, fed this store's facts in the gathering's
    /// wing (`gatheringMintOutcome`'s ask, once or more). `accepts` is the
    /// planner's own (`GatheringMint.outcome`).
    private static func mintOutcome(
        _ db: Database, reading: Reading, rule: RuleGrammar.ReadResult, starrable: Bool,
        accepts: (GatheringMint.Plan) -> Bool = { _ in true }
    ) throws -> GatheringMint.Outcome {
        var facts = RuleTagFacts()
        if case .rule(let term) = rule {
            facts = try RuleTagFacts(db, term: term, wingID: reading.wingId)
        }
        return GatheringMint.outcome(
            archived: reading.archivedAt != nil, finished: reading.locked, rule: rule,
            tagIsLive: facts.isLive, deadTagPath: facts.deadPath, tagCovers: facts.covers,
            starrable: starrable, accepts: accepts)
    }

    /// Where the note a plan makes would file (the pure evaluator — the
    /// assembly's predicate, for a note that does not exist yet); nil = unfiled.
    private static func filedLane(
        _ db: Database, _ lanes: [GatheringLanes.Lane], _ plan: GatheringMint.Plan
    ) throws -> Int? {
        filedLane(lanes, plan, try laneRuleTags(db, lanes, Set(plan.tagIDs)))
    }

    /// `filedLane` over rows already read — they must hold every tag the
    /// plan wears and every lane's rule names.
    private static func filedLane(
        _ lanes: [GatheringLanes.Lane], _ plan: GatheringMint.Plan, _ ruleTags: [String: Tag]
    ) -> Int? {
        let fresh = GatheringLanes.NoteFacts(
            worn: plan.tagIDs.compactMap { ruleTags[$0] }, ruleTags: ruleTags, starred: plan.star)
        return GatheringLanes.assignment(lanes, note: fresh).lane
    }

    /// The rows of `ids` and of every tag the lanes' rules name, by id.
    private static func laneRuleTags(
        _ db: Database, _ lanes: [GatheringLanes.Lane], _ ids: Set<String>
    ) throws -> [String: Tag] {
        let all = lanes.reduce(into: ids) { $0.formUnion(RuleGrammar.tagIDs(of: $1.rule)) }
        var ruleTags: [String: Tag] = [:]
        for tag in try Tag.fetchAll(db, keys: Array(all)) { ruleTags[tag.id] = tag }
        return ruleTags
    }

    /// **The MCP door's write new into a gathering** (VX-596, RB-1 PROVISIONAL —
    /// `GatheringMint.starringOnlyWhereNeeded` over THIS store's facts): tags
    /// first, exactly as VX-549 built it, and the star only where the rule
    /// needs one — where it does, her door's own plan (`newPostInGathering`'s).
    /// Read inside the act's own transaction (`Operations.mintNoteEntry`).
    /// `lane` (VX-1037): a lane's mint, as `gatheringMintOutcome(lane:)`. No
    /// wire tool passes it today — `create_note` into a gathering mints by the
    /// gathering's rule alone (a lane's "+" on the wire is not built); the
    /// parameter is the shared road a wire lane mint would take, never a fork,
    /// and its pins keep it honest (ladder round 1, O-F10). nil is
    /// byte-identical to before.
    public static func gatheringWireMintOutcome(
        _ db: Database, reading: Reading, lane: Int? = nil
    ) throws -> GatheringMint.Outcome {
        try GatheringMint.starringOnlyWhereNeeded { starrable in
            try gatheringMintOutcome(db, reading: reading, lane: lane, starrable: starrable)
        }
    }

    /// **VX-249 — what collecting THIS existing note into the gathering
    /// would take** (R98's apply-and-report door), or why it can't: the
    /// mint's planner, started from what the note already wears — the rule's
    /// tag terms it already meets (`ruleSQL`'s own tag test, read for this
    /// note), its star (`starredNoteIDs`, the caller's `StarContext`), and
    /// its profile and entry date against any legacy term (three-valued, as
    /// SQL is).
    ///
    /// The gathering's own state is the CALLER's: R98 refuses a legacy
    /// finished gathering itself and deliberately collects into an ARCHIVED
    /// one (13i-e — explicit adds stay open; VX-241's honest receipt), so
    /// neither blocks here.
    static func gatheringCollectOutcome(
        _ db: Database, reading: Reading, term: RuleTerm, post: Container,
        starredNoteIDs: [String]
    ) throws -> GatheringMint.Outcome {
        let facts = try RuleTagFacts(db, term: term, wingID: reading.wingId)
        var wears: [String: Bool] = [:]
        for id in RuleGrammar.tagIDs(of: term) {
            wears[id] = try postMatchesRule(
                db, postID: post.id, term: .tag(id), wingID: reading.wingId, starredNoteIDs: [])
        }
        return GatheringMint.outcome(
            archived: false, finished: false, rule: .rule(term),
            tagIsLive: facts.isLive, deadTagPath: facts.deadPath, tagCovers: facts.covers,
            noteWears: { wears[$0] ?? false },
            noteStarred: starredNoteIDs.contains(post.id),
            noteMeetsLegacy: { legacy in
                switch legacy {
                case .legacyProfile(let profile): post.profile.map { $0.rawValue == profile }
                case .legacyEntryDateFrom(let day): post.entryDate.map { $0 >= day }
                case .legacyEntryDateTo(let day): post.entryDate.map { $0 <= day }
                default: nil
                }
            })
    }

    /// The assembly's own predicate (`ruleMatchSQL` — ONE implementation,
    /// the Stage B rule), probed for a single post: live, unarchived, a
    /// note, in the wing, matching the term. `Operations.matchesRule` is
    /// this; `gatheringCollectOutcome` reads a note's tag terms through it.
    static func postMatchesRule(
        _ db: Database, postID: String, term: RuleTerm?, wingID: String,
        starredNoteIDs: [String]
    ) throws -> Bool {
        let match = ruleMatchSQL(term, wingID: wingID, starredNoteIDs: starredNoteIDs)
        let conditions = [
            "c.id = ?", "c.deleted_at IS NULL", "c.archived_at IS NULL", "c.kind = 'post'",
        ] + match.conditions
        var arguments: [(any DatabaseValueConvertible)?] = [postID]
        arguments += match.arguments
        return try Bool.fetchOne(
            db,
            sql: "SELECT EXISTS (SELECT 1 FROM container c WHERE "
                + conditions.joined(separator: " AND ") + ")",
            arguments: StatementArguments(arguments)) ?? false
    }

    /// The store facts the planner needs about the tags a rule names, read
    /// in THE GATHERING'S WING: a note is born in that wing (or collected into
    /// it), and a tag of another wing never satisfies this rule's terms for
    /// it. Both wings compare as surfaces READ them (ladder round 1, Fa-F1 —
    /// the dangling-wing rule, `Queries.effectiveWingID`, on BOTH sides, as
    /// `applyTag` and VX-364's outflow write compare): a gathering whose wing
    /// row is gone reads as Home's, so its Home tags are live for it, and tags
    /// stored under the same gone id read as Home's too; a tag of another LIVE
    /// wing stays foreign.
    private struct RuleTagFacts {
        var live: [String: Bool] = [:]
        /// The refusal names a dead tag when any row (even a tombstone)
        /// still knows its path — R98's own rule.
        var dead: [String: String?] = [:]
        /// VX-250 (3): the LIVE tags' paths, so the planner can tell when a
        /// tag it plans sits inside a NOT term's subtree (`ruleSQL`'s
        /// subtree match — the planned tags are always tags this rule names).
        var livePaths: [String: String] = [:]

        init() {}

        init(_ db: Database, term: RuleTerm, wingID: String) throws {
            let ids = RuleGrammar.tagIDs(of: term)
            guard !ids.isEmpty else { return }
            let liveWings = Set(try wings(db).map(\.id))
            let wing = effectiveWingID(wingID, liveWingIDs: liveWings)
            for id in ids {
                let row = try Row.fetchOne(
                    db, sql: "SELECT path, wing_id, deleted_at FROM tag WHERE id = ?", arguments: [id])
                let path: String? = row?["path"]
                let isLive = row.map { row in
                    (row["deleted_at"] as String?) == nil
                        && effectiveWingID(row["wing_id"], liveWingIDs: liveWings) == wing
                } ?? false
                live[id] = isLive
                if isLive {
                    livePaths[id] = path
                } else {
                    dead[id] = path
                }
            }
        }

        func isLive(_ id: String) -> Bool { live[id] ?? false }

        func deadPath(_ id: String) -> String? { dead[id] ?? nil }

        func covers(_ ruleTag: String, _ wornTag: String) -> Bool {
            guard let root = livePaths[ruleTag], let worn = livePaths[wornTag] else {
                return false
            }
            return worn == root || worn.hasPrefix(root + "/")
        }
    }
}
