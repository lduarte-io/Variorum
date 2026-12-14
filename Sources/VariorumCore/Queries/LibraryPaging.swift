import Foundation
import GRDB

// **17y B1 item (k) — THE LIBRARY'S NOTES, PAGED.** Her report, verbatim: "the
// fact that the library only shows you the first 40 notes is completely
// unacceptable… we need an area in which people can scroll through ALL of
// their notes, that kind of access is literally what library is supposed to
// be." The Library asked `searchCatalog` for the 40 newest notes and stopped;
// this is the page read its infinite scroll walks instead — KEYSET pagination
// on each sort's own `(key, id)` (AppSpec §6: the sort key is always
// `(value, id)`), never OFFSET, never a raised cap: a page costs one bounded
// statement wherever it sits, and scrolling never re-reads what stands.
//
// THE INDEX STORY, sort by sort (the 17y B1 RECORD carries the measurements):
// - **edited** (`.lastTouched`, the default) rides `idx_container_touched`
//   (`(last_touched_at, id) WHERE deleted_at IS NULL`, AppSpec §7): the
//   listing's key is `COALESCE(last_touched_at, created_at)`, which no index
//   holds, so the page is TWO arms — the touched notes walked down the index
//   from the cursor (a seek, ∝ the page), and the never-touched notes (no
//   stamp: a note no block was ever written into) by their birth — merged to
//   one page. The second arm costs ∝ the never-touched notes, which are rare
//   by construction.
// - **created**, **date** and **title** have no index on their key (the
//   schema's three stamp indexes are `entry_date`, `last_touched_at` and
//   `last_major_revision_at`, and `date` is `COALESCE(entry_date,
//   created_at)` — most notes carry no `entry_date`): each page is ONE
//   statement whose cost is a bounded top-N pass over the live notes of the
//   wing — flat in the page's DEPTH (the keyset never skips rows the way
//   OFFSET does) and ∝ the note count, the same class the shipped first page
//   always paid on every keystroke. Measured, recorded, never a raised cap;
//   an index for them would be a schema event (§12), the author's.
extension Queries {
    /// **Where a notes listing stands**: the last row's sort-key value and id
    /// — the keyset a next page continues from.
    public struct CatalogCursor: Equatable, Hashable, Sendable {
        public let key: String
        public let id: String

        public init(key: String, id: String) {
            self.key = key
            self.id = id
        }
    }

    /// One page of the Library's notes: the hits, in the sort's order, and
    /// the cursor after the last one — nil when the listing has no more.
    public struct CatalogNotesPage: Equatable, Sendable {
        public let hits: [CatalogHit]
        public let next: CatalogCursor?
        /// **Each hit's sort key**, in the hits' order (VM-68, additive): the
        /// value the page's sort ordered it by — `LibrarySort.keyExpression`
        /// over its row, which the statement already selects for the cursor
        /// (the edited sort's two arms give `last_touched_at` or, never
        /// touched, `created_at` — the COALESCE, exactly). The phone's All
        /// interleaves its books by it (`Queries.library`'s `stamp`, the same
        /// value — pinned); `CatalogHit` carries no `last_major_revision_at`.
        public let keys: [String]

        public init(hits: [CatalogHit], next: CatalogCursor?, keys: [String] = []) {
            self.hits = hits
            self.next = next
            self.keys = keys
        }
    }

