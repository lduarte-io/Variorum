import Foundation
import MCP
import VariorumCore

/// **THE TOOL CATALOG — P-1's registry applied to the wire** (13n-b U1; the
/// lean vocabulary of the mockup §9). Every tool is declared EXACTLY ONCE:
/// its name, its rung, what it does, its input schema, and WHEN IT IS LISTED.
/// A tool the client's grants cannot use is not listed (P-2 on the wire: no
/// door that can never act); a listed tool still consults the rule on every
/// call (the list is a courtesy, never the boundary). The handlers are
/// `MCPReadTools`'s; the catalog walk (`MCPServerTests`) pins declared ⇔
/// handled.
///
/// U1 shipped the READ rung (`list_books`, `list_notes`, `read_note`,
/// `search`, `export_note`); U2 adds SUGGEST (`add_take`, `add_comment`,
/// `save_lens`) and WRITE NEW (`create_note`, `import_document`, `apply_tag`,
/// `create_book`, `add_note_to_book`); U3 the EDIT rung (`edit_take`,
/// `divide_block`, `merge_blocks`, `move_block`, `delete_block`,
/// `set_block_name`) and write new's `create_section`.
struct MCPToolDeclaration: Sendable {
    let name: String
    let rung: MCPGrantRule.Rung
    let title: String
    let description: String
    let inputSchema: Value
    /// Beyond the rung: the grant SCOPE KINDS this tool can act under at all
    /// — `list_books` lists books (a note grant never names one), a note
    /// lands in a book or a wing, a book is born in a wing.
    let scopes: Set<MCPGrantRule.ScopeKind>
    /// Round 1 F1: the tool serves only STANDING grants (never a once grant)
    /// — `search`. Its listing reads `Standing.searchGrants`, the SAME set
    /// the serving roads read, so a tool is never offered to a standing it
    /// can never act for (P-2 on the wire).
    var needsStandingReach: Bool = false
    /// VX-184 U3: the MCP `destructiveHint` where the rung alone would say it
    /// wrong — `delete_comment` is a SUGGEST tool that deletes (its own
    /// comment, a tombstone, one undo), so its hint says so, honest as the
    /// edit rung's (P-13nb-U3-16). nil = the rung decides (edit ⇒ true).
    var destructive: Bool?
    /// VX-261 (VX-336 U7 — F-261-2 (a), PROVISIONAL P-VX261-2): listed for
    /// EVERY approved client, no grant needed — `list_my_activity` reads only
    /// the caller's own log rows, so it always acts (P-2 holds: never a door
    /// that can never act), and recovery after a dropped "until you
    /// disconnect" grant is the case it exists for.
    var listedWhenApproved: Bool = false
    /// VX-392 (VX-348 U5 — PROVISIONAL P-VX392-3): listed ONLY by a live grant
    /// of a scope kind the tool acts under — never by the open book alone.
    /// `list_wings` answers the client's own wing grants; the open book is a
    /// switch, not a grant on any wing, so for it the tool could only ever
    /// answer an empty list (P-2 on the wire: no door that can never act).
    var grantOnly: Bool = false
    /// VX-811 (the VX-808 run, Unit B2 — A-808-8): a READ-rung tool that WRITES
    /// (`propose_notes_to_book` — her ruling: "read level on everything should
    /// be able to propose"). Its MCP hints say so (never read-only, never
    /// idempotent — a dismissed pair re-poses), and `list_my_activity` lists
    /// its rows as acts, not reads (`MCPOwnActivity.listedActs`).
    var writes: Bool = false

    /// Listed for this standing? Approved, and the open book (read) or a
    /// live grant at this rung of a scope kind the tool acts under —
    /// standing (non-once) when the tool never serves a once grant.
    func isListed(for standing: MCPGrantAuthority.Standing) -> Bool {
        guard standing.state == .approved else { return false }
        if listedWhenApproved { return true }
        if standing.openBook, rung == .read, !grantOnly { return true }
        let grants = needsStandingReach ? standing.searchGrants : standing.liveGrants
        return grants.contains { grant in grant.rung >= rung && scopes.contains(grant.scopeKind) }
    }

    var tool: Tool {
        Tool(
            name: name, title: title, description: description, inputSchema: inputSchema,
            annotations: .init(
                // U3: the edit rung changes what is already there (every act
                // undoable, the delete a tombstone — but honest hints say so).
                title: title, readOnlyHint: rung == .read && !writes, destructiveHint: destructive ?? (rung == .edit),
                idempotentHint: rung == .read && !writes, openWorldHint: false))
    }

    /// VX-549: a GATHERING grant reaches its assembled notes, so every tool
    /// that acts on a note acts under it too.
    static let everyScope: Set<MCPGrantRule.ScopeKind> = [.note, .book, .wing, .gathering]
}

/// **13n-c UX walk W-UX-14 — the catalog's scope facts, read by the app's
/// grant faces' truth pin.** The ask sheet and the grant sheet say what a rung
/// lets a client do AT A SCOPE ("it can also make new notes and chapters in
/// it…"); a sentence that names a tool the scope can never act under is an
/// overclaim (a book grant can never build a book — `create_book` is
/// wing-only). One public read, so the pin ties each claim to the catalog.
public enum MCPToolFacts {
    /// The grant scope kinds the named tool acts under (nil: no such tool).
    public static func scopes(of tool: String) -> Set<MCPGrantRule.ScopeKind>? {
        MCPToolCatalog.declaration(named: tool)?.scopes
    }

    /// The rung the named tool needs (nil: no such tool).
    public static func rung(of tool: String) -> MCPGrantRule.Rung? {
        MCPToolCatalog.declaration(named: tool)?.rung
    }

    /// Every tool's name, in the catalog's order (W-UX-13: the Activity list's
    /// words are pinned against EVERY tool — none may say a raw tool id).
    public static var toolNames: [String] { MCPToolCatalog.all.map(\.name) }
}

enum MCPToolCatalog {
    static let read: [MCPToolDeclaration] = [
        listBooks, listNotes, readNote, search, exportNote,
        // VX-336 U7 — VX-261: the client's own recent acts (listed when approved).
        listMyActivity,
        // VX-348 U5 — VX-392 (R-VX348-5): the wings the client holds a grant
        // on, empty ones too (listed only by a wing grant).
        listWings,
        // VX-827 U1 — VX-817: a note's lineage peers, one hop, both ends readable.
        listNoteLineage,
        // A wing's shelves in strip order (`MCPToolCatalog+Shelves`).
        listShelves,
    ]
    static let suggest: [MCPToolDeclaration] = [
        addTake, addComment, saveLens,
        // VX-184 U3 — VX-173's batch doors (one note, one act, the cap stated).
        addTakes, addComments,
        // VX-184 U3 — VX-188: a client deletes its OWN comment (R-VX188-1).
        deleteComment,
    ]
    static let writeNew: [MCPToolDeclaration] = [
        createNote, importDocument, applyTag, createBook, addNoteToBook, createSection,
        // U4 — the carriage (R-13nb-18, R-13nb-26 f, P-13nb-U3-8 → PROVISIONAL).
        saveVersion, fileNoteInChapter, setBookRule,
        // VX-184 U3 — VX-187: two notes linked as versions by named pairs (R-VX187-1).
        // (Its opposite, unlink_versions, is an EDIT act — VX-977, below.)
        linkVersions,
        // VX-336 U5b — VX-255: blocks added to a note (write new at its end,
        // edit anywhere — the call's rung read from its arguments).
        insertBlocks,
        // VX-336 U6a — VX-311: her Duplicate (read on the note, write new on
        // its wing — the copy lands bookless there; VX-371: or on a book of
        // that wing, the copy filed there).
        duplicateNote,
        // VX-771 batch 1 — VX-765: her Copy to Wing (read on the note, write
        // new on ANOTHER wing — the copy lands bookless in that wing's Pool).
        copyNoteToWing,
        // VX-771 batch 3 — VX-769 (R-771-B): a gathering minted with its rule
        // (write new on the wing — create_book's decision).
        createGathering,
        // Her Duplicate Book (read on the book, write new on its wing).
        duplicateBook,
    ]
    static let edit: [MCPToolDeclaration] = [
        editTake, divideBlock, mergeBlocks, moveBlock, deleteBlock, setBlockName,
        // U4 — the tray's Put back (R-13nb-14) and the date (R-13nb-26 b).
        putBack, setEntryDate,
        // 13n-c U6 — the per-item note move across wings (VX-160).
        moveNoteToWing,
        // VX-807 (the VX-809 run, batch 2 — R-807): a whole book across wings.
        moveBookToWing,
        // VX-168 U2 — the deliberate acts: VX-169's commit (her settlement:
        // edit) and VX-174's merge button (R-MERGE-1: edit).
        saveCommit, chooseTake, adoptLens,
        // VX-184 U3 — VX-190: un-tagging a note (her removeTag, §9).
        removeTag,
        // VX-812 (the VX-809 run, batch 3 — R-812): tag A → tag B across the
        // client's reach in one wing.
        replaceTag,
        // VX-977 (the VX-981 run, batch 2 — her ruling on P-915-B6-1): one
        // version link taken back by the edge_id link_versions answered, at
        // EDIT on both notes (VX-943 built it at write new).
        unlinkVersions,
        // VX-184 U4 — VX-195: edit parity inside a note (R-VX184-1) — comments.
        editComment, restoreComment,
        // …the takes family (the LAST take ⇒ the block, R-VX184-1).
        deleteTake, archiveTake, unarchiveTake, setTakeLabel, lockTake, unlockTake,
        // …the commits family (the restore insured first).
        restoreCommit, renameCommit,
        // …and the note itself: its title, its saved lenses.
        renameNote, deleteLens,
        // VX-184 U5 — VX-196: edit parity across the library (R-VX184-1) — the
        // book's state.
        renameBook, finishBook, reopenBook, archiveBook, unarchiveBook, deleteBook,
        // …a book's membership and order, and its chapters.
        removeNoteFromBook, moveNoteInBook, renameChapter, deleteChapter, moveChapter,
        // …and a note in the library: its Trash road and its archive.
        deleteNote, archiveNote, unarchiveNote,
        // VX-596 — her star on the wire (her ruling 2026-10-27: "let's add the
        // star over the wire, it might as well be included"): a note or a book.
        setStarred,
        // VX-813 (the VX-809 run, batch 2 — R-813): a book's order, her
        // navigator's Save as This Book's Order (a book or a gathering).
        setBookOrder,
        // VX-1079 (the VX-1085 run, batch 6 — R-1036-16): a gathering's lanes,
        // replaced whole, and one note moved between them (R-1085-6).
        setGatheringLanes, moveNoteToLane,
        // VX-1050 (the VX-1085 run, batch 6 — her Nov 24 ruling): a tag and its
        // subtree renamed, at edit on its whole wing.
        renameTag,
        // A passage made its own block, and a passage moved into a new take.
        extractBlock, moveSpanToTake,
        // A take, or a block's other takes, made blocks of their own.
        takeToBlock,
        // A book's settings and pins (`MCPToolCatalog+BookSettings`).
        setWordTarget, pinNoteInBook,
        // A book's journal setting; a gathering's hide-owned setting (at edit
        // on its whole wing).
        setBookJournal, setHideOwned,
        // The Bookcase's furniture (`MCPToolCatalog+Shelves`): a wing renamed;
        // a book or gathering put on a shelf or taken off one.
        renameWing, setBookShelf,
        // …and the shelves themselves, at edit on their wing.
        createShelf, renameShelf, setShelfGlyph, moveShelf, deleteShelf,
        // A book's own copy of a note in the note's place (`MCPToolCatalog+Diverge`).
        divergeNoteForBook,
        // The Trash's Put Back (`MCPToolCatalog+Restore`), and a deleted chapter brought back.
        restoreNote, restoreBook, restoreChapter,
    ]
    /// U4 (R-13nb-23, AF-11 F-3): the read rung's one navigation tool —
    /// its own handler (it awaits the app), its own list.
    static let navigation: [MCPToolDeclaration] = [showInApp]
    /// VX-811 (the VX-808 run, Unit B2 — A-808-8): the read rung's one WRITE —
    /// a set of notes proposed to a book's Arrivals (its own list: the read
    /// tools above read; this one mints arrival rows, MCPWriteTools' handler).
    static let proposing: [MCPToolDeclaration] = [proposeNotesToBook]
    static let all: [MCPToolDeclaration] = read + navigation + proposing + suggest + writeNew + edit

    /// VX-254 (VX-336 U7 — D-254-1, the FOR VX-234 list): THE DIGEST
    /// SENTENCE, said once and shared by every tool that answers a take's
    /// `sha256` (`MCPTextDigest`) — so every description states the algorithm
    /// and the byte rule in the same words.
    static let digestSentence = """
        Each sha256 is the SHA-256 of that take's text exactly as stored, as UTF-8 bytes, in \
        lowercase hex — nothing normalized or trimmed — so a digest of your own text proves it \
        landed byte for byte.
        """

    /// A-771-2 (the VX-771 run, batch 1 — PROVISIONAL P-771-8): THE FAN DIGEST
    /// SENTENCE, said once by every tool whose BRIEF answer carries it
    /// (`duplicate_note` with `brief: true`, `copy_note_to_wing`) — it SPELLS the
    /// exact text form, since the description is the contract a client checks
    /// against (`MCPTextDigest.fanText`, whose key it reads, never retypes).
    static let fanDigestSentence = """
        \(MCPTextDigest.fanKey) proves the copy whole: the SHA-256 (lowercase hex, of the UTF-8 \
        bytes) of a text with one line per block in note order, each line that block's take \
        sha256s in fan order separated by single spaces, the shown take's prefixed with *, the \
        lines joined by \\n with no trailing newline (no blocks: the empty text). Spell the same \
        text from read_note with ids_only: true on the source (each take's sha256 in order, \
        chosen marking the shown one; a paged read's blocks in page order) — equal digests mean \
        the copy is the note.
        """

    /// VX-357 (VX-348 U1 — her ruling 2026-10-15: strip it, and on this door
    /// always say it): THE NULL SENTENCE, said once and shared by every tool
    /// that answers the sha256 of text the client SENT (`add_take`,
    /// `add_takes`, `create_note`, `import_document`, `insert_blocks`,
    /// `edit_take`) — where the strip meets the digest a client checks. The
    /// answer key is `MCPNullCharacters.answerKey`'s, read here, never retyped.
    static let nullSentence = """
        A null character (U+0000) can't be stored: it is removed from the text you send before \
        the write, the answer's \(MCPNullCharacters.answerKey) says how many, and each sha256 \
        digests the text without it.
        """

    /// VX-358 (RUN VX-548 batch 2a — PROVISIONAL MB-5): THE SPELLING
    /// SENTENCE, said once and shared by the two tools whose "nothing to
    /// write" test is canonical equality (`edit_take`, `restore_commit`) —
    /// where a re-spelled text meets the digest a client checks. The key is
    /// `MCPTextDigest.spellingDiffersKey`'s, read here, never retyped.
    static let spellingSentence = """
        A text that differs from the take's only in its Unicode spelling (the same characters \
        in other code points — NFD against NFC, say) also changes nothing: changed is false, \
        \(MCPTextDigest.spellingDiffersKey) is true, and sha256 stays the stored spelling's.
        """

