# VX-1232 BATCH 3 — the gathering's sheets and the inline tag field (VX-1274 · VX-1275 · VX-1225)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 3 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**WAITING-FOR-BUILDS (07:2x):** every piece is written and committed; what remains needs builds or the trait probe's run, both held by the coordinator's QUIET — the first build of the fixed tree (and a commit per compile fix), the headless trait probe (4c, then its change if the trait is lost), the old tree by the traps' recipe, the WINDOW PLAN's build lines, READY.

**Not done (said first):** no hosted run, no stage claim and no walk by this session; every red/green below is PENDING the window. **Nothing has compiled yet:** builds were free 06:53–07:20 and the first headless build of the fixed tree (`DerivedData/vx1232-b3`, packages cloned from `vx1232-b2f`, no build database) reached the test target's module emit with no error before the coordinator's QUIET (07:20); it was stopped by its own PID (25200) and its nine orphaned `swift-frontend` children by theirs. Every commit below is written-not-compiled until a build after QUIET OFF says otherwise. The field's transition (piece 4c) is measured before it is changed, and that measurement has not run.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's KICKOFF, ROSTER rows, BINDING PRINCIPLES, ARCHITECT'S RULINGS incl. A-1232-7's answers, FENCE, TRAPS, this brief; SessionResiliencyProtocol; SurfaceContracts "The Bookcase and books" and "The app"; OperationContracts in full; the dec-5 sitting's THE LOOK 11 and 13 and R-1233-18; INV-1225 whole; VX-1151's BATCH 5b; batch 2's record) | DONE |
| 1 | This record, LIVE STATUS first | DONE (`3c3c964b5`) |
| 2a | VX-1274 + VX-1275 part A — the one reorder component (`Core/Views/ReorderLineList.swift`: its token, its pure rule `ReorderGaps`, its state, its DEBUG oracle `ReorderLineProbe`), the token's declared type, `DragTitleChip`'s `voiced`, the lanes' pure moves forwarded to the one rule, `GatheringLaneEdits.arranged`, the mint model's lane order, the two sheets' names for the oracle and their menu declarations, the registry walk's two lines; the pins `LaneReorderTests`, `NewGatheringLanesListTests` | WRITTEN, NOT COMPILED (`abb0280b1`) |
| 2b | VX-1274 part B — Gathering Settings' Lanes rows on the component, their right-click twins (Move Up / Move Down); the retired `book-lane:` string payload | WRITTEN, NOT COMPILED (`027d1b662`) |
| 3 | VX-1275 part B — New Gathering lists its lanes on the component (PROVISIONAL `P-1232-B3-1`); the retired one-line sentence; the registry's comments for the new renderers | WRITTEN, NOT COMPILED (`84599181f`) |
| 4a | VX-1225 part A — the match list's DEBUG oracle (`TagMatchListProbe` in `TagInlineField.swift`) and the pins `TagMatchListOverPageTests` (the masthead in Write and in Takes, a book card) | WRITTEN, NOT COMPILED (`ba15152a4`) |
| 4b | VX-1225 part B — the masthead's `.zIndex(1)` made outermost (`PostDetailView.swift`, dec11's answer in); the book card's clip replaced by its rounded ground (`BookView.swift`) | WRITTEN, NOT COMPILED (`3a8fb87dd`) |
| 4c | VX-1225 — the field's `.transition` then its DEBUG probe (`MastheadTagCluster.swift`): measured FIRST by the headless probe (`notes/plans/vx-1232/probes/vx1225-trait-probe.swift.txt` — the z-index cases INV's way, the transition cases by a custom transition in a window never ordered in); changed only if the trait is lost | THE PROBE IS WRITTEN, NOT RUN (QUIET) — runs headless at QUIET OFF |
| 4d | VX-1225 — the sweep of every `.zIndex` / `.transition` site in the app target | DONE by reading — "THE SWEEP" below |
| 5 | Headless builds — fixed `DerivedData/vx1232-b3`, old `DerivedData/vx1232-b3-old` | HELD (QUIET since 07:20) |
| 6 | The WINDOW PLAN and the walk checklist, then READY | DRAFTED below; the build lines and SHAs PENDING. The regression set is derived and checked (every name a top-level suite type): 270 types beside the pins, 1,547 `@Test` declarations — the array is under the WINDOW PLAN |
| 7 | Read-through of the uncompiled code (while QUIET) — two corrections: `ReorderLineList`'s menu type parameter renamed `RowMenu` (it shadowed SwiftUI's `Menu`); `LaneReorderTests`' wait loop no longer awaits inside a `for … where` | DONE (this commit) |

No revert is in flight in this worktree. (`App/Variorum/DerivedData/vx1232-b3-full/` holds the three split files' full versions as they were before the part-A/part-B commits; ignored, deleted at the batch's end.)

