import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1086 batch 1 — the dangling-wing class sweep's taken rows (the record
// `notes/plans/vx-1086/batch-1-record.md` §3; the architect's rulings in the
// plan's §9). Her ruling on VX-1021/VX-1133: a book whose wing is gone "reads
// as Home's, everywhere". Every world is written raw, as a sync apply would
// leave it — the wing row tombstoned (another device deleted the wing while
// this one filled it) — because no local operation leaves a live row pointing
// at a dead wing. Each suite is one row; each row's pins are red on the
// pre-fix tree (the record names the revert per row).

private let deadStamp = "2026-06-30T00:00:00.000Z"

private func tombstoneWing(_ db: AppDatabase, _ wingID: String) throws {
    try db.write { try $0.execute(
        sql: "UPDATE wing SET deleted_at = ? WHERE id = ?", arguments: [deadStamp, wingID]) }
}

private func wears(_ db: AppDatabase, _ postID: String, _ tagID: String) throws -> Bool {
    try db.fetchInt(
        "SELECT COUNT(*) FROM post_tag WHERE post_id = ? AND tag_id = ? AND deleted_at IS NULL",
        [postID, tagID]) == 1
}

// MARK: - C8 (NOT built — PROVISIONAL P-1086-B1-1): the visibility pin

@Suite("VX-1086 C8 — a gone wing's live shelf: its book is on Home's Bookcase, unshelved")
struct DanglingWingShelfVisibilityTests {
    /// A shelf another device made in the wing while this one deleted it stays
    /// live with a dead wing; the book on it reads as Home's (VX-1021) and as
    /// UNSHELVED there — the shelf itself is on no strip (P-1086-B1-1: a wing's
    /// shelves go with the wing). Green after VX-1021; it guards the provisional
    /// reading, never a fix.
    @Test func theBookIsListedUnshelvedAndTheShelfIsOnNoStrip() throws {
        try withOperations { ops, db in
            let studio = try ops.createWing(name: "Studio")
            let shelf = try ops.createShelf(name: "Desk", wingID: studio.id)
            let book = try ops.createReading(name: "the book", kind: .book, wingId: studio.id, shelfId: shelf.id)
            try tombstoneWing(db, studio.id)

            let home = try db.read { try Queries.bookcase($0, wingID: "") }
            let listed = try #require(home.books.first { $0.reading.id == book.id },
                                      "the book is on Home's Bookcase")
            #expect(!home.shelves.contains { $0.id == shelf.id }, "the gone wing's shelf is on no strip")
            #expect(BookcaseOrdering.resolvedShelf(
                of: listed.reading, liveShelfIDs: Set(home.shelves.map(\.id))) == nil,
                    "and the book reads as unshelved there")
        }
    }
}

// MARK: - C1 · C2 — the shelf doors

@Suite("VX-1086 C1 · C2 — a dangling-wing book on Home's shelves and in Home's order")
struct DanglingWingShelfDoorsTests {
    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    private func danglingBook(_ ops: Operations, _ db: AppDatabase, name: String = "zeta") throws -> Reading {
        let studio = try ops.createWing(name: "Studio")
        let book = try ops.createReading(name: name, kind: .book, wingId: studio.id)
        try tombstoneWing(db, studio.id)
        return book
    }

    private func shelfID(_ db: AppDatabase, _ readingID: String) throws -> String? {
        try db.fetchString("SELECT shelf_id FROM reading WHERE id = ?", [readingID])
    }