    /// VX-197 (VX-336 U8a): THE LABEL RULE, said in one set of words by every
    /// tool that writes a take's label. Her split (VX-197): the client's name
    /// is worn only by takes a client adds at SUGGEST, inside her writing
    /// (`add_take`, `add_takes`), in VX-267's form — `MCPWriteTools.aiLabel`,
    /// whose separator the sentence reads, never retypes.
    static let suggestedLabelRule = """
        labeled with your client name, then "\(MCPWriteTools.labelSeparator)" and your label when you \
        give one (e.g. "<your client name>\(MCPWriteTools.labelSeparator)english"; a blank label is none)
        """

    /// …and the split's other half, on every other tool that writes a label.
    static let labelNotPrefixed = "your client name is added only by add_take and add_takes"

    static func declaration(named name: String) -> MCPToolDeclaration? {
        all.first { $0.name == name }
    }

    static func listed(for standing: MCPGrantAuthority.Standing) -> [Tool] {
        all.filter { $0.isListed(for: standing) }.map(\.tool)
    }

    // MARK: - The read rung

    static let listBooks = MCPToolDeclaration(
        name: "list_books", rung: .read, title: "List books",
        description: """
            The Variorum books shared with this client (by a book, gathering or wing grant, or the \
            open book): each book's id, name, wing and live note count, and how it collects — its rule \
            (tags by path: {"tag": "percy"}, {"star": true}, combined with {"and": […]}, {"or": […]}, \
            {"not": …}), its outflow (the tags notes written there wear), new_matches ("join" or \
            "wait" at Arrivals), word_target / max_notes, its order (sort_field, sort_dir — what \
            set_book_order sets), and whether it is finished, sealed, owned or collecting now. \
            A book whose entries are date-stamped says journal: true (absent when they are not). \
            A gathering with lanes lists them (lanes: lane_index, heading, rule, and name when \
            set — as set_gathering_lanes takes them back). \
            A gathering set to hide or show the notes an owned book holds says hide_owned: true \
            or false (absent: it follows the author's default; set_hide_owned sets it). \
            A book or gathering on a shelf says shelf_id and shelf, the shelf's name (absent when \
            it is unshelved; set_book_shelf sets it). \
            Archived books appear only with include_archived: true. The daily \
            Journal and Private books are never listed. A gathering shared with you — its own grant, \
            its wing's, or the open book — lists too (kind "gathering"): a saved rule that gathers \
            notes by tag or star, holding none of its own; list_notes and search take its id like a \
            book's, create_note writes a new note into it, and at edit rename_book, archive_book, \
            unarchive_book, delete_book, set_starred and set_book_order act on it as on a book (its \
            rule stays the author's). A wing holding no book lists \
            nothing here — list_wings lists the wings themselves. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "include_archived": .object(["type": "boolean",
                                             "description": "Also list archived books (default false)."]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing, .gathering])

    static let listNotes = MCPToolDeclaration(
        name: "list_notes", rung: .read, title: "List notes",
        description: """
            Notes this client can read. With book_id: that book's notes in the order the author \
            sees them — the book's order (list_books shows it; set_book_order sets it), its pinned \
            notes first, chapter by chapter with the unfiled last — each with the chapter it is \
            filed under (section_id, section_name) when it has one and pinned: true when it is \
            pinned to the top (pin_note_in_book; absent otherwise), and the book's chapters in \
            order (chapters: section_id, name — empty ones too); archived notes, with \
            include_archived, come after them — or a gathering's notes, in its own order: lane by \
            lane when it has lanes (set_gathering_lanes), each note with its lane_index and lane \
            (null when unfiled) and also_lane_indexes and also_lanes (later lanes it matches too), \
            and the gathering's lanes (lanes: lane_index, heading, notes — how many of the notes \
            listed you can read file under it, empty lanes too — and unfiled, the rest). With \
            wing_id (list_wings gives them): that wing's notes, most recently edited first. With neither: every note \
            shared with this client, most recently edited first. tag (a tag's path, e.g. "percy/pt-en") lists \
            only the notes wearing that tag or a tag under it — on the note itself or on one of its blocks — \
            the path read in the book's or wing's own wing (with neither, in each note's wing); a path no \
            note you can read wears lists none. Paged — pass next_cursor back \
            as cursor. Archived notes appear only with include_archived: true (marked archived). \
            Daily Journal entries and Private notes appear only when shared one ask at a time. Returns JSON: \
            each note's id, title, edited, wing_id, the book_ids you can read, entry_date (null when the \
            note has none), and tag_ids and tags (the paths of the tags the note itself wears, as \
            read_note's header lists them).
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "include_archived": .object(["type": "boolean",
                                             "description": "Also list archived notes (default false)."]),
                "book_id": .object(["type": "string", "description": "List this book's notes."]),
                "wing_id": .object(["type": "string", "description": "List this wing's notes (\"\" is Home)."]),
                // VX-827 U2 — VX-810: the list-by-tag road (every tag tool's path form).
                "tag": .object(["type": "string",
                                "description": "Only notes wearing this tag (a path) or a tag under it, on the note or a block."]),
                "cursor": .object(["type": "string", "description": "next_cursor from the previous page."]),
                "limit": .object(["type": "integer", "minimum": 1, "maximum": 200,
                                  "description": "Page size (default 50)."]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let readNote = MCPToolDeclaration(
        name: "read_note", rung: .read, title: "Read a note",
        description: """
            One note in the Variorum document format: a header line with its title and tags \
            ({t:"…"} {#tag/path}), then each block's chosen take as a paragraph, followed — when \
            the block has other takes — by a "--- Alternates for this block ---" section listing \
            them. Blank lines separate blocks — except in format v2: when a block holds blank lines \
            of its own, the header starts with {v:2} and a "--- next block ---" line separates the \
            blocks instead. Returns the text — for an empty note (no title, tags or words), one \
            sentence saying it is empty, naming it, in place of empty text. With with_ids: true it returns \
            JSON instead — the note's blocks in order, each with its block_id, its name if the \
            author named it, shown_take_id (the take the block shows), every take (take_id, label, \
            chosen, text — each text once, on its take) and its comments — the ids add_take, \
            add_comment and save_lens address — plus the note's \
            entry_date, its tag_ids and tags (the paths of the tags the note itself wears, as the \
            header lists them), its word_target when it has one (set_word_target sets it) and the \
            books (and chapters) holding it that you can read. Ids are live: the \
            author's own merges and divides make new blocks, so an id can go stale between calls \
            (a write with a stale id is refused) — read again to get current ids. with_commits: true \
            adds each take's commits (saved moments), newest first, with their text; past about \
            100,000 characters of commit text, older ones say text_omitted — fetch those by \
            commit_ids (up to 20 per call). More, each by asking: include_archived: true (archived \
            takes join each block's takes, marked archived); with_tray: true (the note's tray — \
            deleted blocks and takes, kept 30 days; put_back restores one); with_lineage: true \
            (each block's lineage — what it was divided, merged or copied from or into — and each \
            take's parent_take_id; a relative outside what you can read is left out, and \
            beyond_reach says so — a take's parent you can't read shows only \
            parent_beyond_grant); with_lenses: true (its saved lenses and the take each shows per block); \
            with_versions: true (its saved versions — version_id reads one, in either form). \
            lens_id reads the note through one of its lenses, in either form: each block shows the \
            take the lens shows there, else its chosen take; with with_ids each block's \
            shown_take_id is that take and via says which ("lens" or "chosen"), and chosen still \
            marks the note's own chosen take. Big notes read in pages: pass limit (blocks per page, \
            1–200), then each answer's next_cursor as cursor until none comes back (a cursor alone \
            reads 50). A page also ends once the answer reaches about 32,000 characters (a block is \
            never split; a single larger block comes alone), and commit text rides in what is left \
            of that; the first page says block_count. Pages imply with_ids; with_tray and \
            with_versions ride the first page, and each page's lenses pick only among its own \
            blocks. Pages are read one at a time, \
            not as a snapshot — if the note may have changed, read it again. A note shared once is \
            read in one call. ids_only: true gives each take without its text, with its sha256 \
            instead — page it to check a whole note against your source cheaply. \(digestSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note's id."]),
                "with_ids": .object(["type": "boolean",
                                     "description": "Return JSON with block and take ids (default false)."]),
                "with_commits": .object(["type": "boolean",
                                         "description": "Add each take's commits (implies with_ids)."]),
                "commit_ids": .object(["type": "array", "items": .object(["type": "string"]), "maxItems": 20,
                                       "description": "Commits whose full text to include (implies with_ids)."]),
                "include_archived": .object(["type": "boolean",
                                             "description": "Include archived takes (implies with_ids)."]),
                "with_tray": .object(["type": "boolean",
                                      "description": "Add the note's tray of deleted things (implies with_ids)."]),
                "with_lineage": .object(["type": "boolean",
                                         "description": "Add lineage and take ancestry (implies with_ids)."]),
                "with_lenses": .object(["type": "boolean",
                                        "description": "Add the note's saved lenses (implies with_ids)."]),
                "with_versions": .object(["type": "boolean",
                                          "description": "Add the note's saved versions (implies with_ids)."]),
                "version_id": .object(["type": "string",
                                       "description": "Read this saved version of the note instead."]),
                "lens_id": .object(["type": "string",
                                    "description": "Read the note through this lens of it (with_lenses lists them)."]),
                // VX-256 (VX-336 U7): pages, and the digests in place of the words.
                "limit": .object(["type": "integer", "minimum": 1, "maximum": 200,
                                  "description": "Blocks per page (default 50); asks for pages (implies with_ids)."]),
                "cursor": .object(["type": "string",
                                   "description": "next_cursor from the previous page (implies with_ids)."]),
                "ids_only": .object(["type": "boolean",
                                     "description": "Each take's sha256 instead of its text (implies with_ids)."]),
            ]),
            "required": .array(["note_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let search = MCPToolDeclaration(
        name: "search", rung: .read, title: "Search",
        description: """
            Full-text search over the notes and books shared with this client (Variorum's own \
            search: every word must match, "quoted phrases" stay together, #tag/path filters by \
            tag). Narrow with book_id (a book or a gathering) or note_id. include_commits: true also \
            searches commits (saved \
            moments' text) — those passages carry a commit_id and saved_at. include_archived: true \
            also searches archived notes, books and takes (marked archived). Returns JSON passages: \
            the note, the block, and the words around each match (matches wrapped in **).
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "query": .object(["type": "string", "description": "What to search for."]),
                "book_id": .object(["type": "string", "description": "Search only this book."]),
                "note_id": .object(["type": "string", "description": "Search only this note."]),
                "include_commits": .object(["type": "boolean",
                                            "description": "Also search commits (default false)."]),
                "include_archived": .object(["type": "boolean",
                                             "description": "Also search archived things (default false)."]),
                "limit": .object(["type": "integer", "minimum": 1, "maximum": 50,
                                  "description": "Most passages to return (default 20)."]),
            ]),
            "required": .array(["query"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope,
        // Round 1 F1: search never serves a once grant, so a once-only
        // standing is never offered it.
        needsStandingReach: true)

    static let exportNote = MCPToolDeclaration(
        name: "export_note", rung: .read, title: "Export a note as plain text",
        description: """
            One note as plain prose: each block's chosen take, joined as the note reads — no \
            alternates, no header. Returns the text — for an empty note (no words), one sentence \
            saying it is empty, naming it, in place of empty text.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note's id."]),
            ]),
            "required": .array(["note_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-261 (VX-336 U7 — D-261-1/2, F-261-1 (a)): a client reads its OWN
    /// recent acts from the activity log (`MCPOwnActivity`), to learn whether
    /// a call landed after a dropped connection or a lost context.
    static let listMyActivity = MCPToolDeclaration(
        name: "list_my_activity", rung: .read, title: "List my recent activity",
        description: """
            What this client did in Variorum, newest first, from its activity log: each act's \
            tool, whether it was allowed or refused, when, and the id it named (for a note or book \
            it made, the book or wing it was made in). An allowed act also says what its target was \
            called at the time; a refused one never does, and names only an id you sent; a \
            show_in_app that was offered rather than shown says offered: true. Use it \
            after a dropped call or a lost context to learn whether a call landed — for a made \
            note, look for its title with list_notes (two rows with one title mean two notes). It \
            lists every session under this client's name since the author last approved it, never \
            another client's. Reads join with include_reads: true. The log keeps the library's \
            last 500 acts across all clients. Paged — pass next_cursor back as cursor. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "include_reads": .object(["type": "boolean",
                                          "description": "Also list reads (default false)."]),
                "cursor": .object(["type": "string", "description": "next_cursor from the previous page."]),
                "limit": .object(["type": "integer", "minimum": 1, "maximum": 200,
                                  "description": "Page size (default 50)."]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope,
        listedWhenApproved: true)

    /// **VX-392 (VX-348 U5 — her ruling R-VX348-5, the run record
    /// `notes/plans/fixes/vx-348-prelaunch-sweep.md` §U5):** the wings this
    /// client holds a grant on — the one listing that names a wing that holds
    /// nothing, so a client granted an empty wing can make its first write
    /// there. The client's OWN grants only (no oracle arises: an ungranted
    /// wing is simply absent), each wing's counts exactly what `list_notes`
    /// and `list_books` would list in it.
    static let listWings = MCPToolDeclaration(
        name: "list_wings", rung: .read, title: "List wings",
        description: """
            The Variorum wings shared with this client — a wing is a separate library in Variorum; \
            this lists every wing you hold a grant on, empty ones too, Home first. Each has its \
            wing_id ("" is Home) — what create_note, create_book, import_document, list_notes, \
            move_note_to_wing and show_in_app take as wing_id — and its name; rungs (what you may do \
            in it now: read, suggest, write_new, edit, each including those before it); duration \
            (how long the grant giving those rungs lasts: "once", "until_disconnect" or "always"); \
            grants (each grant you hold on it, strongest first: rung and duration); and notes, books \
            and gatherings (how many list_notes and list_books would show there now, archived ones \
            aside). A wing you reach only through a book or a note grant inside it is not listed — \
            list_books and list_notes give those wing_ids. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([:]),
            "additionalProperties": false,
        ]),
        scopes: [.wing],
        grantOnly: true)

    /// **VX-817 (VX-827 U1 — the run record `notes/plans/fixes/vx-827-lineage.md`,
    /// P-U1-a…g sustained; her VX-817 fence line: an edge appears ONLY when
    /// BOTH its ends are within the client's read reach):** the other notes
    /// one of this note's blocks is joined to by ONE edge — `Queries.lineagePeers`
    /// filtered through the one read rule; a peer beyond reach is simply
    /// absent, and `beyond_reach` says the list is scoped.
    static let listNoteLineage = MCPToolDeclaration(
        name: "list_note_lineage", rung: .read, title: "List a note's lineage",
        description: """
            The other notes a note is joined to by lineage, one step away: notes holding a copy of \
            some of its text (a divided or extracted block moved to another note, a duplicate, a \
            copy to another wing), notes holding what its text was copied from, and notes linked \
            to it as versions. Returns JSON: note_id and title, then copies, originals and versions \
            — each a list of notes (note_id, title, wing_id, archived) with their links: block_id \
            (this note's block), peer_block_id (the other note's block), origin_op (divide, merge, \
            extract, pool_copy, or manual for a duplicate or copy) and at (when the link was made). \
            A duplicate is in copies by every block and in versions by one. One step only: a note \
            reached only through another note is not listed — ask about that note; a block's \
            history inside this note is read_note's with_lineage, and its saved versions are \
            read_note's with_versions. Only notes you can read are listed, and beyond_reach says \
            so. note_ids (1 to \(MCPWriteTools.listCap) notes, instead of note_id) reads each \
            note in turn, each its own read (a once grant covers one note); it returns results — \
            one per note, in the order given: that note's answer, or note_id with refused — and \
            landed_count and refused_count.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note."]),
                "note_ids": .object([
                    "type": "array",
                    "description": "Up to \(MCPWriteTools.listCap) notes, instead of note_id — each its own read.",
                    "items": .object(["type": "string"]),
                ]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    // MARK: - VX-811 — the read rung's one write: a set of notes proposed to a book (the VX-808 run, Unit B2)

    /// **`propose_notes_to_book`** (her VX-811 rulings 2/3/6, A-808-8): each
    /// note waits at the book's Arrivals for the author to add or dismiss; READ
    /// reach on every note and on the book; an optional reason per note, shown
    /// on the waiting row. PROVISIONAL words (the B2 bundle).
    static let proposeNotesToBook = MCPToolDeclaration(
        name: "propose_notes_to_book", rung: .read, title: "Propose notes to a book",
        description: """
            Propose notes to a book: each note waits at the book's Arrivals for the author to add \
            or dismiss, so the author can go through a set of notes you picked. It needs only \
            read: the book and each note must be shared with you. Nothing joins the book until the \
            author adds it, and a full book still takes proposals. reason (optional) says why, \
            for every note; reasons (optional) maps a note_id to its own reason instead; a reason \
            holds at most \(ArrivalProvenance.reasonCap) characters and shows on the waiting row. \
            note_ids (1 to \(MCPWriteTools.listCap) notes) are each their own act with their own undo \
            for the author, one refusing never stopping the rest (a once grant covers one note). A \
            note already waiting answers changed: false; a note already in the book, one taken out \
            of it, one of another wing, a finished book and a gathering are refused in words. \
            Returns JSON: results (one per note, in order: note_id, book_id and changed, or note_id \
            with refused), landed_count, refused_count and waits.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_ids": .object([
                    "type": "array",
                    "description": "The notes to propose (1 to \(MCPWriteTools.listCap)) — each its own act.",
                    "items": .object(["type": "string"]),
                ]),
                "book_id": .object(["type": "string", "description": "The book whose Arrivals they wait at."]),
                "reason": .object(["type": "string", "description": "Why, for every note (optional)."]),
                "reasons": .object([
                    "type": "object",
                    "description": "A note_id (one of note_ids) to its own reason (optional; overrides reason).",
                    "additionalProperties": .object(["type": "string"]),
                ]),
            ]),
            "required": .array(["note_ids", "book_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing], writes: true)

    // MARK: - The SUGGEST rung (U2 — "it cannot touch a word you wrote")

    static let addTake = MCPToolDeclaration(
        name: "add_take", rung: .suggest, title: "Add a take",
        description: """
            Add a new take (an alternative text) to one block, at the END of its fan. The take is \
            \(suggestedLabelRule), so the author sees who suggested it; it is never chosen and \
            never locked — the author's text is never touched; they choose. Get block ids from \
            read_note with with_ids: true. Returns JSON with the new take_id and its sha256. \
            \(digestSentence) \(nullSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "block_id": .object(["type": "string", "description": "The block to add a take to."]),
                "text": .object(["type": "string", "description": """
                    The take's text. An empty text adds a blank take: a lens that shows it shows the \
                    block as an empty line.
                    """]),
                "label": .object(["type": "string", "description": "A short label, e.g. \"english\"."]),
            ]),
            "required": .array(["block_id", "text"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let addComment = MCPToolDeclaration(
        name: "add_comment", rung: .suggest, title: "Comment on a block",
        description: """
            Leave a working comment on one block (it shows in the block's gutter; the text is \
            untouched). Returns JSON with the comment_id.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "block_id": .object(["type": "string", "description": "The block to comment on."]),
                "text": .object(["type": "string", "description": "The comment."]),
            ]),
            "required": .array(["block_id", "text"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-184 U3 (VX-173): `add_take` as ONE act for many blocks of one note.
    static let addTakes = MCPToolDeclaration(
        name: "add_takes", rung: .suggest, title: "Add takes to many blocks",
        description: """
            Add many takes in one act: each item adds a new take (an alternative text) to one block \
            of note_id, at the END of that block's fan, exactly as add_take does — \
            \(suggestedLabelRule) — never chosen and never locked; an empty text adds a blank take. \
            Every block must be a block of that note (read_note with \
            with_ids: true gives the ids). One call carries at most 200 takes. All or nothing: if \
            any item can't land, none does, and the refusal names the item. The whole batch is one \
            undo for the author. Returns JSON with the new take_ids, in the items' order, and takes: \
            per item its take_id, block_id, label as stored, and sha256. \(digestSentence) \
            \(nullSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note every block belongs to."]),
                "takes": .object([
                    "type": "array", "minItems": 1, "maxItems": .int(MCPWriteTools.batchCap),
                    "description": "The takes, in order (at most 200).",
                    "items": .object([
                        "type": "object",
                        "properties": .object([
                            "block_id": .object(["type": "string", "description": "The block to add this take to."]),
                            "text": .object(["type": "string",
                                             "description": "The take's text (empty: a blank take)."]),
                            "label": .object(["type": "string", "description": "A short label, e.g. \"english\"."]),
                        ]),
                        "required": .array(["block_id", "text"]),
                    ]),
                ]),
            ]),
            "required": .array(["note_id", "takes"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-184 U3 (VX-173): `add_comment` as ONE act for many blocks of one note.
    static let addComments = MCPToolDeclaration(
        name: "add_comments", rung: .suggest, title: "Comment on many blocks",
        description: """
            Leave many working comments in one act, each on one block of note_id (it shows in the \
            block's gutter; the text is untouched), exactly as add_comment does. Every block must be \
            a block of that note. One call carries at most 200 comments. All or nothing: if any \
            item can't land, none does, and the refusal names the item. The whole batch is one undo \
            for the author. Returns JSON with the new comment_ids, in the items' order.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note every block belongs to."]),
                "comments": .object([
                    "type": "array", "minItems": 1, "maxItems": .int(MCPWriteTools.batchCap),
                    "description": "The comments, in order (at most 200).",
                    "items": .object([
                        "type": "object",
                        "properties": .object([
                            "block_id": .object(["type": "string", "description": "The block to comment on."]),
                            "text": .object(["type": "string", "description": "The comment."]),
                        ]),
                        "required": .array(["block_id", "text"]),
                    ]),
                ]),
            ]),
            "required": .array(["note_id", "comments"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-184 U3 (VX-188, R-VX188-1): at suggest, a client deletes only a
    /// comment Variorum has on file as its own.
    static let deleteComment = MCPToolDeclaration(
        name: "delete_comment", rung: .suggest, title: "Delete your comment",
        description: """
            Delete a comment. With suggest you may delete only a comment you left (with add_comment \
            or add_comments) whose words no one has changed since you wrote them; any other is \
            refused — the author's, another client's, one left before Variorum kept a record of its \
            words, or one whose words were changed after you wrote them (by the author on any \
            device, or by another client). With edit on the note you may delete any comment. \
            Nothing is destroyed: the comment joins the block's \
            deleted comments, where the author can bring it back (so can restore_comment), and the \
            delete is one undo for them. Get comment ids from read_note with with_ids: true. \
            Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "comment_id": .object(["type": "string", "description": "The comment to delete."]),
            ]),
            "required": .array(["comment_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope,
        destructive: true)

    static let saveLens = MCPToolDeclaration(
        name: "save_lens", rung: .suggest, title: "Save a lens",
        // VX-253 (VX-336 U5a): three explicit fills — take_ids, label, pin_chosen.
        description: """
            Save a named lens on a note: a way of reading it that shows other takes in place of \
            the chosen ones, at most one take per block. A lens never changes what the note shows \
            by default. Fill it explicitly, in any of three ways: take_ids (the take to show on \
            each block you name), label (each block shows its take with that label), or \
            pin_chosen: true (each block keeps the take the note shows now, even if the author \
            later chooses another). take_ids may ride with label or pin_chosen: they are applied \
            first, block by block, and the rule fills every other block; label and pin_chosen \
            don't combine. A label matches a take's label exactly as stored, and your own \
            suggested takes by their own part: "english" also matches "<your client name> · \
            english" and older takes' "<your client name> · suggested · english" — never another \
            client's. A block with no take of that label shows its chosen take and is listed in \
            unmatched_blocks (the first 200; unmatched_count counts them all). If a block that \
            take_ids doesn't cover has two or more takes with that label, nothing is saved: the \
            refusal names those blocks and their matching takes — call again with the same label \
            and take_ids for exactly those blocks. A label no take in the note wears is refused. \
            Returns JSON with the lens_id.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note."]),
                "name": .object(["type": "string", "description": "The lens's name."]),
                "take_ids": .object(["type": "array", "items": .object(["type": "string"]),
                                     "description": "The take to show per block, one per block (applied first)."]),
                "label": .object(["type": "string", "description": """
                    Show each other block's take with this label (exactly as stored; your own \
                    suggestions also by their own part).
                    """]),
                "pin_chosen": .object(["type": "boolean", "description": """
                    true: each other block keeps the take the note shows now.
                    """]),
            ]),
            "required": .array(["note_id", "name"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    // MARK: - The WRITE NEW rung (U2 — "make new notes, apply tags and build books")

    static let createNote = MCPToolDeclaration(
        name: "create_note", rung: .writeNew, title: "Create a note",
        description: """
            Create a new note inside a shared book (book_id — it joins the book at its end) or a \
            shared wing (wing_id; "" is Home — it lands bookless; list_wings gives the wing_id of every \
            wing shared with you, empty ones too). book_id may name a shared gathering: the note lands \
            bookless in its wing wearing the tags its rule needs, so the gathering shows it — and where \
            only a star gets a note in, it is born starred (one of the author's stars) and the answer \
            says \(MCPWriteTools.starredMintKey): true. Give EITHER text (plain prose: \
            each paragraph becomes a block) OR blocks (structured: each block's shown text exactly \
            — a blank line inside it stays inside the one block — with an optional name and its \
            other takes, each with an optional label). Each label is stored as given (trimmed; a \
            blank label is none) — \(labelNotPrefixed). entry_date (yyyy-MM-dd) sets the \
            note's date, e.g. for old journal entries. section_id (with book_id) files the note \
            under one of that book's chapters in the same call (list_notes or create_section \
            gives chapter ids). Returns JSON with the note_id, its block_ids, and blocks: per \
            block its block_id, the shown_take_id, and every take in fan order (take_id, label \
            where it has one, and sha256), the shown one included — no read_note needed to learn \
            them. tags (paths, e.g. ["percy/pt-en"]) tags the note as it is born: each tag adopted or \
            created by path in the note's wing exactly as apply_tag does, in the same act and the same \
            undo, so books that collect by them hear the new note. Its tag_ids and tags (their paths) \
            list every tag the note wears once it lands — yours first, in the order given, then a \
            book's outflow or a gathering's rule tags, each once — so there is nothing to tag again. \
            \(digestSentence) \
            \(nullSentence) With \
            text, Variorum splits the prose into blocks by its own setting; to verify byte for \
            byte, send blocks.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "title": .object(["type": "string", "description": "The note's title."]),
                "text": .object(["type": "string", "description": "The note's text, as plain prose."]),
                "blocks": .object([
                    "type": "array",
                    "description": "The note's blocks, in order (instead of text).",
                    "items": .object([
                        "type": "object",
                        "properties": .object([
                            "text": .object(["type": "string", "description": "The block's shown text."]),
                            "name": .object(["type": "string", "description": "A name for the block."]),
                            "takes": .object([
                                "type": "array",
                                "description": "Other takes, joining the block's fan (never chosen).",
                                "items": .object([
                                    "type": "object",
                                    "properties": .object([
                                        "text": .object(["type": "string",
                                                         "description": "The take's text (empty: a blank take)."]),
                                        "label": .object(["type": "string"]),
                                    ]),
                                    "required": .array(["text"]),
                                ]),
                            ]),
                        ]),
                        "required": .array(["text"]),
                    ]),
                ]),
                "entry_date": .object(["type": "string", "description": "The note's date, yyyy-MM-dd."]),
                "book_id": .object(["type": "string", "description": "Create it in this book (or gathering)."]),
                "section_id": .object(["type": "string",
                                       "description": "File it under this chapter of book_id (with book_id only)."]),
                "wing_id": .object(["type": "string", "description": "Create it bookless in this wing."]),
                "tags": .object([
                    "type": "array",
                    "description": "Tag paths the note is born wearing (e.g. \"percy/pt-en\"); a missing tag is created.",
                    "items": .object(["type": "string"]),
                ]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing, .gathering])

    static let importDocument = MCPToolDeclaration(
        name: "import_document", rung: .writeNew, title: "Import a document",
        description: """
            Import text in the Variorum document format (what read_note returns): a header \
            {t:"title"} {#tag/path}, paragraphs as blocks, "--- Alternates for this block ---" \
            sections as extra takes, each labeled as its take: line says — \(labelNotPrefixed); \
            with {v:2} first in the header, "--- next block ---" lines \
            separate the blocks and blank lines stay inside them. Either one `document` into a shared book or gathering \
            (book_id — into a gathering it lands bookless, wearing what its rule needs, as create_note says) or wing \
            (wing_id — list_wings gives every shared wing's), or a whole `book` {name, chapters: [{name, documents}], documents} into a \
            shared wing. section_id (with book_id) files the document's note under one of that book's chapters in the \
            same call, as create_note does (list_notes or create_section gives chapter ids); a book brings its own \
            chapters in book.chapters. One import is one undo for the author. Returns JSON with the new ids — \
            for one document also blocks, as create_note answers them (each block's shown_take_id \
            and every take's take_id, label and sha256), and tag_ids and tags (their paths): every \
            tag the note wears, the header's first, then a book's outflow or a gathering's rule tags; for a book, its \
            book_id, note_ids and chapter_ids, and notes: one per note, in note_ids' order, with its note_id, \
            block_ids and blocks as create_note answers them (every take's take_id, label and sha256). \
            \(digestSentence) \(nullSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "document": .object(["type": "string", "description": "One note in the format."]),
                "book": .object([
                    "type": "object",
                    "description": "A whole book: its name, its chapters' documents, and unfiled documents.",
                    "properties": .object([
                        "name": .object(["type": "string"]),
                        "chapters": .object(["type": "array", "items": .object([
                            "type": "object",
                            "properties": .object([
                                "name": .object(["type": "string"]),
                                "documents": .object(["type": "array", "items": .object(["type": "string"])]),
                            ]),
                        ])]),
                        "documents": .object(["type": "array", "items": .object(["type": "string"])]),
                    ]),
                ]),
                "book_id": .object(["type": "string",
                                    "description": "Import the document into this book (or gathering)."]),
                "section_id": .object([
                    "type": "string",
                    "description": "File the document's note under this chapter of book_id (one document, with book_id only).",
                ]),
                "wing_id": .object(["type": "string", "description": "Import into this wing (\"\" is Home)."]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing, .gathering])

    static let applyTag = MCPToolDeclaration(
        name: "apply_tag", rung: .writeNew, title: "Tag a note",
        description: """
            Apply a tag to a note by its path (e.g. "percy/pt-en"); a missing tag is created in the \
            note's wing. Books that collect by that tag hear it, as when the author tags. Returns \
            JSON with the tag_id and changed — false when the note already wore the tag: nothing \
            was written and there is nothing to undo. \(MCPWriteTools.listFormSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note."]),
                "note_ids": MCPWriteTools.noteIDsProperty,
                "tag": .object(["type": "string", "description": "The tag's path."]),
            ]),
            "required": .array(["tag"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let createBook = MCPToolDeclaration(
        name: "create_book", rung: .writeNew, title: "Create a book",
        description: """
            Create a new, empty book in a shared wing ("" is Home). list_wings gives the wing_id of \
            every wing shared with you, empty ones too. order (optional) is the order it shows its \
            notes in, as set_book_order sets it — e.g. {"sort_field": "entry_date", "sort_dir": \
            "desc"}; without it a book keeps its notes in the order they are added. Returns JSON \
            with the book_id (and the order, when you gave one).
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "name": .object(["type": "string", "description": "The book's name."]),
                "wing_id": .object(["type": "string", "description": "The wing (\"\" is Home)."]),
                "order": orderOption,
            ]),
            "required": .array(["name", "wing_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    /// VX-769 (the VX-771 run, batch 3 — R-771-B; PROVISIONAL P-771-2: its
    /// own tool, `create_book`'s shape untouched): a gathering born with its
    /// rule, in `set_book_rule`'s grammar; the rule the author's after birth.
    static let createGathering = MCPToolDeclaration(
        name: "create_gathering", rung: .writeNew, title: "Create a gathering",
        description: """
            Create a gathering in a shared wing ("" is Home; list_wings gives the wing_id of every \
            wing shared with you): a saved rule that shows every note of the wing it matches and \
            holds none of its own — a note joins when it comes to match (apply_tag) and leaves \
            when it no longer does (remove_tag), so it is the place for a board. rule is required, \
            written as set_book_rule writes one: tags by path, e.g. {"or": [{"tag": "board"}, \
            {"tag": "board/doing"}]}; {"star": true} for starred; {"not": …}. A missing tag is \
            created in the wing. Making it moves no note into or out of any book. After this its \
            rule is the author's: set_book_rule doesn't change a gathering's rule. lanes \
            (optional) are the groups it shows its notes in, as set_gathering_lanes sets them — \
            e.g. rule {"or": [{"tag": "week/monday"}, {"tag": "week/tuesday"}]} with lanes \
            ["week/monday", "week/tuesday"] for a lane per day. One undo for the author. Returns \
            JSON with the gathering_id, its rule as stored, its lanes (when you gave some) and \
            notes — how many notes it gathers that you can read, as list_books counts them.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "name": .object(["type": "string", "description": "The gathering's name."]),
                "wing_id": .object(["type": "string", "description": "The wing (\"\" is Home)."]),
                "rule": .object(["description": "What it gathers: the rule (one term), as set_book_rule takes it."]),
                // VX-1079 (the VX-1085 run, batch 6): its birth lanes.
                "lanes": lanesProperty,
            ]),
            "required": .array(["name", "wing_id", "rule"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    static let addNoteToBook = MCPToolDeclaration(
        name: "add_note_to_book", rung: .writeNew, title: "Add a note to a book",
        description: """
            Add a note to a book (at its end), optionally filed under one of the book's chapters \
            (section_id — from list_notes or create_section). Both must be shared with this client \
            at write new; with read alone, propose_notes_to_book sends notes to the book's Arrivals \
            for the author to add instead. A book that owns its notes takes no note another book holds, and a note \
            such a book owns joins no other book: the refusal says which in the author's words, or, \
            when what holds the note is beyond your reach, in one fixed sentence that names nothing \
            (the author can add it in Variorum). Returns JSON; its tag_ids and tags (their paths) \
            list every tag the note wears once it is in the book — its own first, then the book's \
            outflow — so there is nothing to tag again.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note."]),
                "book_id": .object(["type": "string", "description": "The book."]),
                "section_id": .object(["type": "string", "description": "File it under this chapter of the book."]),
            ]),
            "required": .array(["note_id", "book_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    static let createSection = MCPToolDeclaration(
        name: "create_section", rung: .writeNew, title: "Add a chapter",
        description: """
            Add a chapter (a section) at the end of a shared book's chapter order. Notes are filed \
            under it with add_note_to_book's section_id. Returns JSON with the section_id.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book."]),
                "name": .object(["type": "string", "description": "The chapter's name."]),
            ]),
            "required": .array(["book_id", "name"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    // MARK: - The EDIT rung (U3 — "it can also edit takes — with a commit before and after every change")

    static let editTake = MCPToolDeclaration(
        name: "edit_take", rung: .edit, title: "Edit a take",
        description: """
            Change one take's text, in either of two forms. Pass one form, never both. WHOLE: text (the \
            take's whole new text) with expected_text — the take's WHOLE text EXACTLY as you read it \
            (read_note with with_ids: true), never a part of it; if it doesn't match (the author changed it \
            since, or you sent only part of it), the edit is refused, nothing is written, and the refusal \
            says how the two differ — read again. REPLACE: old_str and new_str — old_str must occur EXACTLY \
            ONCE in the take's current text, matched byte for byte (none, or more than one, is refused naming \
            the count — give more of the text around it), and new_str takes its place ("" removes it); it is \
            found in the take as it stands when the edit lands, so the author's latest typing is included. \
            A result that would leave the take blank is refused. Variorum first commits the words it replaces, named \
            "before <your client name>'s edit" (unless they are already the take's latest commit, or \
            the take is blank and was never committed — then the answer has no before_commit_id), and \
            then the new text, named "after <your client name>'s edit", so the author can always \
            compare and come back; these commits stay even if the edit is undone. Writing the text the \
            take already has changes nothing (changed: false). The edit is one undo for the author. \
            Returns JSON with the commit ids and sha256, the take's text as it now stands. \
            \(digestSentence) \(nullSentence) \(spellingSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The take to edit."]),
                "text": .object([
                    "type": "string", "description": "WHOLE form: the take's whole new text (with expected_text).",
                ]),
                "expected_text": .object([
                    "type": "string",
                    "description": "WHOLE form: the take's whole current text, exactly as read (with text).",
                ]),
                // VX-761 (the VX-771 run, batch 2 — PROVISIONAL P-771-10).
                "old_str": .object([
                    "type": "string",
                    "description": "REPLACE form: the exact passage to replace — it must occur exactly once in the take (with new_str).",
                ]),
                "new_str": .object([
                    "type": "string",
                    "description": "REPLACE form: what takes the passage's place; \"\" removes it (with old_str).",
                ]),
            ]),
            // VX-761: either form — only the take is always required; the call
            // door refuses a mixed or half form in words.
            "required": .array(["take_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her divide on the wire, with her divide sheet's presets and its
    /// per-take placement (`MCPWriteTools+DivideForms`; R-1166-3).
    static let divideBlock = MCPToolDeclaration(
        name: "divide_block", rung: .edit, title: "Divide a block",
        description: """
            Divide one block in two. Cuts are named by quoted words, never offsets, read in the text as it \
            stands when the divide lands (read_note with with_ids: true gives every take's text), and fall \
            exactly where the words begin. Two forms, never both in one call. second_half_starts_with: the \
            block's shown take is cut where these words begin (they must appear exactly once in that text), \
            and takes says where its other takes go — "top" (the default, as the author's own divide does) \
            keeps each whole on the first block, "bottom" on the second, "both" copies each onto both (a take \
            with no text stays behind under top and bottom). Or cuts: one entry per take you place — \
            {take_id, second_half_starts_with} cuts that take where those words begin in its own text, \
            {take_id, whole_on: "first" or "second"} sends it whole to that block; a take not named stays \
            with the original block; each block needs a take, so cut one or send takes to both. On a block \
            with one take either form is the plain divide: the block keeps its id as the first half. \
            Otherwise the original is kept in the note's history and both halves are new blocks — ids \
            change; read again. Each new block shows the shown take's half where it has one, else its first \
            take. One undo for the author. Returns JSON with both block ids and counts: kept_on_top or \
            kept_below with stayed_behind, copied_to_both, or for cuts: cut, whole_on_first, \
            whole_on_second and stayed_behind.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "block_id": .object(["type": "string", "description": "The block to divide."]),
                "second_half_starts_with": .object([
                    "type": "string",
                    "description": "The words the second block begins with, in the block's shown take (not with cuts).",
                ]),
                "takes": .object([
                    "type": "string", "enum": .array(["top", "bottom", "both"]),
                    "description": "With second_half_starts_with: where the other takes go — top (default), bottom, or both.",
                ]),
                "cuts": .object([
                    "type": "array", "minItems": .int(1), "maxItems": .int(MCPWriteTools.listCap),
                    "items": .object([
                        "type": "object",
                        "properties": .object([
                            "take_id": .object(["type": "string", "description": "One of the block's takes."]),
                            "second_half_starts_with": .object([
                                "type": "string",
                                "description": "Cut this take where these words begin in its own text.",
                            ]),
                            "whole_on": .object([
                                "type": "string", "enum": .array(["first", "second"]),
                                "description": "Send this take whole to the first or the second block.",
                            ]),
                        ]),
                        "required": .array(["take_id"]),
                        "additionalProperties": false,
                    ]),
                    "description": "Each take you place, once (instead of second_half_starts_with).",
                ]),
            ]),
            // R-1166-3: one form or the other — the call door refuses a mixed
            // form in words; a call with neither is missing its words.
            "required": .array(["block_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her merge on the wire, with her merge sheet's presets and its hand
    /// pairing (`MCPWriteTools+MergeForms`; R-1166-3).
    static let mergeBlocks = MCPToolDeclaration(
        name: "merge_blocks", rung: .edit, title: "Merge two blocks",
        description: """
            Merge two ADJACENT blocks of one note (first_block_id directly before second_block_id) \
            into one new block. The two sources stay in the note's history; the merged block has a NEW \
            id. Two forms, never both in one call. takes: "all" (the default, as the author's own merge \
            does) joins the two shown takes by a newline and brings every other take along whole; \
            "shown" joins only the two shown takes, and the other takes stay with the sources. Or name \
            each take (read_note with with_ids: true lists every block's takes): each entry in pairings \
            — {first_take_id, a take of the first block; second_take_id, a take of the second; join: \
            "newline" (the default), "space" or "none"} — becomes one joined take, and each id in \
            carry_take_ids, a take of either block, rides whole with its label. A take goes in one \
            pairing or one carry at most; name at least one; a take not named stays with the sources. \
            The merged block shows the pairing of the two shown takes when you give it, else your first \
            pairing, else the first carried take (the first block's before the second's). One undo for \
            the author. Returns JSON with its block_id and counts: carried for takes "all", or paired, \
            carried and stayed_behind.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "first_block_id": .object(["type": "string", "description": "The earlier block."]),
                "second_block_id": .object(["type": "string", "description": "The block right after it."]),
                "takes": .object([
                    "type": "string", "enum": .array(["all", "shown"]),
                    "description": "Which takes come along — all (default) or only the two shown (not with pairings).",
                ]),
                "pairings": .object([
                    "type": "array", "maxItems": .int(MCPWriteTools.listCap),
                    "items": .object([
                        "type": "object",
                        "properties": .object([
                            "first_take_id": .object(["type": "string", "description": "A take of the first block."]),
                            "second_take_id": .object([
                                "type": "string", "description": "A take of the second block.",
                            ]),
                            "join": .object([
                                "type": "string", "enum": .array(["newline", "space", "none"]),
                                "description": "How the two meet: newline (default), space, or none.",
                            ]),
                        ]),
                        "required": .array(["first_take_id", "second_take_id"]),
                        "additionalProperties": false,
                    ]),
                    "description": "Each joined take the merged block gets, one take of each block (instead of takes).",
                ]),
                "carry_take_ids": .object([
                    "type": "array", "maxItems": .int(MCPWriteTools.listCap),
                    "items": .object(["type": "string"]),
                    "description": "Takes of either block that ride whole onto the merged block (instead of takes).",
                ]),
            ]),
            // R-1166-3: one form or the other — the call door refuses a mixed
            // form in words; a call naming neither form is the default, `takes: "all"`.
            "required": .array(["first_block_id", "second_block_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her Extract on the wire (`MCPWriteTools+Passages`), in the shape
    /// R-1166-4 fixes.
    static let extractBlock = MCPToolDeclaration(
        name: "extract_block", rung: .edit, title: "Extract a passage into its own block",
        description: """
            Make a passage of one block's shown take a block of its own, right beside it — the \
            author's Extract. Pass exactly one of: starts_with — the passage runs from these words to \
            the END of the shown take, and the new block stands right after this one; or ends_with — \
            the passage runs from the START of the take through these words, and the new block stands \
            right before it. The quoted words must occur exactly once in the shown take, matched byte \
            for byte, in its text as it stands when the extract lands (read_note with with_ids: true \
            gives it); none, or more than one, is refused naming the count — give more of the words \
            around them. The cut falls exactly at their edge; whitespace at the cut and at the passage's \
            far end is trimmed (a blank line at the cut stays with the earlier block). A passage that is all of the take's words \
            is refused: move_block moves a whole block. This block keeps its id and every other take — \
            only the shown take loses the passage, and other_takes_untouched counts the takes that keep \
            their copy. The new block is recorded as derived from this one, and the extract is one \
            undo for the author. Returns JSON with new_block_id, new_take_id and placed ("before" or \
            "after").
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "block_id": .object(["type": "string", "description": "The block whose shown take the passage leaves."]),
                "starts_with": .object([
                    "type": "string",
                    "description": "The words the passage begins with; it runs to the end of the take (not with ends_with).",
                ]),
                "ends_with": .object([
                    "type": "string",
                    "description": "The words the passage ends with; it runs from the start of the take (not with starts_with).",
                ]),
            ]),
            // R-1166-4: one locator or the other — the call door refuses both
            // or neither in words.
            "required": .array(["block_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her "Move into a New Take" on the wire (`MCPWriteTools+Passages`);
    /// the argument's name is P-1166-1.
    static let moveSpanToTake = MCPToolDeclaration(
        name: "move_span_to_take", rung: .edit, title: "Move a passage into a new take",
        description: """
            Move a passage out of one take into a NEW take on the same block — the author's Move into \
            a New Take. passage is the exact words to move: they must occur exactly once in the take's \
            current text, matched byte for byte (none, or more than one, is refused naming the count — \
            give more of the words around them); they are found in the take as it stands when the move \
            lands, so the author's latest typing is included. They leave the take exactly as quoted, \
            nothing trimmed, and the new take — at the end of the block's takes, unlabeled, never the \
            one the note shows — holds them. Variorum first commits the take's words as they were \
            (unless its latest commit already holds them — then the answer has no savepoint_commit_id), \
            so the author can always come back; that commit stays even if the move is undone. A passage \
            that is all of the take's words is refused: a take is never left blank (add_take makes a new \
            take of any text). The move is one undo for the author. Returns JSON with sha256 (the take's \
            text as it now stands), new_take_id and new_take_sha256. \(digestSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The take the passage leaves."]),
                "passage": .object([
                    "type": "string",
                    "description": "The exact words to move, as they stand in the take — they must occur exactly once.",
                ]),
            ]),
            "required": .array(["take_id", "passage"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her Move Take into a Block Below and Turn All Takes into Blocks on the
    /// wire (`MCPWriteTools+TakeBlocks`); the tool's name is P-1166-1.
    static let takeToBlock = MCPToolDeclaration(
        name: "take_to_block", rung: .edit, title: "Turn a take, or a block's other takes, into blocks",
        description: """
            Turn takes into blocks of their own — the author's Move Take into a Block Below and Turn \
            All Takes into Blocks. Pass exactly one of: take_id — that take becomes a block right below \
            its block; or block_id — every OTHER take of the block becomes a block below it, in the \
            order of the block's takes, while the take the block shows stays on it. Each new block holds \
            a copy of its take's words as they stand when the act lands (the author's latest typing \
            included) and its label — never its lock or its commits — gets a copy of the block's \
            comments, and is recorded as derived from the block. Each original take is archived on its \
            block, keeping its commits, label and lock (read_note with include_archived: true lists it; \
            unarchive_take brings it back) — nothing is deleted. A take with no text never becomes a \
            block: take_id refuses one, block_id skips them (skipped_blank_takes counts them). A block's \
            only take can't move out, and block_id on a block with no other take holding text is \
            refused. When take_id names the take the block shows, the block then shows another of its \
            takes, named by shown_take_id. The act is one undo for the author. Returns JSON — for \
            take_id: new_block_id, new_take_id, archived_take_id and shown_take_id; for block_id: \
            kept_take_id, blocks (each block_id, take_id and source_take_id, in order) and \
            skipped_blank_takes.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object([
                    "type": "string",
                    "description": "The take that becomes a block right below its block (not with block_id).",
                ]),
                "block_id": .object([
                    "type": "string",
                    "description": "The block whose other takes each become a block below it (not with take_id).",
                ]),
            ]),
            // One argument or the other — the call door refuses both or
            // neither in words.
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let moveBlock = MCPToolDeclaration(
        name: "move_block", rung: .edit, title: "Move a block",
        description: """
            Move a block: right after another block (after_block_id), right before one \
            (before_block_id), or to the start or end of a note (note_id, with at: "start" or \
            "end"; default end). Both notes must be shared with this client at edit, and in the same \
            wing. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "block_id": .object(["type": "string", "description": "The block to move."]),
                "after_block_id": .object(["type": "string", "description": "Put it right after this block."]),
                "before_block_id": .object(["type": "string", "description": "Put it right before this block."]),
                "note_id": .object(["type": "string", "description": "Put it in this note (with at)."]),
                "at": .object(["type": "string", "enum": .array(["start", "end"]),
                               "description": "Where in note_id (default end)."]),
            ]),
            "required": .array(["block_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let deleteBlock = MCPToolDeclaration(
        name: "delete_block", rung: .edit, title: "Delete a block",
        description: """
            Delete one block. Nothing is destroyed: it goes to the note's tray of deleted things, \
            every take with it, where the author can put it back (and it is one undo for them). \
            Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "block_id": .object(["type": "string", "description": "The block to delete."]),
            ]),
            "required": .array(["block_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let setBlockName = MCPToolDeclaration(
        name: "set_block_name", rung: .edit, title: "Name a block",
        description: """
            Give a block a name ("the opening") — a handle for talking about it; ids stay the only \
            address. A blank or null name clears it. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "block_id": .object(["type": "string", "description": "The block."]),
                "name": .object(["type": ["string", "null"], "description": "The name (blank or null clears)."]),
            ]),
            "required": .array(["block_id", "name"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// 13n-c U6 (VX-160 — VX-160, the brief §10's R1 · T1 · U1): the
    /// author's own Move to Wing, on the wire. Listed at EDIT (the source's
    /// rung) under any scope kind: a client short on the destination's write
    /// new is still offered it, and its refusal raises that wing's ask.
    static let moveNoteToWing = MCPToolDeclaration(
        name: "move_note_to_wing", rung: .edit, title: "Move a note to another wing",
        description: """
            Move a note to another wing (wing_id; "" is Home; list_wings gives every wing shared with \
            you, empty ones too) — each wing is a separate library, \
            so the note leaves every book it is in here, lands bookless in that wing's Pool, and \
            its tags come with it (a tag the other wing lacks is made there by its path). Needs \
            edit on the note and write new on the wing it goes to. A note in a finished or sealed \
            book can't move until the author reopens it; when that book is beyond your reach, one \
            fixed sentence says only that something beyond your reach holds the note. One undo for \
            the author puts it back, \
            books and tags too. Returns JSON: where it landed, the books it left that you can read \
            (book_id, name) — \(MCPWriteTools.beyondReachKey) says, always in the same words, that \
            books beyond your reach, if any, are not listed — and the tags adopted or made. \
            \(MCPWriteTools.listFormSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note to move."]),
                "note_ids": MCPWriteTools.noteIDsProperty,
                "wing_id": .object(["type": "string", "description": "The wing it goes to (\"\" is Home)."]),
            ]),
            "required": .array(["wing_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-807 (the VX-809 run, batch 2 — R-807; A-809-2/-14/-15/-16, R-805-5):
    /// her Move to Wing ▸ for a book, on the wire. Listed at EDIT under a book
    /// or wing grant (a gathering never moves on the wire — A-809-16): a client
    /// short on the destination's write new is still offered it, and its
    /// refusal raises that wing's ask.
    static let moveBookToWing = MCPToolDeclaration(
        name: "move_book_to_wing", rung: .edit, title: "Move a book to another wing",
        description: """
            Move a whole book to another wing (wing_id; "" is Home; list_wings gives every wing \
            shared with you, empty ones too), as the author's Move to Wing does: its notes come \
            with it — their order, chapters, tags (a tag the other wing lacks is made there by \
            its path) and archive state — and so do its rule, outflow, star and finished or \
            sealed state; it arrives unshelved. Each wing is a separate library, so a note of the \
            book that is also in another book here leaves that book, and the notes waiting at its \
            Arrivals stay behind, dismissed — including any you can't read. Needs edit on the book \
            and write new on the wing it goes to. A book can't move while one of its notes is also \
            in a finished or sealed book here (the author reopens that book first), nor while \
            the move would take one of its notes out of a Private book or the daily Journal; when \
            the cause is beyond your reach, one sentence says so. A book you can't read that simply \
            holds one of its notes never stops the move — the note leaves it. A gathering \
            and the daily Journal move only by the author's hand. One undo for the author puts it \
            all back — the books its notes left and the waiting notes too. Returns JSON: where it \
            landed; notes — how many of the notes that came you can read (archived_notes of them \
            archived); left_books — each note you can read with the book you can read that it \
            left (note_id, book_id, name; the first \(MCPWriteTools.bookMoveListCap), \
            left_books_count all of them); dismissed_arrivals — the waiting notes you can read that \
            were dismissed; same_name_in_wing — books there already wearing its name (both keep \
            their names); and \(MCPWriteTools.beyondReachKey), which says, always in the same \
            words, that books beyond your reach, if any, are not listed.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book to move (list_books gives ids)."]),
                "wing_id": .object(["type": "string", "description": "The wing it goes to (\"\" is Home)."]),
            ]),
            "required": .array(["book_id", "wing_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    // MARK: - VX-184 U3 — VX-187 link_versions

    /// VX-187 (R-VX187-1): the AI names the paragraph pairs; write new on both.
    static let linkVersions = MCPToolDeclaration(
        name: "link_versions", rung: .writeNew, title: "Link two notes as versions",
        description: """
            Link two notes as versions of each other by naming which paragraphs correspond: pairs \
            of {block_a, block_b}, each block_a a block of note_a and each block_b the block of \
            note_b it corresponds to (read_note with with_ids: true gives the ids). Name at least one \
            pair — never guess by position. One linked pair makes the notes versions: Variorum's \
            Compare then offers each beside the other, and read_note's with_lineage shows every pair \
            (Compare lines its rows up by the notes' shared history, not by these pairs). Needs \
            write new on both notes, which must be in the same wing. One call carries at most 200 \
            pairs. All or nothing: a pair that names the wrong note, repeats, or is already linked \
            is refused, named. One undo for the author removes every pair. The author's receipt for \
            it opens the two side by side in Compare. Returns JSON with note_a, note_b and links: per \
            pair its block_a, block_b and edge_id — the id unlink_versions takes to remove that one link.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_a": .object(["type": "string", "description": "One note."]),
                "note_b": .object(["type": "string", "description": "The other note."]),
                "pairs": .object([
                    "type": "array", "minItems": 1, "maxItems": .int(MCPWriteTools.batchCap),
                    "description": "The corresponding paragraphs (at least one, at most 200).",
                    "items": .object([
                        "type": "object",
                        "properties": .object([
                            "block_a": .object(["type": "string", "description": "A block of note_a."]),
                            "block_b": .object(["type": "string", "description": "The block of note_b it corresponds to."]),
                        ]),
                        "required": .array(["block_a", "block_b"]),
                    ]),
                ]),
            ]),
            "required": .array(["note_a", "note_b", "pairs"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    // MARK: - VX-943 (the VX-915 run, batch 6) — unlink_versions

    /// VX-943 (her relay of her agent's ask: "an unlink_versions that takes the
    /// ID link_versions already returns"): ONE link taken back by its
    /// `edge_id`; a saved version's link refused in words (P-915-B6-2), a gone
    /// link too (P-915-B6-3). The VX-915 ladder's F-3: the act takes ANY live
    /// version link by its id (no authorship fence — the ids reach the wire
    /// only from link_versions' answers), so the description says where the
    /// ids come from and claims no "that link_versions made". **VX-977 (her
    /// ruling on P-915-B6-1, QUESTIONS #273 addendum — "i imagine with edit to
    /// both, they should also be able to unlink something a user made. I don't
    /// think AI links are stored differently."): EDIT on both notes** — a
    /// `version_of` edge carries no author, so there is no fence to draw; the
    /// rung is the edit rung's "change and delete what you shared". Making the
    /// link stays write new (link_versions).
    static let unlinkVersions = MCPToolDeclaration(
        name: "unlink_versions", rung: .edit, title: "Unlink a version link",
        description: """
            Remove one version link by its edge_id — the ids come from link_versions' answers \
            (each pair a link_versions call named is its own link, with its own edge_id). Needs \
            edit on both notes the link joins (making a link needs only write new). Both notes stay \
            exactly as they are; only the link goes. When the answer's still_versions is true, another link still \
            makes the two notes versions, so Compare still offers each beside the other — unlink its \
            edge_id too if they should part. A link that ties a note to one of its saved versions is \
            refused: only the author removes that, in Compare, where unmarking a saved version promotes \
            it to a regular note. A link already gone is refused, said. One undo for the author puts \
            the link back. Returns JSON with the edge_id, note_ids and block_ids (the link's two ends, \
            in the same order), unlinked: true, and still_versions.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "edge_id": .object([
                    "type": "string",
                    "description": "The link to remove: an edge_id link_versions answered in its links.",
                ]),
            ]),
            "required": .array(["edge_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    // MARK: - VX-336 U5b — VX-255 insert_blocks

    /// VX-255 (her ruling: write new adds at the end, edit anywhere): the rung
    /// is read from the arguments — no anchor is write new; any anchor or the
    /// start is edit (P-VX255-1/2). Declared at write new (listed from write
    /// new up); the call's own rung is decided per call.
    static let insertBlocks = MCPToolDeclaration(
        name: "insert_blocks", rung: .writeNew, title: "Add blocks to a note",
        description: """
            Add blocks to a note that already exists, in the order given. With no after_block_id \
            (or at: "end") they go at the note's END — write new on the note is enough. Placing them \
            anywhere else needs edit: after_block_id puts them right after that block of the note \
            (any block, the last one included) and at: "start" before its first block (read_note \
            with with_ids: true gives the block ids). Each item is exactly one block, as in \
            create_note's blocks: its shown text exactly (a blank line inside stays inside the one \
            block), an optional name, and its other takes, never chosen (an empty text is a blank \
            take). Each label is stored as given (trimmed; a blank label is none) — \
            \(labelNotPrefixed). One call carries at most 200 blocks. The whole call is \
            one undo for the author. Returns JSON with the note_id, the new block_ids, and blocks: \
            per block its block_id, the shown_take_id, and every take in fan order (take_id, label \
            where it has one, and sha256), as create_note answers them. \(digestSentence) \
            \(nullSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note to add the blocks to."]),
                "after_block_id": .object(["type": "string",
                                           "description": "Put them right after this block of the note (needs edit)."]),
                "at": .object(["type": "string", "enum": .array(["start", "end"]),
                               "description": "start (needs edit) or end (the default)."]),
                "blocks": .object([
                    "type": "array", "minItems": 1, "maxItems": .int(MCPWriteTools.batchCap),
                    "description": "The new blocks, in order (at most 200).",
                    "items": .object([
                        "type": "object",
                        "properties": .object([
                            "text": .object(["type": "string", "description": "The block's shown text."]),
                            "name": .object(["type": "string", "description": "A name for the block."]),
                            "takes": .object([
                                "type": "array",
                                "description": "Other takes, joining the block's fan (never chosen).",
                                "items": .object([
                                    "type": "object",
                                    "properties": .object([
                                        "text": .object(["type": "string",
                                                         "description": "The take's text (empty: a blank take)."]),
                                        "label": .object(["type": "string"]),
                                    ]),
                                    "required": .array(["text"]),
                                ]),
                            ]),
                        ]),
                        "required": .array(["text"]),
                    ]),
                ]),
            ]),
            "required": .array(["note_id", "blocks"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    // MARK: - VX-336 U6a — VX-311 duplicate_note (+ VX-383 U2 — VX-371's book road, with_tags)

    /// VX-311 (her Duplicate; P-VX311-1…3): READ on the note and WRITE NEW on
    /// where the copy lands. VX-371 (VX-383 U2 — D-C-4): the landing is the
    /// note's wing (its Pool) OR, with `book_id`, a book of that wing at write
    /// new — `create_note`'s book road — so it acts under a BOOK grant too
    /// (`scopes: [.book, .wing]` — the W-UX-14 truth pin's sense: a book-level
    /// client CAN land a copy now; a note grant never names a landing).
    /// `with_tags` (default true — her Duplicate with Tags, P-C-3).
    static let duplicateNote = MCPToolDeclaration(
        name: "duplicate_note", rung: .writeNew, title: "Duplicate a note",
        description: """
            Duplicate a note as it is now: every block with every take (the chosen ones chosen), \
            their comments and block names, linked to the original block by block and as a version \
            of it. So Variorum's Compare lines the copy up with the original row for row (a note \
            made with create_note shares no history, so Compare shows it beside the original \
            unaligned). with_tags (default true — the author's Duplicate with Tags) applies the \
            note's tags to the copy, and books that collect by those tags hear the copy, as when the \
            author tags, so one may take it in; with_tags: false (Duplicate without Tags) copies no \
            tags. Needs read on the note and write new on its wing, where the copy lands in that \
            wing's Pool unless a book collecting its tags takes it in. With book_id (a book in the \
            note's wing) it needs write new on that book instead, and the copy joins that book at \
            its end, wearing the book's outflow tags as any note added there does; section_id (with \
            book_id) files it under one of that book's chapters. A note shared with you only per ask \
            can't be duplicated. The original is never changed. In the copy every take keeps its \
            label — \(labelNotPrefixed). One undo for the author removes the copy, from every book it \
            joined. Returns JSON: the copy's note_id, its block_ids, and blocks — per block its \
            block_id, the source_block_id it was copied from, the shown_take_id, and every take in \
            fan order (take_id, label where it has one, and sha256 — equal to its source take's), \
            as create_note answers them — its tag_ids and tags (their paths: every tag the copy \
            wears once it lands, a book's outflow included), the book_id and section_id you gave, \
            and landed: where the copy is, naming only books you can read — \
            \(MCPWriteTools.beyondReachKey) says, always in the same words, that books beyond your \
            reach, if any, are not listed. \(digestSentence) For a long note pass brief: true — the \
            answer is then only the copy's note_id, the source_note_id, its tag_ids and tags, the \
            book_id and section_id you gave, landed, \(MCPWriteTools.beyondReachKey), block_count \
            and take_count (every take in its \
            blocks' fans) and \(MCPTextDigest.fanKey), with no per-block records; read_note with \
            ids_only gives those when you need them. \(fanDigestSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note to duplicate."]),
                "with_tags": .object([
                    "type": "boolean",
                    "description": "Apply the note's tags to the copy (default true); false copies none.",
                ]),
                "brief": .object([
                    "type": "boolean",
                    "description": "Answer only the copy's ids and counts, no per-block records (default false).",
                ]),
                "book_id": .object([
                    "type": "string",
                    "description": "File the copy into this book (in the note's wing), at its end.",
                ]),
                "section_id": .object([
                    "type": "string", "description": "File it under this chapter of book_id (with book_id only).",
                ]),
            ]),
            "required": .array(["note_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    // MARK: - VX-771 batch 1 — VX-765 copy_note_to_wing

    /// VX-765 (her ⇧⌥⌘L Copy to Wing — VX-632; VX-368's parity class): READ on
    /// the note and WRITE NEW on the wing the copy goes to — `duplicate_note`'s
    /// two-sided shape, landing in ANOTHER wing. Declared at write new under the
    /// WING scope only: a wing grant is the one grant that can name where a
    /// bookless copy lands (a note or book grant never does), so the tool is
    /// listed only where it can act (P-2 on the wire). The answer is VX-766's
    /// brief shape — the ticket's point was the full per-block answer.
    static let copyNoteToWing = MCPToolDeclaration(
        name: "copy_note_to_wing", rung: .writeNew, title: "Copy a note to another wing",
        description: """
            Copy a note into another wing (wing_id; "" is Home; list_wings gives every wing shared \
            with you, empty ones too) — each wing is a separate library, so the copy lands bookless \
            in that wing's Pool and the note itself stays where it is, untouched. It is the author's \
            Copy to Wing: every block with every take (the chosen ones chosen), their comments and \
            block names; the note's tags come with it (a tag the other wing lacks is made there by \
            its path), and no book there takes the copy in by them. Needs read on the note and write \
            new on the wing it goes to; to copy a note within its own wing use duplicate_note. A note \
            shared with you only per ask can't be copied. One undo for the author removes the copy. \
            Returns JSON: the copy's note_id, the source_note_id, the wing_id, its tag_ids and tags \
            (their paths in that wing), landed: where the copy is, block_count and take_count (every \
            take in its blocks' fans) and \(MCPTextDigest.fanKey) — no per-block records; read_note \
            with ids_only gives those. \(fanDigestSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note to copy."]),
                "wing_id": .object(["type": "string", "description": "The wing the copy goes to (\"\" is Home)."]),
            ]),
            "required": .array(["note_id", "wing_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    // MARK: - VX-184 U3 — VX-190 remove_tag

    /// VX-190: her un-tag — the application only, a non-event for intake.
    /// VX-764 (the VX-771 run, batch 3 — R-771-A (a)): the answer names the
    /// books the note stays in, and the description says why and where a
    /// board-shaped flow belongs (a gathering).
    static let removeTag = MCPToolDeclaration(
        name: "remove_tag", rung: .edit, title: "Remove a tag from a note",
        description: """
            Remove a tag from a note, by its path (e.g. "percy/pt-en") — the note stops wearing \
            it; the tag itself stays in the library. As when the author removes one, nothing else \
            moves: a book the tag brought the note into keeps it, since removing a tag is never a \
            way out of a book (remove_note_from_book takes it out; for a board a note should leave \
            when its tag goes, use a gathering, which shows exactly what its rule matches: \
            create_gathering makes one if you hold write new on a wing; otherwise ask the author for \
            a gathering). One undo for the author puts the tag back. Returns JSON; \
            still_in_books names each book you can read (book_id, name) that collects by the tag and \
            still holds the note — [] when none — and \(MCPWriteTools.beyondReachKey) says, always \
            in the same words, that books beyond your reach, if any, are not listed. \
            \(MCPWriteTools.tagUnusedKey) is true when no note you can read still wears the tag or a \
            tag under it (on the note or on one of its blocks) — the tag may be unused, so you can \
            suggest the author delete it in Settings ▸ Tags; notes beyond your reach are not counted, \
            and deleting a tag is the author's alone. To swap one tag for another across a wing in \
            one call, use replace_tag. \(MCPWriteTools.listFormSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note."]),
                "note_ids": MCPWriteTools.noteIDsProperty,
                "tag": .object(["type": "string", "description": "The tag's path (as read_note's header shows it)."]),
            ]),
            "required": .array(["tag"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-812 (the VX-809 run, batch 3 — her R-812): tag A → tag B across the
    /// client's REACH in one wing (`MCPWriteTools+TagReplace`).
    static let replaceTag = MCPToolDeclaration(
        name: "replace_tag", rung: .edit, title: "Replace a tag across a wing",
        description: """
            Replace one tag with another on every note in a wing (wing_id; "" is Home; list_wings \
            gives every wing shared with you) that wears it and that you can edit: on each, tag (a \
            path, e.g. "percy/pt-en") comes off and with goes on — a missing tag is made in the wing \
            by its path, as apply_tag does. Only the notes you can edit are touched and counted; \
            exactly that tag, never the tags under it. Each note is its own act with its own undo for \
            the author, one refusing never stopping the rest (a once grant covers one note); at most \
            \(MCPWriteTools.listCap) notes a call, oldest first — remaining counts the rest you could \
            edit, so call again. As with remove_tag, a book the old tag brought a note into keeps it; \
            books that collect by the new tag hear each note, as when the author tags. Returns JSON: \
            replaced (note ids) and replaced_count, refused (note_id, refused) and refused_count, \
            remaining, the tags' paths and with_tag_id, and \(MCPWriteTools.beyondReachKey), which \
            says, always in the same words, that notes beyond your reach, if any, are not counted. \
            To rename a tag itself — everywhere it is worn in the wing, notes you can't see \
            included — use rename_tag (edit on the whole wing).
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "wing_id": .object(["type": "string", "description": "The wing (\"\" is Home)."]),
                "tag": .object(["type": "string", "description": "The tag to take off, by its path."]),
                "with": .object(["type": "string", "description": "The tag to put on, by its path."]),
            ]),
            "required": .array(["wing_id", "tag", "with"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-1050 (the VX-1085 run, batch 6 — her Nov 24 ruling: the tag's act,
    /// edit on its whole wing, the answer naming nothing hidden): her Settings ▸
    /// Tags rename (`MCPWriteTools+TagRename`); `replace_tag` the reach-only
    /// contrast.
    static let renameTag = MCPToolDeclaration(
        name: "rename_tag", rung: .edit, title: "Rename a tag",
        description: """
            Rename a tag, as the author does in Settings ▸ Tags: wing_id (\"\" is Home; list_wings \
            gives every wing shared with you), tag (its path, e.g. "percy/pt-en") and name (its new \
            name — the last part of the path only; the tags under it move with it, so renaming \
            "percy" to "pierce" makes "percy/pt-en" "pierce/pt-en"). A tag is one thing however \
            many notes wear it, so the rename reaches every note and block in the wing that wears \
            it or a tag under it — notes you can't see included — and books that collect by it \
            keep collecting. It needs edit on the whole wing. To swap one tag for another only on \
            the notes you can edit, use replace_tag. Returns JSON with the tag_id, tag (the path \
            you named), path (its path now) and changed — false when it already had that name: \
            nothing was written and there is nothing to undo. One undo for the author puts the \
            old name back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "wing_id": .object(["type": "string", "description": "The wing (\"\" is Home)."]),
                "tag": .object(["type": "string", "description": "The tag to rename, by its path."]),
                "name": .object(["type": "string", "description": "Its new name (the last part of its path)."]),
            ]),
            "required": .array(["wing_id", "tag", "name"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing])

    // MARK: - VX-184 U4 — VX-195 edit parity inside a note (R-VX184-1)

    /// Her comment edit, on ANY comment (R-VX188-1's edit clause) — the stale
    /// read refused, as `edit_take`'s.
    static let editComment = MCPToolDeclaration(
        name: "edit_comment", rung: .edit, title: "Edit a comment",
        description: """
            Rewrite one comment's text — any comment on the note: the author's, yours or another \
            client's. expected_text must be the comment's text EXACTLY as you read it (read_note with \
            with_ids: true lists each block's comments); if it changed since, the edit is refused and \
            nothing is written — read again. Writing the text it already has changes nothing. One \
            undo for the author puts the old words back. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "comment_id": .object(["type": "string", "description": "The comment to edit."]),
                "text": .object(["type": "string", "description": "The comment's whole new text."]),
                "expected_text": .object(["type": "string",
                                          "description": "The comment's current text, exactly as read."]),
            ]),
            "required": .array(["comment_id", "text", "expected_text"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her restore door on a deleted comment — only one her block's deleted
    /// comments still offer.
    static let restoreComment = MCPToolDeclaration(
        name: "restore_comment", rung: .edit, title: "Bring back a deleted comment",
        description: """
            Bring a deleted comment back to its block, as the author's own restore does. Use the id \
            from a read before it was deleted, or of one you deleted (delete_comment). A comment the \
            author chose to delete for good can't come back. One undo for the author deletes it \
            again. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "comment_id": .object(["type": "string", "description": "The deleted comment."]),
            ]),
            "required": .array(["comment_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her take delete — and R-VX184-1: the block's LAST take deleted IS the
    /// block deleted, `delete_block`'s road, said here and in the answer.
    /// VX-184 ladder round 1 (the NIT, plus the re-read): `deleteVariantRows`
    /// refuses the take the block's CHOSEN pointer names — not the take it
    /// shows (a nil pointer shows the default, which deletes; an archived
    /// chosen take shows the default, yet refuses) — and "last" is I10's last
    /// ACTIVE take (`Queries.mcpTakeRoad`: an archived take never counts).
    static let deleteTake = MCPToolDeclaration(
        name: "delete_take", rung: .edit, title: "Delete a take",
        description: """
            Delete one take of a block. Nothing is destroyed: it goes to the note's tray of deleted \
            things, where the author can put it back (so can put_back), and it is one undo for them. \
            The block's chosen take can't be deleted while the block has other active takes — \
            choose another first (choose_take); a locked take can't be deleted either. Deleting a \
            block's last active take (archived takes don't count) deletes the block, exactly as \
            delete_block does (the block and every take on it, archived ones too, go to the tray); \
            the answer then says deleted_block: true. Get take ids from read_note with with_ids: \
            true. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The take to delete."]),
            ]),
            "required": .array(["take_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-184 ladder round 2: the refusal is I10's last ACTIVE take
    /// (`archiveVariantRows` → `ensureNotLastActive`; an archived take never
    /// counts) — "last take" said it loosely.
    static let archiveTake = MCPToolDeclaration(
        name: "archive_take", rung: .edit, title: "Archive a take",
        description: """
            Archive one take: it leaves the block's takes but is kept (read_note with \
            include_archived: true lists it; unarchive_take brings it back). The take the block \
            shows may be archived — the block then shows another of its takes. A block's last active \
            take can't be archived. One undo for the author. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The take to archive."]),
            ]),
            "required": .array(["take_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-184 ladder round 2: "It comes back unchosen." was false for the
    /// block's CHOSEN take — archiving never touches the slot's choice
    /// (`archiveVariantRows`; the read-time fallback shows the default
    /// meanwhile) and unarchiving flips the status alone
    /// (`unarchiveVariantRows`), so the block shows it again and `read_note`
    /// reports it chosen. Guarded by
    /// `MCPTakeEditServerTests.unarchiveTakeComesBackChosenWhileTheBlockStillChoosesIt`.
    static let unarchiveTake = MCPToolDeclaration(
        name: "unarchive_take", rung: .edit, title: "Unarchive a take",
        description: """
            Bring an archived take back among its block's takes (read_note with include_archived: \
            true lists archived takes). Archiving a take doesn't change which take its block has \
            chosen, so if this was the block's chosen take and no other take has been chosen since, \
            the block shows it again and read_note reports it chosen; otherwise it comes back \
            unchosen. One undo for the author. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The archived take."]),
            ]),
            "required": .array(["take_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let setTakeLabel = MCPToolDeclaration(
        name: "set_take_label", rung: .edit, title: "Label a take",
        description: """
            Give one take a label — a short name the author sees on it, such as "english" — or \
            clear it with null or a blank. The label is stored as given (trimmed) — \
            \(labelNotPrefixed). A locked or archived take may be labeled. One undo for the \
            author. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The take."]),
                "label": .object(["type": ["string", "null"], "description": "The label (blank or null clears)."]),
            ]),
            "required": .array(["take_id", "label"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let lockTake = MCPToolDeclaration(
        name: "lock_take", rung: .edit, title: "Lock a take",
        description: """
            Lock one take so its text can't change (edit_take, restore_commit and the author's typing \
            are all refused) until it is unlocked (unlock_take). If the take holds words not yet in a \
            commit, Variorum commits them first, as the author's own lock does; that commit stays \
            even if the lock is undone. One undo for the author. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The take to lock."]),
            ]),
            "required": .array(["take_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let unlockTake = MCPToolDeclaration(
        name: "unlock_take", rung: .edit, title: "Unlock a take",
        description: """
            Unlock a locked take, so its text can be edited again. One undo for the author. Returns \
            JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The take to unlock."]),
            ]),
            "required": .array(["take_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her restore, INSURED first (the door's before/after savepoint bracket).
    static let restoreCommit = MCPToolDeclaration(
        name: "restore_commit", rung: .edit, title: "Restore a commit",
        description: """
            Bring a commit's text back into its take, as the author's own restore does (read_note \
            with with_commits: true lists each take's commits). Variorum first commits the words it \
            replaces, named "before <your client name>'s restore" (unless they are already the take's \
            latest commit — then that commit holds them and the answer has no before_commit_id), and \
            then the restored text, named "after <your client name>'s restore", so the author can \
            always compare and come back; these commits stay even if the restore is undone. A locked \
            or archived take refuses, as does a sealed note; a take already reading that text changes \
            nothing. One undo for the author puts the \
            replaced words back. Returns JSON with the commit ids and sha256, the take's text as it \
            now stands. \(digestSentence) \(spellingSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "commit_id": .object(["type": "string", "description": "The commit whose text to restore."]),
            ]),
            "required": .array(["commit_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her rename of a saved moment — the text never changes (I5).
    static let renameCommit = MCPToolDeclaration(
        name: "rename_commit", rung: .edit, title: "Rename a commit",
        description: """
            Rename a commit — the name the author's history shows for that saved moment — or clear it \
            with null or a blank. The commit's text never changes. A locked take's commits may be \
            renamed; a sealed note's may not. One undo for the author. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "commit_id": .object(["type": "string", "description": "The commit."]),
                "message": .object(["type": ["string", "null"],
                                    "description": "Its new name (blank or null clears)."]),
            ]),
            "required": .array(["commit_id", "message"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her title doors — a title is library metadata (a seal leaves it free).
    static let renameNote = MCPToolDeclaration(
        name: "rename_note", rung: .edit, title: "Rename a note",
        description: """
            Give a note a new title, or clear its title with null or a blank. A sealed note's title \
            can still change, as the author's can. One undo for the author puts the old title back. \
            Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note."]),
                "title": .object(["type": ["string", "null"], "description": "The new title (blank or null clears)."]),
            ]),
            "required": .array(["note_id", "title"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her lens delete — the lens and its picks, never what the note shows.
    static let deleteLens = MCPToolDeclaration(
        name: "delete_lens", rung: .edit, title: "Delete a lens",
        description: """
            Delete one of a note's saved lenses (read_note with with_lenses: true lists them). Only \
            the lens goes: the note and the takes it shows are untouched. One undo for the author \
            brings the lens back. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "lens_id": .object(["type": "string", "description": "The lens to delete."]),
            ]),
            "required": .array(["lens_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    // MARK: - VX-184 U5 — VX-196 edit parity across the library (R-VX184-1)

    /// The book acts' input: one book id (VX-639: archive, unarchive and delete
    /// take a gathering's id too; finish and reopen never — a gathering can't be
    /// finished).
    private static let bookIDOnly: Value = .object([
        "type": "object",
        "properties": .object([
            "book_id": .object(["type": "string", "description": "The book (list_books gives ids)."]),
        ]),
        "required": .array(["book_id"]),
        "additionalProperties": false,
    ])

    /// Her rename doors — E13's name guard first; a finished book renames.
    /// VX-816 (the VX-878 run, batch 3): the guard counts only the book's own
    /// wing — the sentence says so, so it stays true (VX-197's truth rule).
    static let renameBook = MCPToolDeclaration(
        name: "rename_book", rung: .edit, title: "Rename a book",
        description: """
            Give a book a new name. A name already worn (ignoring case) by another live, unarchived \
            book or gathering in its wing that you can read is refused; one you can't read never counts, so it \
            can't block the name. A finished or sealed book can still be renamed, and so can a \
            gathering (book_id takes its id; an edit grant on it or its wing). One undo for the author \
            puts the old name back. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book."]),
                "name": .object(["type": "string", "description": "Its new name."]),
            ]),
            "required": .array(["book_id", "name"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing, .gathering])

    /// Her Finish — the finish dismisses what waits at Arrivals. VX-184 ladder
    /// round 1 (PROVISIONAL P-VX196-8 (a)): the act is the BOOK's, so it
    /// dismisses every waiting note, readable to the caller or not — said
    /// plainly; refusing instead would itself reveal the hidden ones.
    static let finishBook = MCPToolDeclaration(
        name: "finish_book", rung: .edit, title: "Finish a book",
        description: """
            Mark a book finished, as the author's Finish does: its notes, their order and its \
            chapters are frozen (their text stays editable), it stops collecting, and every note \
            waiting at its Arrivals is dismissed — including any you can't read. A book already \
            finished (or sealed) is left as it is. One undo for the author reopens it and brings \
            back everything that was waiting. Returns JSON.
            """,
        inputSchema: bookIDOnly, scopes: [.book, .wing])

    /// Her Reopen — the catch-up rings what arrived while it was finished.
    static let reopenBook = MCPToolDeclaration(
        name: "reopen_book", rung: .edit, title: "Reopen a book",
        description: """
            Reopen a finished book, as the author's Reopen does: it can change again, and notes \
            that came to match its rule while it was finished wait at its Arrivals. A sealed book \
            stays sealed — unsealing is the author's alone. One undo for the author finishes it \
            again. Returns JSON.
            """,
        inputSchema: bookIDOnly, scopes: [.book, .wing])

    /// Her Archive — kept, out of view; its notes stay where they are.
    static let archiveBook = MCPToolDeclaration(
        name: "archive_book", rung: .edit, title: "Archive a book",
        description: """
            Archive a book, as the author's Archive does: it leaves the Bookcase and is kept, \
            never deleted, and it stops collecting until it is unarchived. Its notes stay live and \
            stay in it. A gathering archives the same way (book_id takes its id; an edit grant on it \
            or its wing): kept, out of view, gathering nothing until it is unarchived. One undo for \
            the author unarchives it. Returns JSON.
            """,
        inputSchema: bookIDOnly, scopes: [.book, .wing, .gathering])

    /// Her Unarchive — what was archived with it comes back with it.
    static let unarchiveBook = MCPToolDeclaration(
        name: "unarchive_book", rung: .edit, title: "Unarchive a book",
        description: """
            Bring an archived book back to the Bookcase, as the author's Unarchive does (notes the \
            author archived together with it come back too; list_books with include_archived: \
            true lists archived books). An archived gathering comes back the same way. One undo for \
            the author archives it again. Returns JSON.
            """,
        inputSchema: bookIDOnly, scopes: [.book, .wing, .gathering])

    /// Her Delete Book — the Trash; the daily Journal never deletes. VX-184
    /// ladder round 1 (PROVISIONAL P-VX196-8 (a)): the act is the BOOK's, so
    /// every note in it leaves it, readable to the caller or not — said
    /// plainly; refusing instead would itself reveal the hidden ones.
    static let deleteBook = MCPToolDeclaration(
        name: "delete_book", rung: .edit, title: "Delete a book",
        description: """
            Delete a book, as the author's Delete Book does: it goes to the Trash for 30 days with \
            its chapters. Its notes are never deleted with it, but every note in the book leaves \
            it — including any you can't read — and a note in no other book lands in the Pool (a \
            book that owns its notes releases all of them there). A gathering goes to the Trash the \
            same way (book_id takes its id; an edit grant on it or its wing) — it holds no notes, so \
            none leave it. One undo for the author, or the Trash's Put back, brings the book back \
            whole, its notes in it again. Returns JSON.
            """,
        inputSchema: bookIDOnly, scopes: [.book, .wing, .gathering])

    /// Her Remove from This Book — "Release" on a book that owns its notes.
    static let removeNoteFromBook = MCPToolDeclaration(
        name: "remove_note_from_book", rung: .edit, title: "Take a note out of a book",
        description: """
            Take a note out of a book, as the author's Remove from This Book does: the note itself \
            is untouched and stays in its other books; in a book that owns its notes this releases \
            it to the Pool (the answer says released and whether it is now in no book). A finished \
            book refuses. A gathering holds no notes — a note leaves it by no longer matching its \
            rule (remove_tag). One undo for the author puts it back in the book. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book."]),
                "note_id": .object(["type": "string", "description": "The note to take out of it."]),
            ]),
            "required": .array(["book_id", "note_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    /// Her Move Up/Down and drags — only in a hand-ordered book.
    static let moveNoteInBook = MCPToolDeclaration(
        name: "move_note_in_book", rung: .edit, title: "Move a note in a book",
        description: """
            Move a note to a new place in its book's order — after or before another of the book's \
            notes, or at its start or end (pass exactly one). Its chapter stays; file_note_in_chapter \
            files it. A book that sorts itself (by date or by edits) takes no hand placing, and a \
            finished book refuses, as the author's doors do. One undo for the author puts it back. \
            Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book."]),
                "note_id": .object(["type": "string", "description": "The note to move."]),
                "after_note_id": .object(["type": "string", "description": "Place it right after this note."]),
                "before_note_id": .object(["type": "string", "description": "Place it right before this note."]),
                "at": .object(["type": "string", "enum": ["start", "end"],
                               "description": "Place it at the book's start or end."]),
            ]),
            "required": .array(["book_id", "note_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    /// Her chapter rename — free on a finished book.
    static let renameChapter = MCPToolDeclaration(
        name: "rename_chapter", rung: .edit, title: "Rename a chapter",
        description: """
            Rename one of a book's chapters (list_notes with the book's id lists its chapters). A \
            finished book's chapters can still be renamed, as the author's can. One undo for the \
            author puts the old name back. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "section_id": .object(["type": "string", "description": "The chapter."]),
                "name": .object(["type": "string", "description": "Its new name."]),
            ]),
            "required": .array(["section_id", "name"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    /// Her chapter delete — its notes stay, unfiled.
    static let deleteChapter = MCPToolDeclaration(
        name: "delete_chapter", rung: .edit, title: "Delete a chapter",
        description: """
            Delete one of a book's chapters, as the author's Delete Chapter does: its notes stay in \
            the book, unfiled. A finished book refuses. One undo for the author brings the chapter \
            back. The notes it held come back under it, except any re-filed or taken out of the book \
            since it was deleted: those stay where they are. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "section_id": .object(["type": "string", "description": "The chapter to delete."]),
            ]),
            "required": .array(["section_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    /// Her chapter reorder.
    static let moveChapter = MCPToolDeclaration(
        name: "move_chapter", rung: .edit, title: "Move a chapter",
        description: """
            Move a chapter to a new place among its book's chapters — after or before another of \
            them, or at the start or end (pass exactly one). A finished book refuses. One undo for \
            the author puts it back. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "section_id": .object(["type": "string", "description": "The chapter to move."]),
                "after_section_id": .object(["type": "string", "description": "Place it right after this chapter."]),
                "before_section_id": .object(["type": "string", "description": "Place it right before this chapter."]),
                "at": .object(["type": "string", "enum": ["start", "end"],
                               "description": "Place it first or last."]),
            ]),
            "required": .array(["section_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    /// The note acts' input: one note id.
    private static let noteIDOnly: Value = .object([
        "type": "object",
        "properties": .object([
            "note_id": .object(["type": "string", "description": "The note."]),
        ]),
        "required": .array(["note_id"]),
        "additionalProperties": false,
    ])

    /// Her Delete — the Trash, 30 days, restorable.
    static let deleteNote = MCPToolDeclaration(
        name: "delete_note", rung: .edit, title: "Delete a note",
        description: """
            Delete a note, as the author's Delete does: it goes to the Trash with its saved versions \
            for 30 days, out of every book it was in, and the author can put it back whole. A \
            sealed note can still be deleted, as the author's can. One undo for the author brings \
            it back. Returns JSON. \(MCPWriteTools.listFormSentence)
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note."]),
                "note_ids": MCPWriteTools.noteIDsProperty,
            ]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// Her Archive — kept, out of view.
    static let archiveNote = MCPToolDeclaration(
        name: "archive_note", rung: .edit, title: "Archive a note",
        description: """
            Archive a note, as the author's Archive does: it is kept, out of view, and stays in its \
            books (list_notes shows it only with include_archived: true). A note already archived \
            is left as it is. One undo for the author unarchives it. Returns JSON.
            """,
        inputSchema: noteIDOnly, scopes: MCPToolDeclaration.everyScope)

    /// Her Unarchive.
    static let unarchiveNote = MCPToolDeclaration(
        name: "unarchive_note", rung: .edit, title: "Unarchive a note",
        description: """
            Bring an archived note back into view, as the author's Unarchive does. A note that \
            isn't archived is left as it is. One undo for the author archives it again, as it was. \
            Returns JSON.
            """,
        inputSchema: noteIDOnly, scopes: MCPToolDeclaration.everyScope)

    // MARK: - VX-596 — her star on the wire

    /// Her Star / Unstar (the union star — a book's two stores, intake hearing a
    /// note's star; un-starring a non-event; no cap since VX-643, so the
    /// description says none). A note acts under every
    /// scope (its place decided through the one `decide`), a book under a book or
    /// wing grant, a gathering at edit on the gathering place (VX-639 — her RB-7
    /// ruling: book parity, the rule staying hers) — so the tool declares every
    /// scope.
    static let setStarred = MCPToolDeclaration(
        name: "set_starred", rung: .edit, title: "Star or unstar",
        description: """
            Star or un-star a note, a book or a gathering, as the author's Star does: pass note_id, \
            or book_id for a book or a gathering, \
            and starred (true stars it, false un-stars it). Starred things sit in the Starred list \
            at the top of the author's sidebar. Starring a note is heard as when the author \
            stars it: a book whose rule collects starred notes takes it in, or holds it at its \
            Arrivals; un-starring never takes a note out of a book. Returns JSON with changed — \
            false when it already was as asked: nothing was \
            written and there is nothing to undo. One undo for the author puts it back as it was, \
            in its place in the list.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note (instead of book_id)."]),
                "book_id": .object(["type": "string", "description": "The book (instead of note_id)."]),
                "starred": .object(["type": "boolean", "description": "true stars it; false un-stars it."]),
            ]),
            "required": .array(["starred"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    // MARK: - VX-813 — a book's order on the wire (the VX-809 run, batch 2)

    /// The order's two arguments, said once (the standalone tool's schema and
    /// the `order` object on `create_book` / `set_book_rule`).
    static let orderProperties: [String: Value] = [
        "sort_field": .object([
            "type": "string", "enum": .array(MCPWriteTools.orderFields.map { .string($0) }),
            "description": "manual (the book's hand order), entry_date, created_at, last_touched or last_major_revision.",
        ]),
        "sort_dir": .object([
            "type": "string", "enum": .array(MCPWriteTools.orderDirections.map { .string($0) }),
            "description": "asc (the default) or desc; manual order has no direction.",
        ]),
    ]

    /// The `order` option's schema (`create_book`, `set_book_rule`).
    static let orderOption: Value = .object([
        "type": "object",
        "properties": .object(orderProperties),
        "required": .array(["sort_field"]),
        "additionalProperties": false,
        "description": "The book's order, as set_book_order sets it: {\"sort_field\": …, \"sort_dir\": …}.",
    ])

    /// Her navigator's Save as This Book's Order (`setReadingSort`) — a book or
    /// a gathering (her door draws on both); a finished book refuses (her op).
    static let setBookOrder = MCPToolDeclaration(
        name: "set_book_order", rung: .edit, title: "Set a book's order",
        description: """
            Set the order a book shows its notes in, as the author's "Save as This Book's Order" \
            does: sort_field manual (the book's own hand order — move_note_in_book places notes \
            in it), entry_date, created_at, last_touched or last_major_revision (when most of a \
            note was last rewritten), and sort_dir asc (the default) or desc — e.g. \
            {"sort_field": "entry_date", "sort_dir": "desc"} for newest first. A gathering takes an \
            order too (book_id takes its id; an edit grant on it or its wing); its manual order is \
            oldest note first. A finished or sealed book's order is frozen until the \
            author reopens it. list_books shows each book's order. Returns JSON with the order and \
            changed — false when the book was already in that order: nothing was written and \
            there is nothing to undo. One undo for the author puts the old order back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object(orderProperties.merging([
                "book_id": .object(["type": "string", "description": "The book or gathering (list_books gives ids)."]),
            ]) { $1 }),
            "required": .array(["book_id", "sort_field"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing, .gathering])

    // MARK: - VX-1079 — a gathering's lanes on the wire (the VX-1085 run, batch 6)

    /// The lanes argument, said once (`set_gathering_lanes` and
    /// `create_gathering`): each lane a tag's path or `{rule, name?}` — the
    /// object closed (VX-606 refuses an undeclared key), its rule open (the
    /// rule grammar's own parser words it, as `set_book_rule`'s).
    static let lanesProperty: Value = .object([
        "type": "array", "maxItems": .int(MCPWriteTools.listCap),
        "items": .object([
            "type": .array(["string", "object"]),
            "properties": .object([
                "rule": .object(["description": "The lane's rule (one term), as set_book_rule takes it."]),
                "name": .object(["type": "string",
                                 "description": "The lane's name (optional — a lane of one tag reads as that tag)."]),
            ]),
            "required": .array(["rule"]),
            "additionalProperties": false,
        ]),
        "description": "The lanes in order: each a tag's path (a lane for that tag) or {\"rule\": …, \"name\": …}.",
    ])

    /// THE LANES SENTENCE, said once by every tool that writes lanes — what a
    /// lane is and what it never does (R-1036-6, L-5, L-9; the brief's "lanes
    /// partition what it shows, never what it assembles or what a grant
    /// reaches").
    static let lanesSentence = """
        A note shows under the FIRST lane, in order, whose rule it matches — later lanes it also \
        matches are listed as its also_lanes, it never shows twice — and a note matching no lane \
        shows last, unfiled. Lanes only group what the gathering shows: they never change what it \
        gathers or what any grant reaches, and removing a lane never takes a tag off a note.
        """

    /// Her gathering settings sheet's Lanes section, whole (`setGatheringLanes`
    /// — undo-less at her door; the wire's one client-named entry).
    static let setGatheringLanes = MCPToolDeclaration(
        name: "set_gathering_lanes", rung: .edit, title: "Set a gathering's lanes",
        description: """
            Set the lanes a gathering shows its notes in, as the author's Lanes settings do — the \
            whole ordered list at once: each lane a tag's path (a lane for that tag, named by it, \
            e.g. "week/monday") or {"rule": …, "name": …} with any rule as set_book_rule writes \
            one; [] removes every lane. \(lanesSentence) A missing tag is created in the \
            gathering's wing. book_id takes the gathering's id (list_books gives it); edit on it \
            or its wing. A book has chapters, not lanes. At most \(MCPWriteTools.listCap) lanes. \
            Returns JSON with the lanes as stored (lane_index, heading — what the lane is called \
            on screen —, rule, and name when one is set) and changed — false when they already \
            were these: nothing was written and there is nothing to undo. One undo for the author \
            puts the old lanes back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The gathering (list_books gives ids)."]),
                "lanes": lanesProperty,
            ]),
            "required": .array(["book_id", "lanes"]),
            "additionalProperties": false,
        ]),
        scopes: [.wing, .gathering])

    /// Her drag between lanes (`moveNoteToLane`): EDIT on the note, the
    /// gathering readable; R-1085-6's refusal and `allow_removing`.
    static let moveNoteToLane = MCPToolDeclaration(
        name: "move_note_to_lane", rung: .edit, title: "Move a note to another lane",
        description: """
            Move a note to another lane of a gathering, as the author's drag does: book_id (the \
            gathering), note_id, and lane_index (the lane's place, 0 first, as list_notes gives it) \
            or unfiled: true. Variorum puts on the tags the lane's rule needs and takes off the \
            ones that kept the note in its old lane — the same tag acts as apply_tag and \
            remove_tag, so a book that collects by a tag hears it — and the note's other tags \
            stay. When the lane's rule leaves out a tag the note wears, the move is refused \
            naming that tag; call again with allow_removing listing those tag paths to move it \
            and take them off. A move tagging can't make (a lane that collects by the star, say) \
            is refused saying why. Needs edit on the note, and the gathering shared with you. \
            Returns JSON with the lane it now shows under (lane_index, lane — null when \
            unfiled), added_tags, removed_tags, and changed — false when it was already there: \
            nothing was written and there is nothing to undo. One undo for the author puts every \
            tag back.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The gathering."]),
                "note_id": .object(["type": "string", "description": "The note to move."]),
                "lane_index": .object(["type": "integer", "minimum": 0,
                                       "description": "The lane to move it to: its place in lane order, 0 first."]),
                "unfiled": .object(["type": "boolean",
                                    "description": "true moves it out of every lane (instead of lane_index)."]),
                "allow_removing": .object([
                    "type": "array", "items": .object(["type": "string"]),
                    "description": "Tag paths you agree the move may take off (named by its refusal).",
                ]),
            ]),
            "required": .array(["book_id", "note_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    // MARK: - VX-168 U2 — the deliberate acts (VX-169 save_commit; VX-174 the merge button)

    /// VX-169 (her settlement, the 2026-10-12 pre-run sitting): a client
    /// commits a take with its own message — EDIT ("whoever may edit a take
    /// may commit it"), `kind='manual'`, the name prefixed. Append-only: the
    /// one write the author's undo never walks back, as their own commits.
    static let saveCommit = MCPToolDeclaration(
        name: "save_commit", rung: .edit, title: "Commit a take",
        description: """
            Commit one take: save its text as it stands now as a commit (a saved moment the author \
            can compare against and come back to), with your message. The commit is stored as \
            "<your client name>: <message>", so the author's history says who saved it. The take's text \
            does not change. A commit is kept for good: the author's undo does not remove it, as \
            it does not remove their own. Get take ids from read_note with with_ids: true. \
            Returns JSON with the commit_id.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The take to commit."]),
                "message": .object(["type": "string", "description": "What this moment is, e.g. \"fact-checked\"."]),
            ]),
            "required": .array(["take_id", "message"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-174 (R-MERGE-1): her ✓ on a take — the pointer moves, no text is
    /// written.
    static let chooseTake = MCPToolDeclaration(
        name: "choose_take", rung: .edit, title: "Choose a take",
        description: """
            Choose one take of a block, so the note shows that take there — as the author does \
            when choosing between takes. No text changes: the take the block showed before stays \
            among its takes, and the choice is one undo for the author. Choosing the take already \
            shown changes nothing. Get take ids from read_note with with_ids: true. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "take_id": .object(["type": "string", "description": "The take the block should show."]),
            ]),
            "required": .array(["take_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    /// VX-174 (R-MERGE-1): her "✓ Make this the note" on a lens column —
    /// adopting SWAPS, never destroys (R92): what the note showed is kept as
    /// a lens.
    static let adoptLens = MCPToolDeclaration(
        name: "adopt_lens", rung: .edit, title: "Make a lens the note",
        description: """
            Make a saved lens the note: every block where the lens shows a take now shows that \
            take, as the author's own "Make this the note" does. What the note showed before is \
            kept as a new lens named "chosen until <date>", so nothing is lost, and the whole \
            change is one undo for the author. A lens that already agrees with the note changes \
            nothing. Get lens ids from read_note with with_lenses: true. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "lens_id": .object(["type": "string", "description": "The lens to make the note."]),
            ]),
            "required": .array(["lens_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    // MARK: - U4 — the carriage's write tools (R-13nb-14/18, R-13nb-26 b/f; AF-11)

    static let putBack = MCPToolDeclaration(
        name: "put_back", rung: .edit, title: "Put back from the tray",
        description: """
            Put a deleted block (block_id) or a deleted take (take_id) back from its note's tray \
            (read_note with with_tray: true lists them; they wait there 30 days). A block returns \
            to its own place in the note; a take to its block's takes. One undo for the author. \
            Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "block_id": .object(["type": "string", "description": "A deleted block from the tray."]),
                "take_id": .object(["type": "string", "description": "A deleted take from the tray."]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let setEntryDate = MCPToolDeclaration(
        name: "set_entry_date", rung: .edit, title: "Set a note's date",
        description: """
            Set a note's date (entry_date, yyyy-MM-dd — e.g. bringing in an old journal entry), or \
            clear it with null. One undo for the author. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note."]),
                "entry_date": .object(["type": ["string", "null"], "description": "yyyy-MM-dd, or null to clear."]),
            ]),
            "required": .array(["note_id", "entry_date"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let saveVersion = MCPToolDeclaration(
        name: "save_version", rung: .writeNew, title: "Save a version of a note",
        description: """
            Save the whole note as it is now as a version (the author's Note ▸ Versions — an \
            edition they can come back to). Nothing in the note changes. read_note with \
            with_versions: true lists them. Returns JSON with the version_id.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note."]),
            ]),
            "required": .array(["note_id"]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)

    static let fileNoteInChapter = MCPToolDeclaration(
        name: "file_note_in_chapter", rung: .writeNew, title: "File a note under a chapter",
        description: """
            File a note that is already in a book under one of that book's chapters (section_id — \
            from list_notes or create_section), or unfile it with null. Its place in the book is \
            unchanged. Returns JSON.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "note_id": .object(["type": "string", "description": "The note (a member of the book)."]),
                "book_id": .object(["type": "string", "description": "The book."]),
                "section_id": .object(["type": ["string", "null"], "description": "The chapter, or null to unfile."]),
            ]),
            "required": .array(["note_id", "book_id", "section_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    static let setBookRule = MCPToolDeclaration(
        name: "set_book_rule", rung: .writeNew, title: "Set what a book collects",
        description: """
            Change how a book collects, as the author's rule editor does — any of: rule (tags by \
            path, e.g. {"or": [{"tag": "percy"}, {"tag": "percy/pt-en"}]}; {"star": true} for \
            starred; {"not": …}; null clears it), outflow (the tag paths notes written in the book \
            wear; [] clears), new_matches ("join" quietly at the end, or "wait" at Arrivals). A \
            missing tag is created in the book's wing. A finished or archived book keeps the \
            change and collects again when the author reopens it. order (optional) also sets the \
            order the book shows its notes in, exactly as set_book_order does — and so, like it, \
            needs edit on the book (the rest needs write new) and is refused on a finished or \
            sealed book. A gathering's rule stays the author's (its order is set_book_order's). One \
            undo for the author. Returns JSON with the book's collecting facts and its order; when a \
            rule lands, matches_wait says its matches wait at Arrivals, \(MCPBookFacts.waitingCountKey) \
            how many of them you can read, and \(MCPWriteTools.beyondReachKey) that notes beyond your \
            reach, if any, are not counted.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "book_id": .object(["type": "string", "description": "The book."]),
                "order": orderOption,
                "rule": .object(["description": "The rule (one term), or null to clear."]),
                "outflow": .object(["type": "array", "items": .object(["type": "string"]),
                                    "description": "Tag paths, in order."]),
                "new_matches": .object(["type": "string", "enum": .array(["join", "wait"]),
                                        "description": "Join quietly at the end, or wait at Arrivals."]),
            ]),
            "required": .array(["book_id"]),
            "additionalProperties": false,
        ]),
        scopes: [.book, .wing])

    // MARK: - U4 — navigation (R-13nb-23 + R-13nb-26 (g); AF-11 F-3)

    /// VX-676 (her sitting + mid-run amendment, 2026-10-28): the description
    /// says the OFFER — the default ask, the dial's two other values, the
    /// at-once answer with nothing following — and VX-675's version target.
    /// Truth-pinned in `MCPShowOfferServerTests`. PROVISIONAL words (VX-234).
    static let showInApp = MCPToolDeclaration(
        name: "show_in_app", rung: .read, title: "Show in Variorum",
        description: """
            Show the author something in Variorum — ONLY when they ask you to show them, never on \
            your own. By default it is OFFERED: Variorum says what you asked to show, and the author \
            opens it with one press whenever they like. They may set Variorum to move their view at \
            once instead (only while Variorum is the app in front; otherwise it is offered) or never \
            to show. It never raises a window. It answers at once — {"shown": true} if it moved, \
            {"offered": true} if it was offered — and nothing follows when they open it, so don't \
            call again to check. target "note" (note_id; block_id lands on that \
            block, and select — words in that block's shown take — selects them with the find \
            bar ready), "takes" (note_id + block_id: the note's Takes, that block's takes open), \
            "lens" (note_id + lens_id: the Lenses board showing that lens), "book" (book_id, \
            optionally section_id: that chapter), "wing" (wing_id; "" is Home: Variorum switches \
            to that wing, as its own wing switcher does) or "compare" (note_id + peer_ids — one to \
            three other notes in the same wing: Variorum's Compare with note_id first and each peer \
            beside it, replacing the columns open; rows line up where the notes share history, as \
            duplicate_note's copies do, and "related blocks only" opens off when they don't), or \
            "version" (note_id + version_id — one of the note's saved versions, as read_note's \
            with_versions lists them: that version full size, read-only). Returns JSON, or why \
            nothing was shown.
            """,
        inputSchema: .object([
            "type": "object",
            "properties": .object([
                "target": .object(["type": "string",
                                   "enum": .array(["note", "takes", "lens", "book", "wing", "compare", "version"]),
                                   "description": "What to show (default note)."]),
                "note_id": .object(["type": "string"]),
                "block_id": .object(["type": "string"]),
                "select": .object(["type": "string", "description": "Words to select in the block's shown take."]),
                "lens_id": .object(["type": "string"]),
                // VX-675: one of note_id's saved versions (target version).
                "version_id": .object(["type": "string",
                                       "description": "target version: a saved version of note_id (read_note's with_versions lists them)."]),
                "book_id": .object(["type": "string"]),
                "section_id": .object(["type": "string", "description": "A chapter of the book."]),
                "wing_id": .object(["type": "string",
                                    "description": "The wing (\"\" is Home; list_wings lists the ones shared with you)."]),
                "peer_ids": .object([
                    "type": "array", "minItems": 1, "maxItems": .int(MCPShowTool.comparePeerCap),
                    "items": .object(["type": "string"]),
                    "description": "target compare: the notes beside note_id, in column order (one to three).",
                ]),
            ]),
            "additionalProperties": false,
        ]),
        scopes: MCPToolDeclaration.everyScope)
}
