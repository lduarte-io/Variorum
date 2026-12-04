import Foundation
import MCP
import VariorumCore

/// **Her Diverge for This Book on the wire** — declared here, listed in
/// `MCPToolCatalog.edit`, handled by `MCPWriteTools+Diverge`
/// (`notes/plans/vx-1168-execution-plan.md`, A-1168-9).
extension MCPToolCatalog {
    /// The book AND the note at edit — `remove_note_from_book`'s decision — so
    /// a book's own grant or its wing's lists it, as it lists that tool.
    static let divergeNoteForBook = MCPToolDeclaration(
        name: "diverge_note_for_book", rung: .edit, title: "Give one book its own copy of a note",
        description: """
            Give one book its own copy of a note, as the author's Diverge for This Book does: \
            book_id and note_id, a note in that book. The copy takes the note's exact place in the \
            book — its position, its chapter and its pin — and the note leaves that book only: it \
            stays, unchanged, in its other books and in the library, so the book's copy can change \
            on its own from now on. The copy is the note as it is now: every block with every take \
            (the chosen ones chosen), their comments and block names, linked to the original block \
            by block and as a version of it, so Compare lines the two up; in the copy every take \
            keeps its label — \(labelNotPrefixed). The note's tags, references and lenses do not \
            ride. Needs edit on the book and on the note. A finished or sealed book refuses; a \
            gathering holds no notes of its own; a note shared with you only per ask can't be \
            copied. One undo for the author puts the note back in its place and removes the copy. \
            Returns JSON: the copy's note_id, the source_note_id, the book_id, section_id when the \
            copy sits in a chapter, block_count and take_count (every take in its blocks' fans) and \
            \(MCPTextDigest.fanKey); read_note with ids_only gives the copy's blocks and takes. \
            \(fanDigestSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book (list_books gives ids)."]),
                "note_id": .object(["type": "string", "description": "The note to copy for that book, one of its notes."]),
            ]),
            "required": .array(["book_id", "note_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])
}