    /// **The next `limit` notes after `cursor`** (nil = from the top), under
    /// the Library's sort, direction, typed query and wing — exactly the
    /// notes, in exactly the order, that `searchCatalog`'s note arm lists
    /// uncapped (pinned: `LibraryPagingTests` walks every sort both ways and
    /// compares). One statement; it asks for ONE more row than it returns, so
    /// the page knows whether another follows without a counting statement.
    ///
    /// **`narrowing` — a `#tag` typed with no words** (VX-84a, the 13o
    /// follow-up run's D-1: a tag alone narrows the Library like a day does).
    /// The question's TEXT-LESS road, read through the ONE composer
    /// (`SearchComposer.listingNarrowing` — R-13o-8: this file composes its
    /// fragment, never re-derives the tag SQL): each arm DRIVES from the
    /// tag's applications (`CROSS JOIN` — a page costs ∝ the tag's notes,
    /// never a walk of the wing's notes in sort order hunting for tagged ones;
    /// the seam record's measurement) and keeps its own sort and keyset, so
    /// the sort door orders a tag's notes exactly as it orders the Library.
    /// The composer's conditions carry the archived facet (the shipped
    /// `archived_at IS NULL` is its living letter). nil is the shipped
    /// statement, byte for byte; a narrowing the road cannot serve (words, or
    /// no typed tag) FAILS CLOSED — an empty page, never the whole Library
    /// under a question it did not answer.
    ///
    /// **`poolLoose` — the Pool's LOOSE class only** (VM-68, the phone's
    /// Bookless door; false is the shipped statement, byte for byte — pinned
    /// against the frozen pre-VM-68 builder): each arm keeps the notes with no
    /// live-book home that no gathering shows (`poolLooseFilter`, the Mac's
    /// Pool's own two predicates from their one home), so the pages, walked,
    /// ARE `poolPosts`' rows in `poolPosts`' order under the edited sort
    /// (pinned). The page still walks the touched index from the cursor and
    /// stops when it fills: a re-read tests the notes it walks, never every
    /// note against every gathering (the floor: a wing holding fewer loose
    /// notes than a page is walked to its end).
    ///
    /// **`wings`** — the same page over a SPAN (`WingSpan`; the All Wings
    /// Library, R-1036-22): the wing predicate reads the span, a `#tag`
    /// narrowing names that path in every wing of it (R-1036-13), and on the
    /// All Wings Library's span each hit says its wing (`CatalogHit.wingID`,
    /// in the same statement). Given, it stands in for `wingID`; the Pool's
    /// loose class is one wing's and is never asked over a span.
    public static func catalogNotesPage(
        _ db: Database, query: String,
        sort: LibrarySort = .lastTouched, direction: SortDirection = .desc,
        after cursor: CatalogCursor? = nil, limit: Int, wingID: String? = nil,
        narrowing: SearchQuery? = nil, poolLoose: Bool = false, wings: WingSpan? = nil
    ) throws -> CatalogNotesPage {
        precondition(limit > 0, "a page holds at least one note")
        precondition(!(poolLoose && wings != nil), "the Pool's loose class is one wing's")
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let like = "%\(catalogLikeEscaped(trimmed))%"
        let span = wings ?? wingID.map(WingSpan.one)
        let scope = span.map { wingScope(column: "wing_id", span: $0) }
        let saysWing = span?.isAllWings == true
        let narrowed = try narrowing.flatMap { question in
            SearchComposer.listingNarrowing(
                question, kind: .notes, wings: span ?? .one(""),
                environment: try searchEnvironment(db))
        }
        if narrowing != nil, narrowed == nil { return CatalogNotesPage(hits: [], next: nil) }
        let pool = poolLoose ? try poolLooseFilter(db, wingID: wingID) : nil
        let sql = catalogNotesPageSQL(
            sort: sort, direction: direction, hasCursor: cursor != nil,
            wingScope: scope?.sql, narrowing: narrowed, poolLoose: pool?.sql, saysWing: saysWing)
        // Each arm binds: the narrowing's driver and conditions (when one
        // narrows), the Pool's rule arguments (when it is the loose class),
        // the query (3×), the wing's arguments, the cursor (key, id), its own
        // limit; the merged page binds the outer limit.
        func armArguments() -> [(any DatabaseValueConvertible)?] {
            var arguments: [(any DatabaseValueConvertible)?] = []
            if let narrowed {
                arguments += (narrowed.driverArguments + narrowed.conditionArguments)
                    .map { databaseValue($0) as (any DatabaseValueConvertible)? }
            }
            arguments += pool?.arguments ?? []
            arguments += [trimmed, like, like]
            arguments += scope?.arguments ?? []
            if let cursor { arguments += [cursor.key, cursor.id] }
            arguments.append(limit + 1)
            return arguments
        }
        var arguments = armArguments()
        if sort == .lastTouched {
            arguments += armArguments()
            arguments.append(limit + 1)
        }
        let rows = try Row.fetchAll(db, sql: sql, arguments: StatementArguments(arguments))
        let hits = rows.prefix(limit).map { row in
            CatalogHit(
                kind: .post, id: row["id"],
                title: DisplayTitle.note(
                    title: row["title"], entryDate: row["entry_date"],
                    createdAt: row["created_at"]),
                detail: row["entry_date"],
                storedTitle: DisplayTitle.isAbsent(row["title"]) ? nil : row["title"],
                createdAt: row["created_at"],
                lastTouchedAt: row["touched_at"],
                profile: row["profile"],
                // VX-84a: only the narrowed page selects the fact (the shipped
                // statement lists no archived note at all).
                isArchived: (row["archived"] as Bool?) ?? false,
                wingID: saysWing ? row["wing"] : nil)
        }
        let next: CatalogCursor? = rows.count > limit
            ? CatalogCursor(key: rows[limit - 1]["sort_key"], id: rows[limit - 1]["id"])
            : nil
        return CatalogNotesPage(
            hits: Array(hits), next: next,
            keys: rows.prefix(limit).map { $0["sort_key"] as String })
    }

