import Foundation
import GRDB

// Timeline and library listings (AppSpec §10 the two sort stamps, §12
// timeline view; CoreDescription pillar 7 — sane sorting). Timeline pages
// are keyset-paginated: never OFFSET over the corpus (P1 — a page costs the
// page, wherever it sits).
extension Queries {
    /// One post in a timeline or library listing.
    public struct TimelineItem: Equatable, Sendable {
        public let postID: String
        public let title: String?
        public let entryDate: String?
        /// The note's stored `created_at` stamp — carried ONLY so
        /// `displayTitle` can fall back to the day it was written (13g batch
        /// 7, R6-3). Optional with a nil default so every existing caller
        /// (tests included) compiles unchanged and degrades to exactly the
        /// entry-date-else-"Untitled" behaviour it had before.
        public let createdAt: String?
        /// The value of the ordering stamp for this row — feeds the next
        /// page's cursor.
        public let stamp: String
        /// **The note's `container.profile`, raw** (13u3 UNIT B — item 4's
        /// journal split: a daily entry's card stays date-led because its
        /// date IS its identity). Carried by the listings whose rows draw a
        /// CARD (the Pool's); nil-defaulted, so every other listing and every
        /// existing caller is unchanged and simply has no opinion.
        public let profile: String?
        /// **The wing the note lives in, as surfaces read it** (a dangling
        /// pointer is Home's) — set only by a read over the All Wings
        /// Library's span (`WingSpan.allWings`), whose rows each wear their
        /// wing's colour; nil on every one-wing read.
        public let wingID: String?

        public init(
            postID: String, title: String?, entryDate: String?,
            createdAt: String? = nil, stamp: String, profile: String? = nil,
            wingID: String? = nil
        ) {
            self.postID = postID
            self.title = title
            self.entryDate = entryDate
            self.createdAt = createdAt
            self.stamp = stamp
            self.profile = profile
            self.wingID = wingID
        }

        /// Is this note a DAILY ENTRY? (`profile='journal'` — the mint's own
        /// marker, never "it has a date".)
        public var isJournalEntry: Bool { profile == Profile.journal.rawValue }

        /// What this note is CALLED on screen (13g batch 7, R6-3) — the one
        /// brain, asked lazily so a listing pays only for the rows it draws
        /// (the stamp parse is per rendered row, never per fetched row).
        public var displayTitle: String {
            DisplayTitle.note(title: title, entryDate: entryDate, createdAt: createdAt)
        }
    }

    /// What a timeline is keyed on. Posts missing the chosen stamp are not
    /// on that timeline (an undated post is not on the entry-date timeline;
    /// a never-revised post is not on the by-revision timeline) — the
    /// `library` listing below is the show-everything surface.
    public enum TimelineOrder: Sendable {
        case entryDate
        case lastTouched
        case lastMajorRevision

        var column: String {
            switch self {
            case .entryDate: "entry_date"
            case .lastTouched: "last_touched_at"
            case .lastMajorRevision: "last_major_revision_at"
            }
        }
    }

    /// One viewport-sized page of the timeline, keyset-paginated: pass the
    /// previous page's last item to get the next page. Live, non-archived
    /// posts only. Sort key is `(stamp, id)` — the row-value comparison
    /// makes every page an indexed seek, flat in corpus size (P1).
    ///
    /// `wingID`: one wing's notes (`wingScope` — Home also lists a dangling
    /// wing's), the Timeline's lenses passing the wing she stands in
    /// (VX-1188); nil = every wing, the shipped store-wide answer. The wing is
    /// a residual filter on the stamp's index walk (no `container` wing index
    /// exists), so a page walks the other wings' rows between its own.
    ///
    /// `wings`: the same over a SPAN (`WingSpan` — the All Wings Library's
    /// Timeline); on the All Wings Library's span each row says its wing
    /// (`TimelineItem.wingID`). Given, it stands in for `wingID`.
    public static func timelinePage(
        _ db: Database,
        order: TimelineOrder,
        direction: SortDirection = .desc,
        after last: TimelineItem? = nil,
        limit: Int = 50,
        wingID: String? = nil,
        wings: WingSpan? = nil
    ) throws -> [TimelineItem] {
        let column = order.column
        let dir = direction == .desc ? "DESC" : "ASC"
        let comparator = direction == .desc ? "<" : ">"
        let span = wings ?? wingID.map(WingSpan.one)
        var sql = """
            SELECT id AS post_id, title AS title, entry_date AS entry_date,
                   created_at AS created_at, \(column) AS stamp\(timelineWingColumn(span))
            FROM container
            WHERE kind = 'post' AND deleted_at IS NULL AND archived_at IS NULL
              AND \(column) IS NOT NULL
            """
        var arguments: [(any DatabaseValueConvertible)?] = []
        if let span {
            let scope = wingScope(column: "wing_id", span: span)
            sql += " AND \(scope.sql)"
            arguments += scope.arguments
        }
        if let last {
            sql += " AND (\(column), id) \(comparator) (?, ?)"
            arguments.append(contentsOf: [last.stamp, last.postID])
        }
        sql += " ORDER BY \(column) \(dir), id \(dir) LIMIT ?"
        arguments.append(limit)
        return try Row.fetchAll(db, sql: sql, arguments: StatementArguments(arguments))
            .map(timelineItem)
    }

