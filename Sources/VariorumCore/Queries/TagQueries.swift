import Foundation
import GRDB

// Tag traversals (AppSpec §7 tag/post_tag/block_tag): the hierarchical
// subtree by materialized path, and the "everything tagged X" union across
// the two application tables — post tags drive the main UI, block tags
// primarily serve the pool.
extension Queries {
    /// The live subtree rooted at `rootID` (root included), ordered by
    /// `path`. Empty when the root is missing or tombstoned. Matching is by
    /// path-prefix over the materialized `path` — the one deliberate
    /// denormalization, kept coherent by `renameTag`/`deleteTag`.
    public static func tagSubtree(_ db: Database, rootID: String) throws -> [Tag] {
        guard let root = try Tag.fetchOne(db, key: rootID), root.deletedAt == nil else { return [] }
        // 13i-d U5 (F-U5-2): the subtree is the ROOT's wing's (R-13ia-1).
        return try Tag.fetchAll(
            db,
            sql: """
                SELECT * FROM tag
                WHERE deleted_at IS NULL
                  AND (id = ? OR (wing_id = ? AND substr(path, 1, length(?) + 1) = ? || '/'))
                ORDER BY path
                """,
            arguments: [rootID, root.wingId, root.path, root.path])
    }

    /// The whole live taxonomy, ordered by `path` (parents sort before
    /// children by construction of the materialized path). The tag tree is
    /// author-scale metadata — cost ∝ tag count, never the corpus.
    /// Phase 10 (additive): the tag-management face lists through this.
    ///
    /// `wingID` (13i-d U5, additive): one WING's vocabulary (R-13ia-1 — tags
    /// are per-wing; `Queries.wingScope`, so Home also lists a dangling
    /// wing's). nil = every wing — byte-identical for every existing caller.
    public static func allTags(_ db: Database, wingID: String? = nil) throws -> [Tag] {
        guard let wingID else {
            return try Tag.fetchAll(
                db,
                sql: "SELECT * FROM tag WHERE deleted_at IS NULL ORDER BY path")
        }
        let scope = wingScope(column: "wing_id", wingID: wingID)
        return try Tag.fetchAll(
            db,
            sql: "SELECT * FROM tag WHERE deleted_at IS NULL AND \(scope.sql) ORDER BY path, id",
            arguments: StatementArguments(scope.arguments))
    }

    /// **The paths of NAMED tags only** (17o batch d, ledger row 18): the
    /// bounded twin of `allTags`, for chrome that must name the handful of
    /// tags currently on screen. `allTags` is fine for a one-shot read at
    /// navigation rate, and wrong inside a HELD observation — which re-runs
    /// on every `container` write, so its fetch must be viewport-shaped
    /// (`AppDatabase.observe`'s own rule). A copy a sync fold retired reads
    /// as its survivor's path, keyed by the id asked; missing and
    /// deleted ids are simply absent from the result, which is how the
    /// chrome's per-kind fallback already reads a name it cannot resolve.
    public static func tagPaths(_ db: Database, ids: [String]) throws -> [String: String] {
        guard !ids.isEmpty else { return [:] }
        let roots = try liveRootIDs(db, ids: ids)
        let read = ids.map { roots[$0] ?? $0 }
        let places = databaseQuestionMarks(count: read.count)
        let rows = try Row.fetchAll(
            db,
            sql: "SELECT id, path FROM tag WHERE deleted_at IS NULL AND id IN (\(places))",
            arguments: StatementArguments(read))
        let paths = Dictionary(
            rows.map { ($0["id"] as String, $0["path"] as String) },
            uniquingKeysWith: { first, _ in first })
        var answer: [String: String] = [:]
        for id in ids { if let path = paths[roots[id] ?? id] { answer[id] = path } }
        return answer
    }

