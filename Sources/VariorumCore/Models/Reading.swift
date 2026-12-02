import Foundation
import GRDB

/// A book / chapter / on-demand collection: an ordered pointer list over
/// posts. Posts are non-exclusively pointed at — the deliberate asymmetry
/// with blocks that makes on-demand books work (OverallModel §2).
public struct Reading: VariorumRecord {
    public static let databaseTableName = "reading"

    public var id: String
    public var ownerId: String?
    public var name: String
    public var kind: ReadingKind
    /// 'journal' (the trait) | 'book' | 'collection' | 'daily' (THE daily
    /// Journal's marker) | 'daily_deleted' (dead rows only — her delete's
    /// mark) — informal vocabulary, deliberately un-CHECKed (unlike
    /// `Container.profile`); AppSpec §7.
    public var profile: String?
    public var sortField: SortField
    public var sortDir: SortDirection
    /// Section the book by a hierarchical tag root.
    public var groupingTagId: String?
    /// The v2 rule (`RuleGrammar`): a gathering's assembly and a living
    /// book's intake; NULL = no rule (AppSpec §7).
    public var querySpec: String?
    /// Extent constraint (e.g. a fixed-length journal).
    public var maxPosts: Int?
    /// The words-based extent TARGET (v1_11 — bounded-length notebooks,
    /// `notes/AppSpecDeltaArchive.md`'s 2026-07-17 author-intake delta, item
    /// (10)). Display/progress semantics only: never an
    /// add-time refusal (edits change word counts; membership can't
    /// enforce them). nil = unbounded.
    public var wordTarget: Int?
    /// Declared "done" — reversible. Since 13i this is FINISHED (sitting
    /// record §5: the assembly frozen, intake paused, text still editable).
    public var locked: Bool
    // ——— the 13i-a lockstep bundle (v1_18; sitting record §11) ———
    /// The wing this book lives on. '' = the virtual Home wing (R-13ia-2);
    /// books never span wings.
    public var wingId: String
    /// The shelf (Bookcase grouping). nil OR dangling = UNSHELVED (§19's
    /// ruling: unshelved books show at the top of All, in no shelf's solo).
    public var shelfId: String?
    /// Within-shelf hand position ("my order", §24): fractional index; nil =
    /// never placed — appends after every placed book. Starred floats first
    /// under ANY order; this column never encodes the star.
    public var shelfPosition: String?
    /// The one star (absorbs the old pin list, §7): floats the book to its
    /// shelf's top and joins the upper-left Starred section.
    public var starred: Bool
    /// The OWNED flag (§6; 13i-c's operations enforce; the §7 exclusivity
    /// repair converges races). Membership exclusivity, never containment.
    public var owned: Bool
    /// SEALED = Finished + text immutability (§5). The stamp is the
    /// exact-stamp key members' seals match for the unseal.
    public var sealedAt: Date?
    /// A gathering's hide-owned toggle (§6): nil = follow the global
    /// default (SHOW, badged); 0/1 explicit.
    public var hideOwned: Bool?
    /// The join dial (§4): how intake seats new matches. nil on gatherings.
    public var intakeSeating: IntakeSeating?
    /// RETIRED-AS-READ since 13i-c (R-13ic-1): the single-tag outflow the
    /// 13i-b build wrote. The column stays (synced, PLAIN; SQLite refuses to
    /// drop a column carrying a foreign key) and v1_20 carried every value
    /// into `autoTagIds`; NO production code reads it any more (pinned by
    /// `OutflowRetirementTests`).
    public var autoTagId: String?
    /// THE OUTFLOW (13i-c, R-13ic-1 — her ruling: "you should be able to
    /// choose if you want a, b, a but not b, tag c, whatever"): a CHOSEN,
    /// OPTIONAL SET of tags, independent of the intake rule, stored as a JSON
    /// array of tag ids (the rule's own shape — `query_spec` is a JSON tree of
    /// ids). NULL = no outflow. Read through `autoTagIDs`, never raw.
    public var autoTagIds: String?
    /// BOOK ARCHIVE (13i-e, R-13ie-1 — her ruling: "a book is a set of rules
    /// + ordering now so it makes sense to archive it"; v1_21): domain
    /// archive, kept-but-out-of-view — the `container.archived_at` class.
    /// Out of the Bookcase and listed under Archived; AUTO-ingestion paused
    /// while set (R-13ie-4 — explicit adds stay open); a gathering's
    /// assembly answers empty. KEEP-FOREVER framing: never a step toward
    /// deletion. Orthogonal to locked/sealed/deleted.
    public var archivedAt: Date?
    /// A GATHERING's LANES (VX-1085, v1_39 — L-1, R-1036-3…6): the ordered
    /// rule-made groups that partition what the gathering shows, as the
    /// canonical JSON `Domain/GatheringLanes` reads and writes (the
    /// declaration's doc in `Migrations.swift` is the canonical form). NULL =
    /// no lanes; malformed reads as no lanes. Read through `GatheringLanes`,
    /// never raw. Lanes are a gathering's only (R-1036-4): on a BOOK the value
    /// is kept as-dead — a bind leaves it on the row, the `query_spec`
    /// provenance precedent — and every reader keys on `kind`.
    public var lanes: String?
    public var createdAt: Date
    public var updatedAt: Date
    public var deletedAt: Date?
    public var syncVersion: Int

