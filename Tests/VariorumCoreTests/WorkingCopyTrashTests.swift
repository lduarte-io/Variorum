import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The Trash after the import of a working copy is undone. The undo takes back
/// blocks that had already left the note (set aside, or left behind by a merge
/// or a divide), and those have no live slot to die with the note by. They are
/// still that note's: the note is one row, and Put back on it returns all of it.
@Suite("A working copy: the Trash after its import is undone")
struct WorkingCopyTrashTests {
    private typealias File = VariorumFile

    private func importPoem(_ ops: Operations, _ db: AppDatabase) throws -> Operations.WorkingCopyImport {
        try ops.importWorkingCopy(try File.workingCopy(from: try db.workingCopy(try WorkedPoem(ops).post)))
    }

    private func formers(_ copy: Operations.WorkingCopyImport) -> [String] {
        copy.archivedBlockIDs + copy.leftBehindBlockIDs
    }

    private func trash(_ db: AppDatabase, _ copy: Operations.WorkingCopyImport) throws -> [Queries.TrashItem] {
        try db.read { try Queries.trash($0, now: copy.post.createdAt.addingTimeInterval(3600)) }
    }

    /// What the note's own tray lists: set aside, then left behind.
    private func tray(_ db: AppDatabase, _ postID: String) throws -> [Set<String>] {
        try db.read {
            [Set(try Queries.archivedBlocks($0, postID: postID).map(\.blockID)),
             Set(try Queries.preservedOriginals($0, postID: postID).map(\.blockID))]
        }
    }

    private func isLive(_ db: AppDatabase, _ table: String, _ id: String) throws -> Bool {
        try db.deletedAt(table, id) == nil
    }

    // MARK: - One row

    @Test func anUndoneImportIsListedAsTheSameNoteDeletedByHandIs() throws {
        try withLibrary(seed: 60) { ops, db, stack in
            let data = try db.workingCopy(try WorkedPoem(ops).post)
            let byHand = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let undone = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let before = Set(try trash(db, undone).map(\.id))
            func took(_ copy: Operations.WorkingCopyImport) throws -> [String] {
                let ids = Set([copy.post.id] + copy.versionIDs + copy.blockIDs + formers(copy))
                return try trash(db, copy).filter { ids.contains($0.id) }
                    .map { "\($0.kind) \($0.title ?? "") \($0.versionOfNoteID == copy.post.id)" }.sorted()
            }
            #expect(try stack.undo(with: ops) == "Import")
            try ops.deleteContainer(byHand.post.id)
            #expect(try took(undone) == ["note Platform false", "note Platform true", "note Platform true"])
            #expect(try took(undone) == took(byHand))
            // Nothing else was added to the Trash by either.
            #expect(try trash(db, undone).filter { !before.contains($0.id) }.count == 6)
        }
    }

    @Test func deleteNowOnTheOneRowTakesEveryBlockItStandsFor() throws {
        try withLibrary(seed: 61) { ops, db, stack in
            let copy = try importPoem(ops, db)
            #expect(try stack.undo(with: ops) == "Import")
            let going = try db.read {
                try PurgeFamily.expand($0, roots: [SyncPurgeTarget(table: "container", rowID: copy.post.id)])
            }
            #expect(going.ids(in: "block") == Set(copy.blockIDs + formers(copy)))
        }
    }

    // MARK: - Put back

    @Test func putBackOnTheNotesRowReturnsEveryRowTheImportMinted() throws {
        try withLibrary(seed: 62) { ops, db, stack in
            let copy = try importPoem(ops, db)
            let ids = [copy.post.id] + copy.versionIDs
            let landed = try db.rows(ofFamily: ids), before = Set(try trash(db, copy).map(\.id))
            let aside = try tray(db, copy.post.id)
            #expect(aside == [Set(copy.archivedBlockIDs), Set(copy.leftBehindBlockIDs)])

            #expect(try stack.undo(with: ops) == "Import")
            try ops.restoreContainer(copy.post.id)
            // Out of the note as they were, not placed in it: the slots each
            // released keep their days.
            #expect(try db.rows(ofFamily: ids).dropping(["updated_at"]) == landed.dropping(["updated_at"]))
            #expect(try tray(db, copy.post.id) == aside)
            #expect(Set(try trash(db, copy).map(\.id)) == before)
            #expect(try ops.unarchiveBlock(copy.archivedBlockIDs[1]) == .itsOldPlace(home: .post))
        }
    }