    /// **What each stored tag id names here, the deleted included** — the
    /// one read behind the name a deleted tag had (notes/plans/vx-1323/
    /// design.md §8). Every distinct asked id is answered: a class that
    /// resolves live is its root's path (a copy a sync fold retired reads as
    /// its survivor's, as `tagPaths` reads it); a class that ends at a deleted
    /// row is the path that row still holds; the dead term `""`, an id this
    /// store does not hold and a chain that loops or runs past the hop bound
    /// are unknown. One fold walk per id and one path read over the roots:
    /// ∝ the ids asked and their chains, never the vocabulary.
    public static func storedTagNames(
        _ db: Database, ids: some Sequence<String>
    ) throws -> [String: StoredTagName] {
        let asked = Set(ids)
        let resolutions = try resolveTags(db, ids: asked.filter { !$0.isEmpty })
        let roots = Set(resolutions.values.compactMap { resolution -> String? in
            switch resolution {
            case .live(let rootID), .deleted(let rootID): rootID
            case .unresolved: nil
            }
        })
        var paths: [String: String] = [:]
        if !roots.isEmpty {
            for row in try Row.fetchAll(
                db,
                sql: "SELECT id, path FROM tag WHERE id IN (\(databaseQuestionMarks(count: roots.count)))",
                arguments: StatementArguments(roots.sorted())) {
                paths[row["id"]] = row["path"]
            }
        }
        var answer: [String: StoredTagName] = [:]
        for id in asked {
            switch resolutions[id] {
            case .live(let rootID)?: answer[id] = paths[rootID].map { StoredTagName.live(path: $0) } ?? .unknown
            case .deleted(let rootID)?: answer[id] = paths[rootID].map { StoredTagName.deleted(path: $0) } ?? .unknown
            case .unresolved?, nil: answer[id] = .unknown
            }
        }
        return answer
    }
}

/// What a stored tag id names in this store (`Queries.storedTagNames`).
public enum StoredTagName: Equatable, Hashable, Sendable {
    /// The id's class resolves live: the tag's path now.
    case live(path: String)
    /// The id's class ends at a deleted row: the path it had when it died.
    case deleted(path: String)
    /// The dead term `""`, an id this store does not hold, or a fold chain
    /// that loops or runs past the hop bound.
    case unknown

    /// The live path, or nil when the tag is deleted or unknown.
    public var livePath: String? {
        if case .live(let path) = self { return path }
        return nil
    }

    /// **A tag path's last name** — what a tag is called (`tag.name`, the
    /// path's last component): the one home every leftover's leaf reads.
    public static func leaf(ofPath path: String) -> String {
        path.split(separator: "/", omittingEmptySubsequences: false).last.map(String.init) ?? path
    }
}

extension Queries {
    /// "Everything tagged X" — the two application tables, resolved
    /// together (AppSpec §7: the UNION query; acceptable, and rare outside
    /// the pool). Distinct live targets only; `includeSubtree` widens the
    /// match to the tag's whole live subtree.
    public struct TaggedItems: Equatable, Sendable {
        public let postIDs: [String]
        public let blockIDs: [String]
    }

