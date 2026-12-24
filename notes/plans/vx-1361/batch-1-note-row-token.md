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
| 5 | Both trees built; the WINDOW PLAN exact; READY | IN PROGRESS — the fixed tree building into `DerivedData/vx1361-b1` |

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
