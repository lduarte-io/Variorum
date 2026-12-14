import Foundation
import GRDB

// **WHAT NAMES A TAG** (notes/plans/vx-1323/design.md D-2): the one read of
// every place a reading holds a tag's id — its collecting rule
// (`query_spec`), a gathering's lane's rule (`lanes`), its tagging list
// (`auto_tag_ids`) and its stored group-by (`grouping_tag_id`). It answers
// facts and no sentences: each reader words what it finds itself, so a new
// reader, such as a view of everything that references a tag (VX-1322), needs
// nothing new from it.
//
// A stored id is always read through its FOLD CLASS (`Queries.resolveTag`):
// a reference to a copy a sync fold retired is a reference to its survivor,
// and one to a tag deleted outright is a reference to that dead row. An id
// that resolves to nothing names nothing.
//
// Which readings: those of the asked tag's wing as surfaces read a wing (a
// dangling wing pointer is Home's, on the tag and on the reading alike), live
// ones — finished, sealed and archived included — and those in the Trash that
// could still come back (the Trash listing's own predicate,
// `trashBookRowSQL`, the text `isTrashRow(_:book:now:)` reads).
//
// P1: ∝ the wing's readings that hold any of the four values and the tags
// they name — author-scale metadata, never the corpus.
extension Queries {
    /// One reading that names at least one of the asked tags, and where.
    public struct TagReference: Equatable, Sendable {
        /// Where the reading stands.
        public enum Standing: Equatable, Sendable {
            /// Live and not archived (finished and sealed included).
            case live
            /// Live and archived.
            case archived
            /// In the Trash, and could still come back.
            case trash
        }

        /// One lane whose rule names an asked tag.
        public struct Lane: Equatable, Sendable {
            /// Its place in the stored lanes value.
            public let index: Int
            /// Its heading as the faces draw it (`gatheringLaneNames`).
            public let heading: String
            /// The lane exactly as stored (its name and its rule, unresolved).
            public let lane: GatheringLanes.Lane
            /// The asked tags its rule names.
            public let tagIDs: Set<String>

            public init(index: Int, heading: String, lane: GatheringLanes.Lane, tagIDs: Set<String>) {
                self.index = index
                self.heading = heading
                self.lane = lane
                self.tagIDs = tagIDs
            }
        }

        public let readingID: String
        public let readingName: String
        public let kind: ReadingKind
        public let standing: Standing
        /// The asked tags the collecting rule names (under a `not` too).
        public let ruleTagIDs: Set<String>
        /// The lanes naming an asked tag, in lane order — a gathering's only:
        /// a book bound from a gathering keeps the old lanes value on its row,
        /// inert (no face reads it), so it names nothing
        /// (notes/plans/vx-1323/design.md D-2).
        public let lanes: [Lane]
        /// The asked tags the tagging list names.
        public let taggingListTagIDs: Set<String>
        /// The asked tag the stored group-by names, if it names one.
        public let groupByTagID: String?

        public init(
            readingID: String, readingName: String, kind: ReadingKind, standing: Standing,
            ruleTagIDs: Set<String>, lanes: [Lane], taggingListTagIDs: Set<String>, groupByTagID: String?
        ) {
            self.readingID = readingID
            self.readingName = readingName
            self.kind = kind
            self.standing = standing
            self.ruleTagIDs = ruleTagIDs
            self.lanes = lanes
            self.taggingListTagIDs = taggingListTagIDs
            self.groupByTagID = groupByTagID
        }

        /// Every asked tag this reading names, in any of the four places.
        public var tagIDs: Set<String> {
            var all = ruleTagIDs.union(taggingListTagIDs)
            for lane in lanes { all.formUnion(lane.tagIDs) }
            if let groupByTagID { all.insert(groupByTagID) }
            return all
        }
    }

