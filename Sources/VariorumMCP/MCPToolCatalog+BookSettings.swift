import Foundation
import MCP
import VariorumCore

/// **A book's settings and pins on the wire** — declared here, listed in
/// `MCPToolCatalog.edit`, handled by `MCPWriteTools+BookSettings`
/// (`notes/plans/vx-1168-execution-plan.md`).
extension MCPToolCatalog {
    /// A note's word target (her word-count face's Set a word target…) and a
    /// book's Length & Extent (its word target and note cap). A note acts under
    /// every scope (`decide`), a book under its own grant or its wing's.
    static let setWordTarget = MCPToolDeclaration(
        name: "set_word_target", rung: .edit, title: "Set a word target",
        description: """
            Set a word target — how long something should get, shown to the author as progress, \
            never a limit on writing: note_id and words for a note, or book_id for a book with \
            words, max_notes or both (the author's Length & Extent). words is a whole number of 1 or \
            more, or null to clear it. On a book, max_notes is its note cap: once that many notes \
            are in it, adding another is refused, while the notes already in it stay even past a \
            lower cap; a value you leave out stays as it is, and both land together or not at all. \
            A sealed note, and a finished or sealed book, refuse; a gathering has no word target and \
            no note cap. Returns JSON with word_target (and for a book max_notes) as now stored — \
            null when none — and changed: false when nothing was different: nothing was written and \
            there is nothing to undo. One undo for the author puts the old values back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note (instead of book_id)."]),
                "book_id": .object(["type": "string",
                                    "description": "The book (instead of note_id; list_books gives ids)."]),
                "words": .object([
                    "type": ["integer", "null"], "minimum": 1,
                    "description": "The word target: 1 or more, or null to clear it.",
                ]),
                "max_notes": .object([
                    "type": ["integer", "null"], "minimum": 1,
                    "description": "A book's note cap: 1 or more, or null to clear it (with book_id only).",
                ]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her Pin to Top / Unpin on a book's note rows — a book's order, decided
    /// as `move_note_in_book` decides it (the book AND the note at edit).
    static let pinNoteInBook = MCPToolDeclaration(
        name: "pin_note_in_book", rung: .edit, title: "Pin a note in a book",
        description: """
            Pin a note to the top of one book, as the author's Pin to Top does: book_id, note_id, \
            and pinned — true pins it (the default), false unpins it. Pinned notes sit above the \
            rest of the book, within their chapter, ordered among themselves by the book's own \
            order; list_notes with the book's id marks each with pinned: true. The pin belongs to \
            that book alone: the note itself and its other books are untouched. A finished or \
            sealed book's order is frozen until the author reopens it, and a gathering holds no \
            notes of its own to pin. Returns JSON with pinned and changed — false when it already \
            was as asked: nothing was written and there is nothing to undo. One undo for the author \
            puts it back as it was, in its place among the pins.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book (list_books gives ids)."]),
                "note_id": .object(["type": "string", "description": "The note to pin or unpin, one of the book's."]),
                "pinned": .object(["type": "boolean",
                                   "description": "true pins it (the default); false unpins it."]),
            ]),
            "required": .array(["book_id", "note_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    /// Her Date-Stamped Entries switch in Book Settings, whole: the trait
    /// (`setJournalTrait`) and the order her door sets beside it
    /// (`JournalTraitOrder`). A book under its own grant or its wing's.
    static let setBookJournal = MCPToolDeclaration(
        name: "set_book_journal", rung: .edit, title: "Turn a book's date-stamped entries on or off",
        description: """
            Turn a book's date-stamped entries on or off, as the author's Date-Stamped Entries \
            switch in Book Settings does: book_id and journal — true turns them on, false off. While \
            it is on, the author's own new notes in the book are dated entries, named by their day \
            until they are given a title; a note you make there with create_note is dated only when \
            you pass entry_date. Turning it on also sorts the book by entry date, newest first, unless \
            it already sorts by entry date; turning it off leaves the order as it is. No note \
            already in the book is changed either way. A finished or sealed book refuses; a \
            gathering has no such setting. list_books says journal: true on a book with it on. \
            Returns JSON with journal, the book's order as now stored (sort_field, sort_dir — \
            what set_book_order sets) and changed — false when the book already was as asked: \
            nothing was written, whatever its order, and there is nothing to undo. One undo for \
            the author puts the setting back, and the order too if this changed it.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book (list_books gives ids)."]),
                "journal": .object(["type": "boolean",
                                    "description": "true turns date-stamped entries on; false turns them off."]),
            ]),
            "required": .array(["book_id", "journal"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    /// Her Show or Hide Owned Notes chips in a gathering's settings — decided
    /// on the gathering's whole WING at edit, never its own grant
    /// (`MCPWriteTools+HideOwned`), so only a wing grant lists it.
    static let setHideOwned = MCPToolDeclaration(
        name: "set_hide_owned", rung: .edit, title: "Show or hide owned notes in a gathering",
        description: """
            Choose whether a gathering shows the notes an owned book holds, as the author's Show \
            or Hide Owned Notes does in the gathering's settings: book_id (the gathering's id, as \
            list_books gives it) and hide_owned — true hides them, false shows them, null follows \
            the author's own default. It changes only what the gathering shows, and so the notes \
            any grant on that gathering reaches; no note, book or tag is written, and no book's \
            ownership changes. It needs edit on the gathering's whole wing (list_wings gives the \
            wings shared with you): a client holding only the gathering's own grant can't change \
            it, since that would widen what its own grant reaches. A book always shows the notes \
            it holds and has no such setting. list_books says hide_owned on a gathering where it \
            is set (absent: it follows the author's default). Returns JSON with hide_owned as now \
            stored (null: the default) and changed — false when it already was as asked: nothing \
            was written and there is nothing to undo. One undo for the author puts it back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The gathering (list_books gives ids)."]),
                "hide_owned": .object([
                    "type": ["boolean", "null"],
                    "description": "true hides notes an owned book holds; false shows them; null follows the author's default.",
                ]),
            ]),
            "required": .array(["book_id", "hide_owned"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])
}