    /// The library sort vocabulary: like `TimelineOrder` but total — rows
    /// missing the stamp fall back to `created_at` (never NULL), so a
    /// freshly created, never-touched post still shows up (PROVISIONAL,
    /// phase closeout).
    ///
    /// **String-backed since 18h batch 1** (her row 10 — *"i need to be able
    /// to sort the library by time"*): the Library's `sort ▾` remembers her
    /// choice in local UI state, and a raw value is what a remembered enum
    /// needs (`SortDirection`'s own shape, beside it). The raw values are the
    /// columns' own names, so a stored preference reads as what it means.
    public enum LibrarySort: String, Sendable {
        case entryDate = "entry_date"
        case createdAt = "created_at"
        case lastTouched = "last_touched"
        case lastMajorRevision = "last_major_revision"
        /// **A–Z on the DISPLAYED name** (18h batch 1) — the one sort that is
        /// not a stamp, and it belongs here because the alternative is a
        /// second listing query (review focus F-5).
        ///
        /// **It is `searchCatalog`'s alone** (the ladder's R1-16):
        /// `Queries.library` refuses it by precondition, because that listing
        /// reports its ordering value as `TimelineItem.stamp` and a name is
        /// not a stamp. See `library`'s own doc.
        ///
        /// It orders by `DisplayTitle.note`'s own fallback chain (stored
        /// title → the stated day → the mint) written as SQL, so an untitled
        /// note sorts under the date it shows rather than collapsing to the
        /// top as a NULL. `NULLIF(title, '')` is the same "absent means blank
        /// too" rule `DisplayTitle.isAbsent` applies in Swift.
        ///
        /// **ONE CORNER, NAMED** (the 18h ladder, R1-10 — this doc used to
        /// claim it orders by what she is looking at *"never the raw
        /// column"*, and at one boundary that was false): the THIRD link
        /// sorts by the stored `created_at` INSTANT, while `DisplayTitle`'s
        /// third link is `day(fromStamp:)` — the LOCAL calendar day of that
        /// instant, local on purpose so both halves of the chain mean the
        /// same KIND of day. Inside the created-at group the two agree (the
        /// local-day map is monotone in the instant); ACROSS the groups they
        /// can invert. In UTC−5 an untitled, undated note created
        /// `2026-03-05T02:00:00.000Z` DISPLAYS `2026-03-04` but sorts at
        /// `2026-03-05T02…`, which is greater than a neighbour whose
        /// `entry_date` is `2026-03-05` — so A–Z lists *2026-03-05* above
        /// *2026-03-04*. It needs an untitled, undated note created inside
        /// the offset window of midnight, beside an entry-dated neighbour on
        /// the boundary day.
        ///
        /// **The available fix, recorded rather than taken:**
        /// `date(created_at, 'localtime')` as the third link — measured
        /// byte-identical to the displayed name on this store's stamp format
        /// (`sqlite3` 3.51: under `TZ=America/New_York` the instant above
        /// answers `2026-03-04`; under `TZ=UTC`, `2026-03-05`). It was NOT
        /// taken because it makes the ORDER depend on the process's time zone
        /// per row and inherits the `Calendar.current`-vs-Gregorian mismatch
        /// `JournalDay` carries — a real cost for a corner this narrow.
        /// `substr(created_at, 1, 10)` is NOT the fix: a UTC slice is exactly
        /// what `DisplayTitle.day(fromStamp:)`'s own doc rejects, and the
        /// inversion survives it.
        ///
        /// **AND "case-insensitively" MEANS ASCII** (the 18h ladder's R3-7 —
        /// the accepted shape, named rather than implied). `COLLATE NOCASE`
        /// folds `A–Z` only: measured in `sqlite3` 3.51, `ORDER BY x COLLATE
        /// NOCASE` over *apple · Apple · Zoe · Émile · émile* puts every
        /// accent-initial title after every ASCII one, and `É`/`é` land
        /// adjacent by code-point luck rather than by folding. SQLite has no
        /// built-in locale collation, and the alternative — sorting in Swift
        /// — re-opens the "cost ∝ what the query returned" trade this letter
        /// just settled, so the ASCII fold is the shape, not an oversight.
        /// The `.title` pins exercise ASCII, so they are true of what they
        /// test; this clause is what the word covers.
        case title

