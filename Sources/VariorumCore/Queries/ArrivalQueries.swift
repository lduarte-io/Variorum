import Foundation
import GRDB

// THE ARRIVALS' read side: what waits at a book's door, for its face and for the
// MCP door's `list_arrivals`. The face is INVISIBLE when this answers zero.
//
// ONE fetch answers both halves the face needs: the COUNT the line says, and
// the first `limit` pending rows the expansion lists (`limit: 0` = the count
// alone — the collapsed line, which is the common occupied state, never pays
// for a listing it does not draw).
//
// ── P1, said exactly ─────────────────────────────────────────────────────────
// Both statements are DRIVEN by the book's own rows: `reading_post` is entered
// through a book-scoped index SEARCH (`reading_id = ?`, live rows), and each
// candidate's note is a primary-key SEEK (`CROSS JOIN` is SQLite's join-order
// directive — the `smartMembershipSQL` precedent: without it the planner may
// drive from `container` and scan every note in the corpus). So the work is ∝
// the BOOK's live pair rows (its members and its arrivals), never the corpus,
// and the listing joins at most `limit` notes. Strictly "∝ the pending set"
// would need an index on `(reading_id, status)`; the book-scoped class is the
// shelf count's own, and the statement is pinned on its PLAN
// (`ArrivalQueriesTests`).
//
// A held observation of this re-fetches whenever `container` is written (the
// note join reads it, and an autosave rewrites the row), so the re-fetch rides
// the autosave rate while a book view is open — bounded by the book's rows as
// above; `removeDuplicates` keeps the face from invalidating on an unchanged
// answer (the `AppDatabase.observe` contract).
extension Queries {
    /// One note waiting at a book's door (its live `status='arrival'` row).
    public struct BookArrival: Equatable, Sendable, Identifiable {
        /// The ARRIVAL ROW's id (`reading_post.id`) — what `seatArrival` /
        /// `dismissArrival` take. Deliberately not the note's id: a note
        /// dismissed and rung again by a fresh act stands on a NEW row
        /// (P-13ib-U1-1), and the judgment is about this ringing, not the
        /// note in general.
        public let id: String
        public let postID: String
        /// The note's display name — `DisplayTitle.note` (title, else its
        /// day), the one naming rule every note row in the app reads.
        public let title: String
        /// When it arrived: the arrival row's own `created_at`, canonical
        /// ISO-8601 text, carried RAW — the words are the face's
        /// (`TimeStampFace`), asked per rendered row.
        public let arrivedAt: String
        /// The waiting note is ARCHIVED (QUESTIONS #169). It stays at the door,
        /// counted and listed, and the face MARKS it; the judgment doors are the
        /// same (archive changes nothing the ownership table reads). Defaulted so
        /// a hand-built row reads as an ordinary waiter.
        public let archived: Bool
        /// **WHY it waits** (VX-821): the row's
        /// `arrival_provenance`, decoded (`ArrivalProvenance.decode` —
        /// malformed or absent reads as nil). Read on LIVE ARRIVAL rows only,
        /// which is this listing's own predicate, so a member row's carried
        /// value (A-808-9's carry-on-seat) is never spoken. nil = an arrival
        /// older than the column: the face says since-when alone.
        public let provenance: ArrivalProvenance?
        /// The `tagged` cause's tag, by its PATH as the store names it now
        /// (resolved in one statement over the listed rows' tag ids); nil for
        /// every other cause and for a tag since deleted.
        public let tagPath: String?
        /// A `tagged` cause's tag since deleted: the path it had
        /// (`storedTagNames`, VX-1327) — the face says "Tagged #walk
        /// (deleted)"; nil where no row names it (the bare kind word).
        public let deletedTagPath: String?

