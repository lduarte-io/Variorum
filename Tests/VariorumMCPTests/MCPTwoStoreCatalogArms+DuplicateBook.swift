import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for `duplicate_book` (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-8, R-1168-2) — the two-store rule on the act: the Studio book
// duplicated plain (in A its Private member rides, unlisted) and the client's
// listing of that duplicate; duplicated with copies (in A its Private member is
// left out, and the answer's sentence is the same whether or not it was);
// toward a name a hidden Studio book wears and one a readable book wears; the
// wing's refusal on a Home book the client reads under a book grant alone; the
// gathering sentence; and the one not-shared shape on a hidden owned book, a
// hidden Private book, a hidden wing's book and the daily Journal. Walked last:
// no answer here names a row the earlier arms forked between the stores.

private func s(_ string: String) -> Value { .string(string) }

extension MCPTwoStoreCatalogServerTests {
    static let duplicateBookArms: [CatalogArm] = [
        CatalogArm(label: "duplicate_book · the Studio book (a Private member rides)", tool: "duplicate_book",
                   args: { w, _ in ["book_id": s(w.duplicable), "name": s("Duplicated")] },
                   capture: { ["plainDuplicate": $0["book_id"] as? String ?? ""] }),
        CatalogArm(label: "list_notes · the plain duplicate (its Private member rides, unlisted)", tool: "list_notes") { _, c in
            ["book_id": s(c["plainDuplicate"] ?? "")] },
        CatalogArm(label: "duplicate_book · with copies (a Private member is left out)", tool: "duplicate_book") { w, _ in
            ["book_id": s(w.duplicable), "name": s("Copied"), "with_copies": .bool(true)] },
        CatalogArm(label: "duplicate_book · toward a name a hidden book wears", tool: "duplicate_book") { w, _ in
            ["book_id": s(w.duplicable), "name": s("Twin duplicate")] },
        CatalogArm(label: "duplicate_book · toward a name a readable book wears", tool: "duplicate_book") { w, _ in
            ["book_id": s(w.duplicable), "name": s("Duplicable"), "with_copies": .bool(true)] },
        CatalogArm(label: "duplicate_book · the shared book (no write new on Home)", tool: "duplicate_book") { w, _ in
            ["book_id": s(w.shared), "name": s("Shared again"), "with_copies": .bool(true)] },
        CatalogArm(label: "duplicate_book · the gathering", tool: "duplicate_book") { w, _ in
            ["book_id": s(w.gathering), "name": s("Gathered again")] },
        CatalogArm(label: "duplicate_book · a hidden owned book", tool: "duplicate_book") { w, _ in
            ["book_id": s(w.vault), "name": s("Vault again")] },
        CatalogArm(label: "duplicate_book · a hidden Private book", tool: "duplicate_book") { w, _ in
            ["book_id": s(w.diary), "name": s("Diary again"), "with_copies": .bool(true)] },
        CatalogArm(label: "duplicate_book · a hidden wing's book", tool: "duplicate_book") { w, _ in
            ["book_id": s(w.atticBook), "name": s("Attic again")] },
        CatalogArm(label: "duplicate_book · the daily Journal", tool: "duplicate_book") { w, _ in
            ["book_id": s(w.journalBook), "name": s("Journal again"), "with_copies": .bool(true)] },
    ]
}
