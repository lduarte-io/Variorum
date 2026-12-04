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

    /// Decided at edit on the book or the gathering once it is back — its own
    /// grant or its wing's (`delete_book`'s scopes).
    static let restoreBook = MCPToolDeclaration(
        name: "restore_book", rung: .edit, title: "Put a book back from the Trash",
        description: """
            Put a book or a gathering back from the Trash, as the author's Put Back does. book_id names \
            one deleted in the last \(TrashWindow.days) days, by you or by the author — an id you read \
            earlier or deleted yourself (nothing lists the Trash). A book comes back with its chapters \
            and its notes in it again — a book deleted together with its notes brings those notes back \
            from the Trash too, every one, including any you can't read — in its wing (Home, off its \
            shelf, if its wing is gone); a book that collects by a rule rings what it missed at its \
            Arrivals. Needs edit on it as it will be once back (a gathering: on it or its wing): one \
            you would not reach there, one deleted longer ago or deleted forever, the daily Journal \
            (only the author puts it back) and an id naming nothing all answer alike. One that is not \
            in the Trash says so. One undo for the author sends it back to the Trash where it stood, \
            with the notes it brought back. Returns JSON: book_id, restored, notes — the ids of its \
            notes you can read, the first 200 (a gathering holds none of its own) — note_count, how \
            many of those there are, and \(MCPWriteTools.beyondReachKey), which says, always in the \
            same words, that notes beyond your reach, if any, are not listed.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The deleted book or gathering."]),
            ]),
            "required": .array(["book_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing, .gathering])

    /// Decided at edit on the chapter's book (`delete_chapter`'s scopes).
    /// Chapters are never Trash items, so no window is promised.
    static let restoreChapter = MCPToolDeclaration(
        name: "restore_chapter", rung: .edit, title: "Restore a deleted chapter",
        description: """
            Restore a deleted chapter of a book, as the author's Restore Last Deleted Chapter does \
            for the newest one: section_id names any deleted chapter of a book that is not itself in \
            the Trash (put the book back first with restore_book), however long ago it was deleted — \
            chapters are not Trash items. The notes it held come back under it, except any re-filed \
            or taken out of the book since it was deleted: those stay where they are. Needs edit on \
            the book; a finished book refuses until it is reopened. A chapter that is not deleted \
            says so. One undo for the author deletes it again. Returns JSON: section_id, book_id, \
            restored.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "section_id": .object(["type": "string", "description": "The deleted chapter."]),
            ]),
            "required": .array(["section_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])
}
