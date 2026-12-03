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
extension MCPWriteTools {
    enum ShelvesJob: Sendable {
        /// `rename_wing`: the wing and its new name (prose her body strips).
        case renameWing(wingID: String, name: String)

        var tool: String {
            switch self {
            case .renameWing: MCPToolCatalog.renameWing.name
            }
        }

        /// A wing's name is a wing row's column — no take's text read,
        /// rewritten, copied, frozen or tombstoned.
        var flushesHerEditorFirst: Bool { false }

        /// How many U+0000 the act removes from the text it writes.
        var nullCharactersWritten: Int {
            switch self {
            case .renameWing(_, let name): MCPNullCharacters.count(name)
            }
        }
    }

    // MARK: - The wire's own sentences (the door's register; plain apostrophes)

    /// Home reached at edit on `rename_wing` (her op has no row to rename).
    static let homeKeepsItsNameWords =
        "Home is the library's built-in wing and keeps its name; every other wing can be renamed."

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
