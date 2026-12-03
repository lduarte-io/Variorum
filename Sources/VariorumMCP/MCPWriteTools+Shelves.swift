import Foundation
import GRDB
import MCP
import VariorumCore

/// **The Bookcase's furniture on the wire** (`notes/plans/vx-1168-execution-plan.md`).
/// Thin projections of `Operations+MCPShelves`, each decided by the standing
/// two decisions: the snapshot speaks the refusal and raises the just-in-time
/// ask, then the act's guard re-decides inside its own transaction and spends
/// any once grant there.
///
/// - `rename_wing` — a wing's name, at EDIT on the wing (`rename_tag`'s
///   decision and guard, `guardWingEdit`). A wing's name changes no decision of
///   the grant rule (grants hold the wing's id), so the act widens nothing.
///   Home is reached like any wing and then hears that it keeps its name; a
///   wing beyond reach is the one not-shared shape, her ask raised on it.
/// - `set_book_shelf` — where a book or a gathering sits, at EDIT on that
///   place (`onBookOrGathering`, `guardPlace`): the act is the book's, and a
///   shelf is no fence key and no grant place, so it widens nothing. A shelf
///   id that is not a live shelf of the book's own wing answers one sentence
///   whatever the reason, said only after the book's decision — so a hidden
///   book is the one shape whatever shelf is named.
extension MCPWriteTools {
    enum ShelvesJob: Sendable {
        /// `rename_wing`: the wing and its new name (prose her body strips).
        case renameWing(wingID: String, name: String)
        /// `set_book_shelf`: the book or gathering and its shelf (nil: unshelved).
        case setBookShelf(bookID: String, shelfID: String?)

        var tool: String {
            switch self {
            case .renameWing: MCPToolCatalog.renameWing.name
            case .setBookShelf: MCPToolCatalog.setBookShelf.name
            }
        }

        /// A wing's name and a reading's shelf are a wing's and a reading's
        /// columns — no take's text read, rewritten, copied, frozen or
        /// tombstoned.
        var flushesHerEditorFirst: Bool { false }

        /// How many U+0000 the act removes from the text it writes.
        var nullCharactersWritten: Int {
            switch self {
            case .renameWing(_, let name): MCPNullCharacters.count(name)
            case .setBookShelf: 0
            }
        }
    }

    // MARK: - The wire's own sentences (the door's register; plain apostrophes)

    /// Home reached at edit on `rename_wing` (her op has no row to rename).
    static let homeKeepsItsNameWords =
        "Home is the library's built-in wing and keeps its name; every other wing can be renamed."

    /// `set_book_shelf`'s shelf when it is not a live shelf of the book's own
    /// wing — another wing's, a deleted one, an id naming nothing: one
    /// sentence for all of them.
    static let notAShelfOfTheBooksWingWords =
        "That shelf_id isn't a shelf of this book's wing \u{2014} a book sits only on a shelf of its own wing. "
        + "list_books says shelf_id on a book that sits on one; pass null to leave it unshelved."

    static let shelfRequiredWords =
        "shelf_id is required: a shelf of the book's own wing, or null to leave it unshelved."

    // MARK: - Arguments (parsed BEFORE the executor)