        public init(
            id: String, postID: String, title: String, arrivedAt: String, archived: Bool = false,
            provenance: ArrivalProvenance? = nil, tagPath: String? = nil, deletedTagPath: String? = nil
        ) {
            self.id = id
            self.postID = postID
            self.title = title
            self.arrivedAt = arrivedAt
            self.archived = archived
            self.provenance = provenance
            self.tagPath = tagPath
            self.deletedTagPath = deletedTagPath
        }

        /// **Since when it waits** (A-808-7 (ii)): a DEMOTION's own moment
        /// (`provenance.at` — a demoted row's `created_at` is its ORIGINAL
        /// filing's and would mis-say how long it has waited) when it reads as
        /// a stamp, else the row's `created_at` (a fresh bell's moment IS its
        /// birth). Raw canonical ISO text, worded by the face.
        public var waitingSince: String {
            if let at = provenance?.at, DateFormatter.variorumISO8601.date(from: at) != nil {
                return at
            }
            return arrivedAt
        }
    }

    /// The door's whole answer: how many are waiting, and the first of them
    /// in arrival order.
    public struct BookArrivals: Equatable, Sendable {
        /// Every pending arrival the face may name — independent of `limit`.
        public let count: Int
        /// The first `limit` pending arrivals, oldest first (`created_at`,
        /// then id: they list in the order they rang).
        public let rows: [BookArrival]

        public init(count: Int, rows: [BookArrival]) {
            self.count = count
            self.rows = rows
        }

        /// Nothing at the door — the common case, and the face draws nothing.
        public static let none = BookArrivals(count: 0, rows: [])
    }

    /// **What is waiting at this book's door.**
    ///
    /// Counted and listed, by ONE predicate (so the line's number and the
    /// expansion's rows can never disagree):
    /// - a LIVE `status='arrival'` row of THIS book — dismissed arrivals are
    ///   tombstones and seated ones are members, so neither counts;
    /// - whose note is a live post — ARCHIVED OR NOT (QUESTIONS #169): an
    ///   archived note keeps its books, so an archived waiter is counted and
    ///   listed (each row says `archived`, the face marks it), and the line's
    ///   count is the finish confirm's N (`pendingArrivalCount` — the
    ///   dismissal's own set) and the Bookcase row's arrival count, one number
    ///   everywhere. Intake never seats or bells an archived note
    ///   (`matchesRule`), so an archived waiter was archived after it rang, or
    ///   was proposed (`proposeNoteToBook` takes an archived note);
    /// - of a live BOOK. A gathering holds nothing, so its door is always empty
    ///   here, even if a stray row stood on it (a reverted bind's) — the face is
    ///   a book's face.
    ///
    /// `calendar` words an untitled, undated note's day; the MCP door passes its
    /// own, so a note has one title in every listing it answers.
    public static func bookArrivals(
        _ db: Database, readingID: String, limit: Int, calendar: Calendar = .current
    ) throws -> BookArrivals {
        guard let reading = try Queries.reading(db, id: readingID),
              reading.kind == .book
        else { return .none }
        let count = try Int.fetchOne(
            db, sql: bookArrivalCountSQL, arguments: [readingID]) ?? 0
        guard count > 0, limit > 0 else { return BookArrivals(count: count, rows: []) }
        let fetched = try Row.fetchAll(
            db, sql: bookArrivalRowsSQL, arguments: [readingID, limit]
        ).map { row in
            (row: row, provenance: ArrivalProvenance.decode(row["provenance"]))
        }
        // The `tagged` causes' tags, by path — ONE statement over the
        // listed rows' tag ids (∝ the listing, never the vocabulary).
        let tagIDs = Set(fetched.compactMap { entry -> String? in
            guard entry.provenance?.knownKind == .tagged else { return nil }
            return entry.provenance?.tag
        }).sorted()
        let paths = try arrivalTagPaths(db, tagIDs: tagIDs)
        // VX-1327: a tagged cause's tag since deleted, by the name it had.
        let gone = try storedTagNames(db, ids: tagIDs.filter { paths[$0] == nil })
        let rows = fetched.map { entry in
            let row = entry.row
            let tagID = entry.provenance?.knownKind == .tagged ? entry.provenance?.tag : nil
            let tagPath: String? = tagID.flatMap { paths[$0] }
            var deletedTagPath: String?
            if let tagID, case .deleted(let path)? = gone[tagID] { deletedTagPath = path }
            return BookArrival(
                id: row["id"],
                postID: row["post_id"],
                title: DisplayTitle.note(
                    title: row["title"], entryDate: row["entry_date"],
                    createdAt: row["note_created_at"], calendar: calendar),
                arrivedAt: row["arrived_at"],
                archived: row["archived"],
                provenance: entry.provenance,
                tagPath: tagPath, deletedTagPath: deletedTagPath)
        }
        return BookArrivals(count: count, rows: rows)
    }

