import Foundation
import GRDB
import Testing

@testable import VariorumCore

/// 13i-b U2 — THE DOOR'S READ SIDE (`Queries.bookArrivals`): the count the
/// Arrivals line says and the rows its expansion lists, by ONE predicate, and
/// bounded the way the plan §3 promises (book-scoped, never the corpus). The
/// arrivals here are minted by the REAL intake (a living book whose join dial
/// says "wait at Arrivals"), so the rows are exactly the shape U1 writes.
@Suite("13i-b U2 — the Arrivals line's query: count, listing, bounds")
struct ArrivalQueriesTests {
    private func rule(_ term: RuleTerm) throws -> String {
        try #require(try RuleGrammar.encode(term))
    }

    /// A living book on `#work` whose new matches WAIT at the door.
    private func guardedBook(
        _ ops: Operations, tag: VariorumCore.Tag, name: String = "guarded", maxPosts: Int? = nil
    ) throws -> Reading {
        try ops.createReading(
            name: name, kind: .book, querySpec: try rule(.tag(tag.id)),
            maxPosts: maxPosts, intakeSeating: .arrivals)
    }

    /// Tag a fresh note into the book's door; returns the note.
    private func ring(
        _ ops: Operations, _ tag: VariorumCore.Tag, title: String?, entryDate: String? = nil
    ) throws -> Container {
        let note = try ops.createPost(title: title, entryDate: entryDate)
        _ = try ops.applyTag(tag.id, toPost: note.id)
        return note
    }

    private func door(
        _ db: AppDatabase, _ readingID: String, limit: Int = 50
    ) throws -> Queries.BookArrivals {
        try db.read { try Queries.bookArrivals($0, readingID: readingID, limit: limit) }
    }

    private func arrivalRowIDs(_ db: AppDatabase, _ readingID: String) throws -> [String] {
        try db.read {
            try String.fetchAll(
                $0, sql: """
                    SELECT id FROM reading_post
                    WHERE reading_id = ? AND deleted_at IS NULL AND status = 'arrival'
                    ORDER BY rowid
                    """,
                arguments: [readingID])
        }
    }

