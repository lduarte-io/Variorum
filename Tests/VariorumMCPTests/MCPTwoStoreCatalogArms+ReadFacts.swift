import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for the facts `read_note` carries by asking and by its
// locks and seals (VX-1065, VX-146, VX-148; `notes/plans/vx-1169-execution-plan.md`): a
// readable note wearing each fact, and the same asks on hidden notes that wear them
// too — one shape, whatever is asked.

private func s(_ string: String) -> Value { .string(string) }

extension MCPTwoStoreCatalogServerTests {
    static let readFactsArms: [CatalogArm] = [
        CatalogArm(label: "read_note · a sealed note with a locked take, with ids", tool: "read_note") { w, _ in
            ["note_id": s(w.guarded), "with_ids": .bool(true)] },
        CatalogArm(label: "read_note · a sealed note with a locked take, ids_only", tool: "read_note") { w, _ in
            ["note_id": s(w.guarded), "ids_only": .bool(true)] },
        CatalogArm(label: "read_note · a hidden note whose take is locked, with ids", tool: "read_note") { w, _ in
            ["note_id": s(w.secretNote), "with_ids": .bool(true)] },
        CatalogArm(label: "read_note · a hidden sealed note, with ids", tool: "read_note") { w, _ in
            ["note_id": s(w.atticNote), "with_ids": .bool(true)] },
        CatalogArm(label: "read_note · a note with references, asked for", tool: "read_note") { w, _ in
            ["note_id": s(w.guarded), "with_references": .bool(true)] },
        CatalogArm(label: "read_note · a note with references, paged", tool: "read_note") { w, _ in
            ["note_id": s(w.guarded), "with_references": .bool(true), "limit": .int(1)] },
        CatalogArm(label: "read_note · a note without references, asked for", tool: "read_note") { w, _ in
            ["note_id": s(w.loose), "with_references": .bool(true)] },
        CatalogArm(label: "read_note · a hidden note with references, asked for", tool: "read_note") { w, _ in
            ["note_id": s(w.secretNote), "with_references": .bool(true)] },
        CatalogArm(label: "read_note · a Private member with references, asked for", tool: "read_note") { w, _ in
            ["note_id": s(w.privateShared), "with_references": .bool(true)] },
        CatalogArm(label: "read_note · a note with a deleted comment, asked for", tool: "read_note") { w, _ in
            ["note_id": s(w.guarded), "with_deleted_comments": .bool(true)] },
        CatalogArm(label: "read_note · a note with a deleted comment, paged", tool: "read_note") { w, _ in
            ["note_id": s(w.guarded), "with_deleted_comments": .bool(true), "limit": .int(1)] },
        CatalogArm(label: "read_note · a note without deleted comments, asked for", tool: "read_note") { w, _ in
            ["note_id": s(w.loose), "with_deleted_comments": .bool(true)] },
        CatalogArm(label: "read_note · a hidden note with a deleted comment, asked for", tool: "read_note") { w, _ in
            ["note_id": s(w.secretNote), "with_deleted_comments": .bool(true)] },
        CatalogArm(label: "read_note · the daily Journal's entry, every new ask", tool: "read_note") { w, _ in
            ["note_id": s(w.journalEntry), "with_deleted_comments": .bool(true), "with_references": .bool(true)] },
    ]
}