        var expression: String {
            switch self {
            case .entryDate: "COALESCE(entry_date, created_at)"
            case .createdAt: "created_at"
            case .lastTouched: "COALESCE(last_touched_at, created_at)"
            case .lastMajorRevision: "COALESCE(last_major_revision_at, created_at)"
            case .title: "COALESCE(NULLIF(title, ''), entry_date, created_at) COLLATE NOCASE"
            }
        }
    }

    /// The library (folder view, post pickers): live, non-archived posts,
    /// totally ordered. `limit: nil` fetches the whole listing — legal for
    /// one-shot callers (pickers, export) and inherently ∝ the number of
    /// posts. **A held observation must pass a limit** (see
    /// `AppDatabase.observe` — a standing fetch re-runs at write rate, so
    /// its own cost must be viewport-shaped, P1/P3). Even limited, the sort
    /// expression is a COALESCE (un-indexable), so SQLite runs a top-N scan
    /// over the *container* table: cost ∝ post count, never corpus text
    /// size — asserted by benchmark.
    ///
    /// **PRECONDITION: `sort` is not `.title`** (the 18h ladder, R1-16). This
    /// listing puts the ordering value in `TimelineItem.stamp`, a field
    /// documented as *"the value of the ordering stamp for this row — feeds
    /// the next page's cursor"* and read by faces that parse it as a date
    /// (`BlockHistoryFace.stampText`). `.title` would put a NAME there. No
    /// caller does it today — every one passes `.lastTouched` — and the
    /// faces fail safe (an unparseable stamp renders nothing rather than raw
    /// text), which is what kept this a latent trap rather than a bug; the
    /// trap is that a later batch adopts the reachable spelling innocently.
    /// The A–Z order's home is `searchCatalog`, which carries no `stamp`.
    ///
    /// A precondition and not a graceful fallback on purpose: silently
    /// re-ordering a listing the caller asked for in release would be a
    /// quieter lie than the one being closed.
    ///
    /// `wingID` (13i-d U5, additive — §9's total isolation): one wing's notes
    /// (`wingScope` — Home also lists a dangling wing's). nil = every wing,
    /// byte-identical for every existing caller (the phone's among them).
    /// `wings`: the same over a span (the All Wings Library's Timeline); on
    /// its span each row says its wing. Given, it stands in for `wingID`.
    public static func library(
        _ db: Database,
        sort: LibrarySort = .lastTouched,
        direction: SortDirection = .desc,
        limit: Int? = nil,
        profile: Profile? = nil,
        wingID: String? = nil,
        wings: WingSpan? = nil
    ) throws -> [TimelineItem] {
        precondition(
            sort != .title,
            "Queries.library orders by a STAMP — its rows carry that value in "
                + "TimelineItem.stamp, which faces parse as a date. For an A–Z "
                + "listing use Queries.searchCatalog(sort: .title), which has no stamp.")
        let dir = direction == .desc ? "DESC" : "ASC"
        let span = wings ?? wingID.map(WingSpan.one)
        var arguments: [(any DatabaseValueConvertible)?] = []
        var sql = """
            SELECT id AS post_id, title AS title, entry_date AS entry_date,
                   created_at AS created_at, \(sort.expression) AS stamp\(timelineWingColumn(span))
            FROM container
            WHERE kind = 'post' AND deleted_at IS NULL AND archived_at IS NULL
            """
        // Profile-scoped listing (Phase 8: the journal surface lists
        // journal-profile entries). The profile is a UI lens over one
        // container table — never a separate data model (CoreDescription
        // pillar 8).
        if let profile {
            sql += " AND profile = ?"
            arguments.append(profile.rawValue)
        }
        if let span {
            let scope = wingScope(column: "wing_id", span: span)
            sql += " AND \(scope.sql)"
            arguments += scope.arguments
        }
        sql += " ORDER BY \(sort.expression) \(dir), id \(dir)"
        if let limit {
            sql += " LIMIT ?"
            arguments.append(limit)
        }
        return try Row.fetchAll(db, sql: sql, arguments: StatementArguments(arguments))
            .map(timelineItem)
    }

