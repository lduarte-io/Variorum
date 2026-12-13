# VX-1232 BATCH 4 — the drag sweep (VX-1276)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 4 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done (said first):** PHASE A only — the inventory and the walk plan, by READING (A-1232-12's extension: batch 3's continuation is building in this worktree and owns every code line). No build, no run, no app launch, no stage claim, no code line. Every "lights", "lands", "badge" and "image" cell below is a READING of the code, to be settled by the walk's captures; the SUSPECTS column is not a verdict. The verdicts, the fixes, the pins and the builds are PHASE B, when the orchestrator resumes this session.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's KICKOFF, ROSTER row for VX-1276, BINDING PRINCIPLES, ARCHITECT'S RULINGS incl. A-1232-8 and A-1232-12 with its extension, THE FENCE, ENVIRONMENT TRAPS, THE LOOK, "BATCH 2 — THE LOOK, READ", the BATCH 4 BRIEF; batch 2's and batch 3's records and batch 2's look report; `notes/SessionResiliencyProtocol.md`; `notes/SurfaceContracts.md` whole; the dec-5 sitting's R-1233-18 and THE LOOK step 11; `Tools/WalkKit/README.md`'s named sections) | DONE |
| 1 | This record, LIVE STATUS first | DONE (`387547896`) |
| 2 | THE INVENTORY — every drag source and drop target in the Mac target and the `Shared/` code it compiles, by the grep shown here; 38 drags, 54 drag × target rows | DONE (this commit) — the code read is `cf0c29a35` (the last commit touching `App/` when read) |
| 3 | THE WALK PLAN — the rows in ten legs by surface, each leg's dressing, gestures, capture names, minutes | DONE (this commit) |
| 4 | THE VERDICTS (the orchestrator's, from the captures) | PHASE B — the VERDICT column below is empty |
| 5 | THE FIXES on this run's surfaces; the notes for the other efforts | PHASE B |
| 6 | Headless builds, the WINDOW PLAN for the fixes' pins, READY | PHASE B |

**Where the next session starts:** the orchestrator opens a window and resumes this session (or a driver) with the walk plan below; after the captures are read, PHASE B takes the verdicts row by row. Nothing here waits on a build.

## THE GREP (the completeness check)

Every drag and drop API, every drag wrapper the app defines, comment lines excluded — run from `~/dev/variorum-vx-1232/App/Variorum` on the code of `cf0c29a35`:

```zsh
rg -n --no-heading \
  -e '\.(draggable|onDrag|dropDestination|onDrop|onMove|onInsert|itemProvider|springLoadingBehavior)\b' \
  -e '\b(registerForDraggedTypes|beginDraggingSession|draggingEntered|draggingUpdated|performDragOperation|prepareForDragOperation|concludeDragOperation|draggingSession|NSDraggingSource|NSDraggingDestination|DropDelegate|DragGesture|mouseDragged|NSFilePromiseProvider)\b' \
  -e '\b(ChipDragSource|LaneDragSource|LaneDropTarget|BookDragSource|OpenListRowDrop|ReorderLineList|SeamGrip|BookcaseImportDrop)\(' \
  Variorum Shared --glob '*.swift' | grep -v '///' | grep -v '^\S*:[0-9]*:\s*//'
# 76 lines; NONE under Shared/ (the cross-platform code has no drag or drop at all)

# the wrappers' call sites (each is a drop target the first grep sees only by its wrapper's definition):
rg -n --no-heading -e '\.(bookcaseDropSite|bookDropRow|panelDropSite)\(' \
  -e 'modifier\((laneDropTarget|chapterHeadingDrop|laneTarget|rowDropTarget)\(' Variorum --glob '*.swift'
# 22 lines
```

Also swept by hand, and found to hold NO drag: every `override func mouseDown` in the target (`PageLeafView` — a link click; `PaneSurface`, `EditorTextView` — the checkbox and ⌘-click link roads; `CommentCard`, `BlockDecor` — both listed below), `onContinuousHover`, `NSPanGestureRecognizer` (none), `.onMove`/`.onInsert` (none), `NSSplitView` (none — every seam is `SeamGrip`), the feature folders References, Tray, Timeline, Folder, Stars, Versions, History, Tags, Settings, Readings, QuickNote, ReadMode, ReadTier (only `SideColumn`'s seam and batch 3's `ReorderLineList`). The PDF reference pane drags text OUT by PDFKit's own selection (no code of ours; `ReferencePanel.swift`'s note, QUESTIONS #20).

**The wave's other branches, checked for drags they add** (`git diff origin/main...origin/<branch>` over the app's Swift, at the SHAs named): `vx-1086-wings` (`9b893f876`) ADDS one — Settings ▸ Wings' wing cards reorder by drag (`Features/Settings/WingsPane.swift`, `WingsPaneDrag.swift`, a declared `WingCardDragToken`); it is not in this tree and is not walkable here (FOR THE ORCHESTRATOR 2). `vx-1170-takes-compare-follow-ups` (`4e6090ac3`) and `vx-1186-tag-fold` (`272ea7182`) add none.

**What the walk can and cannot see.** A `walk-cap` still is a WINDOW capture (`screencapture -l`): it shows neither the pointer nor the drag image, which is a window of its own. Every HELD still in this plan is therefore a REGION capture with the cursor (`screencapture -x -C -R<rect>`), as batch 2's driver made them; the image at the drop is read from the leg's recording.

## THE TWO API FACTS THE BADGE AND IMAGE COLUMNS REST ON (readings; the walk settles them)

