import Foundation
import MCP
import VariorumCore

/// **The Bookcase's furniture on the wire** — declared here; `list_shelves`
/// listed in `MCPToolCatalog.read` and handled by `MCPReadTools`, the acts
/// listed in `MCPToolCatalog.edit` and handled by `MCPWriteTools+Shelves`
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
            of the book's own wing (list_shelves gives a wing's shelves), or null to leave it \
            unshelved. list_books says shelf_id and shelf (the shelf's name) on a book or gathering \
            that sits on one. It arrives at the end of that \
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
                    "description": "A shelf of the book's own wing (list_shelves gives them), or null to leave it unshelved.",
                ]),
            ]),
            "required": .array(["book_id", "shelf_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing, .gathering])

    // MARK: - The shelf family

    /// The Bookcase strip's shelves of one wing — decided on the wing at read
    /// exactly as `list_notes(wing_id:)` decides it.
    static let listShelves = MCPToolDeclaration(
        name: "list_shelves", rung: .read, title: "List a wing's shelves",
        description: """
            List a wing's shelves, in the order the author's Bookcase strip shows them: wing_id \
            (list_wings gives the wings shared with you; "" is Home). A shelf groups books and \
            gatherings on the Bookcase; it holds no notes of its own and changes nothing inside a \
            book. Returns JSON with shelves, each with shelf_id, name and glyph (the one character \
            shown before its name — absent when it has none). list_books says shelf_id on each \
            book or gathering that sits on a shelf, and set_book_shelf puts one on a shelf or takes \
            it off. create_shelf, rename_shelf, set_shelf_glyph, move_shelf and delete_shelf change \
            the shelves themselves, with edit on the whole wing.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "wing_id": .object(["type": "string", "description": "The wing (list_wings gives ids; \"\" is Home)."]),
            ]),
            "required": .array(["wing_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    /// Her New Shelf — decided on the wing at edit (`rename_wing`'s decision).
    static let createShelf = MCPToolDeclaration(
        name: "create_shelf", rung: .edit, title: "Make a shelf",
        description: """
            Make a new shelf at the end of a wing's Bookcase strip, as the author's New Shelf does: \
            wing_id (list_wings gives the wings shared with you; "" is Home), name, and optionally \
            glyph — one character shown before the name, never an emoji. Two shelves may share a \
            name. A glyph that is not one character, or is an emoji, is refused and nothing is \
            made. It needs edit on the whole wing. Returns JSON with shelf_id, wing_id, name (as \
            stored) and glyph (absent when none). One undo for the author removes the shelf again \
            while it is as you made it.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "wing_id": .object(["type": "string", "description": "The wing (list_wings gives ids; \"\" is Home)."]),
                "name": .object(["type": "string", "description": "The shelf's name."]),
                "glyph": .object([
                    "type": ["string", "null"],
                    "description": "One character shown before the name, never an emoji (absent or null: none).",
                ]),
            ]),
            "required": .array(["wing_id", "name"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    /// Her Rename… on a shelf — decided on the shelf's wing at edit.
    static let renameShelf = MCPToolDeclaration(
        name: "rename_shelf", rung: .edit, title: "Rename a shelf",
        description: """
            Rename a shelf, as the author's Rename… on a Bookcase shelf does: shelf_id (list_shelves \
            gives a wing's shelves) and name, its new name. Renaming a shelf changes nothing on it; \
            two shelves may share a name, and the Welcome shelf renames like any other. It needs \
            edit on the whole wing the shelf belongs to. Returns JSON with shelf_id, name (as now \
            stored) and changed — false when it already had that name: nothing was written and \
            there is nothing to undo. One undo for the author puts the old name back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "shelf_id": .object(["type": "string", "description": "The shelf (list_shelves gives ids)."]),
                "name": .object(["type": "string", "description": "The shelf's new name."]),
            ]),
            "required": .array(["shelf_id", "name"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    /// Her Set Glyph… on a shelf — decided on the shelf's wing at edit.
    static let setShelfGlyph = MCPToolDeclaration(
        name: "set_shelf_glyph", rung: .edit, title: "Set a shelf's glyph",
        description: """
            Set or clear a shelf's glyph — the one character the Bookcase shows before its name — \
            as the author's Set Glyph… does: shelf_id (list_shelves gives a wing's shelves) and \
            glyph, one character that is not an emoji, or null to clear it. Anything else is \
            refused. It needs edit on the whole wing the shelf belongs to. Returns JSON with \
            shelf_id, glyph (null when none) and changed — false when it already was that: nothing \
            was written and there is nothing to undo. One undo for the author puts the earlier glyph \
            back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "shelf_id": .object(["type": "string", "description": "The shelf (list_shelves gives ids)."]),
                "glyph": .object([
                    "type": ["string", "null"],
                    "description": "One character that is not an emoji, or null to clear the glyph.",
                ]),
            ]),
            "required": .array(["shelf_id", "glyph"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    /// Her drag of a shelf's name, Move to Start, Move to End — decided on
    /// the shelf's wing at edit; `move_chapter`'s grammar.
    static let moveShelf = MCPToolDeclaration(
        name: "move_shelf", rung: .edit, title: "Move a shelf",
        description: """
            Move a shelf to a new place in its wing's Bookcase strip, as the author's drag of its \
            name, Move to Start or Move to End does: shelf_id (list_shelves gives a wing's shelves in \
            order) and exactly one of after_shelf_id or before_shelf_id (another shelf of the same \
            wing) or at, "start" or "end". Moving a shelf changes nothing on it. It needs edit on the \
            whole wing the shelf belongs to. Returns JSON with shelf_id, wing_id and changed — \
            false when it already stood there: nothing was written and there is nothing to undo. \
            One undo for the author puts it back where it stood.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "shelf_id": .object(["type": "string", "description": "The shelf to move (list_shelves gives ids)."]),
                "after_shelf_id": .object(["type": "string", "description": "Place it right after this shelf."]),
                "before_shelf_id": .object(["type": "string", "description": "Place it right before this shelf."]),
                "at": .object(["type": "string", "enum": ["start", "end"], "description": "Place it first or last."]),
            ]),
            "required": .array(["shelf_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    /// Her Delete Shelf… — decided on the shelf's wing at edit; the shelf
    /// alone goes.
    static let deleteShelf = MCPToolDeclaration(
        name: "delete_shelf", rung: .edit, title: "Delete a shelf",
        description: """
            Delete a shelf, as the author's Delete Shelf… does: shelf_id (list_shelves gives a \
            wing's shelves). Only the shelf goes: every book and gathering on it stays exactly as it \
            is and is unshelved from then on — none is deleted, changed or moved to another wing. \
            It needs edit on the whole wing the shelf belongs to. Returns JSON with shelf_id, \
            wing_id and deleted. One undo for the author brings the shelf back, and the books that \
            were on it and have not been moved since are on it again.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "shelf_id": .object(["type": "string", "description": "The shelf (list_shelves gives ids)."]),
            ]),
            "required": .array(["shelf_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])
}