    @Test func anEmptyDoorAnswersNothingEvenWithMembers() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            #expect(try door(db, book.id) == .none, "a fresh book: nothing waits")
            let member = try ops.createPost(title: "seated by hand")
            try ops.addPostToReading(member.id, to: book.id)
            #expect(try door(db, book.id) == .none,
                    "a MEMBER is never counted at the door (the 13i-a schema note)")
        }
    }

    @Test func theDoorCountsAndListsWhatWaitsInArrivalOrder() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            let first = try ring(ops, work, title: "first")
            let second = try ring(ops, work, title: "second")
            let third = try ring(ops, work, title: "third")

            let answer = try door(db, book.id)
            #expect(answer.count == 3)
            try #require(answer.rows.count == 3)
            #expect(answer.rows.map(\.postID) == [first.id, second.id, third.id],
                    "oldest arrival first — the order they rang (plan §3)")
            #expect(answer.rows.map(\.title) == ["first", "second", "third"])
            // The row id is the ARRIVAL ROW's — what the judgment ops take.
            #expect(answer.rows.map(\.id) == (try arrivalRowIDs(db, book.id)))
            // When it arrived: the row's own stamp, raw ISO text.
            let stamps = answer.rows.map(\.arrivedAt)
            #expect(stamps == stamps.sorted())
            #expect(stamps.allSatisfy { DateFormatter.variorumISO8601.date(from: $0) != nil })
        }
    }

    @Test func theLimitBoundsTheListingNeverTheCount() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            for i in 0..<5 { _ = try ring(ops, work, title: "n\(i)") }
            let windowed = try door(db, book.id, limit: 2)
            #expect(windowed.count == 5)
            #expect(windowed.rows.map(\.title) == ["n0", "n1"])
            // The collapsed line asks for the count alone.
            let collapsed = try door(db, book.id, limit: 0)
            #expect(collapsed == Queries.BookArrivals(count: 5, rows: []))
        }
    }

    @Test func judgedArrivalsLeaveTheDoor() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            let seated = try ring(ops, work, title: "seated")
            let dismissed = try ring(ops, work, title: "dismissed")
            let waiting = try ring(ops, work, title: "waiting")
            let rows = try door(db, book.id).rows
            try #require(rows.count == 3)
            try ops.seatArrival(rows[0].id)
            try ops.dismissArrival(rows[1].id)

            let answer = try door(db, book.id)
            #expect(answer.count == 1)
            #expect(answer.rows.map(\.postID) == [waiting.id])
            // And the seated one is a member now, never at the door.
            let members = try db.read { try Queries.assembleReading($0, readingID: book.id) }
            #expect(members.map(\.postID) == [seated.id])
            _ = dismissed
        }
    }

    @Test func anotherBooksArrivalsNeverCountHere() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let play = try ops.createTag(name: "play")
            let workBook = try guardedBook(ops, tag: work, name: "work book")
            let playBook = try guardedBook(ops, tag: play, name: "play book")
            _ = try ring(ops, work, title: "w")
            _ = try ring(ops, play, title: "p1")
            _ = try ring(ops, play, title: "p2")
            #expect(try door(db, workBook.id).count == 1)
            #expect(try door(db, playBook.id).count == 2)
        }
    }

    /// **13i-d U4 — P-13ib-U2-2 REVERSED** (her #169(a)(2) ruling, 2026-10-02:
    /// *"archived notes don't lose their books, it makes me think that the
    /// admission door should still show them … someone might want to add an
    /// archived note to their book"*). This pin was
    /// `anArchivedNoteLeavesTheDoorWhileArchivedAndReturnsAfter` — it asserted
    /// the door went EMPTY while the waiter was archived. The flip is
    /// deliberate and was RED on the pre-flip predicate: an archived waiter
    /// STAYS at the door — counted and listed on its own row, MARKED
    /// archived — and unarchiving only clears the mark.
    @Test func anArchivedWaiterStaysAtTheDoorMarkedArchived() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            let note = try ring(ops, work, title: "set aside")
            let rowID = try #require(try door(db, book.id).rows.first?.id)

            try ops.archiveContainer(note.id)
            let archived = try door(db, book.id)
            #expect(archived.count == 1, "the archived waiter is still waiting")
            #expect(archived.rows.map(\.id) == [rowID], "on its own row, untouched")
            #expect(archived.rows.map(\.archived) == [true], "MARKED archived")
            #expect(try arrivalRowIDs(db, book.id) == [rowID])

            try ops.unarchiveContainer(note.id)
            #expect(try door(db, book.id).rows.map(\.id) == [rowID])
            #expect(try door(db, book.id).rows.map(\.archived) == [false], "the mark clears")
        }
    }

    @Test func aDeletedNoteOrADeletedBookEmptiesTheDoor() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            let gone = try ring(ops, work, title: "gone")
            _ = try ring(ops, work, title: "stays")
            try ops.deleteContainer(gone.id)
            #expect(try door(db, book.id).rows.map(\.title) == ["stays"])
            try ops.deleteReading(book.id)
            #expect(try door(db, book.id) == .none)
        }
    }

    @Test func aGatheringNeverHasADoorEvenWithAStrayRow() throws {
        // The sitting record §1: a gathering holds nothing. A stray arrival
        // row standing on one (the reverted-bind class, U1's F-4) still
        // draws no line — the face is a BOOK's.
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let gathering = try ops.createReading(
                name: "gathering", kind: .gathering, querySpec: try rule(.tag(work.id)))
            let note = try ops.createPost(title: "stray")
            try db.write { db in
                try db.execute(
                    sql: """
                        INSERT INTO reading_post (id, reading_id, post_id, position, status, created_at)
                        VALUES ('stray-1', ?, ?, 'a0', 'arrival', '2026-07-01T00:00:00.000Z')
                        """,
                    arguments: [gathering.id, note.id])
            }
            #expect(try door(db, gathering.id) == .none)
        }
    }

    @Test func aNamelessNoteIsCalledByItsDay() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            _ = try ring(ops, work, title: nil, entryDate: "2026-09-30")
            #expect(try door(db, book.id).rows.map(\.title) == ["2026-09-30"],
                    "DisplayTitle.note — the one naming rule")
        }
    }

    @Test func aRungAgainNoteStandsOnItsNewRow() throws {
        // P-13ib-U1-1: a dismissal yields to a FRESH act, as a NEW arrival
        // row — the door lists the new ringing, never the dismissed one.
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            let note = try ring(ops, work, title: "again")
            let firstRow = try #require(try door(db, book.id).rows.first?.id)
            try ops.dismissArrival(firstRow)
            #expect(try door(db, book.id) == .none)

            try ops.removeTag(work.id, fromPost: note.id)
            _ = try ops.applyTag(work.id, toPost: note.id)
            let again = try door(db, book.id)
            #expect(again.count == 1)
            #expect(again.rows.first?.postID == note.id)
            #expect(again.rows.first?.id != firstRow)
        }
    }

    /// P1 on the PLAN (the `smartMembershipSQL` / `catalogPostsSQL`
    /// discipline — the shipped statements, never copies): the book's rows
    /// drive through a book-scoped index SEARCH and every note is a
    /// primary-key SEEK; neither table is ever SCANned.
    @Test func bothStatementsAreDrivenByTheBookNeverTheCorpus() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            for i in 0..<3 { _ = try ring(ops, work, title: "n\(i)") }
            for (name, sql, arguments) in [
                ("count", Queries.bookArrivalCountSQL, [book.id] as [any DatabaseValueConvertible]),
                ("rows", Queries.bookArrivalRowsSQL, [book.id, 10]),
            ] {
                let plan = try db.read { database in
                    try Row.fetchAll(
                        database, sql: "EXPLAIN QUERY PLAN \(sql)",
                        arguments: StatementArguments(arguments))
                        .map { ($0["detail"] as String?) ?? "" }
                }
                let joined = plan.joined(separator: "\n")
                #expect(plan.first?.hasPrefix("SEARCH rp USING") == true,
                        "\(name): the book's own rows drive; plan was:\n\(joined)")
                #expect(joined.contains("SEARCH c USING INDEX sqlite_autoindex_container_1"),
                        "\(name): each note is a PK seek; plan was:\n\(joined)")
                #expect(!joined.contains("SCAN rp") && !joined.contains("SCAN c"),
                        "\(name): no table scan; plan was:\n\(joined)")
            }
        }
    }

    // MARK: - VX-821 (the VX-808 run, Unit B3): WHY each row waits

    /// Every listed row carries its provenance, decoded: a tagging bell says
    /// `tagged` with the tag's PATH as the store names it NOW (a rename
    /// follows; a deleted tag falls back to no path, the kind kept); a
    /// proposal says its client and reason; a fresh bell waits since its own
    /// `created_at`.
    @Test func everyListedRowSaysWhyItWaits() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            let tagged = try ring(ops, work, title: "tagged")
            let proposedNote = try ops.createPost(title: "proposed")
            guard case .proposed = try ops.proposeNoteToBook(
                proposedNote.id, book: book.id,
                provenance: .proposed(client: "claude-code", reason: "  it fits chapter two  "),
                undoLabel: "x")
            else { Issue.record("the proposal did not land"); return }

            let rows = try door(db, book.id).rows
            try #require(rows.map(\.postID) == [tagged.id, proposedNote.id])
            #expect(rows[0].provenance?.knownKind == .tagged)
            #expect(rows[0].provenance?.tag == work.id)
            #expect(rows[0].tagPath == "work", "the tag by its path")
            #expect(rows[1].provenance?.knownKind == .proposed)
            #expect(rows[1].provenance?.client == "claude-code")
            #expect(rows[1].provenance?.reason == "it fits chapter two")
            #expect(rows[1].tagPath == nil, "only the tagged cause resolves a tag")
            #expect(rows.allSatisfy { $0.waitingSince == $0.arrivedAt },
                    "a fresh bell waits since its own birth")

            try ops.renameTag(work.id, newName: "desk")
            #expect(try door(db, book.id).rows.first?.tagPath == "desk", "the path as it stands NOW")
            try ops.deleteTag(work.id, removing: .empty)
            let afterDelete = try door(db, book.id).rows
            #expect(afterDelete.first?.provenance?.knownKind == .tagged, "the kind is kept")
            #expect(afterDelete.first?.tagPath == nil, "a dead tag says no live path")
            #expect(afterDelete.first?.deletedTagPath == "desk", "the name it had (VX-1327)")
            #expect(afterDelete.last?.deletedTagPath == nil, "only the tagged cause names a tag")
        }
    }

    /// A DEMOTION waits since its own moment (`at`, A-808-7 (ii)) — never the
    /// original filing's `created_at`; an `at` that is no stamp, or a
    /// provenance that is no JSON, falls back honestly (since-when from the
    /// row; a malformed provenance reads as absent).
    @Test func aDemotionWaitsSinceItsOwnMomentAndMalformedReadsAsAbsent() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            _ = try ring(ops, work, title: "demoted")
            _ = try ring(ops, work, title: "odd stamp")
            _ = try ring(ops, work, title: "garbled")
            let ids = try arrivalRowIDs(db, book.id)
            try #require(ids.count == 3)
            let at = "2030-01-02T03:04:05.000Z"
            let demoted = try ArrivalProvenance(
                kind: .wingMend, at: DateFormatter.variorumISO8601.date(from: at)).encodedJSON()
            try db.write { db in
                try db.execute(
                    sql: "UPDATE reading_post SET arrival_provenance = ? WHERE id = ?",
                    arguments: [demoted, ids[0]])
                try db.execute(
                    sql: "UPDATE reading_post SET arrival_provenance = ? WHERE id = ?",
                    arguments: [#"{"at":"not a stamp","kind":"owned_elsewhere"}"#, ids[1]])
                try db.execute(
                    sql: "UPDATE reading_post SET arrival_provenance = ? WHERE id = ?",
                    arguments: ["{not json", ids[2]])
            }
            let rows = try door(db, book.id).rows
            try #require(rows.map(\.id) == ids)
            #expect(rows[0].provenance?.knownKind == .wingMend)
            #expect(rows[0].waitingSince == at, "the demotion's own moment")
            #expect(rows[0].waitingSince != rows[0].arrivedAt)
            #expect(rows[1].provenance?.knownKind == .ownedElsewhere)
            #expect(rows[1].waitingSince == rows[1].arrivedAt, "an unreadable `at` falls back to the row")
            #expect(rows[2].provenance == nil, "malformed JSON reads as absent")
            #expect(rows[2].waitingSince == rows[2].arrivedAt)
        }
    }

    /// P1 for the tag read: each listed row's tag is a primary-key seek.
    @Test func theTagPathReadIsAKeySeek() throws {
        try withOperations { ops, db in
            let work = try ops.createTag(name: "work")
            let plan = try db.read { database in
                try Row.fetchAll(
                    database,
                    sql: "EXPLAIN QUERY PLAN \(Queries.arrivalTagPathsSQL(count: 1))",
                    arguments: [work.id])
                    .map { ($0["detail"] as String?) ?? "" }
            }
            let joined = plan.joined(separator: "\n")
            #expect(!joined.contains("SCAN tag"), "never a vocabulary scan; plan was:\n\(joined)")
            #expect(try db.read { try Queries.arrivalTagPaths($0, tagIDs: [work.id, "gone"]) }
                    == [work.id: "work"])
        }
    }

    @Test func theObservationDeliversTheDoorLive() async throws {
        try await withOperationsAsync { ops, db in
            let work = try ops.createTag(name: "work")
            let book = try guardedBook(ops, tag: work)
            var iterator = db.observeBookArrivals(book.id, limit: 5).makeAsyncIterator()
            #expect(try await iterator.next() == Queries.BookArrivals.none)
            let note = try ring(ops, work, title: "rang")
            let next = try #require(try await iterator.next())
            #expect(next.count == 1)
            #expect(next.rows.map(\.postID) == [note.id])
        }
    }
}