    /// THE notebook rule's canonical entry for a calendar day (Phase 9b
    /// review round 2, NIT 5 — one implementation, shared): the live
    /// journal-profile entry the day opens to, preferring **unarchived
    /// first, then earliest `(created_at, id)`** — deterministic on every
    /// device. `createOrOpenJournalEntry` opens through this (the retired
    /// bridge's duplicate-day landings targeted it too); anything else that
    /// must agree on
    /// "the day's entry" uses this, never a re-typed ORDER BY.
    ///
    /// **THE JOURNAL'S WING's day** (13i-d U5 read HOME — the daily Journal
    /// was Home-only, #169(b); VX-435 — the VX-805 run — made it movable to
    /// any wing, so the lookup reads the wing the caller names: the live
    /// daily Journal's, else the wing the author is standing in —
    /// `Operations.journalEntryWing`). `wingScope` reads it as surfaces do (a
    /// dangling wing reads as Home), so ⌘J pressed anywhere opens the entry
    /// that lives beside the Journal, and a daily entry the author MOVED to
    /// another wing is no longer the day's (that wing is another library;
    /// the next press makes the Journal's wing's). Non-daily journal-trait
    /// books never wear this shape (they mint `.generic` posts — the Stage B
    /// BLOCKER's rule), so no other wing can hold a "day's entry" for this
    /// door to find. `wingID` '' means Home; the entry road passes the live
    /// Journal's effective wing (Operations+Container). The default serves
    /// Home-only test fixtures; a new product caller must pass the Journal's
    /// wing, never omit it.
    ///
    /// **THE DAY'S FIRST ENTRY IS THE JOURNAL'S** (VX-797 — the VX-805 run;
    /// her ruling: "⌘J keeps open-today and opens the day's FIRST entry", and
    /// several entries a day are legal since the Journal's New Entry mints
    /// fresh). Two tiers, the same order in each:
    /// 1. the day-shaped LIVE MEMBERS (`status = 'member'`, a live row) of
    ///    THE daily Journal (`dailyJournalBookID` — archived is live). A
    ///    day-dated journal-shaped note may be a COPY, not an entry (a dated
    ///    entry's duplicate copies its day verbatim; the cross-run seam with
    ///    vx-809), and a copy lands bookless — so it never outranks the day's
    ///    filed entry, and ⌘J never files it;
    /// 2. only when the Journal holds no member that day, the notebook SHAPE
    ///    alone (the rule as it always read) — so a day whose entry could not
    ///    be filed (a finished or full Journal, a filing that bells) re-opens
    ///    THAT entry on every press rather than minting a stray per press,
    ///    and the shelving's repair still files it once the Journal can take
    ///    it; and a member she REMOVED opens again only when no member is
    ///    left, never re-filed (the pair stays decided).
    /// PROVISIONAL P-805-C1 (the record's Unit C): the live-over-archived
    /// tier is kept inside "first" (round 1's reason — open the entry the
    /// day's page shows); the fallback keeps the precedents above.
    /// P1: both tiers walk the day's rows through `idx_container_entry_date`,
    /// the member test one `idx_reading_post_post` probe per row.
    public static func canonicalJournalEntry(
        _ db: Database, day: String, wingID: String = ""
    ) throws -> Container? {
        let scope = wingScope(column: "c.wing_id", wingID: wingID)
        let dayShape = """
            c.kind = 'post' AND c.profile = 'journal'
              AND c.entry_date = ? AND c.deleted_at IS NULL AND \(scope.sql)
            """
        let first = "ORDER BY (c.archived_at IS NOT NULL) ASC, c.created_at ASC, c.id ASC LIMIT 1"
        if let journalID = try dailyJournalBookID(db),
           let member = try Container.fetchOne(
               db,
               sql: """
                   SELECT c.* FROM container c
                   WHERE \(dayShape)
                     AND EXISTS (
                       SELECT 1 FROM reading_post rp
                       WHERE rp.post_id = c.id AND rp.reading_id = ?
                         AND rp.status = 'member' AND rp.deleted_at IS NULL)
                   \(first)
                   """,
               arguments: StatementArguments([day] + scope.arguments + [journalID])) {
            return member
        }
        return try Container.fetchOne(
            db,
            sql: "SELECT c.* FROM container c WHERE \(dayShape) \(first)",
            arguments: StatementArguments([day] + scope.arguments))
    }

