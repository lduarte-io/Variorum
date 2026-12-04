import Foundation
import MCP

@testable import VariorumMCP

// THE CATALOG'S ARMS for the put back tools (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-10): the notes the walk deleted earlier put back — `mover` and the new
// Studio note — then `mover` again, live now (not in the Trash); a note of the
// Interleaved book, held at read once back (the rung's words, no ask); and the
// one not-shared shape on notes in the Trash beyond reach once back — an
// ungranted Home note, a Private Studio note, a Studio note a hidden Private
// book takes back, a note of the hidden wing — and on a hidden live note. Each
// answer byte-identical with and without the hidden things: a hidden book the
// put back revives a membership in is never named. Walked last.

private func s(_ string: String) -> Value { .string(string) }

extension MCPTwoStoreCatalogServerTests {
    static let restoreArms: [CatalogArm] = [
        CatalogArm(label: "restore_note · mover", tool: "restore_note") { w, _ in ["note_id": s(w.mover)] },
        CatalogArm(label: "restore_note · mover again (live: not in the Trash)", tool: "restore_note") { w, _ in
            ["note_id": s(w.mover)] },
        CatalogArm(label: "restore_note · the new studio note", tool: "restore_note") { _, c in
            ["note_id": s(c["studioNew"] ?? "")] },
        CatalogArm(label: "restore_note · a note held at read once back", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedRead)] },
        CatalogArm(label: "restore_note · a hidden Home note in the Trash", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedSecret)] },
        CatalogArm(label: "restore_note · a Private note in the Trash", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedPrivate)] },
        CatalogArm(label: "restore_note · a note a hidden Private book takes back", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedInDiary)] },
        CatalogArm(label: "restore_note · a hidden wing's note in the Trash", tool: "restore_note") { w, _ in
            ["note_id": s(w.trashedAttic)] },
        CatalogArm(label: "restore_note · a hidden live note", tool: "restore_note") { w, _ in
            ["note_id": s(w.secretNote)] },
        // restore_book: Doomed (deleted by an earlier arm, a Private member in
        // it in A) back — its notes listed only where readable — then again,
        // live; a Studio gathering; a chapter whose book is in the Trash, that
        // book back with it, the chapter then not deleted; and the one shape
        // on books in the Trash beyond reach once back and a hidden live book.
        CatalogArm(label: "restore_book · Doomed (its Private member back with it)", tool: "restore_book") { w, _ in
            ["book_id": s(w.doomed)] },
        CatalogArm(label: "restore_book · Doomed again (live: not in the Trash)", tool: "restore_book") { w, _ in
            ["book_id": s(w.doomed)] },
        CatalogArm(label: "restore_book · a Studio gathering", tool: "restore_book") { w, _ in
            ["book_id": s(w.trashedGathering)] },
        CatalogArm(label: "restore_chapter · a chapter of a book in the Trash", tool: "restore_chapter") { w, _ in
            ["section_id": s(w.trashedBookChapter)] },
        CatalogArm(label: "restore_book · a Studio book with its chapter", tool: "restore_book") { w, _ in
            ["book_id": s(w.trashedChapterBook)] },
        CatalogArm(label: "restore_chapter · that chapter, back with its book (not deleted)",
                   tool: "restore_chapter") { w, _ in ["section_id": s(w.trashedBookChapter)] },
        CatalogArm(label: "restore_book · a hidden Home book in the Trash", tool: "restore_book") { w, _ in
            ["book_id": s(w.trashedHomeBook)] },
        CatalogArm(label: "restore_book · a Private Studio book in the Trash", tool: "restore_book") { w, _ in
            ["book_id": s(w.trashedPrivateBook)] },
        CatalogArm(label: "restore_book · a hidden wing's book in the Trash", tool: "restore_book") { w, _ in
            ["book_id": s(w.trashedAtticBook)] },
        CatalogArm(label: "restore_book · a Studio book wearing the deleted-Journal mark", tool: "restore_book") { w, _ in
            ["book_id": s(w.trashedJournal)] },
        CatalogArm(label: "restore_book · a hidden live book", tool: "restore_book") { w, _ in
            ["book_id": s(w.vault)] },
        // restore_chapter: Part two (deleted by an earlier arm) back, then
        // again, live; a chapter of the book held at read (the rung's words);
        // a finished book's (her op's refusal); the one shape on a hidden
        // book's deleted chapter and on a hidden live chapter.
        CatalogArm(label: "restore_chapter · Part two", tool: "restore_chapter") { _, c in
            ["section_id": s(c["section"] ?? "")] },
        CatalogArm(label: "restore_chapter · Part two again (live: not deleted)", tool: "restore_chapter") { _, c in
            ["section_id": s(c["section"] ?? "")] },
        CatalogArm(label: "restore_chapter · a chapter of a book held at read", tool: "restore_chapter") { w, _ in
            ["section_id": s(w.interleavedChapter)] },
        CatalogArm(label: "restore_chapter · a finished book's chapter", tool: "restore_chapter") { w, _ in
            ["section_id": s(w.finishedChapter)] },
        CatalogArm(label: "restore_chapter · a hidden book's deleted chapter", tool: "restore_chapter") { w, _ in
            ["section_id": s(w.deadHiddenChapter)] },
        CatalogArm(label: "restore_chapter · a hidden live chapter", tool: "restore_chapter") { w, _ in
            ["section_id": s(w.hiddenChapter)] },
    ]
}
