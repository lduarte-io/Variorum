import Foundation

/// **THE ONE SEARCH COMPOSER** (Phase 13o, R-13o-8 — "no search SQL composed
/// outside the one Domain composer"). `SearchQuery` (the AST) + `SearchScope`
/// in, SQL text + positional arguments out. Pure: it never touches a
/// database, so every statement it builds is a value a pin can read
/// (`EXPLAIN QUERY PLAN` is asked about the SHIPPED text, the
/// `catalogPostsSQL` discipline).
///
/// The shape it composes (the §FORK RULINGS):
/// - the TEXT half drives — FTS5 `MATCH` over `search_fts` (F1: external
///   content over the source rows; F4: `unicode61 remove_diacritics 2`), every
///   user leaf quoted as an FTS5 string so the index's own tokenizer folds it
///   and no user text is ever FTS5 syntax;
/// - each match's HOME is resolved at query time through the I2 placement and
///   the container / reading rows (F3 — own-row facts only on the doc); the
///   wing scope (ALWAYS), the within-scope, the archived facet, the version
///   fence and the FILTER half are predicates over those rows;
/// - the ranking is `bm25 × the kind's weight × the rendered-take boost`
///   (F4: one column, kind weight at query time), keyset-paged on
///   `(score, doc id)` so every match is reachable (R-13o-9);
/// - snippets are computed for the PAGE rows only: a second walk of the
///   match's doclists (cheap — no ranking reads) joined to the page by rowid,
///   so `snippet()` runs for the ≤ `limit` rows that join. (Measured at U1:
///   a page-DRIVEN lookup — one FTS5 query per page row by rowid — costs a
///   full FTS5 query initialization per row, every segment opened each time:
///   660–790 page requests for a 20-row page against 160–190 for one walk.)
///
/// The fragments whose rules live elsewhere — the version classifier, the
/// wing rule, the edited-in-a-window rule, the starred list — come in through
/// `Environment` from their one home, never as a copy here.
public enum SearchComposer {
    /// A text the index cannot serve.
    public enum Refusal: Error, Equatable, Sendable {
        /// Every leaf is negated — FTS5 cannot enumerate "everything except".
        case negativeOnlyText
    }

    /// One positional SQL argument (Domain stays free of GRDB's types).
    public enum Value: Equatable, Sendable {
        case text(String)
        case integer(Int64)
        case real(Double)
    }

    /// A composed statement: SQL with `?` placeholders, and their values in
    /// order.
    public struct Statement: Equatable, Sendable {
        public let sql: String
        public let arguments: [Value]
    }

    /// Where the page resumes: the last row's `(score, doc id)`.
    public struct Cursor: Equatable, Sendable {
        public let score: Double
        public let docID: Int64
        public init(score: Double, docID: Int64) {
            self.score = score
            self.docID = docID
        }
    }

    /// The shared fragments, read from their one home by the caller
    /// (`Queries.searchPassages`).
    public struct Environment: Sendable {
        /// The saved-version classifier over a container alias (no
        /// placeholders) — `Queries.versionHistoryPredicate`.
        public var versionPredicate: @Sendable (_ alias: String) -> String
        /// The wing rule over a column expression — `Queries.wingScope`, over
        /// one wing or the All Wings Library's span.
        public var wingScope: @Sendable (_ column: String, _ wings: WingSpan) -> (sql: String, arguments: [Value])
        /// "Edited in [start, end)" over a container alias, four placeholders
        /// (start, end, start, end) — `Queries.editedOnSQL`.
        public var editedOn: @Sendable (_ alias: String) -> String
        /// The starred notes (the star list is a bounded setting).
        public var starredNoteIDs: [String]
        /// "A LIVING book" over a reading alias, no placeholders — intake's
        /// own candidate predicate (`Queries.livingBookSQL`, 13o U3).
        public var livingBook: @Sendable (_ alias: String) -> String
        /// **The scope's GATHERING membership** (13o U3, the architect's
        /// ruling B): when the scope is `.book(id)` and that reading is a
        /// GATHERING, who its assembled members are — the ONE function its
        /// assembly reads (`Queries.gatheringMembership`), over the home
        /// alias `c`. nil when the scope is not a gathering's (a BOOK's
        /// members are its membership rows).
        public var gathering: GatheringMembership?

        public init(
            versionPredicate: @escaping @Sendable (String) -> String,
            wingScope: @escaping @Sendable (String, WingSpan) -> (sql: String, arguments: [Value]),
            editedOn: @escaping @Sendable (String) -> String,
            starredNoteIDs: [String],
            // No default (ladder round 1, NIT-2): a caller that forgot to
            // wire the living-book rule would silently answer nothing for
            // the living facet — a compile error beats a quiet fail-closed.
            // `gathering`'s nil default STAYS: nil is meaningful (the scope
            // names no gathering).
            livingBook: @escaping @Sendable (String) -> String,
            gathering: GatheringMembership? = nil
        ) {
            self.versionPredicate = versionPredicate
            self.wingScope = wingScope
            self.editedOn = editedOn
            self.starredNoteIDs = starredNoteIDs
            self.livingBook = livingBook
            self.gathering = gathering
        }
    }

    /// A gathering scope's membership (13o U3, ruling B).
    public enum GatheringMembership: Equatable, Sendable {
        /// The gathering assembles EMPTY (archived, no rule, a malformed
        /// one) — its search answers nothing.
        case assemblesNothing
        /// Its members: conditions over the home container `c`, ANDed, with
        /// their arguments in order.
        case members(conditions: [String], arguments: [Value])

        /// The scope clause over `c` (no placeholders beyond `arguments`).
        var clause: (sql: String, arguments: [Value]) {
            switch self {
            case .assemblesNothing: ("0", [])
            case .members(let conditions, let arguments):
                ("(" + conditions.joined(separator: " AND ") + ")", arguments)
            }
        }
    }

    // MARK: - Ranking (PROVISIONAL weights — P-13o-U1-6)

    /// A kind's bm25 multiplier (bm25 is negative: a larger multiplier ranks
    /// higher). Names outrank prose; prose outranks margins.
    static let kindWeights: [(kind: String, weight: Double)] = [
        ("title", 3.0), ("book", 3.0), ("chapter", 2.5), ("block_name", 2.0),
        ("take_label", 1.5), ("take", 1.0), ("comment", 0.8), ("note_meta", 0.8),
        // VX-72 (PROVISIONAL P-VX83-C2): a saved state ranks just under the
        // living take — the living words lead, their savepoints follow.
        ("savepoint", 0.9),
    ]
    /// The rendered take's boost over the block's other takes.
    static let renderedBoost = 1.25

    // MARK: - The text half → an FTS5 MATCH expression

    /// The AST's text half as an FTS5 query; nil when nothing in it can match
    /// a token (every leaf folds to nothing the index keeps — punctuation or
    /// symbols: "—", "#", "+"). Throws when only negations remain.
    public static func ftsMatch(_ text: SearchText) throws -> String? {
        switch text {
        case .word(let word), .phrase(let word):
            return hasTokenCharacter(word) ? quoted(word) : nil
        case .prefix(let word):
            return hasTokenCharacter(word) ? quoted(word) + " *" : nil
        case .any(let children):
            let parts = try children.compactMap { try ftsMatch($0) }
            guard !parts.isEmpty else { return nil }
            return parts.count == 1 ? parts[0] : "(" + parts.joined(separator: " OR ") + ")"
        case .all(let children):
            var positives: [String] = []
            var negatives: [String] = []
            for child in children {
                if case .not(let inner) = child {
                    if let part = try ftsMatch(inner) { negatives.append(part) }
                } else if let part = try ftsMatch(child) {
                    positives.append(part)
                }
            }
            guard !positives.isEmpty else {
                if negatives.isEmpty { return nil }
                throw Refusal.negativeOnlyText
            }
            var expression = positives.count == 1 ? positives[0]
                : "(" + positives.joined(separator: " AND ") + ")"
            for negative in negatives { expression = "(" + expression + " NOT " + negative + ")" }
            return expression
        case .not(let inner):
            guard try ftsMatch(inner) != nil else { return nil }
            throw Refusal.negativeOnlyText
        }
    }

    // MARK: - The words road (VX-954 — THE ONE READING OF THE TEXT HALF)

    /// **How the question's text half reads to the index** (VX-954 — the
    /// VX-980 run, batch 1; `notes/plans/fixes/vx-980-search-fixes.md`): the
    /// ONE reading both predicates below derive from, so the road a question
    /// takes and what its empty answer says can never disagree.
    public enum TextHalf: Equatable, Sendable {
        /// No text half at all (a tag alone, a day alone).
        case absent
        /// Something the index can SERVE (`ftsMatch` is non-nil) — or a tree
        /// of only negations, which the index REFUSES
        /// (`Refusal.negativeOnlyText`): the words road either way, so a
        /// folded word beside a negation never turns that refusal into an
        /// answer.
        case served
        /// Typed words that all FOLD TO NOTHING: every leaf punctuation or
        /// symbols the index's tokenizer keeps no token of
        /// (`hasTokenCharacter`) — `—`, `+`, a lone `#`.
        case foldsToNothing
    }

