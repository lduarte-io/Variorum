import Foundation
import MCP
import VariorumCore

/// **A book's settings and pins on the wire** — declared here, listed in
/// `MCPToolCatalog.edit`, handled by `MCPWriteTools+BookSettings`
/// (`notes/plans/vx-1168-execution-plan.md`, batch 1).
extension MCPToolCatalog {
    /// A note's word target (her word-count face's Set a word target…) and a
    /// book's Length & Extent (its word target and note cap). A note acts under
    /// every scope (`decide`), a book under its own grant or its wing's.
    static let setWordTarget = MCPToolDeclaration(
        name: "set_word_target", rung: .edit, title: "Set a word target",
        description: """
            Set a word target — how long something should get, shown to the author as progress, \
            never a limit on writing: note_id and words for a note, or book_id for a book with \
            words, max_notes or both (the author's Length & Extent). words is a whole number of 1 or \
            more, or null to clear it. On a book, max_notes is its note cap: once that many notes \
            are in it, adding another is refused, while the notes already in it stay even past a \
            lower cap; a value you leave out stays as it is, and both land together or not at all. \
            A sealed note, and a finished or sealed book, refuse; a gathering has no word target and \
            no note cap. Returns JSON with word_target (and for a book max_notes) as now stored — \
            null when none — and changed: false when nothing was different: nothing was written and \
            there is nothing to undo. One undo for the author puts the old values back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note (instead of book_id)."]),
                "book_id": .object(["type": "string",
                                    "description": "The book (instead of note_id; list_books gives ids)."]),
                "words": .object([
                    "type": ["integer", "null"], "minimum": 1,
                    "description": "The word target: 1 or more, or null to clear it.",
                ]),
                "max_notes": .object([
                    "type": ["integer", "null"], "minimum": 1,
                    "description": "A book's note cap: 1 or more, or null to clear it (with book_id only).",
                ]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her Pin to Top / Unpin on a book's note rows — a book's order, decided
    /// as `move_note_in_book` decides it (the book AND the note at edit).
    static let pinNoteInBook = MCPToolDeclaration(
        name: "pin_note_in_book", rung: .edit, title: "Pin a note in a book",
        description: """
            Pin a note to the top of one book, as the author's Pin to Top does: book_id, note_id, \
            and pinned — true pins it (the default), false unpins it. Pinned notes sit above the \
            rest of the book, within their chapter, ordered among themselves by the book's own \
            order; list_notes with the book's id marks each with pinned: true. The pin belongs to \
            that book alone: the note itself and its other books are untouched. A finished or \
            sealed book's order is frozen until the author reopens it, and a gathering holds no \
            notes of its own to pin. Returns JSON with pinned and changed — false when it already \
            was as asked: nothing was written and there is nothing to undo. One undo for the author \
            puts it back as it was, in its place among the pins.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book (list_books gives ids)."]),
                "note_id": .object(["type": "string", "description": "The note to pin or unpin, one of the book's."]),
                "pinned": .object(["type": "boolean",
                                   "description": "true pins it (the default); false unpins it."]),
            ]),
            "required": .array(["book_id", "note_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])
}