## VX-1274 — GATHERING SETTINGS ▸ LANES REORDERS BY THE APP'S DRAG

**The mechanism (traced by reading, `BookSettingsSheet.lanesSection` before `027d1b662`):** each lane row was `.contentShape(Rectangle()).draggable(BookLanesCopy.dragPayload(index))` — a `"book-lane:N"` string — and a bare `.dropDestination(for: String.self)` with no `isTargeted`. So: (1) nothing ever lit — no targeted state, no line; (2) the drag's image was the system's default, the whole row, drawn over its neighbour (her "doesn't look very good"); (3) a drop could only land BEFORE the row it was released on, so there was no slot after the last lane — with two lanes the first could not be dragged down at all; (4) a drop on the row just after the dragged one wrote nothing (`moved` answered nil) yet answered `true`, so the image did not slide back on a drop that did nothing. A READING besides: a `String` payload is a string to every text-taking drop target the drag crosses (the sheet's Name field).

**The one component (`Core/Views/ReorderLineList.swift`, shared home: two features consume it).** The chapters' road (R19's insertion bar and end zone), not the Open list's (VX-424 is Wings' ground and tied to its sidebar list):
- **`ReorderGaps` — the pure rule.** `count` rows have `count + 1` gaps (gap g: before row g; gap count: after the last). `changes(from:gap:count:)` — never the dragged row's own two gaps. `moved(_:from:before:)` and `moved(_:at:up:)` — the one order rule; `GatheringLaneEdits.moved` (both forms) now forwards to it (the lanes' form keeps its "nil where the set reads the same" guard).
- **`ReorderRowToken`** — `Codable`, `Transferable`, a custom exported type `io.lduarte.variorum.reorder-row`, declared in `VariorumInfo.plist` ("Variorum list row", conforming to `public.data`; `DragTypeDeclarationTests` names it). Carries the list's id, so a row of another list never acts here, and no text field is offered it.
- **`ReorderLineState`** — the row in flight (recorded when the drag's payload is made — `ChipDragSource`'s autoclosure — and cleared at the source session's end or a drop), the targeted gap (a target replaces; leaving clears only its own), `litGap(count:)` (only while a row of THIS list is in flight and the drop would change the order), `accept` (the drop: this list's token, a gap that changes the order ⇒ `move(from, before)`, true; else false so the image slides back).
- **`ReorderLineList`** — each row padded by half the row gap above and below, so a row's frame meets the next at the gap's middle; each row is its own drop target naming the gap BEFORE it; a 16-pt end zone under the last row names the last gap; the 2-pt `tokens.ring` line is an overlay centred on the target's top edge (a zero-height frame — placed by layout), takes no hits, so nothing moves under the pointer; the drag image is `DragTitleChip` at the grab point (`ChipDragSource`), the row's name drawn as given (`voiced: false` — her words are never `chromeLabel`'d); each row carries the host's `menu` as its right-click; `maxHeight` (optional) holds the list to a height and scrolls past it.
- **`ReorderLineProbe` (DEBUG)** — each gap's frame, hover act, drop act and the drag's start act, each row's frame, and the lit line's frame, keyed by the host's `debugProbeScope` and the list's name.

**The sheet (`027d1b662`):** the Lanes rows stand on the component (`BookSettingsSheet.lanesProbe` names them); the drop writes the whole set once through `structure.writeLanes(GatheringLaneEdits.moved(…))` from the stored set as the drop lands; each row's right-click is Move Up / Move Down (`.moveLaneUp`/`.moveLaneDown` from the registry — the lane heading menu's acts, a second renderer; `BookSettingsSheet.contextMenuCapabilities`; the registry walk unions it), each drawn only where the lane can move. The grip keeps its hover ("Drag to put this lane in another place"). Unchanged: Edit…, remove, "+ add lane", "a lane for each tag under…".

**The pins (`LaneReorderTests.swift`, suite TYPE `LaneReorderTests`, hosted, `.serialized`):**
- `theOrderRuleMovesEveryRowToEveryGap` — pure: lists of 1…6, every row into every gap against the take-out-and-put-back oracle; `GatheringLaneEdits.moved` the same over lanes; Move Up / Move Down the one-step moves; a `before` past either end held to it. GREEN on both trees (a guard of the one rule).
- `herArrangementSurvivesAPickAndADrop` — pure, `GatheringLaneEdits.arranged`. GREEN on both.
- `aLaneHeldOverAGapLightsOneLineCentredInThatGap` — mounted sheet, four one-tag lanes: monday in flight then wednesday in flight; each gap's hover act driven; where the order would change, ONE line, its midY within 1.5 pt of the gap's seat (the row's top edge; the last row's foot for the end zone), 2 pt thick, no wider than the rows; on the dragged lane's own two gaps nothing; the light leaves with the hover; another list's token refused; nothing in flight lights nothing. Prints `VX-1274 LINE`. **RED ON OLD** at its first `#expect` (no gap target stands).
- `aDropWritesTheWholeSetInItsNewOrder` — monday into the end zone ⇒ the stored set is tuesday · wednesday · thursday · monday; a drop on the dragged lane's own gap answers false and writes nothing. **RED ON OLD** at its first `#expect`.
- `theDragsTwinsAreTheRowsMenu` — Move Up / Move Down declared once, `.contextMenu` doors, rendered by both sheets. GREEN on both (declarations are part A).