    /// Where "kept, out of view" things are found again (review finding —
    /// without this listing, `unarchiveContainer` would be unreachable
    /// through the read layer): live but archived posts, most recently
    /// archived first. The recovery surface behind ratify item 7; its view
    /// arrives with Phases 10–11.
    /// `limit` (review round 1): a held observation must bound its
    /// standing fetch — archives accumulate over years. One-shot callers omit.
    ///
    /// **VERSION HISTORY IS NEVER AN ARCHIVED NOTE** (the post-13l polish
    /// round, ledger row 8 — the architect's V1 classifier, built here as the
    /// EXCLUSION before the versions themselves exist).
    ///
    /// A saved version of a note is a full copy that is born archived, and
    /// its ONE home is that note's own Versions listing: a note with fifteen
    /// saved moments would otherwise drown the genuinely set-aside notes on
    /// the Archived surface — her own crowding worry, answered structurally
    /// rather than with a schema column.
    ///
    /// **The classifier needs no schema and no "version" attribute**, and it
    /// is a CONJUNCTION on purpose:
    ///
    /// - **born archived** — `archived_at = created_at`, both stamps written
    ///   by ONE clock call inside the save-a-version transaction. It is a
    ///   same-row birth fact, never a comparison across devices, so the
    ///   no-clock-trust doctrine is untouched and no CAS repair can rewrite
    ///   the pair into a different meaning;
    /// - **version-linked to a note that is still LIVE** — the `version_of`
    ///   edge `duplicateAsVersion` already mints, read exactly the way
    ///   `versionPeerPosts` reads it (posts are edges-only across
    ///   versions, I8, and edges are block-to-block, so the post link rides
    ///   the blocks).
    ///
    /// *(Batch 5 dropped the peer's `archived_at IS NULL` clause, because this
    /// fence and `Queries.noteVersions` must be exact COMPLEMENTS. With it,
    /// archiving a note that had saved versions pushed every one of them onto
    /// the Archived surface **while its own Versions pane still listed them**
    /// — double-listed, and her crowding worry reborn on the very surface it
    /// was answered for. An archived note is a WORK she set aside; its past
    /// is still its own.)*
    ///
    /// A note that was ever LIVE is never version history — a duplicate she
    /// made to work with is a first-class note at birth, and archiving it
    /// later makes it a set-aside WORK. That is precisely what the born-
    /// archived half tests, and why the two halves must both hold.
    ///
    /// The parameter defaults to TRUE because that is the product truth
    /// wherever archived notes are listed; a caller that wants the raw
    /// column (the core's own tombstone/archive pins) says so explicitly.
    ///
    /// `wingID` (13i-d U5, additive — her per-library Archived ruling,
    /// 2026-08-25: "will each library have an archived? that makes sense to
    /// me"): one wing's archived notes; nil = every wing (byte-identical).
    public static func archivedPosts(
        _ db: Database, limit: Int? = nil, excludingVersionHistory: Bool = true,
        wingID: String? = nil
    ) throws -> [TimelineItem] {
        // **ONE CLASSIFIER, READ — NEVER A SECOND COPY OF IT** (the ladder's
        // LR1-5). This fence used to be an inline near-copy of
        // `versionHistoryPredicate` that had drifted structurally from it, so
        // the two scopes could disagree about the same row — and LR1-1's fix
        // would have had to land twice. It now reads the one predicate, with
        // the peer bound to "any live note" instead of a named one.
        let versionFence = excludingVersionHistory
            ? "\n  AND NOT (\(versionHistoryPredicate(alias: "container", of: .anyLiveNote)))"
            : ""
        let scope = wingID.map { wingScope(column: "wing_id", wingID: $0) }
        let wingFence = scope.map { "\n  AND \($0.sql)" } ?? ""
        var sql = """
            SELECT id AS post_id, title AS title, entry_date AS entry_date,
                   created_at AS created_at, archived_at AS stamp
            FROM container
            WHERE kind = 'post' AND deleted_at IS NULL AND archived_at IS NOT NULL\(versionFence)\(wingFence)
            ORDER BY archived_at DESC, id DESC
            """
        var arguments: [(any DatabaseValueConvertible)?] = scope?.arguments ?? []
        if let limit {
            sql += " LIMIT ?"
            arguments.append(limit)
        }
        return try Row.fetchAll(db, sql: sql, arguments: StatementArguments(arguments))
            .map(timelineItem)
    }

