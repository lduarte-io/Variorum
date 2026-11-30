import Foundation
import GRDB
import MCP
import VariorumCore

/// **`rename_tag` — a tag and its subtree renamed, at EDIT on the tag's whole
/// WING** (VX-1050 — the VX-1085 run, batch 6; her ruling at the Nov 24 sitting
/// on the parity audit's row 5, "c1 - ticket this, should be allowed" — the
/// shape put to her: the tag's act, Edit on the whole wing, the answer naming
/// nothing hidden).
///
/// **The act is the TAG's** (P-VX196-8's posture, read as the tag's): a tag is
/// one row however many notes wear it, so renaming it reaches every note and
/// block wearing it or a tag under it in its wing — hidden wearers included —
/// which is why the place decided is the WING, at EDIT (a note or book grant
/// can't reach a wing's vocabulary; the open book is a read). Her Settings ▸
/// Tags rename is the body (`Operations.renameTagForClient` → `writeTagRename`);
/// ONE client-named undo, compare-and-set on the name.
///
/// **The answer names nothing hidden**: the tag as asked, its path now, its id
/// and `changed` — never a wearer, never a count (R-825: the answer is a pure
/// function of the wing's vocabulary, which a wing grant reaches; no note's
/// existence rides it). `replace_tag` is the reach-only contrast: it swaps tags
/// on the notes the client can EDIT and counts only those.
///
/// The tag is read by its path among the LIVE tags of `wing_id` exactly
/// (`replace_tag`'s read); a path naming none there is said in words.
extension MCPWriteTools {
    /// `wing_id`, `tag` (a path, `#` tolerated — `replace_tag`'s parse) and
    /// `name` (ONE name: the tag's last part; U+0000 removed, as her body would).
    func parseRenameTag(_ args: [String: Value]) throws -> Job {
        guard let wingID = try optionalString(args, "wing_id") else {
            throw ArgumentFailure(message: "wing_id is required (\"\" is Home).")
        }
        let raw = try requiredText(args, "tag")
        let path = TagPath.segments(raw.hasPrefix("#") ? String(raw.dropFirst()) : raw).joined(separator: "/")
        guard !path.isEmpty else {
            throw ArgumentFailure(message: "tag must be a tag path \u{2014} names joined by /, e.g. \"percy/pt-en\".")
        }
        let name = try requiredText(args, "name")
        guard !StoredText.stripped(name).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ArgumentFailure(message: "name is required.")
        }
        guard !name.contains("/") else { throw ArgumentFailure(message: Self.renameNameWords) }
        return .renameTag(wingID: wingID, path: path, name: name)
    }

    // The sentences (PROVISIONAL, the run's bundle — her copy pass).
    static let renameNameWords =
        "name is the tag's new name \u{2014} one name, without \"/\": a rename changes only the last part of "
        + "its path (the tags under it move with it), never where it sits."

    static func noTagWords(_ path: String) -> String {
        "No tag \"\(path)\" in this wing \u{2014} a tag is named by its whole path (e.g. \"percy/pt-en\"), "
            + "as read_note's header and list_notes show it."
    }

    static func takenTagWords(_ path: String) -> String {
        "A tag \"\(path)\" already exists in this wing, so this tag can't take that name \u{2014} choose "
            + "another name, or rename that tag first."
    }

    func performRenameTag(
        wingID: String, path: String, name: String, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        let (standing, wingName, tagID) = try database.read { db in
            (try MCPGrantAuthority.standing(db, clientName: clientName),
             try Queries.mcpScopeTitle(db, kind: .wing, id: wingID, calendar: calendar),
             try String.fetchOne(
                db, sql: "SELECT id FROM tag WHERE path = ? AND wing_id = ? AND deleted_at IS NULL",
                arguments: [path, wingID]))
        }
        // The WING at EDIT first — an unreachable wing is the one shape, whatever
        // the path names; her ask raised on the wing.
        let decision = MCPGrantAuthority.decideWing(standing, wingID: wingID, rung: .edit, consumes: true)
        guard case .allow = decision else {
            try log(clientName, job.tool, "wing", wingID, wingName, allowed: false)
            let ask = wingName.map { MCPAsk(clientName: clientName, scopeKind: .wing, scopeID: wingID,
                                            title: $0, rung: .edit, fence: nil) }
            return .failure(Refused(outcome: MCPAsking(onAsk: hooks.onAsk)
                .refusal(decision, .wing, standing: standing, ask: ask)))
        }
        guard let tagID else {
            try log(clientName, job.tool, "wing", wingID, wingName, allowed: false)
            return .failure(Refused(outcome: Outcome(text: Self.noTagWords(path), isError: true)))
        }
        // R2-F4: the Activity line names the act's own tag (the one the answer
        // and receipt carry), not the pre-read's.
        return try land(job, clientName: clientName, kind: "tag", id: tagID, title: path, spending: [],
                        actsOn: { $0.answer["tag_id"] as? String }) {
            let rename: Operations.MCPTagRename
            do {
                // Fa-F3 (ladder round 1): the PATH is the act's object, resolved
                // again inside its own transaction — a rename of hers since the
                // read above never redirects this one onto a moved row.
                rename = try ops.renameTagForClient(
                    atPath: path, inWing: wingID, to: name,
                    undoLabel: Operations.MCPWriteAct.tagRename.undoLabel(client: clientName),
                    guardedBy: guardWingEdit(clientName, wingID))
            } catch OperationError.duplicateTagPath(let taken) {
                throw Refused(outcome: Outcome(text: Self.takenTagWords(taken), isError: true))
            } catch let missing as Operations.MCPTagPathMissing {
                throw Refused(outcome: Outcome(text: Self.noTagWords(missing.path), isError: true))
            }
            return (["wing_id": wingID, "tag_id": rename.tagID, "tag": path, "path": rename.toPath,
                     "changed": rename.changed],
                    rename.changed
                        ? MCPWriteReceipt(clientName: clientName, act: .tagRename, targetID: rename.tagID,
                                          targetTitle: rename.toPath, detail: rename.fromPath)
                        : nil)
        }
    }

    /// The rename's guard — the WING re-decided at EDIT inside the act's
    /// transaction; a once wing grant spent there, atomic with the act.
    func guardWingEdit(_ clientName: String, _ wingID: String) -> Operations.WriteGuard {
        { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
            let decision = MCPGrantAuthority.decideWing(standing, wingID: wingID, rung: .edit, consumes: true)
            guard case .allow(let grantID, let consumesOnce) = decision else { throw Self.refused(decision, .wing) }
            if consumesOnce, let grantID { try grants.consumeMCPOnceGrant(db, grantID) }
        }
    }
}