## VX-1275 — NEW GATHERING LISTS ITS LANES (PROVISIONAL `P-1232-B3-1`)

**The mechanism (traced):** with the chip on, `MintGatheringSheet` drew one `Text(BookLanesCopy.quickPathLine(names))` — the picked tags' leaf names joined by " · " plus " — in the order picked", `.lineLimit(1)` — so past three or four names it was cut at the sheet's edge (her capture: "harbour · husk-tag · sherlock holmes · vx980walk — i…"); and the mint made the lanes in `quickPathTagIDs` order — the rule's term order, which nothing on the sheet could change.

**Built (`84599181f`, the model in `abb0280b1`):** with the chip ON, under the chip, the lanes themselves: one row per lane, a grip and the lane's name (a one-tag lane reads as its tag's leaf name) in its tag's colour (`TagNameText`), two lines then "…" inside its own row, the tag's path on hover; on `ReorderLineList` (`MintGatheringSheet.lanesProbe`) with the same line, chip and right-click twins (Move Up / Move Down, `MintGatheringSheet.contextMenuCapabilities`); the list grows to 240 pt (about nine lanes) and scrolls past it. With the chip OFF nothing is listed (the chip alone). The order lives in the mint model beside the rule — `RuleEditorModel.mintLaneOrder`, `quickPathLanes` (`GatheringLaneEdits.arranged`: her arrangement for the ids still picked, then any picked since, in the order picked), `moveQuickPathLane(from:before:)` / `(at:up:)` — and `mint` makes the lanes in `quickPathLanes` order; the rule's terms keep the order picked; `Domain/RuleGrammar` untouched. P-1151-B5b-2's rule for when "on" holds is unchanged (`lanePerTagOn`). `BookLanesCopy.quickPathLine` is retired.

**PROVISIONAL `P-1232-B3-1` (A-1232-5, for VX-1286):** built — (a) the chip on lists the lanes as reorderable rows (the drag with its line, Move Up / Move Down), the sheet growing to 240 pt of lanes and scrolling past, the chip off listing nothing. Alternatives: (b) the sentence wrapped onto several lines, no reorder (the order stays the order picked); (c) the names as chips that wrap and drag sideways. Within (a), the measures are provisional too: the 240-pt height, two lines before "…".

**The pins (`NewGatheringLanesListTests.swift`, extending the serialized `GatheringRuleGateTests` — `MintGatheringProbe` is one process-wide slot):**
- `theMintedLanesFollowTheListAfterAReorder` — three tags, the chip on through its own press; three rows listed in the order picked; monday into the end zone through the list's own drop act ⇒ `quickPathLanes` tuesday · wednesday · monday; the rule still `.or` in the order picked; Create ⇒ the lanes in the listed order. **RED ON OLD** at its first `#expect` (no row listed).
- `eightTagsLayOutInsideTheSheetAtItsNarrowest(voice:)` — Terminal and Study (the live `ThemeStore`, `withAdoptedTheme`): eight tags, four with long names, the sheet mounted at 480 pt (its `minWidth`); every row's frame inside the sheet's 16-pt padding. Prints `VX-1275 EIGHT`. **RED ON OLD** at its first `#expect`, both arguments.
- `theChipOffListsNothingAndMintsNoLane` — nothing listed before the chip is pressed, nor after on-then-off; Create makes no lane. GREEN on both (a guard).

## VX-1225 — THE MATCH LIST OVER THE PAGE

