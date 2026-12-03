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
}
