import Foundation
import GRDB
import MCP
import VariorumCore

/// **The Trash's Put Back on the wire** (`notes/plans/vx-1168-execution-plan.md`,
/// A-1168-10 and its rulings A-1168-14…20). Her rule R-1168-3: anything in the
/// Trash, inside the 30 days, that the client would hold at EDIT once it is
/// back, whoever deleted it; everything else answers the one not-shared shape.
///
/// **Restore, then decide** (`Operations.restoreFromTrash`): inside the act's
/// transaction her Put back body runs first and the standing guard then decides
/// the RESTORED rows at edit by the one rule — the note's wing after a re-home,
/// its revived memberships, its fence — so no second rule for a dead row's
/// facts exists. A refusal rolls the whole act back. Nothing is decided before
/// the act on a dead id (a dead place has no grant sheet to ask on), so no ask
/// is raised; a client that would read the thing but not edit it hears the
/// guard's rung-too-low words with no ask. The client's standing is read first
/// and anything failing before the guard decided fails closed to the one shape
/// (A-1168-15).
///
/// **A live id takes `put_back`'s posture** (A-1168-16): the ordinary snapshot
/// at edit, her ask raised for a holder below edit, the guard again inside the
/// act, then one sentence — it is not in the Trash — said only to a client that
/// reaches it at edit.
///
/// **No write widens reach** (G-5): the act lands only where the client's
/// grants already reach the restored note; the revival pass may demote a
/// membership, never add one. The answer names only books the client can read.
extension MCPWriteTools {
    func parseRestoreNote(_ args: [String: Value]) throws -> Job {
        .restoreNote(noteID: try requiredString(args, "note_id"))
    }

    // MARK: - The wire's words (PROVISIONAL, her copy pass)

    /// A live note named to `restore_note` — said only past the edit decision.
    static let noteNotInTrashWords =
        "That note isn't in the Trash \u{2014} it's in the library, so there is nothing to put back."

    /// **The restores' refusals, said** — the one not-shared shape for anything
    /// not restorable (an id beyond reach once back, past the window, deleted
    /// forever, naming nothing, or failing before the decision — A-1168-15),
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
        let restored: Operations.MCPNoteRestore
        do {
            restored = try ops.restoreNoteForClient(
                noteID, undoLabel: Operations.MCPWriteAct.noteRestore.undoLabel(client: clientName),
                standing: guardStanding(clientName, .note),
                guardedBy: guardEdit(clientName) { _ in [noteID] })
        } catch let refusal as Operations.MCPRestoreRefusal {
            throw Self.restoreRefusal(refusal, .note, notInTrash: Self.noteNotInTrashWords)
        }
        let (books, title) = try database.read { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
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
}
