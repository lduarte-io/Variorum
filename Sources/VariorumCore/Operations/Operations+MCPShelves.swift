import Dependencies
import Foundation
import GRDB

// THE MCP DOOR's BOOKCASE FURNITURE (`notes/plans/vx-1168-execution-plan.md`).
// Her doors here are undo-less identity-level setters: a wing's name
// (`renameWing`), where a book or gathering sits (`setReadingShelf`) and the
// shelves themselves (`createShelf`, `renameShelf`, `setShelfGlyph`,
// `moveShelf`, `deleteShelf`). Each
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

    // MARK: - The shelf family

    /// What `createShelfForClient` made.
    public struct MCPShelfCreate: Equatable, Sendable {
        public let shelfID: String
        public let wingID: String
        /// The name as stored (her body trims and strips it).
        public let name: String
        /// The glyph as stored (nil: none).
        public let glyph: String?
    }

    /// **`create_shelf`'s act — her New Shelf, then her glyph rule**, in ONE
    /// transaction: the guard first; the glyph checked by her rule BEFORE the
    /// mint (`invalidShelfGlyph` — nothing is minted); her body
    /// (`writeShelfCreate`: a blank name `invalidShelfName`, a dead wing
    /// `wingNotFound`, the strip's end); then her glyph body. ONE entry: the
    /// undo tombstones the shelf while it is live and exactly as minted (name,
    /// glyph, position, wing); the redo revives it while it is still dead on
    /// the undo's own stamp (`reviveShelf`).
    @discardableResult
    public func createShelfForClient(
        name: String, glyph: String?, inWing wingID: String, undoLabel: String,
        guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPShelfCreate {
        let minted: Shelf = try database.write { db in
            try guardian?(db)
            let asked = StoredText.stripped(glyph)
            guard ShelfGlyph.normalize(asked).valid else {
                throw OperationError.invalidShelfGlyph(value: asked ?? "")
            }
            let shelf = try writeShelfCreate(db, name: name, wingID: wingID)
            try writeShelfGlyph(db, shelf.id, glyph: asked)
            return try liveShelf(db, shelf.id)
        }
        let shelfID = minted.id
        let undoneOn = LockIsolated<String?>(nil)
        undoStack?.register(
            label: undoLabel,
            inverse: { ops in
                guard let stamp = try ops.revertMintedShelf(minted) else { return false }
                undoneOn.setValue(stamp)
                return true
            },
            redo: { try $0.reviveShelf(shelfID, deletedOn: undoneOn.value) })
        return MCPShelfCreate(shelfID: shelfID, wingID: wingID, name: minted.name, glyph: minted.glyph)
    }

    /// The create's undo: her delete body, only while the shelf is live and
    /// reads exactly as minted — a rename, glyph or move of hers since keeps
    /// it (quiet). Returns the stamp it tombstoned on.
    func revertMintedShelf(_ minted: Shelf) throws -> String? {
        try database.write { db in
            guard let shelf = try Shelf.fetchOne(db, key: minted.id), shelf.deletedAt == nil,
                  shelf.wingId == minted.wingId, shelf.name == minted.name, shelf.glyph == minted.glyph,
                  shelf.position == minted.position
            else { return nil }
            return try writeShelfDelete(db, minted.id).deletedAt.map { DateFormatter.variorumISO8601.string(from: $0) }
        }
    }

    /// A shelf tombstone undone: the row revived only while it is still dead
    /// on `stamp` exactly (a later delete is someone else's), its wing is live
    /// (a wing's delete tombstones its shelves), and — for a seeded shelf —
    /// no other live shelf of its role stands in the wing (the Welcome
    /// keeper's one per wing; a fresh Welcome minted since is kept). Quiet
    /// otherwise. Her body's posture: no touch, `updated_at` stamped.
    @discardableResult
    func reviveShelf(_ shelfID: String, deletedOn stamp: String?) throws -> Bool {
        try database.write { db in
            guard let stamp, var shelf = try Shelf.fetchOne(db, key: shelfID),
                  shelf.deletedAt.map({ DateFormatter.variorumISO8601.string(from: $0) }) == stamp
            else { return false }
            let wingIsLive = try shelf.wingId.isEmpty || Queries.liveWing(db, id: shelf.wingId) != nil
            guard wingIsLive else { return false }
            if let role = shelf.role {
                let twin = try Bool.fetchOne(
                    db,
                    sql: """
                        SELECT EXISTS (SELECT 1 FROM shelf
                                       WHERE wing_id = ? AND role = ? AND deleted_at IS NULL AND id != ?)
                        """,
                    arguments: [shelf.wingId, role, shelfID]) ?? false
                guard !twin else { return false }
            }
            shelf.deletedAt = nil
            shelf.updatedAt = date.now
            try shelf.update(db)
            return true
        }
    }

    /// What `renameShelfForClient` did.
    public struct MCPShelfRename: Equatable, Sendable {
        public let shelfID: String
        /// The name before the act, and as stored after it.
        public let before: String
        public let name: String
        /// False when it already had that name: nothing written, no entry.
        public let changed: Bool
    }

    /// **`rename_shelf`'s act — her Rename… on a shelf** (Welcome renames like
    /// any shelf). The guard first, then her body (`writeShelfRename`: a dead
    /// shelf `shelfNotFound`, a blank name `invalidShelfName`, the same name
    /// writes nothing). ONE entry, compare-and-set on the name both ways.
    @discardableResult
    public func renameShelfForClient(
        _ shelfID: String, to name: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPShelfRename {
        let landed: (before: String, after: String, changed: Bool) = try database.write { db in
            try guardian?(db)
            let before = try liveShelf(db, shelfID).name
            let changed = try writeShelfRename(db, shelfID, to: name)
            return (before, try liveShelf(db, shelfID).name, changed)
        }
        let result = MCPShelfRename(shelfID: shelfID, before: landed.before, name: landed.after, changed: landed.changed)
        guard landed.changed else { return result }
        let before = landed.before, after = landed.after
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayShelfRename(shelfID, from: after, to: before) },
            redo: { try $0.replayShelfRename(shelfID, from: before, to: after) })
        return result
    }

    /// Both halves of the rename entry: `to` through her body only while the
    /// shelf is live and still named `from` — quiet otherwise.
    @discardableResult
    func replayShelfRename(_ shelfID: String, from: String, to name: String) throws -> Bool {
        try database.write { db in
            guard let shelf = try Shelf.fetchOne(db, key: shelfID), shelf.deletedAt == nil, shelf.name == from
            else { return false }
            return try writeShelfRename(db, shelfID, to: name)
        }
    }

    /// What `setShelfGlyphForClient` did.
    public struct MCPShelfGlyph: Equatable, Sendable {
        public let shelfID: String
        /// The shelf's name, as the act read it.
        public let name: String
        /// The glyph as stored after the act (nil: none).
        public let glyph: String?
        /// False when it already was that: nothing written, no entry.
        public let changed: Bool
    }

    /// **`set_shelf_glyph`'s act — her Set Glyph…** The guard first, then her
    /// body (`writeShelfGlyph`: her `ShelfGlyph` rule — one grapheme, no emoji
    /// — refusing `invalidShelfGlyph`; nil or blank clears; the same glyph
    /// writes nothing). ONE entry, compare-and-set on the glyph both ways.
    @discardableResult
    public func setShelfGlyphForClient(
        _ shelfID: String, glyph: String?, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPShelfGlyph {
        let landed: (name: String, before: String?, after: String?, changed: Bool) = try database.write { db in
            try guardian?(db)
            let shelf = try liveShelf(db, shelfID)
            let changed = try writeShelfGlyph(db, shelfID, glyph: StoredText.stripped(glyph))
            return (shelf.name, shelf.glyph, try liveShelf(db, shelfID).glyph, changed)
        }
        let result = MCPShelfGlyph(shelfID: shelfID, name: landed.name, glyph: landed.after, changed: landed.changed)
        guard landed.changed else { return result }
        let before = landed.before, after = landed.after
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayShelfGlyph(shelfID, from: after, to: before) },
            redo: { try $0.replayShelfGlyph(shelfID, from: before, to: after) })
        return result
    }

    /// Both halves of the glyph entry: `to` through her body only while the
    /// shelf is live and its glyph still reads `from` — quiet otherwise.
    @discardableResult
    func replayShelfGlyph(_ shelfID: String, from: String?, to glyph: String?) throws -> Bool {
        try database.write { db in
            guard let shelf = try Shelf.fetchOne(db, key: shelfID), shelf.deletedAt == nil, shelf.glyph == from
            else { return false }
            return try writeShelfGlyph(db, shelfID, glyph: glyph)
        }
    }

    /// What `moveShelfForClient` did.
    public struct MCPShelfMove: Equatable, Sendable {
        public let shelfID: String
        public let wingID: String
        /// The shelf's name, as the act read it.
        public let name: String
        /// False when it already stood there: nothing written, no entry.
        public let changed: Bool
    }

    /// **`move_shelf`'s act — her drag of a shelf's name, Move to Start, Move
    /// to End.** The guard first; a move that leaves the strip's order as it
    /// is writes nothing (`shelfMoveKeepsTheStrip`); else her body
    /// (`writeShelfMove`: an anchor that is not a live shelf of the SAME wing
    /// refuses `shelfNotFound` with the anchor's id). ONE entry, compare-and-
    /// set on the shelf's position both ways: the undo restores its exact
    /// earlier key.
    @discardableResult
    public func moveShelfForClient(
        _ shelfID: String, to insert: InsertPosition, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPShelfMove {
        let landed: (shelf: Shelf, after: String?) = try database.write { db in
            try guardian?(db)
            let shelf = try liveShelf(db, shelfID)
            let strip = try Queries.shelves(db, wingID: shelf.wingId).map(\.id)
            if Self.shelfMoveKeepsTheStrip(strip, moving: shelfID, to: insert) { return (shelf, nil) }
            guard try writeShelfMove(db, shelfID, to: insert) else { return (shelf, nil) }
            return (shelf, try liveShelf(db, shelfID).position)
        }
        let shelf = landed.shelf
        let result = MCPShelfMove(shelfID: shelfID, wingID: shelf.wingId, name: shelf.name, changed: landed.after != nil)
        guard let after = landed.after else { return result }
        let before = shelf.position
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayShelfPosition(shelfID, from: after, to: before) },
            redo: { try $0.replayShelfPosition(shelfID, from: before, to: after) })
        return result
    }

    /// Whether moving `shelfID` to `insert` leaves the strip `strip` (its
    /// wing's live shelves in order) as it is. An anchor not in the strip is
    /// never a no-op — her body refuses it.
    static func shelfMoveKeepsTheStrip(_ strip: [String], moving shelfID: String, to insert: InsertPosition) -> Bool {
        guard let index = strip.firstIndex(of: shelfID) else { return false }
        let others = strip.filter { $0 != shelfID }
        let target: Int? = switch insert {
        case .start: 0
        case .end: others.count
        case .after(let anchor): others.firstIndex(of: anchor).map { $0 + 1 }
        case .before(let anchor): others.firstIndex(of: anchor)
        }
        return target == index
    }

    /// Both halves of the move entry: the exact key `to` only while the shelf
    /// is live and still stands at `from` — quiet otherwise (her move since is
    /// hers). Her body's posture: no touch, `updated_at` stamped.
    @discardableResult
    func replayShelfPosition(_ shelfID: String, from: String, to position: String) throws -> Bool {
        try database.write { db in
            guard var shelf = try Shelf.fetchOne(db, key: shelfID), shelf.deletedAt == nil, shelf.position == from
            else { return false }
            shelf.position = position
            shelf.updatedAt = date.now
            try shelf.update(db)
            return true
        }
    }

    /// What `deleteShelfForClient` did.
    public struct MCPShelfDelete: Equatable, Sendable {
        public let shelfID: String
        public let wingID: String
        /// The shelf's name, as the act read it.
        public let name: String
        /// How many live, unarchived books and gatherings sat on it — every
        /// one, hidden ones included: her receipt's count, never the wire's.
        public let books: Int
    }

    /// **`delete_shelf`'s act — her Delete Shelf…** The guard first, then her
    /// body (`writeShelfDelete`: the shelf alone is tombstoned; its books keep
    /// their pointers, which dangle and read as unshelved). ONE entry: the
    /// undo revives the shelf while it is still dead on the act's exact stamp
    /// (`reviveShelf`) — its books' pointers were never rewritten, so those
    /// still pointing at it sit on it again; the redo deletes it again while
    /// it is live, on a fresh stamp.
    @discardableResult
    public func deleteShelfForClient(
        _ shelfID: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPShelfDelete {
        let landed: (shelf: Shelf, books: Int) = try database.write { db in
            try guardian?(db)
            let live = try liveShelf(db, shelfID)
            let books = try Int.fetchOne(
                db,
                sql: """
                    SELECT COUNT(*) FROM reading
                    WHERE shelf_id = ? AND wing_id = ? AND deleted_at IS NULL AND archived_at IS NULL
                    """,
                arguments: [shelfID, live.wingId]) ?? 0
            return (try writeShelfDelete(db, shelfID), books)
        }
        let deletedOn = LockIsolated(landed.shelf.deletedAt.map { DateFormatter.variorumISO8601.string(from: $0) })
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.reviveShelf(shelfID, deletedOn: deletedOn.value) },
            redo: { ops in
                guard let stamp = try ops.redeleteShelf(shelfID) else { return false }
                deletedOn.setValue(stamp)
                return true
            })
        return MCPShelfDelete(
            shelfID: shelfID, wingID: landed.shelf.wingId, name: landed.shelf.name, books: landed.books)
    }

    /// The delete's redo: her body again while the shelf is live — quiet
    /// when it is gone. Returns the stamp it wrote.
    func redeleteShelf(_ shelfID: String) throws -> String? {
        try database.write { db in
            guard let shelf = try Shelf.fetchOne(db, key: shelfID), shelf.deletedAt == nil else { return nil }
            return try writeShelfDelete(db, shelfID).deletedAt.map { DateFormatter.variorumISO8601.string(from: $0) }
        }
    }
}
