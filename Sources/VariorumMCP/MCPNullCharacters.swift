import Foundation
import VariorumCore

/// **THE DOOR SAYS IT: U+0000 REMOVED BEFORE THE WRITE** (VX-357 — her ruling
/// 2026-10-15, the shape she approved; the run record
/// `notes/plans/fixes/vx-348-prelaunch-sweep.md`, U1 UNIT RECORD).
///
/// The operations layer removes every U+0000 from the text it stores
/// (`StoredText` — the store cannot hold one: a bind stopped at it and the
/// rest of the take was lost). On her own doors the strip is quiet — the
/// character is invisible and means nothing in prose. On the MCP door it is
/// ALWAYS said: a landed write whose sent text held null characters answers
/// `null_characters_removed` — how many were removed from the text the call
/// wrote — beside its usual keys, so a client that digests its own source
/// knows why VX-254's `sha256` (the digest of the text AS STORED, never as
/// sent) differs, and by how much. A write with none answers byte-unchanged
/// (the key is absent, never 0).
///
/// **The one place on the wire:** `MCPWriteTools.land` — every landed write's
/// answer passes through it — reads `Job.nullCharactersWritten`, an EXHAUSTIVE
/// switch over every tool's parsed call (`flushesHerEditorFirst`'s shape), so
/// a new tool cannot compile without saying which of its texts it writes.
/// Counted: the texts a call WRITES — a take's text and label, a comment, a
/// title, a name (block, book, chapter, lens), a commit message, a tag path
/// (applied, or named in a book's rule or outflow — a path that adopts or
/// mints a tag), a document or book import's every text. Not counted: ids,
/// preconditions (`expected_text` compares with what is stored and is never
/// written), locators (`second_half_starts_with`, a lens rule's `label`
/// match, `remove_tag`'s path — each finds what is stored and writes no
/// text), and the validated day keys (a null character fails the parse).
enum MCPNullCharacters {
    /// The answer key (PROVISIONAL P-VX357-1 — the run record).
    static let answerKey = "null_characters_removed"

    static func count(_ texts: String?...) -> Int {
        texts.reduce(0) { $0 + StoredText.nullCount($1) }
    }

    static func count(_ document: VariorumDocument.NamedDocument) -> Int {
        let parsed = document.document
        return count(document.fallbackTitle, parsed.title)
            + parsed.tagPaths.reduce(0) { $0 + StoredText.nullCount($1) }
            + parsed.blocks.reduce(0) { total, block in
                total + StoredText.nullCount(block.text)
                    + block.alternates.reduce(0) { $0 + count($1.text, $1.label) }
            }
    }

    static func count(_ book: VariorumDocument.Book) -> Int {
        StoredText.nullCount(book.name)
            + book.chapters.reduce(0) { total, chapter in
                total + StoredText.nullCount(chapter.name) + chapter.notes.reduce(0) { $0 + count($1) }
            }
            + book.unfiled.reduce(0) { $0 + count($1) }
    }

    static func count(_ blocks: [Operations.MCPNoteBlock]) -> Int {
        blocks.reduce(0) { total, block in
            total + count(block.text, block.name) + block.takes.reduce(0) { $0 + count($1.text, $1.label) }
        }
    }

    /// VX-1079: a gathering's lanes — each name (prose her body strips) and
    /// every path its rule names.
    static func count(_ lanes: [GatheringLanes.Lane]) -> Int {
        lanes.reduce(0) { $0 + StoredText.nullCount($1.name ?? "") + count($1.rule) }
    }

    /// A book rule's tag terms — every path it names adopts or mints a tag.
    static func count(_ rule: RuleTerm) -> Int {
        var total = 0
        _ = rule.mappingTags { path in
            total += StoredText.nullCount(path)
            return path
        }
        return total
    }
}

