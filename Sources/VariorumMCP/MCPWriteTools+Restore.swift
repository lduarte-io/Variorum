import Foundation
import GRDB
import MCP
import VariorumCore

/// **The Trash's Put Back on the wire** (`notes/plans/vx-1168-execution-plan.md`,
/// A-1168-10). The rule: anything in the Trash, inside the 30 days, that the
/// client would hold at EDIT once it is back, whoever deleted it; everything
/// else answers the one not-shared shape.
///
/// **Restore, then decide** (`Operations.restoreFromTrash`): inside the act's
/// transaction her Put back body runs first and the standing guard then decides
/// the RESTORED rows at edit by the one rule — the wing after a re-home, the
/// revived memberships, the fence; a reading by its own kind, a book's or a
/// gathering's place — so no second rule for a dead row's facts exists. THE
/// daily Journal fails closed with the rest (its answer would otherwise turn on
/// whether a hidden Journal stands). A refusal rolls the whole act back.
/// Nothing is decided before the act on a dead id (a dead place has no grant
/// sheet to ask on), so no ask is raised; a client that would read the thing
/// but not edit it hears the guard's rung-too-low words with no ask. The
/// client's standing is read first and anything failing before the guard
/// decided fails closed to the one shape.
///
/// **A live id takes `put_back`'s posture**: the ordinary snapshot
/// at edit, her ask raised for a holder below edit, the guard again inside the
/// act, then one sentence — it is not in the Trash — said only to a client that
/// reaches it at edit.
///
/// **A chapter is never a Trash row**: its book is live, so `restore_chapter`
/// decides the book first in the ordinary order and runs her chapter restore
/// after the guard; any deleted chapter of a live book, with no window.
///
/// **No write widens reach**: the act lands only where the client's
/// grants already reach the restored thing; the revival pass may demote a
/// membership, never add one. The answers name only what the client can read.
extension MCPWriteTools {
    func parseRestoreNote(_ args: [String: Value]) throws -> Job {
        .restoreNote(noteID: try requiredString(args, "note_id"))
    }

    func parseRestoreBook(_ args: [String: Value]) throws -> Job {
        .restoreBook(bookID: try requiredString(args, "book_id"))
    }

    func parseRestoreChapter(_ args: [String: Value]) throws -> Job {
        .restoreChapter(sectionID: try requiredString(args, "section_id"))
    }

    // MARK: - The wire's words (PROVISIONAL, her copy pass)

    /// A live note named to `restore_note` — said only past the edit decision.
    static let noteNotInTrashWords =
        "That note isn't in the Trash \u{2014} it's in the library, so there is nothing to put back."

    /// A live book or gathering named to `restore_book` — said only past the
    /// edit decision, so naming which it is tells nothing hidden.
    static func bookNotInTrashWords(gathering: Bool) -> String {
        "That \(gathering ? "gathering" : "book") isn't in the Trash \u{2014} it's in the library, so there is "
            + "nothing to put back."
    }

    /// A chapter named to `restore_chapter` that is not deleted — said only
    /// past the edit decision on its book.
    static let chapterNotDeletedWords =
        "That chapter isn't deleted \u{2014} it's in its book, so there is nothing to restore."

    /// `restore_book`'s list cap (the door's 200 — `duplicateBookListCap`'s).
    static let restoreBookListCap = 200

    /// **The restores' refusals, said** — the one not-shared shape for anything
    /// not restorable (an id beyond reach once back, past the window, deleted
    /// forever, naming nothing, or failing before the decision),
    /// and the target's own sentence for a live one. Shared by the Trash's put
    /// back tools.
    static func restoreRefusal(_ refusal: Operations.MCPRestoreRefusal, _ target: MCPRefusalCopy.Target,
                               notInTrash: String) -> Refused {
        switch refusal {
        case .notRestorable: Refused(outcome: Outcome(text: MCPRefusalCopy.words(.notShared, target), isError: true))
        case .notInTrash: Refused(outcome: Outcome(text: notInTrash, isError: true))
        }
    }

