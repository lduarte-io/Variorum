import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THE BOOKCASE'S FURNITURE on the wire — the acts (`notes/plans/vx-1168-execution-plan.md`):
// `renameWingForClient` and `setReadingShelfForClient`, each her undo-less
// door's body behind the caller's guard. Exact state transitions: the guard
// first; her op's refusals; the no-op (nothing written, no entry); ONE
// client-named entry whose halves are compare-and-set — quiet and retired over
// a change of hers since. Who may act is the server's per-call rule
// (`MCPShelvesServerTests`). Her own doors' suites run unmodified as the
// extracted bodies' parity proof (`WingOperationsTests`, `BookcaseShelfTests`).

private struct GuardRefused: Error, Equatable {}

@Suite("VX-1168 — the Bookcase's furniture on the wire: the acts")
struct MCPShelvesActsTests {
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

    private func wingName(_ db: AppDatabase, _ id: String) throws -> String? {
        try db.read { try String.fetchOne($0, sql: "SELECT name FROM wing WHERE id = ?", arguments: [id]) }
    }

    private func outbox(_ db: AppDatabase) throws -> Int {
        try db.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM sync_outbox") ?? 0 }
    }

    // MARK: - A wing's name

    @Test func aWingRenameLandsThroughHerBodyWithOneEntryThatRoundTrips() throws {
        try withUndo { ops, stack, db in
            let wing = try ops.createWing(name: "Studio")
            let result = try ops.renameWingForClient(wing.id, to: "  Workshop \u{0}", undoLabel: label(.wingRename))
            #expect(result == .init(wingID: wing.id, name: "Workshop", changed: true), "her body's trim and strip")
            #expect(try wingName(db, wing.id) == "Workshop")
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's wing rename", "ONE client-named entry")
            #expect(try stack.undo(with: ops) == label(.wingRename))
            #expect(try wingName(db, wing.id) == "Studio")
            #expect(try stack.redo(with: ops) == label(.wingRename))
            #expect(try wingName(db, wing.id) == "Workshop")
        }
    }

    @Test func theSameNameWritesNothingAndRegistersNothing() throws {
        try withUndo { ops, stack, db in
            let wing = try ops.createWing(name: "Studio")
            let before = try row(db, "wing", wing.id)
            let queued = try outbox(db)
            for asked in ["Studio", " Studio ", "Studio\u{0}"] {
                let result = try ops.renameWingForClient(wing.id, to: asked, undoLabel: label(.wingRename))
                #expect(result == .init(wingID: wing.id, name: "Studio", changed: false), "\(asked)")
            }
            #expect(try row(db, "wing", wing.id) == before, "not even updated_at moves")
            #expect(try outbox(db) == queued && stack.depth == 0)
        }
    }

    /// Duplicate names are legal at her op (the schema has no natural key),
    /// so the act checks none — another wing's name, and Home's, land.
    @Test func aDuplicateNameLandsAsAtHerOp() throws {
        try withUndo { ops, _, db in
            let one = try ops.createWing(name: "Studio")
            let two = try ops.createWing(name: "Attic")
            #expect(try ops.renameWingForClient(two.id, to: "Studio", undoLabel: label(.wingRename)).changed)
            #expect(try ops.renameWingForClient(one.id, to: "Home", undoLabel: label(.wingRename)).changed)
            #expect(try wingName(db, two.id) == "Studio" && wingName(db, one.id) == "Home")
        }
    }

