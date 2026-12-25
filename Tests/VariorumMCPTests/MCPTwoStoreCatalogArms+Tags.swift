import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for `list_tags` (`notes/plans/vx-1169-execution-plan.md`). In A a
// Private member of the shared book, a hidden note's BLOCK, a Private Studio note and a
// note waiting beyond reach wear tags readable notes wear too (a count each would raise),
// #secret-topic is worn only beyond reach, and the hidden wing's note wears its own
// #attic-topic: each uncounted or absent, never hinted.

private func s(_ string: String) -> Value { .string(string) }

private func tagCursor(_ tagID: String) -> String { Data("t\n0\n\(tagID)".utf8).base64EncodedString() }

extension MCPTwoStoreCatalogServerTests {
    static let tagsArms: [CatalogArm] = [
        CatalogArm(label: "list_tags (hidden notes wear the same tags, and one of their own)", tool: "list_tags") { _, _ in [:] },
        CatalogArm(label: "list_tags · paged", tool: "list_tags", args: { _, _ in ["limit": .int(1)] },
                   capture: { ["tagsCursor": $0["next_cursor"] as? String ?? ""] }),
        CatalogArm(label: "list_tags · resumed from its cursor", tool: "list_tags") { _, c in
            ["limit": .int(1), "cursor": s(c["tagsCursor"] ?? "")] },
        CatalogArm(label: "list_tags · from a cursor naming a tag only a hidden note wears", tool: "list_tags") { w, _ in
            ["cursor": s(tagCursor(w.secretTopic))] },
        CatalogArm(label: "list_tags · from a cursor naming a hidden wing's tag", tool: "list_tags") { w, _ in
            ["cursor": s(tagCursor(w.atticTopic))] },
        CatalogArm(label: "list_tags · from a cursor naming no tag", tool: "list_tags") { _, _ in
            ["cursor": s(tagCursor("ffffffff-ffff-4fff-bfff-ffffffffffff"))] },
        CatalogArm(label: "list_tags · the Studio wing (a Private note wears #idea)", tool: "list_tags") { w, _ in
            ["wing_id": s(w.studio)] },
        CatalogArm(label: "list_tags · Home (no wing grant)", tool: "list_tags") { _, _ in ["wing_id": s("")] },
        CatalogArm(label: "list_tags · a hidden wing", tool: "list_tags") { w, _ in ["wing_id": s(w.attic)] },
        CatalogArm(label: "list_tags · a wing naming nothing", tool: "list_tags") { _, _ in ["wing_id": s("no-such-wing")] },
    ]
}
