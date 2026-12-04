import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for a book's settings and pins (`notes/plans/vx-1168-execution-plan.md`)
// — the two-store rule on `set_word_target`, `pin_note_in_book`,
// `set_book_journal` and `set_hide_owned`: a note a hidden
// board also holds, a book holding a hidden Private member (Traveler, in Studio
// by now) given a cap below its members and a pin, and the one not-shared shape
// on every hidden target (a hidden note, a Private member, the daily Journal's
// entry, a hidden book, a hidden Private book, the daily Journal) — each answer
// byte-identical with and without the hidden things. Walked after the tail, so
// these arms read no row the tail forks between the stores (the shared book's
// membership, the capped books, `list_books`' counts).

private func s(_ string: String) -> Value { .string(string) }

extension MCPTwoStoreCatalogServerTests {
    static let bookSettingsArms: [CatalogArm] = [
        CatalogArm(label: "set_word_target · card (a hidden board holds it)", tool: "set_word_target") { w, _ in
            ["note_id": s(w.card), "words": .int(1_200)] },
        CatalogArm(label: "set_word_target · card, the same target", tool: "set_word_target") { w, _ in
            ["note_id": s(w.card), "words": .int(1_200)] },
        CatalogArm(label: "read_note · card after its word target", tool: "read_note") { w, _ in
            ["note_id": s(w.card), "with_ids": .bool(true)] },
        CatalogArm(label: "set_word_target · a hidden note", tool: "set_word_target") { w, _ in
            ["note_id": s(w.secretNote), "words": .int(10)] },
        CatalogArm(label: "set_word_target · a Private member of the shared book", tool: "set_word_target") { w, _ in
            ["note_id": s(w.privateShared), "words": .int(10)] },
        CatalogArm(label: "set_word_target · the daily Journal's entry", tool: "set_word_target") { w, _ in
            ["note_id": s(w.journalEntry), "words": .null] },
        CatalogArm(label: "set_word_target · Traveler, a cap below its members (a Private one inside)",
                   tool: "set_word_target") { w, _ in
            ["book_id": s(w.traveler), "words": .int(40_000), "max_notes": .int(1)] },
        CatalogArm(label: "set_word_target · Traveler's cap cleared", tool: "set_word_target") { w, _ in
            ["book_id": s(w.traveler), "max_notes": .null] },
        CatalogArm(label: "set_word_target · the gathering", tool: "set_word_target") { w, _ in
            ["book_id": s(w.gathering), "words": .int(10)] },
        CatalogArm(label: "set_word_target · a hidden book", tool: "set_word_target") { w, _ in
            ["book_id": s(w.vault), "words": .int(10)] },
        CatalogArm(label: "set_word_target · a hidden Private book", tool: "set_word_target") { w, _ in
            ["book_id": s(w.diary), "max_notes": .int(3)] },
        CatalogArm(label: "set_word_target · the daily Journal", tool: "set_word_target") { w, _ in
            ["book_id": s(w.journalBook), "words": .int(10)] },
        CatalogArm(label: "pin_note_in_book · trav one in Traveler (a Private member beside it)",
                   tool: "pin_note_in_book") { w, _ in ["book_id": s(w.traveler), "note_id": s(w.travOne)] },
        CatalogArm(label: "pin_note_in_book · trav one again", tool: "pin_note_in_book") { w, _ in
            ["book_id": s(w.traveler), "note_id": s(w.travOne), "pinned": .bool(true)] },
        CatalogArm(label: "list_notes · Traveler after the pin", tool: "list_notes") { w, _ in
            ["book_id": s(w.traveler)] },
        CatalogArm(label: "list_notes · Traveler after the pin, paged", tool: "list_notes") { w, _ in
            ["book_id": s(w.traveler), "limit": .int(1)] },
        CatalogArm(label: "pin_note_in_book · a hidden member of the shared book", tool: "pin_note_in_book") { w, _ in
            ["book_id": s(w.shared), "note_id": s(w.privateShared)] },
        CatalogArm(label: "pin_note_in_book · a note that is not in the book", tool: "pin_note_in_book") { w, _ in
            ["book_id": s(w.traveler), "note_id": s(w.seed)] },
        CatalogArm(label: "pin_note_in_book · the gathering", tool: "pin_note_in_book") { w, _ in
            ["book_id": s(w.gathering), "note_id": s(w.seed)] },
        CatalogArm(label: "pin_note_in_book · a hidden owned book's note", tool: "pin_note_in_book") { w, _ in
            ["book_id": s(w.vault), "note_id": s(w.ownedNote)] },
        CatalogArm(label: "pin_note_in_book · the daily Journal's entry", tool: "pin_note_in_book") { w, _ in
            ["book_id": s(w.journalBook), "note_id": s(w.journalEntry)] },
        CatalogArm(label: "pin_note_in_book · trav one unpinned", tool: "pin_note_in_book") { w, _ in
            ["book_id": s(w.traveler), "note_id": s(w.travOne), "pinned": .bool(false)] },
        // The journal setting on Traveler (a Private member inside, a hidden
        // twin of its name in Studio) — on, the same, off; a gathering's
        // sentence; the one shape on a hidden book, a hidden Private book and
        // the daily Journal.
        CatalogArm(label: "set_book_journal · Traveler on (a Private member inside)", tool: "set_book_journal") { w, _ in
            ["book_id": s(w.traveler), "journal": .bool(true)] },
        CatalogArm(label: "set_book_journal · Traveler on again", tool: "set_book_journal") { w, _ in
            ["book_id": s(w.traveler), "journal": .bool(true)] },
        CatalogArm(label: "set_book_journal · Traveler off", tool: "set_book_journal") { w, _ in
            ["book_id": s(w.traveler), "journal": .bool(false)] },
        CatalogArm(label: "set_book_journal · the gathering", tool: "set_book_journal") { w, _ in
            ["book_id": s(w.gathering), "journal": .bool(true)] },
        CatalogArm(label: "set_book_journal · a hidden book", tool: "set_book_journal") { w, _ in
            ["book_id": s(w.vault), "journal": .bool(true)] },
        CatalogArm(label: "set_book_journal · a hidden Private book", tool: "set_book_journal") { w, _ in
            ["book_id": s(w.diary), "journal": .bool(true)] },
        CatalogArm(label: "set_book_journal · the daily Journal", tool: "set_book_journal") { w, _ in
            ["book_id": s(w.journalBook), "journal": .bool(false)] },
        // The hide-owned setting on Studio's gathering (its wing held at
        // edit; in A it gathers a hidden Private note) — each state and the
        // same value again; a book's sentence; the one shape on a hidden book,
        // a hidden Private book, a hidden wing's book and the daily Journal.
        CatalogArm(label: "set_hide_owned · the gathering hides (a Private note gathered in A)",
                   tool: "set_hide_owned") { w, _ in ["book_id": s(w.gathering), "hide_owned": .bool(true)] },
        CatalogArm(label: "set_hide_owned · the gathering, the same", tool: "set_hide_owned") { w, _ in
            ["book_id": s(w.gathering), "hide_owned": .bool(true)] },
        CatalogArm(label: "list_notes · the gathering while it hides", tool: "list_notes") { w, _ in
            ["book_id": s(w.gathering)] },
        CatalogArm(label: "set_hide_owned · the gathering shows", tool: "set_hide_owned") { w, _ in
            ["book_id": s(w.gathering), "hide_owned": .bool(false)] },
        CatalogArm(label: "set_hide_owned · the gathering follows the default", tool: "set_hide_owned") { w, _ in
            ["book_id": s(w.gathering), "hide_owned": .null] },
        CatalogArm(label: "set_hide_owned · Studio's book", tool: "set_hide_owned") { w, _ in
            ["book_id": s(w.studioBook), "hide_owned": .bool(true)] },
        CatalogArm(label: "set_hide_owned · a hidden book", tool: "set_hide_owned") { w, _ in
            ["book_id": s(w.vault), "hide_owned": .bool(true)] },
        CatalogArm(label: "set_hide_owned · a hidden Private book", tool: "set_hide_owned") { w, _ in
            ["book_id": s(w.diary), "hide_owned": .bool(true)] },
        CatalogArm(label: "set_hide_owned · a hidden wing's book", tool: "set_hide_owned") { w, _ in
            ["book_id": s(w.atticBook), "hide_owned": .bool(true)] },
        CatalogArm(label: "set_hide_owned · the daily Journal", tool: "set_hide_owned") { w, _ in
            ["book_id": s(w.journalBook), "hide_owned": .null] },
    ]
}
