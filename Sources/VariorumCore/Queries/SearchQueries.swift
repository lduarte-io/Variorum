import Foundation
import GRDB

/// One search hit — a PASSAGE: the field that matched, where it lives, and
/// the words around the match (13o U1, the plan's item 5).
public struct SearchPassage: Equatable, Sendable, Identifiable {
    public enum Kind: String, Equatable, Sendable, CaseIterable {
        case take
        case takeLabel = "take_label"
        case blockName = "block_name"
        case comment
        case title
        case noteMeta = "note_meta"
        case book
        case chapter
        /// A nameless note WEARING the day the query names (R-13o-6) — a
        /// name-level hit with no index doc behind it.
        case wornDay = "worn_day"
        /// A SAVEPOINT's text (VX-72 — only under the commits facet): the
        /// words a take held when it was saved. `sourceID` is the commit,
        /// `blockID` its take's block; `isRenderedTake` says whether its TAKE
        /// renders (the landing's step rule, P-VX83-C4).
        case savepoint
    }

    /// "kind:sourceID" — stable across pages and rebuilds.
    public var id: String { "\(kind.rawValue):\(sourceID)" }
    public let kind: Kind
    /// The source row: a variant, block, comment, container or reading
    /// (section) id, by `kind`.
    public let sourceID: String
    public let family: SearchFamily
    /// The home note or pool (nil for a book or chapter hit).
    public let noteID: String?
    /// The block a take / label / name / comment hit lives on.
    public let blockID: String?
    /// The book a book or chapter hit names.
    public let readingID: String?
    /// The home's name as every surface shows it — `DisplayTitle`'s answer
    /// for a note or pool, the book's name for a book or chapter hit.
    public let homeTitle: String
    /// Any archived fact touches this hit (its own row, its block, its note,
    /// its book) — only ever true under the archived facet.
    public let isArchived: Bool
    /// A take that is its block's RENDERED take (`PostRender`'s rule).
    public let isRenderedTake: Bool
    /// The words around the match, matched runs flagged (empty for a worn-day
    /// hit — the whole name matched).
    public let snippet: [SearchSnippetSegment]
    /// A savepoint hit's moment — its commit's `created_at`, the store's ISO
    /// text (VX-72: the line says the day it was saved, P-VX83-C6). nil for
    /// every other kind.
    public let savedAt: String?
    /// **The name of the block the hit lives on** (VX-90 — her 13o idea,
    /// *"maybe it should say what block they're in?"*): `block.name`, the
    /// block's optional handle, for a take / label / name / comment hit (and
    /// a savepoint's take's block); nil when the block is unnamed or the hit
    /// lives on no block. Read off the row the hits already seek — zero plan
    /// cost (`SearchComposer.hits`' `block_handle`).
    public let blockName: String?
}

/// **A chapter the answer lists by its OWN row** (VX-1074 — her report: *"chapter
/// titles are not being found in search"*; they were found, and drawn as their
/// book). Read for the chapter hits a page names (`Queries.searchChapterHits`),
/// so the Books section can say the chapter — its name, the book it is in —
/// and its door can land the book's Outline at it.
public struct SearchChapterHit: Equatable, Sendable, Identifiable {
    public var id: String { sectionID }
    /// The `reading_section` row.
    public let sectionID: String
    /// The chapter's name, exactly as stored (never a snippet's cut).
    public let name: String
    /// The book it is in.
    public let readingID: String
    public let readingName: String
    /// Its book is archived (a chapter carries no archived fact of its own —
    /// the index's own reading, `d.kind = 'chapter' AND r.archived_at`).
    public let isArchived: Bool
    /// Its book's wing as surfaces read it — set only for the All Wings
    /// Library's Books section (`searchChapterHits(…saysWing:)`); nil else.
    public let wingID: String?

    public init(
        sectionID: String, name: String, readingID: String, readingName: String, isArchived: Bool,
        wingID: String? = nil
    ) {
        self.sectionID = sectionID
        self.name = name
        self.readingID = readingID
        self.readingName = readingName
        self.isArchived = isArchived
        self.wingID = wingID
    }
}

/// One page of passages and the road to the next (R-13o-9 — no capped
/// listing without a road to the rest).
public struct SearchPage: Equatable, Sendable {
    public let passages: [SearchPassage]
    /// nil when this page holds the last passage.
    public let next: SearchComposer.Cursor?
}

/// **One group of the answer sheet** (13o U2, Direction C): a home — a note,
/// or a scraps group — and its best passages.
public struct SearchGroup: Equatable, Sendable, Identifiable {
    public var id: String { homeID }
    public let homeID: String
    /// A scraps group (a pool container), not a note.
    public let isPool: Bool
    /// The home's name as every surface shows it (`DisplayTitle`).
    public let homeTitle: String
    /// A NOTE group's head as the catalog's own hit (nil for a scraps group).
    public let note: Queries.CatalogHit?
    /// The home itself is archived (only ever true under the facet).
    public let isArchived: Bool
    /// The group's best hit's score (nil for a worn-day-only group).
    public let bestScore: Double?
    /// Every hit of the group (its title hit included).
    public let hitCount: Int
    /// Its PASSAGES — the hits that are not the title ("N passages").
    public let lineCount: Int
    /// The group's name matched (a title hit, or the day a nameless note
    /// wears).
    public let titleMatched: Bool
    /// Its best passages, in rank order (at most the page's `perGroup`).
    public let lines: [SearchPassage]

