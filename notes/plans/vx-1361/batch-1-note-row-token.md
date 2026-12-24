# VX-1361 BATCH 1 — a note row's drag carries a declared type (VX-1336)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 1 BRIEF". Nothing here is canon; what canon or another batch should take from it is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no hosted run, no stage claim, no app launch by this session. Every RED and GREEN is PREDICTED, PENDING the window; nothing is walked. The Lenses and Compare grips still carry plain text (VX-1354, not a member).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: CLAUDE.md and its canon; the run's plan file; the brief's records (`batch-4-fixes.md`, `batch-4-drag-sweep.md`, `batch-4-look-b.md`); the resiliency protocol; SurfaceContracts (The app, The Library, The Bookcase and books, The note); TEXTKIT2_NOTES' drag findings; every drag source and drop target in the code | DONE |
| 1 | This record and THE INVENTORY | DONE (this commit) |
| 2 | The seam, kept on the old tree: the token, its plist declaration, its `DragTypeDeclarationTests` line, the book row's handler as a function nothing calls yet | NOT STARTED |
| 3 | The fix: the Library's and the Pool's rows hand the token; the Bookcase's book row takes it and no text | NOT STARTED |
| 4 | The pins | NOT STARTED |
| 5 | Both trees built; the WINDOW PLAN exact; READY | NOT STARTED |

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

| # | Target | Takes | What it does with it | Reads a string as an id or a token? |
|---|---|---|---|---|
| T1 | The Bookcase's book row, `Features/Shelf/ShelfView.swift:729` | `.onDrop(of: [.plainText])` | hands ANY string to `ShelfViewModel.addPost` as a note id | **YES — fixed here** |
| T2 | Lenses' slots and end zone, `LensesBoardView.swift:567`, `:614`, `:682` | `String` | parses `lens-move:` | YES — VX-1354 |
| T3 | Compare's end zone and slots, `CompareBoardView.swift:1968`, `:2265` | `String` | parses `compare-move:` | YES — VX-1354 |
| T4 | The sidebar's import, `SidebarView.swift:500` | `.fileURL`, `.plainText` | mints a note of the text | no — a foreign-text door, kept |
| T5 | The Snippets listing and its dashed zone, `BlocksAreaView.swift:403`, `:622` | `.fileURL`, `.plainText` | mints snippets of the text | no — a foreign-text door, kept |
| T6 | An editor, `Features/Editor/EditorTextView.swift:619`–`661`, `:924`, `:970` | `NSTextView`'s own types and `poolblock` | inserts text through the paste flag; a snippet as a copy with lineage | no — a foreign-text door, kept |
| T7 | The Bookcase's board, `ShelfView.swift:203` (`BookcaseImportDrop`) | `.fileURL` | imports | no |
| T8 | The declared-token targets: `BookcaseStrip.swift:93`, `BookPanelView.swift:607`, `BookLanes.swift:516`, `OpenListDrag.swift:261`, `:328`, `:346`, `MCPTrailSection.swift:280`, `ReorderLineList.swift:236`, `WingsPane.swift:165`, `:347`, `:361` | one token each | their own act | no |

**Leg E6's target, corrected.** The brief asks for "whichever sidebar row took leg E6's drop". No sidebar row takes a note. The driver's row E6 (`notes/plans/vx-1232/batch-4-look-b.md`) and its kept still show the Library row held over **the Bookcase's book row "garden log"** in the left window's page (T1), not a row of the sidebar; the later reading in the VX-1232 plan called it "a sidebar book row". The sidebar's one drop beside its Open list's reorder is T4. So T1 is the one target that must keep working for a note's row.