    /// The page's statement — built in ONE place so the pins'
    /// `EXPLAIN QUERY PLAN` and step counts read the shipped text.
    ///
    /// `poolLoose` (VM-68): the Pool's loose predicate over `c`
    /// (`poolLooseFilter`), added to each arm's WHERE — the plain arm then
    /// names its table `c`. nil builds the shipped text, byte for byte.
    ///
    /// `saysWing` (the All Wings Library's span): each arm also selects the
    /// row's wing as surfaces read it, as `wing`; false builds the shipped
    /// text, byte for byte.
    static func catalogNotesPageSQL(
        sort: LibrarySort, direction: SortDirection, hasCursor: Bool, wingScope: String?,
        narrowing: SearchComposer.ListingNarrowing? = nil, poolLoose: String? = nil,
        saysWing: Bool = false
    ) -> String {
        let dir = direction == .desc ? "DESC" : "ASC"
        let comparison = direction == .desc ? "<" : ">"
        func arm(
            key: String, collation: String, extraWhere bare: String, index: String? = nil
        ) -> String {
            let extraWhere = bare + (poolLoose.map { "\n  AND \($0)" } ?? "")
            let alias = poolLoose == nil ? "" : " AS c"
            let cursor = hasCursor
                ? "\n  AND (\(key)\(collation), id) \(comparison) (?, ?)" : ""
            let wing = wingScope.map { "\n  AND \($0)" } ?? ""
            if let narrowing {
                let wingColumn = saysWing
                    ? "\n                           \(Queries.effectiveWingSQL("c.wing_id")) AS wing," : ""
                // VX-84a: DRIVEN from the tag's applications (the composer's
                // driver, CROSS JOIN keeps it the outer loop); the composer's
                // conditions say everything else — liveness, wing, the facet,
                // the filter half. No `INDEXED BY`: the sort index would make
                // the walk ∝ the wing's notes.
                return """
                    SELECT c.id AS id, c.title AS title, c.entry_date AS entry_date,
                           c.created_at AS created_at, c.profile AS profile,
                           COALESCE(c.last_touched_at, c.created_at) AS touched_at,
                           (c.archived_at IS NOT NULL) AS archived,\(wingColumn)
                           \(key) AS sort_key
                    FROM (\(narrowing.driver)) t
                    CROSS JOIN container c ON c.id = t.tagged_id
                    WHERE \(narrowing.conditions)\(extraWhere)
                      AND (? = '' OR COALESCE(title, '') LIKE ? ESCAPE '\\' OR COALESCE(entry_date, '') LIKE ? ESCAPE '\\')\(wing)\(cursor)
                    ORDER BY \(key)\(collation) \(dir), id \(dir)
                    LIMIT ?
                    """
            }
            let wingColumn = saysWing
                ? "\n                       \(Queries.effectiveWingSQL("wing_id")) AS wing," : ""
            return """
                SELECT id, title, entry_date, created_at, profile,
                       COALESCE(last_touched_at, created_at) AS touched_at,\(wingColumn)
                       \(key) AS sort_key
                FROM container\(alias)\(index.map { " INDEXED BY \($0)" } ?? "")
                WHERE kind = 'post' AND deleted_at IS NULL AND archived_at IS NULL\(extraWhere)
                  AND (? = '' OR COALESCE(title, '') LIKE ? ESCAPE '\\' OR COALESCE(entry_date, '') LIKE ? ESCAPE '\\')\(wing)\(cursor)
                ORDER BY \(key)\(collation) \(dir), id \(dir)
                LIMIT ?
                """
        }
        switch sort {
        case .lastTouched:
            // THE TWO ARMS (the index story above): touched notes down
            // `idx_container_touched`, never-touched ones by their birth.
            // `INDEXED BY` is the planner instruction this store needs: it
            // never runs `ANALYZE`, so with no `sqlite_stat1` the planner
            // prefers `idx_container_kind`'s equality and sorts every post
            // (measured: 22,729 VM steps for a 41-row page over 600 notes);
            // the timeline's own index answers the page from the cursor.
            let touched = arm(
                key: "last_touched_at", collation: "",
                extraWhere: " AND last_touched_at IS NOT NULL",
                index: "idx_container_touched")
            let untouched = arm(
                key: "created_at", collation: "",
                extraWhere: " AND last_touched_at IS NULL",
                index: "idx_container_touched")
            // (VX-84a: a narrowed page's arms carry no `INDEXED BY` — `arm`
            // returns the driven shape before the index is ever named.)
            return """
                SELECT * FROM (\(touched))
                UNION ALL
                SELECT * FROM (\(untouched))
                ORDER BY sort_key \(dir), id \(dir)
                LIMIT ?
                """
        case .entryDate, .createdAt, .lastMajorRevision, .title:
            return arm(key: sort.keyExpression, collation: sort.keyCollation, extraWhere: "")
        }
    }
}

