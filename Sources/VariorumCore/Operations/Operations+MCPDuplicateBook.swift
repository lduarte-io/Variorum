import Dependencies
import Foundation
import GRDB

// HER DUPLICATE BOOK… on the wire (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-8, R-1168-2): her door's body (`writeDuplicateReading`) behind the
// caller's guard, the wire's book-name check, and ONE client-named entry where
// her door has none. Who may act, and which members a duplicate with copies may
// copy, is the server's per-call rule (`MCPWriteTools+DuplicateBook`).
extension Operations {
    /// What `duplicateReadingForClient` landed — every fact read inside the
    /// act's transaction.
    public struct MCPBookDuplicate: Equatable, Sendable {
        /// Her door's result: the new book and, with copies, each fork.
        public let duplicate: BookDuplicateResult
        /// The duplicate's member notes in its order — the same notes for a
        /// plain duplicate, the copies with copies.
        public let memberIDs: [String]
        /// How many of the source's members the filter left out (with copies:
        /// neither copied nor pointed at). Zero when no filter was given.
        public let leftOut: Int
    }

    /// **`duplicate_book`'s act — her Duplicate Book…**: the caller's guard
    /// FIRST inside the act's own transaction, then the name checked in the
    /// source's wing among the readings `reach` counts (`create_book`'s wire
    /// predicate; a name holding nothing once stripped reads as the
    /// placeholder, `create_book`'s rule), then her body whole — configuration
    /// copied, never state; a gathering and a plain duplicate of an owned book
    /// refusing in her op's own errors — taking only the members `filter`
    /// keeps (nil: every member, her door's duplicate).
    ///
    /// ONE entry under `undoLabel` where her door registers none: the inverse
    /// tombstones exactly what the act minted — the book (its chapters and
    /// memberships with it, on its stamp) and, with copies, each copy's whole
    /// family — on one stamp, passing over what is already dead; the redo
    /// revives exactly the rows that died on that stamp. `importBook`'s pair.
    @discardableResult
    public func duplicateReadingForClient(
        _ id: String, name: String, deep: Bool, keeping filter: DuplicateMemberFilter?,
        namesCountedBy reach: BookNameReach?, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPBookDuplicate {
        let made: MCPBookDuplicate = try database.write { db in
            try guardian?(db)
            let source = try liveReading(db, id)
            let trimmed = StoredText.stripped(name).trimmingCharacters(in: .whitespacesAndNewlines)  // VX-357
            let bookName = trimmed.isEmpty ? DisplayTitle.placeholder : trimmed
            try requireBookNameFree(db, bookName, inWing: source.wingId, counting: reach)  // VX-816: its wing
            let written = try writeDuplicateReading(db, id, name: bookName, deep: deep, keeping: filter)
            return MCPBookDuplicate(duplicate: written.result, memberIDs: written.memberIDs, leftOut: written.leftOut)
        }
        let readingID = made.duplicate.reading.id
        let copies = made.duplicate.copied.map(\.copyID)
        let undoneOn = LockIsolated<String?>(nil)
        undoStack?.register(
            label: undoLabel,
            inverse: { ops in
                guard let stamp = try ops.revertImportedBook(readingID, posts: copies) else { return false }
                undoneOn.setValue(stamp)
                return true
            },
            redo: { try $0.reapplyImportedBook(readingID, posts: copies, undoneOn: undoneOn.value) })
        return made
    }
}