    public init(
        homeID: String, isPool: Bool, homeTitle: String, note: Queries.CatalogHit?,
        isArchived: Bool, bestScore: Double?, hitCount: Int, lineCount: Int,
        titleMatched: Bool, lines: [SearchPassage]
    ) {
        self.homeID = homeID
        self.isPool = isPool
        self.homeTitle = homeTitle
        self.note = note
        self.isArchived = isArchived
        self.bestScore = bestScore
        self.hitCount = hitCount
        self.lineCount = lineCount
        self.titleMatched = titleMatched
        self.lines = lines
    }
}

/// One page of groups and the road to the next.
public struct SearchGroupPage: Equatable, Sendable {
    public let groups: [SearchGroup]
    /// nil when this page holds the last group.
    public let next: SearchComposer.GroupCursor?
}

/// **The band's numbers** (13o U2): what the whole question finds, per kind,
/// living and with the archived facet on.
public struct SearchCounts: Equatable, Sendable {
    public struct Kinds: Equatable, Sendable {
        /// Distinct books (a book's own name, or one of its chapters).
        public let books: Int
        /// Distinct notes (a hit inside, its title, or the day it wears).
        public let notes: Int
        /// The notes' non-title hits.
        public let passages: Int
        /// The scraps groups' non-title hits.
        public let scraps: Int
        /// The BLOCKS a text-less tag question names by their own (block-
        /// level) tags (VX-84a — the Blocks scope's listing under a tag
        /// alone); always 0 when the question has words (the passages and
        /// scraps above count those).
        public let blocks: Int
        /// The SAVEPOINTS the words find (VX-72 — under the commits facet
        /// only, P-VX83-C3: their own kind beside the living passages and
        /// scraps); always 0 off the facet.
        public let savepoints: Int

        public init(
            books: Int, notes: Int, passages: Int, scraps: Int, blocks: Int = 0, savepoints: Int = 0
        ) {
            self.books = books
            self.notes = notes
            self.passages = passages
            self.scraps = scraps
            self.blocks = blocks
            self.savepoints = savepoints
        }

        public var isEmpty: Bool {
            books == 0 && notes == 0 && passages == 0 && scraps == 0 && blocks == 0 && savepoints == 0
        }
    }

    /// The living corpus (the default).
    public let living: Kinds
    /// Living and archived (the facet on).
    public let all: Kinds
    /// Distinct places (notes, scraps groups, books) an ARCHIVED hit lands
    /// in — what the facet would add.
    public let archivedPlaces: Int

    public init(living: Kinds, all: Kinds, archivedPlaces: Int) {
        self.living = living
        self.all = all
        self.archivedPlaces = archivedPlaces
    }

    /// The numbers under a visibility.
    public func kinds(_ visibility: SearchVisibility) -> Kinds {
        visibility == .living ? living : all
    }

    /// **A tag alone's numbers kept to the ONE kind a facet lists** (VX-734,
    /// R-819-1's coherent extension): Notes the notes, Books the books,
    /// Blocks the blocks — and the archive's share of that kind alone (what
    /// the facet would add there). All is the whole. The text-less road
    /// searches no text, so passages, scraps and savepoints are 0 already.
    func keepingTheTagRoadsKind(of facet: SearchFacet) -> SearchCounts {
        func kept(_ k: Kinds) -> Kinds {
            switch facet {
            case .all: k
            case .notes: Kinds(books: 0, notes: k.notes, passages: 0, scraps: 0)
            case .books: Kinds(books: k.books, notes: 0, passages: 0, scraps: 0)
            case .blocks: Kinds(books: 0, notes: 0, passages: 0, scraps: 0, blocks: k.blocks)
            }
        }
        guard facet != .all else { return self }
        let living = kept(self.living), all = kept(self.all)
        return SearchCounts(
            living: living, all: all,
            archivedPlaces: (all.books - living.books) + (all.notes - living.notes) + (all.blocks - living.blocks))
    }
}

extension Queries {
    /// **THE SEARCH** (13o U1 — R-13o-2's bar: any words she ever wrote,
    /// findable from the place she would ask). `query` is the AST (R-13o-8 —
    /// `SearchQueryParser` reads the v1 grammar into it); `scope` is the wing
    /// (ALWAYS) and the library / a book / a note; `after` resumes a page.
    ///
    /// Ranked by bm25 × the kind's weight × the rendered-take boost
    /// (`SearchComposer`), keyset-paged on (score, doc id). The FIRST page
    /// (`after == nil`) also leads with the nameless notes WEARING the day
    /// the query names (`SearchQuery.wornDay`), confirmed by the one display
    /// brain (`DisplayTitle`).
    ///
    /// P1: the index does the text work; every other predicate is a seek per
    /// examined match; snippets are cut for the page rows only — cost ∝ the
    /// matches, never the corpus (pinned in `SearchP1Tests`). A query with no
    /// text the index can serve returns no passages (filter-only browsing is
    /// the Library's listing, not this road — PROVISIONAL P-13o-U1-7).
    public static func searchPassages(
        _ db: Database, query: SearchQuery, scope: SearchScope,
        after cursor: SearchComposer.Cursor? = nil, limit: Int = 50,
        calendar: Calendar = JournalDay.storeCalendar
    ) throws -> SearchPage {
        let environment = try searchEnvironment(db, scope: scope)
        var passages: [SearchPassage] = []
        if cursor == nil, let day = query.wornDay {
            passages += try wornDayPassages(
                db, query: query, scope: scope, day: day, calendar: calendar, environment: environment)
        }
        guard let statement = try SearchComposer.passages(
            query, scope: scope, after: cursor, limit: limit, environment: environment)
        else { return SearchPage(passages: passages, next: nil) }
        let rows = try Row.fetchAll(db, sql: statement.sql, arguments: arguments(statement.arguments))
        for row in rows {
            if let passage = passage(from: row, calendar: calendar) { passages.append(passage) }
        }
        let next: SearchComposer.Cursor? = rows.count == limit
            ? rows.last.map { SearchComposer.Cursor(score: $0["score"], docID: $0["doc_id"]) }
            : nil
        return SearchPage(passages: passages, next: next)
    }

