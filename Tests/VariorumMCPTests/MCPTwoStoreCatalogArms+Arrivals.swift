import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for `list_arrivals` (`notes/plans/vx-1169-execution-plan.md`): a
// book where a hidden note rang first and readable ones after it — listed, paged,
// resumed, and resumed from a cursor naming the hidden waiter —, a readable waiter whose
// cause speaks of a hidden owned book, one at an owned book whose cause speaks of a hidden
// plain one, beside one rung by a tag it has lost and only a hidden note wears, and the books
// that answer the one shape.

private func s(_ string: String) -> Value { .string(string) }

private func waitingCursor(_ noteID: String) -> String {
    Data("w\n0\n\(noteID)".utf8).base64EncodedString()
}

extension MCPTwoStoreCatalogServerTests {
    static let arrivalsArms: [CatalogArm] = [
        CatalogArm(label: "list_arrivals · Traveler (a hidden note rang first; a hidden book owns a readable waiter)",
                   tool: "list_arrivals") { w, _ in ["book_id": s(w.traveler)] },
        CatalogArm(label: "list_arrivals · Traveler, paged", tool: "list_arrivals",
                   args: { w, _ in ["book_id": s(w.traveler), "limit": .int(1)] },
                   capture: { ["arrivalsCursor": $0["next_cursor"] as? String ?? ""] }),
        CatalogArm(label: "list_arrivals · Traveler, resumed from its cursor", tool: "list_arrivals") { w, c in
            ["book_id": s(w.traveler), "limit": .int(1), "cursor": s(c["arrivalsCursor"] ?? "")] },
        CatalogArm(label: "list_arrivals · Traveler, from a cursor naming its hidden waiter", tool: "list_arrivals") { w, _ in
            ["book_id": s(w.traveler), "cursor": s(waitingCursor(w.hiddenWaiter))] },
        CatalogArm(label: "list_arrivals · Traveler, from a cursor naming no note", tool: "list_arrivals") { w, _ in
            ["book_id": s(w.traveler), "cursor": s(waitingCursor("ffffffff-ffff-4fff-bfff-ffffffffffff"))] },
        CatalogArm(label: "list_arrivals · an owned book (a hidden plain book holds one waiter, a hidden note wears another's lost tag)",
                   tool: "list_arrivals") { w, _ in ["book_id": s(w.claimBook)] },
        CatalogArm(label: "list_arrivals · the shared book (nothing waits)", tool: "list_arrivals") { w, _ in
            ["book_id": s(w.shared)] },
        CatalogArm(label: "list_arrivals · a readable gathering", tool: "list_arrivals") { w, _ in
            ["book_id": s(w.gathering)] },
        CatalogArm(label: "list_arrivals · a hidden owned book", tool: "list_arrivals") { w, _ in ["book_id": s(w.vault)] },
        CatalogArm(label: "list_arrivals · a hidden Private book", tool: "list_arrivals") { w, _ in ["book_id": s(w.diary)] },
        CatalogArm(label: "list_arrivals · the daily Journal", tool: "list_arrivals") { w, _ in ["book_id": s(w.journalBook)] },
        CatalogArm(label: "list_arrivals · a hidden wing's book", tool: "list_arrivals") { w, _ in ["book_id": s(w.atticBook)] },
        CatalogArm(label: "list_arrivals · an id naming nothing", tool: "list_arrivals") { _, _ in
            ["book_id": s("00000000-0000-4000-8000-00000000dead")] },
    ]

    /// Walked after the proposals and the shared book's new rule (`proposeArms`), which
    /// rings a hidden note in A alone.
    static let arrivalsAfterProposingArms: [CatalogArm] = [
        CatalogArm(label: "list_arrivals · the capped book, after the proposals", tool: "list_arrivals") { w, _ in
            ["book_id": s(w.capped)] },
        CatalogArm(label: "list_arrivals · the shared book, after a rule that rang a hidden note", tool: "list_arrivals") { w, _ in
            ["book_id": s(w.shared)] },
    ]
}