    /// The folder view's listing (Phase 10, additive): posts tagged at or
    /// under a tag, with display metadata, most recently touched first (a
    /// presentation ordering; the membership semantics are
    /// `everythingTagged`'s). **Archived posts are INCLUDED** — the Phase 4
    /// ratification keeps archived containers out of *ambient* view while
    /// tag lookups still find them; the folder view is a tag lookup.
    /// Tombstoned rows never appear.
    /// `limit` (review round 1): a HELD observation over this listing must
    /// bound its standing fetch — the folder listing is corpus-shaped (one
    /// broad tag approaches the library) and re-fetches at container-write
    /// rate; the `observeLibrary` discipline applies. One-shot callers omit.
    public static func taggedPostItems(
        _ db: Database, tagID: String, includeSubtree: Bool = true, limit: Int? = nil
    ) throws -> [TimelineItem] {
        // A copy a sync fold retired lists its survivor's notes.
        let tagID = try tagIDReadThroughFolds(db, tagID)
        let tagCondition: String
        var arguments: [(any DatabaseValueConvertible)?]
        if includeSubtree {
            guard let root = try Tag.fetchOne(db, key: tagID), root.deletedAt == nil else {
                return []
            }
            // 13i-d U5 (F-U5-2): the root's wing's subtree only.
            tagCondition = """
                app.tag_id IN (SELECT id FROM tag
                                WHERE deleted_at IS NULL
                                  AND (id = ? OR (wing_id = ?
                                       AND substr(path, 1, length(?) + 1) = ? || '/')))
                """
            arguments = [tagID, root.wingId, root.path, root.path]
        } else {
            tagCondition = "app.tag_id = ?"
            arguments = [tagID]
        }
        // 13i-c U2 — HIDE-OWNED's tag-listing scope (the sitting record §6):
        // when the GLOBAL default hides, a tag listing composes the one
        // exclusion fragment. (The Library is exempt — R32; it never reads
        // this.)
        let hide = try Queries.hideOwnedDefault(db)
            ? " AND " + Queries.ownedElsewhereExclusion(alias: "c") : ""
        var sql = """
            SELECT DISTINCT c.id AS post_id, c.title AS title,
                   c.entry_date AS entry_date, c.created_at AS created_at,
                   COALESCE(c.last_touched_at, c.created_at) AS stamp
            FROM post_tag app
            JOIN container c ON c.id = app.post_id AND c.deleted_at IS NULL
            WHERE app.deleted_at IS NULL AND \(tagCondition)\(hide)
            ORDER BY stamp DESC, c.id DESC
            """
        if let limit {
            sql += " LIMIT ?"
            arguments.append(limit)
        }
        return try Row.fetchAll(db, sql: sql, arguments: StatementArguments(arguments))
            .map { row in
                TimelineItem(
                    postID: row["post_id"], title: row["title"],
                    entryDate: row["entry_date"], createdAt: row["created_at"],
                    stamp: row["stamp"])
            }
    }

    /// The live tags applied to one post, by path — the per-post tag
    /// editor's listing (Phase 10, additive). Cost ∝ the post's own tags.
    public static func postTags(_ db: Database, postID: String) throws -> [Tag] {
        try Tag.fetchAll(
            db,
            sql: """
                SELECT t.* FROM tag t
                JOIN post_tag pt ON pt.tag_id = t.id AND pt.deleted_at IS NULL
                WHERE pt.post_id = ? AND t.deleted_at IS NULL
                ORDER BY t.path
                """,
            arguments: [postID])
    }

    /// A tag a note wears, as the wire names it (VX-827 U2 — VX-810): its id
    /// and its path, the mint answers' `tag_ids` + `tags` pairing.
    public struct WornTag: Equatable, Sendable {
        public let id: String
        public let path: String

        public init(id: String, path: String) {
            self.id = id
            self.path = path
        }
    }

    /// **Many notes' own live tags at once** (VX-827 U2 — VX-810: `list_notes`'
    /// rows and `read_note`'s JSON): `postTags` batched — the tags each note
    /// ITSELF wears (its document header's `{#…}`; a block's tags are the
    /// block's), each note's ordered by path, then id. A note wearing none is
    /// absent. ∝ the notes' own applications (`idx_post_tag_post`).
    public static func wornTags(_ db: Database, noteIDs: [String]) throws -> [String: [WornTag]] {
        guard !noteIDs.isEmpty else { return [:] }
        var answer: [String: [WornTag]] = [:]
        for row in try Row.fetchAll(
            db,
            sql: """
                SELECT pt.post_id, t.id, t.path FROM json_each(?) j
                JOIN post_tag pt ON pt.post_id = j.value AND pt.deleted_at IS NULL
                JOIN tag t ON t.id = pt.tag_id AND t.deleted_at IS NULL
                ORDER BY pt.post_id, t.path, t.id
                """,
            arguments: [String(decoding: try JSONEncoder().encode(noteIDs), as: UTF8.self)]) {
            answer[row["post_id"], default: []].append(WornTag(id: row["id"], path: row["path"]))
        }
        return answer
    }

