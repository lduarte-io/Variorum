import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1133 — a book whose wing is gone reads as Home's (her ruling on the
// ticket: "It reads as Home's, everywhere"), so its outflow chooser offers
// Home's tags and `setReadingOutflow` takes them (VX-364). Two doors still
// compared the STORED wing ids: the bulk tagging ("Also tag the N current
// members now" — `tagAllMembers`, and the offer's N beside it) and the
// outflow on a mint inside or a hand-add (`applyAutoTag`). The state is
// sync-made, so the world is written raw: the book's wing row tombstoned (another
// device deleted the wing while this one filled it). A member written in the
// gone wing keeps that stored id (it lists under Home); a member added after
// stores Home's `''`.

private let deadStamp = "2026-06-30T00:00:00.000Z"
private let absentWing = "0ABSENT0-0000-4000-8000-0000000000AD"

@Suite("VX-1133 — a dangling-wing book's bulk tagging and outflow")
struct DanglingWingBulkTaggingTests {
    private struct World {
        let studio: String
        let book: String
        let essays: String
        /// A member written in the gone wing (stored id: Studio's).
        let strayMember: String
        /// A member added after the wing went (stored id: Home's `''`).
        let homeMember: String
        /// A note written in the gone wing that is not a member yet.
        let strayNote: String
    }

    /// `absent`: point the book and its stray notes at an id no wing row
    /// carries instead of tombstoning Studio's row.
    private func world(_ ops: Operations, _ db: AppDatabase, absent: Bool = false) throws -> World {
        let studio = try ops.createWing(name: "Studio")
        let book = try ops.createReading(name: "the book", kind: .book, wingId: studio.id)
        let strayMember = try ops.createPost(title: "stray member", wingId: studio.id)
        try ops.addPostToReading(strayMember.id, to: book.id)
        let strayNote = try ops.createPost(title: "stray note", wingId: studio.id)
        try db.write { db in
            if absent {
                for (table, id) in [("reading", book.id), ("container", strayMember.id), ("container", strayNote.id)] {
                    try db.execute(sql: "UPDATE \(table) SET wing_id = ? WHERE id = ?", arguments: [absentWing, id])
                }
            } else {
                try db.execute(
                    sql: "UPDATE wing SET deleted_at = ? WHERE id = ?", arguments: [deadStamp, studio.id])
            }
        }
        let homeMember = try ops.createPost(title: "home member")
        try ops.addPostToReading(homeMember.id, to: book.id)
        let essays = try ops.createTag(name: "essays")
        try ops.setReadingOutflow(book.id, tagIDs: [essays.id])
        return World(
            studio: studio.id, book: book.id, essays: essays.id,
            strayMember: strayMember.id, homeMember: homeMember.id, strayNote: strayNote.id)
    }

    private func wears(_ db: AppDatabase, _ postID: String, _ tagID: String) throws -> Bool {
        try db.fetchInt(
            "SELECT COUNT(*) FROM post_tag WHERE post_id = ? AND tag_id = ? AND deleted_at IS NULL",
            [postID, tagID]) == 1
    }

    // MARK: - The bulk tagging (tagAllMembers and its offer's N)

