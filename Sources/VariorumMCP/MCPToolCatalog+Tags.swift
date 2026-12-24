import Foundation
import MCP
import VariorumCore

/// **The tags the notes in reach wear** — declared here, listed in
/// `MCPToolCatalog.read`, handled by `MCPReadTools.listTags`.
extension MCPToolCatalog {
    /// Its scopes are `list_notes`': any grant can reach a note, and a note can wear
    /// a tag.
    static let listTags = MCPToolDeclaration(
        name: "list_tags", rung: .read, title: "List tags",
        description: """
            The tags worn by the notes you can read, on the note itself or on one of its blocks — \
            never the wing's whole vocabulary: a tag no note you can read wears is not here. With \
            wing_id (list_wings gives them; list_notes gives each note's): that wing's tags; without \
            it, those of every wing you can read a note in. A tag counts only on notes of its own \
            wing. Returns JSON: tags — each with its tag_id, tag (its path, e.g. "percy/pt-en"), \
            wing_id and notes, how many notes you can read wear exactly this tag — wing by wing in \
            the order list_wings gives them, then by path. \
            list_notes takes a path as tag and matches the tags under it too, so its listing can be \
            longer than notes; archived notes count here, and list_notes lists them with \
            include_archived: true. search takes a path as #path, and apply_tag, remove_tag, \
            replace_tag and rename_tag take it as tag. beyond_reach says the list holds only tags \
            worn in your reach. Paged — pass next_cursor back as cursor; once nothing you can read \
            wears its tag, list again from the start.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "wing_id": .object(["type": "string",
                                    "description": "Only this wing's tags (\"\" is Home; list_wings gives ids)."]),
                "cursor": .object(["type": "string", "description": "next_cursor from the previous page."]),
                "limit": .object(["type": "integer", "minimum": 1, "maximum": 200,
                                  "description": "Page size (default 200)."]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)
}