    // MARK: - The answer sheet's groups (13o U2 — Direction C, R-13o-15)

    /// **One page of the answer sheet** — the matches grouped by their home
    /// (a note or a scraps group), the best-ranked groups first, each with
    /// its top `perGroup` passages (`SearchComposer.groups`). The FIRST page
    /// (`after == nil`) leads with the nameless notes WEARING the day the
    /// query names (R-13o-6), merged with their own group where they also
    /// have hits. Each NOTE group carries its head as the catalog's own hit
    /// (`CatalogHit` — the same display name, stamps and profile a Library
    /// row reads), read for the page's homes only.
    ///
    /// P1: one composer statement (∝ the matches) + one bounded read of the
    /// page's homes.
    ///
    /// **`order`** (VX-820 — her R-819-2): relevance is the page above, every
    /// line of it. A HOME order (`SearchOrder.home` — the Library's own sort
    /// over each group's note or scraps group) is the composer's home-ordered
    /// statement, keyset-paged on `(key, home id)`; the nameless notes the
    /// named day finds take their place IN that order rather than leading
    /// (`homeOrderedPage`).
    public static func searchGroups(
        _ db: Database, query: SearchQuery, scope: SearchScope,
        after cursor: SearchComposer.GroupCursor? = nil, limit: Int = 25, perGroup: Int = 3,
        order: SearchOrder = .relevance,
        calendar: Calendar = JournalDay.storeCalendar
    ) throws -> SearchGroupPage {
        let environment = try searchEnvironment(db, scope: scope)
        if order != .relevance {
            return try homeOrderedPage(
                db, query: query, scope: scope, after: cursor, limit: limit, perGroup: perGroup,
                order: order, calendar: calendar, environment: environment)
        }
        var worn: [SearchPassage] = []
        if cursor == nil, let day = query.wornDay {
            worn = try wornDayPassages(
                db, query: query, scope: scope, day: day, calendar: calendar, environment: environment)
        }
        var built: [FoldedGroup] = []
        var next: SearchComposer.GroupCursor?
        if let statement = try SearchComposer.groups(
            query, scope: scope, after: cursor, limit: limit, perGroup: perGroup, environment: environment) {
            built = try foldGroups(db, statement, keyed: false, calendar: calendar)
            if built.count == limit, let last = built.last, let best = last.best {
                next = SearchComposer.GroupCursor(best: best, homeID: last.homeID)
            }
        }
        // The worn day leads the first page; a worn note that also has hits
        // keeps ONE group, in the lead.
        let wornIDs = worn.compactMap(\.noteID)
        // Ladder round 1, MINOR-1: a worn note whose group ranks BEYOND this
        // page would otherwise lead as a fabricated 1/0 stub — no lines, no
        // "all N ›" road, and the model's dedupe later drops its ranked
        // group (R-13o-9's road lost). ONE counts-style statement over
        // exactly the missing worn ids reads the TRUE facts; the next-page
        // cursor above stays sourced from `built` alone, and the dedupe
        // stays (the lead group now IS the road).
        var wornFacts: [String: (best: Double, hits: Int, lines: Int)] = [:]
        let missing = wornIDs.filter { id in !built.contains { $0.homeID == id } }
        if !missing.isEmpty,
           let statement = try SearchComposer.wornGroupFacts(
               query, scope: scope,
               homeIDsJSON: String(decoding: try JSONEncoder().encode(missing), as: UTF8.self),
               environment: environment) {
            for row in try Row.fetchAll(db, sql: statement.sql, arguments: arguments(statement.arguments)) {
                wornFacts[row["g_home"]] = (row["g_best"], row["g_hits"], row["g_lines"])
            }
        }
        var ordered = wornIDs.map { id in
            built.first { $0.homeID == id }
                ?? wornFacts[id].map {
                    FoldedGroup(homeID: id, key: nil, best: $0.best, hits: $0.hits, lines: $0.lines, rows: [])
                }
                ?? FoldedGroup(homeID: id, key: nil, best: nil, hits: 1, lines: 0, rows: [])
        }
        ordered += built.filter { !wornIDs.contains($0.homeID) }

        let groups = try assembleGroups(
            db, ordered, worn: Set(wornIDs), saysWing: scope.wings.isAllWings, calendar: calendar)
        return SearchGroupPage(groups: groups, next: next)
    }

    /// **One group as the page's rows fold it** (the VX-819 ladder's F6 —
    /// both orders' pages fold the same statement shape, `SearchComposer
    /// .groupPage`, into these, and assemble them the same way).
    private struct FoldedGroup {
        let homeID: String
        /// The group's home key under a home order (`g_key`); nil under
        /// relevance, whose keyset is `best`.
        let key: String?
        let best: Double?
        let hits: Int
        let lines: Int
        var rows: [SearchPassage]
    }

