import Foundation
import GRDB

// **THE WING'S UNUSED TAGS** — Settings ▸ Tags lists them (checked) and
// deletes the checked ones in one confirmed act (`Operations.deleteUnusedTags`).
//
// A tag is UNUSED when nothing wears it AND nothing names it
// (notes/plans/vx-1323/design.md D-6):
//   · WORN is the one brain, never a twin — `Queries.tagSubtreeIsWorn(db,
//     tagID:, scope: .library(countingTrashRevivable: true))`: a live
//     application (post or block) on a live wearer anywhere in the tag's
//     subtree, or one a restore would bring back (a wearer in the Trash keeps
//     its tags in use);
//   · NAMED is `Queries.tagReferences`: a rule, a lane's rule, a tagging list
//     or a stored group-by that names a tag of the subtree, on a live,
//     finished, archived or Trash-revivable reading of the wing, read through
//     folds (`NamedTagSubtrees` below).
//
// Both halves are subtree-honest (`deleteTag` takes the subtree), so UNUSED is
// closed downward: every tag under an unused tag is unused too. The listing
// leans on that ONE fact to ask the brain once per maximal unused subtree
// rather than once per tag; the answer is the same set either way
// (`UnusedTagsTests` checks it tag by tag). The act re-asks both halves inside
// its write.
extension Queries {
    /// **The live tags of `wingID`'s vocabulary that nothing wears or names**,
    /// in path order (parents before children — the order Settings ▸ Tags
    /// lists in). The wing reads as surfaces read it (`allTags`' scope: Home
    /// also lists a dangling wing's). `now` places the Trash's window. P1: ∝
    /// the wing's tags and readings (author-scale metadata), each wearer
    /// question ∝ its subtree's applications.
    public static func unusedTags(_ db: Database, wingID: String, now: Date) throws -> [Tag] {
        let tags = try allTags(db, wingID: wingID)
        let named = try NamedTagSubtrees(db, tags: tags, now: now)
        var unused: [Tag] = []
        // The subtrees found unused so far — by the STORED wing and the path
        // prefix, `tagSubtree`'s own rule (Home's listing also holds a
        // dangling wing's tags, which are another subtree's).
        var unusedRoots: [(wing: String, prefix: String)] = []
        for tag in tags {
            if unusedRoots.contains(where: { $0.wing == tag.wingId && tag.path.hasPrefix($0.prefix) }) {
                unused.append(tag)  // under an unused tag — unused by the closure
                continue
            }
            guard !named.holds(tag) else { continue }
            guard try !tagSubtreeIsWorn(
                db, tagID: tag.id, scope: .library(countingTrashRevivable: true))
            else { continue }
            unused.append(tag)
            unusedRoots.append((tag.wingId, tag.path + "/"))
        }
        return unused
    }

    /// **Which tags have a NAMED tag in their subtree** — the "nothing names
    /// it" half of unused, for the listing and the act alike. Built from one
    /// `tagReferences` read over `tags`, which must hold every live tag of
    /// each subtree asked about: a named tag marks itself and every ancestor
    /// by `tagSubtree`'s own rule (the same STORED wing, each path prefix — a
    /// live `(wing, path)` is unique).
    struct NamedTagSubtrees {
        private struct Key: Hashable {
            let wing: String
            let path: String
        }

        private var keys: Set<Key> = []

        init(_ db: Database, tags: [Tag], now: Date) throws {
            let named = Set(try tagReferences(db, tagIDs: tags.map(\.id), now: now).flatMap(\.tagIDs))
            for tag in tags where named.contains(tag.id) {
                var prefix = ""
                for component in tag.path.split(separator: "/", omittingEmptySubsequences: false) {
                    prefix = prefix.isEmpty ? String(component) : prefix + "/" + component
                    keys.insert(Key(wing: tag.wingId, path: prefix))
                }
            }
        }

        /// Does `tag`'s subtree hold a named tag?
        func holds(_ tag: Tag) -> Bool {
            keys.contains(Key(wing: tag.wingId, path: tag.path))
        }
    }

