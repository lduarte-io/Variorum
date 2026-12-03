import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THE BOOK SETTINGS AND PINS on the wire — the acts (`notes/plans/vx-1168-execution-plan.md`):
// `setNoteWordTargetForClient`, `setBookExtentForClient`,
// `setMembershipPinnedForClient`, `setJournalTraitForClient` and
// `setReadingHideOwnedForClient`, each her
// undo-less door's body behind the caller's guard. Exact state transitions:
// the guard first; her op's refusals; the no-op (nothing written, no entry);
// ONE client-named entry whose halves are compare-and-set — quiet and retired
// over a change of hers since, refusing and kept where her guard speaks. Who
// may act is the server's per-call rule (`MCPBookSettingsServerTests`). Her own
// doors' suites run unmodified as the extracted bodies' parity proof.

private struct GuardRefused: Error, Equatable {}

@Suite("VX-1168 — a book's settings and pins on the wire: the acts")
struct MCPBookSettingsActsTests {
    private let client = "claude-code"

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    private func label(_ act: Operations.MCPWriteAct) -> String { act.undoLabel(client: client) }

    private func row(_ db: AppDatabase, _ table: String, _ id: String) throws -> Row? {
        try db.read { try Row.fetchOne($0, sql: "SELECT * FROM \(table) WHERE id = ?", arguments: [id]) }
    }

    private func post(_ db: AppDatabase, _ id: String) throws -> Container {
        try #require(try db.read { try Container.fetchOne($0, key: id) })
    }

    private func reading(_ db: AppDatabase, _ id: String) throws -> Reading {
        try #require(try db.read { try Reading.fetchOne($0, key: id) })
    }

    /// The membership's stored pin stamp, as text (nil: unpinned or no live member row).
    private func pinStamp(_ db: AppDatabase, _ postID: String, _ readingID: String) throws -> String? {
        try db.read { db in
            try String.fetchOne(
                db,
                sql: """
                    SELECT pinned_at FROM reading_post WHERE post_id = ? AND reading_id = ?
                      AND deleted_at IS NULL AND status = 'member'
                    """,
                arguments: [postID, readingID])
        }
    }

    // MARK: - A note's word target