    /// The group statement's rows folded into their groups, in the
    /// statement's order (its rows arrive grouped: by the group, then each
    /// hit's place in it). `keyed`: the statement carries `g_key` (a home
    /// order's).
    private static func foldGroups(
        _ db: Database, _ statement: SearchComposer.Statement, keyed: Bool, calendar: Calendar
    ) throws -> [FoldedGroup] {
        var built: [FoldedGroup] = []
        for row in try Row.fetchAll(db, sql: statement.sql, arguments: arguments(statement.arguments)) {
            let homeID: String = row["home_id"]
            let passage = passage(from: row, calendar: calendar)
            if built.last?.homeID == homeID {
                if let passage { built[built.count - 1].rows.append(passage) }
            } else {
                built.append(FoldedGroup(
                    homeID: homeID, key: keyed ? row["g_key"] as String : nil,
                    best: row["g_best"], hits: row["g_hits"], lines: row["g_lines"],
                    rows: passage.map { [$0] } ?? []))
            }
        }
        return built
    }

    /// The page's groups with their heads — the homes read once for the
    /// page (∝ the page). A home gone since drops its group; a worn note's
    /// group says its name matched.
    /// `saysWing` (the All Wings Library's span): each note head says its wing.
    private static func assembleGroups(
        _ db: Database, _ ordered: [FoldedGroup], worn: Set<String>, saysWing: Bool = false,
        calendar: Calendar
    ) throws -> [SearchGroup] {
        let homes = try searchGroupHomes(
            db, ids: ordered.map(\.homeID), saysWing: saysWing, calendar: calendar)
        return ordered.compactMap { group -> SearchGroup? in
            guard let home = homes[group.homeID] else { return nil }
            return SearchGroup(
                homeID: group.homeID, isPool: home.isPool, homeTitle: home.title,
                note: home.note, isArchived: home.isArchived, bestScore: group.best,
                hitCount: group.hits, lineCount: group.lines,
                titleMatched: worn.contains(group.homeID) || group.hits > group.lines,
                lines: group.rows.filter { $0.kind != .title })
        }
    }

    /// **One page under a HOME order** (VX-820). The composer's home-ordered
    /// statement lists the groups in `(key, home id)` order; the nameless
    /// notes WEARING the named day (R-13o-6) — which lead the relevance
    /// order's first page — take their place in the order instead, read on
    /// EVERY page (bounded by the day's own notes):
    /// - a worn note with index hits IS a group of the statement — it lists
    ///   on whichever page its key falls (one counts-style statement over the
    ///   worn ids this page did not list says which have hits — `wornGroupFacts`);
    /// - a worn note with NO hit has no row there, so it is placed by its key
    ///   (`SearchComposer.homeKeys`, compared by `SearchOrder.precedes` exactly
    ///   as the statement orders): on the page whose range holds it — after
    ///   the cursor, and no further than this page's last group while another
    ///   page follows — so across the pages every group lists once, in order.
    /// The next cursor is the statement's last group's, as under relevance.
    private static func homeOrderedPage(
        _ db: Database, query: SearchQuery, scope: SearchScope,
        after cursor: SearchComposer.GroupCursor?, limit: Int, perGroup: Int,
        order: SearchOrder, calendar: Calendar, environment: SearchComposer.Environment
    ) throws -> SearchGroupPage {
        var built: [FoldedGroup] = []
        var next: SearchComposer.GroupCursor?
        if let statement = try SearchComposer.groups(
            query, scope: scope, after: cursor, limit: limit, perGroup: perGroup, order: order,
            environment: environment) {
            built = try foldGroups(db, statement, keyed: true, calendar: calendar)
            if built.count == limit, let last = built.last {
                next = SearchComposer.GroupCursor(best: last.best ?? 0, homeID: last.homeID, key: last.key)
            }
        }

        var wornIDs: [String] = []
        if let day = query.wornDay {
            var seen: Set<String> = []
            wornIDs = try wornDayPassages(
                db, query: query, scope: scope, day: day, calendar: calendar, environment: environment)
                .compactMap(\.noteID).filter { seen.insert($0).inserted }
        }
        let unlisted = wornIDs.filter { id in !built.contains { $0.homeID == id } }
        func json(_ ids: [String]) throws -> String {
            String(decoding: try JSONEncoder().encode(ids), as: UTF8.self)
        }
        var withHits: Set<String> = []
        if !unlisted.isEmpty,
           let statement = try SearchComposer.wornGroupFacts(
               query, scope: scope, homeIDsJSON: try json(unlisted), environment: environment) {
            for row in try Row.fetchAll(db, sql: statement.sql, arguments: arguments(statement.arguments)) {
                withHits.insert(row["g_home"])
            }
        }
        let wornOnly = unlisted.filter { !withHits.contains($0) }
        // A keyed group's place in the order (every keyed group has its key).
        func place(_ group: FoldedGroup) -> SearchOrder.Place {
            SearchOrder.Place(key: group.key ?? "", homeID: group.homeID)
        }
        var placed: [FoldedGroup] = []
        if !wornOnly.isEmpty, let statement = SearchComposer.homeKeys(idsJSON: try json(wornOnly), order: order) {
            let start = cursor.map { SearchOrder.Place(key: $0.key ?? "", homeID: $0.homeID) }
            let end = next.map { SearchOrder.Place(key: $0.key ?? "", homeID: $0.homeID) }
            for row in try Row.fetchAll(db, sql: statement.sql, arguments: arguments(statement.arguments)) {
                let at = SearchOrder.Place(key: row["home_key"], homeID: row["id"])
                if let start, !order.precedes(start, at) { continue }   // an earlier page's
                if let end, order.precedes(end, at) { continue }       // a later page's
                placed.append(FoldedGroup(homeID: at.homeID, key: at.key, best: nil, hits: 1, lines: 0, rows: []))
            }
            placed.sort { order.precedes(place($0), place($1)) }
        }
        // Merge (both runs already in order).
        var ordered: [FoldedGroup] = []
        var i = 0, j = 0
        while i < built.count || j < placed.count {
            if j < placed.count, i == built.count || order.precedes(place(placed[j]), place(built[i])) {
                ordered.append(placed[j]); j += 1
            } else {
                ordered.append(built[i]); i += 1
            }
        }

        let groups = try assembleGroups(
            db, ordered, worn: Set(wornIDs), saysWing: scope.wings.isAllWings, calendar: calendar)
        return SearchGroupPage(groups: groups, next: next)
    }

