import Foundation
import GRDB

// VX-1037 — the lane move's store-fed facts. ONE authority (the mint's rider 2
// precedent): the faces ask `laneMoveOutcome` to light a drop target for the one
// note in flight (§4d: "the drop lights only where the move can work"), and
// `Operations.moveNoteToLane` asks the same read inside its own transaction.
// Move to Lane ▸'s rows are NOT greyed by it: each acts, or speaks the
// planner's reason at the press (P-1085-B4-2 — no store read in a menu body;
// ladder round 1, O-F3 aligned this sentence to the build).
extension Queries {
    /// **What moving this note to that lane would do, or why it can't** —
    /// `GatheringLanes.planMove` fed from the store. nil when the reading is
    /// not a live GATHERING or the note not a live note (the caller's door
    /// should not exist then). ∝ the note's tags, the lanes and the tags the
    /// rules name — never the corpus (P1).
    public static func laneMoveOutcome(
        _ db: Database, readingID: String, postID: String, to destination: GatheringLanes.Destination
    ) throws -> GatheringLanes.MoveOutcome? {
        guard let reading = try Reading.fetchOne(db, key: readingID), reading.deletedAt == nil,
              reading.kind == .gathering,
              let post = try Container.fetchOne(db, key: postID), post.deletedAt == nil, post.kind == .post
        else { return nil }
        return try laneMoveOutcome(db, reading: reading, post: post, to: destination)
    }

    static func laneMoveOutcome(
        _ db: Database, reading: Reading, post: Container, to destination: GatheringLanes.Destination
    ) throws -> GatheringLanes.MoveOutcome {
        if reading.archivedAt != nil { return .blocked(.archived) }
        if reading.locked { return .blocked(.finished) }
        // The rule and the lanes read through folds (design §7): a lane naming
        // a retired copy files and moves by its survivor.
        let lanes = try storedLanes(db, reading.lanes)
        guard !lanes.isEmpty else { return .blocked(.noSuchLane) }
        // In the gathering's ASSEMBLY — the one membership predicate (the rule,
        // the wing, a live unarchived note, the hide-owned exclusion) — or no
        // lane holds it at all.
        guard case .rule(let rule) = try storedRule(db, reading.querySpec),
              try noteIsInGathering(db, reading: reading, postID: post.id)
        else { return .blocked(.notInGathering) }
        // Ladder round 1, Fa-F1: the gathering's wing and each tag's as
        // surfaces READ them (a dangling pointer is Home's — the VX-364 rule,
        // `applyTag`'s), so a gathering whose wing row is gone keeps its own
        // tags: the page files by them, and the planner agrees.
        let liveWings = Set(try wings(db).map(\.id))
        return GatheringLanes.planMove(
            archived: false, finished: false, gatheringRule: rule, lanes: lanes,
            laneNames: try gatheringLaneNames(db, lanes),
            gatheringWing: effectiveWingID(reading.wingId, liveWingIDs: liveWings),
            tagWing: { effectiveWingID($0.wingId, liveWingIDs: liveWings) },
            note: try laneNoteFacts(db, rules: [rule] + lanes.map(\.rule), post: post),
            to: destination)
    }

    /// Is the note in the gathering's assembly — `gatheringMembership`, probed
    /// for one note (archived, rule-less or malformed gatherings hold none).
    static func noteIsInGathering(_ db: Database, reading: Reading, postID: String) throws -> Bool {
        guard let membership = try gatheringMembership(db, reading) else { return false }
        return try Bool.fetchOne(
            db,
            sql: "SELECT EXISTS (SELECT 1 FROM container c WHERE c.id = ? AND "
                + membership.conditions.joined(separator: " AND ") + ")",
            arguments: StatementArguments([postID] + membership.arguments)) ?? false
    }

    /// **The note as the pure planner reads it** — its live tags, every tag the
    /// rules name (live or dead, as stored), its star (read only when a rule
    /// carries one — `StarContext`), its profile and entry date.
    static func laneNoteFacts(
        _ db: Database, rules: [RuleTerm], post: Container
    ) throws -> GatheringLanes.NoteFacts {
        let worn = try Tag.fetchAll(
            db,
            sql: """
                SELECT t.* FROM post_tag pt
                JOIN tag t ON t.id = pt.tag_id AND t.deleted_at IS NULL
                WHERE pt.post_id = ? AND pt.deleted_at IS NULL
                ORDER BY t.path, t.id
                """,
            arguments: [post.id])
        let ids = rules.reduce(into: Set<String>()) { $0.formUnion(RuleGrammar.tagIDs(of: $1)) }
        var ruleTags: [String: Tag] = [:]
        for tag in try Tag.fetchAll(db, keys: Array(ids)) { ruleTags[tag.id] = tag }
        var stars = StarContext()
        let starred = try stars.ids(db, for: .or(rules)).contains(post.id)
        return GatheringLanes.NoteFacts(
            worn: worn, ruleTags: ruleTags, starred: starred,
            profile: post.profile?.rawValue, entryDate: post.entryDate)
    }
}