extension MCPWriteTools.Job {
    /// How many U+0000 the act removes from the text it writes (above).
    var nullCharactersWritten: Int {
        switch self {
        case .addTake(_, let text, let label): MCPNullCharacters.count(text, label)
        case .addComment(_, let text): MCPNullCharacters.count(text)
        case .saveLens(_, let name, _, _): MCPNullCharacters.count(name)
        // VX-814: every birth tag's path too (each adopts or mints a tag —
        // `apply_tag`'s path, counted the same).
        case .createNote(let title, let payload, _, _, _, let tags):
            tags.reduce(0) { $0 + StoredText.nullCount($1) } + {
                switch payload {
                case .text(let text): MCPNullCharacters.count(title, text)
                case .blocks(let blocks): MCPNullCharacters.count(title) + MCPNullCharacters.count(blocks)
                }
            }()
        case .importNote(let named, _, _): MCPNullCharacters.count(named)
        case .importBook(let book, _): MCPNullCharacters.count(book)
        case .applyTag(_, let path): MCPNullCharacters.count(path)
        case .createBook(let name, _, _): MCPNullCharacters.count(name)
        // VX-769: the name, and every path the rule names (it adopts or mints a tag).
        case .createGathering(let name, _, let rule, let lanes):
            MCPNullCharacters.count(name) + MCPNullCharacters.count(rule) + MCPNullCharacters.count(lanes ?? [])
        // VX-1079: every lane's name and the paths its rule names (each adopts
        // or mints a tag); a move writes no text (`allow_removing` is a lookup).
        case .setGatheringLanes(_, let lanes): MCPNullCharacters.count(lanes)
        case .moveNoteToLane: 0
        // VX-1050: the tag's new name is prose her body strips.
        case .renameTag(_, _, let name): MCPNullCharacters.count(name)
        case .insertBlocks(_, _, let blocks): MCPNullCharacters.count(blocks)
        // VX-812: a list's items each count their own (their single `land`);
        // `replace_tag`'s new path adopts or mints a tag (`apply_tag`'s rule).
        case .noteList: 0
        case .replaceTag(_, _, let to): MCPNullCharacters.count(to)
        // VX-811: a proposal's reason is prose the act stores.
        case .proposeNote(_, _, let reason): MCPNullCharacters.count(reason)
        case .edit(let job): job.nullCharactersWritten
        case .carriage(let job): job.nullCharactersWritten
        case .deliberate(let job): job.nullCharactersWritten
        case .batch(let job): job.nullCharactersWritten
        case .noteEdit(let job): job.nullCharactersWritten
        case .libraryEdit(let job): job.nullCharactersWritten
        // A membership, a deletion, a tag taken off by its path (a lookup),
        // a version link, a copy of stored text, a star (VX-596), a copy into
        // another wing (VX-765): no text written.
        // VX-943: an unlink writes no text either.
        case .addNoteToBook, .deleteComment, .removeTag, .linkVersions, .unlinkVersions, .duplicateNote,
             .setStarred, .copyNoteToWing: 0
        // A book's settings and pins: numbers and flags, no text.
        case .bookSettings: 0
        // The Bookcase's furniture: a wing's new name is prose her body strips.
        case .shelves(let job): job.nullCharactersWritten
        // A diverge copies stored text: none written.
        case .divergeNote: 0
        // A duplicated book's name is prose the act strips; copies are of stored text.
        case .duplicateBook(_, let name, _): MCPNullCharacters.count(name)
        // A put back writes no text.
        case .restoreNote, .restoreBook, .restoreChapter: 0
        }
    }
}

extension MCPWriteTools.EditJob {
    var nullCharactersWritten: Int {
        switch self {
        // `expected_text` is a precondition, never written; VX-761's `old_str`
        // is a locator (it finds what is stored) — only the text that lands
        // counts: the whole new text, or the passage's replacement.
        case .editTake(_, .whole(let text, _)): MCPNullCharacters.count(text)
        case .editTake(_, .replacing(_, let new)): MCPNullCharacters.count(new)
        case .name(_, let name): MCPNullCharacters.count(name)
        case .createSection(_, let name): MCPNullCharacters.count(name)
        // `second_half_starts_with` (top-level or a `cuts` entry's) locates
        // the cut in the stored text, as `starts_with`, `ends_with` and
        // `passage` locate theirs: a locator finds what is stored and writes
        // no text. `take_to_block` names ids only — its blocks copy stored
        // words.
        case .divide, .merge, .move, .delete, .moveToWing, .extract, .moveSpan, .takeToBlock: 0
        }
    }
}

extension MCPWriteTools.CarriageJob {
    var nullCharactersWritten: Int {
        switch self {
        case .setBookRule(_, let write):
            (write.outflowPaths ?? []).reduce(0) { $0 + StoredText.nullCount($1) }
                + ((write.rule ?? nil).map(MCPNullCharacters.count) ?? 0)
        // A day key holding one fails its parse; the rest write no text.
        case .putBackBlock, .putBackTake, .setEntryDate, .saveVersion, .fileInChapter: 0
        }
    }
}

extension MCPWriteTools.DeliberateJob {
    var nullCharactersWritten: Int {
        switch self {
        case .commit(_, let message): MCPNullCharacters.count(message)
        case .choose, .adoptLens: 0
        }
    }
}

extension MCPWriteTools.BatchJob {
    var nullCharactersWritten: Int {
        switch self {
        case .takes(_, let items): items.reduce(0) { $0 + MCPNullCharacters.count($1.text, $1.label) }
        case .comments(_, let items): items.reduce(0) { $0 + MCPNullCharacters.count($1.text) }
        }
    }
}

extension MCPWriteTools.NoteEditJob {
    var nullCharactersWritten: Int {
        switch self {
        // `expected_text` is a precondition, never written.
        case .editComment(_, let text, _): MCPNullCharacters.count(text)
        case .setTakeLabel(_, let label): MCPNullCharacters.count(label)
        case .renameCommit(_, let message): MCPNullCharacters.count(message)
        case .renameNote(_, let title): MCPNullCharacters.count(title)
        case .restoreComment, .deleteTake, .archiveTake, .unarchiveTake, .lockTake, .restoreCommit, .deleteLens: 0
        }
    }
}

extension MCPWriteTools.LibraryEditJob {
    var nullCharactersWritten: Int {
        switch self {
        case .renameBook(_, let name): MCPNullCharacters.count(name)
        case .renameChapter(_, let name): MCPNullCharacters.count(name)
        // VX-813: an order is two enum words.
        case .setFinished, .archiveBook, .unarchiveBook, .deleteBook, .removeNote, .moveNote, .deleteChapter,
             .moveChapter, .deleteNote, .setNoteArchived, .setBookOrder, .moveBookToWing:
            0
        }
    }
}