    /// The deleted-posts recovery surface (Phase 10, additive —
    /// `restoreContainer`'s listing; the author decision 2026-07-05 that
    /// deleted posts must be recoverable finally gets its read side):
    /// tombstoned posts, newest deletion first. Soft-delete is the only
    /// delete (S2), so everything here is one restore away until GC.
    /// `limit` (review round 1): the tombstone listing grows forever under
    /// S2 — a held observation bounds it. One-shot callers omit.
    ///
    /// `now` (13j J1) is REQUIRED, and required is the point: the 30-day
    /// window is what "in the Trash" MEANS, so a caller must decide the clock
    /// rather than inherit a listing that quietly shows things she can no
    /// longer get back. Rows older than the window have left every surface;
    /// removing them is the purge, which is sync-shaped and designed
    /// separately (`TrashWindow`'s note).
    public static func deletedPosts(
        _ db: Database, now: Date, limit: Int? = nil
    ) throws -> [TimelineItem] {
        var sql = """
            SELECT id AS post_id, title AS title, entry_date AS entry_date,
                   created_at AS created_at, deleted_at AS stamp
            FROM container
            WHERE kind = 'post' AND deleted_at IS NOT NULL AND deleted_at >= ?
              AND NOT EXISTS (SELECT 1 FROM purge_intent pi
                WHERE pi.table_name = 'container' AND pi.row_id = container.id
                  AND (pi.deleted_at IS NULL OR pi.deleted_at >= container.deleted_at))
            ORDER BY deleted_at DESC, id DESC
            """
        var arguments: [(any DatabaseValueConvertible)?] = [TrashWindow.cutoffStamp(now: now)]
        if let limit {
            sql += " LIMIT ?"
            arguments.append(limit)
        }
        return try Row.fetchAll(db, sql: sql, arguments: StatementArguments(arguments))
            .map(timelineItem)
    }

    private static func timelineItem(_ row: Row) -> TimelineItem {
        TimelineItem(
            postID: row["post_id"],
            title: row["title"],
            entryDate: row["entry_date"],
            createdAt: row["created_at"],
            stamp: row["stamp"],
            // Only a statement over the All Wings Library's span selects it.
            wingID: row.hasColumn("wing") ? row["wing"] : nil)
    }

    /// The listing's wing column on the All Wings Library's span (each row's
    /// wing as surfaces read it); empty on every other read, whose text stays
    /// as shipped.
    private static func timelineWingColumn(_ span: WingSpan?) -> String {
        span?.isAllWings == true ? ", \(effectiveWingSQL("wing_id")) AS wing" : ""
    }
}