    /// **Many notes' own live tags at once, as rows** (VX-1038 — the book
    /// Outline's card pills): `wornTags`' shape with whole `Tag` rows, because
    /// a pill is drawn from the row (its colour from its path, its × naming
    /// the tag). Each note's tags by path, then id; a note wearing none is
    /// absent. ∝ the notes' own applications (`idx_post_tag_post`) — the
    /// caller hands the notes its window shows, never the book.
    public static func wornTagRows(_ db: Database, noteIDs: [String]) throws -> [String: [Tag]] {
        guard !noteIDs.isEmpty else { return [:] }
        var answer: [String: [Tag]] = [:]
        let rows = try Row.fetchAll(
            db,
            sql: """
                SELECT pt.post_id AS worn_by, t.* FROM json_each(?) j
                JOIN post_tag pt ON pt.post_id = j.value AND pt.deleted_at IS NULL
                JOIN tag t ON t.id = pt.tag_id AND t.deleted_at IS NULL
                ORDER BY pt.post_id, t.path, t.id
                """,
            arguments: [String(decoding: try JSONEncoder().encode(noteIDs), as: UTF8.self)])
        for row in rows {
            answer[row["worn_by"], default: []].append(try Tag(row: row))
        }
        return answer
    }

    /// **Live tag rows by id** (VX-1038): the tags a gathering's rule names,
    /// for the pure placing-tags rule's subtree match (`NotePlacingTags`).
    /// Missing and tombstoned ids are simply absent (a dead term matches
    /// nothing). ∝ the ids named.
    public static func liveTags(_ db: Database, ids: [String]) throws -> [Tag] {
        guard !ids.isEmpty else { return [] }
        return try Tag.fetchAll(
            db,
            sql: """
                SELECT t.* FROM json_each(?) j
                JOIN tag t ON t.id = j.value AND t.deleted_at IS NULL
                ORDER BY t.path, t.id
                """,
            arguments: [String(decoding: try JSONEncoder().encode(ids), as: UTF8.self)])
    }

    /// **Where a tag's use count stops counting** (the VX-1036 ladder's R1-2 —
    /// PROVISIONAL P-1036-L1-1; the alternative is her ruling that full counts
    /// at a field's opening are admissible). A suggest list needs "most used
    /// first", not the exact tally of a tag worn by thousands: past this many
    /// live wearers a tag reads as this many, so its count costs at most this
    /// many probes however large the library grows.
    public static let tagUseCountSaturation = 50