    /// The homes a group page names — note heads as the catalog's hit.
    private static func searchGroupHomes(
        _ db: Database, ids: [String], saysWing: Bool = false, calendar: Calendar
    ) throws -> [String: (isPool: Bool, title: String, note: CatalogHit?, isArchived: Bool)] {
        guard !ids.isEmpty else { return [:] }
        let json = String(decoding: try JSONEncoder().encode(ids), as: UTF8.self)
        var homes: [String: (isPool: Bool, title: String, note: CatalogHit?, isArchived: Bool)] = [:]
        let wingColumn = saysWing ? ",\n                       \(effectiveWingSQL("c.wing_id")) AS wing" : ""
        for row in try Row.fetchAll(
            db,
            sql: """
                SELECT c.id, c.kind, c.title, c.entry_date, c.created_at, c.profile,
                       COALESCE(c.last_touched_at, c.created_at) AS touched_at,
                       (c.archived_at IS NOT NULL) AS archived\(wingColumn)
                FROM json_each(?) j CROSS JOIN container c ON c.id = j.value
                """,
            arguments: [json]) {
            let id: String = row["id"]
            let isPool = (row["kind"] as String) == "pool"
            let title: String = isPool
                ? DisplayTitle.pool(title: row["title"], createdAtStamp: row["created_at"], calendar: calendar)
                : DisplayTitle.note(
                    title: row["title"], entryDate: row["entry_date"], createdAt: row["created_at"],
                    calendar: calendar)
            let note: CatalogHit? = isPool ? nil : CatalogHit(
                kind: .post, id: id, title: title, detail: row["entry_date"],
                storedTitle: DisplayTitle.isAbsent(row["title"]) ? nil : row["title"],
                createdAt: row["created_at"], lastTouchedAt: row["touched_at"], profile: row["profile"],
                wingID: saysWing ? row["wing"] : nil)
            homes[id] = (isPool, title, note, row["archived"])
        }
        return homes
    }

    /// **The chapters a search lists by their own row** (VX-1074): the live
    /// chapters of live BOOKS among `ids` (a `.chapter` passage's `sourceID`),
    /// in the order asked. A chapter whose reading is not a live book — a
    /// gathering's stray row (a gathering refuses sections; a residue could
    /// only arrive by sync or an un-bind) — is not answered: its book's own
    /// row stands for it, as before, since a gathering's Outline has no
    /// chapter to land on (P-2).
    ///
    /// P1: ∝ the ids (one key seek each, `json_each` driven).
    ///
    /// `saysWing` (the All Wings Library's Books section): each chapter says
    /// its book's wing, in the same statement.
    public static func searchChapterHits(
        _ db: Database, ids: [String], saysWing: Bool = false
    ) throws -> [SearchChapterHit] {
        guard !ids.isEmpty else { return [] }
        let json = String(decoding: try JSONEncoder().encode(ids), as: UTF8.self)
        let wingColumn = saysWing ? ", \(effectiveWingSQL("r.wing_id")) AS wing" : ""
        return try Row.fetchAll(
            db,
            sql: """
                SELECT s.id, s.name, s.reading_id, r.name AS reading_name,
                       (r.archived_at IS NOT NULL) AS archived\(wingColumn)
                FROM json_each(?) j
                CROSS JOIN reading_section s ON s.id = j.value AND s.deleted_at IS NULL
                JOIN reading r ON r.id = s.reading_id AND r.deleted_at IS NULL AND r.kind = 'book'
                ORDER BY j.key
                """,
            arguments: [json]
        ).map { row in
            SearchChapterHit(
                sectionID: row["id"], name: row["name"], readingID: row["reading_id"],
                readingName: row["reading_name"], isArchived: row["archived"],
                wingID: saysWing ? row["wing"] : nil)
        }
    }

    /// One composed hit row → a passage (nil for an unknown kind).
    static func passage(from row: Row, calendar: Calendar) -> SearchPassage? {
        let kindRaw: String = row["kind"]
        guard let kind = SearchPassage.Kind(rawValue: kindRaw) else { return nil }
        let readingID: String? = row["reading_id"]
        let homeKind: String? = row["home_kind"]
        let family: SearchFamily = readingID != nil ? .books : (homeKind == "pool" ? .scraps : .notes)
        let homeTitle: String
        if readingID != nil {
            homeTitle = row["reading_name"] ?? ""
        } else if homeKind == "pool" {
            homeTitle = DisplayTitle.pool(
                title: row["home_title"], createdAtStamp: row["home_created_at"], calendar: calendar)
        } else {
            homeTitle = DisplayTitle.note(
                title: row["home_title"], entryDate: row["home_entry_date"],
                createdAt: row["home_created_at"], calendar: calendar)
        }
        return SearchPassage(
            kind: kind, sourceID: row["src_id"], family: family,
            noteID: row["home_id"], blockID: row["block_id"], readingID: readingID,
            homeTitle: homeTitle, isArchived: row["archived"], isRenderedTake: row["rendered"],
            snippet: SearchComposer.snippetSegments(row["snippet"] ?? ""),
            // Only the commits facet's statements carry the column (VX-72).
            savedAt: row.hasColumn("saved_at") ? row["saved_at"] : nil,
            // VX-90: every hits-built statement carries it.
            blockName: row.hasColumn("block_handle") ? row["block_handle"] : nil)
    }