**Site 1 — the note's masthead (`PostDetailView.swift`; dec11's answer: land it here).** INV-1225's trace and measurement: `.zIndex(1)` (which lifts the masthead — and the field's list hanging below its foot — over the divider and the page) was followed by a DEBUG `.onGeometryChange`; on macOS 27 a geometry read applied outside `.zIndex` drops it (its probe's case C), so in every Debug build the divider and the page drew over the list but its top edge, in Write and in Takes. **Fix (`3a8fb87dd`):** the DEBUG read moves above; `.zIndex(1)` is the outermost modifier, with a comment saying why (a measured mechanism note).

**Site 3 — a book card (`BookView.swift`, the collapsed card).** Traced, a different mechanism from the masthead's: the row's lift is already right since batch 1 — `tagFieldLift` is the OUTERMOST modifier of each row, a direct child of the flat column (`.zIndex` on the small row's `OutlineRunRow`, and on the expanded row after `.outlineAnchor`); no DEBUG modifier sits outside either. But the collapsed card itself was `.background(tokens.card).clipShape(RoundedRectangle(cornerRadius: 10))`: the "+" field is in the card's header, its list hangs 26 pt below the field — past a short card's foot — and the clip cut it at the card's rounded edge, in every build. **Fix (`3a8fb87dd`):** the card's ground is `.background(tokens.card, in: RoundedRectangle(cornerRadius: 10))` — the same drawing, no clip. Checked: nothing else in the card reaches its edge (16 × 13 pt padding; the title's `WingMarquee` clips itself; the excerpt is three lines; the pills wrap inside the header line). One visible change beside the fix, for the walk: the field's own slide-in (`.move(edge: .trailing)`) may now be seen starting past the card's right edge for its 0.18 s, as the masthead's field does.

**Site 2 — the field's transition (`MastheadTagCluster.swift`, `.transition(…)` then `.mastheadGeometryProbe(.field, …)`, a modifier wrapping `onGeometryChange` — INV's case G shape).** The brief: measure before changing. **The measurement (written, not run — QUIET):** `notes/plans/vx-1232/probes/vx1225-trait-probe.swift.txt`, a headless program (no window on screen: ImageRenderer for the z-index cases, a borderless window never ordered in for the transition cases): a custom transition (`AnyTransition.modifier(active:identity:)`) records whether its ACTIVE modifier is ever applied when the view is inserted under `withAnimation` — applied ⇒ the trait reached the container; never ⇒ lost. Cases T0 (control, transition outermost) · T1 (a bare `onGeometryChange` outside) · T2 (a modifier wrapping `onGeometryChange` outside — the field's shape) · T3 (the fix's shape) · T4 (`.onAppear` outside) · T5 (`.padding(0)` outside); and Z0–Z5 for the z-index (INV's C and D re-measured, plus `.onAppear`/`.onChange` outside — TourSpotlight's shape). **Decision rule:** T0 applied and T2 never ⇒ the trait is lost ⇒ the probe moves inside (`.mastheadGeometryProbe` before `.transition`), a DEBUG-only reorder; T2 applied ⇒ left as is and said so; T0 never ⇒ the harness cannot see a transition offscreen ⇒ the question goes to the window as a hosted probe.