    /// C1, her door: Move to Shelf ▸ a Home shelf lands. RED ON OLD:
    /// `shelfNotFound` (the shelf's `''` against the book's stored gone id).
    @Test func herDoorPutsItOnAHomeShelf() throws {
        try withOperations { ops, db in
            let book = try danglingBook(ops, db)
            let desk = try ops.createShelf(name: "Desk")
            try ops.setReadingShelf(book.id, shelf: desk.id)
            #expect(try shelfID(db, book.id) == desk.id)
            let home = try db.read { try Queries.bookcase($0, wingID: "") }
            let listed = try #require(home.books.first { $0.reading.id == book.id })
            #expect(BookcaseOrdering.resolvedShelf(of: listed.reading, liveShelfIDs: Set(home.shelves.map(\.id)))
                    == desk.id, "Home's Bookcase shows it on the shelf")
        }
    }

    /// C1, the wire's operation path (`set_book_shelf`): it lands, reads back
    /// on the shelf (`Queries.resolvedShelf` — `list_books`' shelf), comes off
    /// again by the same act, and its undo puts the pointer back. RED ON OLD.
    @Test func theWiresActLandsReadsBackAndUndoes() throws {
        try withUndo { ops, stack, db in
            let book = try danglingBook(ops, db)
            let desk = try ops.createShelf(name: "Desk")
            let label = "a client's book shelving"
            let on = try ops.setReadingShelfForClient(book.id, shelf: desk.id, undoLabel: label)
            #expect(try on.changed && shelfID(db, book.id) == desk.id)
            #expect(try db.read { db in
                try Queries.resolvedShelf(db, of: try #require(try Reading.fetchOne(db, key: book.id)))
            }?.id == desk.id, "the wire reads it as sitting on the shelf")
            #expect(try stack.undo(with: ops) == label)
            #expect(try shelfID(db, book.id) == nil, "the undo puts the earlier pointer back")
            _ = try ops.setReadingShelfForClient(book.id, shelf: desk.id, undoLabel: label)
            let off = try ops.setReadingShelfForClient(book.id, shelf: nil, undoLabel: label)
            #expect(try off.changed && shelfID(db, book.id) == nil, "the wire can take it off again")
        }
    }

    /// Held, green on both sides: a shelf of ANOTHER live wing still refuses.
    @Test func anotherLiveWingsShelfStillRefuses() throws {
        try withOperations { ops, db in
            let book = try danglingBook(ops, db)
            let kitchen = try ops.createWing(name: "Kitchen")
            let pantry = try ops.createShelf(name: "Pantry", wingID: kitchen.id)
            #expect(throws: OperationError.shelfNotFound(id: pantry.id)) {
                try ops.setReadingShelf(book.id, shelf: pantry.id)
            }
        }
    }

    private func homeUnshelvedOrder(_ db: AppDatabase) throws -> [String] {
        let home = try db.read { try Queries.bookcase($0, wingID: "") }
        let shelves = Set(home.shelves.map(\.id))
        let unshelved = home.books.map(\.reading).filter {
            BookcaseOrdering.resolvedShelf(of: $0, liveShelfIDs: shelves) == nil
        }
        return BookcaseOrdering.placementSequence(unshelved).map(\.name)
    }

    /// C2: "my order" counts Home's books — a drop before a Home book lands
    /// there. RED ON OLD: `placementAnchorNotOnShelf` (its mates were only
    /// the books stored in the gone wing).
    @Test func aDropBeforeAHomeBookLandsThere() throws {
        try withOperations { ops, db in
            _ = try ops.createReading(name: "alpha", kind: .book)
            _ = try ops.createReading(name: "beta", kind: .book)
            let beta = try #require(try db.read { try Reading.fetchOne($0, sql: "SELECT * FROM reading WHERE name = 'beta'") })
            let book = try danglingBook(ops, db)
            try ops.placeReading(book.id, at: .before(beta.id))
            #expect(try homeUnshelvedOrder(db) == ["alpha", "zeta", "beta"])
        }
    }

    /// C2: Send to Top puts it first among Home's books. RED ON OLD: its
    /// one-book sequence wrote nothing, so it stayed last (never placed, A–Z).
    @Test func sendToTopPutsItFirstAmongHomesBooks() throws {
        try withOperations { ops, db in
            _ = try ops.createReading(name: "alpha", kind: .book)
            _ = try ops.createReading(name: "beta", kind: .book)
            let book = try danglingBook(ops, db)
            try ops.placeReading(book.id, at: .top)
            #expect(try homeUnshelvedOrder(db) == ["zeta", "alpha", "beta"])
        }
    }
}

// MARK: - C3 — the filter's association