    // MARK: - The band's counts (13o U2)

    /// **What the whole question finds, per kind** — living and with the
    /// archived facet on, from ONE walk of the matches (`SearchComposer
    /// .counts`), the worn-day notes folded into the notes (R-13o-6). nil
    /// when the query has no words the index can serve.
    public static func searchCounts(
        _ db: Database, query: SearchQuery, scope: SearchScope,
        calendar: Calendar = JournalDay.storeCalendar
    ) throws -> SearchCounts? {
        let environment = try searchEnvironment(db, scope: scope)
        var everything = query
        everything.visibility = .includingArchived
        var worn: [SearchPassage] = []
        if let day = query.wornDay {
            worn = try wornDayPassages(
                db, query: everything, scope: scope, day: day, calendar: calendar, environment: environment)
        }
        // 13o U3: the books a typed tag is ASSOCIATED with count as books
        // (the Books section lists them) — living, and with the facet on.
        let associated = try searchTagAssociations(db, query: everything, scope: scope)
        func json(_ ids: [String]) throws -> String {
            String(decoding: try JSONEncoder().encode(ids), as: UTF8.self)
        }
        guard let statement = try SearchComposer.counts(
            query, scope: scope,
            wornLivingNoteIDs: try json(worn.filter { !$0.isArchived }.compactMap(\.noteID)),
            wornAllNoteIDs: try json(worn.compactMap(\.noteID)),
            wornArchivedNoteIDs: try json(worn.filter(\.isArchived).compactMap(\.noteID)),
            associatedLivingBookIDs: try json(associated.filter { !$0.isArchived }.map(\.readingID)),
            associatedAllBookIDs: try json(associated.map(\.readingID)),
            associatedArchivedBookIDs: try json(associated.filter(\.isArchived).map(\.readingID)),
            environment: environment)
        else {
            // No words — a worn day alone still names its notes, and a typed
            // tag alone its associated books (13o U3) AND, since VX-84a (D-1),
            // the notes and blocks it TAGS: the listing's own narrowing,
            // counted by the one composer (Library scope only — a book's
            // search keeps its own words-only road).
            var tagged = (notes: 0, allNotes: 0, blocks: 0, allBlocks: 0)
            if case .library = scope.within,
               let listing = SearchComposer.listingCounts(query, wings: scope.wings, environment: environment),
               let row = try Row.fetchOne(db, sql: listing.sql, arguments: arguments(listing.arguments)) {
                tagged = (row["notes"], row["all_notes"], row["blocks"], row["all_blocks"])
            }
            guard !worn.isEmpty || !associated.isEmpty || tagged.allNotes > 0 || tagged.allBlocks > 0
            else { return nil }
            let livingNotes = worn.filter { !$0.isArchived }.count
            let livingBooks = associated.filter { !$0.isArchived }.count
            return SearchCounts(
                living: .init(books: livingBooks, notes: livingNotes + tagged.notes, passages: 0, scraps: 0,
                              blocks: tagged.blocks),
                all: .init(books: associated.count, notes: worn.count + tagged.allNotes, passages: 0, scraps: 0,
                           blocks: tagged.allBlocks),
                archivedPlaces: (worn.count - livingNotes) + (associated.count - livingBooks)
                    + (tagged.allNotes - tagged.notes) + (tagged.allBlocks - tagged.blocks))
        }
        guard let row = try Row.fetchOne(db, sql: statement.sql, arguments: arguments(statement.arguments))
        else { return nil }
        // VX-72: the commits facet's statement says its savepoints (P-VX83-C3).
        let saved = row.hasColumn("savepoints") ? (living: row["savepoints"] as Int, all: row["all_savepoints"] as Int)
            : (living: 0, all: 0)
        return SearchCounts(
            living: .init(books: row["books"], notes: row["notes"], passages: row["passages"], scraps: row["scraps"],
                          savepoints: saved.living),
            all: .init(books: row["all_books"], notes: row["all_notes"],
                       passages: row["all_passages"], scraps: row["all_scraps"], savepoints: saved.all),
            archivedPlaces: row["archived_places"])
    }

