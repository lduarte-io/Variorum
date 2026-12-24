import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The Trash after the import of a working copy is undone. The undo is a delete
/// of the note by hand, so the Trash shows and returns what it would for any
/// note that had a history: one row, and behind it the blocks that had already
/// left the note, live and still the note's.
@Suite("A working copy: the Trash after its import is undone")
struct WorkingCopyTrashTests {
    private typealias File = VariorumFile

    private func trash(_ db: AppDatabase, _ copy: Operations.WorkingCopyImport) throws -> [Queries.TrashItem] {
        try db.read { try Queries.trash($0, now: copy.post.createdAt.addingTimeInterval(3600)) }
    }

    /// What a writer can still reach of the note's past: its tray, its Versions
    /// pane, and where each block it reads came from.
    private func past(_ db: AppDatabase, _ copy: Operations.WorkingCopyImport) throws -> [String: [String]] {
        try db.read { db in
            var past = [
                "set aside": try Queries.archivedBlocks(db, postID: copy.post.id).map(\.blockID),
                "left behind": try Queries.preservedOriginals(db, postID: copy.post.id).map(\.blockID),
                "versions": try Queries.noteVersions(db, of: copy.post.id).map(\.postID),
            ]
            for block in copy.blockIDs {
                past[block] = try Queries.unplacedOrigins(db, ofBlock: block).map(\.blockID).sorted()
            }
            return past
        }
    }

    @Test func anUndoneImportIsListedAsTheSameNoteDeletedByHandIs() throws {
        try withLibrary(seed: 60) { ops, db, stack in
            let data = try db.workingCopy(try WorkedPoem(ops).post)
            let byHand = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let undone = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let before = Set(try trash(db, undone).map(\.id))
            func took(_ copy: Operations.WorkingCopyImport) throws -> [String] {
                let ids = Set(
                    [copy.post.id] + copy.versionIDs + copy.blockIDs + copy.archivedBlockIDs + copy.leftBehindBlockIDs)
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

    @Test func anUndoLeavesWhatDeletingTheNoteByHandLeaves() throws {
        try withLibrary(seed: 61) { ops, db, stack in
            let data = try db.workingCopy(try WorkedPoem(ops).post)
            let byHand = try ops.importWorkingCopy(try File.workingCopy(from: data))
            let undone = try ops.importWorkingCopy(try File.workingCopy(from: data))
            #expect(try stack.undo(with: ops) == "Import")
            try ops.deleteContainer(byHand.post.id)
            /// How many rows of each kind are still live, all of them hanging
            /// on the blocks that had left the note.
            func standing(_ copy: Operations.WorkingCopyImport) throws -> [String: Int] {
                let rows = try db.rows(ofFamily: [copy.post.id] + copy.versionIDs)
                let left = rows.live(hangingOnlyOn: Set(copy.archivedBlockIDs + copy.leftBehindBlockIDs))
                for (table, found) in rows where table != "commit_point" {
                    let live = found.filter { $0.value["deleted_at"] == DatabaseValue.null }
                    #expect(Set(live.keys) == Set((left[table] ?? [:]).keys), "\(table)")
                }
                return left.mapValues(\.count)
            }
            #expect(try standing(undone) == standing(byHand))
            #expect(try standing(undone)["block"] == 8)
        }
    }

    @Test func putBackOnTheNotesRowReturnsTheNoteWithItsTrayAndItsVersions() throws {
        try withLibrary(seed: 62) { ops, db, stack in
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: try db.workingCopy(try WorkedPoem(ops).post)))
            let ids = [copy.post.id] + copy.versionIDs
            let landed = try db.rows(ofFamily: ids), before = Set(try trash(db, copy).map(\.id))
            let had = try past(db, copy)
            #expect(Set(had["set aside"] ?? []) == Set(copy.archivedBlockIDs) && copy.archivedBlockIDs.count == 3)
            #expect(Set(had["left behind"] ?? []) == Set(copy.leftBehindBlockIDs) && copy.leftBehindBlockIDs.count == 5)
            #expect(had["versions"]?.count == 2)
            // The joined line reaches the two blocks it was made from.
            let line = try #require(copy.blockIDs.last)
            #expect(had[line]?.count == 2)

            #expect(try stack.undo(with: ops) == "Import")
            try ops.restoreContainer(copy.post.id)
            #expect(try db.rows(ofFamily: ids).dropping(["updated_at"]) == landed.dropping(["updated_at"]))
            #expect(try past(db, copy) == had)
            #expect(Set(try trash(db, copy).map(\.id)) == before)
            #expect(try ops.unarchiveBlock(copy.archivedBlockIDs[1]) == .itsOldPlace(home: .post))
        }
    }
}