    /// The restores' standing gate, read first inside the act: an unapproved
    /// client hears its standing's words whatever the id names.
    func guardStanding(_ clientName: String, _ target: MCPRefusalCopy.Target) -> Operations.WriteGuard {
        { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
            guard standing.state == .approved else {
                throw Self.refused(MCPGrantAuthority.decide(standing, note: nil, rung: .edit, consumes: false), target)
            }
        }
    }

    // MARK: - The serial body

    func performRestoreNote(
        noteID: String, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        let isLive = try database.read { db in
            try Bool.fetchOne(
                db, sql: "SELECT deleted_at IS NULL FROM container WHERE id = ? AND kind = 'post'",
                arguments: [noteID])
        } ?? false
        let act = { (_: String?) throws -> Act in
            try self.restoreNoteAct(noteID, ops: ops, clientName: clientName)
        }
        if isLive {
            return try onNote(noteID, rung: .edit, job: job, clientName: clientName, spendsAfter: false, act)
        }
        return try land(job, clientName: clientName, kind: "note", id: noteID, title: nil) { try act(nil) }
    }

    private func restoreNoteAct(_ noteID: String, ops: Operations, clientName: String) throws -> Act {
        let authorized = MCPDuplicateBookStanding()
        let edit = guardEdit(clientName) { _ in [noteID] }
        let restored: Operations.MCPNoteRestore
        do {
            restored = try ops.restoreNoteForClient(
                noteID, undoLabel: Operations.MCPWriteAct.noteRestore.undoLabel(client: clientName),
                standing: guardStanding(clientName, .note),
                // The standing the guard decides on, kept before any once grant
                // it spends, so the answer names the books the act's own reach
                // reads (`restore_book`'s rule).
                guardedBy: { db in
                    let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
                    try edit(db)
                    authorized.value = standing
                })
        } catch let refusal as Operations.MCPRestoreRefusal {
            throw Self.restoreRefusal(refusal, .note, notInTrash: Self.noteNotInTrashWords)
        }
        let (books, title) = try database.read { db in
            let standing = try authorized.value ?? MCPGrantAuthority.standing(db, clientName: clientName)
            let books: [[String: Any]] = try restored.bookIDs.compactMap { bookID in
                guard MCPGrantAuthority.decide(
                    standing, book: try Queries.mcpBookFacts(db, readingID: bookID), rung: .read).isAllowed,
                    let name = try Queries.mcpScopeTitle(db, kind: .book, id: bookID, calendar: calendar)
                else { return nil }
                return ["book_id": bookID, "name": name]
            }
            return (books, try Queries.mcpScopeTitle(db, kind: .note, id: noteID, calendar: calendar))
        }
        return (["note_id": noteID, "restored": true, "in_books": books,
                 Self.beyondReachKey: Self.beyondReachWords],
                MCPWriteReceipt(clientName: clientName, act: .noteRestore, targetID: noteID, targetTitle: title,
                                show: .note(noteID: noteID, blockID: nil, select: nil)))
    }

    // MARK: - A book or a gathering

    /// `restore_book`: a LIVE reading takes `put_back`'s posture
    /// (`onBookOrGathering` at edit, her ask, then not in the Trash); a dead
    /// one goes straight to the act — nothing decided on a dead place, no ask
    /// — where her Put back body runs and the guard decides the restored row
    /// by its own kind. The act is the BOOK's: every note it brings back, hidden
    /// ones included; the answer lists only the notes this client can read.
    func performRestoreBook(
        bookID: String, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        let isLive = try database.read { db in
            try Bool.fetchOne(db, sql: "SELECT deleted_at IS NULL FROM reading WHERE id = ?", arguments: [bookID])
        } ?? false
        if isLive {
            return try onBookOrGathering(bookID, rung: .edit, job: job, clientName: clientName) { _, _ in
                try self.restoreBookAct(bookID, ops: ops, clientName: clientName)
            }
        }
        return try land(job, clientName: clientName, kind: "book", id: bookID, title: nil) {
            try self.restoreBookAct(bookID, ops: ops, clientName: clientName)
        }
    }

