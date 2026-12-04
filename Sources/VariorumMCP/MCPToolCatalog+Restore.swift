import Foundation
import MCP
import VariorumCore

/// **The Trash's Put Back on the wire** — declared here, listed in
/// `MCPToolCatalog.edit`, handled by `MCPWriteTools+Restore`
/// (`notes/plans/vx-1168-execution-plan.md`, A-1168-10).
extension MCPToolCatalog {
    /// Decided at edit on the note once it is back, so any grant that would
    /// reach it there lists the tool — a note, a book, a gathering or a wing
    /// (`delete_note`'s scopes).
    static let restoreNote = MCPToolDeclaration(
        name: "restore_note", rung: .edit, title: "Put a note back from the Trash",
        description: """
            Put a note back from the Trash, as the author's Put Back does. note_id names a note \
            deleted in the last \(TrashWindow.days) days, by you or by the author — an id you read \
            earlier or deleted yourself (nothing lists the Trash). It comes back whole, with its saved \
            versions, into the books it was in that are still there, in its wing (Home if its wing is \
            gone). Needs edit on the note as it will be once back: a note you would not reach there, \
            one deleted longer ago or deleted forever, and an id naming nothing all answer alike. A \
            note that is not in the Trash says so. One undo for the author sends it back to the \
            Trash where it stood. Returns JSON: note_id, restored, in_books — each book you can read \
            that it is back in (book_id, name), [] when none — and \(MCPWriteTools.beyondReachKey), \
            which says, always in the same words, that books beyond your reach, if any, are not listed.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The deleted note."]),
            ]),
            "required": .array(["note_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)
}
