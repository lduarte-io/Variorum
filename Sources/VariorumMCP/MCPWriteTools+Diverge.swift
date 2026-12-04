import Foundation
import GRDB
import MCP
import VariorumCore

/// **`diverge_note_for_book` — her Diverge for This Book on the wire**
/// (`notes/plans/vx-1168-execution-plan.md`, A-1168-9). A thin projection of
/// `Operations.divergePostForReadingForClient` (her body, one transaction, ONE
/// client-named undo entry whose halves are her door's).
///
/// **Reach: the book AND the note at EDIT** — the rung of the three acts it
/// composes (`duplicate_note` into the book, `remove_note_from_book`,
/// `move_note_in_book`): taking a note out of a book is
/// `remove_note_from_book`'s act, which asks edit on both, so this adds one
/// act and no authority. The snapshot decides the NOTE first (its ask raised
/// there), then the FENCE, then the BOOK (its ask raised there); the act's
/// guard re-decides both on one standing read inside its own transaction
/// (`guardBookAndNote`, the once grants of both spent there as one) and the
/// fence again. A gathering the client can read hears the gathering sentence
/// before anything else, as on the book acts beside it.
///
/// **The fence** (`duplicate_note`'s, at the same place in the order): a fenced
/// note the client CAN reach — its own live per-ask grant — refuses in that
/// tool's one sentence before the book is decided, so no book ask is raised
/// for an act that can never land. The copy would shed the fence: it carries
/// neither the note's Private mark nor its other books, so it would reach
/// further than the note does.
///
/// **No write widens reach.** The copy is born in the source's wing as a
/// member of this book alone — a book the client already holds at edit — and
/// wears no tags; the original leaves this book only. The client's reach can
/// shrink by the act, never grow.
///
/// **The answer**: `duplicate_note`'s brief shape for the copy (`note_id`,
/// `source_note_id`, `block_count`, `take_count`, `fan_sha256` —
/// `briefCopyAnswer`'s counts and digest) with `book_id`, and `section_id`
/// while the copy sits in a live chapter. The receipt opens the COPY, as her
/// door's "Open the Copy" does. P1: the decisions ∝ one note and one book; the
/// write and its answer ∝ the copied note.
extension MCPWriteTools {
    func parseDivergeNote(_ args: [String: Value]) throws -> Job {
        .divergeNote(bookID: try requiredString(args, "book_id"), noteID: try requiredString(args, "note_id"))
    }

    // MARK: - The serial body

    func performDivergeNote(
        bookID: String, noteID: String, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        if let gathering = try readableGathering(bookID, clientName: clientName) {
            try log(clientName, job.tool, "book", bookID, gathering, allowed: false)
            return .failure(Refused(outcome: Outcome(text: Self.gatheringWords(gathering), isError: true)))
        }
        let (standing, noteFacts, title, bookFacts, bookName) = try database.read { db in
            let noteFacts = try Queries.mcpNoteFacts(db, noteID: noteID)
            let bookFacts = try Queries.mcpBookFacts(db, readingID: bookID)
            return (try MCPGrantAuthority.standing(db, clientName: clientName), noteFacts,
                    noteFacts == nil ? nil : try Queries.mcpScopeTitle(db, kind: .note, id: noteID, calendar: calendar),
                    bookFacts,
                    bookFacts == nil ? nil : try Queries.mcpScopeTitle(db, kind: .book, id: bookID, calendar: calendar))
        }
        let onNote = MCPGrantAuthority.decide(standing, note: noteFacts, rung: .edit, consumes: true)
        guard onNote.isAllowed, let noteFacts else {
            try log(clientName, job.tool, "note", noteID, title, allowed: false)
            let ask = noteFacts.map { MCPAsk(clientName: clientName, scopeKind: .note, scopeID: noteID,
                                             title: title ?? "", rung: .edit, fence: $0.fence) }
            return .failure(Refused(outcome: MCPAsking(onAsk: hooks.onAsk)
                .refusal(onNote, .note, standing: standing, ask: ask)))
        }
        guard noteFacts.fence == nil else {
            try log(clientName, job.tool, "note", noteID, title, allowed: false)
            return .failure(Refused(outcome: Outcome(text: Self.duplicateFencedWords, isError: true)))
        }
        let onBook = MCPGrantAuthority.decide(standing, book: bookFacts, rung: .edit, consumes: true)
        guard onBook.isAllowed else {
            try log(clientName, job.tool, "book", bookID, bookName, allowed: false)
            let ask = bookFacts.map { MCPAsk(clientName: clientName, scopeKind: .book, scopeID: bookID,
                                             title: bookName ?? "", rung: .edit, fence: $0.fence) }
            return .failure(Refused(outcome: MCPAsking(onAsk: hooks.onAsk)
                .refusal(onBook, .book, standing: standing, ask: ask)))
        }
        // A landed act is logged on the BOOK — where the act happened — and its
        // receipt is keyed on the COPY, so the line logs its own title.
        return try land(job, clientName: clientName, kind: "book", id: bookID, title: bookName,
                        logsReceiptTitle: false) {
            let made: Operations.MCPDivergence
            do {
                made = try ops.divergePostForReadingForClient(
                    noteID, in: bookID, undoLabel: Operations.MCPWriteAct.diverge.undoLabel(client: clientName),
                    guardedBy: guardDiverge(clientName, bookID: bookID, noteID: noteID))
            } catch OperationError.postNotInReading {
                throw Refused(outcome: Outcome(text: Self.notInBookWords, isError: true))
            }
            let copy = made.diverge.copy
            let copyTitle = try database.read { db in
                try Queries.mcpScopeTitle(db, kind: .note, id: copy.post.id, calendar: calendar)
            }
            var answer: [String: Any] = [
                "note_id": copy.post.id, "source_note_id": noteID, "book_id": bookID,
                "block_count": copy.blocks.count, "take_count": copy.blocks.reduce(0) { $0 + $1.takes.count },
                MCPTextDigest.fanKey: MCPTextDigest.fanSHA256(copy.blocks),
            ]
            if let sectionID = made.sectionID { answer["section_id"] = sectionID }
            return (answer, MCPWriteReceipt(
                clientName: clientName, act: .diverge, targetID: copy.post.id, targetTitle: copyTitle,
                detail: bookName, show: .note(noteID: copy.post.id, blockID: nil, select: nil)))
        }
    }

    /// The act's guard: the book AND the note at EDIT on one standing read
    /// (`guardBookAndNote` — the once grants of both spent there as one), then
    /// the fence, so a note made per-ask since the snapshot refuses in the same
    /// sentence. A refusal rolls the act's whole transaction back, its spends
    /// included.
    func guardDiverge(_ clientName: String, bookID: String, noteID: String) -> Operations.WriteGuard {
        let sides = guardBookAndNote(clientName, bookID: bookID, noteID: noteID, rung: .edit)
        return { db in
            try sides(db)
            guard try Queries.mcpNoteFacts(db, noteID: noteID)?.fence == nil else {
                throw Refused(outcome: Outcome(text: Self.duplicateFencedWords, isError: true))
            }
        }
    }
}
