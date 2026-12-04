import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for `diverge_note_for_book` (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-9) — the two-store rule on the act: the cap member diverged in Capped
// (a Private member fills it in A; in B the tail added a readable one), the copy
// diverged again, and the cap member once more — out of Capped now, so beyond
// reach; one sentence for a note that is not in the book and for the gathering;
// the rung too low on a note held at read; and the one not-shared shape on a
// hidden member of the shared book, the daily Journal's entry, a hidden wing's
// note, a hidden owned book and a hidden Private book — each answer
// byte-identical with and without the hidden things. Walked after the shelves'
// arms: no answer here carries a wing's name, and none reads a row the earlier
// arms forked between the stores (the answer names the copy, its source, the
// book and its counts, never the book's other members).

private func s(_ string: String) -> Value { .string(string) }

extension MCPTwoStoreCatalogServerTests {
    static let divergeArms: [CatalogArm] = [
        CatalogArm(label: "diverge_note_for_book · cap member in Capped (a Private member beside it)",
                   tool: "diverge_note_for_book",
                   args: { w, _ in ["book_id": s(w.capped), "note_id": s(w.capMember)] },
                   capture: { ["capCopy": $0["note_id"] as? String ?? ""] }),
        CatalogArm(label: "diverge_note_for_book · the copy in Capped, diverged again", tool: "diverge_note_for_book") { w, c in
            ["book_id": s(w.capped), "note_id": s(c["capCopy"] ?? "")] },
        CatalogArm(label: "diverge_note_for_book · cap member again (out of Capped: beyond reach)",
                   tool: "diverge_note_for_book") { w, _ in ["book_id": s(w.capped), "note_id": s(w.capMember)] },
        CatalogArm(label: "diverge_note_for_book · a note that is not in the book", tool: "diverge_note_for_book") { w, _ in
            ["book_id": s(w.capped), "note_id": s(w.seed)] },
        CatalogArm(label: "diverge_note_for_book · a note held at read", tool: "diverge_note_for_book") { w, _ in
            ["book_id": s(w.capped), "note_id": s(w.empty)] },
        CatalogArm(label: "diverge_note_for_book · the gathering", tool: "diverge_note_for_book") { w, _ in
            ["book_id": s(w.gathering), "note_id": s(w.seed)] },
        CatalogArm(label: "diverge_note_for_book · a hidden member of the shared book", tool: "diverge_note_for_book") { w, _ in
            ["book_id": s(w.shared), "note_id": s(w.privateShared)] },
        CatalogArm(label: "diverge_note_for_book · the daily Journal's entry", tool: "diverge_note_for_book") { w, _ in
            ["book_id": s(w.journalBook), "note_id": s(w.journalEntry)] },
        CatalogArm(label: "diverge_note_for_book · a hidden wing's note", tool: "diverge_note_for_book") { w, _ in
            ["book_id": s(w.atticBook), "note_id": s(w.atticNote)] },
        CatalogArm(label: "diverge_note_for_book · a hidden owned book's note", tool: "diverge_note_for_book") { w, _ in
            ["book_id": s(w.vault), "note_id": s(w.ownedNote)] },
        CatalogArm(label: "diverge_note_for_book · a hidden Private book", tool: "diverge_note_for_book") { w, _ in
            ["book_id": s(w.diary), "note_id": s(w.seed)] },
    ]
}