    /// **The listing's held observation's region** — every table the read
    /// touches, NARROWED to the columns it reads on the keystroke-rate and
    /// configuration tables: `container` and `block` are read only for `id`
    /// and `deleted_at` (a wearer's life), so an autosave's `last_touched_at`
    /// / churn stamps never wake the count (P1), while a trash, a restore, a
    /// purge or any application write does; `reading` only for what names a
    /// tag and where the reading stands (a rule, lanes, tagging-list or
    /// group-by write wakes it; a touch stamp does not); `purge_intent` for
    /// the Trash's fence; `wing` only for the dangling-wing scope. Pinned
    /// against the regions GRDB derives from every statement the read runs
    /// (`UnusedTagsTests`).
    public static func unusedTagRegions() -> [any DatabaseRegionConvertible] {
        [
            Table("tag"), Table("post_tag"), Table("block_tag"),
            Table("container").select(Column("id"), Column("deleted_at")),
            Table("block").select(Column("id"), Column("deleted_at")),
            Table("wing").select(Column("id"), Column("deleted_at")),
            Table("reading").select(
                Column("id"), Column("name"), Column("kind"), Column("wing_id"),
                Column("archived_at"), Column("deleted_at"), Column("query_spec"),
                Column("lanes"), Column("auto_tag_ids"), Column("grouping_tag_id")),
            Table("purge_intent").select(Column("table_name"), Column("row_id"), Column("deleted_at")),
        ]
    }
}

// **VX-1157 — THE LANES A SWEPT TAG IS NAMED BY.** Deleting an unused tag
// leaves every lane rule that names it naming a dead term, which matches
// nothing — as the unworn tag already did, so no lane's notes move. The lane
// stays; the sweep's confirm says so before the press. Read once when the
// sheet opens, a snapshot like its tag list.
extension Queries {
    /// One live gathering's lanes that name a tag.
    public struct LaneTagUse: Equatable, Sendable {
        public struct Lane: Equatable, Sendable {
            /// The lane's name as its heading says it (`gatheringLaneNames`).
            public let name: String
            /// Every tag id the lane's rule names, under a `not` too.
            public let tagIDs: Set<String>
            /// The tag a one-tag lane's rule is exactly (`.tag(id)`), else nil.
            public let oneTagID: String?

            public init(name: String, tagIDs: Set<String>, oneTagID: String?) {
                self.name = name
                self.tagIDs = tagIDs
                self.oneTagID = oneTagID
            }
        }

        public let gatheringID: String
        public let gatheringName: String
        /// The gathering's lanes that name at least one tag, in lane order.
        public let lanes: [Lane]

        public init(gatheringID: String, gatheringName: String, lanes: [Lane]) {
            self.gatheringID = gatheringID
            self.gatheringName = gatheringName
            self.lanes = lanes
        }
    }

    /// **The wing's live gatherings whose lanes name a tag** — archived ones
    /// included (kept forever, lanes and all) — by name then id. A book's
    /// lanes value is kept-as-dead and never read. The wing reads as surfaces
    /// read it (`wingScope`). P1: ∝ the wing's gatherings and the tags their
    /// lanes name (author-scale metadata), never the corpus.
    public static func laneTagUses(_ db: Database, wingID: String) throws -> [LaneTagUse] {
        let scope = wingScope(column: "wing_id", wingID: wingID)
        let rows = try Row.fetchAll(
            db,
            sql: """
                SELECT id, name, lanes FROM reading
                 WHERE deleted_at IS NULL AND kind = 'gathering' AND lanes IS NOT NULL
                   AND \(scope.sql)
                 ORDER BY name, id
                """,
            arguments: StatementArguments(scope.arguments))
        var uses: [LaneTagUse] = []
        for row in rows {
            let json: String? = row["lanes"]
            let lanes = GatheringLanes.decode(json)
            guard !lanes.isEmpty else { continue }
            let names = try gatheringLaneNames(db, lanes)
            let naming: [LaneTagUse.Lane] = lanes.indices.compactMap { index in
                let ids = RuleGrammar.tagIDs(of: lanes[index].rule)
                guard !ids.isEmpty else { return nil }
                var one: String?
                if case .tag(let id) = lanes[index].rule, !id.isEmpty { one = id }
                return LaneTagUse.Lane(name: names[index], tagIDs: ids, oneTagID: one)
            }
            guard !naming.isEmpty else { continue }
            uses.append(LaneTagUse(gatheringID: row["id"], gatheringName: row["name"], lanes: naming))
        }
        return uses
    }
}

extension AppDatabase {
    /// **The wing's unused tags, live** — Settings ▸ Tags' door count and its
    /// sheet's rows (VX-840). Woken by the NAMED region
    /// (`observe(tracking:)`), so its re-fetch runs on a READER after a
    /// commit, never on the writer inside one (VX-670's lesson, batch D's
    /// `observeEmptyTrashBlocks` precedent). `now` places the Trash's window
    /// for the observation's life, as the Trash's own listing does; the act
    /// re-asks at its own moment.
    public func observeUnusedTags(wingID: String, now: Date) -> AsyncValueObservation<[Tag]> {
        observe(tracking: Queries.unusedTagRegions()) {
            try Queries.unusedTags($0, wingID: wingID, now: now)
        }
    }
}