    /// The live tags' paths among `tagIDs`, keyed by the id asked — a copy a
    /// sync fold retired reads as its survivor's; a deleted or
    /// unknown id is absent — a primary-key seek per id.
    static func arrivalTagPaths(_ db: Database, tagIDs: [String]) throws -> [String: String] {
        guard !tagIDs.isEmpty else { return [:] }
        let roots = try liveRootIDs(db, ids: tagIDs)
        let read = tagIDs.map { roots[$0] ?? $0 }
        let rows = try Row.fetchAll(
            db, sql: arrivalTagPathsSQL(count: read.count), arguments: StatementArguments(read))
        var byRead: [String: String] = [:]
        for row in rows {
            let id: String = row["id"]
            let path: String = row["path"]
            byRead[id] = path
        }
        var paths: [String: String] = [:]
        for id in tagIDs { if let path = byRead[roots[id] ?? id] { paths[id] = path } }
        return paths
    }

    /// The tag-path statement (the plan pin reads THIS text). Placeholders:
    /// `count` tag ids.
    static func arrivalTagPathsSQL(count: Int) -> String {
        """
        SELECT id, path FROM tag
        WHERE id IN (\(databaseQuestionMarks(count: count))) AND deleted_at IS NULL
        """
    }

    /// The ONE predicate both statements share — so a pin's
    /// `EXPLAIN QUERY PLAN` reads the shipped text, never a copy of it (the
    /// `catalogPostsSQL` discipline). One placeholder: the book's id.
    static let bookArrivalSource = """
        FROM reading_post rp
        CROSS JOIN container c
          ON c.id = rp.post_id AND c.deleted_at IS NULL AND c.kind = 'post'
        WHERE rp.reading_id = ? AND rp.deleted_at IS NULL AND rp.status = 'arrival'
        """

    /// The count. Placeholder: the book's id.
    static let bookArrivalCountSQL = "SELECT COUNT(*) \(bookArrivalSource)"

    /// The listing, oldest arrival first. Placeholders: the book's id, the
    /// limit.
    static let bookArrivalRowsSQL = """
        SELECT rp.id AS id, rp.post_id AS post_id, rp.created_at AS arrived_at,
               rp.arrival_provenance AS provenance,
               c.title AS title, c.entry_date AS entry_date,
               c.created_at AS note_created_at,
               (c.archived_at IS NOT NULL) AS archived
        \(bookArrivalSource)
        ORDER BY rp.created_at, rp.id
        LIMIT ?
        """
}

extension AppDatabase {
    /// A book's door, live (the Arrivals face's feed). `limit` is
    /// REQUIRED (the `observeLibrary` discipline): the face passes 0 while
    /// the line is collapsed — the count alone — and its window while the
    /// line is open. The cost note is `Queries.bookArrivals`'.
    public func observeBookArrivals(
        _ readingID: String, limit: Int
    ) -> AsyncValueObservation<Queries.BookArrivals> {
        observe { try Queries.bookArrivals($0, readingID: readingID, limit: limit) }
    }
}