@Suite("VX-1086 C3 — a dangling-wing book's saved filter keeps its outflow association")
struct DanglingWingFilterAssociationTests {
    /// RED ON OLD: the Home outflow was dropped (`tag.wingId == source.wingId`
    /// over the stored ids), so the association read as none and the saved
    /// gathering gathered by the filter alone.
    @Test func theOutflowIsTheAssociation() throws {
        try withOperations { ops, db in
            let studio = try ops.createWing(name: "Studio")
            let book = try ops.createReading(name: "the book", kind: .book, wingId: studio.id)
            try tombstoneWing(db, studio.id)
            let essays = try ops.createTag(name: "essays")
            try ops.setReadingOutflow(book.id, tagIDs: [essays.id])
            let drafts = try ops.createTag(name: "drafts")
            let source = try #require(try db.read { try Reading.fetchOne($0, key: book.id) })
            let association = try db.read { try Queries.filterAssociation($0, source: source) }
            #expect(association.kind == .autoTag && association.term == .tag(essays.id))
            let saved = try ops.saveFilterAsGathering(book.id, filter: .tag(drafts.id), name: "saved")
            #expect(RuleGrammar.tagIDs(of: RuleGrammar.decode(saved.reading.querySpec)) == [essays.id, drafts.id] as Set)
        }
    }
}

// MARK: - C4 · C5 — the copies keep their Home tags

@Suite("VX-1086 C4 · C5 — a note stored in a gone wing keeps its Home tags through the copies")
struct DanglingWingCopyTagsTests {
    private struct World {
        let note: String
        let essays: String
    }

    /// A note written in Studio, Studio's row then tombstoned; the note wears
    /// a Home tag (legal — `applyTag` compares the wings as surfaces read them).
    private func world(_ ops: Operations, _ db: AppDatabase) throws -> World {
        let studio = try ops.createWing(name: "Studio")
        let note = try ops.createPost(title: "stray", wingId: studio.id)
        _ = try ops.seedBlock(in: note.id, text: "Words.")
        try tombstoneWing(db, studio.id)
        let essays = try ops.createTag(name: "essays")
        _ = try ops.applyTag(essays.id, toPost: note.id)
        return World(note: note.id, essays: essays.id)
    }

