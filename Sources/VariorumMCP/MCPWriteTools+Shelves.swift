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
/// - the shelf family — `create_shelf`, `rename_shelf`, `set_shelf_glyph`,
///   `move_shelf`, `delete_shelf` — at EDIT on the shelf's WING (A-1168-6;
///   `decideWing`, `guardWingEdit` / `guardShelfEdit`): a shelf is its wing's
///   furniture, no fence key and no grant place, so no act widens anything.
///   A delete reaches every book on the shelf, hidden ones included, and its
///   answer names none of them. `list_shelves` is the read (`MCPReadTools`).
extension MCPWriteTools {
    enum ShelvesJob: Sendable {
        /// `rename_wing`: the wing and its new name (prose her body strips).
        case renameWing(wingID: String, name: String)
        /// `set_book_shelf`: the book or gathering and its shelf (nil: unshelved).
        case setBookShelf(bookID: String, shelfID: String?)
        /// `create_shelf`: the wing, the name and the glyph (prose her bodies
        /// strip; nil: none).
        case createShelf(wingID: String, name: String, glyph: String?)
        /// `rename_shelf`, `set_shelf_glyph` (nil: cleared), `move_shelf`,
        /// `delete_shelf`: the shelf and what the act asks.
        case renameShelf(shelfID: String, name: String)
        case setShelfGlyph(shelfID: String, glyph: String?)
        case moveShelf(shelfID: String, to: Slot)
        case deleteShelf(shelfID: String)

        var tool: String {
            switch self {
            case .renameWing: MCPToolCatalog.renameWing.name
            case .setBookShelf: MCPToolCatalog.setBookShelf.name
            case .createShelf: MCPToolCatalog.createShelf.name
            case .renameShelf: MCPToolCatalog.renameShelf.name
            case .setShelfGlyph: MCPToolCatalog.setShelfGlyph.name
            case .moveShelf: MCPToolCatalog.moveShelf.name
            case .deleteShelf: MCPToolCatalog.deleteShelf.name
            }
        }

        /// A wing's name, a reading's shelf and a shelf's own row are a
        /// wing's, a reading's and a shelf's columns — no take's text read,
        /// rewritten, copied, frozen or tombstoned.
        var flushesHerEditorFirst: Bool { false }

        /// How many U+0000 the act removes from the text it writes.
        var nullCharactersWritten: Int {
            switch self {
            case .renameWing(_, let name): MCPNullCharacters.count(name)
            case .setBookShelf: 0
            case .createShelf(_, let name, let glyph): MCPNullCharacters.count(name, glyph)
            case .renameShelf(_, let name): MCPNullCharacters.count(name)
            case .setShelfGlyph(_, let glyph): MCPNullCharacters.count(glyph)
            case .moveShelf, .deleteShelf: 0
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
        + "list_shelves gives a wing's shelves, and list_books says shelf_id on a book that sits on one; "
        + "pass null to leave it unshelved."

    static let shelfRequiredWords =
        "shelf_id is required: a shelf of the book's own wing, or null to leave it unshelved."

    /// `move_shelf`'s anchor when it is not a live shelf of the moving
    /// shelf's own wing — another wing's, a deleted one, an id naming
    /// nothing: one sentence for all of them, said only after the moving
    /// shelf's wing is decided.
    static let notAShelfOfThisWingWords =
        "after_shelf_id or before_shelf_id isn't a shelf of this shelf's wing \u{2014} a shelf moves only "
        + "among its own wing's shelves, which list_shelves gives in order."

    static let shelfGlyphRequiredWords =
        "glyph is required: one character that is not an emoji, or null to clear the shelf's glyph."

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
        case MCPToolCatalog.createShelf.name:
            guard let wingID = try optionalString(args, "wing_id") else {
                throw ArgumentFailure(message: "wing_id is required (\"\" is Home).")
            }
            return .createShelf(wingID: wingID, name: try shelfName(args), glyph: try optionalString(args, "glyph"))
        case MCPToolCatalog.renameShelf.name:
            return .renameShelf(shelfID: try requiredString(args, "shelf_id"), name: try shelfName(args))
        case MCPToolCatalog.setShelfGlyph.name:
            let shelfID = try requiredString(args, "shelf_id")
            guard args["glyph"] != nil else { throw ArgumentFailure(message: Self.shelfGlyphRequiredWords) }
            return .setShelfGlyph(shelfID: shelfID, glyph: try optionalString(args, "glyph"))
        case MCPToolCatalog.moveShelf.name:
            let shelfID = try requiredString(args, "shelf_id")
            return .moveShelf(shelfID: shelfID, to: try shelfSlot(args, moving: shelfID))
        case MCPToolCatalog.deleteShelf.name:
            return .deleteShelf(shelfID: try requiredString(args, "shelf_id"))
        default:
            return nil
        }
    }

