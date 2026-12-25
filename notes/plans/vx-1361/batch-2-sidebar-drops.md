# VX-1361 BATCH 2 — the sidebar's drops light where they act and say what they did (VX-1337's import and Open-list halves · VX-1338)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 2 BRIEF", with the orchestrator's call O-1361-1 (the import door's file road). Nothing here is canon; what canon or another batch should take from it is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no hosted run, no stage claim, no app launch by this session. Every hosted RED and GREEN is PREDICTED, PENDING the window; nothing is walked. What a dropped file is to the app was measured in off-screen programs, NOT yet seen in the app. Why a driven drag of an Open row moves nothing is not explained; what is shown is that the row's drop lands when AppKit hands it over.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: the brief's records, SurfaceContracts (The app, The Library, Doors), the VX-283 and VX-439 records' drag parts. *The VX-283 record has no FOR A LATER READER section; its U2b, U2c, U2d and the main-build control were read instead* | DONE |
| 1 | The traces, and four probes kept as text | DONE |
| 2 | The seam, kept on the old tree (an oracle nothing draws into) | DONE (`b5556f2aa`) |
| 3 | The pins | WRITTEN, COMPILED (`0c1ab0ae5`, `73710fcf7`, `6af2a9a2c`). The source pin RUN HEADLESS (two reads on the old tree, none on the fixed); the rest PENDING the window |
| 4 | The fix: the light and the words (`b30183d4f`); the text file (`7ac144f08`); the light dark over what the door would only refuse (`ac7803911`) | DONE |
| 5 | The Open list: the trace and its verdict | DONE — **no fault found**; a hand check is owed |
| 6 | Both trees built; the WINDOW PLAN exact | DONE — **READY** (this commit) |
| 7 | The window: O1, F1, F2 | PENDING the orchestrator's GO |
| 8 | The walk (the checklist below) | PENDING its driver |

## INCIDENT I-1361-1 — a system prompt on the Pro's screen, caused by this session

At 00:01:06 on 2026-12-24 this session ran `lldb` on a throwaway program of its own, to read how AppKit picks a drag's target, taking it for a headless read. Developer mode is off on this Mac, so macOS raised the "Developer Tools Access" password prompt (SecurityAgent, pid 82907) while `p-compare` held the stage for a walk. The session ended its own `debugserver` (pid 82900) about two minutes later; the prompt stayed. It clicked and typed nothing, and left the system process alone. It told the orchestrator at once; the stage holder cancelled the prompt, with nothing approved, and the screen was clear at 00:07:37. The pids of `lldb` and of the throwaway program were not recorded; a search by name and path at 00:06:08 found neither. No debugger ran again.

## THE TRACES

**1. The import acts with nothing lit (VX-1337).** The column's `onDrop` was handed `isTargeted: nil`, so nothing in the app heard that a drag was held over it.

**2. "Imported 1 note." never leaves (VX-1338).** The words were `ImportModel.lastReport`, drawn by the column's own foot. The next import overwrites that property and nothing clears it; no clock runs on it. The status seam, which has the clock, was never told. (`ImportModel`'s own comment said the door spoke through the seam. It did not.)