    /// C4: Duplicate with Tags. RED ON OLD: the copy wore nothing.
    @Test func duplicateWithTagsKeepsThem() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let copy = try ops.duplicateAsVersion(w.note, tags: .applied)
            #expect(try wears(db, copy.post.id, w.essays))
        }
    }

    /// C4: the wire's `duplicate_note` applies them and lists them. RED ON OLD.
    @Test func theWiresDuplicateListsThem() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let made = try ops.duplicateNoteForClient(w.note, filing: nil, undoLabel: "a client's duplicate")
            #expect(made.tagIDs == [w.essays])
            #expect(try wears(db, made.copy.post.id, w.essays))
        }
    }

    /// C4: Promote a saved version — it ends wearing the note's tags. RED ON OLD.
    @Test func aPromotedVersionWearsThem() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let version = try ops.saveNoteVersion(w.note)
            try ops.promoteNoteVersion(version.post.id, of: w.note)
            #expect(try wears(db, version.post.id, w.essays))
        }
    }

    /// C5: Own Its Notes… forks a member membered elsewhere; the fork keeps
    /// the Home tag. RED ON OLD.
    @Test func theOwnForkKeepsThem() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let owning = try ops.createReading(name: "owning", kind: .book)
            let other = try ops.createReading(name: "other", kind: .book)
            try ops.addPostToReading(w.note, to: owning.id)
            try ops.addPostToReading(w.note, to: other.id)
            _ = try ops.setReadingOwned(owning.id, owned: true)
            let fork = try #require(try db.fetchString("""
                SELECT post_id FROM reading_post
                WHERE reading_id = ? AND deleted_at IS NULL AND status = 'member' AND post_id <> ?
                """, [owning.id, w.note]), "the fork took the note's slot")
            #expect(try wears(db, fork, w.essays))
        }
    }

    /// C5: Copy into a book keeps them. RED ON OLD.
    @Test func aCopyIntoABookKeepsThem() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let book = try ops.createReading(name: "plain", kind: .book)
            let copied = try ops.copyPostIntoReading(w.note, into: book.id)
            #expect(try wears(db, copied.copy.id, w.essays))
        }
    }

    /// Held, green on both sides: a tag of another LIVE wing a note could
    /// never wear stays out — the note's own Studio-stored tags still ride.
    @Test func aLiveWingsNoteIsUnchanged() throws {
        try withOperations { ops, db in
            let kitchen = try ops.createWing(name: "Kitchen")
            let recipes = try ops.createTag(name: "recipes", wingID: kitchen.id)
            let note = try ops.createPost(title: "soup", wingId: kitchen.id)
            _ = try ops.seedBlock(in: note.id, text: "Stock.")
            _ = try ops.applyTag(recipes.id, toPost: note.id)
            let copy = try ops.duplicateAsVersion(note.id, tags: .applied)
            #expect(try wears(db, copy.post.id, recipes.id))
        }
    }
}

// MARK: - C6 · C7 — the starred gathering's seed and the tour's landmarks

@Suite("VX-1086 C6 · C7 — the seeds find a dangling-wing row in Home")
struct DanglingWingSeedLookupTests {
    /// C6: the "Starred notes" gathering moved to a wing that another device
    /// then deleted reads as Home's, so the seed finds it and mints no second
    /// one. RED ON OLD: `.minted`.
    @Test func theStarredGatheringIsFoundNotMintedTwice() throws {
        try withOperations { ops, db in
            guard case .minted(let first) = ops.ensureStarredNotesGathering() else {
                Issue.record("the premise: a fresh store mints it"); return
            }
            let studio = try ops.createWing(name: "Studio")
            try db.write { try $0.execute(
                sql: "UPDATE reading SET wing_id = ? WHERE id = ?", arguments: [studio.id, first]) }
            try tombstoneWing(db, studio.id)
            #expect(ops.ensureStarredNotesGathering() == .alreadyPresent(readingID: first))
        }
    }

    /// C7: the tour's seeded book and readme, stored in a gone wing, are
    /// Home's landmarks. RED ON OLD: nil and false.
    @Test func theToursLandmarksAreFoundInHome() throws {
        try withOperations { ops, db in
            let studio = try ops.createWing(name: "Studio")
            let seeded = try ops.createReading(name: "Seeded", kind: .book, wingId: studio.id)
            _ = try ops.createPost(title: "Readme", wingId: studio.id)
            try tombstoneWing(db, studio.id)
            let landmarks = try db.read {
                try Queries.tourLandmarks(
                    $0, seededBookName: "Seeded", firstStoryTitle: "First", fieldGuideName: "Guide",
                    wingID: "", readmeTitle: "Readme")
            }
            #expect(landmarks.seededBookID == seeded.id)
            #expect(landmarks.readmeNoteExists)
        }
    }
}

// MARK: - C9 — the book name guard

@Suite("VX-1086 C9 — the book name guard reads a dangling wing as Home's")
struct DanglingWingNameGuardTests {
    /// Her doors hand the guard a book's STORED wing (Duplicate Book, the
    /// gathering row acts); a gone wing is Home's, so Home's names count.
    /// RED ON OLD: it passed (only the gone wing's literal books counted).
    @Test func herGuardCountsHomesNames() throws {
        try withOperations { ops, db in
            _ = try ops.createReading(name: "Poems", kind: .book)
            let studio = try ops.createWing(name: "Studio")
            try tombstoneWing(db, studio.id)
            #expect(throws: OperationError.duplicateBookName(name: "Poems")) {
                try ops.assertBookNameIsFree("poems", inWing: studio.id)
            }
        }
    }

    /// The wire's `duplicate_book` of a dangling book checks Home's names.
    /// RED ON OLD: the duplicate landed under a Home book's name.
    @Test func theWiresDuplicateBookCountsHomesNames() throws {
        try withOperations { ops, db in
            _ = try ops.createReading(name: "Poems", kind: .book)
            let studio = try ops.createWing(name: "Studio")
            let book = try ops.createReading(name: "Drafts", kind: .book, wingId: studio.id)
            try tombstoneWing(db, studio.id)
            #expect(throws: OperationError.duplicateBookName(name: "Poems")) {
                try ops.duplicateReadingForClient(
                    book.id, name: "Poems", deep: false, keeping: nil, namesCountedBy: nil,
                    undoLabel: "a client's duplicate")
            }
        }
    }

    /// Held, green on both sides: a live wing's names stay its own.
    @Test func aLiveWingsNamesStayItsOwn() throws {
        try withOperations { ops, _ in
            _ = try ops.createReading(name: "Poems", kind: .book)
            let kitchen = try ops.createWing(name: "Kitchen")
            try ops.assertBookNameIsFree("Poems", inWing: kitchen.id)
        }
    }
}
