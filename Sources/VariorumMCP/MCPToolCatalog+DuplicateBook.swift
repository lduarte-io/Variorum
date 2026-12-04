import Foundation
import MCP
import VariorumCore

/// **Her Duplicate Book… on the wire** — declared here, listed in
/// `MCPToolCatalog.writeNew`, handled by `MCPWriteTools+DuplicateBook`
/// (`notes/plans/vx-1168-execution-plan.md`, A-1168-8).
extension MCPToolCatalog {
    /// READ on the book and WRITE NEW on its wing. Listed under a book or a
    /// wing grant (`move_book_to_wing`'s posture): a client holding write new
    /// on a book alone is offered it, and its refusal raises the wing's ask.
    static let duplicateBook = MCPToolDeclaration(
        name: "duplicate_book", rung: .writeNew, title: "Duplicate a book",
        description: """
            Make a new book from a book, as the author's Duplicate Book does: book_id, and name — the \
            new book's name (a book you can read in that wing already wearing it refuses). The new \
            book is born in the same wing with the book's settings — its rule, outflow tags and how \
            it collects, its word target and note limit, its order, its date-stamped entries and its \
            chapters — and none of its state: open, not finished, sealed or owned, unshelved and \
            unstarred; the notes waiting at its Arrivals stay there. Plain (with_copies false, the \
            default), the new book holds the same notes as the book, every one in its place, chapter \
            and pin, so a note edited in either book is edited in both; a book that owns its notes \
            can't be duplicated this way. with_copies: true fills the new book with copies of the \
            notes you can read instead, each in its note's place, chapter and pin, every block with \
            every take, linked to the original block by block and as a version of it, wearing its \
            tags (no book takes a copy in by them); a note you can't read, or one shared with you \
            only per ask, is left out of the new book, neither copied nor in it. Needs read on the \
            book and write new on its wing. A gathering isn't duplicated: create_gathering with its \
            rule makes another. One undo for the author removes the new book and every copy. \
            Returns JSON: the new book's book_id, the source_book_id, its name, its wing_id and \
            with_copies; plain, note_ids — the notes it holds that you can read (the first \
            \(MCPWriteTools.duplicateBookListCap); note_count counts them all); with copies, copies — \
            each copy's note_id and the source_note_id it was copied from (the first \
            \(MCPWriteTools.duplicateBookListCap); copy_count counts them all); list_notes with the new \
            book_id lists its notes as the book shows them; and \
            \(MCPWriteTools.beyondReachKey), which says, always in the same words, that notes beyond \
            your reach, if any, are not listed (plain) or were not copied (with copies).
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book to duplicate (list_books gives ids)."]),
                "name": .object(["type": "string", "description": "The new book's name."]),
                "with_copies": .object([
                    "type": "boolean",
                    "description": "Fill the new book with copies of the notes you can read (default false: the same notes).",
                ]),
            ]),
            "required": .array(["book_id", "name"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])
}
