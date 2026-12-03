import Dependencies
import Foundation
import GRDB

// THE MCP DOOR's BOOKCASE FURNITURE (`notes/plans/vx-1168-execution-plan.md`).
// Her doors here are undo-less identity-level setters: a wing's name
// (`renameWing`) and where a book or gathering sits (`setReadingShelf`). Each
// wire act runs HER body inside one transaction behind the caller's
// `WriteGuard`, run first; a value already as asked writes nothing and
// registers nothing; otherwise the act registers ONE client-named entry whose
// halves are COMPARE-AND-SET — a half writes only while the row still reads
// the value its partner left, and is quiet otherwise (the entry retires: a
// change of hers since is hers). These ops decide nothing about clients
// (`MCPWriteTools+Shelves`).
extension Operations {
    // MARK: - A wing's name

    /// What `renameWingForClient` did.
    public struct MCPWingRename: Equatable, Sendable {
        public let wingID: String
        /// The wing's name as stored after the act (her body trims it).
        public let name: String
        /// False when the wing already had that name: nothing written, no entry.
        public let changed: Bool
    }

    /// **`rename_wing`'s act — her wing rename.** The guard first, then her
    /// body (`writeWingRename`: Home — no row — and a dead wing refuse
    /// `wingNotFound`, a blank name `invalidWingName`, the same name writes
    /// nothing). Duplicate names are legal at her op, so none is checked. ONE
    /// entry, compare-and-set on the name both ways.
    @discardableResult
    public func renameWingForClient(
        _ wingID: String, to name: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPWingRename {
        let landed: (before: String, after: String, changed: Bool) = try database.write { db in
            try guardian?(db)
            let before = try liveWingRow(db, wingID).name
            let changed = try writeWingRename(db, wingID, to: name)
            return (before, try liveWingRow(db, wingID).name, changed)
        }
        let result = MCPWingRename(wingID: wingID, name: landed.after, changed: landed.changed)
        guard landed.changed else { return result }
        let before = landed.before, after = landed.after
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayWingRename(wingID, from: after, to: before) },
            redo: { try $0.replayWingRename(wingID, from: before, to: after) })
        return result
    }

    /// Both halves of the rename entry: `to` is written through her body only
    /// while the wing is live and still named `from` — quiet otherwise (her
    /// rename since is hers; a wing deleted since has nothing to rename).
    @discardableResult
    func replayWingRename(_ wingID: String, from: String, to name: String) throws -> Bool {
        try database.write { db in
            guard !wingID.isEmpty, let wing = try Queries.liveWing(db, id: wingID), wing.name == from
            else { return false }
            return try writeWingRename(db, wingID, to: name)
        }
    }
}