    /// **The band's numbers under a FACET** (the Library's scope picker,
    /// `SearchFacet`) — VX-734, her R-819-1 (*"Widen Blocks"*: the facet
    /// lists every block-level match "and its band counts what it lists"),
    /// with the sitting's coherent extension, PROVISIONAL: **every facet's
    /// band counts what THAT FACET lists; All keeps the whole question's
    /// numbers** (they tell her what every facet holds — P-13o-U2-2's
    /// reading, kept for All alone). The header never disagrees with the
    /// body:
    /// - **with words** (the answer sheet): the ONE composer's counts over
    ///   the facet's NARROWED question — the same hits builder the facet's
    ///   groups and Books section list from, so the numbers ARE its sheet's
    ///   (the worn day and the tag association are narrowed the same way);
    /// - **a tag alone** (the catalog's narrowed listing, VX-84a): each facet
    ///   lists ONE kind — Notes the tagged notes, Books the associated books,
    ///   Blocks the tagged blocks — so the band keeps that kind, and the
    ///   archive's share of it, from the whole question's numbers.
    public static func searchCounts(
        _ db: Database, query: SearchQuery, facet: SearchFacet, scope: SearchScope,
        calendar: Calendar = JournalDay.storeCalendar
    ) throws -> SearchCounts? {
        guard facet != .all else {
            return try searchCounts(db, query: query, scope: scope, calendar: calendar)
        }
        // VX-954: the words road is the ONE predicate's call — a word list
        // that folds to nothing beside a tag takes the tag road's arm below.
        if SearchComposer.asksWords(query) {
            return try searchCounts(db, query: facet.narrowing(query), scope: scope, calendar: calendar)
        }
        return try searchCounts(db, query: query, scope: scope, calendar: calendar)?
            .keepingTheTagRoadsKind(of: facet)
    }

    // MARK: - The tag-association join (13o U3 — the 13i sitting record §12)

    /// **The books and gatherings a typed `#tag` is ASSOCIATED with** —
    /// through their intake rule (the tag flows there) or their outflow (their
    /// writing carries it) — ranked as `SearchTagAssociation` decides, ahead
    /// of every name hit (her §12 ruling: *"a tag's results surface the
    /// books/gatherings associated with it … top-ranked"*). Wing-scoped
    /// always; under the query's archived facet; the query's filter half
    /// composes at reading level (the mode facets narrow it). Library scope
    /// only (a book's own search has none). Empty when no tag is typed.
    ///
    /// P1: ∝ the wing's readings (the Bookcase's class — one candidates
    /// statement) + the typed tags' path lookups + one bounded path read.
    public static func searchTagAssociations(
        _ db: Database, query: SearchQuery, scope: SearchScope
    ) throws -> [SearchTagAssociation.Association] {
        let typed = SearchTagAssociation.typedPaths(of: query.filter)
        guard !typed.isEmpty else { return [] }
        let environment = try searchEnvironment(db, scope: scope)
        guard let candidates = SearchComposer.associationCandidates(
            query, scope: scope, environment: environment) else { return [] }
        var stored: [String] = []
        for path in typed {
            let lookup = SearchComposer.typedTagPaths(path, wings: scope.wings, environment: environment)
            for found in try String.fetchAll(db, sql: lookup.sql, arguments: arguments(lookup.arguments))
            where !stored.contains(found) {
                stored.append(found)
            }
        }
        guard !stored.isEmpty else { return [] }
        let rows = try Row.fetchAll(db, sql: candidates.sql, arguments: arguments(candidates.arguments))
        let read = rows.map { row in
            SearchTagAssociation.Candidate(
                readingID: row["id"], name: row["name"], ruleSpec: row["query_spec"],
                outflowTagIDs: Reading.decodeOutflow(row["auto_tag_ids"]), isArchived: row["archived"])
        }
        var referenced: [String] = []
        var seen: Set<String> = []
        for candidate in read {
            var ids = candidate.outflowTagIDs
            if case .rule(let term) = RuleGrammar.read(candidate.ruleSpec) {
                ids += RuleGrammar.positiveTagIDs(of: term)
            }
            for id in ids where seen.insert(id).inserted { referenced.append(id) }
        }
        guard !referenced.isEmpty else { return [] }
        // A referenced copy a sync fold retired reads as its survivor's path,
        // keyed by the id the reading stores.
        let roots = try liveRootIDs(db, ids: referenced)
        let json = String(decoding: try JSONEncoder().encode(referenced.map { roots[$0] ?? $0 }), as: UTF8.self)
        let pathsStatement = SearchComposer.tagPaths(idsJSON: json, wings: scope.wings, environment: environment)
        var byRead: [String: String] = [:]
        for row in try Row.fetchAll(db, sql: pathsStatement.sql, arguments: arguments(pathsStatement.arguments)) {
            byRead[row["id"]] = row["path"]
        }
        var paths: [String: String] = [:]
        for id in referenced { if let path = byRead[roots[id] ?? id] { paths[id] = path } }
        return SearchTagAssociation.associate(candidates: read, typedPaths: stored, tagPaths: paths)
    }

    /// The fragments the composer reads from their one home. `scope` (13o
    /// U3): a `.book(id)` scope naming a GATHERING carries its membership —
    /// the ONE function its assembly reads (`gatheringMembership`, the
    /// architect's ruling B).
    static func searchEnvironment(
        _ db: Database, scope: SearchScope? = nil
    ) throws -> SearchComposer.Environment {
        SearchComposer.Environment(
            versionPredicate: { alias in versionHistoryPredicate(alias: alias, of: .anyLiveNote) },
            wingScope: { column, wings in
                // The span's arguments are its additional wings' ids, in the
                // fragment's own order (Home binds nothing).
                (wingScope(column: column, span: wings).sql,
                 wings.wingIDs.filter { !$0.isEmpty }.map { SearchComposer.Value.text($0) })
            },
            editedOn: { alias in editedOnSQL(alias: alias) },
            starredNoteIDs: try starredNoteIDs(db),
            livingBook: { alias in livingBookSQL(alias: alias) },
            gathering: try scope.flatMap { try searchGathering(db, scope: $0) })
    }