    @Test func aNotesTargetLandsThroughHerBodyWithOneEntryThatRoundTrips() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "essay")
            let result = try ops.setNoteWordTargetForClient(note.id, wordTarget: 500, undoLabel: label(.noteWordTarget))
            #expect(result == .init(noteID: note.id, wordTarget: 500, changed: true))
            #expect(try post(db, note.id).wordTarget == 500)
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's word target", "ONE client-named entry")
            #expect(try stack.undo(with: ops) == label(.noteWordTarget))
            #expect(try post(db, note.id).wordTarget == nil, "the undo puts no target back")
            #expect(try stack.redo(with: ops) == label(.noteWordTarget))
            #expect(try post(db, note.id).wordTarget == 500)
            // Clearing is the act too.
            let cleared = try ops.setNoteWordTargetForClient(note.id, wordTarget: nil, undoLabel: label(.noteWordTarget))
            #expect(cleared == .init(noteID: note.id, wordTarget: nil, changed: true))
            #expect(try stack.undo(with: ops) == label(.noteWordTarget))
            #expect(try post(db, note.id).wordTarget == 500)
        }
    }

    @Test func aNotesSameTargetWritesNothingAndRegistersNothing() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "essay")
            try ops.setPostWordTarget(note.id, wordTarget: 500)
            let before = try row(db, "container", note.id)
            let result = try ops.setNoteWordTargetForClient(note.id, wordTarget: 500, undoLabel: label(.noteWordTarget))
            #expect(result == .init(noteID: note.id, wordTarget: 500, changed: false))
            #expect(try row(db, "container", note.id) == before, "not even updated_at moves")
            #expect(stack.depth == 0)
        }
    }

    @Test func aSealedNoteAndANonPositiveTargetRefuseInHerOpsWords() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "essay")
            try ops.lockPost(note.id)
            #expect(throws: OperationError.lockedPost(id: note.id)) {
                try ops.setNoteWordTargetForClient(note.id, wordTarget: 500, undoLabel: label(.noteWordTarget))
            }
            let open = try ops.createPost(title: "open")
            #expect(throws: OperationError.invalidExtent(value: 0)) {
                try ops.setNoteWordTargetForClient(open.id, wordTarget: 0, undoLabel: label(.noteWordTarget))
            }
            #expect(try post(db, note.id).wordTarget == nil && post(db, open.id).wordTarget == nil)
            #expect(stack.depth == 0)
        }
    }

    @Test func aNotesUndoIsQuietOverHerTargetSinceAndKeptOverASeal() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "essay")
            _ = try ops.setNoteWordTargetForClient(note.id, wordTarget: 500, undoLabel: label(.noteWordTarget))
            try ops.setPostWordTarget(note.id, wordTarget: 800)
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(!quiet.changed && stack.depth == 0 && stack.redoDepth == 0, "quiet, retired")
            #expect(try post(db, note.id).wordTarget == 800, "her target stands")

            _ = try ops.setNoteWordTargetForClient(note.id, wordTarget: 1_000, undoLabel: label(.noteWordTarget))
            try ops.lockPost(note.id)
            #expect(throws: OperationError.lockedPost(id: note.id)) { try stack.undo(with: ops) }
            #expect(stack.depth == 1, "a sealed note keeps the entry — unseal, then undo")
            try ops.unlockPost(note.id)
            #expect(try stack.undo(with: ops) == label(.noteWordTarget))
            #expect(try post(db, note.id).wordTarget == 800)
            // The redo, likewise, writes only over the value its undo left.
            try ops.setPostWordTarget(note.id, wordTarget: 900)
            let quietRedo = try #require(try stack.redoReporting(with: ops))
            #expect(try !quietRedo.changed && post(db, note.id).wordTarget == 900)
        }
    }

    // MARK: - A book's word target and note cap

    @Test func aBooksTwoColumnsLandInOneEntryThatRoundTrips() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book)
            let result = try ops.setBookExtentForClient(
                book.id, wordTarget: .some(80_000), maxNotes: .some(30), undoLabel: label(.bookExtent))
            #expect(result == .init(bookID: book.id, wordTarget: 80_000, maxNotes: 30, changed: true))
            #expect(try reading(db, book.id).wordTarget == 80_000 && reading(db, book.id).maxPosts == 30)
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's book extent", "ONE entry for both")
            #expect(try stack.undo(with: ops) == label(.bookExtent))
            #expect(try reading(db, book.id).wordTarget == nil && reading(db, book.id).maxPosts == nil)
            #expect(try stack.redo(with: ops) == label(.bookExtent))
            #expect(try reading(db, book.id).wordTarget == 80_000 && reading(db, book.id).maxPosts == 30)
        }
    }

    @Test func anAbsentValueLeavesItsColumnAndNullClearsIt() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book, maxPosts: 12, wordTarget: 5_000)
            let words = try ops.setBookExtentForClient(
                book.id, wordTarget: .some(6_000), maxNotes: nil, undoLabel: label(.bookExtent))
            #expect(words == .init(bookID: book.id, wordTarget: 6_000, maxNotes: 12, changed: true),
                    "the answer says both as stored")
            let cleared = try ops.setBookExtentForClient(
                book.id, wordTarget: nil, maxNotes: .some(nil), undoLabel: label(.bookExtent))
            #expect(cleared == .init(bookID: book.id, wordTarget: 6_000, maxNotes: nil, changed: true))
            #expect(stack.depth == 2)
        }
    }

    @Test func aBooksSameValuesWriteNothingAndRegisterNothing() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book, maxPosts: 12, wordTarget: 5_000)
            let before = try row(db, "reading", book.id)
            let result = try ops.setBookExtentForClient(
                book.id, wordTarget: .some(5_000), maxNotes: .some(12), undoLabel: label(.bookExtent))
            #expect(result == .init(bookID: book.id, wordTarget: 5_000, maxNotes: 12, changed: false))
            #expect(try row(db, "reading", book.id) == before && stack.depth == 0)
        }
    }

    @Test func aBooksRefusalsAreHerOpsAndRollBackBothColumns() throws {
        try withUndo { ops, stack, db in
            let finished = try ops.createReading(name: "Done", kind: .book, wordTarget: 5_000)
            try ops.lockReading(finished.id)
            #expect(throws: OperationError.lockedReading(id: finished.id)) {
                try ops.setBookExtentForClient(
                    finished.id, wordTarget: .some(5_000), maxNotes: nil, undoLabel: label(.bookExtent))
            }
            let sealed = try ops.createReading(name: "Sealed", kind: .book)
            _ = try ops.sealReading(sealed.id)
            #expect(throws: OperationError.lockedReading(id: sealed.id)) {
                try ops.setBookExtentForClient(sealed.id, wordTarget: nil, maxNotes: .some(3), undoLabel: label(.bookExtent))
            }
            let tag = try ops.createTag(name: "board")
            let gathering = try ops.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            #expect(throws: OperationError.wrongReadingKind(id: gathering.id, expected: .book)) {
                try ops.setBookExtentForClient(gathering.id, wordTarget: .some(10), maxNotes: nil, undoLabel: label(.bookExtent))
            }
            // The second column's refusal takes the first one back with it.
            let book = try ops.createReading(name: "Novel", kind: .book)
            #expect(throws: OperationError.invalidExtent(value: 0)) {
                try ops.setBookExtentForClient(
                    book.id, wordTarget: .some(80_000), maxNotes: .some(0), undoLabel: label(.bookExtent))
            }
            #expect(try reading(db, book.id).wordTarget == nil, "one transaction: nothing half-lands")
            #expect(stack.depth == 0)
        }
    }

    @Test func aCapBelowTheMembershipIsLegalAsAtHerDoor() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book)
            for title in ["one", "two", "three"] {
                let note = try ops.createPost(title: title)
                _ = try ops.addPostToReading(note.id, to: book.id)
            }
            let result = try ops.setBookExtentForClient(book.id, wordTarget: nil, maxNotes: .some(1), undoLabel: label(.bookExtent))
            #expect(result.changed && result.maxNotes == 1)
            let members = try db.read { db in
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND deleted_at IS NULL",
                                 arguments: [book.id])
            }
            #expect(members == 3, "existing members stand")
        }
    }

    @Test func aBooksUndoActsOnlyOnTheColumnsStillTheActsAndKeepsOverAFinish() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book)
            _ = try ops.setBookExtentForClient(
                book.id, wordTarget: .some(80_000), maxNotes: .some(30), undoLabel: label(.bookExtent))
            // Her own word target since: that column is hers; the cap still returns.
            try ops.setReadingWordTarget(book.id, wordTarget: 90_000)
            let undone = try #require(try stack.undoReporting(with: ops))
            #expect(undone.changed && stack.redoDepth == 1)
            #expect(try reading(db, book.id).wordTarget == 90_000 && reading(db, book.id).maxPosts == nil)
            // The redo re-applies only the part its undo took back.
            #expect(try stack.redo(with: ops) == label(.bookExtent))
            #expect(try reading(db, book.id).wordTarget == 90_000 && reading(db, book.id).maxPosts == 30)

            try ops.lockReading(book.id)
            #expect(throws: OperationError.lockedReading(id: book.id)) { try stack.undo(with: ops) }
            #expect(stack.depth == 1, "a finished book keeps the entry — reopen it, then undo")
            try ops.unlockReading(book.id)
            #expect(try stack.undo(with: ops) == label(.bookExtent))
            #expect(try reading(db, book.id).maxPosts == nil)
        }
    }

    // MARK: - A note pinned in a book

    @Test func aPinLandsThroughHerBodyAndItsRedoWritesTheSameStamp() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book)
            let note = try ops.createPost(title: "preface")
            _ = try ops.addPostToReading(note.id, to: book.id)
            let result = try ops.setMembershipPinnedForClient(note.id, in: book.id, pinned: true, undoLabel: label(.pin))
            #expect(result == .init(noteID: note.id, bookID: book.id, pinned: true, changed: true))
            let stamp = try #require(try pinStamp(db, note.id, book.id))
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's pin")
            #expect(try stack.undo(with: ops) == label(.pin))
            #expect(try pinStamp(db, note.id, book.id) == nil)
            #expect(try stack.redo(with: ops) == label(.pin))
            #expect(try pinStamp(db, note.id, book.id) == stamp, "exact-row redo: the act's own stamp")
        }
    }

    @Test func undoingAnUnpinPutsTheEarlierStampBack() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book)
            let first = try ops.createPost(title: "first")
            let second = try ops.createPost(title: "second")
            for note in [first, second] { _ = try ops.addPostToReading(note.id, to: book.id) }
            try ops.setMembershipPinned(first.id, in: book.id, pinned: true)
            try ops.setMembershipPinned(second.id, in: book.id, pinned: true)
            let earlier = try #require(try pinStamp(db, first.id, book.id))
            let result = try ops.setMembershipPinnedForClient(first.id, in: book.id, pinned: false, undoLabel: label(.unpin))
            #expect(result.changed && stack.topLabel == "claude-code's unpin")
            #expect(try pinStamp(db, first.id, book.id) == nil)
            #expect(try stack.undo(with: ops) == label(.unpin))
            #expect(try pinStamp(db, first.id, book.id) == earlier, "its place among the pins comes back")
            let order = try db.read { try Queries.assembleReading($0, readingID: book.id).map(\.postID) }
            #expect(order == [first.id, second.id], "pinned first, as before")
        }
    }

    @Test func aPinAlreadyAsAskedWritesNothingAndHerRefusalsSpeak() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book)
            let note = try ops.createPost(title: "preface")
            _ = try ops.addPostToReading(note.id, to: book.id)
            let unpinned = try ops.setMembershipPinnedForClient(note.id, in: book.id, pinned: false, undoLabel: label(.unpin))
            #expect(unpinned == .init(noteID: note.id, bookID: book.id, pinned: false, changed: false))
            #expect(stack.depth == 0)

            let stranger = try ops.createPost(title: "stranger")
            #expect(throws: OperationError.postNotInReading(postID: stranger.id, readingID: book.id)) {
                try ops.setMembershipPinnedForClient(stranger.id, in: book.id, pinned: true, undoLabel: label(.pin))
            }
            // An arrival is no member.
            let tag = try ops.createTag(name: "letters")
            let living = try ops.createReading(
                name: "Letters", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag.id)), intakeSeating: .arrivals)
            let waiting = try ops.createPost(title: "waiting")
            _ = try ops.applyTag(tag.id, toPost: waiting.id)
            #expect(throws: OperationError.postNotInReading(postID: waiting.id, readingID: living.id)) {
                try ops.setMembershipPinnedForClient(waiting.id, in: living.id, pinned: true, undoLabel: label(.pin))
            }
            let finished = try ops.createReading(name: "Done", kind: .book)
            _ = try ops.addPostToReading(note.id, to: finished.id)
            try ops.lockReading(finished.id)
            #expect(throws: OperationError.lockedReading(id: finished.id)) {
                try ops.setMembershipPinnedForClient(note.id, in: finished.id, pinned: true, undoLabel: label(.pin))
            }
            let gathering = try ops.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            #expect(throws: OperationError.wrongReadingKind(id: gathering.id, expected: .book)) {
                try ops.setMembershipPinnedForClient(waiting.id, in: gathering.id, pinned: true, undoLabel: label(.pin))
            }
            #expect(stack.depth == 0)
        }
    }

    @Test func aPinsUndoIsQuietOverHerChangeOrANewRowAndKeptOverAFinish() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book)
            let note = try ops.createPost(title: "preface")
            _ = try ops.addPostToReading(note.id, to: book.id)
            _ = try ops.setMembershipPinnedForClient(note.id, in: book.id, pinned: true, undoLabel: label(.pin))
            try ops.setMembershipPinned(note.id, in: book.id, pinned: false)
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(!quiet.changed && stack.depth == 0, "her unpin since is hers")

            // The note taken out and added back: a new row, never the entry's.
            _ = try ops.setMembershipPinnedForClient(note.id, in: book.id, pinned: true, undoLabel: label(.pin))
            _ = try ops.removePostFromReading(note.id, from: book.id)
            _ = try ops.addPostToReading(note.id, to: book.id)
            let stale = try #require(try stack.undoReporting(with: ops))
            #expect(try !stale.changed && pinStamp(db, note.id, book.id) == nil)

            _ = try ops.setMembershipPinnedForClient(note.id, in: book.id, pinned: true, undoLabel: label(.pin))
            try ops.lockReading(book.id)
            #expect(throws: OperationError.lockedReading(id: book.id)) { try stack.undo(with: ops) }
            #expect(stack.depth == 1, "a finished book keeps the entry — reopen it, then undo")
            try ops.unlockReading(book.id)
            #expect(try stack.undo(with: ops) == label(.pin))
            #expect(try pinStamp(db, note.id, book.id) == nil)
        }
    }

    // MARK: - A book's journal setting

    @Test func theJournalSettingLandsAndItsUndoRestoresTheExactEarlierProfile() throws {
        try withUndo { ops, stack, db in
            for earlier in [String?.none, "book", "collection"] {
                let book = try ops.createReading(name: "Days \(earlier ?? "none")", kind: .book, profile: earlier)
                let result = try ops.setJournalTraitForClient(book.id, on: true, undoLabel: label(.journalSetting))
                #expect(result == .init(
                    bookID: book.id, journal: true, changed: true, order: newestFirst, setOrder: true))
                #expect(try reading(db, book.id).profile == Queries.journalTraitProfile)
                #expect(stack.topLabel == "claude-code's journal setting")
                #expect(try stack.undo(with: ops) == label(.journalSetting))
                #expect(try reading(db, book.id).profile == earlier, "exactly as it was")
                #expect(try stack.redo(with: ops) == label(.journalSetting))
                #expect(try reading(db, book.id).profile == Queries.journalTraitProfile)
            }
            let journal = try ops.createReading(name: "Log", kind: .book, profile: Queries.journalTraitProfile)
            let off = try ops.setJournalTraitForClient(journal.id, on: false, undoLabel: label(.journalSetting))
            #expect(try off.changed && reading(db, journal.id).profile == "book", "her body's off")
            #expect(try stack.undo(with: ops) == label(.journalSetting))
            #expect(try reading(db, journal.id).profile == Queries.journalTraitProfile)
        }
    }

    @Test func theTraitAlreadyAsAskedWritesNothingAndNeverRewritesAnotherProfile() throws {
        try withUndo { ops, stack, db in
            for earlier in [String?.none, "book", "collection"] {
                let book = try ops.createReading(name: "Plain \(earlier ?? "none")", kind: .book, profile: earlier)
                let before = try row(db, "reading", book.id)
                let result = try ops.setJournalTraitForClient(book.id, on: false, undoLabel: label(.journalSetting))
                #expect(result == .init(bookID: book.id, journal: false, changed: false, order: manual, setOrder: false))
                #expect(try row(db, "reading", book.id) == before, "her chip acts only on a change of the trait")
            }
            let journal = try ops.createReading(name: "Log", kind: .book, profile: Queries.journalTraitProfile)
            let on = try ops.setJournalTraitForClient(journal.id, on: true, undoLabel: label(.journalSetting))
            #expect(!on.changed && stack.depth == 0)
        }
    }

    @Test func theDailyJournalAndAFinishedBookRefuseInHerOpsWordsAsAskedOrNot() throws {
        try withUndo { ops, stack, db in
            let daily = try ops.createReading(name: "Journal", kind: .book, profile: Queries.dailyJournalBookProfile)
            for on in [true, false] {
                #expect(throws: OperationError.dailyJournalTraitIsConstitutive(id: daily.id)) {
                    try ops.setJournalTraitForClient(daily.id, on: on, undoLabel: label(.journalSetting))
                }
            }
            let finished = try ops.createReading(name: "Done", kind: .book, profile: Queries.journalTraitProfile)
            try ops.lockReading(finished.id)
            for on in [true, false] {
                #expect(throws: OperationError.lockedReading(id: finished.id)) {
                    try ops.setJournalTraitForClient(finished.id, on: on, undoLabel: label(.journalSetting))
                }
            }
            #expect(try reading(db, finished.id).profile == Queries.journalTraitProfile && stack.depth == 0)
        }
    }

    @Test func theJournalUndoIsQuietOverHerFlipAndHerOrderAndKeptOverAFinish() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Days", kind: .book)
            _ = try ops.setJournalTraitForClient(book.id, on: true, undoLabel: label(.journalSetting))
            // Both parts hers since (each part alone: `eachPartOfTheEntryComparesAndSetsOnItsOwn`).
            try ops.setJournalTrait(book.id, on: false)
            try ops.setReadingSort(book.id, field: .manual, direction: .asc)
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(try !quiet.changed && stack.depth == 0 && reading(db, book.id).profile == "book")

            _ = try ops.setJournalTraitForClient(book.id, on: true, undoLabel: label(.journalSetting))
            try ops.lockReading(book.id)
            #expect(throws: OperationError.lockedReading(id: book.id)) { try stack.undo(with: ops) }
            #expect(stack.depth == 1)
            try ops.unlockReading(book.id)
            #expect(try stack.undo(with: ops) == label(.journalSetting))
            #expect(try reading(db, book.id).profile == "book")
        }
    }

    // MARK: - The journal setting's order part (her door's second step)

    /// The book's stored order, as the act reads and writes it.
    private func order(_ db: AppDatabase, _ id: String) throws -> Queries.ReadingOrder {
        let stored = try reading(db, id)
        return Queries.ReadingOrder(field: stored.sortField, direction: stored.sortDir)
    }

    private let manual = Queries.ReadingOrder(field: .manual, direction: .asc)
    private let newestFirst = Queries.ReadingOrder(field: .entryDate, direction: .desc)

    @Test func turningTheTraitOnAlsoSortsTheBookByEntryDateNewestFirstInTheSameEntry() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Days", kind: .book)
            _ = try ops.setJournalTraitForClient(book.id, on: true, undoLabel: label(.journalSetting))
            #expect(try reading(db, book.id).profile == Queries.journalTraitProfile)
            #expect(try order(db, book.id) == newestFirst, "her door's second step, in the same act")
            #expect(stack.depth == 1, "ONE entry for both parts")
            #expect(try stack.undo(with: ops) == label(.journalSetting))
            #expect(try reading(db, book.id).profile == nil && order(db, book.id) == manual, "both come back")
            #expect(try stack.redo(with: ops) == label(.journalSetting))
            #expect(try reading(db, book.id).profile == Queries.journalTraitProfile && order(db, book.id) == newestFirst)
        }
    }

    @Test func aBookAlreadySortedByEntryDateKeepsItsOrderEitherWay() throws {
        try withUndo { ops, stack, db in
            for direction in [SortDirection.asc, .desc] {
                let book = try ops.createReading(
                    name: "Dated \(direction)", kind: .book, sortField: .entryDate, sortDir: direction)
                _ = try ops.setJournalTraitForClient(book.id, on: true, undoLabel: label(.journalSetting))
                #expect(try order(db, book.id) == .init(field: .entryDate, direction: direction), "left as it is")
                #expect(try stack.undo(with: ops) == label(.journalSetting))
                #expect(try reading(db, book.id).profile == nil)
                #expect(try order(db, book.id) == .init(field: .entryDate, direction: direction))
            }
        }
    }

    @Test func turningTheTraitOffLeavesTheOrder() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Log", kind: .book, profile: Queries.journalTraitProfile)
            try ops.setReadingSort(book.id, field: .createdAt, direction: .desc)
            _ = try ops.setJournalTraitForClient(book.id, on: false, undoLabel: label(.journalSetting))
            #expect(try reading(db, book.id).profile == "book")
            #expect(try order(db, book.id) == .init(field: .createdAt, direction: .desc), "off never sets an order")
            #expect(try stack.undo(with: ops) == label(.journalSetting))
            #expect(try reading(db, book.id).profile == Queries.journalTraitProfile)
        }
    }

    @Test func theTraitAlreadyOnWritesNothingWhateverTheOrderReads() throws {
        try withUndo { ops, stack, db in
            let journal = try ops.createReading(name: "Log", kind: .book, profile: Queries.journalTraitProfile)
            let before = try row(db, "reading", journal.id)
            #expect(try order(db, journal.id) == manual)
            let on = try ops.setJournalTraitForClient(journal.id, on: true, undoLabel: label(.journalSetting))
            #expect(!on.changed && stack.depth == 0)
            #expect(try row(db, "reading", journal.id) == before, "the order is not set by a no-op")
        }
    }

    @Test func eachPartOfTheEntryComparesAndSetsOnItsOwn() throws {
        try withUndo { ops, stack, db in
            // Her flip off since: the trait is hers, the order still the act's.
            let flipped = try ops.createReading(name: "Flipped", kind: .book)
            _ = try ops.setJournalTraitForClient(flipped.id, on: true, undoLabel: label(.journalSetting))
            try ops.setJournalTrait(flipped.id, on: false)
            let undone = try #require(try stack.undoReporting(with: ops))
            #expect(undone.changed && stack.redoDepth == 1)
            #expect(try reading(db, flipped.id).profile == "book" && order(db, flipped.id) == manual)
            // The redo re-applies only the part its undo took back.
            #expect(try stack.redo(with: ops) == label(.journalSetting))
            #expect(try reading(db, flipped.id).profile == "book" && order(db, flipped.id) == newestFirst)
            _ = try stack.undo(with: ops)

            // Her order since: the order is hers, the trait still the act's.
            let resorted = try ops.createReading(name: "Resorted", kind: .book)
            _ = try ops.setJournalTraitForClient(resorted.id, on: true, undoLabel: label(.journalSetting))
            try ops.setReadingSort(resorted.id, field: .createdAt, direction: .asc)
            #expect(try stack.undo(with: ops) == label(.journalSetting))
            #expect(try reading(db, resorted.id).profile == nil)
            #expect(try order(db, resorted.id) == .init(field: .createdAt, direction: .asc), "her order stands")

            // Both hers since: quiet, retired.
            let both = try ops.createReading(name: "Both", kind: .book)
            _ = try ops.setJournalTraitForClient(both.id, on: true, undoLabel: label(.journalSetting))
            try ops.setJournalTrait(both.id, on: false)
            try ops.setReadingSort(both.id, field: .lastTouched, direction: .desc)
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(!quiet.changed && stack.redoDepth == 0)
            #expect(try reading(db, both.id).profile == "book")
            #expect(try order(db, both.id) == .init(field: .lastTouched, direction: .desc))
        }
    }

    @Test func theTwoPartUndoIsKeptOverAFinishAndAFinishedBookRefusesTheWholeCall() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Days", kind: .book)
            _ = try ops.setJournalTraitForClient(book.id, on: true, undoLabel: label(.journalSetting))
            try ops.lockReading(book.id)
            #expect(throws: OperationError.lockedReading(id: book.id)) { try stack.undo(with: ops) }
            #expect(stack.depth == 1, "a finished book keeps the entry — reopen it, then undo")
            #expect(try order(db, book.id) == newestFirst, "nothing half-lands")
            try ops.unlockReading(book.id)
            #expect(try stack.undo(with: ops) == label(.journalSetting))
            #expect(try reading(db, book.id).profile == nil && order(db, book.id) == manual)

            // Finished before the call: the whole call refuses, the order included.
            let finished = try ops.createReading(name: "Done", kind: .book)
            try ops.lockReading(finished.id)
            #expect(throws: OperationError.lockedReading(id: finished.id)) {
                try ops.setJournalTraitForClient(finished.id, on: true, undoLabel: label(.journalSetting))
            }
            #expect(try order(db, finished.id) == manual && reading(db, finished.id).profile == nil)
        }
    }

    // MARK: - A gathering's hide-owned setting

    private func gathering(_ ops: Operations, _ name: String = "Board") throws -> Reading {
        let tag = try ops.createTag(name: "board-\(name.lowercased())")
        return try ops.createReading(name: name, kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
    }

    @Test func hideOwnedLandsThroughHerBodyWithOneEntryInEachOfItsThreeStates() throws {
        try withUndo { ops, stack, db in
            let board = try gathering(ops)
            var stored: Bool? = nil
            for next in [Bool?.some(true), false, nil, false, true, nil] {
                let result = try ops.setReadingHideOwnedForClient(board.id, hideOwned: next, undoLabel: label(.hideOwned))
                #expect(result == .init(bookID: board.id, hideOwned: next, changed: true))
                #expect(try reading(db, board.id).hideOwned == next)
                #expect(stack.topLabel == "claude-code's owned-notes setting")
                #expect(try stack.undo(with: ops) == label(.hideOwned))
                #expect(try reading(db, board.id).hideOwned == stored, "the exact earlier value, nil included")
                #expect(try stack.redo(with: ops) == label(.hideOwned))
                #expect(try reading(db, board.id).hideOwned == next)
                stored = next
            }
        }
    }

    @Test func hideOwnedAlreadyAsAskedWritesNothingAndRegistersNothing() throws {
        try withUndo { ops, stack, db in
            let board = try gathering(ops)
            for value in [Bool?.none, true, false] {
                if value != nil { try ops.setReadingHideOwned(board.id, value) }
                let before = try row(db, "reading", board.id)
                let result = try ops.setReadingHideOwnedForClient(board.id, hideOwned: value, undoLabel: label(.hideOwned))
                #expect(result == .init(bookID: board.id, hideOwned: value, changed: false))
                #expect(try row(db, "reading", board.id) == before, "not even updated_at moves")
            }
            #expect(stack.depth == 0)
        }
    }

    @Test func aBookRefusesHideOwnedInHerOpsWords() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book)
            for value in [Bool?.none, true, false] {
                #expect(throws: OperationError.wrongReadingKind(id: book.id, expected: .gathering)) {
                    try ops.setReadingHideOwnedForClient(book.id, hideOwned: value, undoLabel: label(.hideOwned))
                }
            }
            #expect(try reading(db, book.id).hideOwned == nil && stack.depth == 0)
        }
    }

    @Test func hideOwnedsUndoIsQuietOverHerChipsSinceAndOverAGoneGathering() throws {
        try withUndo { ops, stack, db in
            let board = try gathering(ops)
            _ = try ops.setReadingHideOwnedForClient(board.id, hideOwned: true, undoLabel: label(.hideOwned))
            try ops.setReadingHideOwned(board.id, false)
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(!quiet.changed && stack.depth == 0 && stack.redoDepth == 0, "quiet, retired")
            #expect(try reading(db, board.id).hideOwned == false, "her chip stands")

            // The redo, likewise, writes only over the value its undo left.
            _ = try ops.setReadingHideOwnedForClient(board.id, hideOwned: nil, undoLabel: label(.hideOwned))
            #expect(try stack.undo(with: ops) == label(.hideOwned))
            try ops.setReadingHideOwned(board.id, true)
            let quietRedo = try #require(try stack.redoReporting(with: ops))
            #expect(try !quietRedo.changed && reading(db, board.id).hideOwned == true)

            let gone = try gathering(ops, "Gone")
            _ = try ops.setReadingHideOwnedForClient(gone.id, hideOwned: true, undoLabel: label(.hideOwned))
            _ = try ops.deleteReading(gone.id)
            let dead = try #require(try stack.undoReporting(with: ops))
            #expect(!dead.changed && stack.depth == 0, "a gathering gone since is quiet")
        }
    }

    /// R-VX184-2 on the act: hide-owned is a gathering's display setting, and
    /// no arm of it — landed, the same value, refused on a book, undone —
    /// writes a reading's `owned`, `sealed_at` or `ai_private_at`.
    @Test func hideOwnedWritesNoOwnershipSealOrPrivateMark() throws {
        try withUndo { ops, stack, db in
            let board = try gathering(ops)
            let owned = try ops.createReading(name: "Kept", kind: .book)
            _ = try ops.setReadingOwned(owned.id, owned: true)
            let marks = {
                try db.read { db in
                    try Row.fetchAll(db, sql: "SELECT id, owned, sealed_at, ai_private_at FROM reading ORDER BY id")
                }
            }
            let before = try marks()
            for value in [Bool?.some(true), true, false, nil] {
                _ = try ops.setReadingHideOwnedForClient(board.id, hideOwned: value, undoLabel: label(.hideOwned))
                #expect(try marks() == before, "\(String(describing: value))")
            }
            #expect(throws: OperationError.wrongReadingKind(id: owned.id, expected: .gathering)) {
                try ops.setReadingHideOwnedForClient(owned.id, hideOwned: true, undoLabel: label(.hideOwned))
            }
            while stack.depth > 0 { _ = try stack.undo(with: ops) }
            #expect(try marks() == before)
        }
    }

    // MARK: - The guard

    @Test func everyActRunsItsGuardFirstAndARefusalWritesNothing() throws {
        try withUndo { ops, stack, db in
            let book = try ops.createReading(name: "Novel", kind: .book)
            let note = try ops.createPost(title: "preface")
            _ = try ops.addPostToReading(note.id, to: book.id)
            let refuse: Operations.WriteGuard = { _ in throw GuardRefused() }
            let bookRow = try row(db, "reading", book.id)
            let noteRow = try row(db, "container", note.id)
            #expect(throws: GuardRefused()) {
                try ops.setNoteWordTargetForClient(note.id, wordTarget: 5, undoLabel: label(.noteWordTarget), guardedBy: refuse)
            }
            #expect(throws: GuardRefused()) {
                try ops.setBookExtentForClient(
                    book.id, wordTarget: .some(5), maxNotes: .some(5), undoLabel: label(.bookExtent), guardedBy: refuse)
            }
            #expect(throws: GuardRefused()) {
                try ops.setMembershipPinnedForClient(note.id, in: book.id, pinned: true, undoLabel: label(.pin), guardedBy: refuse)
            }
            #expect(throws: GuardRefused()) {
                try ops.setJournalTraitForClient(book.id, on: true, undoLabel: label(.journalSetting), guardedBy: refuse)
            }
            let board = try gathering(ops)
            let boardRow = try row(db, "reading", board.id)
            #expect(throws: GuardRefused()) {
                try ops.setReadingHideOwnedForClient(board.id, hideOwned: true, undoLabel: label(.hideOwned), guardedBy: refuse)
            }
            #expect(try row(db, "reading", board.id) == boardRow)
            #expect(try row(db, "reading", book.id) == bookRow && row(db, "container", note.id) == noteRow)
            #expect(try pinStamp(db, note.id, book.id) == nil && stack.depth == 0)
        }
    }
}
