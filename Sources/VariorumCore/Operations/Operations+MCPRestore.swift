import Dependencies
import Foundation
import GRDB

// THE TRASH'S PUT BACK on the wire (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-10): her own restore bodies, run inside
// the act's transaction BEFORE the caller's guard, so the guard decides the
// RESTORED rows by the one rule and a refusal rolls the whole act back. Who may
// act is the server's per-call rule (`MCPWriteTools+Restore`).
extension Operations {
    /// The restores' own refusals, each worded by the wire.
    public enum MCPRestoreRefusal: Error, Equatable, Sendable {
        /// Nothing here this client may put back: the id is not one of the
        /// Trash's own rows, or anything failed before the client was decided
        /// (failing closed). Said as the one not-shared shape.
        case notRestorable
        /// The id names a LIVE thing — thrown only after the guard allowed it,
        /// so only a client that reaches it hears so.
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

    /// What `restoreBookForClient` put back.
    public struct MCPBookRestore: Equatable, Sendable {
        public let bookID: String
        public let isGathering: Bool
        /// The book's live member notes once back, in its membership order
        /// (the server lists only the ones its client can read). A gathering
        /// holds none.
        public let memberIDs: [String]
        /// How many notes came back from the Trash with the book — deleted
        /// together with it — every one, whoever can read it (her receipt's
        /// count).
        public let notesBack: Int
    }