    /// A `.book(id)` scope's gathering membership (nil when the scope names
    /// no live gathering — a BOOK's members are its rows). A dead or missing
    /// reading is no gathering: the membership-row arm answers it (nothing).
    static func searchGathering(
        _ db: Database, scope: SearchScope
    ) throws -> SearchComposer.GatheringMembership? {
        guard case .book(let id) = scope.within,
              let reading = try Queries.reading(db, id: id), reading.kind == .gathering
        else { return nil }
        guard let membership = try gatheringMembership(db, reading) else { return .assemblesNothing }
        return .members(
            conditions: membership.conditions,
            arguments: membership.arguments.map { value -> SearchComposer.Value in
                switch value?.databaseValue.storage {
                case .string(let s): .text(s)
                case .int64(let i): .integer(i)
                case .double(let d): .real(d)
                // The membership's arguments are ids and stored text; a NULL
                // or a blob never reaches it (pinned by the parity cells).
                case .null, .blob, nil: .text("")
                }
            })
    }

    /// **"A LIVING book" — intake is on** (13o U3, the mode facet's one
    /// home in SQL; the 13i sitting record §1: *"any book whose intake is
    /// on"*). EXACTLY the SQL half of intake's own candidate predicate
    /// (`Operations.livingBooks`: a live BOOK, not finished, not archived —
    /// an archived book's intake is paused, R-13ie-4 — with a rule) and of
    /// the census's `BookcaseBoard.isLiving`. The one residual, recorded: a
    /// MALFORMED stored rule (reachable only by a hand edit or a corrupt
    /// row) reads here as a rule — intake and the census decode it and fail
    /// it closed; a facet cannot decode JSON in SQL (P-13o-U3-4).
    public static func livingBookSQL(alias r: String) -> String {
        "(\(r).kind = 'book' AND \(r).locked = 0 AND \(r).archived_at IS NULL AND \(r).query_spec IS NOT NULL)"
    }

    static func arguments(_ values: [SearchComposer.Value]) -> StatementArguments {
        StatementArguments(values.map(databaseValue))
    }

    /// One composer argument as GRDB binds it (VX-84a: the catalog's own
    /// listing statements bind the composer's narrowing through this too).
    static func databaseValue(_ value: SearchComposer.Value) -> DatabaseValue {
        switch value {
        case .text(let s): s.databaseValue
        case .integer(let i): i.databaseValue
        case .real(let d): d.databaseValue
        }
    }

    /// The worn-day arm: candidate notes by their day key (dated) and their
    /// creation window (undated), every year the store spans for a year-less
    /// day — the spans read by four MIN/MAX seeks on the two indexes — then
    /// confirmed by `DisplayTitle` (nameless, and the day it shows IS this
    /// day). Bounded by the day's own notes.
    static func wornDayPassages(
        _ db: Database, query: SearchQuery, scope: SearchScope, day: SearchDayPattern,
        calendar: Calendar, environment: SearchComposer.Environment
    ) throws -> [SearchPassage] {
        func year(_ stamp: String?) -> Int? {
            guard let stamp, stamp.count >= 4 else { return nil }
            return Int(stamp.prefix(4))
        }
        var dayKeys: [String] = []
        var windows: [(start: String, end: String)] = []
        // Four single-aggregate reads: SQLite's min/max shortcut (one index
        // seek) applies only to a statement with ONE min() or max().
        func one(_ sql: String) throws -> String? { try String.fetchOne(db, sql: sql) }
        let datedFilter = "FROM container WHERE deleted_at IS NULL AND entry_date > ''"
        if let lo = year(try one("SELECT min(entry_date) \(datedFilter)")),
           let hi = year(try one("SELECT max(entry_date) \(datedFilter)")), lo <= hi {
            let years = day.year.map { [$0] } ?? Array(lo...hi)
            dayKeys = years.compactMap { day.dayKey(inYear: $0) }
        }
        let undatedFilter = "FROM container WHERE deleted_at IS NULL AND (entry_date IS NULL OR entry_date = '')"
        // ±1 year: a local day near New Year can sit in the neighbouring UTC year.
        if let lo = year(try one("SELECT min(created_at) \(undatedFilter)")),
           let hi = year(try one("SELECT max(created_at) \(undatedFilter)")), lo <= hi {
            let years = day.year.map { [$0] } ?? Array((lo - 1)...(hi + 1))
            windows = years.compactMap { day.dayKey(inYear: $0) }
                .compactMap { DayBounds(day: $0, calendar: calendar) }
                .map { (start: $0.start, end: $0.end) }
        }
        var seen: Set<String> = []
        var passages: [SearchPassage] = []
        for statement in SearchComposer.wornDay(
            query, scope: scope, dayKeys: dayKeys, createdWindows: windows, environment: environment) {
            for row in try Row.fetchAll(db, sql: statement.sql, arguments: arguments(statement.arguments)) {
                let id: String = row["id"]
                let title: String? = row["title"]
                let entryDate: String? = row["entry_date"]
                let createdAt: String? = row["created_at"]
                guard DisplayTitle.isAbsent(title), seen.insert(id).inserted else { continue }
                let shown = DisplayTitle.note(
                    title: title, entryDate: entryDate, createdAt: createdAt, calendar: calendar)
                guard day.matches(dayKey: shown) else { continue }
                passages.append(SearchPassage(
                    kind: .wornDay, sourceID: id, family: .notes, noteID: id, blockID: nil,
                    readingID: nil, homeTitle: shown, isArchived: row["archived"],
                    isRenderedTake: false, snippet: [], savedAt: nil, blockName: nil))
            }
        }
        return passages.sorted { $0.homeTitle > $1.homeTitle || ($0.homeTitle == $1.homeTitle && $0.sourceID < $1.sourceID) }
    }
}