    public init(
        id: String,
        ownerId: String? = nil,
        name: String,
        kind: ReadingKind,
        profile: String? = nil,
        sortField: SortField = .manual,
        sortDir: SortDirection = .asc,
        groupingTagId: String? = nil,
        querySpec: String? = nil,
        maxPosts: Int? = nil,
        wordTarget: Int? = nil,
        locked: Bool = false,
        wingId: String = "",
        shelfId: String? = nil,
        shelfPosition: String? = nil,
        starred: Bool = false,
        owned: Bool = false,
        sealedAt: Date? = nil,
        hideOwned: Bool? = nil,
        intakeSeating: IntakeSeating? = nil,
        autoTagId: String? = nil,
        autoTagIds: String? = nil,
        archivedAt: Date? = nil,
        lanes: String? = nil,
        createdAt: Date,
        updatedAt: Date,
        deletedAt: Date? = nil,
        syncVersion: Int = 0
    ) {
        self.id = id
        self.ownerId = ownerId
        self.name = name
        self.kind = kind
        self.profile = profile
        self.sortField = sortField
        self.sortDir = sortDir
        self.groupingTagId = groupingTagId
        self.querySpec = querySpec
        self.maxPosts = maxPosts
        self.wordTarget = wordTarget
        self.locked = locked
        self.wingId = wingId
        self.shelfId = shelfId
        self.shelfPosition = shelfPosition
        self.starred = starred
        self.owned = owned
        self.sealedAt = sealedAt
        self.hideOwned = hideOwned
        self.intakeSeating = intakeSeating
        self.autoTagId = autoTagId
        self.autoTagIds = autoTagIds
        self.archivedAt = archivedAt
        self.lanes = lanes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
        self.syncVersion = syncVersion
    }

    public static let readingPosts = hasMany(ReadingPost.self)

    // MARK: - The outflow's codec (13i-c)

    /// The outflow, decoded: the tag ids in the order she chose them. A
    /// malformed value reads as NO outflow (fail closed — the standing
    /// per-consumer letter for a broken rule); dead ids are the READER's to
    /// skip (`applyAutoTag`'s liveness arm), never rewritten here.
    public var autoTagIDs: [String] { Self.decodeOutflow(autoTagIds) }

    public static func decodeOutflow(_ json: String?) -> [String] {
        guard let json, !json.isEmpty,
              let ids = try? JSONDecoder().decode([String].self, from: Data(json.utf8))
        else { return [] }
        return ids
    }

    /// The ONE encoder every writer uses: de-duplicated, order preserved,
    /// empty → NULL (no outflow is the absence of the column's value, never
    /// an empty array — one spelling, so no-op guards compare honestly).
    public static func encodeOutflow(_ ids: [String]) -> String? {
        var seen: Set<String> = []
        let unique = ids.filter { !$0.isEmpty && seen.insert($0).inserted }
        guard !unique.isEmpty else { return nil }
        let data = (try? JSONEncoder().encode(unique)) ?? Data("[]".utf8)
        return String(decoding: data, as: UTF8.self)
    }
}