    /// **Every reading that names one of `tagIDs`**, by name then id. A tag is
    /// named where a stored id's fold class root IS that tag — never a tag
    /// under it: a caller asking about a subtree asks for its tags. Ids this
    /// store does not hold, and `""`, name nothing. `now` places the Trash's
    /// window.
    public static func tagReferences(
        _ db: Database, tagIDs: some Sequence<String>, now: Date
    ) throws -> [TagReference] {
        let asked = Set(tagIDs.lazy.filter { !$0.isEmpty })
        guard !asked.isEmpty else { return [] }
        let liveWings = Set(try String.fetchAll(db, sql: "SELECT id FROM wing WHERE deleted_at IS NULL"))
        var askedByWing: [String: Set<String>] = [:]
        for row in try Row.fetchAll(
            db,
            sql: "SELECT id, wing_id FROM tag WHERE id IN (\(databaseQuestionMarks(count: asked.count)))",
            arguments: StatementArguments(asked.sorted())) {
            let wing = effectiveWingID(row["wing_id"], liveWingIDs: liveWings)
            askedByWing[wing, default: []].insert(row["id"])
        }

        var roots: [String: String?] = [:]
        func root(_ id: String) throws -> String? {
            if let known = roots[id] { return known }
            var found: String?
            switch try resolveTag(db, id: id) {
            case .live(let rootID), .deleted(let rootID): found = rootID
            case .unresolved: found = nil
            }
            roots[id] = found
            return found
        }

        var references: [TagReference] = []
        for (wing, wingAsked) in askedByWing.sorted(by: { $0.key < $1.key }) {
            func named<S: Sequence<String>>(_ ids: S) throws -> Set<String> {
                var hits: Set<String> = []
                for id in ids where !id.isEmpty {
                    if let root = try root(id), wingAsked.contains(root) { hits.insert(root) }
                }
                return hits
            }
            let rows = try Row.fetchAll(
                db,
                sql: """
                    SELECT id, name, kind, archived_at, deleted_at,
                           query_spec, lanes, auto_tag_ids, grouping_tag_id
                      FROM reading
                     WHERE (query_spec IS NOT NULL OR lanes IS NOT NULL
                            OR auto_tag_ids IS NOT NULL OR grouping_tag_id IS NOT NULL)
                       AND \(boundWingScopeSQL(column: "wing_id"))
                       AND (deleted_at IS NULL OR (\(trashBookRowSQL())))
                    """,
                arguments: ["wing": wing, "cutoff": TrashWindow.cutoffStamp(now: now)])
            for row in rows {
                let ruleIDs: Set<String>
                if case .rule(let term) = RuleGrammar.read(row["query_spec"]) {
                    ruleIDs = try named(RuleGrammar.tagIDs(of: term))
                } else {
                    ruleIDs = []
                }
                let kind: ReadingKind = row["kind"]
                let storedLanes = kind == .gathering ? GatheringLanes.decode(row["lanes"]) : []
                var laneHits: [(index: Int, tagIDs: Set<String>)] = []
                for (index, lane) in storedLanes.enumerated() {
                    let hits = try named(RuleGrammar.tagIDs(of: lane.rule))
                    if !hits.isEmpty { laneHits.append((index, hits)) }
                }
                let listIDs = try named(Reading.decodeOutflow(row["auto_tag_ids"]))
                let groupBy = try (row["grouping_tag_id"] as String?).flatMap { try named([$0]).first }
                guard !ruleIDs.isEmpty || !laneHits.isEmpty || !listIDs.isEmpty || groupBy != nil else { continue }

                let headings = laneHits.isEmpty ? [] : try gatheringLaneNames(db, storedLanes)
                let deletedAt: String? = row["deleted_at"]
                let archivedAt: String? = row["archived_at"]
                references.append(TagReference(
                    readingID: row["id"], readingName: row["name"], kind: kind,
                    standing: deletedAt != nil ? .trash : archivedAt != nil ? .archived : .live,
                    ruleTagIDs: ruleIDs,
                    lanes: laneHits.map {
                        TagReference.Lane(
                            index: $0.index, heading: headings[$0.index], lane: storedLanes[$0.index],
                            tagIDs: $0.tagIDs)
                    },
                    taggingListTagIDs: listIDs,
                    groupByTagID: groupBy))
            }
        }
        return references.sorted { ($0.readingName, $0.readingID) < ($1.readingName, $1.readingID) }
    }
}
