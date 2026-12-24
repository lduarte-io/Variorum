import Dependencies
import Foundation
import GRDB

// Undo and redo of a working copy's import, in `revertImportedBook`'s shape:
// the inverse tombstones what the import minted on ONE stamp and hands that
// stamp to the redo, which revives the rows that died on it.
//
// Deleting a note takes its placed blocks and its saved Versions with it. It
// does not take the blocks that have left it, which have no live placement for
// the cascade to follow, so this pair reaches those by name. Tags the import
// minted stay as vocabulary, as after any import.
extension Operations {
    /// Every row an import minted hangs on one of these.
    struct WorkingCopyMint: Sendable {
        let postID: String
        let versionIDs: [String]
        /// The note's blocks, the ones that have left it, and the Versions'.
        let blockIDs: [String]
    }

    func registerWorkingCopyEntry(_ mint: WorkingCopyMint) {
        let undoneOn = LockIsolated<String?>(nil)
        undoStack?.register(
            label: Self.importUndoLabel,
            inverse: { ops in
                guard let stamp = try ops.revertWorkingCopy(mint) else { return false }
                undoneOn.setValue(stamp)
                return true
            },
            redo: { try $0.reapplyWorkingCopy(mint, undoneOn: undoneOn.value) })
    }

    /// Returns the stamp it wrote. Nil when the note is already gone: the act's
    /// result is no longer there to take back, and the entry retires.
    func revertWorkingCopy(_ mint: WorkingCopyMint) throws -> String? {
        try database.write { db in
            guard let post = try Container.fetchOne(db, key: mint.postID), post.deletedAt == nil else { return nil }
            let now = date.now
            try tombstoneNoteFamily(db, id: post.id, now: now)
            // One promoted since is a note of its own and did not ride.
            for versionID in mint.versionIDs {
                guard let version = try Container.fetchOne(db, key: versionID), version.deletedAt == nil
                else { continue }
                try tombstoneNoteFamily(db, id: versionID, now: now)
            }
            let homes = Set([mint.postID] + mint.versionIDs)
            for blockID in mint.blockIDs {
                // A block still live has left the note. One she has since
                // placed in another note is that note's, and stays.
                guard var block = try Block.fetchOne(db, key: blockID), block.deletedAt == nil,
                      let home = block.lastContainerId, homes.contains(home),
                      try livePlacement(db, blockID: blockID) == nil
                else { continue }
                block.deletedAt = now
                block.updatedAt = now
                try block.update(db)
            }
            return DateFormatter.variorumISO8601.string(from: now)
        }
    }

    /// Revives what died on `undoneOn` and nothing else. What has come back
    /// meanwhile (Put back from the Trash) is live and passed over, and a block
    /// that has left its note comes back only where that note is live to hold
    /// it. Returns whether it revived anything.
    func reapplyWorkingCopy(_ mint: WorkingCopyMint, undoneOn stamp: String?) throws -> Bool {
        guard let stamp else { return false }
        func diedOnTheUndo(_ deletedAt: Date?) -> Bool {
            deletedAt.map { DateFormatter.variorumISO8601.string(from: $0) } == stamp
        }
        return try database.write { db in
            let now = date.now
            var revivedNotes: [String] = []
            for id in [mint.postID] + mint.versionIDs {
                guard diedOnTheUndo(try Container.fetchOne(db, key: id)?.deletedAt) else { continue }
                try restoreNoteFamily(db, id: id)
                revivedNotes.append(id)
            }
            var revivedBlock = false
            for blockID in mint.blockIDs {
                guard var block = try Block.fetchOne(db, key: blockID), diedOnTheUndo(block.deletedAt),
                      let home = block.lastContainerId,
                      try Container.fetchOne(db, key: home)?.deletedAt == nil
                else { continue }
                block.deletedAt = nil
                block.updatedAt = now
                try block.update(db)
                try flipBlockCascadeTombstones(db, blockID: blockID, stamp: stamp, now: now)
                try voidPurgeIntents(db, table: "block", rowID: blockID)
                revivedBlock = true
            }
            try enforceOwnershipAfterRevival(db, postIDs: revivedNotes, now: now)
            return revivedBlock || !revivedNotes.isEmpty
        }
    }
}