    /// The question's text half, as the index reads it. Pure over the AST.
    public static func textHalf(_ query: SearchQuery) -> TextHalf {
        guard let text = query.text else { return .absent }
        do {
            return try ftsMatch(text) != nil ? .served : .foldsToNothing
        } catch {
            return .served  // the one refusal: negations alone — the words road refuses it
        }
    }

    /// **Does the question take the WORDS road?** Every reader that asks
    /// "does this question have words" reads THIS one function — the
    /// text-less tag road's guard (`listingNarrowing`), the facet band's arm
    /// (`Queries.searchCounts(…facet:…)`), the tag offers
    /// (`Queries.searchTagOffers`) and the faces' routing (the Library's
    /// `hasWords`, the book's band, ⌘K's passages) — so a word list that
    /// FOLDS TO NOTHING beside a tag (`— #flora`, `+ #flora`) IS the tag
    /// alone, everywhere.
    ///
    /// - Served (or refused) words → the words road.
    /// - No text half → the tag road (or the day's listing).
    /// - Words that fold to nothing → the tag road when the question names a
    ///   tag the text-less road can drive from (`drivingTagPaths`, the
    ///   narrowing's own reading); naming none, they stay a typed search on
    ///   the words road — the field is not blank and the Library never goes
    ///   to rest under it — whose empty answer SAYS WHY
    ///   (`holdsNothingSearchable` — her R-980-5, ruling P-980-1).
    ///
    /// Pure over the AST — no read is added to a question (P1).
    public static func asksWords(_ query: SearchQuery) -> Bool {
        switch textHalf(query) {
        case .served: true
        case .absent: false
        case .foldsToNothing: !namesADrivingTag(query)
        }
    }

    /// **A typed field holding ONLY punctuation or symbols, and no tag** (her
    /// R-980-5, ruling P-980-1 — "Say why"): words typed, nothing in them the
    /// index keeps, no tag to answer instead. Such a question is a typed
    /// search (`asksWords` — the band keeps its honest "nothing found"), and
    /// its empty answer says WHY in place of "Nothing matches". A wordful
    /// search that finds nothing, a folded word beside a tag (that is the tag
    /// alone) and a negation-only tree (it refuses in its own words) are not
    /// this state. Every face that speaks an empty answer reads this one
    /// decision. Pure over the AST.
    public static func holdsNothingSearchable(_ query: SearchQuery) -> Bool {
        textHalf(query) == .foldsToNothing && !namesADrivingTag(query)
    }

    /// Does the question name a tag the text-less road can drive from?
    private static func namesADrivingTag(_ query: SearchQuery) -> Bool {
        query.filter.map { !drivingTagPaths($0).isEmpty } ?? false
    }

