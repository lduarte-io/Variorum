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

    // MARK: - The shelf family

    /// A shelf as stored, field by field (the outbox-relevant columns).
    private func shelf(_ db: AppDatabase, _ id: String) throws -> [String?] {
        try db.read { db in
            let row = try #require(try Row.fetchOne(
                db, sql: "SELECT name, glyph, position, wing_id, deleted_at FROM shelf WHERE id = ?", arguments: [id]))
            return [row["name"], row["glyph"], row["position"], row["wing_id"], row["deleted_at"]]
        }
    }

    private func strip(_ db: AppDatabase, _ wing: String = "") throws -> [String] {
        try db.read { try Queries.shelves($0, wingID: wing).map(\.id) }
    }

    private func shelfCount(_ db: AppDatabase) throws -> Int {
        try db.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM shelf") ?? 0 }
    }

    @Test func aShelfIsMadeAtTheStripsEndWithItsGlyphInOneEntryThatRoundTrips() throws {
        try withUndo { ops, stack, db in
            let first = try ops.createShelf(name: "First")
            let made = try ops.createShelfForClient(
                name: "  Desk \u{0}", glyph: "\u{263E}", inWing: "", undoLabel: label(.shelf))
            #expect(made == .init(shelfID: made.shelfID, wingID: "", name: "Desk", glyph: "\u{263E}"),
                    "her body's trim and strip, then her glyph rule")
            #expect(try strip(db) == [first.id, made.shelfID], "at the strip's end")
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's shelf", "ONE client-named entry")
            let minted = try shelf(db, made.shelfID)
            #expect(try stack.undo(with: ops) == label(.shelf))
            #expect(try strip(db) == [first.id] && shelf(db, made.shelfID)[4] != nil, "tombstoned, never removed")
            #expect(try stack.redo(with: ops) == label(.shelf))
            #expect(try shelf(db, made.shelfID) == minted, "revived exactly as minted")

            let plain = try ops.createShelfForClient(name: "Plain", glyph: nil, inWing: "", undoLabel: label(.shelf))
            let blank = try ops.createShelfForClient(name: "Blank", glyph: " ", inWing: "", undoLabel: label(.shelf))
            #expect(plain.glyph == nil && blank.glyph == nil, "no glyph, and a blank one, are none")
            let studio = try ops.createWing(name: "Studio")
            let there = try ops.createShelfForClient(name: "Desk", glyph: nil, inWing: studio.id, undoLabel: label(.shelf))
            #expect(try strip(db, studio.id) == [there.shelfID], "a duplicate name in another wing, as at her door")
        }
    }

    /// Her glyph rule decides before anything is minted: the whole call
    /// refuses and no row exists; her body's own refusals likewise.
    @Test func aBadGlyphNameOrWingRefusesTheWholeMintBeforeAnythingIsMinted() throws {
        try withUndo { ops, stack, db in
            let count = try shelfCount(db)
            for glyph in ["ab", "\u{1F600}", "\u{2605}\u{FE0F}"] {
                #expect(throws: OperationError.invalidShelfGlyph(value: glyph)) {
                    try ops.createShelfForClient(name: "Desk", glyph: glyph, inWing: "", undoLabel: label(.shelf))
                }
            }
            #expect(throws: OperationError.invalidShelfName(name: " ")) {
                try ops.createShelfForClient(name: " ", glyph: nil, inWing: "", undoLabel: label(.shelf))
            }
            let gone = try ops.createWing(name: "Gone")
            try ops.deleteWing(gone.id)
            #expect(throws: OperationError.wingNotFound(id: gone.id)) {
                try ops.createShelfForClient(name: "Desk", glyph: nil, inWing: gone.id, undoLabel: label(.shelf))
            }
            #expect(try shelfCount(db) == count && stack.depth == 0)
        }
    }

    /// The mint's undo takes back only the shelf it made, exactly as made: a
    /// rename, glyph or move of hers since keeps it; the redo revives only
    /// what its own undo tombstoned, and never into a wing deleted since.
    @Test func theMintsUndoIsQuietOverHerChangeSinceAndItsRedoOverAnythingButItsOwnStamp() throws {
        try withUndo { ops, stack, db in
            for change in ["rename", "glyph", "move"] {
                let other = try ops.createShelf(name: "Other \(change)")
                let made = try ops.createShelfForClient(name: "Mine", glyph: nil, inWing: "", undoLabel: label(.shelf))
                switch change {
                case "rename": try ops.renameShelf(made.shelfID, to: "Hers")
                case "glyph": try ops.setShelfGlyph(made.shelfID, glyph: "\u{25C6}")
                default: try ops.moveShelf(made.shelfID, to: .before(other.id))
                }
                let quiet = try #require(try stack.undoReporting(with: ops))
                #expect(!quiet.changed && stack.depth == 0 && stack.redoDepth == 0, "\(change): quiet, retired")
                #expect(try shelf(db, made.shelfID)[4] == nil, "\(change): her shelf stands")
            }
            let attic = try ops.createWing(name: "Attic")
            let made = try ops.createShelfForClient(name: "Mine", glyph: nil, inWing: attic.id, undoLabel: label(.shelf))
            #expect(try stack.undo(with: ops) == label(.shelf))
            try ops.deleteWing(attic.id)
            let quietRedo = try #require(try stack.redoReporting(with: ops))
            #expect(try !quietRedo.changed && shelf(db, made.shelfID)[4] != nil, "no shelf revives into a dead wing")
        }
    }

    @Test func aShelfRenameLandsThroughHerBodyWithOneEntryAndTheSameNameWritesNothing() throws {
        try withUndo { ops, stack, db in
            let desk = try ops.createShelf(name: "Desk")
            let renamed = try ops.renameShelfForClient(desk.id, to: " Study \u{0}", undoLabel: label(.shelfRename))
            #expect(renamed == .init(shelfID: desk.id, before: "Desk", name: "Study", changed: true))
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's shelf rename")
            #expect(try stack.undo(with: ops) == label(.shelfRename))
            #expect(try shelf(db, desk.id)[0] == "Desk")
            #expect(try stack.redo(with: ops) == label(.shelfRename))
            #expect(try shelf(db, desk.id)[0] == "Study")

            let stored = try row(db, "shelf", desk.id)
            let queued = try outbox(db)
            let same = try ops.renameShelfForClient(desk.id, to: " Study", undoLabel: label(.shelfRename))
            #expect(same == .init(shelfID: desk.id, before: "Study", name: "Study", changed: false))
            #expect(try row(db, "shelf", desk.id) == stored && outbox(db) == queued && stack.depth == 1)
            let welcome = try ops.ensureWelcomeShelf().shelf
            #expect(try ops.renameShelfForClient(welcome.id, to: "Hello", undoLabel: label(.shelfRename)).changed,
                    "Welcome renames like any shelf")
        }
    }

    @Test func aShelfRenameRefusesInHerOpsWordsAndItsUndoIsQuietOverHerRenameSince() throws {
        try withUndo { ops, stack, db in
            let desk = try ops.createShelf(name: "Desk")
            #expect(throws: OperationError.invalidShelfName(name: "\u{0}")) {
                try ops.renameShelfForClient(desk.id, to: "\u{0}", undoLabel: label(.shelfRename))
            }
            #expect(throws: OperationError.shelfNotFound(id: "no-such-shelf")) {
                try ops.renameShelfForClient("no-such-shelf", to: "x", undoLabel: label(.shelfRename))
            }
            #expect(stack.depth == 0)
            _ = try ops.renameShelfForClient(desk.id, to: "Study", undoLabel: label(.shelfRename))
            try ops.renameShelf(desk.id, to: "Hers")
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(try !quiet.changed && stack.redoDepth == 0 && shelf(db, desk.id)[0] == "Hers")
            _ = try ops.renameShelfForClient(desk.id, to: "Study", undoLabel: label(.shelfRename))
            #expect(try stack.undo(with: ops) == label(.shelfRename))
            try ops.renameShelf(desk.id, to: "Hers again")
            let quietRedo = try #require(try stack.redoReporting(with: ops))
            #expect(try !quietRedo.changed && shelf(db, desk.id)[0] == "Hers again")
            _ = try ops.renameShelfForClient(desk.id, to: "Study", undoLabel: label(.shelfRename))
            try ops.deleteShelf(desk.id)
            let dead = try #require(try stack.undoReporting(with: ops))
            #expect(try !dead.changed && shelf(db, desk.id)[0] == "Study", "a dead shelf is not rewritten")
        }
    }

    @Test func aShelfGlyphIsSetClearedOrRefusedByHerRuleWithOneEntryEach() throws {
        try withUndo { ops, stack, db in
            let desk = try ops.createShelf(name: "Desk")
            let set = try ops.setShelfGlyphForClient(desk.id, glyph: "\u{0}\u{2767}", undoLabel: label(.shelfGlyph))
            #expect(set == .init(shelfID: desk.id, name: "Desk", glyph: "\u{2767}", changed: true))
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's shelf glyph")
            let stored = try row(db, "shelf", desk.id)
            #expect(try !ops.setShelfGlyphForClient(desk.id, glyph: " \u{2767} ", undoLabel: label(.shelfGlyph)).changed)
            #expect(try row(db, "shelf", desk.id) == stored && stack.depth == 1, "the same glyph writes nothing")
            let cleared = try ops.setShelfGlyphForClient(desk.id, glyph: nil, undoLabel: label(.shelfGlyph))
            #expect(cleared == .init(shelfID: desk.id, name: "Desk", glyph: nil, changed: true))
            #expect(try stack.undo(with: ops) == label(.shelfGlyph))
            #expect(try shelf(db, desk.id)[1] == "\u{2767}")
            #expect(try stack.undo(with: ops) == label(.shelfGlyph))
            #expect(try shelf(db, desk.id)[1] == nil)
            #expect(try stack.redo(with: ops) == label(.shelfGlyph))
            #expect(try shelf(db, desk.id)[1] == "\u{2767}")
            for glyph in ["ab", "\u{1F600}"] {
                #expect(throws: OperationError.invalidShelfGlyph(value: glyph)) {
                    try ops.setShelfGlyphForClient(desk.id, glyph: glyph, undoLabel: label(.shelfGlyph))
                }
            }
            // Her glyph since: the entry is quiet.
            _ = try ops.setShelfGlyphForClient(desk.id, glyph: "\u{25C6}", undoLabel: label(.shelfGlyph))
            try ops.setShelfGlyph(desk.id, glyph: "\u{2736}")
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(try !quiet.changed && shelf(db, desk.id)[1] == "\u{2736}")
        }
    }

    /// The no-op is the strip's order, not the key: a shelf already first,
    /// last, right after or right before its anchor writes nothing.
    @Test func aMoveThatLeavesTheStripAsItIsWritesNothing() throws {
        #expect(Operations.shelfMoveKeepsTheStrip(["a", "b", "c"], moving: "a", to: .start))
        #expect(Operations.shelfMoveKeepsTheStrip(["a", "b", "c"], moving: "c", to: .end))
        #expect(Operations.shelfMoveKeepsTheStrip(["a", "b", "c"], moving: "b", to: .after("a")))
        #expect(Operations.shelfMoveKeepsTheStrip(["a", "b", "c"], moving: "b", to: .before("c")))
        #expect(!Operations.shelfMoveKeepsTheStrip(["a", "b", "c"], moving: "b", to: .start))
        #expect(!Operations.shelfMoveKeepsTheStrip(["a", "b", "c"], moving: "a", to: .after("c")))
        #expect(!Operations.shelfMoveKeepsTheStrip(["a", "b", "c"], moving: "a", to: .after("z")), "her body refuses")
        #expect(!Operations.shelfMoveKeepsTheStrip(["a", "b", "c"], moving: "z", to: .start))
        try withUndo { ops, stack, db in
            let a = try ops.createShelf(name: "A")
            let b = try ops.createShelf(name: "B")
            let c = try ops.createShelf(name: "C")
            let stored = try [a, b, c].map { try row(db, "shelf", $0.id) }
            let queued = try outbox(db)
            for insert in [Operations.InsertPosition.start, .after(a.id), .before(c.id)] {
                let moved = try ops.moveShelfForClient(
                    insert == .start ? a.id : b.id, to: insert, undoLabel: label(.shelfMove))
                #expect(!moved.changed, "\(insert)")
            }
            #expect(try !ops.moveShelfForClient(c.id, to: .end, undoLabel: label(.shelfMove)).changed)
            #expect(try [a, b, c].map { try row(db, "shelf", $0.id) } == stored && outbox(db) == queued)
            #expect(stack.depth == 0)
        }
    }

    @Test func aMoveLandsThroughHerBodyAndItsUndoRestoresTheExactEarlierKey() throws {
        try withUndo { ops, stack, db in
            let a = try ops.createShelf(name: "A")
            let b = try ops.createShelf(name: "B")
            let c = try ops.createShelf(name: "C")
            let key = try shelf(db, c.id)[2]
            let moved = try ops.moveShelfForClient(c.id, to: .start, undoLabel: label(.shelfMove))
            #expect(moved == .init(shelfID: c.id, wingID: "", name: "C", changed: true))
            #expect(try strip(db) == [c.id, a.id, b.id])
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's shelf move")
            #expect(try stack.undo(with: ops) == label(.shelfMove))
            #expect(try strip(db) == [a.id, b.id, c.id] && shelf(db, c.id)[2] == key, "its exact earlier key")
            #expect(try stack.redo(with: ops) == label(.shelfMove))
            #expect(try strip(db) == [c.id, a.id, b.id])
            _ = try ops.moveShelfForClient(c.id, to: .after(a.id), undoLabel: label(.shelfMove))
            _ = try ops.moveShelfForClient(a.id, to: .before(b.id), undoLabel: label(.shelfMove))
            _ = try ops.moveShelfForClient(b.id, to: .end, undoLabel: label(.shelfMove))
            #expect(try strip(db) == [c.id, a.id, b.id], "after, before, and an end it already held")
            // Her move since: the entry is quiet.
            _ = try ops.moveShelfForClient(a.id, to: .end, undoLabel: label(.shelfMove))
            try ops.moveShelf(a.id, to: .start)
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(try !quiet.changed && strip(db).first == a.id, "her move stands")
        }
    }

    /// An anchor that is not a live shelf of the SAME wing refuses in her
    /// op's words with the anchor's id — another wing's, a deleted one, an id
    /// naming nothing.
    @Test func aMovesAnchorNotLiveInTheSameWingRefusesInHerOpsWords() throws {
        try withUndo { ops, stack, db in
            let a = try ops.createShelf(name: "A")
            _ = try ops.createShelf(name: "B")
            let attic = try ops.createWing(name: "Attic")
            let away = try ops.createShelf(name: "Away", wingID: attic.id)
            let gone = try ops.createShelf(name: "Gone")
            try ops.deleteShelf(gone.id)
            let stored = try row(db, "shelf", a.id)
            for anchor in [away.id, gone.id, "no-such-shelf"] {
                for insert in [Operations.InsertPosition.after(anchor), .before(anchor)] {
                    #expect(throws: OperationError.shelfNotFound(id: anchor)) {
                        try ops.moveShelfForClient(a.id, to: insert, undoLabel: label(.shelfMove))
                    }
                }
            }
            #expect(try row(db, "shelf", a.id) == stored && stack.depth == 0)
        }
    }

    /// The shelf alone: its books keep their pointers and read as unshelved;
    /// the count is every live, unarchived book and gathering on it. The undo
    /// revives it on the act's exact stamp and the books sit on it again.
    @Test func aDeleteTombstonesTheShelfAloneAndItsUndoPutsItsBooksBackOnIt() throws {
        try withUndo { ops, stack, db in
            let desk = try ops.createShelf(name: "Desk")
            let novel = try ops.createReading(name: "Novel", kind: .book)
            let tag = try ops.createTag(name: "idea")
            let board = try ops.createReading(name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let away = try ops.createReading(name: "Away", kind: .book)
            for reading in [novel.id, board.id, away.id] { try ops.setReadingShelf(reading, shelf: desk.id) }
            try ops.placeReading(novel.id, at: .top)
            try ops.archiveReading(away.id)
            let books = try [novel.id, board.id, away.id].map { try row(db, "reading", $0) }
            let deleted = try ops.deleteShelfForClient(desk.id, undoLabel: label(.shelfDelete))
            #expect(deleted == .init(shelfID: desk.id, wingID: "", name: "Desk", books: 2), "the archived one aside")
            #expect(try shelf(db, desk.id)[4] != nil)
            #expect(try [novel.id, board.id, away.id].map { try row(db, "reading", $0) } == books, "no book is touched")
            let resolved = { (id: String) in
                try db.read { db in try Queries.resolvedShelf(db, of: try #require(try Reading.fetchOne(db, key: id)))?.id }
            }
            #expect(try resolved(novel.id) == nil, "unshelved")
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's shelf deletion")
            #expect(try stack.undo(with: ops) == label(.shelfDelete))
            #expect(try shelf(db, desk.id)[4] == nil && resolved(novel.id) == desk.id, "its books sit on it again")
            #expect(try stack.redo(with: ops) == label(.shelfDelete))
            #expect(try resolved(novel.id) == nil)
            #expect(try stack.undo(with: ops) == label(.shelfDelete), "the redo's own stamp is the next undo's")
            #expect(try resolved(novel.id) == desk.id)
        }
    }

    /// The delete's undo revives only the act's own tombstone: not a shelf
    /// deleted again since, not into a wing deleted since, and not a Welcome
    /// shelf once another stands in its wing.
    @Test func aDeletesUndoIsQuietOverAnotherStampADeadWingOrASecondWelcome() throws {
        try withUndo { ops, stack, db in
            let desk = try ops.createShelf(name: "Desk")
            _ = try ops.deleteShelfForClient(desk.id, undoLabel: label(.shelfDelete))
            #expect(try stack.undo(with: ops) == label(.shelfDelete))
            try ops.deleteShelf(desk.id)
            let quietRedo = try #require(try stack.redoReporting(with: ops))
            #expect(!quietRedo.changed, "the redo deletes only a live shelf")

            let attic = try ops.createWing(name: "Attic")
            let loft = try ops.createShelf(name: "Loft", wingID: attic.id)
            _ = try ops.deleteShelfForClient(loft.id, undoLabel: label(.shelfDelete))
            try ops.deleteWing(attic.id)
            let deadWing = try #require(try stack.undoReporting(with: ops))
            #expect(try !deadWing.changed && shelf(db, loft.id)[4] != nil, "no shelf revives into a dead wing")

            let welcome = try ops.ensureWelcomeShelf().shelf
            _ = try ops.deleteShelfForClient(welcome.id, undoLabel: label(.shelfDelete))
            let fresh = try ops.ensureWelcomeShelf()
            #expect(fresh.minted)
            let twin = try #require(try stack.undoReporting(with: ops))
            #expect(try !twin.changed && shelf(db, welcome.id)[4] != nil, "the fresh Welcome stands alone")
            #expect(try ops.ensureWelcomeShelf().shelf.id == fresh.shelf.id)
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

            // The shelf family: the guard before her glyph rule, her bodies'
            // refusals and anything minted.
            let other = try ops.createShelf(name: "Other")
            let shelves = try db.read { try Row.fetchAll($0, sql: "SELECT * FROM shelf ORDER BY id") }
            #expect(throws: GuardRefused()) {
                try ops.createShelfForClient(name: "New", glyph: "ab", inWing: "", undoLabel: label(.shelf), guardedBy: refuse)
            }
            #expect(throws: GuardRefused()) {
                try ops.renameShelfForClient(shelf.id, to: "Study", undoLabel: label(.shelfRename), guardedBy: refuse)
            }
            #expect(throws: GuardRefused()) {
                try ops.setShelfGlyphForClient(shelf.id, glyph: "ab", undoLabel: label(.shelfGlyph), guardedBy: refuse)
            }
            #expect(throws: GuardRefused()) {
                try ops.moveShelfForClient(shelf.id, to: .after(other.id), undoLabel: label(.shelfMove), guardedBy: refuse)
            }
            #expect(throws: GuardRefused()) {
                try ops.deleteShelfForClient("no-such-shelf", undoLabel: label(.shelfDelete), guardedBy: refuse)
            }
            #expect(throws: GuardRefused()) {
                try ops.deleteShelfForClient(shelf.id, undoLabel: label(.shelfDelete), guardedBy: refuse)
            }
            #expect(try db.read { try Row.fetchAll($0, sql: "SELECT * FROM shelf ORDER BY id") } == shelves)
            #expect(stack.depth == 0)
        }
    }
}
