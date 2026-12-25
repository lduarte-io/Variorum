import Foundation
import MCP
import VariorumCore

/// **What waits at a book's Arrivals** — declared here, listed in
/// `MCPToolCatalog.read`, handled by `MCPReadTools.listArrivals`.
extension MCPToolCatalog {
    /// Her Arrivals review's rows, read — decided on the book as
    /// `list_notes(book_id:)` decides it. Its scopes are the proposal's: only a
    /// book, a wing or the open book ever reaches a book, so a client holding a
    /// note or a gathering alone is never offered it.
    static let listArrivals = MCPToolDeclaration(
        name: "list_arrivals", rung: .read, title: "List a book's Arrivals",
        description: """
            What waits at a book's Arrivals: notes that matched its rule, were proposed to it or came \
            back to it, and are not in the book until the author adds them. book_id (list_books gives \
            ids). Returns JSON: arrivals — the waiting notes you can read (sharing the book alone does \
            not share a note that only waits there), in the order they came to the book — each with \
            its note_id (read_note reads it), title, waiting_since (a note that was in the book and was \
            sent back to waiting keeps its place, and this says when it was sent back), archived: true \
            when the note is archived (absent otherwise) and why, what brought it (absent when there is \
            none to give): kind — "proposed"; "tagged" or "starred" (the act matched the book's rule); \
            "rule_edit" (it matched when the rule changed); "backfill" (it matched when the book was \
            made); "catchup" (it matched while the book was not collecting — after says what the book \
            came back from: "restore", "reopen", "unarchive" or "unseal"); "owned_elsewhere" (it is in \
            another book you can read, and one of the two books owns its notes, so it can't be in \
            both); "journal_filing" (a day's entry filed here that waits for that same reason); \
            "wing_mend" (it moved to another wing with another book you can read) — client (the AI \
            client whose act it was), reason (that client's own words) and tag (the tag's path, given \
            while the note still wears the tag or the book's rule names it; with tag_deleted: true, the \
            path it had before the author deleted it). waiting_count is how many of the waiting notes \
            you can read, on every page, and beyond_reach says the list holds only those. Paged — pass \
            next_cursor back as cursor; once its note no longer waits, list again from the start. \
            Only the author adds a waiting note to the book or dismisses it; propose_notes_to_book \
            is how a client suggests one. A gathering has no Arrivals.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book (list_books gives ids)."]),
                "cursor": .object(["type": "string", "description": "next_cursor from the previous page."]),
                "limit": .object(["type": "integer", "minimum": 1, "maximum": 200,
                                  "description": "Page size (default 50)."]),
            ]),
            "required": .array(["book_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])
}