    /// **How many live notes wear each tag of a wing** (VX-576 — "tag pickers
    /// list most-used first", the rider seated in VX-1036 batch 2): the
    /// suggest brain's order key. Direct applications on live notes (archived
    /// notes count — still worn); a tag no live note wears is absent (0).
    /// Read ONCE when a tag field opens, never inside a held observation.
    ///
    /// **SATURATING, and driven from the TAGS** (the VX-1036 ladder's R1-2): a
    /// count stops at `cap` (`tagUseCountSaturation`), so the most-used order
    /// is exact up to it and the saturated tags tie (the suggest brain keeps
    /// the path order among ties). The wing's live tags drive — the vocabulary,
    /// author-scale metadata (`allTags`' posture) — and each probes its own
    /// LIVE applications (`CROSS JOIN`, the VX-654 lesson: the application
    /// drives, the note is probed by its key), at most `cap` of them. The
    /// first form drove from `post_tag` and filtered on the tag's wing; Home's
    /// scope (`wing_id = '' OR … NOT IN …`) is unindexable, so it SCANNED every
    /// live application in the store at each field's opening.
    ///
    /// **`INDEXED BY uq_post_tag_live`** (the ladder's round 2, R2-1): the
    /// probe names the LIVE partial index, which holds the live applications
    /// alone. Left to itself the stats-free planner (the store never runs
    /// `ANALYZE`) took `idx_post_tag_tag(tag_id)` — NOT partial — and walked
    /// every application ever written for the tag, tombstones included (every
    /// un-tag and every note deletion's cascade leaves one, and none is ever
    /// cleaned), until it found `cap` live ones: ∝ the tag's whole history.
    /// Legal because the probe's own `pt.deleted_at IS NULL` is the partial
    /// index's predicate (`LibraryPaging` names its indexes the same way).
    /// P1: ∝ the wing's vocabulary × `cap` LIVE applications, never the
    /// library's applications and never their history (pinned:
    /// `TagUseCountsP1Tests`).
    public static func tagUseCounts(
        _ db: Database, wingID: String, saturatingAt cap: Int = tagUseCountSaturation
    ) throws -> [String: Int] {
        let scope = wingScope(column: "t.wing_id", wingID: wingID)
        // `LIMIT ?` comes first in the statement's text, so its argument leads.
        let arguments: [(any DatabaseValueConvertible)?] = [max(0, cap)] + scope.arguments
        var answer: [String: Int] = [:]
        for row in try Row.fetchAll(
            db,
            sql: """
                SELECT t.id AS tag_id, (
                    SELECT COUNT(*) FROM (
                        SELECT 1 FROM post_tag pt INDEXED BY uq_post_tag_live
                        CROSS JOIN container c ON c.id = pt.post_id AND c.deleted_at IS NULL
                        WHERE pt.tag_id = t.id AND pt.deleted_at IS NULL
                        LIMIT ?)
                ) AS uses
                FROM tag t
                WHERE t.deleted_at IS NULL AND \(scope.sql)
                """,
            arguments: StatementArguments(arguments)) {
            let uses: Int = row["uses"]
            if uses > 0 { answer[row["tag_id"]] = uses }
        }
        return answer
    }

    /// **The live tags at exactly one PATH** (VX-827 U2 — VX-810): in ONE wing
    /// as surfaces read it, or, `wingID` nil, in every wing. VX-892: the wings
    /// compare through THE dangling-wing rule (`effectiveWingID` — a dead wing,
    /// or a wing id no row carries at all, is Home's, as Home lists its notes),
    /// the requested wing included. One `uq_tag_path_live(wing_id, path)` probe
    /// per wing id that qualifies — a live wing: itself alone; Home and the
    /// every-wing form: the DISTINCT wing ids live tags carry, found by a loose
    /// index scan over the same index (one seek per distinct id) — so ∝ the
    /// wings, shelf-scale, never the vocabulary. Ordered by id.
    public static func liveTagIDs(_ db: Database, path: String, wingID: String?) throws -> [String] {
        let liveWingIDs = Set(try String.fetchAll(db, sql: "SELECT id FROM wing WHERE deleted_at IS NULL"))
        let wings: [String]
        switch wingID.map({ effectiveWingID($0, liveWingIDs: liveWingIDs) }) {
        case let wing? where !wing.isEmpty:
            wings = [wing]
        case let wanted:
            let carried = try liveTagWingIDs(db)
            wings = wanted == nil ? carried : carried.filter { effectiveWingID($0, liveWingIDs: liveWingIDs).isEmpty }
        }
        return try String.fetchAll(
            db,
            sql: """
                SELECT t.id FROM json_each(?) w
                CROSS JOIN tag t ON t.wing_id = w.value AND t.path = ? AND t.deleted_at IS NULL
                ORDER BY t.id
                """,
            arguments: [String(decoding: try JSONEncoder().encode(wings), as: UTF8.self), path])
    }