- **The badge.** A SwiftUI `.dropDestination(for:action:isTargeted:)` and an `.onDrop(of:isTargeted:perform:)` take every payload of their type and cannot refuse while the pointer hovers — their only "no" is the action's `false` at the release. So the pointer wears the system's copy badge (the green "+") over every such target, lit or not — seen live once, batch 2's W6 (a List row of the note's own lane: nothing lit, "+" on the pointer). Only two targets in the app can answer per hover: `BookcaseImportDrop` (a `DropDelegate`: `DropProposal(.copy)` for a file, `.forbidden` otherwise — `Features/Import/DocumentImporter.swift:291-293`) and the editor (`NSTextView`'s `draggingUpdated`, `.copy` for a snippet — `Features/Editor/EditorTextView.swift:619-627`). A payload of ANOTHER type finds no target at all (the plain arrow) — that is why the declared tokens (the Bookcase's, the Book Panel's, the Open list's, the AI section's, `ReorderLineList`'s) never meet the String targets.
- **The image at the drop.** An action answering `true` ends the drag where it is (the image stays over the target about 0.3 s — A-1232-15, every SwiftUI drop in the app); `false` slides the image back to the source. A gesture-built drag (`DragGesture`, AppKit `mouseDragged`) has no drag session and no image: whatever it moves follows the pointer and stops at the release.
- **A String payload is plain text to the whole system.** `.draggable(String)` exports `public.plain-text`; so every String drag in the app (the book page's `book-post:`/`book-chapter:`, Lenses' `lens-move:`, Compare's `compare-move:`, the Library's and the Pool's bare note ids) is ALSO taken by every plain-text receiver: the sidebar's import drop, the Snippets area's drops, a Bookcase book row, any editor, any text field. And every String target in the app lights for every one of them (the "foreign drag" lead).

## THE INVENTORY — the drags (one row per thing dragged)

Owner by THE FENCE: **RUN** = this run (the lanes' and gatherings' faces, book pages in every mode, the Book Panel, Gathering Settings, New Gathering); **T&C** = Takes & Compare, VX-1170 (`Features/Takes`, the editor seam, "the editor's own drags"); **WINGS** = VX-1086 (the Library, the sidebar, Settings ▸ Wings); **NONE** = no open effort this wave (the Bookcase, the Pool, Snippets, the Blocks workbench, the Canvas, the shell). A `?` marks a call the brief leaves open (FOR THE ORCHESTRATOR 1).

| # | What is dragged | Source (file:line, at `cf0c29a35`) | Payload | The drag image | Its twin | Owner | Walk |
|---|---|---|---|---|---|---|---|
| S1 | A note on a book's Outline page — a collapsed card, or an open note by its header | `Features/BookView/BookView.swift:5252` (`bookDropRow`, applied at 4892 and 4984) | String `book-post:<id>` (`BookStructureModel.swift:250`; on a laned gathering it also records the lit lanes, `LaneMoveDoor.beginDrag`) | the system's snapshot of the source: the whole card at the prose column's width, or the open note's header | note-title menu: Move to Chapter ▸ · Move to Lane ▸ · Pin to Top; the Book Panel's Move Up/Down | RUN | A1–A3, A5, A6, C1–C3, E1, E2, E4, J1 |
| S2 | A chapter heading on the page (a book with chapters) | `BookView.swift:3266` | String `book-chapter:<id>` (`BookStructureModel.swift:262`) | snapshot of the heading row, its 28-pt air above included | chapter menu: Move Chapter Up / Down | RUN | A3–A5 |
| S3 | A note row in the book's navigator | `BookView.swift:1287` | String `book-post:<id>` | snapshot of the row | as S1 | RUN | B1, B2, B5, C4 |
| S4 | A chapter row in the navigator | `BookView.swift:1125` | String `book-chapter:<id>` | snapshot of the row | as S2 | RUN | B3–B5, J3 |
| S5 | A List row in a LANED gathering (a book's List rows do not drag — batch 2) | `BookListView.swift:448` → `BookLanes.swift:725` (`LaneDragSource`) | String `book-post:<id>` | snapshot of the row, the List's full width | Move to Lane ▸ | RUN | batch 2's W4–W6 (cited, not re-driven) |
| S6 | A note row in the Book Panel | `BookPanelView.swift:372` | `BookPanelDragToken(.note)` — declared, panel-only | snapshot of the row | the row menu: Move Up / Move Down · Move to Chapter | RUN | D1–D3, J2 |
| S7 | A chapter row in the Book Panel | `BookPanelView.swift:336` (its ⠿ grip is drawn only in manual order with two or more chapters, VX-21; the row drags either way) | `BookPanelDragToken(.chapter)` | snapshot of the row | chapter menu: Move Chapter Up / Down | RUN | D4–D6 |
| S8 | A lane row in Gathering Settings ▸ Lanes | `BookSettingsSheet.swift:843` → `Core/Views/ReorderLineList.swift:199` (batch 3, VX-1274) | `ReorderRowToken` — declared, list-scoped | the lane's name as a compact chip at the grab point (`DragTitleChip`) | Move Up / Move Down on the row's right-click | RUN | batch 3's walk S1, S2, S1t (not re-driven here) |
| S9 | A lane row in New Gathering | `Features/Readings/MintGatheringSheet.swift:68` → `ReorderLineList` (batch 3, VX-1275) | as S8 | as S8 | as S8 | RUN | batch 3's walk N2, N1t |
| S10a | The navigator column's seam (a width) | `BookView.swift:347` → `Core/Views/SideColumn.swift:249` → `SeamGrip.swift:85` | — (a `DragGesture`) | none: the seam itself follows the pointer, the column-resize pointer on it | — (a width; none owed) | RUN | B6 |
| S10b | The Index's chapter panel seam | `BookIndexView.swift:713` → `SideColumn` → `SeamGrip` | — | as S10a | — | RUN | B7 |
| S11 | A block's ⠿ in Lenses (locked and unlocked columns) | `Features/Takes/LensesBoardView.swift:637` | String `lens-move:<block>` | snapshot of the ⠿ glyph alone | the Blocks workbench (⌘6): ↑ ↓, to top or bottom, "make it #k" (`BlockTOCView.swift:389-410`) — no door on the board itself | T&C | F4, E3 |
| S12 | A block's ⠿ in Compare | `CompareBoardView.swift:2147` | String `compare-move:<post>:<block>` | snapshot of the ⠿ glyph | as S11 | T&C | F5 |
| S13 | The Takes board's slot height handle (slot split and carousel) | `TakesBoardView.swift:1475` (`DragGesture`) | — | none; the cards shorten with the pointer; `resizeUpDown` pointer | double-click restores full length | T&C | F6 |
| S14 | Write's block ⠿ in the left margin (on hover with Settings ▸ Editor's "Show the block drag handle on hover (Write)", or with seams shown) | `Features/Editor/BlockDecor.swift:1043` (`DragHandleView`, AppKit `mouseDragged` at 1359; bar at 1188–1215) | — (AppKit tracking) | NONE: nothing follows the pointer; a 2.5-pt bar stands at the nearest block boundary | as S11 | T&C? | F1 |
| S15 | The ✂ on a take card in the ceremony sheets (Divide / Merge choosing takes) | `Features/Editor/ProseTakeCard.swift:272` (`DragGesture`) | — | none; the ✂ moves to the nearest legal boundary | arrow keys, a click | T&C? | F8 |
| S16 | The scroller lane of an overflowing comment card | `Features/Editor/CommentCard.swift:627` (AppKit `mouseDragged`) | — | none; the card's contents scroll | the scroll wheel | T&C? | not walked (a scroll, not a move) |
| S17 | Selected words in an editor (Write, a book's open note) | `NSTextView`'s own text drag (no code of ours; `EditorTextView.swift:654-661` routes the drop through the paste flag) | the text | AppKit's text drag image | cut and paste | T&C | F2 |
| S18 | The note's side panel seam (the tray, snippets, references) | `Features/Takes/PostDetailView.swift:265` → `SideColumn` → `SeamGrip` | — | as S10a | — | T&C | F7 |
| S19 | An Open list row in the sidebar | `Features/Library/SidebarView.swift:1350` (`ChipDragSource`) + `OpenListDrag.swift:251-350` | `OpenNoteDragToken` — declared, list-scoped | the note's title as a chip at the grab point (VX-70's ruling) | none needed (session order); the row menu | WINGS | G1 |
| S20 | A row of the sidebar's AI section | `Features/MCP/MCPTrailSection.swift:239` | `MCPTrailDragToken` — declared | snapshot of the row (no chip — SurfaceContracts, by contract) | Dismiss · Clear All | WINGS? | G3 — NOT DRIVABLE without an MCP client acting in the Debug app's session |
| S21 | A Library note row (List mode and the search listing) | `Features/Library/LibraryCatalogView.swift:1484` (`postRow`, used at 516 and 1037) | String: the bare note id | snapshot of the whole row | its row menu (no move to place: the drag has no designed in-window landing — W4) | WINGS | E5, E6, G4 |
| S22 | The sidebar's width seam | `Workspace/ShellSplit.swift:152` → `SeamGrip` | — | as S10a | — | WINGS? | G2 |
| S23 | A book row on the Bookcase | `Features/Shelf/ShelfView.swift:726` (`BookDragSource` → `ChipDragSource`) | `BookcaseDragToken(.book)` — declared | the book's title as a chip at the grab point | the row menu: Move to Shelf ▸ · Star | NONE | H1–H4 |
| S24a | A shelf's name chip in the strip | `Features/Shelf/BookcaseStrip.swift:279` | `BookcaseDragToken(.shelf)` | snapshot of the chip itself | the shelf menu: Move to Start / End | NONE | H5 |
| S24b | A shelf row in the strip's ⋯ panel | `BookcaseStrip.swift:593` | as S24a | snapshot of the row | as S24a | NONE | H6 |
| S25 | A Pool row | `Features/Pool/PoolPostsView.swift:545` | String: the bare note id | snapshot of the whole row (title, tags, "add to book" button) | "add to book" | NONE | E7, I1 |
| S26 | A snippet card in the Snippets area | `Features/Pool/BlocksAreaView.swift:552` (`.onDrag`) | `NSItemProvider` of `io.lduarte.variorum.poolblock` only (`PoolSection.swift:165`) — never text | snapshot of the card | none (the drag IS the copy door; ⌥ carries the fan) | NONE (source) → T&C (its one target, the editor) | F3, I2 |
| S27 | A snippet row in the note's scraps panel | `Features/Pool/ScrapsPanel.swift:155` (`.onDrag`) | as S26 | snapshot of the row | as S26 | NONE → T&C | F3 |
| S28 | A Canvas bank card onto the board (Debug only) | `Features/Canvas/CanvasView.swift:486` (`DragGesture`) | — | a 150 × 52 chip follows the pointer; the bank card dims to 35 % | Reset position (menu) | NONE | I4 |
| S29 | A placed Canvas card (move; dropped on the open bank it unplaces) | `CanvasView.swift:814` | — | the card itself moves | Reset position | NONE | I5 |
| S30 | A Canvas card's resize grip ◢ | `CanvasView.swift:984` | — | the card resizes | — | NONE | I6 |
| S31a | The pane divider (two panes, Open Beside) | `RootView.swift:1068` → `SeamGrip` | — | as S10a | — | NONE | I7 |
| S31b | The note's Read mode contents column seam | `Features/ReadMode/ReadModeView.swift:165` → `SideColumn` | — | as S10a | — | NONE | I7 |
| S31c | The Canvas tray seam | `CanvasView.swift:1100` → `SideColumn` | — | as S10a | — | NONE | I7 |
| S31d | The Blocks workbench's panel seam | `Features/TOC/BlocksWorkbenchView.swift:765` → `SeamGrip` | — | as S10a | — | NONE | I7 |
| S32 | Text selected in a PDF reference, dragged out | PDFKit's own selection drag (`Features/References/ReferencePanel.swift`, the PDF pane; QUESTIONS #20) | plain text | PDFKit's | copy and paste | NONE (source) → T&C (the editor) | not walked unless the dev store holds a PDF reference (say so) |
| S33 | A file from Finder (a `.md` / plain-text file, a folder) | outside the app | file URL | Finder's | File ▸ Import… | — (the receivers' owners) | H7, I3 |