**The pins (`TagMatchListOverPageTests.swift`, suite TYPE `TagMatchListOverPageTests`, hosted, `.serialized`)** — INV's pixel read on the real views in the Debug host: six tags ("harbour", "heron", "hike", "hollow", "home", "husk"); the window drawn with the field closed; the field opened (the masthead through `requestTagField()` — ⌘⇧I's road; the card through `BookCardTagsModel.fieldPostID`), "h" typed into the field editor that holds the keyboard; the list's frame from `TagMatchListProbe` (recorded inside the list's offset); the window drawn again; inside the list's LOWER 55 % (inset), the share of pixels that differ from the closed drawing. Claim: ≥ 2 % (the list's ground, border and words); none differing means the page or a card drew over it. Prints `VX-1225 LIST (<host>)`.
- `inANotesMastheadInWriteTheMatchesDrawOverThePage` — **RED ON OLD** (the editor's page drawn over the list: 0 differ).
- `inANotesMastheadInTakesTheMatchesDrawOverTheBoard` — **RED ON OLD** (the board drawn over it).
- `onABookCardTheMatchesDrawOverTheCardsBelow` — a book of four empty notes, tags shown (all tags), the first card's field: **RED ON OLD** (the list cut at the first card's foot; the band is the second and third cards, unchanged).
- A risk said plainly: `cacheDisplay` of a window whose page holds AppKit views (Write's editor) is assumed to draw in the layer tree's order (the masthead suite's pixel reads already rely on it for SwiftUI text). If the Write arm reads 0 on the FIXED tree while Takes reads the list, the snapshot is drawing the AppKit view last, and that arm is a harness fact, not a product one — the walk decides it.

### THE SWEEP — every `.zIndex(` and `.transition(` in `App/Variorum/Variorum` and `App/Variorum/Shared` (27 sites; each read with the modifiers after it in its chain and the view it is returned into)

| Site | Trait | What follows it | Verdict |
|---|---|---|---|
| `Features/Takes/PostDetailView.swift` (the masthead) | zIndex | DEBUG `.onGeometryChange` | **THE SHAPE — FIXED** (`3a8fb87dd`) |
| `Features/Tags/MastheadTagCluster.swift` (the field) | transition | DEBUG `.mastheadGeometryProbe` (wraps `onGeometryChange`) | **THE SHAPE — measured first (4c)** |
| `Features/Shelf/ShelfView.swift` (the Bookcase's "⌘J today · ⌘N new note" hint) | transition (its delayed fade-in) | DEBUG `.onGeometryChange` + `.onDisappear` (VX-409's oracle) | **THE SHAPE — NOT EDITED** (the Bookcase's foot is not a surface this batch names; FOR THE ORCHESTRATOR 1). Debug-only: the hint's fade-in may be lost in Debug |
| `Core/Views/TourSpotlight.swift` (the ring's host) | zIndex(lit ? 1 : 0) | `.onAppear`, `.onDisappear`, `.onChange` ×2 — no geometry read | Not the measured shape; whether `onAppear`/`onChange` keep the trait is the probe's Z3/Z4 (pending). The ring's own `.transition(.opacity)` is outermost (its geometry read is inside) — SAFE |
| `Features/BookView/BookView.swift` (the expanded row; the small note row) | zIndex(tagFieldLift) | nothing (the ForEach element's outermost) | SAFE |
| `Features/BookView/BookView.swift` (the expanded header; the collapsed card's header) | zIndex(1) | nothing (next sibling) | SAFE — the card's clip was the cut (site 3, FIXED) |
| `Features/BookView/BookCardTags.swift` (the card's field) | transition | nothing (the `if` branch's outermost) | SAFE |
| `Features/BookView/BookListPanel.swift` | transition | nothing (its probe is INSIDE, before it) | SAFE |
| `Features/Library/LibraryCatalogView.swift` (the panel) | transition | nothing in the branch (its probes wrap the container outside the `if`) | SAFE |
| `Features/Onboarding/TourOverlay.swift` ×4, `TourOfferCard.swift`, `Core/Views/TourSpotlight.swift` (second), `Core/Views/LibraryInfoPanel.swift` | transition(.opacity) | nothing, or `.animation` (not a geometry read) | SAFE (`MeasuredCard` sits inside the transition at `TourOverlay`'s third site) |
| `Features/Library/SidebarView.swift` ×3 (Wings' ground) | transition(.opacity) | nothing | SAFE (read only) |
| `Core/Views/SideColumn.swift` ×3, `Workspace/ShellSplit.swift` ×2, `RootView.swift`, `Features/TOC/BlocksWorkbenchView.swift` | zIndex(1) on seams / transition on panels | nothing | SAFE (INV named the seams; re-read) |

## NEW USER-FACING WORDS

- **"Variorum list row"** — the new drag type's description in `VariorumInfo.plist` (the system may show it where it names a dragged item's kind; the four existing entries' pattern: "Variorum open note", "Variorum AI activity row", …).
- No new chrome words otherwise. Moved: "Move Up" / "Move Down" (the registry's verbs) now also on a Lanes row's and a New Gathering lane row's right-click; "Drag to put this lane in another place" (the grip's hover) now also on New Gathering's rows; New Gathering's row hover is the tag's own path ("#week/monday" — her words). **Retired:** the quick path's sentence "‹names› — in the order picked" (`BookLanesCopy.quickPathLine`).

## WINDOW PLAN (DRAFT — the build lines, SHAs and totals are PENDING the builds after QUIET OFF)

*(Filled at READY: the trees' SHAs and paths; the old tree's reversals; each leg's array, knobs, `--expect-at-least`, prediction and minutes.)*

**The old tree (A-1232-3's recipe), PENDING:** `git worktree add --detach ../variorum-vx-1232-b3-old <fixed HEAD>`; in it, newest first, `git show 3a8fb87dd -- <PostDetailView.swift> <BookView.swift> | git apply -R` (VX-1225 B), `git show 84599181f -- <MintGatheringSheet.swift> <BookLanes.swift> | git apply -R` (VX-1275 B; the two registry files of that commit are comments only and stay), `git show 027d1b662 -- <BookSettingsSheet.swift> <BookLanes.swift> | git apply -R` (VX-1274 B), and 4c's commit if one lands; every test file and every part-A file kept.

**Legs (draft):** O1 the pins on OLD (`LaneReorderTests GatheringRuleGateTests TagMatchListOverPageTests` — RED exactly in the seven named above: two of `LaneReorderTests`, three of `GatheringRuleGateTests` counting the voice arguments as one test, all three of `TagMatchListOverPageTests`); F1 the same on FIXED (GREEN); F2 the regression set on FIXED — every top-level suite type of the 109 test files that read a changed type (`BookSettingsSheet`, `BookSettingsModel`, `MintGatheringSheet`, `RuleEditorModel`, `GatheringLaneEdits`, `BookLanesCopy`, `ReorderLine…`, `DragTitleChip`, `ChipDragSource`, `TagInlineField`, `PostDetailView(`, `MastheadTagCluster`, `MastheadGeometry`, `BookView(`, `BookCardTagsModel`, …: 181 types, derived mechanically) ∪ batch 2's book set ∪ the wording sweeps (`DeadVocabularyTests VocabularySweepTests CommitVocabularyTests StatusSeamVocabularyTests SnippetsVocabularyTests CopyRegisterPinTests Phase13pCopySweepTests`) ∪ the chrome lints (`ShellChromeTests ChromeLineLimitTests ChromeMenuRowSizeTests NoLiteralColourTests`) ∪ the tag field's (`CaptureTagDoorsTests TagSuggestOrderTests MastheadTagsObservationTests`) ∪ `BookcaseDragFaceTests` ∪ `TutorialWalkTests.swift`'s eleven types and `TutorialCurrencyTests`.

**The regression array (derived, every name checked to be a top-level suite type; 270 types, 1,547 `@Test` declarations; the pins' three suites are their own legs):**

```zsh
reg=(
  ArchivedBooksGroupTests ArchivedMarkTests ArrivalArmsTests AscentDoorTests AscentRoutingTests BindDoorTests
  BlockHistoryCommitsCaptureTests BlockHistoryHostTests BlockHistoryPaneTests BookAnchorTests BookArchiveDeclarationTests
  BookArchiveDoorActTests BookArchivedLineTests BookArrivalsReviewTests BookArrivalsTests BookAscentDeclarationTests
  BookCardHeightStabilityTests BookCardTagsTests BookCarryLiveBlockTests BookCarryTests BookChooserOrderTests
  BookCollectingDoorsTests BookDoorsEverywhereTests BookDropTests BookEditHereRiderTests BookFilterBarTests BookFocusFoldTests
  BookFoldDisclosureTests BookIndexCarryAnchorTests BookIndexCarryBlockTests BookIndexColumnHeightsTests BookIndexEditingTests
  BookIndexLandingTests BookIndexTakesTests BookIndexToOutlineBlockLandingTests BookIndexToOutlineCarryTests BookLanesFacesTests
  BookLeavingRegistryTests BookLeavingSavepointTests BookListAIMarksFaceTests BookListAIMarksHoldTests BookListAIMarksHostTests
  BookListAIMarksMountedTests BookListModeRulesTests BookListMountedTests BookListPanelMountedTests BookListPanelRuleTests
  BookListPanelStateTests BookListPanelWidthTests BookListRowsTests BookListSelectionTests BookListTagsSwitchPlaceTests
  BookListTitleClickTests BookMastheadFitsItsColumnTests BookMastheadModeRowMountedTests BookMastheadModeRowRuleTests
  BookMastheadMountedTests BookMastheadRowHeightTests BookMastheadSourceTests BookMastheadStableWidthsTests BookMintArrivalTests
  BookMintLandingTests BookNamePerWingDoorTests BookNavigatorFollowTests BookNavigatorViewedPairTests BookNoteBoxOpenDoorTests
  BookNoteStepTests BookNoteTitleMenuTests BookOpenDoorMountTests BookOpenDoorRuleTests BookOpenDoorShellTests
  BookOraclesOwnershipTests BookOrderConversionTests BookOrderDialNamesTests BookOrderDialSavesTests BookOutlineCostTests
  BookOutlineFacesTests BookOutlineLandingTests BookOutlineRowsTests BookOutlineTravelTests BookOutlineViewedTests
  BookPageKeepHomeTests BookPanelActingTests BookPanelBrainTests BookPanelDeclarationTests BookPanelDragGateTests
  BookPanelMCPMarksTests BookPinBoundaryTests BookPinRegistryTests BookPinStoreTests BookPlaceMemoryTests BookReadMintTests
  BookRedesignMountTests BookRenameRepaintTests BookSettingsArchiveRowTests BookSettingsSheetTests BookStateDoorsTests
  BookStructureModelTests BookTagChordTests BookTagsSwitchHostsTests BookTagsSwitchPlaceTests BookTagsSwitchTests
  BookViewDropGateTests BookViewTests BookWindowRoadTests BookcaseDragFaceTests BookcasePlacingGripTests CalloutEmojiPickerTests
  CalloutSwatchTests CalmPageHoverTests CapabilityRegistryTests CaptureTagDoorsTests ChapterDropLineTests ChromeLineLimitTests
  ChromeMenuRowSizeTests ComesBackReceiptTests CommentPanelDoorsTests CommitVocabularyTests CommitsFaceDoorsTests
  CompareAnchorWholeTests CompareLeavingSavepointTests CompareLensesAlignmentTests CompareOnePlacementTests ContextBarDoorsTests
  ContextBarTests CopyRegisterPinTests CurrentBlockContinuityTests DeadVocabularyTests DebugOracleOwnershipTests
  DebugOracleScopingTests DebugOracleSingletonWindowTests DebugOracleTwoWindowTests DivergeDoorTests DocumentImportDoorTests
  DragTypeDeclarationTests DuplicateBookNameDoorTests DuplicateDoorsTests EmptyLaneDropTests ForwardDestinationTests
  GatheringRuleGateTests HelperCurrencyTests IndexClickCaretTests IndexLandingCaretTests IndexTierMetricsTests
  InlineEditorWidthReflowTests JournalBooksTests JournalPrivateFaceTests LaneDropLineTests LaneEditFacesTests LaneMintFacesTests
  LaneMoveFacesTests LanePlusFlashTests LaneTagsSwitchTests LibraryPanelHostTests LibraryPreviewBrainTests LibraryTagFaceTests
  LineageFaceDoorsTests ListLaneRowDropTests MCPAskAndReceiptTests MCPPrivateRowVisibilityTests MCPShareFacesTests
  MarginHoverCommentTests MastheadLayoutTests MastheadStampTests MastheadTagDoorTests MastheadTagsObservationTests
  MembershipChoiceTests MintArrivalScrollTests ModeSwitchCarryTests ModeSwitchFeelTests ModesSherlockMeasureTests
  MultiBookEditNoteRuleTests MultiBookEditNoteTriggerTests NavigatorReadRowsTests NewBookSheetTests NewNoteInBookTests
  NoLiteralColourTests NoteBoxCompositionTests NoteBoxGeometryTests NoteBoxSlotTests NoteOpenLandingTests
  NoteTagDeclarationTests NoteVersionsPaneTests OpenListDragFaceTests OpenListDragMountTests OpenListDropDoorTests
  OpenListDropRuleTests OutflowChooserTests OutlineCollapseFaceTests OutlineExpandPageTests OutlineLandingTeardownTests
  OutlinePlaceKeepingTests OutlineRoomTests OutlineWritingSurfaceTests OwnershipBadgeTests PageDomainTests PagePaginatorTests
  PagedAnchorReportTests PagedReadViewTests PaneBookBlurTests PaneFocusCatcherTests PaneHeldModeTests PaneLayoutTests
  PaneLineMetricsScopeTests PaneMountTests PaneSplitDoorTests PaneSplitModelTests PaneUnmountTests Phase13pCopySweepTests
  PostDetailModeMemoryTests PostDetailRoutingTests ReadingFlowEstimateMeasureTests ReadingFlowEstimateTests
  RestoreLandingRewriteHopTests RestoreLandingTests RuleEditorMakeTagTests RuleEditorTests ScrubAndOutlineTests
  SearchPickerBrainTests SharedMarkDoorTests ShellChromeTests ShortcutCatalogTests SideColumnTests SidebarNoteBoxDoorFacesTests
  SidebarNoteBoxTakesCellClickTests SidebarRowLeadsTests SidebarSmokeTests SnippetsVocabularyTests SpreadBookViewTests
  StatusSeamVocabularyTests TagChipFitTests TagColorDoorTests TagColorFacesTests TagPathHeadingIdentityTests
  TagSuggestOrderTests TimelineAndReadingsTests TitleQuickfillTests TourClosingCardTests TourEndCardAsideGateTests
  TourEndCardTests TourEngineTests TourEntryTests TourPoolTuckTests TourScriptTests TourSpotlightTests TrashPoolHonestyTests
  TrashSurfaceTests TrayPanelMoveTests TutorialBookShapeTests TutorialCurrencyTests TutorialDeletionActsTests TutorialDoorTests
  TutorialFannedMatrixTests TutorialLibraryActsTests TutorialLookingActsTests TutorialPrivacyChapterTests
  TutorialStructureActsTests TutorialTakesActsTests TutorialWherePlacesActsTests TutorialWritingActsTests VX1134TagNameInkTests
  VX1136SuggestionInkTests VX351BookBoxStampsTests VX351HoverWordsTests VX351SpeakerHoverCompositionTests VX351StampGapsTests
  VersionDoorsTests VocabularySweepTests WingBookMoveDoorTests WingContentsArchivedWordsTests WingDestinationsDeadWingTests
  WriteTakesPanelTests
)
reg=(${reg/#/-only-testing:VariorumTests/})
```

## THE WALK CHECKLIST (for the look on the Debug app; written for a driver who has never seen this code)

**The rules are THE LOOK's** (the plan, binding). The app: FIXED `App/Variorum/DerivedData/vx1232-b3/Build/Products/Debug/Variorum.app` (every row); OLD `…/vx1232-b3-old/…` for the optional before-rows. Captures only under `App/Variorum/DerivedData/vx1232-b3-screens/`. `words-guard` before any capture that could include Settings. A drag, every time: the press at the row's centre (read from a still first), small steps with waits, a capture WHILE HELD over each target, then the release and a capture after.

| Row | Dressing | The gesture | What the captures must let the orchestrator read |
|---|---|---|---|
| **S1** — Gathering Settings ▸ Lanes, the drag | "this week" (five lanes) — its Gathering Settings (the book's masthead gear, or its Bookcase row's Book Settings…) | (a) lane 1's row (its grip or its name) held over lane 4's row; (b) held over lane 2's row (its own next row); (c) held under the last lane (the end zone, just under its row); then dropped there; a capture mid-drag showing the drag's image | (a) a 2-pt line centred in the gap ABOVE lane 4, nothing else lit; (b) NOTHING lit; (c) a line just under the last lane; after the drop the lane stands last; the image is a small chip of the lane's name at the pointer, not the row |
| **S2** — the twins | as S1 | right-click the first lane's row; then the last's; then a middle one — choose Move Down | the first lane's menu offers Move Down only, the last's Move Up only, a middle one both; Move Down moves it one place |
| **S1t** — Terminal voice | as S1 | S1(a) held, in Terminal (⌘K "Use Terminal Voice"), then Study restored | the same line in Terminal |
| **N1** — New Gathering, two tags | the Bookcase's "Create Gathering…" (the New Book sheet's gathering door) | pick two tags in the rule; press "a lane for each tag: off" | the chip reads on; two rows under it, the order picked, no sentence |
| **N2** — four tags | as N1 | four tags, one long name among them (e.g. "sherlock holmes"); the chip on; drag the first lane's row under the last (held, then dropped) | every name whole in its row (a long one wraps or ends "…" inside the row), nothing past the sheet's side; held: a line under the last row; after: the first lane stands last |
| **N3** — eight tags | as N1 | eight tags; the chip on; scroll the lanes list if it scrolls | the rows inside the sheet; the list scrolls past about nine rows (eight may fit) |
| **N4** — Create, then the order | after N2's drag | Create; open the new gathering's Gathering Settings | its Lanes in the order the list showed |
| **N1t** — Terminal voice | as N2 | N2's list in Terminal, then Study restored | the same rows in Terminal |
| **F1** — the tag field in a note's header, Write | any note (one with no tags keeps the field open) | press the masthead's ＃; type one letter that matches several tags (the INV walk used "h") | the whole list of matches drawn OVER the divider and the page (the OLD app shows only its top edge) |
| **F2** — the same in Takes | as F1, ⌘2 | as F1 | the same, over the board |
| **F3** — a book card | a book or gathering whose Outline shows tags (the masthead's tags switch on "all tags"); a card with cards under it | press a card's "+"; type the letter | the list drawn over the card's foot and the cards below, not cut at the card's edge |
| **F1o / F3o** — optional, OLD | as F1 / F3 | as F1 / F3 on the OLD app | the before: the list cut |

## FOR THE ORCHESTRATOR

1. **A third site of VX-1225's shape, not edited:** `Features/Shelf/ShelfView.swift`, the Bookcase foot's "⌘J today · ⌘N new note" hint — `.transition(.asymmetric(insertion: .opacity…))` then a DEBUG `.onGeometryChange` (VX-409's oracle). Debug-only, and only its delayed fade-in at stake. The Bookcase foot is not a surface this batch names; a one-line move if you rule it in (here, batch 5, or a ticket), after 4c's measurement says whether a transition is lost the same way.
2. **The reorder targets are whole rows naming the gap BEFORE them** (the brief's road — R19's chapters, an end zone). The Open list (VX-424) later moved to row HALVES (upper half: before; lower half: after), which lights the nearest gap; that would be the refinement if her walk finds a row's lower half lighting the gap above it odd. Not built; a line for VX-1286 if it shows.
3. **A string payload retired:** the old lane drag's `"book-lane:N"` `String` is replaced by a declared custom type (`io.lduarte.variorum.reorder-row`, one new `UTExportedTypeDeclarations` entry). The book page's own note drags still carry `String` payloads (`postDragPayload`) — batch 4's inventory may want the same look at whether a text field takes them.
4. **Canon (the closeout's):** SurfaceContracts "Lanes in a gathering" — "the ordered rows … drag to reorder" becomes the lit line in the gap and the end zone, with Move Up / Move Down on each row's right-click; the New Gathering quick path's "in the order picked" becomes the listed, reorderable lanes (P-1232-B3-1), the chip off listing nothing.
5. **Builds:** the fixed tree is `DerivedData/vx1232-b3` (packages cloned from `vx1232-b2f`, `workspace-state.json` repointed; no build database cloned). Nothing has compiled; the first build after QUIET OFF will surface whatever the uncompiled pieces need (each fix its own commit).
