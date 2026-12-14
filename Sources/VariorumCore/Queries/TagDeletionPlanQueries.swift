import Foundation
import GRDB

// **WHAT HER DELETE OF A TAG WOULD REMOVE, AND WHOM IT WOULD NAME**
// (notes/plans/vx-1323/design.md D-3): pure assembly over `tagReferences` and
// `RuleGrammar.canNeverMatch`, read while the tag is still live. "Dead" means
// already dead (the stored id's fold class does not resolve live) or a live
// tag of the subtree being deleted.
//
// Readings are judged one by one, a lane by its own rule:
//   · a gathering (archived included) whose rule can never match goes to the
//     Trash, and nothing else is planned on it — its lanes, tagging list and
//     group-by stay on its row, so Put back returns it whole;
//   · in a gathering that stays, each lane whose own rule can never match is
//     removed;
//   · a reading's tagging-list entry naming a tag of the subtree is removed,
//     and a stored group-by naming one is cleared;
//   · a book whose collecting rule this delete leaves unable to match is
//     NAMED and never written (one that already could not match is not named);
//   · a rule or a lane that still works, and anything in the Trash, is not
//     planned at all.
//
// The plan says facts and no sentence; the door words it and hands it back to
// `Operations.deleteTag(_:removing:)`, which acts only on what is in both.
extension Queries {
    /// What a tag's delete would write beside the tags, and the books it would
    /// name. Equal plans plan the same writes.
    public struct TagDeletionPlan: Equatable, Sendable {
        /// A reading as a door names it.
        public struct ReadingFacts: Equatable, Sendable {
            public let id: String
            public let name: String
            public let kind: ReadingKind
            /// Archived (live, out of view).
            public let isArchived: Bool

            public init(id: String, name: String, kind: ReadingKind, isArchived: Bool) {
                self.id = id
                self.name = name
                self.kind = kind
                self.isArchived = isArchived
            }
        }

        /// One lane of a gathering that stays.
        public struct Lane: Equatable, Sendable {
            public let gathering: ReadingFacts
            /// Its place in the lanes value as read.
            public let index: Int
            /// Its heading as the faces draw it.
            public let heading: String
            /// The lane exactly as stored, its name and its rule — what the act
            /// matches it by.
            public let lane: GatheringLanes.Lane

            public init(gathering: ReadingFacts, index: Int, heading: String, lane: GatheringLanes.Lane) {
                self.gathering = gathering
                self.index = index
                self.heading = heading
                self.lane = lane
            }
        }

        /// A tagging-list entry or a stored group-by: the reading, and the tag
        /// of the subtree it names (a stored copy a sync fold retired is read
        /// as its survivor).
        public struct Entry: Equatable, Sendable {
            public let reading: ReadingFacts
            public let tagID: String

            public init(reading: ReadingFacts, tagID: String) {
                self.reading = reading
                self.tagID = tagID
            }
        }

        /// Gatherings whose rule can never match again: to the Trash.
        public var gatheringsToTrash: [ReadingFacts]
        /// Lanes whose own rule can never match again, in gatherings that stay.
        public var lanes: [Lane]
        /// Tagging-list entries to remove, each list in its stored order.
        public var taggingListEntries: [Entry]
        /// Stored group-bys to clear.
        public var groupBys: [Entry]
        /// Books whose collecting rule this delete leaves unable to match
        /// again (it could match before): named, never written.
        public var stoppingBooks: [ReadingFacts]

        public init(
            gatheringsToTrash: [ReadingFacts] = [], lanes: [Lane] = [], taggingListEntries: [Entry] = [],
            groupBys: [Entry] = [], stoppingBooks: [ReadingFacts] = []
        ) {
            self.gatheringsToTrash = gatheringsToTrash
            self.lanes = lanes
            self.taggingListEntries = taggingListEntries
            self.groupBys = groupBys
            self.stoppingBooks = stoppingBooks
        }

        /// The plan of a delete that writes nothing beside the tags: the
        /// delete of the tags alone.
        public static let empty = TagDeletionPlan()

        /// True when the delete would write nothing beside the tags (stopping
        /// books are named only).
        public var writesNothing: Bool {
            gatheringsToTrash.isEmpty && lanes.isEmpty && taggingListEntries.isEmpty && groupBys.isEmpty
        }
    }

