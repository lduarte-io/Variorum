import Dependencies
import Foundation
import GRDB

// THE TRASH'S PUT BACK on the wire (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-10 and its rulings A-1168-14…20): her own restore bodies, run inside
// the act's transaction BEFORE the caller's guard, so the guard decides the
// RESTORED rows by the one rule and a refusal rolls the whole act back. Who may
// act is the server's per-call rule (`MCPWriteTools+Restore`).
extension Operations {
    /// The restores' own refusals, each worded by the wire.
    public enum MCPRestoreRefusal: Error, Equatable, Sendable {
        /// Nothing here this client may put back: the id is not one of the
        /// Trash's own rows, or anything failed before the client was decided
        /// (A-1168-15 — fail closed). Said as the one not-shared shape.
        case notRestorable
        /// The id names a LIVE thing — thrown only after the guard allowed it,
        /// so only a client that reaches it hears so (A-1168-16).
        case notInTrash
    }

    /// **The restores' fail-closed road** (A-1168-15): the client's standing
    /// first (its words never depend on the id), then the Trash-row check and
    /// her restore body — where ANY failure, her op's refusals and a store
    /// failure alike, becomes `notRestorable`, since nothing has decided yet
    /// whether this client may hear about the row — then the guard, deciding
    /// the restored rows. Runs inside the caller's transaction; a throw
    /// anywhere rolls it back whole.
    func restoreFromTrash<T>(
        _ db: Database, standing: WriteGuard?, isTrashRow: (Database) throws -> Bool,
        restore: (Database) throws -> T, guardedBy guardian: WriteGuard?
    ) throws -> T {
        try standing?(db)
        let restored: T
        do {
            guard try isTrashRow(db) else { throw MCPRestoreRefusal.notRestorable }
            restored = try restore(db)
        } catch {
            throw MCPRestoreRefusal.notRestorable
        }
        try guardian?(db)
        return restored
    }

    /// What `restoreNoteForClient` put back.
    public struct MCPNoteRestore: Equatable, Sendable {
        public let noteID: String
        /// The live books the note is a member of once back, by name then id
        /// (the server names only the ones its client can read).
        public let bookIDs: [String]
    }

    /// **`restore_note`'s act — her Put back of a note** (`restoreContainer`
    /// whole: `restoreNoteFamily`, then the ownership revival pass). A LIVE
    /// note is decided first (`put_back`'s posture), then refuses
    /// `notInTrash`; a dead one takes `restoreFromTrash` over the Trash's own
    /// note predicate (`Queries.isTrashRow`). ONE entry under `undoLabel`: the
    /// inverse sends the note back on its ORIGINAL stamp (`retrashNote`), the
    /// redo is `delete_note`'s inverse keyed on the stamp the inverse wrote.
    @discardableResult
    public func restoreNoteForClient(
        _ postID: String, undoLabel: String, standing: WriteGuard? = nil, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPNoteRestore {
        let now = date.now
        let landed: (stamp: Date, books: [String]) = try database.write { db in
            if let note = try Container.fetchOne(db, key: postID), note.kind == .post, note.deletedAt == nil {
                try guardian?(db)
                throw MCPRestoreRefusal.notInTrash
            }
            let stamp: Date = try restoreFromTrash(
                db, standing: standing,
                isTrashRow: { try Queries.isTrashRow($0, note: postID, now: now) },
                restore: { db in
                    guard let stamp = try Container.fetchOne(db, key: postID)?.deletedAt else {
                        throw MCPRestoreRefusal.notRestorable
                    }
                    try restoreNoteFamily(db, id: postID)
                    try enforceOwnershipAfterRevival(db, postIDs: [postID], now: date.now)
                    return stamp
                },
                guardedBy: guardian)
            let books = try String.fetchAll(
                db,
                sql: """
                    SELECT r.id FROM reading_post rp
                    JOIN reading r ON r.id = rp.reading_id AND r.deleted_at IS NULL AND r.kind = 'book'
                    WHERE rp.post_id = ? AND rp.deleted_at IS NULL AND rp.status = 'member'
                    ORDER BY r.name, r.id
                    """,
                arguments: [postID])
            return (stamp, books)
        }
        let original = landed.stamp
        let deletedOn = LockIsolated(DateFormatter.variorumISO8601.string(from: original))
        undoStack?.register(
            label: undoLabel,
            inverse: { ops in
                guard let stamp = try ops.retrashNote(postID, onOriginal: original) else { return false }
                deletedOn.setValue(stamp)
                return true
            },
            redo: { try $0.revertDeletedNote(postID, deletedOn: deletedOn.value) })
        return MCPNoteRestore(noteID: postID, bookIDs: landed.books)
    }

    /// A note restore's inverse — `redeleteNote`'s body on the note's ORIGINAL
    /// stamp, so the cascade re-stamps the live family with it and the Trash
    /// shows the note where it stood, its 30 days unmoved (A-1168-14). An
    /// original stamp that has left the window by now would end the note's
    /// recovery, so then the inverse writes its own clock instead. Quiet when
    /// the note is gone. Returns the stamp it wrote.
    func retrashNote(_ postID: String, onOriginal original: Date) throws -> String? {
        try database.write { db in
            guard let note = try Container.fetchOne(db, key: postID), note.deletedAt == nil else { return nil }
            let now = date.now
            let stamp = original >= TrashWindow.cutoff(now: now) ? original : now
            try tombstoneNoteFamily(db, id: postID, now: now, deletedAt: stamp)
            return DateFormatter.variorumISO8601.string(from: stamp)
        }
    }
}

extension Queries {
    /// **The book a chapter belongs to, deleted or not** (`mcpBookOf(section:)`
    /// reads live chapters only): a deleted chapter's restore decides its book
    /// first (`notes/plans/vx-1168-execution-plan.md`, A-1168-17). Nil for an
    /// id naming no chapter.
    public static func mcpBookOf(anySection sectionID: String, _ db: Database) throws -> String? {
        try String.fetchOne(
            db, sql: "SELECT reading_id FROM reading_section WHERE id = ?", arguments: [sectionID])
    }
}
