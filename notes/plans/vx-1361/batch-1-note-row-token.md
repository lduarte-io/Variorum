# VX-1361 BATCH 1 — a note row's drag carries a declared type (VX-1336)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 1 BRIEF". Nothing here is canon; what canon or another batch should take from it is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no hosted run, no stage claim, no app launch by this session. Every RED and GREEN is PREDICTED, PENDING the window; nothing is walked. The Lenses and Compare grips still carry plain text (VX-1354, not a member).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: CLAUDE.md and its canon; the run's plan file; the brief's records (`batch-4-fixes.md`, `batch-4-drag-sweep.md`, `batch-4-look-b.md`); the resiliency protocol; SurfaceContracts (The app, The Library, The Bookcase and books, The note); TEXTKIT2_NOTES' drag findings; every drag source and drop target in the code | DONE |
| 1 | This record and THE INVENTORY (with the IMPORTS column the orchestrator asked for) | DONE (`c6037d137`; the column in the record's second commit) |
| 2 | The seam, kept on the old tree: the token, its plist declaration, its `DragTypeDeclarationTests` line, the book row's handler as a function nothing calls yet | DONE (`805435a7f`) |
| 3 | The fix: the Library's and the Pool's rows hand the token; the Bookcase's book row takes it and no text | DONE (`4539799e3`) |
| 4 | The pins | WRITTEN (`e62378be7`). The three source pins RUN HEADLESS (a throwaway SwiftPM copy of the walk over this tree's sources): red before the fix on exactly the three traced sites, green after. The hosted ones PENDING the window |
| 5 | Both trees built; the WINDOW PLAN exact; READY | DONE — **READY** (this commit). FIXED `DerivedData/vx1361-b1`, OLD `DerivedData/vx1361-b1-old`, both `TEST BUILD SUCCEEDED` with no compile fix |
| 6 | The window: O1, F1, F2 | PENDING the orchestrator's GO |
| 7 | The walk (the checklist below) | PENDING its driver |

## THE INVENTORY (the code of `620c1466a`; paths under `App/Variorum/Variorum/`)

The grep: every `draggable(`, `.onDrag`, `ChipDragSource(`, `NSItemProvider(`, `beginDraggingSession`, `.itemProvider`, `.dropDestination(for:`, `.onDrop(`, `DropDelegate`, `registerForDraggedTypes` and dragging-destination override in `Variorum/`, `Shared/` and `VariorumMobile/`, comment lines excluded. `Shared/` and `VariorumMobile/` hold no drag source and no drop target (the phone's two hits are `keyboardDismissMode = .onDrag` and swipe gestures).

### The sources

| # | What is dragged | Where | What it publishes | Plain text? |
|---|---|---|---|---|
| S1 | A Library note row (List and the search listing) | `Features/Library/LibraryCatalogView.swift:1514`, `.draggable(hit.id)` | the bare note id, `String` | **YES — fixed here** |
| S2 | A Pool row | `Features/Pool/PoolPostsView.swift:545`, `.draggable(item.postID)` | the bare note id, `String` | **YES — fixed here** |
| S3 | A block's grip in Lenses | `Features/Takes/LensesBoardView.swift:642` | `lens-move:<block>`, `String` | **YES — VX-1354, not a member; on the pin's allow-list** |
| S4 | A block's grip in Compare | `Features/Takes/CompareBoardView.swift:2196` | `compare-move:<post>:<block>`, `String` | **YES — VX-1354, not a member; on the pin's allow-list** |
| S5 | A snippet card; a snippet row in the note's side panel | `Features/Pool/BlocksAreaView.swift:552`, `Features/Pool/ScrapsPanel.swift:155`, `.onDrag { PoolViewModel.dragProvider }` | `io.lduarte.variorum.poolblock` alone (`Features/Pool/PoolSection.swift:165`) | no — its own type, never text; NOT CHANGED. That type is an AppKit pasteboard type and is not declared in the plist; only the editor's AppKit road reads it (FOR THE ORCHESTRATOR 3) |
| S6 | An Open list row | `Features/Library/SidebarView.swift:1391` (`ChipDragSource`) | `OpenNoteDragToken` | no |
| S7 | A row of the sidebar's AI section | `Features/MCP/MCPTrailSection.swift:239` | `MCPTrailDragToken` | no |
| S8 | A book row; a shelf's chip; a shelf row in the ⋯ panel | `Features/Shelf/ShelfView.swift:726`, `BookcaseStrip.swift:279`, `:593` | `BookcaseDragToken` | no |
| S9 | A book's note or chapter: the page, the navigator, a laned List | `Features/BookView/BookView.swift:1129`, `:1317`, `:3370`, `:5577`; `BookLanes.swift:739` (`bookDrag`, `BookDragToken.swift:47`) | `BookDragToken` | no |
| S10 | The Book Panel's rows | `Features/BookView/BookPanelView.swift:348`, `:388` | `BookPanelDragToken` | no |
| S11 | A lane's row in a sheet | `Core/Views/ReorderLineList.swift:199` | `ReorderRowToken` | no |
| S12 | A wing's card | `Features/Settings/WingsPane.swift:200`, `:213` | `WingCardDragToken` | no |
| S13 | Selected words in an editor, a pane, a text field, a PDF or a web reference | the system's own text drag, no code of ours | the words | yes, and rightly: text is what it carries |
| S14 | Everything built on `DragGesture` or `mouseDragged` (seams, the Canvas, the ✂, Write's block grip, the comment card's scroller) | — | nothing: no pasteboard | — |

### The targets

| # | Target | Takes | What it does with it | Reads a string as an id or a token? | IMPORTS? (a dropped file or foreign text becomes a new note or snippet) |
|---|---|---|---|---|---|
| T1 | The Bookcase's book row, `Features/Shelf/ShelfView.swift:729` | `.onDrop(of: [.plainText])` | hands ANY string to `ShelfViewModel.addPost` as a note id | **YES — fixed here** (it takes `NoteDragToken` alone now) | no |
| T2 | Lenses' slots and end zone, `LensesBoardView.swift:567`, `:614`, `:682` | `String` | parses `lens-move:` | YES — VX-1354 | no |
| T3 | Compare's end zone and slots, `CompareBoardView.swift:1968`, `:2265` | `String` | parses `compare-move:` | YES — VX-1354 | no |
| T4 | The whole sidebar column, `SidebarView.swift:500` | `.fileURL`, `.plainText` | `ImportModel.handleDrop(into: .library)` | no — a foreign-text door, kept | **IMPORTS**: a plain-text or Markdown file (`md` `markdown` `txt` `text`; any other is skipped by name) → a note each, in this wing's library, one undo entry; words → one note |
| T5 | The Snippets listing and, separately, its dashed zone, `BlocksAreaView.swift:403`, `:622` | `.fileURL`, `.plainText` | `ImportModel.handleDrop(into: .pool)` | no — a foreign-text door, kept | **IMPORTS**: the same files, or words → snippets in the group shown (the first group when none is picked; with no group at all the drop answers false) |
| T6 | An editor (Write, a book's open note), `Features/Editor/EditorTextView.swift:619`–`661`, `:924`, `:970` | `NSTextView`'s own types and `poolblock` | types the words through the paste flag; a snippet as a copy with lineage | no — a foreign-text door, kept | no new note or snippet: words land inside the note as text |
| T7 | The Bookcase's board, `ShelfView.swift:203` (`BookcaseImportDrop`) | `.fileURL` | `DocumentImporter.importURLs` | no | **IMPORTS**: a file → a note in the Pool, a folder → a book on the shelf shown (the Variorum document format); one undo entry |
| T8 | The declared-token targets: `BookcaseStrip.swift:93`, `BookPanelView.swift:607`, `BookLanes.swift:516`, `OpenListDrag.swift:261`, `:328`, `:346`, `MCPTrailSection.swift:280`, `ReorderLineList.swift:236`, `WingsPane.swift:165`, `:347`, `:361` | one token each | their own act | no | no |

**The importing targets, as one list:** the sidebar column (T4), the Snippets listing and its dashed zone (T5, two targets), the Bookcase's board (T7). T4 and T5 share one plain-text importer (`Features/Import/ImportModel.swift`); T7 goes through the document importer (`Features/Import/DocumentImporter.swift`), which is what VX-118 is about.

**Leg E6's target, corrected.** The brief asks for "whichever sidebar row took leg E6's drop". No sidebar row takes a note. The driver's row E6 (`notes/plans/vx-1232/batch-4-look-b.md`) and its kept still show the Library row held over **the Bookcase's book row "garden log"** in the left window's page (T1), not a row of the sidebar; the later reading in the VX-1232 plan called it "a sidebar book row". The sidebar's one drop beside its Open list's reorder is T4. So T1 is the one target that must keep working for a note's row.

## THE MECHANISM, RE-TRACED (the kickoff's trace, proved again and carried to each receiver)

`draggable(hit.id)` hands SwiftUI a `String`. `String.exportedContentTypes()` is `public.utf8-plain-text` alone, so the drag's pasteboard offers the bare id as plain text. Two throwaway probes, run off screen on private pasteboards with a synthetic id (`notes/plans/vx-1361/probes/`), show what each receiver does with that and with a token:

| Receiver | The bare id (`public.utf8-plain-text`) | The token (`io.lduarte.variorum.note-item`) |
|---|---|---|
| A bare `NSTextView`, AppKit's four steps | entered `.copy`, updated `.copy`, prepare true, perform true; the text ends "alpha / beta00000000-…" | entered none, updated none, prepare false, perform false; the text unchanged |
| The import doors' item-provider reads (`ImportModel.handleDrop`) | `hasItemConformingToTypeIdentifier(public.plain-text)` true; the item loads as the id | false; no item |
| The Bookcase's book row as it stood (`canLoadObject(ofClass: NSString.self)`) | true: the string is handed to `addPost` as a note id, whatever it says | false |

So one payload made three faults (typed, minted as a note, minted as a snippet), and the one target that wanted the id took every string there is.

## WHAT WAS BUILT (one pointer per piece)

- **The token** — `Core/Views/NoteDragToken.swift` (`io.lduarte.variorum.note-item`, the note's id; the shared home because three features touch it), declared in `App/Variorum/VariorumInfo.plist`, a line in `DragTypeDeclarationTests`.
- **The two rows** — `LibraryCatalogView.postRow` and `PoolPostsView.row` hand `NoteDragToken(noteID:)`. The drag image is the system's snapshot of the row, as before.
- **The one target** — `ShelfView.shelfRow`: `.dropDestination(for: NoteDragToken.self)` calling `ShelfViewModel.acceptNotes(_:onto:)`, which hands each note to `addPost(_:to:)`, untouched: the same operation, the same refusals, the same choice sheet, the same silence. No light, no words (batch 3).
- **Comments corrected in place:** the plist's drag-types comment (no count; the new home named), `BookcaseDragToken`'s doc (it named the plain-text drop that is gone), and three test comments.
- **Not touched:** the sidebar's import, the Snippets drops, the editor (no product line under `Features/Editor/`), `Features/Takes/`, `PoolViewModel.dragProvider`.

## THE PINS

| Suite · test | On the OLD tree | On the fixed tree |
|---|---|---|
| `DragPayloadTests.everyDragHandsADeclaredToken` — the app-wide walk of the sources | RED (4 issues) — **RUN HEADLESS before the fix**: `LibraryCatalogView.swift:1514` hands `hit.id`, `PoolPostsView.swift:545` hands `item.postID`, and the two named entries are missing | GREEN — run headless after the fix |
| `DragPayloadTests.everyTargetThatTakesTextIsNamed` — the walk of the targets | RED (1) — **run headless**: `ShelfView.swift:729` takes `of: [.plainText]`, which no entry names | GREEN — run headless |
| `DragPayloadTests.aBooksRowTakesANotesTokenThroughItsOneHandler` | RED (2) — **run headless**: no target takes the token | GREEN — run headless |
| `DragPayloadTests.aNotesRowDroppedInANotesTextLeavesItsWordsAlone` (×2: a Library row, a Pool row) — the row's own payload on a mounted `EditorTextView`, all four steps, then the store | RED (8) PREDICTED: the editor takes the type, every step accepts, the id stands in the text and in a block | GREEN, PENDING |
| `DragPayloadTests.aNotesRowDroppedOnAnImportDoorMintsNothing` (×2) — the row's own payload handed to the sidebar's and the Snippets area's door | RED (12) PREDICTED: each door takes it and reports; one note and two texts, each the id | GREEN, PENDING |
| `DragPayloadTests.noTokenIsText` | GREEN (guard; the premise that a `String` is plain text inside it) | GREEN |
| `DragPayloadTests.aNoteDroppedOnABooksRowJoinsTheBook` — the token exported, read back, handed to the row's handler; the membership row stands | GREEN (guard: the handler is in the seam) | GREEN, PENDING |
| `DragTypeDeclarationTests` (3) — the new token's line | GREEN (the declaration is in the seam) | GREEN, PENDING |
| `MembershipChoiceTests.row17_theShelfRowsDropOffersTheChoice` — now driven through the row's handler with a token, not through the op under it (an honest edit; nothing weakened) | GREEN | GREEN, PENDING |

**How a pin knows what a row drags, without a drag:** the row's own source says which value it hands `draggable`; the pin makes that value and exports it by its own `Transferable` conformance. A hosted test cannot start a SwiftUI drag or drive a SwiftUI drop (the fake dragging info drives AppKit destinations only — `PoolDragTests`' note), so the walk proves the drag itself. The pin's named list carries VX-1354 for the Lenses and Compare grips (two sources, five targets) and fails when those entries go stale, so fixing them removes the entries.

## PROVISIONALS

- **P-1361-B1-1 — what a file, or words from another app, do on a book's row in the Bookcase.** Built: the row takes a note's row and nothing else. A file dragged there reaches the board's own import under it (a note in the Pool, a folder as a book; PREDICTED from SwiftUI's hit-testing, walk row C6b), and words are taken by nothing. Before: the row read both as a note id and refused with words about a missing note (VX-1357's file half). This is the default (a) of HER QUESTIONS 3, and it follows from "nothing reads a dropped string as an id"; it is written as provisional because a drop that refused now imports. Alternatives: (b) the file or the words become a note INSIDE that book (new behaviour, her option (b)); (c) the row takes them only to refuse in words of its own.

## FOR THE ORCHESTRATOR

1. **Leg E6's target was the Bookcase's book row, not a sidebar row** (THE INVENTORY, "corrected"). So VX-1337's "a book row takes a membership silently" is this same target: its light and its words belong with batch 3's Bookcase drops, and the sidebar has only its import (T4) and its Open list. The walk in the brief's row (e) is therefore the same drop as row (d).
2. **"No sheet" on E6 is the rule, not a fault.** The note dropped there was in no book, and a note in no book joins an owned book plainly; the choice sheet opens only for a note that lives in another book (`Domain/OwnershipDecision`; pinned by `MembershipChoiceTests`). What is missing there is a light and a line saying it landed: a plain add clears the last error and says nothing (`ShelfViewModel.addPost`).
3. **The snippets' type is not declared in the plist** (`io.lduarte.variorum.poolblock`). It works because its one reader is AppKit's raw pasteboard road in the editor. A SwiftUI target could not take it as it stands. Not changed (reserved); no fault met.
4. **What later batches inherit.** A sidebar or Bookcase target that should take a note's row uses `.dropDestination(for: NoteDragToken.self)`, and `aBooksRowTakesANotesTokenThroughItsOneHandler` names the one target there is, so a second one edits that pin. Batch 3, lighting the book's row, keeps `model.acceptNotes(tokens, onto: reading.id)` as its act. VX-1354, if added, removes four entries from `DragPayloadTests` (two sources, two takers) and its closing assertion.
5. **Outside the app:** a note's row dragged into another app (TextEdit, Mail) now drops nothing, where it dropped the raw id.
6. **Canon, for the closeout:** SurfaceContracts, The Library or The Bookcase: a note's row dragged from the Library or the Pool carries the declared type `io.lduarte.variorum.note-item`; the Bookcase's book row is the one target that takes it (the note joins by the add road's own rules), and no text receiver does.

## WINDOW PLAN (every leg `test-without-building` on prebuilt trees; nothing built and no source edited inside the window)

**1. The products (headless, no stage).**
- **FIXED** — the code of `4539799e3` (every later commit of this batch is `notes/` only: from the repo root `git diff --stat 4539799e3 HEAD -- ':(exclude)notes'` prints nothing), in `App/Variorum/DerivedData/vx1361-b1`, packages resolved fresh from the committed pins: `cd ~/dev/variorum-vx-1361/App/Variorum && xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1361-b1`. **`bft-fixed-1`, 23:25–23:30: `** TEST BUILD SUCCEEDED **`, exit 0, zero `error:` lines, no compile fix, no warning in a touched file.** Checked: `Debug/Variorum.app` is `io.lduarte.Variorum.debug` 1.7, `codesign -v` OK; its built `Info.plist` declares the eight drag types, `io.lduarte.variorum.note-item` last; the test binary holds each new pin's words and no probe string; the debug dylib exports `NoteDragToken` and `ShelfViewModel.acceptNotes(_:onto:)`.
- **OLD** — `~/dev/variorum-vx-1361-b1-old`, a throwaway worktree detached at `4539799e3` with that one commit's PRODUCT files reversed: `git show 4539799e3 -- App/Variorum/Variorum | git apply -R` (clean; four files: `LibraryCatalogView.swift`, `PoolPostsView.swift`, `ShelfView.swift`, `BookcaseStrip.swift`'s comment). KEPT on it: every test file (`diff -rq` of the two `VariorumTests/` folders: no difference) and the seam `805435a7f` (the token, its declaration, the unused handler); against `805435a7f` its product files show no difference. Its DerivedData is `App/Variorum/DerivedData/vx1361-b1-old` in THIS worktree (only `SourcePackages/` cloned from `vx1361-b1`, `workspace-state.json` repointed). **`bft-old-1`, 23:31–23:42: `** TEST BUILD SUCCEEDED **`, exit 0, zero `error:` lines.** Its xctestrun names only `~/dev/variorum-vx-1361-b1-old` (four times; the fixed one only `~/dev/variorum-vx-1361`), its test binary holds the same pin words, and the two dylibs differ as intended: the token appears in the two rows' and the book row's closures 12 times on FIXED and 0 on OLD, while both hold `acceptNotes`
- **After the window:** `git worktree remove --force ~/dev/variorum-vx-1361-b1-old` — not before it: the source pins read the tree their own `#filePath` names.

**2. The commands** (zsh, from `~/dev/variorum-vx-1361/App/Variorum`; each leg through `Tools/hosted-run`, which writes the console log, the bundle, the meta and `result.txt`; no `--claim` on it, since another leg or the walk follows — the caller releases):

```zsh
X=DerivedData/vx1361-b1/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
XO=DerivedData/vx1361-b1-old/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
pins=(DragPayloadTests DragTypeDeclarationTests PoolDragTests MembershipChoiceTests)
pins=(${pins/#/-only-testing:VariorumTests/})
reg=(
  AddToBookMintTests AlertCancelSweepTests AllWingsLibraryTests AllWingsSwitchedOutTests ArchivedBooksGroupTests
  ArchivedMarkTests BindDoorTests BookArchiveDeclarationTests BookArchiveDoorActTests BookCollectingDoorsTests
  BookDeleteAndDuplicateTests BookDoorsEverywhereTests BookDragPayloadTests BookFootDoorsTests
  BookListAIMarksFaceTests BookListAIMarksHoldTests BookListAIMarksHostTests BookListAIMarksMountedTests
  BookRowMenuTests BookSettingsArchiveRowTests BookcaseCensusMenuTests BookcaseCensusOverlayTests
  BookcaseDragFaceTests BookcaseGatheringCountTests BookcaseHintYieldsTests BookcaseMastheadPopoverTests
  BookcaseOutsideWriteTests BookcasePlacingGripTests BookcaseQuickEntryPlacementTests BookcaseRowFreezeTests
  BookcaseStarredShelfDropTests BookcaseStripChipTests BookcaseViewModelTests CalmPageHoverTests
  CapabilityRegistryTests ComesBackReceiptTests DebugOracleSingletonWindowTests DocumentImportDoorTests
  DuplicateDoorsTests GatheringKindWordTests IAAndTrashShapeTests LibraryCardsWordTests LibraryControlsFlowRuleTests
  LibraryControlsGeometryTests LibraryControlsStableWidthsTests LibraryInfiniteScrollTests LibraryListFaceRigTests
  LibraryListFaceTests LibraryPanelHostTests LibraryPreviewBrainTests LibraryReturnPlaceMountTests
  LibrarySortMenuTests LibraryTagFaceTests LibraryViewScopeSwitchTests LibraryWhenDoorTests MCPSharedIconClickTests
  MCPSharedRowsRulesTests MCPSharedRowsTests MarginHoverCommentTests NewBookSheetTests NoteDeleteConfirmEdgeTests
  NoteDeleteUndoTests NoteDeletionActTests NoteDeletionDeclarationTests NoteDeletionNavigateAwayTests
  NoteTagDeclarationTests OpenListDragFaceTests OpenListDragMountTests OpenListDropDoorTests OpenListDropRuleTests
  PoolTuckFaceTests PrivateMarkFaceTests QuickEntryWingLabelTests SearchBandQuoteBesideATagTests
  SearchChapterRowsTests SearchEmptyAnswerSentenceTests ShelfModelTests SidebarNoteRowMenuTests
  SidebarSearchFieldPlaceTests SidebarSearchFieldRuleTests SidebarSearchFieldShellTests StarActingTests
  StarDeclarationTests StarTargetingTests StatusToastCardsBandTests StatusToastEmptyBandRuleTests TourOfferCardTests
  TutorialCurrencyTests TutorialMCPChapterTests VX176LibraryTintTests VX349ListHeaderRestTests
  VX350NarrowLibraryTests VX350SearchToggleMountTests VX384LibraryFollowsMintsTests VX385PoolQuietReceiptTests
  VX895SearchFacetHeaderTests VocabularySweepTests WingBookMoveDoorTests WingChordsAndLabelDoorTests
  WingContentsArchivedWordsTests WingDeliberateLandingTests WingSwitcherChordTests WordsBandSurfaceTests
)
reg=(${reg/#/-only-testing:VariorumTests/})
# ../../Tools/hosted-run --targeted --evidence DerivedData/vx1361-b1-w/<leg> --expect-at-least <N> \
#   -- xcodebuild test-without-building -xctestrun "$X|$XO" -destination 'platform=macOS' "${sel[@]}"
```

`pins` is the suite of new pins and the three suites whose files this batch edited: **36 `@Test` declarations in 4 suites** (`DragPayloadTests` 7 · `DragTypeDeclarationTests` 3 · `PoolDragTests` 6 · `MembershipChoiceTests` 20). `reg` is every top-level suite of the test files that name one of the changed views or the plist (`LibraryCatalogView`, `PoolPostsView`, `ShelfView`, `BookcaseStrip`, `VariorumInfo`, `UTExportedType`), plus the shelf model's, the Bookcase drag's and the book payload's suites, minus `pins`, `PoolSelectionTests` and the three env-gated ones: **103 types, 631 `@Test` declarations**, derived mechanically; every name a top-level type.

**3. The legs, in order** (normal host; no leg takes the screen's front; no knobs):

| Leg | Products · selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1** — the pins RED ON OLD | `XO` · `pins` · 36 | "✘ Test run with 36 tests in 4 suites failed after … with 27 issues" (≥ 20). **Exactly these 5 tests fail:** `DragPayloadTests.everyDragHandsADeclaredToken` (4) · `.everyTargetThatTakesTextIsNamed` (1) · `.aBooksRowTakesANotesTokenThroughItsOneHandler` (2) · `.aNotesRowDroppedInANotesTextLeavesItsWordsAlone`, both rows (8) · `.aNotesRowDroppedOnAnImportDoorMintsNothing`, both rows (12). GREEN: the suite's two guards, `DragTypeDeclarationTests` 3 of 3, `PoolDragTests` 6 of 6, `MembershipChoiceTests` 20 of 20. **A pin green here is HOLLOW: recorded, never "fixed"** | ≈ 1.5 |
| **F1** — the pins GREEN ON FIXED | `X` · `pins` · 36 | "✔ Test run with 36 tests in 4 suites passed" | ≈ 1 |
| **F2** — every suite that mounts or reads a changed face, FIXED | `X` · `reg` · 620 | "✔ Test run with 631 tests in 103 suites passed", no failure; `skipped:` lines read. Watched in it: `BookcaseRowFreezeTests`, `BookcaseDragFaceTests` and `BookcaseStarredShelfDropTests` (the row's drop modifier changed under the book's own drag), `LibraryInfiniteScrollTests` and `LibraryListFaceTests` (the row's drag payload) | ≈ 7 |

**≈ 10 minutes of legs, ≈ 13 with the checks.** After each leg: zero instances by path, new `Variorum-*.ips` (and under `Retired/`), `pgrep -fl "Problem Reporter"`. QUIET not required; F2 mounts real windows, so a load under 30 is better.

## THE WALK CHECKLIST (THE LOOK's rules; the app is `App/Variorum/DerivedData/vx1361-b1/Build/Products/Debug/Variorum.app`; captures under `App/Variorum/DerivedData/vx1361-b1-screens/`, named for the row)

**Dressing.** Two windows side by side, as leg E stood them (window 1 at 0,33 and window 2 at 864,33, each 864 × 1084). In the Pool: two throwaway notes, "B1 loose one" and "B1 loose two" (the quick-entry box, ⌘⏎ each; both also list in the Library). A throwaway note "B1 sink" of two blocks for the Write rows. Books: a plain one ("garden log" served last time), a finished one and an owned one (made through New Book and Book Settings if the store has none, said in the report). A TextEdit document holding one line, "words from TextEdit". One recording per surface, a region still with the pointer while HELD over each target, one 0.3 s after the release, one settled. For every held still the report says whether the pointer wears the copy badge.

**What this batch draws:** nothing new. No light, line, sheet or word changed, so one voice (the store's own) is enough; the Terminal repeat belongs to batch 3, when the row lights.

**Surface A — a Library note row (List), dragged from window 2**

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| A1 | eligible | "B1 loose one" over the Bookcase's row "garden log" in window 1 → dropped; then garden log opened | the note stands in garden log; nothing is said and nothing lights (unchanged; batch 3's). Badge: say what it shows. Put back with Remove from This Book. *This is the brief's rows (d) and (e): leg E6's target was this row* |
| A2a | refused | over the sidebar's empty area (under the lists) → dropped; then the Library's top rows | no badge; no "Imported 1 note." in the sidebar's foot; no new note |
| A2b | refused | over "B1 sink" in Write, mid-sentence, in window 1 → dropped | no badge and no caret in the text; the words unchanged, the word count unchanged |
| A2c | refused | over the Snippets area's dashed zone → dropped; then over the listing above it → dropped | no badge; no snippet added; no "Added to the pool." |
| A2d | refused by the book | over the FINISHED book's row → dropped | the refusal in words, as before; not joined |
| A2e | asked by the book | a note that lives in another book, over the OWNED book's row → dropped | the choice sheet opens, as before; Cancel; nothing moved |
| A3 | self | over its own row, then over another Library row → released | nothing lit; the image slides back |
| A4 | cancel | held over "garden log", then Esc; and again, released over the page's gutter | nothing joined; the image slides back; a click and a keystroke still work after it |
| A5 | undo | does not exist: adding a note to a book registers no ⌥⌘Z entry (`addPostToReading`). The road back is Remove from This Book, used by A1 | — |
| A6 | text from another app | the TextEdit line, selected and dragged: onto "garden log" → dropped; onto the sidebar's empty area → dropped; into "B1 sink" in Write → dropped; onto the dashed zone → dropped | on the book's row: nothing at all (before: a refusal about a missing note). On the other three the doors STAND: one note "words from TextEdit"; the words in the text; one snippet. Put each back |
| A7 | unrelated | the row over a shelf's chip and over a card on a book's page ("Shared name" ▸ Outline) → released; then into the TextEdit document → dropped | nothing lit, nothing moved; nothing typed in TextEdit (before: the raw id) |

**Surface B — a Pool row, dragged from window 2 ▸ Pool**

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| B1 | eligible | "B1 loose two" over "garden log" → dropped | as A1; the note leaves the Pool's listing. Put back |
| B2a–c | refused | as A2a, A2b, A2c | as there |
| B3 | self | over its own row, then the next → released | nothing; slides back |
| B4 | cancel | Esc mid-drag; a release over the Pool's gutter | nothing; the Pool as it was |
| B5 | undo | does not exist, as A5 | — |
| B6 | text from another app | does not exist: the Pool's page takes no drop of its own (its sidebar's is A6's) | — |
| B7 | unrelated | into the TextEdit document → dropped | nothing typed |

**Surface C — the Bookcase's book row, as a target** (its eligible, refused, cancelled and undone cases are A1, A2d, A2e, A4 and A5)

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| C3 | self | a BOOK's row over itself and over the row after it (a–z order) → released | as before: nothing lit, nothing moved; the title chip rides at the grab point |
| C1b | eligible again | A1's drop made a second time, the note already in the book | nothing happens and nothing is said, as before |
| C6b | a file from Finder (**P-1361-B1-1**) | `b1-import.md` held over a book's row, then over the gap beside the rows → dropped on the row | the board's outline lights over the row as it does beside it; one note lands in the Pool with the import's receipt; the book does not take it; no raw refusal. ⌥⌘Z takes it back. If the row swallows the file instead (nothing lights, nothing lands), say so: the prediction is wrong |
| C7 | unrelated | a book page's card (window 2) over a book's row → dropped | nothing (before: read as an id) |

**Minutes:** setup 5 · A 14 · B 6 · C 5 ≈ **30**. If the window is shorter, the order of worth is A2a, A2b, A2c, A1, B1, B2, C6b, A6, A4, A2d, A2e, then the rest; the report names what was not driven. The sidebar rows (A2a, B2a) are proven drivable: leg E landed imports there by the same road, so a "nothing" there is a reading, not a miss. Hold the pointer over the same point the TextEdit line of A6 lands on, so the two share one place.