extension Queries.LibrarySort {
    /// The sort's KEY without its collation (`expression` is the two
    /// together, for an `ORDER BY`); the cursor compares the key under the
    /// same collation the order uses.
    var keyExpression: String { keyExpression(over: nil) }

    /// **The same key over a container ALIAS** (VX-820 — the search answer
    /// sheet orders its groups by their HOME through the Library's own sort,
    /// R-819-2): `alias.column` for every column, so the one table of keys
    /// serves the catalog's bare `container` and the composer's `c`. nil is
    /// the bare form, byte for byte.
    func keyExpression(over alias: String?) -> String {
        let c = alias.map { "\($0)." } ?? ""
        switch self {
        case .entryDate: return "COALESCE(\(c)entry_date, \(c)created_at)"
        case .createdAt: return "\(c)created_at"
        case .lastTouched: return "COALESCE(\(c)last_touched_at, \(c)created_at)"
        case .lastMajorRevision: return "COALESCE(\(c)last_major_revision_at, \(c)created_at)"
        case .title: return "COALESCE(NULLIF(\(c)title, ''), \(c)entry_date, \(c)created_at)"
        }
    }

    /// **Whether the key compares case-folded** — the ONE truth of the sort's
    /// collation (the VX-819 ladder's F5): the statement's `keyCollation`
    /// below and the answer sheet's Swift placement of a worn-only note
    /// (`SearchOrder.foldsCase` → `SearchOrder.precedes`, which reproduces
    /// SQLite's `NOCASE`) both read it, so the database and the Swift merge
    /// can never fold differently. The title's key folds (A–Z with a–z); the
    /// stamps compare as stored text.
    var foldsCase: Bool { self == .title }

    /// The key's collation in SQL — `COLLATE NOCASE` exactly when the key
    /// folds case (`foldsCase`). Only NOCASE is spoken: a sort that ever
    /// wanted another collation must teach `SearchOrder.compareText` first.
    var keyCollation: String { foldsCase ? " COLLATE NOCASE" : "" }
}