    @Test func homeADeadWingAndABlankNameRefuseInHerOpsWords() throws {
        try withUndo { ops, stack, db in
            #expect(throws: OperationError.wingNotFound(id: "")) {
                try ops.renameWingForClient("", to: "Lobby", undoLabel: label(.wingRename))
            }
            #expect(throws: OperationError.wingNotFound(id: "no-such-wing")) {
                try ops.renameWingForClient("no-such-wing", to: "Lobby", undoLabel: label(.wingRename))
            }
            let gone = try ops.createWing(name: "Gone")
            try ops.deleteWing(gone.id)
            #expect(throws: OperationError.wingNotFound(id: gone.id)) {
                try ops.renameWingForClient(gone.id, to: "Back", undoLabel: label(.wingRename))
            }
            let wing = try ops.createWing(name: "Studio")
            let before = try row(db, "wing", wing.id)
            for blank in ["", "   ", "\u{0}"] {
                #expect(throws: OperationError.invalidWingName(name: blank)) {
                    try ops.renameWingForClient(wing.id, to: blank, undoLabel: label(.wingRename))
                }
            }
            #expect(try row(db, "wing", wing.id) == before && stack.depth == 0)
        }
    }

    @Test func theRenameUndoIsQuietOverHerRenameSinceAndOverAGoneWing() throws {
        try withUndo { ops, stack, db in
            let wing = try ops.createWing(name: "Studio")
            _ = try ops.renameWingForClient(wing.id, to: "Workshop", undoLabel: label(.wingRename))
            try ops.renameWing(wing.id, to: "Hers")
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(!quiet.changed && stack.depth == 0 && stack.redoDepth == 0, "quiet, retired")
            #expect(try wingName(db, wing.id) == "Hers", "her rename stands")

            // The redo, likewise, writes only over the name its undo left.
            _ = try ops.renameWingForClient(wing.id, to: "Workshop", undoLabel: label(.wingRename))
            #expect(try stack.undo(with: ops) == label(.wingRename))
            #expect(try wingName(db, wing.id) == "Hers")
            try ops.renameWing(wing.id, to: "Hers again")
            let quietRedo = try #require(try stack.redoReporting(with: ops))
            #expect(try !quietRedo.changed && wingName(db, wing.id) == "Hers again")

            let gone = try ops.createWing(name: "Gone")
            _ = try ops.renameWingForClient(gone.id, to: "Going", undoLabel: label(.wingRename))
            try ops.deleteWing(gone.id)
            let dead = try #require(try stack.undoReporting(with: ops))
            #expect(!dead.changed && stack.depth == 0, "a wing gone since is quiet")
            #expect(try wingName(db, gone.id) == "Going", "the dead row is not rewritten")
        }
    }

    // MARK: - A book's shelf

    /// Where a reading sits, as stored: its pointer and its "my order" key.
    private func place(_ db: AppDatabase, _ id: String) throws -> [String?] {
        try db.read { db in
            let row = try #require(try Row.fetchOne(
                db, sql: "SELECT shelf_id, shelf_position FROM reading WHERE id = ?", arguments: [id]))
            return [row["shelf_id"], row["shelf_position"]]
        }
    }

    @Test func aShelfLandsThroughHerBodyWithOneEntryThatRestoresTheEarlierOrderKey() throws {
        try withUndo { ops, stack, db in
            let fiction = try ops.createShelf(name: "Fiction")
            let poetry = try ops.createShelf(name: "Poetry")
            let novel = try ops.createReading(name: "Novel", kind: .book)
            let other = try ops.createReading(name: "Other", kind: .book)
            try ops.setReadingShelf(novel.id, shelf: fiction.id)
            try ops.setReadingShelf(other.id, shelf: fiction.id)
            try ops.placeReading(novel.id, at: .bottom)
            let placed = try place(db, novel.id)
            #expect(placed[0] == fiction.id && placed[1] != nil, "a hand-placed key in Fiction's order")

            let moved = try ops.setReadingShelfForClient(novel.id, shelf: poetry.id, undoLabel: label(.bookShelf))
            #expect(moved == .init(bookID: novel.id, shelfID: poetry.id, changed: true))
            #expect(try place(db, novel.id) == [poetry.id, nil], "her body: it arrives never-placed")
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's book shelving", "ONE client-named entry")
            #expect(try stack.undo(with: ops) == label(.bookShelf))
            #expect(try place(db, novel.id) == placed, "back on Fiction at its exact earlier key")
            #expect(try stack.redo(with: ops) == label(.bookShelf))
            #expect(try place(db, novel.id) == [poetry.id, nil])

            // Off the shelf (unshelved), and back on it by undo.
            let off = try ops.setReadingShelfForClient(novel.id, shelf: nil, undoLabel: label(.bookShelf))
            #expect(off == .init(bookID: novel.id, shelfID: nil, changed: true))
            #expect(try place(db, novel.id) == [nil, nil])
            #expect(try stack.undo(with: ops) == label(.bookShelf))
            #expect(try place(db, novel.id) == [poetry.id, nil])
        }
    }

    @Test func aGatheringAndAFinishedSealedOrArchivedBookMoveAsAtHerDoor() throws {
        try withUndo { ops, _, db in
            let shelf = try ops.createShelf(name: "Desk")
            let tag = try ops.createTag(name: "idea")
            let board = try ops.createReading(name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let finished = try ops.createReading(name: "Done", kind: .book)
            try ops.lockReading(finished.id)
            let sealed = try ops.createReading(name: "Sealed", kind: .book)
            _ = try ops.sealReading(sealed.id)
            let archived = try ops.createReading(name: "Away", kind: .book)
            try ops.archiveReading(archived.id)
            let act: Operations.MCPWriteAct = .bookShelf
            for reading in [board.id, finished.id, sealed.id, archived.id] {
                let result = try ops.setReadingShelfForClient(
                    reading, shelf: shelf.id, undoLabel: label(reading == board.id ? .gatheringShelf : act))
                #expect(try result.changed && place(db, reading) == [shelf.id, nil], "\(reading)")
            }
        }
    }

    /// Already where it reads as sitting: nothing written, no entry. A pointer
    /// to a shelf deleted since reads UNSHELVED, so taking such a book off its
    /// shelf is a no-op that keeps its pointer and key exactly.
    @Test func alreadyWhereItSitsWritesNothingAndADanglingPointerReadsUnshelved() throws {
        try withUndo { ops, stack, db in
            let shelf = try ops.createShelf(name: "Desk")
            let gone = try ops.createShelf(name: "Gone")
            let novel = try ops.createReading(name: "Novel", kind: .book)
            let loose = try ops.createReading(name: "Loose", kind: .book)
            let stranded = try ops.createReading(name: "Stranded", kind: .book)
            try ops.setReadingShelf(novel.id, shelf: shelf.id)
            try ops.setReadingShelf(stranded.id, shelf: gone.id)
            try ops.placeReading(stranded.id, at: .top)
            try ops.deleteShelf(gone.id)
            let queued = try outbox(db)
            let rows = try [novel.id, loose.id, stranded.id].map { try row(db, "reading", $0) }
            #expect(try !ops.setReadingShelfForClient(novel.id, shelf: shelf.id, undoLabel: label(.bookShelf)).changed)
            #expect(try !ops.setReadingShelfForClient(loose.id, shelf: nil, undoLabel: label(.bookShelf)).changed)
            let dangling = try ops.setReadingShelfForClient(stranded.id, shelf: nil, undoLabel: label(.bookShelf))
            #expect(dangling == .init(bookID: stranded.id, shelfID: nil, changed: false))
            #expect(try [novel.id, loose.id, stranded.id].map { try row(db, "reading", $0) } == rows,
                    "not a byte moves — the stranded book keeps its pointer and its key")
            #expect(try outbox(db) == queued && stack.depth == 0)
        }
    }

    /// A shelf that is not live in the reading's own wing refuses in her op's
    /// words, whatever the reason — another wing's, a deleted one, an id naming
    /// nothing, and the reading's own dead pointer asked for again.
    @Test func aShelfNotLiveInTheReadingsWingRefusesInHerOpsWords() throws {
        try withUndo { ops, stack, db in
            let attic = try ops.createWing(name: "Attic")
            let away = try ops.createShelf(name: "Away", wingID: attic.id)
            let gone = try ops.createShelf(name: "Gone")
            let novel = try ops.createReading(name: "Novel", kind: .book)
            try ops.setReadingShelf(novel.id, shelf: gone.id)
            try ops.deleteShelf(gone.id)
            let before = try row(db, "reading", novel.id)
            for shelfID in [away.id, gone.id, "no-such-shelf"] {
                #expect(throws: OperationError.shelfNotFound(id: shelfID)) {
                    try ops.setReadingShelfForClient(novel.id, shelf: shelfID, undoLabel: label(.bookShelf))
                }
            }
            #expect(try row(db, "reading", novel.id) == before && stack.depth == 0)
            #expect(throws: OperationError.readingNotFound(id: "no-such-book")) {
                try ops.setReadingShelfForClient("no-such-book", shelf: nil, undoLabel: label(.bookShelf))
            }
        }
    }

    @Test func theShelfUndoIsQuietOverHerMoveSinceAGoneBookAndAMoveToAnotherWing() throws {
        try withUndo { ops, stack, db in
            let fiction = try ops.createShelf(name: "Fiction")
            let poetry = try ops.createShelf(name: "Poetry")
            let novel = try ops.createReading(name: "Novel", kind: .book)
            _ = try ops.setReadingShelfForClient(novel.id, shelf: fiction.id, undoLabel: label(.bookShelf))
            try ops.setReadingShelf(novel.id, shelf: poetry.id)
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(!quiet.changed && stack.depth == 0 && stack.redoDepth == 0, "quiet, retired")
            #expect(try place(db, novel.id) == [poetry.id, nil], "her move stands")

            // The redo, likewise, writes only over the pointer its undo left.
            _ = try ops.setReadingShelfForClient(novel.id, shelf: fiction.id, undoLabel: label(.bookShelf))
            #expect(try stack.undo(with: ops) == label(.bookShelf))
            #expect(try place(db, novel.id) == [poetry.id, nil])
            try ops.setReadingShelf(novel.id, shelf: nil)
            let quietRedo = try #require(try stack.redoReporting(with: ops))
            #expect(try !quietRedo.changed && place(db, novel.id) == [nil, nil])

            // A book moved to another wing since lands unshelved there: the
            // entry is no longer its (never a pointer across wings).
            let attic = try ops.createWing(name: "Attic")
            let traveler = try ops.createReading(name: "Traveler", kind: .book)
            try ops.setReadingShelf(traveler.id, shelf: fiction.id)
            _ = try ops.setReadingShelfForClient(traveler.id, shelf: nil, undoLabel: label(.bookShelf))
            _ = try ops.moveReadingToWing(traveler.id, to: attic.id)
            let crossed = try #require(try stack.undoReporting(with: ops))
            #expect(try !crossed.changed && place(db, traveler.id) == [nil, nil], "no Home shelf in the Attic")

            let gone = try ops.createReading(name: "Gone", kind: .book)
            _ = try ops.setReadingShelfForClient(gone.id, shelf: fiction.id, undoLabel: label(.bookShelf))
            _ = try ops.deleteReading(gone.id)
            let dead = try #require(try stack.undoReporting(with: ops))
            #expect(!dead.changed && stack.depth == 0, "a book gone since is quiet")
        }
    }

    /// The undo restores even a pointer to a shelf deleted since (it read
    /// unshelved before the act and does again); the redo onto a shelf
    /// deleted since is quiet — it could not land as the act did.
    @Test func theUndoRestoresExactlyAndTheRedoNeverLandsOnADeadShelf() throws {
        try withUndo { ops, stack, db in
            let old = try ops.createShelf(name: "Old")
            let new = try ops.createShelf(name: "New")
            let novel = try ops.createReading(name: "Novel", kind: .book)
            try ops.setReadingShelf(novel.id, shelf: old.id)
            try ops.placeReading(novel.id, at: .top)
            let placed = try place(db, novel.id)
            _ = try ops.setReadingShelfForClient(novel.id, shelf: new.id, undoLabel: label(.bookShelf))
            try ops.deleteShelf(old.id)
            #expect(try stack.undo(with: ops) == label(.bookShelf))
            #expect(try place(db, novel.id) == placed, "the old pointer and key, exactly")
            try ops.deleteShelf(new.id)
            let quietRedo = try #require(try stack.redoReporting(with: ops))
            #expect(try !quietRedo.changed && place(db, novel.id) == placed)
        }
    }

    // MARK: - The guard

    @Test func everyActRunsItsGuardFirstAndARefusalWritesNothing() throws {
        try withUndo { ops, stack, db in
            let wing = try ops.createWing(name: "Studio")
            let refuse: Operations.WriteGuard = { _ in throw GuardRefused() }
            let wingRow = try row(db, "wing", wing.id)
            #expect(throws: GuardRefused()) {
                try ops.renameWingForClient(wing.id, to: "Workshop", undoLabel: label(.wingRename), guardedBy: refuse)
            }
            // The guard speaks before her body's own refusals too.
            #expect(throws: GuardRefused()) {
                try ops.renameWingForClient("", to: "Lobby", undoLabel: label(.wingRename), guardedBy: refuse)
            }
            #expect(try row(db, "wing", wing.id) == wingRow && stack.depth == 0)
            let shelf = try ops.createShelf(name: "Desk")
            let novel = try ops.createReading(name: "Novel", kind: .book)
            let bookRow = try row(db, "reading", novel.id)
            #expect(throws: GuardRefused()) {
                try ops.setReadingShelfForClient(novel.id, shelf: shelf.id, undoLabel: label(.bookShelf), guardedBy: refuse)
            }
            #expect(throws: GuardRefused()) {
                try ops.setReadingShelfForClient(novel.id, shelf: "no-such-shelf", undoLabel: label(.bookShelf),
                                                 guardedBy: refuse)
            }
            #expect(try row(db, "reading", novel.id) == bookRow && stack.depth == 0)
        }
    }
}