    /// **`restore_book`'s act — her Put back of a book or a gathering**
    /// (`restoreReadingRows` whole: chapters and memberships on the exact
    /// stamp, a book deleted with its notes returning whole, the revival pass,
    /// the resume catch-up — heard as the wire client when the caller is). A
    /// LIVE reading is decided first, then refuses `notInTrash`; a dead one
    /// takes `restoreFromTrash` over the Trash's own book predicate, the wire's
    /// Journal fence inside it, so the daily Journal fails closed with
    /// everything else that is not the client's to put back. `guardian` runs
    /// on the restored rows and decides by the row's own kind (the caller
    /// routes it). ONE entry under `undoLabel`: the inverse sends the book and
    /// the notes it brought back to the Trash on the ORIGINAL stamp
    /// (`retrashBook`), the redo is `delete_book`'s inverse keyed on the stamp
    /// the inverse wrote.
    @discardableResult
    public func restoreBookForClient(
        _ readingID: String, undoLabel: String, standing: WriteGuard? = nil, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPBookRestore {
        let now = date.now
        let landed: (stamp: Date, notesBack: [String], restored: MCPBookRestore) = try database.write { db in
            if let reading = try Reading.fetchOne(db, key: readingID), reading.deletedAt == nil {
                try guardian?(db)
                throw MCPRestoreRefusal.notInTrash
            }
            let (stamp, notesBack): (Date, [String]) = try restoreFromTrash(
                db, standing: standing,
                isTrashRow: { try Queries.isTrashRow($0, book: readingID, now: now) },
                restore: { db in
                    try Self.refuseRestoringTheDailyJournalOnTheWire(db, readingID: readingID)
                    guard let stamp = try Reading.fetchOne(db, key: readingID)?.deletedAt else {
                        throw MCPRestoreRefusal.notRestorable
                    }
                    let notesBack = try Self.notesDeletedWithBook(db, readingID, stamp: stamp)
                    try restoreReadingRows(db, id: readingID)
                    return (stamp, notesBack)
                },
                guardedBy: guardian)
            let isGathering = try Reading.fetchOne(db, key: readingID)?.kind == .gathering
            let members = try String.fetchAll(
                db,
                sql: """
                    SELECT rp.post_id FROM reading_post rp
                    JOIN container c ON c.id = rp.post_id AND c.deleted_at IS NULL AND c.kind = 'post'
                    WHERE rp.reading_id = ? AND rp.deleted_at IS NULL AND rp.status = 'member'
                    ORDER BY rp.position, rp.id
                    """,
                arguments: [readingID])
            return (stamp, notesBack, MCPBookRestore(
                bookID: readingID, isGathering: isGathering, memberIDs: members, notesBack: notesBack.count))
        }
        let original = landed.stamp
        let notesBack = landed.notesBack
        let deletedOn = LockIsolated(DateFormatter.variorumISO8601.string(from: original))
        undoStack?.register(
            label: undoLabel,
            inverse: { ops in
                guard let stamp = try ops.retrashBook(readingID, notes: notesBack, onOriginal: original) else {
                    return false
                }
                deletedOn.setValue(stamp)
                return true
            },
            redo: { try $0.revertDeletedBook(readingID, deletedOn: deletedOn.value) })
        return landed.restored
    }

    /// The notes deleted TOGETHER with a book (`deleteReadingWithNotes`: each
    /// note and its membership here on the book's own stamp) — the set her
    /// `restoreReadingRows` brings back first, read by the same join before it
    /// runs.
    static func notesDeletedWithBook(_ db: Database, _ readingID: String, stamp: Date) throws -> [String] {
        let spelled = DateFormatter.variorumISO8601.string(from: stamp)
        return try String.fetchAll(
            db,
            sql: """
                SELECT DISTINCT rp.post_id FROM reading_post rp
                JOIN container c ON c.id = rp.post_id AND c.deleted_at = ?
                WHERE rp.reading_id = ? AND rp.deleted_at = ? AND rp.status = 'member'
                ORDER BY rp.post_id
                """,
            arguments: [spelled, readingID, spelled])
    }

    /// A book restore's inverse — `redeleteBook`'s body (the wire's Journal
    /// delete fence first: a book that became THE daily Journal since refuses
    /// and the entry stays) on the book's ORIGINAL stamp, after the notes the
    /// restore brought back with it, each through her note delete body on the
    /// same stamp — `deleteReadingWithNotes`' order, so the Trash shows the
    /// book where it stood and her Put back returns it whole again. An
    /// original stamp past the window by now would end the book's recovery,
    /// so then the inverse writes its own clock. A returned note no longer
    /// live — deleted by her since, or purged and gone from the store — is
    /// hers and stays as it is. Quiet when the book is gone. Returns the stamp
    /// it wrote.
    func retrashBook(_ readingID: String, notes: [String], onOriginal original: Date) throws -> String? {
        try database.write { db in
            guard var reading = try Reading.fetchOne(db, key: readingID), reading.deletedAt == nil else { return nil }
            try Self.refuseDeletingTheDailyJournalOnTheWire(db, readingID: readingID)
            let now = date.now
            let stamp = original >= TrashWindow.cutoff(now: now) ? original : now
            for postID in notes {
                guard let note = try Container.fetchOne(db, key: postID), note.deletedAt == nil else { continue }
                try tombstoneNoteFamily(db, id: postID, now: now, deletedAt: stamp)
            }
            try tombstoneReadingRow(db, &reading, now: now, deletedAt: stamp)
            return DateFormatter.variorumISO8601.string(from: stamp)
        }
    }

    /// **`restore_chapter`'s act — her `restoreSection`** (`restoreSectionRow`:
    /// one flip, the notes' surviving pointers reattaching; a live chapter
    /// refuses `sectionNotDeleted`, a finished book `lockedReading`). Its book
    /// is live, so the guard runs FIRST, as every chapter act's does. Chapters
    /// are never Trash rows: any deleted chapter of a live book, however long
    /// ago. ONE entry under `undoLabel`: the inverse deletes it again on its
    /// ORIGINAL stamp (`retrashChapter`), the redo is `delete_chapter`'s
    /// inverse keyed on that stamp. Returns the chapter's book.
    @discardableResult
    public func restoreChapterForClient(
        _ sectionID: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> String {
        let landed: (stamp: Date, bookID: String) = try database.write { db in
            try guardian?(db)
            let before = try ReadingSection.fetchOne(db, key: sectionID)
            try restoreSectionRow(db, sectionID)
            // Her body refused a missing or live chapter, so `before` is a dead one.
            guard let before, let stamp = before.deletedAt else {
                throw OperationError.sectionNotDeleted(id: sectionID)
            }
            return (stamp, before.readingId)
        }
        let original = landed.stamp
        let deletedOn = LockIsolated(DateFormatter.variorumISO8601.string(from: original))
        undoStack?.register(
            label: undoLabel,
            inverse: { ops in
                guard let stamp = try ops.retrashChapter(sectionID, onOriginal: original) else { return false }
                deletedOn.setValue(stamp)
                return true
            },
            redo: { try $0.reviveDeletedChapter(sectionID, deletedOn: deletedOn.value) })
        return landed.bookID
    }

    /// A chapter restore's inverse — `redeleteChapter`'s body on the chapter's
    /// ORIGINAL stamp (a chapter is never purged apart from its book, so no
    /// window can end its recovery and the stamp needs no fallback). A
    /// finished book refuses and the entry stays; quiet when the chapter or
    /// its book is gone. Returns the stamp it wrote.
    func retrashChapter(_ sectionID: String, onOriginal original: Date) throws -> String? {
        try database.write { db in
            guard let section = try ReadingSection.fetchOne(db, key: sectionID), section.deletedAt == nil,
                  try Reading.fetchOne(db, key: section.readingId)?.deletedAt == nil
            else { return nil }
            return try deleteSectionRow(db, sectionID, deletedAt: original).deletedAt
                .map { DateFormatter.variorumISO8601.string(from: $0) }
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