    @Test func aBlockDeletedOnItsOwnKeepsItsOwnRowAndIsNotReturnedByTheNotes() throws {
        try withLibrary(seed: 63) { ops, db, stack in
            let copy = try importPoem(ops, db)
            let before = Set(try trash(db, copy).map(\.id))
            // A placed one, one set aside and one left behind. Deleted by a
            // caller with no undo stack, so the import is still the last act.
            let own = [copy.blockIDs[1], copy.archivedBlockIDs[1], copy.leftBehindBlockIDs[0]]
            for block in own { try Operations().deleteBlock(block) }
            let stamps = try own.map { try db.deletedAt("block", $0) }

            #expect(try stack.undo(with: ops) == "Import")
            func rows() throws -> Set<String> { Set(try trash(db, copy).map(\.id)).subtracting(before) }
            #expect(try rows() == Set([copy.post.id] + copy.versionIDs + own))

            try ops.restoreContainer(copy.post.id)
            #expect(try rows() == Set(own))
            #expect(try own.map { try db.deletedAt("block", $0) } == stamps)
            for block in Set(copy.blockIDs + formers(copy)).subtracting(own) { #expect(try isLive(db, "block", block)) }
        }
    }

    @Test func aNoteDeletedByHandGoesAndComesBackAsItAlwaysHas() throws {
        try withLibrary(seed: 64) { ops, db, _ in
            let copy = try importPoem(ops, db)
            let ids = [copy.post.id] + copy.versionIDs
            let landed = try db.rows(ofFamily: ids)
            try ops.deleteContainer(copy.post.id)
            // What had left the note never died with it.
            for block in formers(copy) { #expect(try isLive(db, "block", block)) }
            for block in copy.blockIDs { #expect(try !isLive(db, "block", block)) }
            try ops.restoreContainer(copy.post.id)
            #expect(try db.rows(ofFamily: ids).dropping(["updated_at"]) == landed.dropping(["updated_at"]))
        }
    }

    @Test func aBlockThatDiedInAnotherNoteComesBackWithThatNoteAndNotTheOneItLeft() throws {
        try withLibrary(seed: 65) { ops, db, _ in
            // Set aside in one note, put back, moved to another: it still
            // remembers the first. Both go to the Trash with their book.
            let (first, second) = (try ops.createPost(title: "First").id, try ops.createPost(title: "Second").id)
            try ops.newBlock(in: first, text: "Stays.")
            let moved = try ops.newBlock(in: first, text: "Moves.").block.id
            let book = try ops.createReading(name: "Both", kind: .book).id
            for post in [first, second] { try ops.addPostToReading(post, to: book) }
            try ops.setReadingOwned(book, owned: true)
            try ops.archiveBlock(moved)
            _ = try ops.unarchiveBlock(moved)
            try ops.moveBlock(moved, to: second)
            #expect(try db.fetchString("SELECT last_container_id FROM block WHERE id = ?", [moved]) == first)

            try ops.deleteReadingWithNotes(book)
            try ops.restoreContainer(first)
            #expect(try !isLive(db, "block", moved))
            #expect(try tray(db, first) == [[], []])
            try ops.restoreContainer(second)
            #expect(try db.read { try Queries.renderPost($0, containerID: second).map(\.blockID) } == [moved])
        }
    }

    @Test func aVersionMadeANoteOfItsOwnComesBackWithWhatItHadLeftBehind() throws {
        try withLibrary(seed: 66) { ops, db, stack in
            let copy = try importPoem(ops, db)
            let note = copy.versionIDs[0]
            let before = Set(try trash(db, copy).map(\.id))
            let quiet = Operations()
            try quiet.promoteNoteVersion(note, of: copy.post.id)
            let read = try db.read { try Queries.renderPost($0, containerID: note).map(\.blockID) }
            let joined = try quiet.merge(read[0], read[1]).block.id

            #expect(try stack.undo(with: ops) == "Import")
            #expect(Set(try trash(db, copy).map(\.id)).subtracting(before) == Set([copy.post.id] + copy.versionIDs))
            try ops.restoreContainer(note)
            #expect(try db.read { try Queries.renderPost($0, containerID: note).map(\.blockID) }.first == joined)
            #expect(try tray(db, note) == [[], Set(read.prefix(2))])
            // The note it was a Version of is still in the Trash, whole.
            for block in copy.blockIDs + formers(copy) { #expect(try !isLive(db, "block", block)) }
        }
    }

    @Test func putBackSpeaksForABlockAnotherDeviceWasToldToDeleteForever() throws {
        // A device that lists these blocks one by one can be told to purge one
        // of them, and that intent arrives here naming the block.
        try withLibrary(seed: 67) { ops, db, stack in
            let copy = try importPoem(ops, db)
            #expect(try stack.undo(with: ops) == "Import")
            #expect(try ops.requestPurge(
                [SyncPurgeTarget(table: "block", rowID: copy.archivedBlockIDs[0])]) == 1)
            try ops.restoreContainer(copy.post.id)
            #expect(try isLive(db, "block", copy.archivedBlockIDs[0]))
            #expect(try db.fetchInt("SELECT COUNT(*) FROM purge_intent WHERE deleted_at IS NULL") == 0)
        }
    }

    @Test func theWiresPutBackReturnsEverythingAndItsUndoSendsTheOneRowBack() throws {
        try withLibrary(seed: 68) { ops, db, stack in
            let copy = try importPoem(ops, db)
            let ids = [copy.post.id] + copy.versionIDs
            let landed = try db.rows(ofFamily: ids).dropping(["updated_at"])
            #expect(try stack.undo(with: ops) == "Import")
            let listed = try trash(db, copy)

            _ = try ops.restoreNoteForClient(copy.post.id, undoLabel: "put back")
            #expect(try db.rows(ofFamily: ids).dropping(["updated_at"]) == landed)
            #expect(try stack.undo(with: ops) == "put back")
            #expect(try trash(db, copy) == listed)
            #expect(try stack.redo(with: ops) == "put back")
            #expect(try db.rows(ofFamily: ids).dropping(["updated_at"]) == landed)
        }
    }

    // MARK: - Put back, then the redo

    @Test func afterPutBackTheRedoFindsNothingLeftToDo() throws {
        try withLibrary(seed: 69) { ops, db, stack in
            let copy = try importPoem(ops, db)
            #expect(try stack.undo(with: ops) == "Import")
            try ops.restoreContainer(copy.post.id)
            let back = try db.rows(ofFamily: [copy.post.id] + copy.versionIDs)
            #expect(try stack.redoReporting(with: ops) == .init(label: "Import", changed: false))
            #expect(try db.rows(ofFamily: [copy.post.id] + copy.versionIDs) == back)
            #expect(stack.topLabel != "Import")
        }
    }

    /// Put back on another device, whose build returns only what was placed:
    /// the blocks that had left the note are still where the undo put them.
    @Test(arguments: [false, true])
    func theRedoBringsWhatAnotherDevicesPutBackLeft(thenDeletedThere: Bool) throws {
        try withLibrary(seed: 70) { ops, db, stack in
            let copy = try importPoem(ops, db)
            let ids = [copy.post.id] + copy.versionIDs
            let landed = try db.rows(ofFamily: ids).dropping(["updated_at"])
            #expect(try stack.undo(with: ops) == "Import")
            let undoneOn = try #require(try db.deletedAt("container", copy.post.id))
            try ops.restoreContainer(copy.post.id)
            let later = "2026-07-20T08:00:00.000Z"
            try db.write { db in
                for block in formers(copy) {
                    try db.execute(sql: "UPDATE block SET deleted_at = ? WHERE id = ?", arguments: [undoneOn, block])
                }
                guard thenDeletedThere else { return }
                try db.execute(
                    sql: "UPDATE container SET deleted_at = ? WHERE id = ?", arguments: [later, copy.post.id])
            }
            let outcome = try stack.redoReporting(with: ops)
            guard thenDeletedThere else {
                #expect(outcome == .init(label: "Import", changed: true))
                #expect(try db.rows(ofFamily: ids).dropping(["updated_at"]) == landed)
                return
            }
            // Neither the note, which did not die on the undo, nor blocks for a
            // note that is not there.
            #expect(outcome == .init(label: "Import", changed: false))
            #expect(try db.deletedAt("container", copy.post.id) == later)
            for block in formers(copy) { #expect(try db.deletedAt("block", block) == undoneOn) }
        }
    }
}
