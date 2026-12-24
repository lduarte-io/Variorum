import Dependencies
import Foundation

// Undo and redo of a working copy's import: the undo is a delete of the note by
// hand (`tombstoneNoteFamily`), and the redo is that delete's own inverse.
//
// So the note and its saved Versions go to the Trash on one stamp, and the
// blocks that had already left the note stay live behind it, as they do behind
// any deleted note that had a history. The Trash lists the note as one row, and
// Put back on it returns the note with its tray and its Versions, as the redo
// does. A Version made a note of its own since is not the note's any more and
// stands. Tags the import minted stay as vocabulary, as after any import.
//
// `registerMintedContainerEntry`, which the text import uses, takes one
// container and would leave the Versions standing.
extension Operations {
    func registerWorkingCopyEntry(_ postID: String) {
        let undoneOn = LockIsolated<String?>(nil)
        undoStack?.register(
            label: Self.importUndoLabel,
            inverse: { ops in
                guard let stamp = try ops.redeleteNote(postID) else { return false }
                undoneOn.setValue(stamp)
                return true
            },
            redo: { ops in
                guard let stamp = undoneOn.value else { return false }
                return try ops.revertDeletedNote(postID, deletedOn: stamp)
            })
    }
}
