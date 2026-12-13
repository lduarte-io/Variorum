import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1021 — a book whose wing is gone reads as Home's on the Bookcase (the
// dangling-wing rule, `Queries.wingScope`; her ruling on the ticket: "It reads
// as Home's, everywhere"). The state is sync-made: no local operation leaves a
// live book pointing at a dead wing (a wing deletes only empty), so each world
// is written raw — a tombstoned wing row (another device deleted the wing
// while this one filled it), and a wing id no row carries (the book's row
// landed ahead of its wing's). The ORACLE for "its true counts" is the
// store-wide arm (`wingID: nil`, the phone's shipped all-wings read), which
// never scoped by wing and so always counted the book whole.

private let deadStamp = "2026-06-30T00:00:00.000Z"
private let absentWing = "0ABSENT0-0000-4000-8000-0000000000AC"

@Suite("VX-1021 — a dangling-wing book is on Home's Bookcase")
struct DanglingWingBookcaseTests {
    private struct World {
        let studio: String
        let attic: String
        let book: String
        let atticBook: String
        let homeBook: String
    }

    /// A book in Studio holding two members (one of them archived), one
    /// chapter and two arrivals; a book in Attic (a live wing) and one in Home
    /// beside it. The caller then makes Studio's pointer dangle.
    private func world(_ ops: Operations) throws -> World {
        let studio = try ops.createWing(name: "Studio")
        let attic = try ops.createWing(name: "Attic")
        let tag = try ops.createTag(name: "ideas", wingID: studio.id)
        let book = try ops.createReading(
            name: "the book", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag.id)),
            wingId: studio.id, intakeSeating: .arrivals)
        let kept = try ops.createPost(title: "kept", wingId: studio.id)
        let shelved = try ops.createPost(title: "shelved", wingId: studio.id)
        try ops.addPostToReading(kept.id, to: book.id)
        try ops.addPostToReading(shelved.id, to: book.id)
        try ops.archiveContainer(shelved.id)
        _ = try ops.createSection(in: book.id, name: "I")
        for n in 0..<2 {
            let waiting = try ops.createPost(title: "waiting \(n)", wingId: studio.id)
            _ = try ops.applyTag(tag.id, toPost: waiting.id)
        }
        let atticBook = try ops.createReading(name: "attic book", kind: .book, wingId: attic.id)
        let atticNote = try ops.createPost(title: "in the attic", wingId: attic.id)
        try ops.addPostToReading(atticNote.id, to: atticBook.id)
        let homeBook = try ops.createReading(name: "home book", kind: .book)
        return World(
            studio: studio.id, attic: attic.id, book: book.id,
            atticBook: atticBook.id, homeBook: homeBook.id)
    }

    private func dangle(_ db: AppDatabase, _ w: World, absent: Bool) throws {
        try db.write { db in
            if absent {
                try db.execute(
                    sql: "UPDATE reading SET wing_id = ? WHERE id = ?", arguments: [absentWing, w.book])
            } else {
                try db.execute(
                    sql: "UPDATE wing SET deleted_at = ? WHERE id = ?", arguments: [deadStamp, w.studio])
            }
        }
    }

    private func row(_ books: [Queries.ShelfBook], _ id: String) -> Queries.ShelfBook? {
        books.first { $0.reading.id == id }
    }

    private func expectOnHomesBookcase(_ db: AppDatabase, _ w: World) throws {
        let storeWide = try #require(row(try db.read { try Queries.bookshelf($0) }, w.book),
                                     "the oracle: the store-wide arm lists the book")
        #expect(storeWide.postCount == 2 && storeWide.sectionCount == 1 && storeWide.arrivalCount == 2,
                "the oracle's counts: two members, one chapter, two arrivals")

        let home = try db.read { try Queries.bookshelf($0, wingID: "") }
        let listed = try #require(row(home, w.book), "Home's Bookcase lists the dangling-wing book")
        #expect(listed.postCount == storeWide.postCount, "its member count is the true one")
        #expect(listed.sectionCount == storeWide.sectionCount, "its chapter count is the true one")
        #expect(listed.arrivalCount == storeWide.arrivalCount, "its arrival count is the true one")
        #expect(row(home, w.homeBook) != nil, "Home's own book is still there")
        #expect(row(home, w.atticBook) == nil, "a live wing's book stays out of Home")

        let snapshot = try db.read { try Queries.bookcase($0, wingID: "") }
        #expect(row(snapshot.books, w.book)?.postCount == 2, "the held snapshot lists it too")

        let aggregates = try db.read { try Queries.bookcaseAggregates($0, wingID: "") }
        let kept = try db.read {
            try String.fetchOne($0, sql: """
                SELECT COALESCE(c.last_touched_at, c.created_at) FROM container c
                WHERE c.title = 'kept'
                """)
        }
        #expect(aggregates.lastEdited[w.book] == kept,
                "its last edit is its shown member's, never the birth fallback")
        #expect(aggregates.archivedCounts[w.book] == 1, "its archived member is counted")

        let attic = try db.read { try Queries.bookshelf($0, wingID: w.attic) }
        #expect(row(attic, w.book) == nil, "no other live wing lists it")
        #expect(row(attic, w.atticBook)?.postCount == 1, "a live wing's book is unchanged")
        #expect(try db.read { try Queries.bookcaseAggregates($0, wingID: w.attic) }
            .lastEdited[w.book] == nil)
    }

    /// The premise, green on both sides: while Studio lives, the book is on
    /// Studio's Bookcase and not on Home's.
    @Test func whileTheWingLivesTheBookIsItsWings() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            let studio = try db.read { try Queries.bookshelf($0, wingID: w.studio) }
            #expect(row(studio, w.book)?.postCount == 2)
            #expect(row(studio, w.book)?.arrivalCount == 2)
            #expect(row(try db.read { try Queries.bookshelf($0, wingID: "") }, w.book) == nil)
        }
    }

    /// A DEAD wing row: the book lists on Home's Bookcase with its true
    /// counts and aggregates, on no live wing's. RED ON OLD: Home's listing
    /// matched `wing_id = ''` literally and missed it.
    @Test func aDeadWingsBookIsOnHomesBookcase() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            try dangle(db, w, absent: false)
            try expectOnHomesBookcase(db, w)
        }
    }

    /// A wing id NO row carries: the same. RED ON OLD.
    @Test func anAbsentWingsBookIsOnHomesBookcase() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            try dangle(db, w, absent: true)
            try expectOnHomesBookcase(db, w)
        }
    }

    /// The store-wide arm is unchanged: every live, unarchived book, in
    /// (name, id) order.
    @Test func theStoreWideArmIsUnchanged() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            try dangle(db, w, absent: false)
            #expect(try db.read { try Queries.bookshelf($0) }.map(\.reading.id)
                    == [w.atticBook, w.homeBook, w.book])
        }
    }
}
