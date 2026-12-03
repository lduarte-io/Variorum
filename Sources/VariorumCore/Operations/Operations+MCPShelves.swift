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

    // MARK: - A book's shelf

    /// What `setReadingShelfForClient` did.
    public struct MCPBookShelf: Equatable, Sendable {
        public let bookID: String
        /// The shelf the reading sits on after the act (nil: unshelved).
        public let shelfID: String?
        /// False when it already sat there: nothing written, no entry.
        public let changed: Bool
    }

    /// Where a reading sits — its pointer, its "my order" key and its wing — as
    /// one act reads it and its entry restores it.
    struct MCPShelfPlace: Equatable, Sendable {
        var shelfID: String?
        var position: String?
        var wingID: String
    }

    /// **`set_book_shelf`'s act — her Move to Shelf ▸** on a book or a
    /// gathering. The guard first; a reading already unshelved as the
    /// Bookcase reads it (its pointer nil, or naming a shelf deleted since —
    /// `Queries.resolvedShelf`) asked for no shelf writes nothing; otherwise
    /// her body (`writeReadingShelf`: a shelf that is not live in the reading's
    /// own wing refuses `shelfNotFound`, the same pointer writes nothing, a new
    /// one arrives never-placed in its shelf's order). Finished, sealed and
    /// archived readings move, as at her door. ONE entry, compare-and-set on
    /// the pointer and the wing both ways: the undo puts back the earlier
    /// pointer with its exact "my order" key; the redo re-places only onto a
    /// shelf still live in the reading's wing.
    @discardableResult
    public func setReadingShelfForClient(
        _ readingID: String, shelf shelfID: String?, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPBookShelf {
        let landed: (before: MCPShelfPlace, changed: Bool) = try database.write { db in
            try guardian?(db)
            let reading = try liveReading(db, readingID)
            let before = MCPShelfPlace(shelfID: reading.shelfId, position: reading.shelfPosition, wingID: reading.wingId)
            if shelfID == nil, try Queries.resolvedShelf(db, of: reading) == nil { return (before, false) }
            return (before, try writeReadingShelf(db, readingID, shelf: shelfID))
        }
        let result = MCPBookShelf(bookID: readingID, shelfID: shelfID, changed: landed.changed)
        guard landed.changed else { return result }
        let before = landed.before
        let after = MCPShelfPlace(shelfID: shelfID, position: nil, wingID: before.wingID)
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayReadingShelf(readingID, from: after, to: before, ontoLiveShelfOnly: false) },
            redo: { try $0.replayReadingShelf(readingID, from: before, to: after, ontoLiveShelfOnly: true) })
        return result
    }

    /// Both halves of the shelf entry: `to` is written only while the reading
    /// is live, still in the act's wing and still pointing where `from` left
    /// it — quiet otherwise (her move since is hers; a book moved to another
    /// wing since lands unshelved there and is no longer this entry's). The
    /// undo puts the earlier pointer back exactly, even one naming a shelf
    /// deleted since (it reads unshelved, as it did before the act); the redo
    /// (`ontoLiveShelfOnly`) is quiet when the act's shelf is no longer live in
    /// the wing — it could not land as the act did. The pointer and its "my
    /// order" key are written exactly; no touch, no `updated_at` — her body's
    /// posture.
    @discardableResult
    func replayReadingShelf(
        _ readingID: String, from: MCPShelfPlace, to place: MCPShelfPlace, ontoLiveShelfOnly: Bool
    ) throws -> Bool {
        try database.write { db in
            guard let reading = try Reading.fetchOne(db, key: readingID), reading.deletedAt == nil,
                  reading.wingId == from.wingID, reading.shelfId == from.shelfID
            else { return false }
            if ontoLiveShelfOnly, let shelfID = place.shelfID {
                let live = try Bool.fetchOne(
                    db, sql: "SELECT EXISTS (SELECT 1 FROM shelf WHERE id = ? AND wing_id = ? AND deleted_at IS NULL)",
                    arguments: [shelfID, reading.wingId]) ?? false
                guard live else { return false }
            }
            try db.execute(
                sql: "UPDATE reading SET shelf_id = ?, shelf_position = ? WHERE id = ?",
                arguments: [place.shelfID, place.position, readingID])
            return true
        }
    }
}