    private func restoreBookAct(_ bookID: String, ops: Operations, clientName: String) throws -> Act {
        // The undo label only: a reading's kind never changes while it is dead,
        // and the label is hers, never said on the wire.
        let isGathering = try database.read { try Reading.fetchOne($0, key: bookID)?.kind == .gathering }
        let authorized = MCPDuplicateBookStanding()
        let restored: Operations.MCPBookRestore
        do {
            restored = try ops.restoreBookForClient(
                bookID,
                undoLabel: (isGathering ? Operations.MCPWriteAct.gatheringRestore : .bookRestore)
                    .undoLabel(client: clientName),
                standing: guardStanding(clientName, .book),
                guardedBy: guardRestoredReading(clientName, bookID, authorized: authorized))
        } catch let refusal as Operations.MCPRestoreRefusal {
            // Not in the Trash is thrown only past the edit decision: its kind
            // is the client's to hear.
            let gathering = try refusal == .notInTrash
                && database.read { try Reading.fetchOne($0, key: bookID)?.kind == .gathering }
            throw Self.restoreRefusal(refusal, .book, notInTrash: Self.bookNotInTrashWords(gathering: gathering))
        }
        let (notes, title) = try database.read { db in
            let reach = Self.readReach(try authorized.value ?? MCPGrantAuthority.standing(db, clientName: clientName))
            return (try restored.memberIDs.filter { try reach(db, .note($0)) },
                    try Queries.mcpScopeTitle(db, kind: .book, id: bookID, calendar: calendar))
        }
        return (["book_id": bookID, "restored": true, "notes": Array(notes.prefix(Self.restoreBookListCap)),
                 "note_count": notes.count, Self.beyondReachKey: Self.beyondReachNotesListedWords],
                // HER count: every note that came back with the book.
                MCPWriteReceipt(clientName: clientName, act: restored.isGathering ? .gatheringRestore : .bookRestore,
                                targetID: bookID, targetTitle: title, count: restored.notesBack,
                                show: .book(bookID: bookID, sectionID: nil)))
    }

    /// The book restore's guard, on the RESTORED row and routed by its own
    /// kind: a book at edit (`guardBooks`), a gathering as a place at edit
    /// (`guardGathering`) — any once grant spent there. The standing it
    /// decided on is kept before that spend, so the answer lists the notes the
    /// act's own reach reads.
    func guardRestoredReading(
        _ clientName: String, _ readingID: String, authorized: MCPDuplicateBookStanding
    ) -> Operations.WriteGuard {
        { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
            let isGathering = try Reading.fetchOne(db, key: readingID)?.kind == .gathering
            try guardPlace(clientName, isGathering ? .gathering : .book, readingID)(db)
            authorized.value = standing
        }
    }

    // MARK: - A chapter

    /// `restore_chapter`: its book is live, so the book is decided at edit
    /// first (`onBook`, her ask — a readable gathering hears its own sentence,
    /// a book in the Trash and anything unreachable the one shape), the
    /// chapter's book read dead-tolerantly; then her `restoreSection` inside
    /// the act after the guard. Chapters are never Trash rows: any deleted
    /// chapter of a live book.
    func performRestoreChapter(
        sectionID: String, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        let bookID = try database.read { try Queries.mcpBookOf(anySection: sectionID, $0) } ?? ""
        return try onBook(bookID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { bookName in
            do {
                _ = try ops.restoreChapterForClient(
                    sectionID, undoLabel: Operations.MCPWriteAct.chapterRestore.undoLabel(client: clientName),
                    guardedBy: guardBooks(clientName, .edit) { db in [try Queries.mcpBookOf(anySection: sectionID, db)] })
            } catch OperationError.sectionNotDeleted {
                throw Refused(outcome: Outcome(text: Self.chapterNotDeletedWords, isError: true))
            }
            let chapter = try database.read { db in
                try String.fetchOne(db, sql: "SELECT name FROM reading_section WHERE id = ?", arguments: [sectionID])
            }
            return (["section_id": sectionID, "book_id": bookID, "restored": true],
                    MCPWriteReceipt(clientName: clientName, act: .chapterRestore, targetID: bookID,
                                    targetTitle: bookName, detail: chapter,
                                    show: .book(bookID: bookID, sectionID: sectionID)))
        }
    }
}