    /// An FTS5 string literal: double quotes, inner quotes doubled.
    static func quoted(_ s: String) -> String {
        "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Does the INDEX find a token in the word — does its own tokenizer, as
    /// linked, keep at least one of its characters as a token character? A
    /// word it finds none in would be an FTS5 phrase with no tokens, which
    /// matches no row and, beside real words, empties the answer (VX-955).
    /// The set is the tokenizer's own, measured (`SearchTokenCharacters` —
    /// never Unicode's general categories, which disagree with SQLite's
    /// table: symbols and marks separate there, unknown scalars are tokens).
    static func hasTokenCharacter(_ word: String) -> Bool {
        SearchTokenCharacters.holdsToken(word)
    }

    /// **A typed word that FOLDS TO NOTHING** — the index keeps no token of
    /// any of its characters (`hasTokenCharacter`, negated: punctuation and
    /// symbols as the linked tokenizer reads them; a quote mark is never a
    /// token character, so `"—"` folds and `"a + b"` does not). Public for
    /// the bands' QUOTE (VX-1069 — her ruling of P-980-B1-1, option (b): such
    /// words drop out of the quote beside a tag; the app's `SearchFieldWords`
    /// reads it), so the quote and the question read one table. Pure.
    public static func foldsToNothing(_ word: String) -> Bool {
        !hasTokenCharacter(word)
    }

    // MARK: - The passage page

    /// The page statement: matches → their homes → scope / facet / filter →
    /// ranked → keyset page → snippets for the page rows. nil when the text
    /// half cannot match anything (the caller returns no passages).
    ///
    /// Result columns: doc_id, kind, src_id, block_id, block_handle,
    /// reading_id, home_id, home_kind, home_title, home_entry_date,
    /// home_created_at, reading_name, reading_kind, archived, rendered, score,
    /// snippet.
    public static func passages(
        _ query: SearchQuery, scope: SearchScope, after cursor: Cursor?, limit: Int,
        environment: Environment
    ) throws -> Statement? {
        guard let hits = try hits(query, scope: scope, visibility: query.visibility, environment: environment)
        else { return nil }
        var arguments = hits.arguments
        var keyset = ""
        if cursor != nil {
            keyset = "WHERE (s.score > ? OR (s.score = ? AND s.doc_id > ?))"
        }
        let saved = savedAtStage("page", query)
        let sql = """
            WITH hits AS (\(hits.sql)),
            scored AS (
              SELECT h.*, \(scoreSQL(query)) AS score
              FROM hits h
            ),
            page AS (
              SELECT s.* FROM scored s
              \(keyset)
              ORDER BY s.score, s.doc_id
              LIMIT ?
            )
            SELECT page.*, snippet(search_fts, 0, char(2), char(3), '…', 16) AS snippet\(saved.column)
            FROM search_fts JOIN page ON page.doc_id = search_fts.rowid\(saved.join)
            WHERE search_fts MATCH ?
            ORDER BY page.score, page.doc_id
            """
        if let cursor {
            arguments += [.real(cursor.score), .real(cursor.score), .integer(cursor.docID)]
        }
        arguments += [.integer(Int64(limit)), .text(hits.match)]
        return Statement(sql: sql, arguments: arguments)
    }

    /// The score of a hit row `h` — `bm25 × the kind's weight × the
    /// rendered-take boost` (lower is better; bm25 is negative). Under the
    /// commits facet (VX-72) a savepoint's `rendered` says whether ITS TAKE
    /// renders (the landing reads it), so the boost is held to takes there —
    /// a savepoint never wears it (P-VX83-C2). Off the facet no savepoint is
    /// a hit and the shipped text stands byte for byte.
    static func scoreSQL(_ query: SearchQuery) -> String {
        let weight = "CASE h.kind "
            + kindWeights.map { "WHEN '\($0.kind)' THEN \($0.weight)" }.joined(separator: " ")
            + " ELSE 1.0 END"
        let boosted = query.includesSavepoints ? "h.rendered AND h.kind = 'take'" : "h.rendered"
        return "h.bm * (\(weight)) * (CASE WHEN \(boosted) THEN \(renderedBoost) ELSE 1.0 END)"
    }

    /// **A savepoint's DAY, read for the page rows only** (VX-72 — the line
    /// wears "savepoint · Oct 6", P-VX83-C6): the commit's `created_at` by its
    /// key, joined at the snippet stage over the ≤ `limit` rows that list
    /// (∝ the page, never the matches). Nothing off the facet.
    static func savedAtStage(_ rows: String, _ query: SearchQuery) -> (column: String, join: String) {
        guard query.includesSavepoints else { return ("", "") }
        return (", cp.created_at AS saved_at",
                "\nLEFT JOIN commit_point cp ON cp.id = \(rows).src_id AND \(rows).kind = 'savepoint'")
    }

    /// **The HITS** — every matching doc with its home's facts, scoped,
    /// faceted and filtered — as ONE CTE body that every statement over the
    /// matches composes on (the passage page, the group page, the counts),
    /// so no two of them can disagree about what a hit is (13o U2).
    struct Hits {
        /// The CTE body (`SELECT … FROM search_fts … WHERE search_fts MATCH ? …`).
        let sql: String
        /// Its placeholders, in order — the MATCH first.
        let arguments: [Value]
        /// The FTS5 expression (a snippet stage re-binds it).
        let match: String
    }

    /// The hits body; nil when the text half cannot match anything. `extra`
    /// conditions (over `d`, `c`, `b`, `r`) join the scope's, last.
    ///
    /// Result columns: doc_id, kind, src_id, block_id, block_handle,
    /// reading_id, home_id, home_kind, home_title, home_entry_date,
    /// home_created_at, reading_name, reading_kind, archived, rendered, bm.
    ///
    /// `block_handle` (VX-90 — her 13o idea, *"maybe it should say what block
    /// they're in?"*): the NAME of the block a hit lives on, read off the
    /// block row the hits already seek (`b`) — no new join, no new seek, so
    /// every plan stays byte-identical; NULL for an unnamed block and for a
    /// hit that lives on no block (a title, floating notes, a book, a
    /// chapter).
    ///
    /// `homeKey` (VX-820): a HOME order's key over `c`, selected as
    /// `home_key` — read off the home row the hits already join, so no plan
    /// changes; nil (every relevance statement) leaves the body byte-identical.
    static func hits(
        _ query: SearchQuery, scope: SearchScope, visibility: SearchVisibility,
        extra: [String] = [], homeKey: String? = nil, environment: Environment
    ) throws -> Hits? {
        guard let text = query.text, let match = try ftsMatch(text) else { return nil }
        var arguments: [Value] = [.text(match)]
        var conditions: [String] = ["(c.id IS NOT NULL OR r.id IS NOT NULL)"]
        // **VX-72 — the SAVEPOINT FENCE** (the §U-C RULINGS' condition 2; her
        // R-VX83-5 split: "anything you've saved" is a door she opens). Off
        // the commits facet a savepoint doc NEVER lists: the doc-row kind
        // fence, evaluated at the doc's own loop before any home is looked up
        // (pinned: never lists without the facet). Under the facet a
        // savepoint lists only while its TAKE is live — the take is sought by
        // key (`sv`, below) and everything past it is the take docs' road:
        // FORK 1 = A, the liveness resolved here, at query time, never by a
        // trigger (R-13o-4).
        let savepoints = query.includesSavepoints
        conditions.append(savepoints ? "(d.kind <> 'savepoint' OR sv.id IS NOT NULL)" : "d.kind <> 'savepoint'")

        // The WING, always (the 13i sitting record §12) — a book's own wing
        // for book/chapter docs, the home container's otherwise. Scraps (a
        // pool home) list in every wing: the scraps area is one shared room
        // (the shipped catalog's P-13id-U5-4, kept — P-13o-U1-5).
        let wing = environment.wingScope("COALESCE(r.wing_id, c.wing_id)", scope.wings)
        conditions.append("(c.kind = 'pool' OR \(wing.sql))")
        arguments += wing.arguments

        switch scope.within {
        case .library:
            break
        case .note(let id):
            conditions.append("c.id = ?")
            arguments.append(.text(id))
        case .book(let id):
            switch environment.gathering {
            case nil:
                conditions.append("""
                    (c.id IN (SELECT rp.post_id FROM reading_post rp
                               WHERE rp.reading_id = ? AND rp.deleted_at IS NULL AND rp.status = 'member')
                     OR d.reading_id = ?)
                    """)
                arguments += [.text(id), .text(id)]
            case .assemblesNothing:
                // 13o U3 (ruling B): a gathering that assembles nothing
                // answers EMPTY — its own name included.
                conditions.append("0")
            case .members(let members, let memberArguments):
                // 13o U3 (ruling B): its ASSEMBLED members — the assembly's
                // own conditions, evaluated per examined match (∝ matches).
                conditions.append(
                    "((c.id IS NOT NULL AND " + members.joined(separator: " AND ") + ") OR d.reading_id = ?)")
                arguments += memberArguments + [.text(id)]
            }
        }

        // A savepoint carries no archived fact of its own: its TAKE's is read
        // through `sv` (P-VX83-C1 — an archived take's savepoints are archived
        // history, listed with `+ archived` too).
        let archived = savepoints ? """
            (d.archived = 1 OR c.archived_at IS NOT NULL OR b.archived_at IS NOT NULL
             OR (d.kind = 'chapter' AND r.archived_at IS NOT NULL)
             OR (d.kind = 'savepoint' AND sv.status = 'archived'))
            """ : """
            (d.archived = 1 OR c.archived_at IS NOT NULL OR b.archived_at IS NOT NULL
             OR (d.kind = 'chapter' AND r.archived_at IS NOT NULL))
            """
        switch visibility {
        case .living:
            conditions.append("NOT \(archived)")
        case .includingArchived:
            conditions.append("(c.id IS NULL OR NOT (\(environment.versionPredicate("c"))))")
        case .archivedOnly:
            conditions.append(archived)
            conditions.append("(c.id IS NULL OR NOT (\(environment.versionPredicate("c"))))")
        }

        if let filter = query.filter {
            let composed = composeFilter(filter, level: .passage, wings: scope.wings, environment: environment)
            conditions.append(composed.sql)
            arguments += composed.arguments
        }
        conditions += extra

        // The rendered take: `PostRender`'s rule (chosen while it renders —
        // live, active, this block's — else the block's default), decided
        // from the doc's OWN facts wherever they suffice; one seek only for a
        // default take whose block points at ANOTHER take.
        //
        // VX-72: under the commits facet a SAVEPOINT's `rendered` says whether
        // ITS TAKE (`sv`) is the one the block renders — the same rule, read
        // over the take — so its landing steps exactly where a take hit's
        // would (P-VX83-C4); the score never boosts it (`scoreSQL`).
        let takeRendered = """
            CASE
              WHEN d.kind <> 'take' THEN 0
              WHEN pl.chosen_variant_id = d.src_id AND d.archived = 0 THEN 1
              WHEN b.default_variant_id IS NOT d.src_id THEN 0
              WHEN pl.chosen_variant_id IS NULL OR pl.chosen_variant_id = d.src_id THEN 1
              ELSE NOT EXISTS (SELECT 1 FROM variant ch
                                WHERE ch.id = pl.chosen_variant_id AND ch.block_id = d.block_id
                                  AND ch.deleted_at IS NULL AND ch.status = 'active')
            END
            """
        let rendered = savepoints ? """
            CASE
              WHEN d.kind = 'savepoint' THEN (CASE
                WHEN pl.chosen_variant_id = sv.id AND sv.status = 'active' THEN 1
                WHEN b.default_variant_id IS NOT sv.id THEN 0
                WHEN pl.chosen_variant_id IS NULL OR pl.chosen_variant_id = sv.id THEN 1
                ELSE NOT EXISTS (SELECT 1 FROM variant ch
                                  WHERE ch.id = pl.chosen_variant_id AND ch.block_id = sv.block_id
                                    AND ch.deleted_at IS NULL AND ch.status = 'active')
              END)
              ELSE \(takeRendered)
            END
            """ : takeRendered
        // The facet's road to a savepoint's block: its take, by key (a NULL
        // `variant_id` — every other kind — joins nothing), then the I2
        // placement and the block by the take's `block_id`.
        let blockKey = savepoints ? "COALESCE(d.block_id, sv.block_id)" : "d.block_id"
        let takeJoin = savepoints
            ? "\n  LEFT JOIN variant sv ON sv.id = d.variant_id AND sv.deleted_at IS NULL"
            : ""
        // Leading and trailing newline: the body sits inside `WITH hits AS (…)`
        // exactly where the shipped page statement wrote it.
        let sql = """

              SELECT d.id AS doc_id, d.kind AS kind, d.src_id AS src_id, \(blockKey) AS block_id,
                     b.name AS block_handle,
                     d.reading_id AS reading_id, c.id AS home_id, c.kind AS home_kind,
                     c.title AS home_title, c.entry_date AS home_entry_date,
                     c.created_at AS home_created_at, r.name AS reading_name, r.kind AS reading_kind,
                     \(archived) AS archived,
                     \(rendered) AS rendered,
                     bm25(search_fts) AS bm\(homeKey.map { ",\n         \($0) AS home_key" } ?? "")
              FROM search_fts
              JOIN search_doc d ON d.id = search_fts.rowid\(takeJoin)
              LEFT JOIN container_block pl ON pl.block_id = \(blockKey) AND pl.deleted_at IS NULL
              LEFT JOIN container c ON c.id = COALESCE(d.container_id, pl.container_id) AND c.deleted_at IS NULL
              LEFT JOIN block b ON b.id = \(blockKey) AND b.deleted_at IS NULL
              LEFT JOIN reading r ON r.id = d.reading_id AND r.deleted_at IS NULL
              WHERE search_fts MATCH ?
                AND \(conditions.joined(separator: "\n    AND "))

            """
        return Hits(sql: sql, arguments: arguments, match: match)
    }

    // MARK: - The group page (13o U2 — Direction C's answer sheet, R-13o-15)

    /// Where a GROUP page resumes: the last group's `(best score, home id)` —
    /// or, under a HOME order (VX-820), its `(key, home id)`.
    public struct GroupCursor: Equatable, Sendable {
        public let best: Double
        public let homeID: String
        /// The last group's home KEY under a home order (`SearchOrder.home`);
        /// nil under relevance, whose keyset is `best`.
        public let key: String?
        public init(best: Double, homeID: String, key: String? = nil) {
            self.best = best
            self.homeID = homeID
            self.key = key
        }
    }

    /// **The answer sheet's page** — the matches GROUPED by their home (a
    /// note, or a scraps group), the groups ranked by their BEST hit and
    /// keyset-paged on `(best, home id)`, each carrying its top `perGroup`
    /// hits with their snippets (a title hit ranks last inside its group —
    /// the group's head already says the title). Book and chapter hits are
    /// not groups (the Books section reads them as passages). Every group is
    /// reachable by paging; every hit of a group is reachable through
    /// `passages` scoped `.note(home)` — "all N ›" (R-13o-9).
    ///
    /// P1: ONE walk of the matches ranks and groups them (the scored CTE is
    /// materialized and read twice), and snippets are cut for the page's top
    /// rows only — the passage page's own shape, one level up.
    ///
    /// Result columns: the hits' columns, score, g_best, g_hits (every hit of
    /// the group), g_lines (its non-title hits), rn (the hit's place in its
    /// group), snippet — ordered by group, then place.
    ///
    /// **`order`** (VX-820 — her R-819-2): relevance is the statement above,
    /// byte for byte. A HOME order (`SearchOrder.home`) is the same walk with
    /// the home's key selected off `c` (`home_key`), the groups ordered and
    /// keyset-paged on `(key, home id)` in the order's direction (the
    /// title's key compared case-folded — the catalog's own `COLLATE
    /// NOCASE`), and each group's passages still best-first within it.
    /// Result columns add `g_key` there.
    public static func groups(
        _ query: SearchQuery, scope: SearchScope, after cursor: GroupCursor?, limit: Int,
        perGroup: Int, order: SearchOrder = .relevance, environment: Environment
    ) throws -> Statement? {
        if case .home(let sort, let direction) = order {
            return try homeOrderedGroups(
                query, scope: scope, after: cursor, limit: limit, perGroup: perGroup,
                sort: sort, direction: direction, environment: environment)
        }
        guard let hits = try hits(
            query, scope: scope, visibility: query.visibility,
            extra: ["d.reading_id IS NULL"], environment: environment)
        else { return nil }
        return groupPage(
            query, hits: hits, keyed: false,
            keyset: cursor == nil ? "" : "WHERE (g.g_best > ? OR (g.g_best = ? AND g.g_home > ?))",
            pageOrder: "g.g_best, g.g_home",
            sheetOrder: "top.g_best, top.home_id, top.rn",
            cursorArguments: cursor.map { [.real($0.best), .real($0.best), .text($0.homeID)] } ?? [],
            limit: limit, perGroup: perGroup)
    }

    /// **The group page's ONE statement** (the VX-819 ladder's F6) — the
    /// shape `groups` (relevance) and `homeOrderedGroups` (a home order)
    /// share: one walk of the matches (the scored CTE materialized and read
    /// twice), the groups keyset-paged, each group's top `perGroup` hits
    /// best-first (`rn`) with their snippets cut for the page only. The two
    /// orders differ ONLY in what is handed in: whether each group carries
    /// its home's key (`keyed` — `g_key`, off the hits' `home_key`), the
    /// keyset, and the page's and the sheet's ORDER BY. Relevance's text is
    /// the shipped statement, byte for byte.
    private static func groupPage(
        _ query: SearchQuery, hits: Hits, keyed: Bool, keyset: String,
        pageOrder: String, sheetOrder: String, cursorArguments: [Value],
        limit: Int, perGroup: Int
    ) -> Statement {
        let saved = savedAtStage("top", query)
        let sql = """
            WITH hits AS (\(hits.sql)),
            scored AS MATERIALIZED (
              SELECT h.*, \(scoreSQL(query)) AS score
              FROM hits h
            ),
            grouped AS (
              \(groupFacts(keyed: keyed))
            ),
            gpage AS (
              SELECT g.* FROM grouped g
              \(keyset)
              ORDER BY \(pageOrder)
              LIMIT ?
            ),
            ranked AS (
              SELECT s.*, g.g_best, g.g_hits, g.g_lines,\(keyed ? " g.g_key," : "")
                     ROW_NUMBER() OVER (
                       PARTITION BY s.home_id ORDER BY (s.kind = 'title'), s.score, s.doc_id
                     ) AS rn
              FROM scored s JOIN gpage g ON g.g_home = s.home_id
            ),
            top AS (
              SELECT * FROM ranked WHERE rn <= ?
            )
            SELECT top.*, snippet(search_fts, 0, char(2), char(3), '…', 16) AS snippet\(saved.column)
            FROM search_fts JOIN top ON top.doc_id = search_fts.rowid\(saved.join)
            WHERE search_fts MATCH ?
            ORDER BY \(sheetOrder)
            """
        let arguments = hits.arguments + cursorArguments
            + [.integer(Int64(limit)), .integer(Int64(max(1, perGroup))), .text(hits.match)]
        return Statement(sql: sql, arguments: arguments)
    }

    /// **The group facts, in ONE home** (VX-890 — the drift class the VX-819
    /// ladder's F6 closed for the grouped pages): per home over the `scored`
    /// CTE (alias `s`), its best score, every hit, its non-title hits (the
    /// "all N ›" count) and — under a home order (`keyed`) — its key. The
    /// group page's `grouped` CTE and `wornGroupFacts` both read THIS text, so
    /// what a lead worn group says can never drift from what the page's own
    /// groups say. The continuation lines carry the group page's CTE-body
    /// indent, so that statement stays the shipped text, byte for byte.
    private static func groupFacts(keyed: Bool) -> String {
        """
        SELECT s.home_id AS g_home, MIN(s.score) AS g_best, COUNT(*) AS g_hits,
                 SUM(s.kind <> 'title') AS g_lines\(keyed ? ", MIN(s.home_key) AS g_key" : "")
          FROM scored s
          GROUP BY s.home_id
        """
    }

    /// **The group page under a HOME order** (VX-820) — `groups`' own
    /// statement (`groupPage`, one walk of the matches — the scored CTE
    /// materialized and read twice), each group keyed by its home's key
    /// (`home_key` off the already-joined `c`), the groups ordered and
    /// keyset-paged on the HOME's key and id
    /// instead of the best score. The passages inside each group keep their
    /// best-first order (`rn`), so the order re-ranks groups and never
    /// reshuffles a note's own lines.
    private static func homeOrderedGroups(
        _ query: SearchQuery, scope: SearchScope, after cursor: GroupCursor?, limit: Int,
        perGroup: Int, sort: Queries.LibrarySort, direction: SortDirection, environment: Environment
    ) throws -> Statement? {
        guard let hits = try hits(
            query, scope: scope, visibility: query.visibility,
            extra: ["d.reading_id IS NULL"], homeKey: sort.keyExpression(over: "c"),
            environment: environment)
        else { return nil }
        let collation = sort.keyCollation
        let dir = direction == .desc ? "DESC" : "ASC"
        let comparison = direction == .desc ? "<" : ">"
        // Every hit of a group shares its home, so MIN(home_key) IS the key.
        return groupPage(
            query, hits: hits, keyed: true,
            keyset: cursor == nil ? "" : "WHERE (g.g_key\(collation), g.g_home) \(comparison) (?, ?)",
            pageOrder: "g.g_key\(collation) \(dir), g.g_home \(dir)",
            sheetOrder: "top.g_key\(collation) \(dir), top.home_id \(dir), top.rn",
            cursorArguments: cursor.map { [.text($0.key ?? ""), .text($0.homeID)] } ?? [],
            limit: limit, perGroup: perGroup)
    }

    /// **The homes' keys under a home order** (VX-820 — the worn-day merge:
    /// a nameless note WEARING the named day with no index hit has no row in
    /// the group statement, so its place among the groups is decided in
    /// Swift from its key — `SearchOrder.precedes`). Bounded by the ids.
    /// Result columns: id, home_key.
    public static func homeKeys(idsJSON: String, order: SearchOrder) -> Statement? {
        guard let key = order.homeKey(over: "c") else { return nil }
        return Statement(
            sql: """
                SELECT c.id AS id, \(key) AS home_key
                FROM json_each(?) j CROSS JOIN container c ON c.id = j.value
                """,
            arguments: [.text(idsJSON)])
    }

    /// **The worn notes' TRUE group facts** (ladder round 1, MINOR-1): for
    /// the notes a worn day names that did not rank onto the group page,
    /// what their groups would have said — `(g_home, g_best, g_hits,
    /// g_lines)` — in ONE counts-style statement over the SAME hits builder
    /// and the page's own group facts (`groupFacts`, VX-890 — never a
    /// restatement beside them); the dispositions' adopted shape, never
    /// per-note queries. The lead
    /// groups then carry a real "all N ›" road instead of a fabricated
    /// 1/0 stub (R-13o-9), and the page's keyset cursor stays untouched.
    /// nil when the text half cannot match anything (a worn-only question —
    /// the 1-hit head is then honest). Cost: one walk of the matches
    /// restricted to the named homes (∝ the matches, the hits' own class).
    public static func wornGroupFacts(
        _ query: SearchQuery, scope: SearchScope, homeIDsJSON: String,
        environment: Environment
    ) throws -> Statement? {
        guard let hits = try hits(
            query, scope: scope, visibility: query.visibility,
            extra: ["d.reading_id IS NULL", "c.id IN (SELECT value FROM json_each(?))"],
            environment: environment)
        else { return nil }
        // MATERIALIZED (the counts statement's own precedent): flattened
        // into the aggregate, bm25() would leave its FTS query context and
        // SQLite refuses it ("unable to use function bm25").
        let sql = """
            WITH hits AS MATERIALIZED (\(hits.sql)),
            scored AS (
              SELECT h.*, \(scoreSQL(query)) AS score
              FROM hits h
            )
            \(groupFacts(keyed: false))
            """
        return Statement(sql: sql, arguments: hits.arguments + [.text(homeIDsJSON)])
    }

    // MARK: - The counts (13o U2 — the band's honest per-kind numbers)

    /// **What the whole question finds, per kind** — counted over the SAME
    /// hits the pages list (one builder), under the archived facet ON, so the
    /// living numbers and the "+ archived" numbers come from one walk:
    /// books (distinct books a book or chapter hit names) · notes (distinct
    /// note homes, plus the nameless notes the worn-day arm found — confirmed
    /// in Swift by the one display brain, so their ids come in as JSON
    /// arrays, the living ones and all of them) · passages (a note's
    /// non-title hits) · scraps (a scraps group's non-title hits) ·
    /// archived_places (distinct homes or books any ARCHIVED hit lands in —
    /// what the facet would add).
    ///
    /// Result columns: books, notes, passages, scraps, all_books, all_notes,
    /// all_passages, all_scraps, archived_places.
    ///
    /// 13o U3 — the TAG-ASSOCIATION JOIN's books fold into the books counts
    /// exactly as the worn-day notes fold into the notes (JSON id arrays,
    /// decided in Swift by `SearchTagAssociation`): living, all, and the
    /// archived ones among what the facet would add. `[]` (the default) adds
    /// none — every pre-U3 caller reads unchanged.
    public static func counts(
        _ query: SearchQuery, scope: SearchScope, wornLivingNoteIDs: String, wornAllNoteIDs: String,
        wornArchivedNoteIDs: String, associatedLivingBookIDs: String = "[]",
        associatedAllBookIDs: String = "[]", associatedArchivedBookIDs: String = "[]",
        environment: Environment
    ) throws -> Statement? {
        guard let hits = try hits(query, scope: scope, visibility: .includingArchived, environment: environment)
        else { return nil }
        let book = "h.reading_id IS NOT NULL"
        let note = "h.reading_id IS NULL AND h.home_kind = 'post'"
        let pool = "h.reading_id IS NULL AND h.home_kind = 'pool'"
        // VX-72 (P-VX83-C3): under the commits facet a savepoint hit counts as
        // its OWN kind — `passages` and `scraps` stay the living text, and the
        // savepoints are said beside them ("N savepoints"). Off the facet no
        // savepoint is a hit and the shipped text stands.
        let line = query.includesSavepoints ? "h.kind NOT IN ('title', 'savepoint')" : "h.kind <> 'title'"
        let savepointCounts = query.includesSavepoints ? """
            ,
              (SELECT COUNT(*) FROM hits h WHERE h.reading_id IS NULL AND h.kind = 'savepoint' AND NOT h.archived) AS savepoints,
              (SELECT COUNT(*) FROM hits h WHERE h.reading_id IS NULL AND h.kind = 'savepoint') AS all_savepoints
            """ : ""
        let sql = """
            WITH hits AS MATERIALIZED (\(hits.sql))
            SELECT
              (SELECT COUNT(DISTINCT k.id) FROM (
                 SELECT h.reading_id AS id FROM hits h WHERE \(book) AND NOT h.archived
                 UNION ALL SELECT value FROM json_each(?)) k) AS books,
              (SELECT COUNT(DISTINCT n.id) FROM (
                 SELECT h.home_id AS id FROM hits h WHERE \(note) AND NOT h.archived
                 UNION ALL SELECT value FROM json_each(?)) n) AS notes,
              (SELECT COUNT(*) FROM hits h WHERE \(note) AND \(line) AND NOT h.archived) AS passages,
              (SELECT COUNT(*) FROM hits h WHERE \(pool) AND \(line) AND NOT h.archived) AS scraps,
              (SELECT COUNT(DISTINCT k.id) FROM (
                 SELECT h.reading_id AS id FROM hits h WHERE \(book)
                 UNION ALL SELECT value FROM json_each(?)) k) AS all_books,
              (SELECT COUNT(DISTINCT n.id) FROM (
                 SELECT h.home_id AS id FROM hits h WHERE \(note)
                 UNION ALL SELECT value FROM json_each(?)) n) AS all_notes,
              (SELECT COUNT(*) FROM hits h WHERE \(note) AND \(line)) AS all_passages,
              (SELECT COUNT(*) FROM hits h WHERE \(pool) AND \(line)) AS all_scraps,
              (SELECT COUNT(DISTINCT p.id) FROM (
                 SELECT COALESCE(h.reading_id, h.home_id) AS id FROM hits h WHERE h.archived
                 UNION ALL SELECT value FROM json_each(?)
                 UNION ALL SELECT value FROM json_each(?)) p) AS archived_places\(savepointCounts)
            """
        return Statement(
            sql: sql,
            arguments: hits.arguments
                + [.text(associatedLivingBookIDs), .text(wornLivingNoteIDs),
                   .text(associatedAllBookIDs), .text(wornAllNoteIDs),
                   .text(wornArchivedNoteIDs), .text(associatedArchivedBookIDs)])
    }

    // MARK: - The worn-day arm (R-13o-6)

    /// The NOTES that may wear the query's day, two statements — the dated
    /// notes by their `entry_date` key (seeks on `idx_container_entry_date`),
    /// and the undated ones by their creation instant (range seeks on v1_22's
    /// `idx_container_undated_created`). The caller confirms each row with
    /// the ONE display brain (`DisplayTitle` — nameless, and wearing this
    /// day), so no SQL twin of the display rule exists. Both carry the same
    /// scope / facet / filter predicates as the passages, at NOTE level.
    ///
    /// Result columns: id, title, entry_date, created_at, archived.
    public static func wornDay(
        _ query: SearchQuery, scope: SearchScope,
        dayKeys: [String], createdWindows: [(start: String, end: String)],
        environment: Environment
    ) -> [Statement] {
        var common: [String] = []
        var commonArguments: [Value] = []
        let wing = environment.wingScope("c.wing_id", scope.wings)
        common.append(wing.sql)
        commonArguments += wing.arguments
        switch scope.within {
        case .library:
            break
        case .note(let id):
            common.append("c.id = ?")
            commonArguments.append(.text(id))
        case .book(let id):
            if let gathering = environment.gathering {
                // 13o U3 (ruling B): a gathering's assembled members.
                let clause = gathering.clause
                common.append(clause.sql)
                commonArguments += clause.arguments
            } else {
                common.append("""
                    c.id IN (SELECT rp.post_id FROM reading_post rp
                              WHERE rp.reading_id = ? AND rp.deleted_at IS NULL AND rp.status = 'member')
                    """)
                commonArguments.append(.text(id))
            }
        }
        common += noteVisibility(query.visibility, environment: environment)
        if let filter = query.filter {
            let composed = composeFilter(filter, level: .note, wings: scope.wings, environment: environment)
            common.append(composed.sql)
            commonArguments += composed.arguments
        }
        let tail = common.isEmpty ? "" : "\n  AND " + common.joined(separator: "\n  AND ")
        var statements: [Statement] = []
        if !dayKeys.isEmpty {
            statements.append(Statement(
                sql: """
                    SELECT c.id, c.title, c.entry_date, c.created_at, (c.archived_at IS NOT NULL) AS archived
                    FROM container c
                    WHERE c.deleted_at IS NULL AND +c.kind = 'post'
                      AND c.entry_date IN (\(dayKeys.map { _ in "?" }.joined(separator: ", ")))\(tail)
                    ORDER BY c.id
                    """,
                arguments: dayKeys.map { .text($0) } + commonArguments))
        }
        if !createdWindows.isEmpty {
            // One RANGE per window, UNION ALL'd: each arm is a seek on the
            // partial index (an OR of ranges would let the planner walk it).
            let arm = """
                SELECT c.id, c.title, c.entry_date, c.created_at, (c.archived_at IS NOT NULL) AS archived
                FROM container c
                WHERE c.deleted_at IS NULL AND (c.entry_date IS NULL OR c.entry_date = '')
                  AND c.created_at >= ? AND c.created_at < ?
                  AND +c.kind = 'post'\(tail)
                """
            statements.append(Statement(
                sql: createdWindows.map { _ in arm }.joined(separator: "\nUNION ALL\n"),
                arguments: createdWindows.flatMap { [Value.text($0.start), .text($0.end)] + commonArguments }))
        }
        return statements
    }

    /// The archived facet at NOTE level over the container `c` — the worn-day
    /// arm's own clauses (factored, byte-identical, at VX-84a so the text-less
    /// TAG road reads the same rule): living leaves archived notes out; with
    /// the facet on, saved VERSIONS stay fenced.
    static func noteVisibility(_ visibility: SearchVisibility, environment: Environment) -> [String] {
        switch visibility {
        case .living:
            ["c.archived_at IS NULL"]
        case .includingArchived:
            ["NOT (\(environment.versionPredicate("c")))"]
        case .archivedOnly:
            ["c.archived_at IS NOT NULL", "NOT (\(environment.versionPredicate("c")))"]
        }
    }

    // MARK: - The text-less TAG road (VX-84a — the 13o follow-up run's D-1)

    /// **What the catalog's own listing composes when a `#tag` is typed with
    /// no words** (VX-84 — her report: *"searching a tag is not revealing the
    /// notes tagged that at all"*; the provisional call D-1 in
    /// `notes/plans/fixes/vx-83-search-followup.md`: a tag alone NARROWS THE
    /// LIBRARY like a day does). The FTS road needs words (P-13o-U1-7 stands
    /// for it); this is the composer's text-less road, served as a NARROWING
    /// the listing statements wrap — the notes page keeps its own sort and
    /// keyset, the blocks list its own order — so nothing here ranks.
    ///
    /// Two halves, one truth:
    /// - **`driver`** — the PLAN: a `SELECT … AS tagged_id` of the ids the typed
    ///   tags name (each typed `#path`'s SUBTREE, its root found by a range on
    ///   `uq_tag_path_live`, its applications by tag id — `post_tag` for
    ///   notes, `block_tag` for blocks; several tags INTERSECT). A listing
    ///   drives from it (`CROSS JOIN`), so a page costs ∝ the tag's
    ///   applications — never a walk of the wing's notes looking for tagged
    ///   ones (measured: the VX-84a seam record).
    /// - **`conditions`** — the TRUTH: the whole question over the listing's
    ///   aliases (`c` the note or home container; `b` the block) — liveness,
    ///   the wing ALWAYS (scraps homes in every wing, P-13o-U1-5), the
    ///   archived facet, and the filter half read by the one `composeFilter`
    ///   (the typed tags again — the driver is only the plan's shape — plus an
    ///   armed day, a book-state facet, …).
    ///
    /// nil when the question takes the WORDS road (`asksWords` — the answer
    /// sheet's; since VX-954 a word list that folds to nothing beside a tag
    /// does NOT, so `— #flora` narrows exactly as `#flora`) or has no typed
    /// tag to drive from.
    public struct ListingNarrowing: Equatable, Sendable {
        public let driver: String
        public let driverArguments: [Value]
        public let conditions: String
        public let conditionArguments: [Value]
    }

    /// Which listing a narrowing is for.
    public enum ListingKind: Sendable {
        /// The notes listing: `c` is the note (`post_tag` drives).
        case notes
        /// The blocks listing: `b` the block, `c` its placement's home
        /// (`block_tag` drives) — the Blocks scope, by BLOCK-level tags.
        case blocks
    }

    public static func listingNarrowing(
        _ query: SearchQuery, kind: ListingKind, wingID: String, environment: Environment
    ) -> ListingNarrowing? {
        listingNarrowing(query, kind: kind, wings: .one(wingID), environment: environment)
    }

    /// `listingNarrowing` over one wing or the All Wings Library's span: each
    /// typed `#path` drives from that path's tag in every wing of the span
    /// (R-1036-13 — each wing's own tag of that path; the subtree walk keeps
    /// each wing's subtree its own).
    public static func listingNarrowing(
        _ query: SearchQuery, kind: ListingKind, wings: WingSpan, environment: Environment
    ) -> ListingNarrowing? {
        guard !asksWords(query), let filter = query.filter else { return nil }
        let paths = drivingTagPaths(filter)
        guard !paths.isEmpty else { return nil }
        let rootWing = environment.wingScope("root.wing_id", wings)
        let applications = kind == .notes
            ? ("pt.post_id", "CROSS JOIN post_tag pt ON pt.tag_id = applied.id AND pt.deleted_at IS NULL")
            : ("bt.block_id", "CROSS JOIN block_tag bt ON bt.tag_id = applied.id AND bt.deleted_at IS NULL")
        // DISTINCT, twice over (both measured at the seam): a note wearing a
        // tag AND its child is in the subtree twice and must list once; and
        // SQLite never flattens a DISTINCT subquery into the outer join, so
        // the driver keeps its own order (root → applied → applications by
        // tag id) instead of being inverted into a scan of EVERY live
        // application in the store.
        let one = """
            SELECT DISTINCT \(applications.0) AS tagged_id \(appliedTags(join: "CROSS JOIN"))
                      \(applications.1)
                     WHERE root.deleted_at IS NULL AND root.path = ? COLLATE NOCASE AND \(rootWing.sql)
            """
        let driver = paths.map { _ in one }.joined(separator: "\nINTERSECT\n")
        let driverArguments = paths.flatMap { [Value.text($0)] + rootWing.arguments }

        var conditions: [String]
        var arguments: [Value] = []
        switch kind {
        case .notes:
            let wing = environment.wingScope("c.wing_id", wings)
            // `+c.kind` (the worn-day arm's precedent): the kind index must
            // never be the road to `c` — measured at the seam, a flattened
            // driver let the planner search `c` BY KIND per application in
            // the never-touched arm (∝ the wing's notes); the join's PK seek
            // is the only road left.
            conditions = ["+c.kind = 'post'", "c.deleted_at IS NULL", wing.sql]
            arguments += wing.arguments
            conditions += noteVisibility(query.visibility, environment: environment)
            let composed = composeFilter(filter, level: .note, wings: wings, environment: environment)
            conditions.append(composed.sql)
            arguments += composed.arguments
        case .blocks:
            let wing = environment.wingScope("c.wing_id", wings)
            conditions = ["b.deleted_at IS NULL", "c.deleted_at IS NULL", "(c.kind = 'pool' OR \(wing.sql))"]
            arguments += wing.arguments
            switch query.visibility {
            case .living:
                conditions += ["c.archived_at IS NULL", "b.archived_at IS NULL"]
            case .includingArchived:
                conditions.append("NOT (\(environment.versionPredicate("c")))")
            case .archivedOnly:
                conditions += ["(c.archived_at IS NOT NULL OR b.archived_at IS NOT NULL)",
                               "NOT (\(environment.versionPredicate("c")))"]
            }
            let composed = composeFilter(filter, level: .block, wings: wings, environment: environment)
            conditions.append(composed.sql)
            arguments += composed.arguments
        }
        return ListingNarrowing(
            driver: driver, driverArguments: driverArguments,
            conditions: conditions.joined(separator: "\n  AND "), conditionArguments: arguments)
    }

    /// The tags a text-less question can DRIVE from: the typed `#path`s of
    /// its top-level conjunction (never one under `any`/`not` — those narrow,
    /// they cannot enumerate).
    static func drivingTagPaths(_ filter: SearchFilter) -> [String] {
        switch filter {
        case .tagPath(let path): [path]
        case .all(let children): children.flatMap(drivingTagPaths)
        default: []
        }
    }

    /// **The text-less road's counts** (VX-84a — the band stays honest under a
    /// tag alone): the narrowed notes and blocks, living and with the
    /// archived facet on, each one walk of its driver. nil when the question
    /// is not text-less-with-a-tag. Result columns: notes, all_notes, blocks,
    /// all_blocks.
    public static func listingCounts(
        _ query: SearchQuery, wingID: String, environment: Environment
    ) -> Statement? {
        listingCounts(query, wings: .one(wingID), environment: environment)
    }

    /// `listingCounts` over one wing or the All Wings Library's span.
    public static func listingCounts(
        _ query: SearchQuery, wings: WingSpan, environment: Environment
    ) -> Statement? {
        var living = query
        living.visibility = .living
        var everything = query
        everything.visibility = .includingArchived
        guard let notes = listingNarrowing(living, kind: .notes, wings: wings, environment: environment),
              let allNotes = listingNarrowing(everything, kind: .notes, wings: wings, environment: environment),
              let blocks = listingNarrowing(living, kind: .blocks, wings: wings, environment: environment),
              let allBlocks = listingNarrowing(everything, kind: .blocks, wings: wings, environment: environment)
        else { return nil }
        func noteCount(_ n: ListingNarrowing) -> String {
            """
            (SELECT COUNT(*) FROM (\(n.driver)) t
               CROSS JOIN container c ON c.id = t.tagged_id
              WHERE \(n.conditions))
            """
        }
        func blockCount(_ n: ListingNarrowing) -> String {
            """
            (SELECT COUNT(*) FROM (\(n.driver)) t
               CROSS JOIN block b ON b.id = t.tagged_id
               JOIN container_block pl ON pl.block_id = b.id AND pl.deleted_at IS NULL
               JOIN container c ON c.id = pl.container_id
              WHERE \(n.conditions))
            """
        }
        let sql = """
            SELECT \(noteCount(notes)) AS notes, \(noteCount(allNotes)) AS all_notes,
                   \(blockCount(blocks)) AS blocks, \(blockCount(allBlocks)) AS all_blocks
            """
        var arguments: [Value] = []
        for n in [notes, allNotes, blocks, allBlocks] {
            arguments += n.driverArguments + n.conditionArguments
        }
        return Statement(sql: sql, arguments: arguments)
    }

    /// **The wing's live tag vocabulary** (VX-84b — the tag OFFER's
    /// candidates; `SearchTagOffer` decides in Swift, the index's own
    /// sameness). ∝ the wing's tags — the class the typed tag's own path
    /// lookup already pays per keystroke (`typedTagPaths` reads the same
    /// index). Result column: path.
    public static func wingTagVocabulary(wingID: String, environment: Environment) -> Statement {
        wingTagVocabulary(wings: .one(wingID), environment: environment)
    }

    /// The vocabulary over one wing or the All Wings Library's span — a path
    /// two wings share lists once per wing (the offer's own sameness keeps
    /// one offer per path).
    public static func wingTagVocabulary(wings: WingSpan, environment: Environment) -> Statement {
        let wing = environment.wingScope("t.wing_id", wings)
        return Statement(
            sql: """
                SELECT t.path FROM tag t
                WHERE t.deleted_at IS NULL AND \(wing.sql)
                ORDER BY t.path
                """,
            arguments: wing.arguments)
    }

    // MARK: - The tag-association join's reads (13o U3 — the 13i sitting record §12)

    /// **The typed tag's stored paths** in the scope's wing — live, matched
    /// case-insensitively (the typed `#path`'s letter everywhere in search,
    /// P-13o-U1-9). Result column: path.
    public static func typedTagPaths(
        _ path: String, wingID: String, environment: Environment
    ) -> Statement {
        typedTagPaths(path, wings: .one(wingID), environment: environment)
    }

    /// `typedTagPaths` over one wing or the All Wings Library's span.
    public static func typedTagPaths(
        _ path: String, wings: WingSpan, environment: Environment
    ) -> Statement {
        let wing = environment.wingScope("t.wing_id", wings)
        return Statement(
            sql: """
                SELECT t.path FROM tag t
                WHERE t.deleted_at IS NULL AND \(wing.sql) AND t.path = ? COLLATE NOCASE
                ORDER BY t.path
                """,
            arguments: wing.arguments + [.text(path)])
    }

    /// **The live paths of the tags a set of readings references** (their
    /// rules' terms and their outflows), in the scope's wing — bounded by the
    /// ids (`idsJSON`, a JSON array). Result columns: id, path.
    public static func tagPaths(
        idsJSON: String, wingID: String, environment: Environment
    ) -> Statement {
        tagPaths(idsJSON: idsJSON, wings: .one(wingID), environment: environment)
    }

    /// `tagPaths` over one wing or the All Wings Library's span.
    public static func tagPaths(
        idsJSON: String, wings: WingSpan, environment: Environment
    ) -> Statement {
        let wing = environment.wingScope("t.wing_id", wings)
        return Statement(
            sql: """
                SELECT t.id, t.path
                FROM json_each(?) j CROSS JOIN tag t ON t.id = j.value AND t.deleted_at IS NULL
                WHERE \(wing.sql)
                """,
            arguments: [.text(idsJSON)] + wing.arguments)
    }

    /// **The association's CANDIDATES** — the scope wing's live readings
    /// that carry a rule or an outflow, under the archived facet and the
    /// query's filter half read at READING level (the mode facets narrow
    /// them; a family or kind that is not a book's, or a day, excludes
    /// them; a tag term is the association's own KEY, decided in Swift by
    /// `SearchTagAssociation`). ∝ the wing's readings (the Bookcase's own
    /// class). nil outside the Library scope — a book's search has no
    /// association to surface. Result columns: id, name, query_spec,
    /// auto_tag_ids, archived.
    public static func associationCandidates(
        _ query: SearchQuery, scope: SearchScope, environment: Environment
    ) -> Statement? {
        guard case .library = scope.within else { return nil }
        let wing = environment.wingScope("r.wing_id", scope.wings)
        var conditions = [
            "r.deleted_at IS NULL", wing.sql,
            "(r.query_spec IS NOT NULL OR r.auto_tag_ids IS NOT NULL)",
        ]
        var arguments = wing.arguments
        switch query.visibility {
        case .living: conditions.append("r.archived_at IS NULL")
        case .includingArchived: break
        case .archivedOnly: conditions.append("r.archived_at IS NOT NULL")
        }
        if let filter = query.filter {
            let composed = composeFilter(filter, level: .reading, wings: scope.wings, environment: environment)
            conditions.append(composed.sql)
            arguments += composed.arguments
        }
        return Statement(
            sql: """
                SELECT r.id, r.name, r.query_spec, r.auto_tag_ids, (r.archived_at IS NOT NULL) AS archived
                FROM reading r
                WHERE \(conditions.joined(separator: "\n  AND "))
                ORDER BY r.id
                """,
            arguments: arguments)
    }

    // MARK: - The filter half

    enum Level {
        /// A passage row: the doc `d`, its home container `c`, block `b`,
        /// reading `r`.
        case passage
        /// A note row: the container `c` alone (the worn-day arm).
        case note
        /// A reading row `r` alone (13o U3 — the association's candidates).
        case reading
        /// A BLOCK row (VX-84a — the text-less TAG road's blocks listing):
        /// the block `b` and its placement's home container `c`. A tag term
        /// is the BLOCK's own (block-level, `block_tag` — the Blocks scope's
        /// D-1 reading); the home answers starred / day / family as a
        /// passage's does; a block is no book and no indexed doc.
        case block
    }

    static func composeFilter(
        _ filter: SearchFilter, level: Level, wingID: String, environment: Environment
    ) -> (sql: String, arguments: [Value]) {
        composeFilter(filter, level: level, wings: .one(wingID), environment: environment)
    }

    /// `composeFilter` over one wing or the All Wings Library's span: a typed
    /// `#path` names that path's tag in every wing of the span (R-1036-13).
    static func composeFilter(
        _ filter: SearchFilter, level: Level, wings: WingSpan, environment: Environment
    ) -> (sql: String, arguments: [Value]) {
        switch filter {
        case .all(let children):
            guard !children.isEmpty else { return ("1", []) }
            let parts = children.map { composeFilter($0, level: level, wings: wings, environment: environment) }
            return ("(" + parts.map(\.sql).joined(separator: " AND ") + ")", parts.flatMap(\.arguments))
        case .any(let children):
            guard !children.isEmpty else { return ("0", []) }
            let parts = children.map { composeFilter($0, level: level, wings: wings, environment: environment) }
            return ("(" + parts.map(\.sql).joined(separator: " OR ") + ")", parts.flatMap(\.arguments))
        case .not(let inner):
            let part = composeFilter(inner, level: level, wings: wings, environment: environment)
            return ("NOT COALESCE(" + part.sql + ", 0)", part.arguments)
        case .tagPath(let path):
            // A reading row is not tagged: the typed tag is the association's
            // KEY there (`SearchTagAssociation` decides), never a constraint.
            if level == .reading { return ("1", []) }
            let rootWing = environment.wingScope("root.wing_id", wings)
            return tagSubtree(
                root: "root.path = ? COLLATE NOCASE AND \(rootWing.sql)",
                rootArguments: [.text(path)] + rootWing.arguments, level: level)
        case .tag(let id):
            if level == .reading { return ("1", []) }
            return tagSubtree(root: "root.id = ?", rootArguments: [.text(id)], level: level)
        case .starred:
            // "The NOTE is starred" — a reading row is no note.
            if level == .reading { return ("0", []) }
            let ids = environment.starredNoteIDs
            guard !ids.isEmpty else { return ("0", []) }
            return ("c.id IN (" + ids.map { _ in "?" }.joined(separator: ", ") + ")", ids.map { .text($0) })
        case .days(let range):
            // A book carries no edit stamp — an armed day excludes books at
            // every level (the passage level's own answer for a book hit).
            if level == .reading { return ("0", []) }
            switch range.field {
            case .edited:
                return ("COALESCE(" + environment.editedOn("c") + ", 0)",
                        [.text(range.start), .text(range.end), .text(range.start), .text(range.end)])
            case .created:
                return ("(c.created_at >= ? AND c.created_at < ?)", [.text(range.start), .text(range.end)])
            }
        case .family(let family):
            switch (family, level) {
            case (.notes, .reading), (.scraps, .reading): return ("0", [])
            case (.notes, _): return ("c.kind = 'post'", [])
            case (.scraps, _): return ("c.kind = 'pool'", [])
            case (.books, .passage): return ("d.reading_id IS NOT NULL", [])
            case (.books, .note), (.books, .block): return ("0", [])
            case (.books, .reading): return ("1", [])
            }
        case .docKind(let kind):
            switch level {
            case .passage: return ("d.kind = ?", [.text(kind.rawValue)])
            // A worn-day hit is a NAME-level hit with no doc behind it.
            case .note: return (kind == .title ? "1" : "0", [])
            // An associated reading is a BOOK-level answer.
            case .reading: return (kind == .book ? "1" : "0", [])
            // A listed block is no indexed doc (VX-84a).
            case .block: return ("0", [])
            }
        case .bookState(let state):
            let fact = bookStateSQL(state, alias: "r", environment: environment)
            switch level {
            // Only a book or chapter hit names a reading row (`r` is joined
            // for those alone) — a facet narrows the answer to books.
            case .passage: return ("(d.reading_id IS NOT NULL AND r.id IS NOT NULL AND \(fact))", [])
            case .note, .block: return ("0", [])
            case .reading: return ("(\(fact))", [])
            }
        }
    }

    /// A mode facet as a fact over a reading alias (the № census's reading,
    /// `BookcaseSolo`; living is intake's own predicate from its one home).
    static func bookStateSQL(_ state: SearchBookState, alias r: String, environment: Environment) -> String {
        switch state {
        case .gathering: "\(r).kind = 'gathering'"
        case .living: environment.livingBook(r)
        case .owned: "(\(r).kind = 'book' AND \(r).owned = 1)"
        case .finished: "\(r).locked = 1"
        case .sealed: "\(r).sealed_at IS NOT NULL"
        }
    }

    /// **The subtree walk's FROM clause, one copy** (VX-84a factored it out
    /// of `tagSubtree`, byte-identical, so the text-less road's driver reads
    /// the same walk): driven FROM THE ROOT — the applied tags are found by a
    /// RANGE on `uq_tag_path_live (wing_id, path)` — [path, path || '0') holds
    /// every path that starts with the root's ('0' follows '/') — and the exact
    /// subtree test is the residual; then the applications by tag id. Cost ∝
    /// the subtree's applications, never every tag application.
    static let appliedTagsSQL = appliedTags(join: "JOIN")

    /// The walk with its JOIN keyword named: `JOIN` is the shipped text, byte
    /// for byte; the text-less road's DRIVER asks for `CROSS JOIN`, which
    /// pins the planner to the order the walk is written in (root → applied →
    /// the applications by tag id) — measured at the seam, a free order let
    /// it scan every live application in the store to satisfy DISTINCT.
    static func appliedTags(join: String) -> String {
        """
        FROM tag root
                  \(join) tag applied ON applied.wing_id = root.wing_id AND applied.deleted_at IS NULL
                   AND applied.path >= root.path AND applied.path < root.path || '0'
                   AND (applied.path = root.path
                        OR substr(applied.path, 1, length(root.path) + 1) = root.path || '/')
        """
    }

    /// A tag term, SUBTREE-matched through the root's LIVE path (the
    /// gathering rule's own reading — `ruleSQL`'s letter, wing-scoped: the
    /// applied tag shares the root's wing). A note matches by its own tags; a
    /// passage also by its BLOCK's own tags ("everything tagged X UNIONs the
    /// two"). The subqueries are uncorrelated: materialized once per query,
    /// ∝ the subtree's applications.
    private static func tagSubtree(
        root: String, rootArguments: [Value], level: Level
    ) -> (sql: String, arguments: [Value]) {
        let applied = appliedTagsSQL
        let notes = """
            c.id IN (SELECT pt.post_id \(applied)
                      JOIN post_tag pt ON pt.tag_id = applied.id AND pt.deleted_at IS NULL
                     WHERE root.deleted_at IS NULL AND \(root))
            """
        switch level {
        case .reading:
            return ("1", [])  // unreachable: `composeFilter` answers a reading row first
        case .note:
            return ("COALESCE(" + notes + ", 0)", rootArguments)
        case .block:
            // VX-84a: a listed block by its OWN tags (block-level only).
            let blocks = """
                b.id IN (SELECT bt.block_id \(applied)
                          JOIN block_tag bt ON bt.tag_id = applied.id AND bt.deleted_at IS NULL
                         WHERE root.deleted_at IS NULL AND \(root))
                """
            return ("COALESCE(" + blocks + ", 0)", rootArguments)
        case .passage:
            let blocks = """
                d.block_id IN (SELECT bt.block_id \(applied)
                                JOIN block_tag bt ON bt.tag_id = applied.id AND bt.deleted_at IS NULL
                               WHERE root.deleted_at IS NULL AND \(root))
                """
            return ("(COALESCE(" + notes + ", 0) OR COALESCE(" + blocks + ", 0))",
                    rootArguments + rootArguments)
        }
    }

    // MARK: - Snippets

    /// The snippet markers the page statement asks FTS5 for (STX / ETX —
    /// control characters no text she writes carries).
    static let matchOpen: Character = "\u{2}"
    static let matchClose: Character = "\u{3}"

    /// A marked snippet → its segments (matched runs flagged).
    public static func snippetSegments(_ marked: String) -> [SearchSnippetSegment] {
        var segments: [SearchSnippetSegment] = []
        var current = ""
        var inMatch = false
        for ch in marked {
            if ch == matchOpen || ch == matchClose {
                if !current.isEmpty { segments.append(SearchSnippetSegment(text: current, isMatch: inMatch)) }
                current = ""
                inMatch = ch == matchOpen
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { segments.append(SearchSnippetSegment(text: current, isMatch: inMatch)) }
        return segments
    }
}

/// One run of a hit's snippet — matched words flagged, so a face draws the
/// highlight in its own idiom (no markup crosses the seam).
public struct SearchSnippetSegment: Equatable, Sendable {
    public let text: String
    public let isMatch: Bool
}

extension SearchSnippetSegment {
    /// **The words a landing arms the find bar with** (VX-86; the
    /// provisional call D-3, `notes/plans/fixes/vx-83-search-followup.md`).
    ///
    /// FTS5 marks EACH matched term's occurrence as its own run, so
    /// "sherlock holmes" over "…Sherlock Holmes…" arrives as
    /// `[Sherlock][ ][Holmes]`. The needle is the snippet's first CONTIGUOUS
    /// matched span: matched runs separated only by a span gap (`isSpanGap`
    /// — horizontal whitespace of any length, or a separator of at most two
    /// characters such as "-" or ", ") coalesce, as written ("Sherlock
    /// Holmes" — case and spacing preserved, so the find bar's literal search
    /// meets the text); any other gap — another word, longer punctuation, a
    /// NEWLINE (I4 content; the find bar holds one line) — ends the span, so
    /// scattered terms keep the first run (the bar cannot hold a
    /// disjunction). nil when nothing is marked.
    ///
    /// One pure home so the phone's search face lands the same words.
    public static func firstMatchedSpan(_ segments: [SearchSnippetSegment]) -> String? {
        guard let first = segments.firstIndex(where: \.isMatch) else { return nil }
        var span = segments[first].text
        var i = first + 1
        while i < segments.count {
            let segment = segments[i]
            if segment.isMatch {
                span += segment.text               // two marked runs abutting
                i += 1
            } else if i + 1 < segments.count, segments[i + 1].isMatch,
                      isSpanGap(segment.text) {
                span += segment.text + segments[i + 1].text
                i += 2
            } else {
                break
            }
        }
        let trimmed = span.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// A gap the span crosses, kept AS WRITTEN so the literal find still
    /// lands: horizontal whitespace of any length, or a SHORT separator of
    /// at most 2 characters — "-", ", ", and the Markdown emphasis gaps
    /// " _" / "_ " that the VX-83 walk found arming "always" alone from the
    /// seeded "always _the_ woman" (§WALK JUDGMENT, F-W-2). A newline of any
    /// kind always ends the span — the find bar holds one line (I4: newlines
    /// are content; P-VX83-1). PROVISIONAL P-VX83-W2: this ≤ 2-character
    /// widening of D-3's whitespace-only letter.
    private static func isSpanGap(_ text: String) -> Bool {
        guard !text.isEmpty, !text.contains(where: \.isNewline) else { return false }
        return text.allSatisfy(\.isWhitespace) || text.count <= 2
    }
}
