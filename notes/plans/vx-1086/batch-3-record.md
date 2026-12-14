# VX-1086 — BATCH 3 record: the All Wings Library (VX-1041), with H-1 (VX-1188)

**NOT DONE (first line, kept current):** BATCH 3b — everything is written, the core and the Mac target COMPILE and the core neighbours are GREEN (§3b.12); a second QUIET holds the rest of the queue: the core package whole under the width cap and the phone build are NOT RUN (§3b.12 "still queued"). No hosted pin has run, no walk, no capture.

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by `notes/plans/vx-1086-execution-plan.md` §2, §3, §6, §7 and §9 BATCH 3 (with §9's "BATCH 1's HOSTED WINDOW" for H-1). Worktree `~/dev/variorum-vx-1086`, branch `vx-1086-wings`, from `1e8032413`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3, §6, §7, §9 BATCH 3 and the batch 1 hosted window; batch 1's and batch 2's records whole; SurfaceContracts — The app (the sidebar bullet and its search field, the keyboard family), The Library (all of it), the wing switcher's line of The Bookcase and books; the design record `notes/plans/vx-1036-organizing-inside-a-book.md` §4b W-1…W-9, §4d's "Wings, as she amended them", §4f's wings bullet; mockup frame 5 (5a · 5b · 5c, its HTML read as text); `notes/plans/fixes/vx-819-search.md`'s FOR A LATER READER.

## LIVE STATUS

| # | Piece | Status |
|---|---|---|
| 0 | This record | DONE (this commit) |
| 1 | Core: the span of wings — `WingSpan`, `wingScope(column:span:)`; the wings taking part (`WingSpan.takingPart`) | DONE (`a401ec687`) — §1 |
| 2 | Core: every Library read takes the span (listing, pages, catalog, search family, `timelinePage`, `library`); rows say their wing on the span; `#tag` across wings; P1 pins | DONE (`a401ec687` + the pins' commit) — §1; `AllWingsLibraryReadsTests` + `AllWingsLibraryP1Tests` GREEN (10 tests); the neighbours green (309 tests in 72 suites) |
| 3 | The scope's state (per window, in memory) | — |
| 4 | The faces: the dropdown's entry, the masthead word, the removed line, the rows' dots, the chip, the sidebar field | — |
| 5 | THE INVENTORY SEAM: every Library row act and bulk act, the wing it reads today | AT THE SEAM (this commit) — §2; the mixed-wing bulk acts' options §2b wait on the architect |
| 6 | ⌘K's row (P-1086-A-8) | — |
| 7 | H-1 — the Timeline's load task keyed on the wing | — |
| 8 | Close: core suites, core whole, Mac `build-for-testing`, phone build, OWED list, walk rows | — |

## 1. The core: the reads over a span of wings (headless; GREEN)

**The span** (`Sources/VariorumCore/Domain/WingSpan.swift`): one wing (`.one` — every shipped scope) or the All Wings Library's (`.allWings` — the wings taking part, sorted and deduped; it stays the All Wings Library's even when one wing or none takes part). `WingSpan.takingPart(orderedWingIDs:choices:)` is her order less the wings switched out (R-1036-36).

**The one fragment** (`Queries.wingScope(column:span:)`, `WingQueries.swift`): each wing's arm, ORed — `column IN (…)` for the additional wings, and Home's arm with the dangling rule (`column = '' OR column NOT IN (live wings)`) exactly when Home is in the span; a one-wing span is `wingScope(column:wingID:)` byte for byte; an empty span is `0`.

**NOT widened: the bound twin `boundWingScopeSQL`** (the brief named it). No Library read composes it — its consumers are the Bookcase's held statements, which stay one wing (the Bookcase never spans wings). A set form with no caller would be dead code; recorded, not built.

**Every Library read takes the span** — each as a new `wings:` parameter (or a `wings:` overload) beside the one-wing form, which forwards and answers unchanged (zero edits to existing tests): `catalogNotesPage`, `searchCatalog` (its book, note and block arms), `catalogBooks`, `catalogBlocks`, `catalogBookHits(saysWing:)`, `catalogTaggedBlocks`, `timelinePage`, `library`; the search family through `SearchScope(wings:)` (`searchPassages`, `searchGroups`, `searchCounts`, `searchTagAssociations`, `searchTagOffers`, `searchChapterHits(saysWing:)`).

**The composer** (`Domain/SearchComposer.swift`, the tag fold's border honoured): the injected `Environment.wingScope` takes a `WingSpan` where it took a wing id; every call site hands it `scope.wings` (or the function's `wings`); `listingNarrowing`, `listingCounts`, `wingTagVocabulary`, `typedTagPaths`, `tagPaths` and `composeFilter` take `wings:`, each keeping its `wingID:` form as a one-line forward. In the `.tagPath` arm only the wing predicate's ARGUMENT changed (`root.path = ? … AND <wing on root.wing_id>`); the `.tag(id)` arm, `tagSubtree`, `appliedTags` and every stored-tag-id lookup are untouched. No new tag-reading SQL.

**Each row says its wing on the All Wings Library's span** — `CatalogHit.wingID`, `TimelineItem.wingID`, `SearchChapterHit.wingID` (nil-defaulted; nil on every one-wing read, and on a scrap): selected IN the page's own statement as `Queries.effectiveWingSQL(…) AS wing`, only on the span (so every one-wing statement's text — and the frozen-builder pins over it — is unchanged). A search group's note head says it through `searchGroupHomes`' bounded read of the page's homes.

**`#tag` (R-1036-13):** a typed `#path` over the span names that path's tag in every wing taking part — the listing's narrowing (the driver's root lookup reads the span), the typed search's filter, the association's books; a wing switched out is absent. A tag offered as a chip is offered once per path: `SearchTagOffer.offers` already dedupes by the folded path, so no code was needed (pinned).

**Pins** (`Tests/VariorumCoreTests/AllWingsLibraryReadsTests.swift`, FEATURE pins — a new scope): the fragment's text (one-wing byte-identity, the OR, the empty span); the taking-part rule; the listing's pages over the span = the catalog's uncapped order, every wing taking part once, the gone wing's note as Home's, Attic's never, each hit's wing; the books and the palette's catalog; the Timeline and `library`; the search's groups, heads, counts and passages; `#tag` across wings (the narrowing, the typed search, the associated books, the counts, one offer per path; the one-wing narrowing unchanged); the tagged blocks. "Test run with 10 tests in 2 suites passed after 2.521 seconds."

**P1** (`AllWingsLibraryP1Tests`, numbers from the run):
- An all-wings listing page (the edited sort, 80 rows, one wing of three switched out — the residual filter's worst honest mix), VM steps: "6589 steps at 300 notes · 6573 at 1,200" — flat (the paging pin's own shape).
- An all-wings search, fixed probe (four notes in the wings taking part), page requests: "2k notes groups 131 · counts 74 pages · 10k notes groups 143 · counts 82 pages" — tracks its matches × log, never the corpus (`SearchP1Tests`' shape).

**The neighbours:** `swift test --filter 'Search|LibraryPaging|LibraryPoolPaging|Timeline|Catalog|LibraryDay|DanglingWing|WingScoped|TagTimeline|MCPSearch|MCPRead'` → "Test run with 309 tests in 72 suites passed after 12.111 seconds." The MCP door's search builds one `SearchScope(wingID:)` per wing as before (no file under `Sources/VariorumMCP/` changed).

## 2. THE INVENTORY SEAM — every act a Library row or selection offers, and the wing it reads TODAY

Traced in the code at `085e6b0c5` (`Features/Library/LibraryCatalogView.swift` `postRowMenu` · `tagsRow` · `postRow` · `noteCard` · `bookLine` · `bulkRow`; `LibraryBulkRow.swift`; `LibraryCatalogTagActs.swift`; `Core/Views/WingNoteDoors.swift`; `Core/Views/NotePicker.swift`; `Core/Views/BookRowMenu.swift`; `Core/Views/LibraryInfoPanel.swift`; `Shared/TypedTagPath.swift`; `Features/Tags/TagsViewModel.swift`; `Features/Readings/ReadingViews.swift`; `Operations+Tag.swift`). "Another wing's row" = a row of wing W shown in the All Wings Library while she stands in S ≠ W. The single-row verdicts need no ruling (the brief): each reads the note's or book's own wing, and the two that do not get a one-line fix with a hosted pin.

### 2a. Single-row acts

| # | Act (its doors) | What it reads today | On another wing's row, with today's code | Plan (single-row — no ruling) |
|---|---|---|---|---|
| R1 | **Open** (the title, a double-click, the menu's Open; a card's click) | the note by id | opens it; the app's wing FOLLOWS the note ("Now in W" — `WingFollow`) | right. The follow must not end All wings (P-1086-A-6): the scope is the window's own state; the Library's re-ask on `session.wing.currentID` (its `.task(id:)`) is keyed on the scope instead while in All wings, so the follow does not reset her place |
| R2 | **Open Beside** · **Open in New Window** | by id | as R1 | right |
| R3 | **Star / Unstar** (menu; `StarDoor`) | by id; the star list is store-wide | stars it | right (Starred's faces are batch 4's) |
| R4 | **Rename…** (`noteRenameAlert` → `library.rename`) | by id | renames it | right |
| R5 | **Tags…** (`TagAssignmentSheet`) | the NOTE's wing's vocabulary (`TagAssignmentViewModel` — `effectiveWing(ofPost:)`) | offers W's tags; applies them | right |
| R6 | **The row's tag "+" field — typing a path** (List row and card; `NoteTagsRow` / `CatalogNoteLine` `onApply` → `applyTypedPath`) | the NOTE's wing (`TypedTagPath` resolves and mints in `effectiveWing(ofPost:)`) | applies or mints the path in W | right |
| R7 | **The row's tag "+" field — its SUGGESTIONS** (`allTags: tags.tags`) | **the STANDING wing's vocabulary** (`TagsViewModel` — the current wing's) | **WRONG:** a W row is offered S's tags; picking one applies by PATH in W, MINTING that path in W when W lacks it — a silent new tag in another wing | **FIX:** the suggestions read the ROW's wing — the vocabularies of the wings taking part, read once per listing (∝ their tags), keyed by wing; the row hands `allTags` its own wing's. Hosted pin: a W row's suggestions are W's |
| R8 | **A chip's ✕** (`removeTag(tagID, from: [id])`) | the tag by id | removes it | right |
| R9 | **Share with AI…** (menu; the grant sheet on `.note(id)`) | by id — a note grant has no wing | grants it | right |
| R10 | **Mark as Versions with… · Unmark Versions with…** (`NotePickerSheet`) | the SUBJECT's own wing (`NotePickerSource.corpusNotes` → `effectiveWing(ofPost:)`; `versionPeers` never offers another wing's) | offers W's notes | right |
| R11 | **Duplicate with Tags · Duplicate without Tags** | the op by id; the copy is born in the source's wing | copies in W | right |
| R12 | **Move to Wing ▸ · Copy to Wing ▸** (`WingNoteDoors`, `fromWing: nil`) | **the STANDING wing** (`destinations(from: fromWing ?? wings.currentID)`) | **WRONG:** a W row is offered W itself as a destination and never S; the pick of W lands on the op's own same-wing refusal | **FIX:** the Library passes `fromWing: hit.wingID` (the hit says its wing in All wings; nil in one wing keeps today's road). Hosted pin: a W row's destinations are every wing but W |
| R13 | **Export ▸ Markdown… · Markdown with Takes… · PDF…** | by id | exports it | right |
| R14 | **Archive** | by id | archives it (the listing re-asks) | right |
| R15 | **Delete Note…** (`NoteDeletion`) | by id | deletes it — to W's Trash; the toast's Undo puts it back | right (the Library masthead's Trash door stays the standing wing's — W-6) |
| R16 | **The owned-by badge** (the ascent) · **the shared-with-AI icon** · **the Private eye** · **the ask glyph** | by id | as their own doors (opening the owner book follows its wing) | right |
| R17 | **Dragging a row** (`.draggable(hit.id)`) onto another pane's book page or board | the drop's own op | a cross-wing add to a book refuses in words (`addPostToReading` → `requireSameWing`) — today's road for the Open list's cross-wing rows | right |
| R18 | **The info panel** (Open · open the book at a note · Close) | by id | as R1 | right |
| R19 | **A book row's menu** (`BookRowMenu`, elsewhere face: Open, star, Move to Wing ▸, Rename…, Settings…, Share with AI…, Duplicate…, Edit Rule…, Manage Notes…, Bind, Make a Book, Length & Extent…, Use as Daily Journal, the state doors, Export, Archive / Delete) | the reading by id; where a door reads a wing it is the BOOK's own (Move to Wing ▸ `destinations(from: reading.wingId)`; the name guard the book's effective wing, batch 1's C9; Manage Notes' candidates `library(wingID: reading.wingId)`) | acts on the book in its own wing | right — the sheets past each door are book faces (VX-1232's fence), traced only to their door |
| R20 | **A chapter row** (Books section) | opens the book's Outline at the chapter, by id | as R1 | right |
| R21 | **A passage line** (the search sheet) | opens the note at the block, by id | as R1 | right |
| R22 | **The band's tag offer** (`tag: #path ›`) · **the facets** (`+ archived`, `+ commits`, the book-state chips) | the question only | widen or narrow the All Wings question | right — the offer is once per path (§1) |

There is no "add to book" door on a Library row (R17 is the road); the Library's quick entry, ⌘N and the capture doors mint in the standing wing (W-2′ — unchanged).

### 2b. The bulk acts over a selection that spans wings — FOR THE ARCHITECT'S RULING (nothing built)

The bulk row shows while more than one note is picked (List only). Its acts, today:

| # | Act | What it reads today | Over a pick spanning wings S and W, with today's code |
|---|---|---|---|
| B1 | **Tag N notes ▸** (a menu of tags; `applyTag(tagID, to: ids)`) | the menu lists the STANDING wing's vocabulary (`tags.tags`); the act applies ONE tag id to each note, one transaction per note (the runner wraps no transaction) | each W note refuses `tagNotFound` (a tag of another wing does not exist in W — `applyTag`'s F-U5-2 guard), and the loop STOPS at the first refusal: the notes before it in `Set` order keep the tag, the rest do not, and the line says "tag not found". Partial, and which notes is iteration order |
| B2 | **Untag N notes ▸** (the tags the picked notes wear; `removeTag(tagID, from: ids)`) | the picked notes' own worn tags by id (`tagsOn` — `postTags`) | works per id (a note not wearing it is a no-op), but a PATH worn in both wings is listed TWICE (two tag ids, one path) and each row removes only its own wing's |
| B3 | **Share N notes with AI…** (the grant sheet on `.notes(ids)`) | by id — a note grant has no wing | grants every note; right |
| B4 | **Delete N notes…** (`NoteDeletion`, one ask naming the count) | by id | deletes every note, each to its own wing's Trash; the toast's Undo puts back exactly those notes; right |

**The fork the architect rules (B1 and B2; B3 and B4 need nothing):**
- **(a) BY PATH, each note in its own wing** — the menus list each PATH once (the union of the picked notes' wings' vocabularies for Tag; the worn paths for Untag); Tag applies each note ITS OWN wing's tag of that path, a note whose wing has no such path SKIPPED and said in the one partiality line ("Tagged 3 of 5 notes — Studio has no tag 'essays'"); Untag removes each note's own tag of that path. No tag is minted by a bulk act. Deterministic order; every note gets its turn (the typed-path batch's own semantics). *The recommended reading:* it is P-1086-A-7's single-row rule applied per note, and R-1036-13's "a path in every wing taking part".
- **(b) BY PATH, minting where missing** — as (a), but a wing without the path gets it minted (the row's "+" field's own semantics, `applyTypedPath`). Wider; a bulk act then creates vocabulary in wings she may not be looking at.
- **(c) One wing's pick only** — the Tag / Untag doors draw only while every picked note is one wing's (P-2: a door that cannot act is not drawn); Share and Delete stay. Narrowest; a mixed pick loses tagging.

Either (a) or (b) also fixes today's Set-order partiality for a one-wing pick (deterministic order, every note its turn).

## BATCH 3b — the All Wings Library's faces (a fresh implementer)

Implementer: `opus-implementer` (Opus, xhigh), a fresh session briefed by the plan's §9 BATCH 3 §2–§7, "THE ARCHITECT'S RULINGS AT THE INVENTORY SEAM" (R7, R12, P-1086-A-12) and "BATCH 1's HOSTED WINDOW" (H-1); this record's §1–§2. From `76c073653`.

Read before code (in this session's own context): CLAUDE.md and its loaded canon; the plan's §2, §3, §6, §7, §9 (BATCH 3 whole, the rulings at the inventory seam, batch 1's hosted window, batch 2's close and window); this record whole; batch 1's and batch 2's records; SurfaceContracts — The app (the sidebar bullet and its search field, the keyboard family), The Library (all of it), the wing switcher's line; the design record §4b W-1…W-9, §4d's wings, §4f's wings bullet; mockup frame 5 (5a · 5b · 5c, its HTML read as text); `notes/plans/fixes/vx-819-search.md`'s FOR A LATER READER.

### LIVE STATUS (3b)

| # | Piece | Status |
|---|---|---|
| b0 | This section | DONE (this commit) |
| b1 | Core: `Queries.allWingsSpan` — the span as the store says it, read inside the listing's transaction; its pin in `AllWingsLibraryReadsTests` | DONE (`2c4651deb`) — GREEN: "Test run with 11 tests in 2 suites passed after 6.536 seconds." |
| b2 | The scope's state (the catalog, per window, in memory; the place key; the deliberate switch ends it; the word returns; the one-wing fallback) | DONE (`d2ca0146e`) — compiles (Mac `build-for-testing`, §3b.12); hosted OWED; §3b.1 |
| b3 | The faces: the ▾ list's entry on both hosts (one declared act), the masthead word, the removed line, the rows' dots, the chip, the sidebar field | DONE (`d2ca0146e`) — compiles; hosted OWED; walk OWED; §3b.2 |
| b4 | R7 (a row's tag "+" suggestions read the row's wing) · R12 (Move / Copy to Wing from the row's wing) | DONE (`d2ca0146e`, pins `a970b5802`/`9624a238a`) — compiles; hosted OWED with one revert each; §3b.3 |
| b5 | ⌘K's row (P-1086-A-8) | DONE (`9624a238a`, compile fix `63ccb7aa6`) — compiles; hosted OWED; §3b.5 |
| b6 | The bulk acts by path (P-1086-A-12) | DONE (`9624a238a`) — compiles; hosted OWED; §3b.6 |
| b7 | H-1 and the Timeline's lenses over the span | DONE (`d2ca0146e`, `a970b5802`) — compiles; H-1 traced REAL, the pin rewritten to be able to fail, its revert OWED hosted; §3b.4 |
| b8 | Close: core suites, core whole, Mac `build-for-testing`, phone build, OWED list, walk rows | PARTLY: core suites and neighbours GREEN, Mac `build-for-testing` SUCCEEDED, the owed type names re-checked (§3b.8 corrected); the core whole and the phone build QUEUED under the second QUIET (§3b.12) |

### 3b.1 The scope's state (P-1086-A-6)

- **Where it lives:** `LibraryCatalogModel` — the window's one Library model (RootView's `@State`), so the pick is per window and in memory: `allWingsPicked`, `showsAllWings` (the pick while `session.wing.wingCount > 1`), `wingKey` (the standing wing's id, or `LibraryCatalogModel.allWingsKey` — a string no wing id can be), `showAllWings()`, `leaveAllWings()`. Never `WingState` (the phone's), never the store.
- **The read:** `read` asks over `Queries.allWingsSpan(db)` inside the listing's own transaction when the Library shows All wings, else `.one(standing)`; a pick left standing when the last other wing went is cleared there (the one-wing fallback). The listing remembers the span it was read over (`listedSpan` — `loadMoreNotes` pages it, never the standing wing NOW, which the follow may have moved) and its key (`listedWingKey`).
- **The statics:** `LibraryCatalogModel.listing(…wings:)` and `LibrarySearchModel.listing/groupPage/books(…wings:)` are the span forms; the `wing:` forms forward (the two pins that call them compile unmodified). The search model's `wing` became `wings: WingSpan` (paging and expansions ask the span; `searchChapterHits`/`catalogBookHits` say the wing on the All Wings span).
- **Re-ask and place:** the catalog's `.task(id: model.wingKey)` (was the standing wing); `LibraryCatalogPlace` keys every place on `wingKey`, so All wings is its own place and the cross-wing follow after an open never starts it over.
- **Ends:** `WingsModel.goTo` (the ONE deliberate road — the ▾ list, ⌘L's sheet, ⌘1–⌘9, both cycles) calls `deliberateSwitchMade`, wired per window by `RootView.wireAllWings` to `catalog.leaveAllWings()`. The Library masthead's word, pressed while it reads "All wings", goes through `WingsModel.cycleInPlace`, which first asks `libraryWordLeavesAllWings` (wired the same way): true returns the Library to the standing wing and moves her nowhere. The follow (`WingFollow` → `session.wing.switchTo`), Compare's lineage "go to", the MCP landing and New Wing…'s switch-in never pass `goTo`, so they never end it.

### 3b.2 The faces

- **The ▾ list** (`WingSwitcherMenu`, both hosts): its picker picks a `Pick` (`.wing(id)` · `.allWings`); "All wings" is the last entry, drawn while a second wing exists and a window's door is present (`@Environment(\.allWingsDoor)` — RootView's `allWingsDoor`: `isShowing` and `show`, which shows it in place where the focused pane is the Library, else adopts the Library there). Checked on the Library host while its Library shows it. One declared act, `.showAllWings` (`.surface`, app scope, available while `wingCount > 1`), in `WingSwitcherMenu.surfaceCapabilities` — `WingSwitcherTests.theWingActsAreDeclaredAndRendered` changed with it (JUSTIFIED EDIT, annotated). ⌘L's sheet, ⌘1–⌘9 and the cycles read `wings.rows` only — never the entry.
- **The masthead:** the Library host's word reads "All wings" (`WingCopy.allWings`, through `chromeLabel`) while it shows it, its hover "Back to “‹wing›” — the wing you're in"; the line "everything — sortable, searchable" is removed in every scope (R-1036-23).
- **The dots:** `WingRowDot` + `.wingRowDot(_:wings:)` (`Core/Views/WingDot.swift`) — a 7-pt dot in the wing's colour through `TagColorInk`, hanging 11 pt into the row's leading inset as an OVERLAY (aligned on the first baseline), so a row's measure and left edge are the one-wing Library's in every scope; hover and VoiceOver "in ‹wing›". Drawn on the List row and a search group's head (`postRow`), the card (`noteCard`), the book row (`bookLine` — the List, the capped region and the sheet's Books), the chapter row, the tagged-block line; nothing where the row says no wing (every one-wing read; a scrap). The Timeline's rows lead with the dot INLINE (the native list's inset is not that view's to hang it in).
- **The chip:** the band's place chip reads "in: all wings" (R-1036-41; `WingCopy.allWingsChipPlace`); recorded in the drawn oracle (`LibrarySearchDrawnSlot.wingChip`).
- **The sidebar field:** asks the catalog, which asks its own scope — nothing to route; its hover says "all wings" while the Library shows them (`SidebarSearchDoor.allWings`).

### 3b.3 R7 · R12

- **R7:** in All wings the listing reads each listed wing's vocabulary once (`Queries.allTags(db, wingID:)` per wing of the span — ∝ their tags; no new tag SQL), held as `wingVocabularies`; `suggestedTags(for:standing:)` hands a row its own wing's (a one-wing row the standing wing's held vocabulary, as before). Both renderers (`CatalogNoteLine`'s `allTags`, the card's `NoteTagsRow`) read it.
- **R12:** the row menu's `WingNoteDoors` gets `fromWing: hit.wingID` (nil on a one-wing row — today's road).

### 3b.4 H-1 — the Timeline's load task keyed on the wing: REAL by mechanism; the pin was hollow by its premise

- **The trace.** The Library's Timeline mode mounts `TimelineView` inside `LibraryCatalogView`'s `switch model.mode`; the view keeps its identity and its `@State` model across the Library masthead's in-place switch (`WingsModel.cycleInPlace` → `goTo(…, landing: false)` → `session.wing.switchTo`). With the load `.task` keyed on nothing it runs at mount only, so after an in-place switch every lens keeps the old wing's rows — the road is real, and the keyed task is what reloads it.
- **Why the pin passed under its own revert.** `aSwitchInPlaceReloadsTheMountedTimeline` loaded the model by hand (`setLens(.entryDate)`) before mounting, so its premise settle ("Home's rows") was already true before the window ever laid out; the switch then landed BEFORE the view's first `.task`, which read Studio with or without the key. Green on both sides by its own ordering, not by the code.
- **The pin, rewritten:** the model is handed over unread (its default lens, Last touched, is a stamp lens); the premise waits for Home's rows, which only the mounted view's own task can load; then the switch; then Studio's rows. Its one revert: in `TimelineView`, `.task(id: allWings ? LibraryCatalogModel.allWingsKey : session.wing.currentID) { … }` → `.task { … }` — the rows stay Home's. OWED hosted (the list at the close).
- **The keyed line stays.** It is now keyed on the All Wings Library or the standing wing (the cross-wing follow after an open from an All-wings Timeline never reloads it), and the model's `allWings` is set from the Library's scope before each reload; the lenses pass `Queries.allWingsSpan` to `library` and `timelinePage` (3a's span forms), each row wearing its dot.

### 3b.5 ⌘K's row (P-1086-A-8)

- `PaletteItem.Kind.searchAllWings` (the new kind, declared once; its words `CommandPaletteCopy.searchAllWings` — "Search all wings for “‹words›” ›"). `PaletteModel.refresh` reads `Queries.allWingsSpan` in its one read: while it holds more than one wing and the field asks words, the row follows "All matches in the Library ›" — until the palette widens (P-2: pressed again it would change nothing).
- Its press (`CommandPaletteView.pick` — no dismiss) runs `widenToAllWings()`: `widened = true`, the same words re-asked over the span in place (titles and passages); typing on keeps it; `prepare()` (once per open) narrows it again — never remembered.
- "All matches in the Library ›" read after widening carries `allWings` and runs `onSearchAllWings` (RootView: `searchLibrary(words, allWings: true)` — the Library shown in All wings with the words). Before widening it is today's road: the words carried, the Library answering in its own scope (PROVISIONAL P-1086-B3-2).
- The palette's rows wear no dot (P-1086-A-4 does not list them); opening a row from another wing is the ordinary open, the follow included.

### 3b.6 The bulk acts by path (P-1086-A-12, PROVISIONAL)

- **The menus** (`LibraryCatalogTagActs.swift`): `bulkTagOffers(_:standing:)` — in the All Wings Library each PATH once, the union of the picked notes' wings' vocabularies (`wingVocabularies`, read with the listing), in path order; on a one-wing listing the standing wing's vocabulary exactly as today. `bulkWornOffers` — `tagsOn` deduped by path. `LibraryBulkRow` is unchanged: a row's id is a representative tag of its path; the catalog maps it back to the path.
- **Tag** (`applyTagPath`): one read at the act (`BulkTagPlan.read` — each picked note's effective wing, that wing's tag of the path by `Queries.allTags`, the names of the wings without one), then one runner body applying each note's own wing's tag through `ops.applyTag` in id order, a refusal counted and the turn moving on; nothing minted. The one line (`LibraryCopy.bulkTagged`, PROVISIONAL P-1086-B3-3): "Tagged 2 of 3 notes. Attic has no tag “essays”." (+ " The rest refused: ‹reason›"), said only when some note did not get it, through the model's `report`, after the refresh.
- **Untag** (`removeTagPath`): each note's own worn tag of the path, read at the act (`TagChips.load`), taken off in id order, every note its turn.
- Share and Delete unchanged. The old id-keyed `applyTag(_:to:)` / `removeTag(_:from:)` stay (their pins and the row's chip ✕ use them).

### 3b.7 THE QUEUE (held under QUIET; run in this order at QUIET OFF)

1. `swift build --build-tests` (the core changed: `Queries.allWingsSpan` and its pin).
2. `swift test --filter 'AllWingsLibrary'` — the 3a suites plus `theStoresSpanIsTheLiveWingsLessTheOnesSwitchedOut`.
3. `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS'` from `App/Variorum/` — fix compile errors (nothing of 3b's app side has compiled yet).
4. Headless replicas of the chrome lints over the touched app files: `ChromeLineLimitTests`' rule and `NoLiteralColourTests`' forms (batch 2's method).
5. The core neighbours: `swift test --filter 'Search|LibraryPaging|Timeline|Catalog|DanglingWing|WingScoped|WingChoice|MCPSearch|MCPRead'`.
6. The core package whole: `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test`, its result line quoted here.
7. The phone: `xcodebuild build-for-testing -scheme VariorumMobile -destination 'generic/platform=iOS Simulator'` (`Shared/WingsModel.swift` changed).
8. Flip the LIVE STATUS rows, then the OWED list (3b.8) checked against the type names by grep, and the pointer report.

### 3b.8 OWED to the orchestrator's stage window (every TYPE name re-checked by grep after QUIET OFF; five file names that are not type names were replaced by their types)

- **This batch's own (Mac):** `VariorumTests/AllWingsLibraryTests` · `VariorumTests/PaletteAllWingsTests` · `VariorumTests/TimelineWingScopeHostedTests`.
- **Bug-class pins and their ONE revert each (never combined):**
  - R7 `AllWingsLibraryTests.aRowsTagSuggestionsAreItsOwnWings` — `LibraryCatalogModel.suggestedTags(for:standing:)`'s body → `standing`.
  - R12 `AllWingsLibraryTests.aRowsWingDoorsStartFromItsOwnWing` — delete the line `fromWing: hit.wingID,` in `LibraryCatalogView.postRowMenu`'s `WingNoteDoors` (its red is the call-site assertion — a context menu is not readable from a hosted test).
  - H-1 `TimelineWingScopeHostedTests.aSwitchInPlaceReloadsTheMountedTimeline` — in `TimelineView`, `.task(id: allWings ? LibraryCatalogModel.allWingsKey : session.wing.currentID) {` → `.task {`.
- **Changed with the contract:** `VariorumTests/WingSwitcherTests` (`theWingActsAreDeclaredAndRendered` — the new act, JUSTIFIED EDIT annotated).
- **Neighbours** (the catalog's read, place, paging, search state, the band, the switcher, the palette, the sidebar field, the Timeline, the registry walk): `LibraryReturnPlaceTests` · `VX408ListingRaceTests` · `LibraryPagingModelTests` · `LibraryTagFaceTests` · `SearchFoldedWordsRoutingTests` · `SearchChapterRowsTests` · `VX895SearchFacetHeaderTests` · `SearchBandQuoteBesideATagTests` · `SearchEmptyAnswerSentenceTests` · `PaletteSearchTests` · `PromoteAndPaletteTests` · `WriteTakesPanelRoutedCommandTests` · `SidebarSearchFieldRuleTests` · `SidebarSearchFieldShellTests` · `SidebarSearchFieldPlaceTests` · `WingDeliberateLandingTests` · `WingSwitcherChordTests` · `WingOrderBrainTests` · `WingDestinationsDeadWingTests` · `CapabilityRegistryTests` · `MCPSharedRowsRulesTests` · `BadgeFamilySplitTests` · `MCPIconTwinsTests` · `BookcaseCensusMenuTests` · `TimelineAndReadingsTests` · `TimelineReachWindowTests` · `LibraryControlsFlowRuleTests` · `LibraryControlsStableWidthsTests` · `LibraryControlsGeometryTests` · `VX350NarrowLibraryTests` · `LibraryBulkRowGeometryTests` · `TutorialCurrencyTests` · the source pins that read the changed files: `SidebarNoteRowMenuTests` · `DuplicateDoorsTests` · `LibraryViewScopeSwitchTests` · `BookRowMenuTests` · `WingPaletteDoorsTests` · `TimelineVoiceTests` · `PrivateMarkFaceTests` · `WingChordsAndLabelDoorTests` · `LibraryCardsWordTests` · `QuickEntryWingLabelTests` · `VM61MacStatusSeamPinTests`.
- **The chrome lints and the wording sweeps (copy changed):** `NoLiteralColourTests` · `ChromeLineLimitTests` · `DeadVocabularyTests` · `VocabularySweepTests` · `StatusSeamVocabularyTests`.

### 3b.9 The walk rows for the orchestrator's hands (dev-store Debug build; three wings, one switched out)

1. The ▾ list open on the Library masthead AND the Bookcase masthead: "All wings" last, no dot, after the wings' dotted rows; on the Library it switches in place (checked), on the Bookcase it opens the Library in All wings.
2. All wings in List, Cards and Timeline — both voices, light and dark: every row's dot (hanging in the inset; the Timeline's inline), its hover "in ‹wing›"; the masthead reads "All wings ▾"; the old line gone in every scope; the sidebar still says "in ‹wing›".
3. A search there: the band's "in: all wings" chip; passages from several wings; `#tag` across two wings (the path in each).
4. A wing switched out (Settings ▸ Wings) and absent from the listing and the search — nothing says so.
5. ⌘K: "Search all wings for “…” ›" after "All matches in the Library ›"; pressed — the palette stays and answers across wings; "All matches" then opens the All Wings Library with the words.
6. Opening another wing's row — "Now in …" — and coming back: the Library still in All wings, at its place.
7. The masthead word pressed while it reads "All wings": back to the standing wing's Library, no switch; pressed again, it cycles.
8. The tag "+" on another wing's row suggesting THAT wing's tags; its Move to Wing ▸ offering every wing but its own.
9. A mixed pick (⌘-click rows of two wings): Tag N notes ▸ lists each path once; tagging a path one wing lacks — its one line; Untag by path.
10. Deleting the last other wing while the Library shows All wings: the Library falls back to the standing wing.

### 3b.10 PROVISIONALs (for her, in the QUESTIONS bundle; none gates the core)

- **P-1086-B3-1 — the words, as a set:** the ▾ entry and the masthead word "All wings" (frame 5a); the word's hover "Back to “‹wing›” — the wing you're in"; the chip "in: all wings" (R-1036-41's own); the dot's hover and VoiceOver "in ‹wing›" (P-1086-A-4's); the registry verb "Show All Wings" and its note; the sidebar field's hover "Search the Library in all wings — ⏎ moves into the Library, esc clears"; ⌘K's "Search all wings for “‹words›” ›" (W-8's).
- **P-1086-B3-2 — "All matches in the Library ›" before widening** carries the words into the Library as it stands: a Library already showing All wings answers there. Alternative: the road narrows the Library to the standing wing (the palette's own question).
- **P-1086-B3-3 — the bulk Tag's one line:** "Tagged 2 of 3 notes. Attic has no tag “essays”." (+ " The rest refused: ‹reason›"), through the Library's message row, only when some note did not get the tag. Alternatives: name the notes left untagged; say nothing for a wing lacking the path.
- **P-1086-B3-4 — where the dot sits:** hanging 11 pt into the row's leading inset as an overlay (a row's measure and left edge never move — frame 5's dot hangs the same way); the Timeline's rows lead with it inline (a native list's inset). Alternatives: inline everywhere (titles move 15 pt in All wings); hang the Timeline's too.
- **P-1086-B3-5 — ⌘K after widening:** the widening row leaves once pressed (pressed again it would change nothing), and the palette's rows wear no dot (P-1086-A-4 lists none). Alternatives: keep the row as a no-op; dots on the palette's rows.
- **P-1086-B3-6 — the ▾ list's pick of a wing from an All Wings Library** lands on that wing's Bookcase (VX-833's one road, unchanged), ending All wings. Alternative: the Library of that wing, in place (the masthead word's road).

### 3b.11 Residuals (for the orchestrator — tickets, not built)

- **The follow of moves in other wings.** In All wings the listing still follows the membership moves of the STANDING wing only (`LibraryViewModel.start`'s held window, the shell's `.task(id: session.wing.currentID)`): a note minted, deleted or moved in ANOTHER wing taking part by a road outside this window's row acts (the wire, a sync apply, another window) shows at the next question or act. Widening the held window to the span is a container-rate observation over more rows; recorded, not built.

### 3b.12 After the first QUIET OFF — the runs (and the second QUIET)

- `swift build --build-tests`: "Build complete! (42.32 sec)".
- `swift test --skip-build --filter 'AllWingsLibrary'`: "✔ Test run with 11 tests in 2 suites passed after 6.536 seconds."
- Mac `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS'`: the first pass failed in ONE place — `PaletteModel.refresh`'s read returned an untyped tuple beside a `?? ([], [], 0)` fallback, which inferred `Any`; the closure now names its `Answer` type (`63ccb7aa6`). The second pass: "** TEST BUILD SUCCEEDED **". The only warnings in touched files are two pre-existing lines (`LibraryCatalogPaging.swift:220`'s `makeAsyncIterator` import note, `LibraryCatalogView.swift:1741`'s `probeSpace`) — neither is 3b's.
- The chrome lints, read over 3b's diff: no literal colour (every dot's ink through `TagColorInk`), no new `fixedSize`.
- Core neighbours (`swift test --skip-build --filter 'Search|LibraryPaging|Timeline|Catalog|DanglingWing|WingScoped|WingChoice|MCPSearch|MCPRead|AllWings'`): "✔ Test run with 337 tests in 74 suites passed after 19.221 seconds." (and "✔ Test run with 15 tests in 10 suites passed after 17.657 seconds." beside it), exit 0.
- The source pins that read the files 3b changed were read against the new text (`WingDeliberateLandingTests`, `WingSwitcherChordTests`, `BadgeFamilySplitTests`, `MCPIconTwinsTests`, `WingPaletteDoorsTests`, `TimelineVoiceTests`, `PrivateMarkFaceTests`, `TutorialCurrencyTests`, `QuickEntryWingLabelTests`, `CapabilityRegistryTests`' row-menu walk and the rest in §3b.8): every string they look for is still there; they join the OWED list.

**Still queued (a second QUIET arrived during the neighbours' run — nothing new started):**
1. The core package whole: `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test` (from the worktree root), its result line quoted here.
2. The phone: `xcodebuild build-for-testing -scheme VariorumMobile -destination 'generic/platform=iOS Simulator'` from `App/Variorum/` (`Shared/WingsModel.swift` changed).
3. Flip b8 and the first line; the pointer report.