    /// The DISTINCT wing ids live tags carry, `''` included when Home holds
    /// one — a LOOSE INDEX SCAN over `uq_tag_path_live(wing_id, path)`: each
    /// step one `ORDER BY wing_id LIMIT 1` seek past the last id found (the
    /// first from `>= ''`, which every `TEXT NOT NULL` id satisfies — a seek,
    /// never a walk; the partial index covers exactly the live rows), so the
    /// read costs one seek
    /// per distinct wing id — ∝ the wings, never the vocabulary. It finds the
    /// ids no `wing` row carries (a tag that landed ahead of its wing's row),
    /// which the `wing` table cannot enumerate.
    static func liveTagWingIDs(_ db: Database) throws -> [String] {
        try String.fetchAll(db, sql: """
            WITH RECURSIVE carried(id) AS (
                SELECT (SELECT t.wing_id FROM tag t WHERE t.deleted_at IS NULL AND t.wing_id >= ''
                        ORDER BY t.wing_id LIMIT 1)
                UNION ALL
                SELECT (SELECT t.wing_id FROM tag t
                        WHERE t.deleted_at IS NULL AND t.wing_id > carried.id
                        ORDER BY t.wing_id LIMIT 1)
                FROM carried WHERE carried.id IS NOT NULL
            )
            SELECT id FROM carried WHERE id IS NOT NULL
            """)
    }

    /// One block's live applied tags (Phase 11, A8 — `postTags`' block
    /// twin; block tags primarily serve the pool, AppSpec §7).
    public static func blockTags(_ db: Database, blockID: String) throws -> [Tag] {
        try Tag.fetchAll(
            db,
            sql: """
                SELECT t.* FROM tag t
                JOIN block_tag bt ON bt.tag_id = t.id AND bt.deleted_at IS NULL
                WHERE bt.block_id = ? AND t.deleted_at IS NULL
                ORDER BY t.path
                """,
            arguments: [blockID])
    }

    public static func everythingTagged(
        _ db: Database, tagID: String, includeSubtree: Bool = false
    ) throws -> TaggedItems {
        // A copy a sync fold retired finds its survivor's wearers.
        let tagID = try tagIDReadThroughFolds(db, tagID)
        let tagCondition: String
        var arguments: [(any DatabaseValueConvertible)?]
        if includeSubtree {
            guard let root = try Tag.fetchOne(db, key: tagID), root.deletedAt == nil else {
                return TaggedItems(postIDs: [], blockIDs: [])
            }
            // 13i-d U5 (F-U5-2): the root's wing's subtree only.
            tagCondition = """
                app.tag_id IN (SELECT id FROM tag
                                WHERE deleted_at IS NULL
                                  AND (id = ? OR (wing_id = ?
                                       AND substr(path, 1, length(?) + 1) = ? || '/')))
                """
            arguments = [tagID, root.wingId, root.path, root.path]
        } else {
            tagCondition = "app.tag_id = ?"
            arguments = [tagID]
        }
        let postIDs = try String.fetchAll(
            db,
            sql: """
                SELECT DISTINCT c.id FROM post_tag app
                JOIN container c ON c.id = app.post_id AND c.deleted_at IS NULL
                WHERE app.deleted_at IS NULL AND \(tagCondition)
                ORDER BY c.id
                """,
            arguments: StatementArguments(arguments))
        let blockIDs = try String.fetchAll(
            db,
            sql: """
                SELECT DISTINCT b.id FROM block_tag app
                JOIN block b ON b.id = app.block_id AND b.deleted_at IS NULL
                WHERE app.deleted_at IS NULL AND \(tagCondition)
                ORDER BY b.id
                """,
            arguments: StatementArguments(arguments))
        return TaggedItems(postIDs: postIDs, blockIDs: blockIDs)
    }

    /// Whether a tag is LIVE in a wing (13i-b, the morning sitting's spawn
    /// ruling): the spawn door derives an auto-tag only from a rule's sole
    /// tag, and a dead or foreign-wing reference must never become an
    /// outflow (U1's `applyAutoTag` would no-op it silently forever). A copy
    /// a sync fold retired is live here when its survivor is:
    /// `applyAutoTag` applies the survivor.
    public static func tagIsLive(_ db: Database, id: String, wingID: String) throws -> Bool {
        let id = try tagIDReadThroughFolds(db, id)
        return try Bool.fetchOne(
            db,
            sql: """
                SELECT EXISTS(SELECT 1 FROM tag
                  WHERE id = ? AND wing_id = ? AND deleted_at IS NULL)
                """,
            arguments: [id, wingID]) ?? false
    }
}