    /// RED ON OLD: the act refused `tagNotFound` (the Home tag's `''` against
    /// the book's stored Studio id), and the offer's N read 0, so the door
    /// never showed.
    @Test func everyOutflowTagReachesEveryMember() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            #expect(try db.read { try Queries.membersMissingAnyOutflowTag($0, readingID: w.book) } == 2,
                    "the offer counts both members")
            #expect(try db.read { try Queries.membersMissingTag($0, readingID: w.book, tagID: w.essays) } == 2)
            #expect(try ops.tagAllMembers(w.book) == 2, "both members newly wear the outflow")
            #expect(try wears(db, w.homeMember, w.essays))
            #expect(try wears(db, w.strayMember, w.essays))
            #expect(try db.read { try Queries.membersMissingAnyOutflowTag($0, readingID: w.book) } == 0,
                    "the offer's N is the act's own number")
        }
    }

    /// The single-tag form of the same door. RED ON OLD.
    @Test func aNamedHomeTagReachesEveryMember() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            #expect(try ops.tagAllMembers(w.book, tagID: w.essays) == 2)
            #expect(try wears(db, w.strayMember, w.essays))
        }
    }

    /// A wing id no row carries reads the same. RED ON OLD.
    @Test func anAbsentWingsBookTagsEveryMemberToo() throws {
        try withOperations { ops, db in
            let w = try world(ops, db, absent: true)
            #expect(try db.read { try Queries.membersMissingAnyOutflowTag($0, readingID: w.book) } == 2)
            #expect(try ops.tagAllMembers(w.book) == 2)
            #expect(try wears(db, w.strayMember, w.essays))
        }
    }

    /// Held, green on both sides: a tag of ANOTHER live wing still refuses —
    /// the book reads as Home's, and a live wing's vocabulary is another
    /// library's (§9's total isolation).
    @Test func aTagOfAnotherLiveWingStillRefuses() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let kitchen = try ops.createWing(name: "Kitchen")
            let recipes = try ops.createTag(name: "recipes", wingID: kitchen.id)
            #expect(throws: OperationError.tagNotFound(id: recipes.id)) {
                try ops.tagAllMembers(w.book, tagID: recipes.id)
            }
            #expect(try db.read { try Queries.membersMissingTag($0, readingID: w.book, tagID: recipes.id) } == 0,
                    "the offer counts no member for another wing's tag")
        }
    }

    /// Held: each application still goes through the one road, so a living
    /// Home book whose rule names the tag hears the member it tags.
    @Test func aLivingHomeBookHearsTheBulkTagging() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let collecting = try ops.createReading(
                name: "collecting", kind: .book, querySpec: try RuleGrammar.encode(.tag(w.essays)))
            _ = try ops.tagAllMembers(w.book)
            #expect(try db.fetchString(
                "SELECT status FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
                [collecting.id, w.homeMember]) == "member")
        }
    }

    // MARK: - The outflow on a mint inside and a hand-add (applyAutoTag)

    /// A note minted inside the book wears the outflow. RED ON OLD: the
    /// minted note stores the book's gone wing id, so the Home tag was
    /// skipped as another wing's.
    @Test func aNoteMintedInsideWearsTheOutflow() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let minted = try ops.newPostInReading(w.book)
            #expect(try wears(db, minted.id, w.essays))
        }
    }

    /// A note added by hand wears the outflow — here a note written in the
    /// gone wing, which lists under Home. RED ON OLD.
    @Test func aNoteAddedByHandWearsTheOutflow() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            try ops.addPostToReading(w.strayNote, to: w.book)
            #expect(try wears(db, w.strayNote, w.essays))
        }
    }

    /// Held, green on both sides: an outflow id naming ANOTHER live wing's tag
    /// (a sync could leave one; the chooser never offers it) is still skipped
    /// on a mint inside, while the Home tag lands beside it.
    @Test func anotherLiveWingsOutflowTagIsStillSkipped() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let kitchen = try ops.createWing(name: "Kitchen")
            let recipes = try ops.createTag(name: "recipes", wingID: kitchen.id)
            try db.write {
                try $0.execute(
                    sql: "UPDATE reading SET auto_tag_ids = ? WHERE id = ?",
                    arguments: [Reading.encodeOutflow([recipes.id, w.essays]), w.book])
            }
            let minted = try ops.newPostInReading(w.book)
            #expect(try !wears(db, minted.id, recipes.id), "another live wing's tag never lands")
            let added = try ops.createPost(title: "added")
            try ops.addPostToReading(added.id, to: w.book)
            #expect(try !wears(db, added.id, recipes.id))
            #expect(try wears(db, added.id, w.essays))
        }
    }

    /// Held: a wire client's hand-add applies the outflow through the one
    /// road, and a Private book that would seat the note bells instead
    /// (A-809-11).
    @Test func aWireClientsOutflowStillBellsAtAPrivateBook() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let fenced = try ops.createReading(
                name: "fenced", kind: .book, querySpec: try RuleGrammar.encode(.tag(w.essays)))
            _ = try ops.setBookPrivate(fenced.id, true)
            let note = try ops.createPost(title: "from the wire")
            try ops.heardAsWireClient(named: "a client").addPostToReading(note.id, to: w.book)
            #expect(try wears(db, note.id, w.essays))
            #expect(try db.fetchString(
                "SELECT status FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
                [fenced.id, note.id]) == "arrival")
        }
    }
}