**Counts: 38 drags — RUN 11 (S1–S10b) · T&C 8 (S11–S18; three of them `?`) · WINGS 4 (S19–S22; two `?`) · NONE 15 (S23–S33, S24 and S31 counted per host).**

## THE INVENTORY — every drag × target (what lights, where it lands, what the image and the pointer do)

"Nothing" in the last-but-one column means the drop writes nothing or refuses. The badge is the pointer's over a target where a drop would do nothing (see THE TWO API FACTS). SUSPECT is a reading, numbered for the list below; the VERDICT is the orchestrator's (PHASE B).

### RUN — book pages in every mode, the Book Panel, the gathering sheets

| Row | Drag → target (file:line) | Lit while hovering | Where the drop lands | Image at the drop | Badge where nothing would happen | Suspect | Walk capture | VERDICT |
|---|---|---|---|---|---|---|---|---|
| R1 | S1 → another card / open note's header, in a BOOK (`BookView.swift:5253`) | a 2-pt line at the target's TOP (overlay; `dropLights` is always true off a laned gathering) | manual order: right above the target, into the target's chapter (`postDropPlan .post` → `before:` the target; across the pin boundary, the near edge of its own run, VX-803); a stamp order: into the target's chapter only, and a re-place inside its own chapter REFUSES with the road (`needsManualOrder`) | accepted ⇒ stays ≈ 0.3 s; refused ⇒ also accepted (the action answers true; the refusal is a toast) | "+" over its OWN card and over the card right after it, where the drop is `.nothing` — and the line lights there too | 2 | A1, A2, A6 | |
| R2 | S1 → a chapter heading on the page (`BookView.swift:3283`, `chapterHeadingDrop`) | line just under the chapter's name (batch 2, R-1233-13) | joins that chapter at the top of its own pin run | ≈ 0.3 s | lit on a note already first in that chapter (a write that changes nothing) | 4 | batch 2's W1 (cited); A2 | |
| R3 | S1 → the page's body end zone, a chaptered BOOK (`BookView.swift:3535`) | a SIBLING 2-pt bar above the 44-pt zone (pushes the zone down 2 pt), for ANY String drag | the note becomes unfiled (`postDropPlan .unfiled`: no position written) — it keeps its stored place among the unfiled notes, not at the bar | ≈ 0.3 s | lit for a note already unfiled (nothing) | 5 | A5 | |
| R4 | S1 → a navigator note row (`BookView.swift:1288`) | line at the row's top (as R1) | as R1 | as R1 | as R1 | 2 | B1, B2 | |
| R5 | S1 → a navigator chapter row (`BookView.swift:1129`) | line under the chapter's name (batch 2's W3a) | as R2 | as R2 | as R2 | 4 | batch 2's W3a (cited) | |
| R6 | S1 → the navigator's end zone (`BookView.swift:1158-1169`) | a sibling bar above the 28-pt zone, for any String drag | as R3 | as R3 | as R3 | 5 | B5 | |
| R7 | S1 (laned gathering) → a card of ANOTHER lane (`BookView.swift:5253`) | line at that card's TOP, where the move can work (`dropLights` → the planner) | the lane move (`moveNoteToLane`): the note files where the GATHERING'S ORDER puts it in that lane — not above the card | ≈ 0.3 s | — (lights only where the move can work) | **1** | C1 | |
| R8 | S1 (laned) → a card of its OWN lane | line at the card's top (lights: the teaching moment, L-3) | no move; the teaching offer "Turn into a book to arrange by hand?" | ≈ 0.3 s | — (an offer is an act) | — | C2 | |
| R9 | S1 (laned) → a lane heading / "unfiled" / an empty lane's room, page and navigator (`BookView.swift:3323-3440`, 1379, 1390) | line under the lane's name (R-1151-12), only where the move can work | the lane move | ≈ 0.3 s | "+" over the note's OWN lane's heading (nothing lit, the drop a quiet nothing) | 8 | batch 2's W-S, VX-1151's look step 1 (cited); C3 | |
| R10 | S1 (a gathering with NO lanes) → any card or heading | the target's line | the teaching offer | ≈ 0.3 s | — | — | not walked (the dev store's gatherings are laned; say so) | |
| R11 | S2 → another chapter heading, page (`BookView.swift:3283`) | line at the TOP of the target's reach (before it, R19) — for ANY String drag (`lit` = targeted only) | before that chapter | ≈ 0.3 s | lit over its OWN heading and over the heading right after it (the move changes nothing); lit for a foreign String (the drop then answers false) | 4 | A4 | |
| R12 | S2 → a card / note row, page or navigator (`BookView.swift:5253`, 1288) | line at the CARD's top | the NEAREST chapter boundary (`chapterDropTarget .post`: a card in the top half of its chapter ⇒ before that chapter, the bottom half ⇒ before the next) — not where the line is | ≈ 0.3 s | lit wherever the boundary is its own | **3** | A3, B3 | |
| R13 | S2 → the body end zone / the navigator end zone | sibling bar (as R3) | last | ≈ 0.3 s | lit when it is already last | 5 | A5, B5 | |
| R14 | S3 → every target S1 has, from the navigator (rows, headings, end zone, and the page beside it) | as R1–R9 | as R1–R9 | as R1–R9 | as R1–R9 | 2, 3, 5 | B1, B2, B5, C4 | |
| R15 | S4 → navigator chapter rows (line at the row's top — batch 2 made it an overlay, W3b), note rows (as R12), the end zone (as R13), the page's targets | as R11–R13 | as R11–R13 | as R11–R13 | as R11–R13 | 3, 4, 5 | B3, B4, B5 | |
| R16 | S5 → another lane's List rows and headings, an empty lane's room (`BookListView.swift:300-452`) | the heading's line under its name + a quiet outline on that lane's rows (P-1232-B2-2) | the lane move; the note stands where the gathering's order puts it | ≈ 0.3 s | "+" over its own lane's rows (batch 2's W6 — seen) | 8 | batch 2's W4–W6 (cited); the Terminal-voice re-take is owed by batch 2, carried by batch 3's look | |
| R17 | S6 → another panel note row (`BookPanelView.swift:583`, `PanelDropSite`) | line at the row's top, for every panel token (no false-offer rule) | above it (the book view's own planner, `BookPanelModel.dropPlan`); a stamp order refuses a re-place with the road | accepted (true) even for `.nothing` | lit over its own row and the row after it (`.nothing`) | 6 | D1, D3 | |
| R18 | S6 → a panel CHAPTER row | line at the chapter row's TOP — under the previous chapter's last note | the note joins that chapter at its top | ≈ 0.3 s | lit on a note already first there | **6** (VX-1228's class, R-1233-13) | D2 | |
| R19 | S6 → the panel's "unfiled" row | line at its top | unfiled, its stored place | ≈ 0.3 s | lit for a note already unfiled | 6 | D6 | |
| R20 | S7 → another panel chapter row | line at its top (before it — right) | before it; the panel's no-op rules (onto itself or the boundary it sits at ⇒ `nil` ⇒ nothing) | accepted (true) even for nothing | lit over its own row and the row after it | 6 | D4 | |
| R21 | S7 → a panel note row | line at the note row's top | the nearest chapter boundary (as R12) | ≈ 0.3 s | as R20 | **3**, 6 | D5 | |
| R22 | S8 → Gathering Settings' gaps and end zone (`ReorderLineList.swift:236`) | a 2-pt line centred in the gap, never on the row's own two gaps (`ReorderGaps.changes`) | the gap the line marks | true ⇒ ≈ 0.3 s; a no-op gap answers false ⇒ slides back | "+" over the dragged row's own two gaps (nothing lit) | 8 | batch 3's S1 | |
| R23 | S9 → New Gathering's gaps and end zone | as R22 | as R22 (the mint makes the lanes in the listed order) | as R22 | as R22 | 8 | batch 3's N2 | |
| R24 | S10a / S10b → the column's width | the seam's line follows the pointer; column-resize pointer | the width, remembered | — | — | — | B6, B7 | |
| R25 | ANY foreign String drag (S11, S12, S21, S25, a Finder text clipping) → every String target on the book page and navigator (cards, chapter headings, end zones, rows) | lit — every one of them but the lane targets (which read the planner) and the cards of a laned gathering | the action decodes nothing (`BookDrag.decode` ⇒ nil) and answers false | slides back | "+" and a lit line where nothing happens | **9** | E3 | |
| R26 | S1/S2/S3/S4 (a `book-…:` String) → the plain-text receivers outside the book: the sidebar's import drop, a Write editor, a Snippets area, a Bookcase book row | see W-rows and N-rows below | — | — | — | **9** | E1, E2 | |

### T&C — the Takes, Compare and Lenses boards and the editor (written down for VX-1170, never edited here)

| Row | Drag → target (file:line) | Lit while hovering | Where the drop lands | Image at the drop | Badge where nothing would happen | Suspect | Walk capture | VERDICT |
|---|---|---|---|---|---|---|---|---|
| T1 | S11 → a slot, locked or unlocked columns (`LensesBoardView.swift:565`, 611; bar at 542, 594) | a SIBLING 2-pt bar inserted above the slot (the slots under it move down under the pointer), for ANY String | before that slot (the post's one order) | true for its own payload ⇒ ≈ 0.3 s | lit over its own slot and the slot after it; lit for a foreign String (answers false) | **10** | F4 | |
| T2 | S11 → the end zone (`LensesBoardView.swift:666`) | sibling bar above the 12-pt zone | last | ≈ 0.3 s | lit when already last | 10 | F4 | |
| T3 | S12 → a slot of its OWN column (`CompareBoardView.swift:2214`; bar at 2133) | sibling bar above the slot | before it | ≈ 0.3 s | as T1 | 10 | F5 | |
| T4 | S12 → a slot or end zone of ANOTHER column (`CompareBoardView.swift:2214`, 1924) | the bar lights | REFUSES in words: "Order drags stay within one note here — each column reorders its own note." | false ⇒ slides back | lit and "+" where it refuses — a false offer | **10** | F5 | |
| T5 | S13 → (a height) | the cards shorten with the pointer | the height, remembered on this Mac | — | — | — | F6 | |
| T6 | S14 → a block boundary in Write (`BlockDecor.dropBoundary`, 479) | a 2.5-pt bar at the nearest boundary (`ring` ink) | that boundary (`onMoveBlock`) | no image ever: nothing follows the pointer | the bar lights on the dragged block's own two boundaries (nothing) | **11** | F1 | |
| T7 | S15 → a boundary in the take's prose | the ✂ jumps to the nearest legal boundary | the cut | — | — | — | F8 | |
| T8 | S26 / S27 (a snippet) → Write's page or a book's open note (`EditorTextView.swift:619-661`) | `draggingEntered/Updated` answer `.copy` WITHOUT calling `super`, so `NSTextView` draws no drop caret — nothing shows where the copy lands (reading) | `poolDragCopy` at the character under the drop point (⌥: the whole fan) | accepted ⇒ the image goes | — (`.copy` only where it acts) | **12** | F3 | |
| T9 | S17 / S32 / any plain text (and every app String payload — R26) → an editor | NSTextView's drop caret (super) | inserted as text through the paste flag (bulk entry) — a `book-post:<id>` string would be inserted as words | — | — | **9** | F2, E2 | |
| T10 | S18 → the side panel's width | the seam follows | the width | — | — | — | F7 | |

### WINGS — the Library, the sidebar (written down for VX-1086, never edited here)

| Row | Drag → target (file:line) | Lit while hovering | Where the drop lands | Image at the drop | Badge where nothing would happen | Suspect | Walk capture | VERDICT |
|---|---|---|---|---|---|---|---|---|
| W1 | S19 → an Open row's upper or lower half, the end zone (`OpenListDrag.swift:261`, 328, 346) | the 2-pt ring line in the gap the half names (an overlay over the list), never the dragged row's own slot, only for a drag begun in this list | that gap, inside the column's settle | a release on its own slot moves nothing and slides back | "+" over the dragged row's own slot (nothing lit) | 8 | G1 — the app's reference drag (VX-424) | |
| W2 | S20 → the AI section's halves (`MCPTrailSection.swift:280`) | the slot line, only where a drop would act, only within its stratum | that slot | as W1 | as W1 | 8 | G3 — not drivable (no client) | |
| W3 | S21 / S25 / S1–S4 / any plain text or file → the SIDEBAR's import drop (`SidebarView.swift:498`, `.onDrop(of: [.fileURL, .plainText], isTargeted: nil)`) | NOTHING lights, for anything | a file: new note(s) (the import); plain text — INCLUDING every app String payload — a new note whose text is that string (`ImportModel.handleDrop` → `importText`, `Import/ImportModel.swift:131-161`) | accepted ⇒ goes | "+" over the whole sidebar column, for every String drag | **7, 9** | E1, E5, H7 | |
| W4 | S21 → (in one window) the Open list, Starred, the Library's own rows | nothing (no in-window receiver but the sidebar's import, W3) | — | slides back | "+" only over the sidebar (W3) | 9 | G4 | |
| W5 | S22 → the sidebar's width | the seam follows | the width | — | — | — | G2 | |

### NONE — the Bookcase, the Pool, Snippets, the Canvas, the shell's seams (FOR THE ORCHESTRATOR, who rules fix-here or ticket)

| Row | Drag → target (file:line) | Lit while hovering | Where the drop lands | Image at the drop | Badge where nothing would happen | Suspect | Walk capture | VERDICT |
|---|---|---|---|---|---|---|---|---|
| N1 | S23 → another shelf's name chip, the ⋯ panel's rows (`BookcaseStrip.swift:283`, 594) | the chip's outline, only for a book from ANOTHER shelf (`shelfNameDropLights`) | re-shelved there | ≈ 0.3 s | "+" over its own shelf's name (nothing lit) | 8 | H1, H2 | |
| N2 | S23 → the "starred" word (`BookcaseStrip.swift:319`) | outline only for an unstarred book | starred | ≈ 0.3 s | "+" for a starred book | 8 | H3 | |
| N3 | S23 → All's section headers (`ShelfView.swift:592`) | a 1-pt hairline under the header, only for a book from another shelf | re-shelved | ≈ 0.3 s | "+" over its own shelf's header | 8 | H4 | |
| N4 | S23 → the book rows in "my order" (`ShelfView.swift:700`) | the hairline above the row, only while placing by hand | — STEPPED BACK: `placesByHand` is off, the target is disabled (VR-120 → VX-15, parked) | — | — | — | not drivable (say so) | |
| N5 | S24a/S24b → another shelf's chip or panel row (`BookcaseStrip.swift:283`, 594) | the TARGET chip's whole outline — never itself | the dragged shelf moves BEFORE the target | ≈ 0.3 s | lit (and "+") over the chip right AFTER it, where the move changes nothing (`shelfNameDropLights` refuses only itself) | **13** | H5, H6 | |
| N6 | S1 / S21 / S25 / any plain text → a Bookcase BOOK row's note drop (`ShelfView.swift:729`, `.onDrop(of: [.plainText], isTargeted: nil)`) | NOTHING lights | the note joins the book (`addPost`) — only reachable from ANOTHER window (no note source stands beside the Bookcase in one); a `book-post:<id>` string would be handed to `addPost` as an id | the action answers true for any text | "+" over every book row | **7, 9** | E6 | |
| N7 | S33 (a Finder file or folder) → the Bookcase (`ShelfView.swift:203`, `BookcaseImportDrop`) | an outline over the board, ONLY for a file drag (`validateDrop`) | a file: a Pool note; a folder: a book on the solo'd shelf; one ⌥⌘Z | ≈ 0.3 s | `.forbidden` for anything else — no "+" (the one target that refuses per hover) | — | H7 | |
| N8 | S33 / any plain text (every app String included) → the Snippets area's list and its dashed drop zone (`BlocksAreaView.swift:403`, 622) | NOTHING lights (the dashed zone is drawn at rest, not lit) | scraps in the active group | accepted ⇒ goes | "+" over the whole area for every String drag | **7, 9** | I3 | |
| N9 | S25 → (in one window) anything | nothing but the sidebar's import (W3) | — | slides back | — | 9 | I1 | |
| N10 | S28 → the board | the chip follows the pointer; nothing marks where it lands (the chip IS the place) | the board point under the pointer; the top strip or a zoomed-out overview: nothing (`.nowhere`) | — | — | — | I4 | |
| N11 | S29 → the open bank | nothing marks the bank as a target | the card unplaces | — | — | **14** | I5 | |
| N12 | S30 → a size | the card resizes | the size | — | — | — | I6 | |
| N13 | S31a–d → widths | the seam follows | the width | — | — | — | I7 | |

**54 drag × target rows: RUN 26 · T&C 10 · WINGS 5 · NONE 13 (N4 not drivable).**

## SUSPECTS (by reading alone — the orchestrator gives the verdicts from the captures)

1. **The page's card targets in a LANED gathering draw their line at the card's top while the drop files the note by the gathering's order** — `BookView.swift:5265-5271` (`bookDropRow`’s overlay, its `if` at 5268) and the navigator's note rows `BookView.swift:1303-1308`. R-1151-12 puts the lit line "just under the name of the lane the drop moves the note into … on every face", and the List does exactly that for its rows since P-1232-B2-2; the page's cards do not. RUN.
2. **A note's own card (and the card right after it) lights where the drop does nothing** — `BookView.swift:5268` and `1306`: off a laned gathering `dropLights` is always true, while `postDropPlan` answers `nil` for the note itself and the plan for its successor rewrites nothing. The same on navigator note rows. RUN.
3. **A CHAPTER held over a note lights a line at that note's top, but lands at the nearest chapter boundary** — page cards and navigator note rows (`BookView.swift:5253`, `1288` → `BookStructureModel.chapterDropTarget`, `BookStructureModel.swift:453`), and the Book Panel's note rows (`BookPanelView.swift:583` → `BookPanelModel.dropPlan`, `BookPanelModel.swift:362`). A line in the wrong place. RUN.
4. **A chapter heading's target lights for anything that hovers it** — `BookView.swift:3283-3296` (`chapterHeadingDrop`, `lit:` = targeted only): a chapter over its own heading or the next one (no move), a note already first in that chapter (no move), any foreign String (refused at the drop). RUN.
5. **The two chapter end zones** — `BookView.swift:1158-1169` (navigator) and `3522-3538` (page): a SIBLING bar (the zone moves 2 pt down when it lights), lit for any String drag with no false-offer check, and a NOTE dropped there becomes unfiled at its stored position, not at the bar's place (`postDropPlan(.unfiled)` writes no position). RUN.
6. **The Book Panel's drop line** — `BookPanelView.swift:583-596` (`PanelDropSite`): one line at the top of every row for every panel drag — a NOTE over a CHAPTER row draws above the chapter row, under the previous chapter's last note, while the note joins that chapter at its top (VX-1228's exact class; R-1233-13 "the drop line shows where the note inserts"); no false-offer rule (itself, its successor, a lone chapter — `BookPanelModel.dropPlan` returns nil, the action still answers true); no end zone. RUN (the brief names the Book Panel). VX-16 (the panel's drag feel, parked) is cited, not refiled.
7. **Three plain-text receivers light nothing at all** — the sidebar's import drop (`SidebarView.swift:498`, WINGS), a Bookcase book row's note drop (`ShelfView.swift:729`, NONE), the Snippets area's drops (`BlocksAreaView.swift:403`, `622`, NONE): each `isTargeted: nil`.
8. **The badge** — every `dropDestination`/`onDrop(isTargeted:)` target shows the green "+" where a drop would do nothing (own lane, own shelf, own slot, a no-op gap), because it cannot refuse while hovering; only `BookcaseImportDrop` (`DocumentImporter.swift:291-293`) and the editor answer per hover. App-wide (all four owners). Seen once live (batch 2's W6).
9. **The String-payload class** — the book page's payloads (`BookStructureModel.swift:250-268`, RUN), Lenses' (`LensesBoardView.swift:122`) and Compare's (`CompareBoardView.swift:1274`, T&C), the Library row's and the Pool row's bare ids (`LibraryCatalogView.swift:1484` WINGS, `PoolPostsView.swift:545` NONE) are plain text to the whole system: (a) dropped on the sidebar's empty area they would mint a NOTE whose text is the payload (`ImportModel.importText`); on a Snippets area a scrap; on an editor they would be inserted as words; on a Bookcase book row, handed to `addPost` as an id — every one a drop that acts on something the drag never meant; (b) conversely every String target lights for every other app's String (R25, T1). Batch 3 retired one such payload (the lanes' `book-lane:` string → a declared type) and named the book page's as the next (its FOR THE ORCHESTRATOR 3).
10. **Lenses and Compare** — `LensesBoardView.swift:542`, `594`, `662-668`; `CompareBoardView.swift:2133-2135`, `1917-1919`: the line is a SIBLING bar (the slots under it move while she holds), it lights for any String (her own slot, the slot after it, a foreign payload), and Compare lights a slot of another column and then REFUSES there in words — a false offer. T&C.
11. **Write's block ⠿** — `BlockDecor.swift:1188-1215`: no drag image (nothing but the bar moves while she drags), and the bar lights on the dragged block's own two boundaries. T&C? This is the drag VX-16 holds up as the model for the Book Panel; VX-18 (the drag's delectable moment) is cited, not refiled.
12. **A snippet over the editor shows nothing where it will land** — `EditorTextView.swift:619-627` answer `.copy` for the pool type without calling `super`, so `NSTextView`'s own drop caret is never drawn (reading — the walk decides). T&C (the source is Snippets', NONE).
13. **A shelf dragged onto the chip right after it lights and moves nothing; the target's whole outline lights where the drop means "before this one"** — `BookcaseStrip.swift:283-296`, `594-608` (`ShelfViewModel.shelfNameDropLights`, `ShelfViewModel.swift:142`). NONE.
14. **A placed Canvas card over the open bank** — `CanvasView.swift:814-830`: nothing lights while the drop would unplace it. NONE (Debug only).

**Not suspects, noted:** a book's List rows do not drag and its headings take no drop (batch 2; R-1233-8 ruled only a laned gathering's rows); the Bookcase's "my order" rows are stepped back (VR-120 → VX-15, parked); the 0.3-s image after an accepted drop is every SwiftUI drop's (A-1232-15) — the column records it per row, it is not a finding per row.

## THE WALK PLAN

**For a driver who has never seen this code.** THE LOOK's rules bind (the plan file): the window's claim held under `vx-1232`; `Tools/WalkKit/README.md` read first (the osascript recipe, "Pitfalls met", the VisualWalk section, the 17y B2 and VX-179 facts); the grants checked (Accessibility and Screen Recording — either false ⇒ the look is HELD); zero instances by path before every launch and after every quit; the quit is the quit Apple Event to YOUR pid; `Tools/WalkKit/guard.sh --author` before every act (her app or her hands ⇒ stop, final); acts spaced ≥ 2 s apart (synthetic keys and clicks reset the idle clock — the guard's self-trip); the app signed out, Resume Sync never pressed, no Castle or posture change; a What's New sheet dismissed; never an `mcp__variorum__*` call; every KEY through `Tools/WalkKit/keys.sh`, the pointer by `cliclick`. `words-guard` before any capture that could include Settings (leg F's toggle).

**The app:** the branch's newest FIXED Debug tree at the window (it holds batches 1–3; the orchestrator names its path in the GO — `App/Variorum/DerivedData/vx1232-b3/Build/Products/Debug/Variorum.app` once batch 3 has built it), on the DEV store (`io.lduarte.Variorum.debug`). Phase A's walk is the "before" of every row; no OLD tree is needed. `defaults export io.lduarte.Variorum.debug -` before the first launch and after the last quit, the keys added named in the report (batch 2's convention).

**Captures:** ONLY under the ignored `~/dev/variorum-vx-1232/App/Variorum/DerivedData/vx1232-b4-screens/`, named `<row>-<state>.png` (states: `before`, `held` — or `held-<target>` when one drag holds over several targets —, `after`, `settled-w0`), one recording per leg `leg-<L>.mov`. Nothing from that folder is ever added to git.

**One drag, every time (batch 2's `drag.zsh` recipe, with its hover move):**
1. A window still first (`walk-cap <pid> <dir> <row>-before-`), and every point read from it (screen points: `x_pt = x_px/2 + windowX`, `y_pt = y_px/2 + windowY`; batch 2's window stood at 229,155, 1270 × 840).
2. `guard.sh --author`; activate the app; `guard.sh <pid> <x> <y>` at the press point and at the target.
3. **The hover move (always — batch 2's W-T: a synthetic press with no movement over the source first often begins no drag):** `cliclick m:<x−380>,<y>`, then back onto `<x>,<y>` in four `m:` steps 100 ms apart.
4. `cliclick dd:<x>,<y>`; `dm:` 4 pt then 8 pt toward the target with `w:120` between; 12 `dm:` steps 40 ms apart to the target.
5. **Held:** wait 600 ms, then a REGION still WITH the pointer — `screencapture -x -C -R<window rect> <row>-held[-<target>].png` (the line, the drag image and the badge are only in a region still). For a drag that visits several targets, repeat 4–5 from target to target before releasing.
6. **Release** after a 300-ms pause on the last point (`du:`); 300 ms later a region still `<row>-after.png`; about 1 s later `walk-cap … <row>-settled-`.
7. A drag that is NOT to land anywhere is released over the page's left gutter (no target) — its image should slide back; the `after` still shows that nothing moved.
8. If the app stops answering after a release (the drag loop missed the mouse-up): `sample <pid> | grep _dragUntilMouseUp`, then a second `du:` (17y B2's fact).
9. Write each press's and release's wall-clock time (`perl -MTime::HiRes=time -e 'printf "%.3f\n", time'`) and the row's load (`uptime`) at the leg's start and end.

**The recording per leg:** `screencapture -v -x -k -V<limit> -R<window rect> leg-<L>.mov`, started in its own session (perl `POSIX::setsid`) before the leg's first drag; `-k` rings every click and every release, so the image's last frames after each drop can be read.

**The dev store as batch 2's look left it** (its report, `notes/plans/vx-1232/batch-2-look.md`): the gathering "this week" (lanes by weekday tags `week/<day>`, five lanes, 33 notes); the gathering "outdoors" (lanes garden · walk, one note); the book "Shared name" (chapters walk chapter · harbour · garden after W2's move — read the order from a still; walk chapter 5 notes, the others 2, two of them empty); plain books "garden log", "harbour review"; a laned gathering "Untitled"; quicknotes and the "Own …" test books; Study voice. Whatever a row needs and the store lacks is made through the app's own doors, and the report says what was made and what was put back.

**The order of worth** (if minutes run out, the report says which legs were not driven): A, D, B, C, E (this run's own rows and the cross-surface class whose source is this run's), J; then F, G (the other efforts' notes), then H, I (nobody's).

### Leg A — "Shared name", the page (RUN) — ≈ 14 min

*Dressing:* the Bookcase → "Shared name" → Outline; the order dial reads "Manual order" (if not: pick it — a look on a hand-ordered book; say so); "collapse all"; three chapters with two or more notes each (add a note to a chapter with its own "+" if one holds fewer, typing one line). Scroll so walk chapter's cards and the next chapter's heading stand on the page.

| Row | The gesture | Captures | What the captures must let the orchestrator read |
|---|---|---|---|
| A1 (R1) | walk chapter's 2nd card → held over walk chapter's 4th card (its middle); dropped | `A1-before`, `A1-held`, `A1-after`, `A1-settled-w0` | where the line stands (the 4th card's top?); where the note lands (right above the 4th?); the image's last frames in `leg-A.mov`; the pointer's badge |
| A2 (R1, R2 no-op) | walk chapter's 2nd card → moved 30 pt off and back onto ITS OWN card's middle (held) → onto the card RIGHT AFTER it (held) → onto the next chapter's heading name when the note is already first there? (skip if not first) → released over the left gutter | `A2-held-own`, `A2-held-next`, `A2-after` | does a line light over its own card and over its successor (where the drop would move nothing)? the badge over each; nothing moved after |
| A3 (R12) | the 3rd chapter's heading, pressed on its NAME → held over a card in the TOP half of walk chapter (its 1st) → held over a card in the BOTTOM half (its last) → dropped there | `A3-held-top`, `A3-held-bottom`, `A3-after`, `A3-settled-w0` | where each line stands (the card's top?) against where the chapter lands (before walk chapter, or after it?) |
| A4 (R11) | a chapter heading's name → held over ITS OWN name (30 pt off and back) → over the heading right AFTER it → released over the left gutter | `A4-held-own`, `A4-held-next`, `A4-after` | does the line light where the move changes nothing? |
| A5 (R3, R13) | scroll to the page’s end (`walk-scroll <x> <y> <lines>`, all three arguments, the sign found by one trial — batch 2 used `walk-scroll 1100 600 15`; until the last note’s foot shows the 44-pt zone under it); (a) a chapter heading (the first chapter's, scrolled into view first if needed — or the navigator's chapter row) held over the zone → still → dropped; (b) walk chapter's 1st card held over the zone → still → dropped | `A5a-held`, `A5a-after`, `A5b-held`, `A5b-after`, `A5b-settled-w0` | (a) a bar above the zone, the zone moving down 2 pt (a sibling); the chapter lands last; (b) where the NOTE lands (unfiled: at the end, or somewhere else?) — then put it back with Move to Chapter ▸ walk chapter (the card's right-click) |
| A6 (R1, stamp order — optional) | the order dial → any stamp order (created, say — a LOOK on a hand-ordered book; never "Save as this book’s order"); walk chapter's 2nd card held over walk chapter's 4th → dropped; then the dial's "Back to manual order" | `A6-held`, `A6-after` (with the toast) | a line lit where the drop then refuses ("needs a manual order" toast)? |

### Leg D — the Book Panel (RUN) — ≈ 12 min

*Dressing:* a "Shared name" note opened in Write (a walk chapter card's open ↗); the masthead's book icon → the Book Panel (the right-side table of contents: chapters and notes, the open note marked). If the book has no unfiled note, D6 is skipped (say so).

| Row | The gesture | Captures | What the captures must let the orchestrator read |
|---|---|---|---|
| D1 (R17) | the panel's walk chapter 2nd note row → held over its 4th note row → dropped | `D1-held`, `D1-after` | the line at the 4th row's top; the note lands right above it |
| D2 (R18) | walk chapter's 3rd note row → held over the NEXT chapter's row (its name) → dropped | `D2-held`, `D2-after`, `D2-settled-w0` | **where the line stands** — above the chapter row (under walk chapter's last note) or under its name? and where the note lands (that chapter's top?) |
| D3 (R17 no-op) | a note row → held over ITSELF (off and back) → over the row right after it → released over the editor's left gutter | `D3-held-own`, `D3-held-next`, `D3-after` | lit where nothing would move? |
| D4 (R20) | the 3rd chapter row → held over the 1st chapter row → dropped (then put back: the 1st chapter's row menu ▸ Move Chapter Down as needed, or drag back) | `D4-held`, `D4-after` | the line above the 1st chapter row; the chapter lands first |
| D5 (R21) | a chapter row → held over a note row in the TOP half of another chapter → over one in the BOTTOM half → dropped on the latter | `D5-held-top`, `D5-held-bottom`, `D5-after` | the line at the note row's top vs where the chapter lands |
| D6 (R19) | a note row → held over "unfiled" → dropped; put back with Move to Chapter | `D6-held`, `D6-after` | the line; where the note lands among the unfiled |

### Leg B — "Shared name", the navigator and the book's seams (RUN) — ≈ 11 min

*Dressing:* the book's Outline with its navigator shown (leg A's place).

| Row | The gesture | Captures | What the captures must let the orchestrator read |
|---|---|---|---|
| B1 (R4) | the navigator's walk chapter 2nd note row → held over its 4th note row → dropped | `B1-held`, `B1-after` | the line at the row's top; the landing |
| B2 (R4 no-op) | a note row → held over ITSELF, then the row after it → released over the page's left gutter | `B2-held-own`, `B2-held-next`, `B2-after` | lit where nothing moves? |
| B3 (R12/R15) | a chapter row → held over a note row in the top half of another chapter, then the bottom half → dropped on the latter | `B3-held-top`, `B3-held-bottom`, `B3-after` | the line vs the landing |
| B4 (R11/R15 no-op) | a chapter row → held over ITSELF, then the chapter row right after it → released over the gutter | `B4-held-own`, `B4-held-next`, `B4-after` | lit where nothing moves? |
| B5 (R6, R13) | the navigator scrolled to its foot; (a) a chapter row held over the 28-pt zone under the last row → still → dropped; (b) a note row held over the zone → still → dropped (put back with Move to Chapter) | `B5a-held`, `B5a-after`, `B5b-held`, `B5b-after` | a sibling bar (the zone moving); where each lands |
| B6 (R24) | the seam between the navigator and the page: pressed, dragged 60 pt right, held → still → released; dragged back | `B6-held`, `B6-after` | the seam's line under the pointer, the column-resize pointer, the width kept |
| B7 (R24) | the mode row's "Index"; the chapter panel's seam, the same gesture; back to Outline | `B7-held`, `B7-after` | as B6 |

### Leg C — "this week", a laned gathering (RUN) — ≈ 9 min

*Dressing:* "this week" ▸ Outline; "collapse all"; "monday" clicked in the navigator, so monday's heading and cards stand at the page's top and thursday's under them (batch 2's W-T place). Every move is put back with ⌥⌘Z through `keys.sh` (one entry each), the after-still taken first.

| Row | The gesture | Captures | What the captures must let the orchestrator read |
|---|---|---|---|
| C1 (R7) | monday's 2nd card → held over THURSDAY's 2nd card (its middle) → dropped; then ⌥⌘Z | `C1-held`, `C1-after`, `C1-settled-w0`, `C1-undone` | **where the line stands (thursday's 2nd card's top) against where the note lands (thursday's place by the gathering's order) and against the lane heading's line (under "thursday")** — the receipt too |
| C2 (R8) | monday's 2nd card → held over monday's 4th card → dropped | `C2-held`, `C2-after` (with the offer toast) | the line lit; the offer "Turn into a book to arrange by hand?" — then dismiss the toast with its ✕ (never its button) |
| C3 (R9) | monday's 2nd card → held over monday's OWN heading name → released over the left gutter | `C3-held`, `C3-after` | nothing lit; the pointer's badge ("+"?); nothing moved |
| C4 (R14) | the navigator's monday 2nd note row → held over thursday's 2nd note row in the navigator → dropped; ⌥⌘Z | `C4-held`, `C4-after`, `C4-undone` | as C1, on the navigator |

### Leg E — the String payloads across surfaces (RUN's sources; WINGS', NONE's and T&C's receivers) — ≈ 16 min

*Dressing:* two windows. Window 1: "Shared name" ▸ Outline (leg A's place). Window 2 (File ▸ New Window): a throwaway note made for this leg — typed into the Bookcase's quick-entry box as `E sink one. E sink two.` then ⏎ (opens in Write) — with two or more blocks (a ⏎ between the sentences if the chip makes blocks). Arrange the windows side by side (each half the screen; say their rects). **Every row may write content; each is put back at once and the report says how:** a note minted by a drop → its right-click Delete Note… (it goes to the Trash); text inserted into "E sink" → ⌘Z through `keys.sh`; a note added to a book → its right-click Remove from This Book.

| Row | The gesture | Captures | What the captures must let the orchestrator read |
|---|---|---|---|
| E1 (R26, W3) | window 1: a walk chapter card → held over window 1's SIDEBAR, on its empty area under the lists → dropped; then the sidebar's "Library" → a still of its top rows | `E1-held`, `E1-after`, `E1-library` | anything lit; the badge; **was a note minted whose text is `book-post:…`?** (then delete it) |
| E2 (R26, T9) | window 1: a walk chapter card → held over window 2's Write text, mid-sentence → dropped | `E2-held`, `E2-after` | a drop caret?; **was `book-post:…` inserted as words?** (then ⌘Z in window 2) |
| E3 (R25, T1) | window 2: ⌘4 (Lenses); a block's ⠿ → held over a card on window 1's book page → released there | `E3-held`, `E3-after` | does the card light a line for a Lenses block? the image slides back? |
| E4 (T1) | window 1: a walk chapter card → held over a Lenses slot in window 2 → released there | `E4-held`, `E4-after` | does the slot's bar light for a book note? |
| E5 (W3) | window 2: the sidebar's "Library" ▸ List; a note row → held over window 2's sidebar empty area → dropped; the Library's top | `E5-held`, `E5-after`, `E5-library` | was a note minted whose text is the dragged note's id? (delete it) |
| E6 (N6) | window 1: the Bookcase; window 2: the Library ▸ List; a Library row → held over window 1's book row "garden log" → dropped | `E6-held`, `E6-after` | nothing lit?; the badge; did the note join garden log (receipt)? (then remove it) |
| E7 (W3) — optional | window 2: Pool; a Pool row → held over window 2's sidebar empty area → released over the Pool's own gutter (no drop) | `E7-held`, `E7-after` | lit / badge only |

### Leg J — this run's lit faces in the Terminal voice — ≈ 5 min

⌘K, "Use Terminal Voice" (through `keys.sh`), then: **J1** = A1's hold (`J1-held`), **J2** = D2's hold (`J2-held`), **J3** = B3's top hold (`J3-held`), each released over the gutter; then ⌘K, "Use Study Voice", and a still proving Study (`J-restored`).

### Leg F — Takes, Compare, Lenses and the editor (T&C — written down only) — ≈ 18 min

*Dressing:* a throwaway note "F board" (the quick-entry box, `F one. F two. F three. F four.`, four blocks) opened in Write; block 2 given two more takes (its block ▾ menu’s new-take door, twice — read its words from a still — a word typed in each); Settings ▸ Editor ▸ "Show the block drag handle on hover (Write)" turned ON (`words-guard` before the Settings still; turned back OFF at the leg's end, if it was off — say which); a saved version for Compare (⌘K, "Save a Version"). Every move put back with ⌥⌘Z.

| Row | The gesture | Captures | What the captures must let the orchestrator read |
|---|---|---|---|
| F1 (T6) | Write: hover block 1; its ⠿ in the left margin → held between blocks 3 and 4 → held over block 1's own top edge → dropped between 3 and 4; ⌥⌘Z | `F1-held`, `F1-held-own`, `F1-after` | the bar; whether anything follows the pointer; lit on its own boundary? |
| F2 (T9) | Write: double-click a word in block 1; drag it into block 3's text → held → dropped; ⌘Z | `F2-held`, `F2-after` | the drop caret; the move |
| F3 (T8) | the note's side panel ▸ Snippets (or window 2's Snippets area); a snippet → held over block 3's text in Write → dropped; ⌥⌘Z | `F3-held`, `F3-after` | anything showing where the copy will land? where it landed |
| F4 (T1, T2) | ⌘4 (Lenses): block 1's ⠿ → held over block 3's slot → over block 1's own slot → over the end zone → dropped there; ⌥⌘Z | `F4-held`, `F4-held-own`, `F4-held-end`, `F4-after` | a bar inserted above the slot (do the slots below move?); lit over its own slot? |
| F5 (T3, T4) | ⌘5 (Compare, the saved version seated beside): block 1's ⠿ → held over block 3 in its own column → over a slot in the VERSION's column → dropped there | `F5-held`, `F5-held-other`, `F5-after` (the refusal toast) | lit over the other column, then the refusal |
| F6 (T5) | ⌘2 (Takes); the fan style set to slot split (the board's style menu; restore it after); block 2's bloom: its height handle under the cards → dragged up 60 pt → held → released; double-click restores | `F6-held`, `F6-after` | the cards shorten with the pointer; the resize pointer |
| F7 (T10) | Write: the note’s side panel open (the masthead’s tray door); its seam → dragged 60 pt → held → released | `F7-held` | the seam follows |
| F8 (T7) | block 2's block ▾ ▸ Divide choosing takes…; a take card's ✂ → dragged along its prose → held → released; Cancel | `F8-held`, `F8-after` | the ✂ follows to the nearest boundary |

### Leg G — the sidebar and the Library (WINGS — written down only) — ≈ 6 min

*Dressing:* three or more notes open in the Open list.

| Row | The gesture | Captures | What the captures must let the orchestrator read |
|---|---|---|---|
| G1 (W1) | the 1st Open row → held over the 3rd row's LOWER half → over its own row → dropped on the 3rd's lower half; drag back | `G1-held`, `G1-held-own`, `G1-after` | the reference: the line in the gap, nothing on its own slot, the chip at the grab point, the settle |
| G2 (W5) | the sidebar's seam → dragged 40 pt → held → released; dragged back | `G2-held` | the seam follows |
| G3 (W2) | NOT DRIVABLE unless the orchestrator connects an MCP client to the Debug app (the VX-1166 wire walk's road); otherwise say so | — | — |
| G4 (W4) | the Library ▸ List; a note row → held over the Open list's rows → over Starred → over the Library's own rows → released over the Library's gutter | `G4-held-open`, `G4-held-starred`, `G4-held-library`, `G4-after` | anything lit anywhere; the badge over the sidebar |

### Leg H — the Bookcase (NONE) — ≈ 13 min

*Dressing:* the Bookcase; two shelves with a book each (if the strip holds one shelf: a new shelf through the strip’s own door — find it on a still — named "b4 shelf", and a book moved there through its row menu ▸ Move to Shelf); the order a–z; a scratch text file `b4-import.md` (one line, `b4 import line`) made in the session's scratch folder and shown in a Finder window beside the app (`open -R <file>`).

| Row | The gesture | Captures | What the captures must let the orchestrator read |
|---|---|---|---|
| H1 (N1) | a book row → held over the OTHER shelf's name chip in the strip → dropped; dragged back | `H1-held`, `H1-after` | the chip's outline; the re-shelve and its receipt |
| H2 (N1) | a book row → held over ITS OWN shelf's chip → released over the board's gutter | `H2-held`, `H2-after` | nothing lit; the badge |
| H3 (N2) | an unstarred book → held over "starred" → dropped (unstar it after through its menu); a starred book → held over "starred" → released over the gutter | `H3-held`, `H3-after`, `H3-held-starred` | outline only for the unstarred one |
| H4 (N3) | the strip's "All"; a book → held over another shelf's section header → dropped; dragged back | `H4-held`, `H4-after` | the hairline under the header |
| H5 (N5) | the strip's 1st shelf chip → held over the 3rd chip (or the last) → over the chip RIGHT AFTER it → over itself → dropped on the 3rd; dragged back | `H5-held`, `H5-held-next`, `H5-held-own`, `H5-after` | the target's outline (not a line before it); lit over the next chip where nothing moves? |
| H6 (N5) | the strip's ⋯ panel; a row → held over another row → dropped; put back | `H6-held`, `H6-after` | the row's outline |
| H7 (N7, W3) | Finder: `b4-import.md` → held over the Bookcase board → dropped (a Pool note "b4-import"; ⌥⌘Z); the same file → held over the sidebar → released over Finder | `H7-held`, `H7-after`, `H7-held-sidebar` | the board's outline and the badge; nothing lit over the sidebar (W3) |

### Leg I — the Pool, Snippets, the Canvas and the other seams (NONE) — ≈ 13 min

| Row | The gesture | Captures | What the captures must let the orchestrator read |
|---|---|---|---|
| I1 (N9) | the Pool; a row → held over the sidebar's lists → released over the Pool's gutter | `I1-held`, `I1-after` | the image (the whole row?); anything lit |
| I2 (S26) | Snippets; a snippet card → held over the Snippets list → released over the gutter | `I2-held` | the image; nothing should take it there |
| I3 (N8) | Finder's `b4-import.md` → held over the dashed "drop" zone → dropped (a scrap; delete it with its menu) | `I3-held`, `I3-after` | nothing lit; the badge |
| I4 (N10) | a note's Canvas (⌘7, Debug); the bank open; a bank card → held over the board → dropped | `I4-held`, `I4-after` | the chip at the pointer; the card placed there |
| I5 (N11) | that placed card's top strip → held over the open bank → dropped | `I5-held`, `I5-after` | does the bank say anything while held? the card back in the bank |
| I6 (N12) | a card's ◢ → dragged 40 pt → released | `I6-held` | the resize |
| I7 (N13) | one held still each: the pane divider (a note's Open Beside), the note Read mode's contents column seam (⌘3, its outline shown), the Blocks workbench's seam (⌘6), the Canvas tray's seam | `I7-pane`, `I7-read`, `I7-blocks`, `I7-canvas` | each seam follows |

**Minutes, honestly:** setup and launch ≈ 4 · A 14 · D 12 · B 11 · C 9 · E 16 · J 5 · F 18 · G 6 · H 13 · I 13 ≈ **121 minutes**, at batch 2's measured pace (about 4 s per synthetic drag from press to arrival, ≈ 1.5 min per row with the still read first, the guard's 2-s spacing and the stills). Recommended as TWO windows: **first this run's** — A, D, B, C, E, J ≈ 71 min (the verdicts that feed PHASE B's fixes); **then the others'** — F, G, H, I ≈ 50 min (the notes for VX-1170, VX-1086 and the orchestrator's NONE rulings). QUIET is not needed for stills; legs whose recordings are read for the image's last frames (A, C, D) read better below load 20.

## FOR THE ORCHESTRATOR

1. **Ownership calls the brief leaves open** (marked `?` in the drags table): Write's block ⠿ (`Features/Editor/BlockDecor.swift`), the comment card's scroller lane (`CommentCard.swift`) and the ceremony sheets' ✂ (`ProseTakeCard.swift`) are "the editor's own drags" by the brief's words but sit outside VX-1170's named surfaces (`Features/Takes`, `PaneSurface.swift`, `EditorTextView.swift`, `BlockRangeIndex.swift`) — I listed them T&C?; the AI section's row drag lives in the SIDEBAR (`MCPTrailSection.swift`, rendered by `SidebarView`), Wings' ground by THE FENCE, though the brief lists "Settings ▸ MCP's trail" as nobody's — I listed it WINGS?; the sidebar's width seam (`Workspace/ShellSplit.swift`) is the shell's edge of Wings' sidebar — WINGS?.
2. **Wings' branch adds a drag** this tree does not hold: Settings ▸ Wings' wing cards reorder (`Features/Settings/WingsPane.swift` and `WingsPaneDrag.swift` on `origin/vx-1086-wings` at `9b893f876`, a declared token). It cannot be walked here; it is Wings' to walk under R-1233-18 — a line for dec11.
3. **The String-payload class (suspect 9) crosses every fence, and its root is on this run's side for the book page:** a declared type for the book page's drags (`BookStructureModel.BookDrag`'s payload, as batch 3 did for the lanes' rows) would stop the page's drags being plain text to the sidebar, Snippets, the editor and the Bookcase rows, and stop the page's targets lighting for foreign Strings (suspects 4, 5, R25) — a mechanism change across every book-page target (they would take the new type). Leg E says whether the hazard is real (does a drop mint a note or insert words?). The Library's and the Pool's bare-id payloads are Wings' and nobody's; their one designed receiver (a Bookcase book row) cannot stand beside them in one window.
4. **The badge (suspect 8) is a mechanism question, app-wide:** SwiftUI's `dropDestination` cannot refuse while hovering; a target that should show no "+" needs a `DropDelegate` (`dropUpdated` → `.forbidden`), the Bookcase import's road. Whether the pointer's badge counts under her rule (a lit target where the drop would do nothing) is yours — or hers, as a line on VX-1286 — before any target is moved to a delegate.
5. **What phase B would touch on this run's ground, if the verdicts agree** (no line written): the page's and navigator's card/row lines (suspects 1–3 — `bookDropRow`, `navigatorNoteRow`, `BookStructureModel.dropLights` given what is in flight); `chapterHeadingDrop`'s `lit` (suspect 4); the two end zones as overlays with a false-offer rule (suspect 5); the Book Panel's `PanelDropSite` given a seat by what is in flight and the panel's own no-op rule (suspect 6 — `LaneDropTarget.LineSeat.chapterHeading(carrying:)` is the one mechanic to reuse); each pinned as batch 2 pinned the chapter line (`LaneDropProbe` / a panel probe), each re-walked.
6. **Cited, not refiled:** VX-15 (book reorder returns — the Bookcase's my-order rows, N4), VX-16 (the Book Panel's drag feel to the block-drag bar — suspect 6 and 11), VX-18 (the drag's delectable moment — the images), VR-120 (the stepped-back hand order). A-1232-15's 0.3-s image after every accepted drop is recorded per row, not as a finding.
7. **Not drivable, said now:** the AI section's drag (G3 — no MCP client in the Debug app's session unless you connect one); the Bookcase's my-order rows (stepped back); a gathering with NO lanes (R10 — the dev store's gatherings are laned; one could be made through New Gathering with the chip off, about 2 min, if you want R10 seen); a PDF reference (S32 — only if the dev store holds one).
8. **Machinery:** `git pull --rebase` refused while batch 3's session held an uncommitted file in this worktree; I fetched instead and pushed only when the remote was not ahead (`git rev-list --left-right --count`), never a stash. Every commit of mine is this one file, by path.