**3. A text file dropped from Finder imports nothing (found here; the fix is the orchestrator's call O-1361-1).** A target that takes `[.fileURL, .plainText]` is handed a `.md` or a `.txt` as its CONTENT type (`net.daringfireball.markdown`, `public.plain-text`), with no `public.file-url`; the item it loads is an `NSURL`. The import saw plain text, read the item as words, knew only data and strings, and got nil: no note, no words. A picture or a folder arrives as a file URL and was skipped by name. The older pins missed it because they hand the door `public.file-url` themselves. Probe: `probes/dropped-file-provider.swift.txt`. It fits what VX-1232's walk saw on Snippets' dashed zone, which shares this read (rows I3 and I3b: a real `.md`, nothing made, nothing said), so it is very likely VX-1358's mechanism.

**4. The Open list's reorder: no fault found.** What was read and measured:
- *The app's half works.* The real `OpenListDrag.swift` and `SidebarLayout.swift`, mounted off screen in the sidebar's shape: AppKit names the row's own half as the drag's target, at rest and in flight; the half takes the row's token; the line lights in its gap; the release moves the row, with the settle (`probes/open-list-drops.swift.txt`). F1 repeats this on the real column.
- *Her hand has landed it.* VX-376 closed on her word of 2026-10-18, "it works great". The half-row rule came after it (VX-424), and its own hand check has no answer on record.
- *The three driven misses stay unexplained.* VX-375 says no driven drag reaches a sidebar drop. That is too wide: VX-1232's walk landed two imports on the sidebar's column (E1, E5). What has never been reached by a driven drag is a ROW's drop there, on main's older code too.
- *Not ruled out:* that the system does not offer a real drag to those rows. Nothing off screen can start a drag session, so only a hand can say.
- **The hand check:** drag an Open row down one slot, up one slot, and into the room under the last row. Each should show a thin line where it will land, and land there. If a line shows and the row does not move, or no line shows at all, it is a fault, and which of the two it is says where to look.

**5. A Pool row held over the sidebar lights nothing:** that is the honest face. No sidebar target takes a note's row, and the column refuses its type. The pin is `noDragThatBeginsInTheAppLightsTheColumn`. Nothing was built.

**Met on the way: a SwiftUI drop CAN be driven in a hosted test.** On macOS 27.0.1 every SwiftUI drop target is an AppKit view of its own, registered for `public.data` whatever it takes, and AppKit's four public destination steps drive it (`probes/swiftui-drop-views.swift.txt`). `VariorumTests/SwiftUIDropDrive.swift` does it. It cannot start a drag, and it does not show that the system offers one.

## WHAT WAS BUILT (one pointer per piece)

- **The light** — `Features/Import/PlainImportDrop.swift`, the column's drop as a delegate, and `Core/Views/ImportDropOutline.swift`, the Bookcase's outline moved to the shared home at its second user (`ShelfView` draws it from there, unchanged).
- **The words** — `ImportModel.handleDrop(_:into:saying:)` hands each gesture's outcome, once, to the door; `SidebarView` says it on the status seam. The foot keeps only the library model's own error, which is not the import's.
- **The text file** — `ImportModel.loadPlainText` tells words from a file, and a file goes down the plain file road that was already there. The Snippets area's two drops share it and say nothing yet (batch 3).
- **A stale error, met on the way** — `importFiles` clears the last error before it reads, so a drop of nothing but skipped files no longer answers with the previous drop's error.
- **What a Variorum document dropped on the sidebar does now:** it becomes one plain note named for the file, with its title and tag tokens and its Alternates lines left in the text as typed; before, it imported nothing. Reading it as a document is VX-118, not added.
- **Not touched:** `DocumentImporter.swift`, `OpenListDrag.swift`, `Shared/`, `Sources/`, the editor.

## THE PINS (`SidebarImportDropTests` unless named)

| Test | On the OLD tree | On the fixed tree |
|---|---|---|
| `theColumnLightsWhileADropThereWouldImport` (a file, words) | RED (2): the drop would act, nothing is drawn | GREEN, PENDING |
| `whatLandedIsAReceiptOnTheSeamAndNothingStaysInTheFoot` | RED (4): the seam hears nothing; the column's picture differs from the one before the drop, then and later | GREEN, PENDING |
| `whatDidNotLandIsARefusalOnTheSeam` (a picture, blank words) | RED (6): no refusal on the toast; the foot draws the words | GREEN, PENDING |
| `aTextFileDroppedOnTheColumnBecomesANote` (`.md`, `.txt`, real files on a pasteboard) | RED (6): no note, no words, nothing said | GREEN, PENDING |
| `aTextFileDroppedInSnippetsBecomesASnippet` (the listing and the dashed zone) | RED (2): no snippet from either | GREEN, PENDING |
| `theColumnReadsNoneOfTheImportsWords` | RED (1), **RUN HEADLESS**: two reads | GREEN, run headless |
| `noDragThatBeginsInTheAppLightsTheColumn`, `aFileTheDoorOnlySkipsLightsNothing` | GREEN (guards) | GREEN, PENDING |
| `OpenListDragMountTests.aRowReleasedOnAnotherRowsHalfLandsThroughAppKitsSteps` | GREEN (a guard: item 4's evidence on the real column) | GREEN, PENDING |

Edited, nothing loosened: `DragPayloadTests`' entry for the sidebar names `PlainImportDrop.types` (the same two types), and its token list is readable by the other suite; two comments that said a SwiftUI drop cannot be driven are corrected.

## PROVISIONALS

- **P-1361-B2-1 — where the import's receipt shows.** Built: the status seam, so it shows where every receipt does, the bottom bar of the page on screen, under her receipt style. By reading, some pages have no such line (Snippets; a note's Read, Compare and Blocks), so under the quiet style a drop made while one of them shows says nothing she can see; the old foot showed on every page. A refusal always toasts. Alternatives: the sidebar's foot keeps its own line and it fades after six seconds; or the foot draws the seam's line only while the page has none.
- **P-1361-B2-2 — what lights for each thing held.** Lit: a `.md`, a `.txt`, words. Dark: a picture, a folder, a web page or a PDF, which the drop still takes and refuses by name (so the pointer keeps its "+"). Lit and then refused, because the hold does not tell: a source file (plain text by type, not one of the door's extensions) and an empty text file. Alternative: refuse the dark ones during the hold, with no "+" and no words.
- **P-1361-B2-3 — a drop that half lands** ("Imported 2 notes. Skipped: Photo.png (not plain text).") is a receipt, by the rule already in the code: under quiet it is one line, whole on hover, and under off it is not shown. Alternative: any skip speaks as a refusal, so it is always seen.
- **P-1361-B2-4 — a drop that gave nothing to read** now says "nothing to import", the door's existing words, where it said nothing. The words are lower case and unpunctuated, as they were.

## FOR THE ORCHESTRATOR

**Corrected by the ladder, round 1** (`ladder-round-1.md`, finding 1): item 3 is answered for the Open list. Its drops (trace 4 names them "at rest and in flight") stand only while a row of the list is in flight, so a file or words over the list are the column's import; the AI section's rows still swallow them.

1. **Two rows for batch 1's walk, on its own build (which has no fix), to see trace 3 in the app.** Make a file `b2-import.md` holding one line.
   - *Sidebar:* the file from Finder held over the sidebar's empty area, dropped; then the Library's top rows and the sidebar's foot. Predicted: a "+", nothing lit, NO new note, NO line in the foot.
   - *Snippets:* the same file on the dashed zone. Predicted: no snippet and no line, as VX-1232's I3 saw.
   - If a note or a snippet does appear, trace 3 is wrong for a real Finder drag: say so before this batch's window.
2. **For batch 3 (VX-1358):** its file half is done here. What is left is that both Snippets drops still say nothing and light nothing. `handleDrop`'s `saying:` and `PlainImportDrop` are there to use; the area has no quiet line of its own, so its receipt needs a place.
3. **Row C6b of batch 1's walk** (a file on a Bookcase book row): the row's drop target stands in front of the board's and refuses files. Whether AppKit then asks the board is not known. The same question holds for a file over an Open row here (walk row S7).
4. **For batch 5 (VX-1362):** `ImportModel` has two raw-error arms (`importFiles`' catch, `describeImportError`'s default). They reach a toast now, where they reached the foot.
5. **VX-1354:** a Lenses or Compare grip still carries plain text, so held over the sidebar it lights, and dropped it makes a note of its token.
6. **Canon, for the closeout:** SurfaceContracts, The app (the sidebar): the import's light and its words; Doors: a text file or words dropped on the sidebar become plain notes in the standing wing.

## WINDOW PLAN (every leg `test-without-building` on prebuilt trees)

**1. The products.**
- **FIXED** — the code of `ac7803911` (every later commit is `notes/` only: `git diff --stat ac7803911 HEAD -- ':(exclude)notes'` prints nothing), in `App/Variorum/DerivedData/vx1361-b2`. `bft-b2-fixed-5`: `** TEST BUILD SUCCEEDED **`, exit 0. The app is `io.lduarte.Variorum.debug`, its signature verifies.
- **OLD** — `~/dev/variorum-vx-1361-b2-old`, a throwaway worktree detached at `8880968e7` with the three fix commits' PRODUCT files reversed (`git diff 73710fcf7 8880968e7 -- App/Variorum/Variorum | git apply -R`; its product files now equal `73710fcf7`'s, and its tests equal this tree's). Its DerivedData is `App/Variorum/DerivedData/vx1361-b2-old` in THIS worktree. `bft-b2-old-2`: `** TEST BUILD SUCCEEDED **`, exit 0.
- **After the window:** `git worktree remove --force ~/dev/variorum-vx-1361-b2-old`; not before, since the source pin reads its own tree.

**2. The commands** (zsh, from `~/dev/variorum-vx-1361/App/Variorum`):

```zsh
X=DerivedData/vx1361-b2/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
XO=DerivedData/vx1361-b2-old/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
old=(SidebarImportDropTests OpenListDragMountTests ImportFacesTests PoolDragTests)
pins=($old DragPayloadTests)
old=(${old/#/-only-testing:VariorumTests/}); pins=(${pins/#/-only-testing:VariorumTests/})
reg=(
  ArchivedBooksGroupTests ArchivedMarkTests BindDoorTests BlockHistoryPaneTests BlockTagSheetVoiceTests
  BookArchiveDeclarationTests BookArchiveDoorActTests BookCarryLiveBlockTests BookCollectingDoorsTests
  BookDeleteAndDuplicateTests BookDoorsEverywhereTests BookFootDoorsTests BookIndexCarryAnchorTests
  BookIndexCarryBlockTests BookIndexTakesTests BookIndexToOutlineBlockLandingTests BookIndexToOutlineCarryTests
  BookNoteBoxOpenDoorTests BookNoteTitleMenuTests BookRowMenuTests BookSettingsArchiveRowTests BookcaseCensusMenuTests
  BookcaseCensusOverlayTests BookcaseDragFaceTests BookcaseGatheringCountTests BookcaseHintYieldsTests
  BookcaseMastheadPopoverTests BookcaseOutsideWriteTests BookcaseQuickEntryPlacementTests BookcaseRowFreezeTests
  CRLFImportDoorTests CapabilityRegistryTests ComesBackReceiptTests CommitVocabularyTests ConfirmationsSettingTests
  CopyRegisterPinTests CreationTargetTests DeadVocabularyTests DebugOracleOwnershipTests DebugOracleScopingTests
  DebugOracleTwoWindowTests DocumentImportDoorTests DragTypeDeclarationTests DuplicateDoorsTests
  GatheringKindWordTests IAAndTrashShapeTests IconTooltipTests IndependentWorkspaceTests LeftWindowsCoverageTests
  MCPSharedRowsRulesTests MCPTrailDoorTests MCPTrailFoldTests MCPTrailHandDoorTests MCPTrailHandModelTests
  MCPTrailModelTests MembershipChoiceTests NewBookSheetTests NoLiteralColourTests NoteBoxCompositionTests
  NoteBoxGeometryTests NoteBoxSlotTests NoteDeleteConfirmEdgeTests NoteDeletionActTests NoteDeletionDeclarationTests
  NoteDeletionNavigateAwayTests NoteExportTests NoteOnlyWindowTests OneTimeCodeAutoFillTests OpenListCloseDoorTests
  OpenListCloseShellTests OpenListDragFaceTests OpenListDropDoorTests OpenListDropRuleTests OpenListHeightTests
  OpenListLandingTests OpenListLayoutMountTests OpenListRowCloseDoorTests OpenListStarredFilterTests
  OpenListWingRenameTests PaneMountWindowTests Phase13pCopySweepTests PostDetailModeMemoryTests PostDetailRoutingTests
  PrivateMarkFaceTests QuickEntryWingLabelTests SharedMarkDoorTests ShellChromeTests SidebarLayoutTests
  SidebarNoteBoxDoorFacesTests SidebarNoteBoxTakesCellClickTests SidebarNoteRowMenuTests SidebarRowLeadsTests
  SidebarSearchFieldPlaceTests SidebarSearchFieldRuleTests SidebarSearchFieldShellTests SidebarSectionFollowTests
  SidebarSectionWindowMountTests SidebarSectionWindowRuleTests SidebarSmokeTests SidebarTransitionBeatTests
  SnippetOpenTargetTests SnippetTagDoorTests SnippetsLandingTests SnippetsVocabularyTests StarActingTests
  StarDeclarationTests StarTargetingTests StarredScrollLayoutTests StarredScrollMountTests StatusCenterTests
  StatusSeamVocabularyTests StatusToastCardsBandTests StatusToastEmptyBandRuleTests TourOfferCardTests
  TutorialCurrencyTests TutorialMCPChapterTests TwoWindowMountTests VM61MacStatusSeamPinTests VX1134TagNameInkTests
  VocabularySweepTests WindowRegistryTests WindowUnmountTests WingActAcrossWindowsTests WingBookMoveDoorTests
  WingChordsAndLabelDoorTests WingContentsArchivedWordsTests WingDeliberateLandingTests WingPaletteDoorsTests
  WingSwitcherChordTests WingSwitcherTests WordsBandSurfaceTests WorkspaceCloseActTests WriteTakesPanelTests
)
reg=(${reg/#/-only-testing:VariorumTests/})
# ../../Tools/hosted-run --targeted --evidence DerivedData/vx1361-b2-w/<leg> --expect-at-least <N> \
#   -- xcodebuild test-without-building -xctestrun "$X|$XO" -destination 'platform=macOS' "${sel[@]}"
```

`reg` is every top-level suite of a test file that names a changed file's type, plus the status seam's and the vocabulary suites, the literal-colour pin and the window-teardown coverage, minus `pins`. **Left out, each skipping whole by its own knob:** `LibraryListFaceRigTests` (5 tests), `MCPAsksWaitCaptureTests` (1), `MCPShareFacesCaptureTests` (1), `NoteExportMenuGateTests` (1). Two tests inside `SidebarSectionWindowMountTests` skip by a knob, so the floor is two under the count.

**3. The legs** (normal host; none takes the front; no knobs):

| Leg | Products · selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1** — the pins RED ON OLD | `XO` · `old` · 27 | "✘ Test run with 27 tests in 4 suites failed … with 21 issues". **Exactly these 6 fail**, all in `SidebarImportDropTests`: `theColumnLightsWhileADropThereWouldImport` (2) · `whatLandedIsAReceiptOnTheSeamAndNothingStaysInTheFoot` (4) · `whatDidNotLandIsARefusalOnTheSeam` (6) · `aTextFileDroppedOnTheColumnBecomesANote` (6) · `aTextFileDroppedInSnippetsBecomesASnippet` (2) · `theColumnReadsNoneOfTheImportsWords` (1). The other 21 pass. `DragPayloadTests` is not in this leg: its list names the new call. **A pin green here is HOLLOW: recorded, never "fixed"** | ≈ 1.5 |
| **F1** — the pins GREEN ON FIXED | `X` · `pins` · 34 | "✔ Test run with 34 tests in 5 suites passed". Item 4's verdict rests on `aRowReleasedOnAnotherRowsHalfLandsThroughAppKitsSteps` here: red would be a product fault, traced | ≈ 1.5 |
| **F2** — every suite that mounts or reads a changed face | `X` · `reg` · 841 | "✔ Test run with 843 tests in 133 suites passed", 2 skipped, no failure | ≈ 9 |

**≈ 12 minutes of legs, ≈ 15 with the checks.** These pins drive drops by a road no hosted run has used before. If a pin fails on BOTH trees in the same place, suspect the driver first (`SwiftUIDropDrive`), and say so.

## THE WALK CHECKLIST (THE LOOK's rules; the app is `App/Variorum/DerivedData/vx1361-b2/Build/Products/Debug/Variorum.app`; captures under `App/Variorum/DerivedData/vx1361-b2-screens/`, named for the row)

**Dressing.** One window on the Library, List. In Finder, a folder of throwaway files: `b2-import.md` and `b2-import.txt` (one line each), `b2-photo.png`, a folder `b2-folder`. A TextEdit document holding "words from TextEdit". A second window for S5. A held still for each row, one 0.3 s after the release, one settled, one 8 s after the release. S1 and S2 in BOTH voices; the rest in the store's own. **Seeing the light needs a real drag; no pin proves the system offers one.**

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| S1 | eligible: a file | `b2-import.md` held over the sidebar's empty area (under its lists) → dropped; then the same with `b2-import.txt` | held: an accent outline around the whole sidebar column; dropped: it goes; ONE note "b2-import" holding the file's line; "Imported 1 note." on the page's own message line, never in the sidebar's foot; at 8 s, gone. **The file is read from Finder under the app's sandbox, which no pin covers** |
| S2 | eligible: words | the TextEdit line, the same | as S1; the note's text is the line |
| S3 | refused | `b2-photo.png`, then `b2-folder`, held → dropped | nothing lit (the "+" stays); a toast "Skipped: … (not plain text)."; no note; the toast goes |
| S4 | cancelled | `b2-import.md` held (lit), then Esc; again, held, then released over Finder | the outline goes each time; no note; a click and a keystroke still work |
| S5 | self and unrelated, all dark | a Library note's row, a Pool row, a book's row from the Bookcase and an Open row, each held over the sidebar's empty area → released | nothing lit, no "+", nothing made |
| S6 | undo | after S1's drop, ⌥⌘Z | the note goes; "Undid…" |
| S7 | over a row | `b2-import.md` held over an Open row, then over the AI section if it shows → dropped on the Open row | say what lights and what lands. Lit must mean it lands; dark must mean it does not. Not predicted |
| S8 | the receipt's place | S2's drop again with Snippets showing, then with a note in Read | say whether any line shows (P-1361-B2-1: predicted none, and the note is made) |
| S9 | the Open list | an Open row dragged to another slot, down one and up one | reported as DRIVEN or NOT DRIVABLE, never as a pass; the hand check in trace 4 is what settles it |
| S10 | Snippets, the shared read | `b2-import.md` on the dashed zone, then on the listing | one snippet from each; still nothing said and nothing lit (batch 3) |
| S11 | the Bookcase's own light | `b2-import.md` held over bare board → Esc | its outline as before (the drawing moved files) |

Put back: every note and snippet made, through the app's own doors. **Minutes:** setup 5 · S1–S4 10 · S5–S11 12 ≈ **27**. Order of worth: S1, S2, S3, S4, S5, S7, S10, S8, S6, S9, S11.
