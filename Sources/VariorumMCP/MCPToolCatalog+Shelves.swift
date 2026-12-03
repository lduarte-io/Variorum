import Foundation
import MCP
import VariorumCore

/// **The Bookcase's furniture on the wire** — declared here, listed in
/// `MCPToolCatalog.edit`, handled by `MCPWriteTools+Shelves`
/// (`notes/plans/vx-1168-execution-plan.md`).
extension MCPToolCatalog {
    /// Her Rename Wing… in the wing switcher — decided on the wing at edit
    /// (`rename_tag`'s decision), so only a wing grant lists it.
    static let renameWing = MCPToolDeclaration(
        name: "rename_wing", rung: .edit, title: "Rename a wing",
        description: """
            Rename a wing, as the author's Rename Wing… in the wing switcher does: wing_id (list_wings \
            gives the wings shared with you) and name, its new name. A wing is one of the library's \
            separate rooms; renaming it changes its name and nothing inside it. Home is the built-in \
            wing and keeps its name. Two wings may share a name. It needs edit on the whole wing. \
            Returns JSON with wing_id, name (as now stored) and changed — false when it already had \
            that name: nothing was written and there is nothing to undo. One undo for the author \
            puts the old name back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "wing_id": .object(["type": "string", "description": "The wing (list_wings gives ids)."]),
                "name": .object(["type": "string", "description": "The wing's new name."]),
            ]),
            "required": .array(["wing_id", "name"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    /// Her Move to Shelf ▸ on a book's or gathering's Bookcase row — decided
    /// at edit on that place, its own grant or its wing's (`onBookOrGathering`).
    static let setBookShelf = MCPToolDeclaration(
        name: "set_book_shelf", rung: .edit, title: "Put a book on a shelf",
        description: """
            Put a book or a gathering on one of its wing's shelves, or take it off, as the author's \
            Move to Shelf on the Bookcase does: book_id (list_books gives ids) and shelf_id — a shelf \
            of the book's own wing, or null to leave it unshelved. list_books says shelf_id and shelf \
            (the shelf's name) on a book or gathering that sits on one. It arrives at the end of that \
            shelf; where it sits changes nothing inside it, so a finished or sealed book moves too. A \
            shelf_id that is not a shelf of the book's wing is refused. Returns JSON with book_id, \
            shelf_id (null: unshelved) and changed — false when it already sat there: nothing was \
            written and there is nothing to undo. One undo for the author puts it back where it was, \
            in its place on its shelf.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book or gathering (list_books gives ids)."]),
                "shelf_id": .object([
                    "type": ["string", "null"],
                    "description": "A shelf of the book's own wing, or null to leave it unshelved.",
                ]),
            ]),
            "required": .array(["book_id", "shelf_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing, .gathering])
}
