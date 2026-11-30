import Dependencies
import Foundation
import GRDB

// THE MCP DOOR's TAG RENAME (VX-1050 — the VX-1085 run, batch 6; her ruling at
// the Nov 24 sitting on the parity audit's row 5, "c1 - ticket this, should be
// allowed", the shape put to her: the TAG's act, EDIT on its whole wing, the
// answer naming nothing hidden). Like every act the door takes, an ORDINARY
// OPERATION: her Settings ▸ Tags rename (`writeTagRename` — the tag's name and
// its whole live subtree's materialized paths, in its wing), run inside ONE
// transaction behind the caller's `WriteGuard`, plus the one thing every MCP
// write carries (P-13nb-U2-4): a structural-undo entry NAMED FOR THE CLIENT.
// Her own rename door registers none, so the MCP road wraps it
// (`move_note_to_wing`'s and the star's precedent).
//
// The rename is the TAG's: it reaches every note and block that wears the tag
// or one under it — hidden wearers included, since a tag is one row however
// many notes wear it (P-VX196-8's "the act is the book's" posture, read as the
// tag's). Nothing about any wearer is read or answered here. Renaming is no
// applying act: no book hears it (rules and outflows hold tag IDS).
//
// THE UNDO STORY: each half is COMPARE-AND-SET on the tag's NAME — it writes
// only while the tag is live and still reads the name its partner left — and is
// QUIET otherwise (VX-276: her own rename since is hers; the entry retires). A
// half through her body keeps her refusals: a live same-path twin since
// (`duplicateTagPath`) refuses and KEEPS the entry (resolvable — rename the
// twin, then undo). The subtree's paths follow by her body's own prefix swap.
extension Operations {
    /// What `renameTagForClient` did.
    public struct MCPTagRename: Equatable, Sendable {
        public let tagID: String
        public let fromPath: String
        public let toPath: String
        /// False when the tag's name already was the one asked: nothing was
        /// written, no undo entry (VX-362's `apply_tag` shape).
        public let changed: Bool
    }

    /// **`rename_tag`'s act — her Settings ▸ Tags rename.** The caller's guard
    /// FIRST inside the act's own transaction (the server's decision re-made on
    /// the act's own facts, any once grant stamped there — AF-10 (a)); then her
    /// body (`writeTagRename`: U+0000 removed — VX-357 —, a blank name or one
    /// holding "/" refused `invalidTagName`, a live same-path twin in the wing
    /// `duplicateTagPath`, the subtree's paths rewritten in one statement). ONE
    /// entry, `undoLabel`, compare-and-set on the name both ways.
    @discardableResult
    public func renameTagForClient(
        _ tagID: String, to newName: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPTagRename {
        let stored = StoredText.stripped(newName)  // VX-357
        let (before, after) = try database.write { db in
            try guardian?(db)
            return try writeTagRename(db, tagID, newName: stored)
        }
        return registerTagRename(tagID, before: before, after: after, undoLabel: undoLabel)
    }

    /// **The tag a rename names was not at its PATH when the act ran** (ladder
    /// round 1, Fa-F3): no live tag of the wing holds that path inside the
    /// act's own transaction — her rename or delete landed after the wire read
    /// it. Nothing was written. The wire says it in `rename_tag`'s no-tag words.
    public struct MCPTagPathMissing: Error, Equatable, Sendable {
        public let path: String
    }

    /// **`rename_tag`'s act, PATH-addressed** (ladder round 1, Fa-F3 — the
    /// `edit_take` letter: the act's object resolved inside its own
    /// transaction). The caller's guard FIRST; then the tag the path names among
    /// the wing's live tags (the wing id EXACT — `replace_tag`'s read,
    /// P-1085-B6-11), read in that same transaction, so the act renames the tag
    /// that holds the asked path when it runs — never a row her rename moved
    /// off it since the wire's read (`MCPTagPathMissing` when none does); then
    /// `renameTagForClient`'s body and entry exactly.
    @discardableResult
    public func renameTagForClient(
        atPath path: String, inWing wingID: String, to newName: String, undoLabel: String,
        guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPTagRename {
        let stored = StoredText.stripped(newName)  // VX-357
        let (tagID, before, after) = try database.write { db in
            try guardian?(db)
            guard let tagID = try String.fetchOne(
                db, sql: "SELECT id FROM tag WHERE path = ? AND wing_id = ? AND deleted_at IS NULL",
                arguments: [path, wingID])
            else { throw MCPTagPathMissing(path: path) }
            let (before, after) = try writeTagRename(db, tagID, newName: stored)
            return (tagID, before, after)
        }
        return registerTagRename(tagID, before: before, after: after, undoLabel: undoLabel)
    }

    /// The rename's answer and its ONE client-named entry (both forms' tail).
    private func registerTagRename(_ tagID: String, before: Tag, after: Tag, undoLabel: String) -> MCPTagRename {
        let rename = MCPTagRename(
            tagID: tagID, fromPath: before.path, toPath: after.path, changed: before.name != after.name)
        guard rename.changed else { return rename }
        let oldName = before.name, newName = after.name
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayTagRename(tagID, from: newName, to: oldName) },
            redo: { try $0.replayTagRename(tagID, from: oldName, to: newName) })
        return rename
    }

    /// Both halves of the rename entry, COMPARE-AND-SET on the name: `to` is
    /// written through her body only while the tag is live and still named
    /// `from` — quiet otherwise. Her body's refusals throw and keep the entry.
    @discardableResult
    func replayTagRename(_ tagID: String, from: String, to name: String) throws -> Bool {
        try database.write { db in
            guard let tag = try Tag.fetchOne(db, key: tagID), tag.deletedAt == nil, tag.name == from
            else { return false }
            _ = try writeTagRename(db, tagID, newName: name)
            return true
        }
    }
}