    /// **The plan of deleting `tagID` and every live tag under it**, read now.
    /// A tag that is not live plans nothing. `now` places the Trash's window
    /// (`tagReferences`). P1: ∝ the wing's readings that hold any of the four
    /// values (rule, lanes, tagging list, group-by) and the tags they name.
    public static func tagDeletionPlan(_ db: Database, tagID: String, now: Date) throws -> TagDeletionPlan {
        try tagDeletionPlan(db, rootIDs: [tagID], now: now)
    }

    /// The plan over several roots at once — the union of their live subtrees
    /// (the redo deletes every tag its undo revived).
    static func tagDeletionPlan(_ db: Database, rootIDs: [String], now: Date) throws -> TagDeletionPlan {
        var dying: Set<String> = []
        for rootID in rootIDs { dying.formUnion(try tagSubtree(db, rootID: rootID).map(\.id)) }
        guard !dying.isEmpty else { return .empty }
        let references = try tagReferences(db, tagIDs: dying, now: now).filter { $0.standing != .trash }
        guard !references.isEmpty else { return .empty }

        // The stored rule and tagging list of each naming reading (the
        // references say which tags they name; the plan needs the values).
        var stored: [String: (spec: String?, list: String?)] = [:]
        for row in try Row.fetchAll(
            db,
            sql: """
                SELECT id, query_spec, auto_tag_ids FROM reading
                 WHERE id IN (\(databaseQuestionMarks(count: references.count)))
                """,
            arguments: StatementArguments(references.map(\.readingID))) {
            stored[row["id"]] = (row["query_spec"], row["auto_tag_ids"])
        }
        var rules: [String: RuleTerm] = [:]
        var ids: Set<String> = []
        for reference in references {
            if !reference.ruleTagIDs.isEmpty, case .rule(let term) = RuleGrammar.read(stored[reference.readingID]?.spec) {
                rules[reference.readingID] = term
                ids.formUnion(RuleGrammar.tagIDs(of: term))
            }
            for lane in reference.lanes { ids.formUnion(RuleGrammar.tagIDs(of: lane.lane.rule)) }
            ids.formUnion(Reading.decodeOutflow(stored[reference.readingID]?.list))
        }
        let resolution = try resolveTags(db, ids: ids.lazy.filter { !$0.isEmpty })
        let isDead: (String) -> Bool = { id in
            guard let root = resolution[id]?.liveRootID else { return true }
            return dying.contains(root)
        }
        // Dead before this delete: a book whose rule already could never
        // match is not stopped by it, so the confirm does not name it.
        let wasDead: (String) -> Bool = { resolution[$0]?.liveRootID == nil }

        var plan = TagDeletionPlan()
        for reference in references {
            let facts = TagDeletionPlan.ReadingFacts(
                id: reference.readingID, name: reference.readingName, kind: reference.kind,
                isArchived: reference.standing == .archived)
            if let rule = rules[reference.readingID], RuleGrammar.canNeverMatch(rule, isDead: isDead) {
                if reference.kind == .gathering {
                    plan.gatheringsToTrash.append(facts)
                    continue
                }
                if !RuleGrammar.canNeverMatch(rule, isDead: wasDead) { plan.stoppingBooks.append(facts) }
            }
            for lane in reference.lanes where RuleGrammar.canNeverMatch(lane.lane.rule, isDead: isDead) {
                plan.lanes.append(.init(gathering: facts, index: lane.index, heading: lane.heading, lane: lane.lane))
            }
            if !reference.taggingListTagIDs.isEmpty {
                var seen: Set<String> = []
                for id in Reading.decodeOutflow(stored[reference.readingID]?.list) {
                    guard let root = resolution[id]?.liveRootID,
                          reference.taggingListTagIDs.contains(root), seen.insert(root).inserted
                    else { continue }
                    plan.taggingListEntries.append(.init(reading: facts, tagID: root))
                }
            }
            if let groupBy = reference.groupByTagID {
                plan.groupBys.append(.init(reading: facts, tagID: groupBy))
            }
        }
        return plan
    }
}