    /// A shelf's name: required, and not blank once U+0000 is removed (her
    /// body's own strip — `rename_wing`'s parse).
    private func shelfName(_ args: [String: Value]) throws -> String {
        let name = try requiredText(args, "name")
        guard !StoredText.stripped(name).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ArgumentFailure(message: "name is required.")
        }
        return name
    }

    /// `move_shelf`'s place: exactly one of `after_shelf_id` · `before_shelf_id`
    /// · `at` ("start" | "end") — `move_chapter`'s grammar and words.
    private func shelfSlot(_ args: [String: Value], moving shelfID: String) throws -> Slot {
        let after = try optionalString(args, "after_shelf_id")
        let before = try optionalString(args, "before_shelf_id")
        let at = try optionalString(args, "at")
        let slot: Slot
        switch (after, before, at) {
        case (let anchor?, nil, nil): slot = .after(anchor)
        case (nil, let anchor?, nil): slot = .before(anchor)
        case (nil, nil, "start"): slot = .start
        case (nil, nil, "end"): slot = .end
        case (nil, nil, .some): throw ArgumentFailure(message: "at must be \"start\" or \"end\".")
        default: throw ArgumentFailure(message: "Pass exactly one of after_shelf_id, before_shelf_id or at.")
        }
        if slot.anchor == shelfID { throw ArgumentFailure(message: "A shelf can't move next to itself.") }
        return slot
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
        case .createShelf(let wingID, let name, let glyph):
            return try performCreateShelf(
                wingID: wingID, name: name, glyph: glyph, job: job, ops: ops, clientName: clientName)
        case .renameShelf(let shelfID, let name):
            return try onShelf(shelfID, job: job, clientName: clientName) {
                let result = try ops.renameShelfForClient(
                    shelfID, to: name, undoLabel: Operations.MCPWriteAct.shelfRename.undoLabel(client: clientName),
                    guardedBy: guardShelfEdit(clientName, shelfID))
                // The receipt names the shelf as it NOW reads, its detail the old name.
                return (["shelf_id": shelfID, "name": result.name, "changed": result.changed],
                        result.changed
                            ? MCPWriteReceipt(clientName: clientName, act: .shelfRename, targetID: shelfID,
                                              targetTitle: result.name, detail: result.before)
                            : nil)
            }
        case .setShelfGlyph(let shelfID, let glyph):
            return try onShelf(shelfID, job: job, clientName: clientName) {
                let result = try ops.setShelfGlyphForClient(
                    shelfID, glyph: glyph, undoLabel: Operations.MCPWriteAct.shelfGlyph.undoLabel(client: clientName),
                    guardedBy: guardShelfEdit(clientName, shelfID))
                return (["shelf_id": shelfID, "glyph": result.glyph.map { $0 as Any } ?? NSNull(),
                         "changed": result.changed],
                        result.changed
                            ? MCPWriteReceipt(clientName: clientName, act: .shelfGlyph, targetID: shelfID,
                                              targetTitle: result.name, detail: result.glyph)
                            : nil)
            }
        case .moveShelf(let shelfID, let slot):
            return try onShelf(shelfID, job: job, clientName: clientName) {
                let result: Operations.MCPShelfMove
                do {
                    result = try ops.moveShelfForClient(
                        shelfID, to: slot.insert, undoLabel: Operations.MCPWriteAct.shelfMove.undoLabel(client: clientName),
                        guardedBy: guardShelfEdit(clientName, shelfID))
                } catch OperationError.shelfNotFound(let id) where id == slot.anchor {
                    // The guard has decided the moving shelf live in this
                    // transaction, so her body's `shelfNotFound` is the anchor's.
                    throw Refused(outcome: Outcome(text: Self.notAShelfOfThisWingWords, isError: true))
                }
                return (["shelf_id": shelfID, "wing_id": result.wingID, "changed": result.changed],
                        result.changed
                            ? MCPWriteReceipt(clientName: clientName, act: .shelfMove, targetID: shelfID,
                                              targetTitle: result.name)
                            : nil)
            }
        case .deleteShelf(let shelfID):
            return try onShelf(shelfID, job: job, clientName: clientName) {
                let result = try ops.deleteShelfForClient(
                    shelfID, undoLabel: Operations.MCPWriteAct.shelfDelete.undoLabel(client: clientName),
                    guardedBy: guardShelfEdit(clientName, shelfID))
                // The answer names no book (R-825 — the act reaches hidden ones
                // too); her receipt counts every book the shelf held.
                return (["shelf_id": shelfID, "wing_id": result.wingID, "deleted": true],
                        MCPWriteReceipt(clientName: clientName, act: .shelfDelete, targetID: shelfID,
                                        targetTitle: result.name, count: result.books))
            }
        }
    }

    /// `create_shelf`: the WING at EDIT first — a wing beyond reach is the one
    /// shape, her ask raised on it (`rename_wing`'s posture); then her mint
    /// and glyph bodies under the guard. A landed row logs the wing under the
    /// new shelf's name, as a minted book logs its wing.
    private func performCreateShelf(
        wingID: String, name: String, glyph: String?, job: Job, ops: Operations, clientName: String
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
        return try land(job, clientName: clientName, kind: "wing", id: wingID, title: wingName, spending: []) {
            let made = try ops.createShelfForClient(
                name: name, glyph: glyph, inWing: wingID, undoLabel: Operations.MCPWriteAct.shelf.undoLabel(client: clientName),
                guardedBy: guardWingEdit(clientName, wingID))
            var answer: [String: Any] = ["shelf_id": made.shelfID, "wing_id": wingID, "name": made.name]
            if let glyph = made.glyph { answer["glyph"] = glyph }
            return (answer, MCPWriteReceipt(clientName: clientName, act: .shelf, targetID: made.shelfID,
                                            targetTitle: made.name))
        }
    }

    /// **A shelf act's decision** (A-1168-6): the shelf is its wing's
    /// furniture, so the place decided is the shelf's WING at EDIT. A shelf
    /// that is not live, or whose wing the client cannot READ, is the one
    /// not-shared shape with no ask — hidden is missing, byte for byte. A
    /// shelf of a wing it reads but holds below edit hears the rule's refusal
    /// with her ask raised at edit on the wing (`set_hide_owned`'s posture).
    /// Then the act, whose guard (`guardShelfEdit`) resolves the shelf again
    /// inside its transaction. Every row logs the shelf the client SENT.
    private func onShelf(
        _ shelfID: String, job: Job, clientName: String, _ act: () throws -> Act
    ) throws -> Result<Landed, Refused> {
        let (standing, shelf, wingName) = try database.read { db in
            let shelf = try Queries.liveShelf(db, id: shelfID)
            return (try MCPGrantAuthority.standing(db, clientName: clientName), shelf,
                    try shelf.flatMap { try Queries.mcpScopeTitle(db, kind: .wing, id: $0.wingId, calendar: calendar) })
        }
        guard let shelf, let wingName else {
            try log(clientName, job.tool, "shelf", shelfID, nil, allowed: false)
            let missing = MCPGrantAuthority.decide(standing, book: nil, rung: .edit)
            return .failure(Refused(outcome: MCPAsking(onAsk: nil).refusal(missing, .wing, standing: standing, ask: nil)))
        }
        let read = MCPGrantAuthority.decideWing(standing, wingID: shelf.wingId, rung: .read)
        guard read.isAllowed else {
            try log(clientName, job.tool, "shelf", shelfID, shelf.name, allowed: false)
            return .failure(Refused(outcome: MCPAsking(onAsk: nil).refusal(read, .wing, standing: standing, ask: nil)))
        }
        let edit = MCPGrantAuthority.decideWing(standing, wingID: shelf.wingId, rung: .edit, consumes: true)
        guard case .allow = edit else {
            try log(clientName, job.tool, "shelf", shelfID, shelf.name, allowed: false)
            let ask = MCPAsk(clientName: clientName, scopeKind: .wing, scopeID: shelf.wingId, title: wingName,
                             rung: .edit, fence: nil)
            return .failure(Refused(outcome: MCPAsking(onAsk: hooks.onAsk)
                .refusal(edit, .wing, standing: standing, ask: ask)))
        }
        return try land(job, clientName: clientName, kind: "shelf", id: shelfID, title: shelf.name, spending: [],
                        act)
    }

    /// A shelf act's guard — the shelf resolved again inside the act's
    /// transaction (a shelf deleted since, or of a wing deleted since, is the
    /// one shape), then ITS WING decided at EDIT; a once wing grant spent
    /// here, atomic with the act.
    func guardShelfEdit(_ clientName: String, _ shelfID: String) -> Operations.WriteGuard {
        { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
            guard let shelf = try Queries.liveShelf(db, id: shelfID),
                  try Queries.mcpScopeTitle(db, kind: .wing, id: shelf.wingId, calendar: calendar) != nil
            else { throw Self.refused(MCPGrantAuthority.decide(standing, book: nil, rung: .edit), .wing) }
            let decision = MCPGrantAuthority.decideWing(standing, wingID: shelf.wingId, rung: .edit, consumes: true)
            guard case .allow(let grantID, let consumesOnce) = decision else { throw Self.refused(decision, .wing) }
            if consumesOnce, let grantID { try grants.consumeMCPOnceGrant(db, grantID) }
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