    func parseShelves(_ name: String, _ args: [String: Value]) throws -> ShelvesJob? {
        switch name {
        case MCPToolCatalog.renameWing.name:
            guard let wingID = try optionalString(args, "wing_id") else {
                throw ArgumentFailure(message: "wing_id is required (\"\" is Home).")
            }
            let newName = try requiredText(args, "name")
            guard !StoredText.stripped(newName).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw ArgumentFailure(message: "name is required.")
            }
            return .renameWing(wingID: wingID, name: newName)
        case MCPToolCatalog.setBookShelf.name:
            guard args["shelf_id"] != nil else { throw ArgumentFailure(message: Self.shelfRequiredWords) }
            return .setBookShelf(bookID: try requiredString(args, "book_id"), shelfID: try optionalString(args, "shelf_id"))
        default:
            return nil
        }
    }

    // MARK: - The serial body

    func performShelves(
        _ shelves: ShelvesJob, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        switch shelves {
        case .renameWing(let wingID, let name):
            return try performRenameWing(wingID: wingID, name: name, job: job, ops: ops, clientName: clientName)
        case .setBookShelf(let bookID, let shelfID):
            return try performSetBookShelf(bookID: bookID, shelfID: shelfID, job: job, ops: ops, clientName: clientName)
        }
    }

    /// `set_book_shelf`: the book or gathering decided at EDIT on its place
    /// (the snapshot's refusal and ask, `onBookOrGathering`); then, inside the
    /// act, her body under the place's guard. The receipt names the reading
    /// and the shelf it now sits on (none: taken off).
    private func performSetBookShelf(
        bookID: String, shelfID: String?, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        try onBookOrGathering(bookID, rung: .edit, job: job, clientName: clientName) { name, place in
            let act: Operations.MCPWriteAct = place == .gathering ? .gatheringShelf : .bookShelf
            let result: Operations.MCPBookShelf
            do {
                result = try ops.setReadingShelfForClient(
                    bookID, shelf: shelfID, undoLabel: act.undoLabel(client: clientName),
                    guardedBy: guardPlace(clientName, place, bookID))
            } catch OperationError.shelfNotFound {
                throw Refused(outcome: Outcome(text: Self.notAShelfOfTheBooksWingWords, isError: true))
            }
            let shelfName = try result.shelfID.flatMap { id in
                try database.read { try String.fetchOne($0, sql: "SELECT name FROM shelf WHERE id = ?", arguments: [id]) }
            }
            return (["book_id": bookID, "shelf_id": result.shelfID.map { $0 as Any } ?? NSNull(),
                     "changed": result.changed],
                    result.changed
                        ? MCPWriteReceipt(clientName: clientName, act: act, targetID: bookID, targetTitle: name,
                                          detail: shelfName, show: .book(bookID: bookID, sectionID: nil))
                        : nil)
        }
    }

    /// `rename_wing`: the WING at EDIT first — a wing beyond reach is the one
    /// shape, her ask raised on it; then Home's sentence; then her body under
    /// the guard. Every row logs the wing (`wing`); a landed one under its new
    /// name, as a renamed book logs.
    private func performRenameWing(
        wingID: String, name: String, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        let (standing, wingName) = try database.read { db in
            (try MCPGrantAuthority.standing(db, clientName: clientName),
             try Queries.mcpScopeTitle(db, kind: .wing, id: wingID, calendar: calendar))
        }
        let decision = MCPGrantAuthority.decideWing(standing, wingID: wingID, rung: .edit, consumes: true)
        guard case .allow = decision else {
            try log(clientName, job.tool, "wing", wingID, wingName, allowed: false)
            let ask = wingName.map { MCPAsk(clientName: clientName, scopeKind: .wing, scopeID: wingID,
                                            title: $0, rung: .edit, fence: nil) }
            return .failure(Refused(outcome: MCPAsking(onAsk: hooks.onAsk)
                .refusal(decision, .wing, standing: standing, ask: ask)))
        }
        guard !wingID.isEmpty else {
            try log(clientName, job.tool, "wing", wingID, wingName, allowed: false)
            return .failure(Refused(outcome: Outcome(text: Self.homeKeepsItsNameWords, isError: true)))
        }
        return try land(job, clientName: clientName, kind: "wing", id: wingID, title: wingName, spending: []) {
            let result = try ops.renameWingForClient(
                wingID, to: name, undoLabel: Operations.MCPWriteAct.wingRename.undoLabel(client: clientName),
                guardedBy: guardWingEdit(clientName, wingID))
            // The receipt names the wing as it NOW reads, its detail the old name.
            return (["wing_id": wingID, "name": result.name, "changed": result.changed],
                    result.changed
                        ? MCPWriteReceipt(clientName: clientName, act: .wingRename, targetID: wingID,
                                          targetTitle: result.name, detail: wingName)
                        : nil)
        }
    }
}
