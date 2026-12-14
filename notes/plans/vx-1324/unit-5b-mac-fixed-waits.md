# VX-1324 UNIT 5, SESSION 5b — the Mac's other fixed waits, measured first; and the idle-commit sweep mark (VX-1266; VX-1320's remainder, F-1324-3)

**NOT DONE (first line, kept current — RULED A-1324-26; THIS SESSION RETURNED AT ITS CONTEXT LINE BEFORE BUILDING ROWS A AND B: their plan is THE BUILD TO A-1324-26, below):** no wait is converted (PIECE 3's table waits for the ruling); piece 1 is built and COMPILED but has NOT run hosted (its pins, the 15 suites' guard and the Debug domain's 0-keys reading are PENDING the window); rows C–I of the levers table are not fully traced (said per row); `notes/TEXTKIT2_NOTES.md` is not read (owed before rows E and G); no product set is kept.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 5 BRIEF, SESSION 5b; its BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), A-1324-1…23 (A-1324-5: no app code; A-1324-4: the fence), F-1324-3, the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**THE QUIET RULE:** immediately before any `xcodebuild`, `swift build` or `swift test`, `[[ -e App/Variorum/DerivedData/vx1324-QUIET ]]` is checked in this worktree; if it exists nothing starts. The flag is the orchestrator's alone.

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none. **Products:** none built yet (mine go to `App/Variorum/DerivedData/vx1324-u5b-…`, one set at a time).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; VX-1260's H-1…H-5; `HostedEventWait.swift`; `vx-1261/unit-1-profile.md`; `vx-1261/unit-3-slow-classes.md` L2 whole; session 5a's record; `KeptDefaults.swift`, `KeptDefaultsTests.swift`) | DONE. `TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings and §4 are owed before any pane- or editor-mounting suite is touched (PIECE 4, after the ruling) |
| F | The fence (A-1324-4), before the first edit of each file and before the final commit | DONE for piece 1 and the table — below; re-run before any piece-4 edit |
| 1 | The idle-commit mark (F-1324-3): trace, the put-back trait on the suites that compose the app's services, the guard at the composition, the pin | IN-PROGRESS — **COMPILED (MEASURED):** `xcodebuild build-for-testing` (scheme `Variorum`, `platform=macOS`, Debug) at `5e03bd4d2` (its App code = `d0c6829d7`'s: `git diff d0c6829d7 5e03bd4d2 -- App Sources Package.swift` empty) into `DerivedData/vx1324-u5b-after`, 23:49:58 → `** TEST BUILD SUCCEEDED **` 23:59:13 (load 31–40 at the start, other efforts' work beside it); no warning on a line this session wrote (four in touched files, each on an older `try` line); log `DerivedData/vx1324-u5b-after-build1.log`. The product set (3.3 GB) DELETED at the orchestrator's word: piece 1's hosted leg rides the window after the ruling, on the final products. **PENDING:** the hosted leg (the pins and the 14 suites green, the guard silent, the Debug domain 0 keys changed); the record's PIECE 1 section. Earlier: **WRITTEN (PAUSED 2026-12-13 23:4x at the orchestrator's word).** Built in the tree: `KeptIdleSweepMarks.swift` (the trait `.keptIdleSweepMarks` — 5a's `KeptDefaults(appKeys:)` naming both variants' marks, a task-local scope flag, one hop through the main actor before the put-back; no line of 5a's files changed) and `KeptIdleSweepMarksTests.swift` (four pins: the keys, a real sweep inside the scope with the dev mark removed → both planted values back, the guard's scope decision, a write queued on the main actor before the scope ends landing before the put-back); `KeptIdleSweepMarks.expectKept()` before all 16 test-side `AppServices(` compositions and before `IdleSweepMarkTests`' one scheduler with default persistence; `.keptIdleSweepMarks` on the 14 suites that reach them (fence re-checked clean for all 14 files first). **Next:** ONE build (`build-for-testing` into `DerivedData/vx1324-u5b-…`) for the compile check, at the slot the orchestrator gives; then the record's PIECE 1 section (the trace written out, the residual window, the window leg); then piece 2. The earlier trace notes: (2026-12-13 ~23:30). **Found so far (TRACED):** the mark is written only by `IdleCommitScheduler.sweepNow()` (default `saveMark` → `UserDefaults.standard`), which `AppServices.start()` launches as a main-actor task; `stop()` cancels it, and GRDB's async read checks cancellation at its start and cancels statements in flight (`SerializedDatabase.execute`), so after `stop()` a sweep writes only if its second read had already returned. Test-side `AppServices(` compositions: 16 sites in 10 files. Suites that compose AND start (the mark can move): `Phase9cAuthWiringTests` (real + dev), `FirstRoundRoadTests` (real + dev), `ProdTestRoadTests` (dev), `SyncReachabilityTriggerTests`, `TypedUnlockRetryOccasionTests`, and through `FirstRoundWorld.composeServices` — `FirstRoundAfterTheActTests`, `FirstRoundAfterTheReopenTests`, `FirstRunDrillTests`, `OfflineTypedUnlockRetryRoadTests`, `PairFollowDoneDurableTests`. Compose, never start: `SyncBeforeRoundTests`, `HostedSyncStatusReadTests`, `SyncWalkFenceTests`. The scheduler with default persistence: `IdleSweepMarkTests` (`Phase8ServicesTests.swift`) REMOVES both marks in and out — the Debug app's own dev mark included. **Next:** the design (a new trait file composing 5a's `KeptDefaults` with a task-local kept flag, no line of 5a's files changed; the guard at each composition site; a main-actor hop before the put-back; the residual window said plainly), then the edits after a fence re-check, the pin, one build |
| 2 | The account, from the kept log (headless) | DONE (this commit) — PIECE 2 below; the readers kept as text (`probes/u5b-account.py.txt`, `u5b-tables.py.txt`, `u5b-vocab.py.txt`) |
| 3 | THE LEVERS TABLE, then RETURN with PROPOSAL | DONE (this commit) — PIECE 3 below; PROPOSAL returned |
| 4 | The build, to the ruling | **RULED (A-1324-26): rows A and B are built; C–I are not.** NOT-STARTED — returned at the context line; the plan is THE BUILD TO A-1324-26 (below), for the next session |
| 5 | The window plan, READY | NOT-STARTED |

## FENCE CHECK (A-1324-4)

- **Before the first edit (2026-12-13, after `git fetch origin`):** the open branches on the remote — `vx-1170-takes-compare-follow-ups` `a2b072613` (67 files against main), `vx-1232-lanes-tags-polish-2` `9e791b3de` (83), `vx-1323-tag-delete` `6690e92d6` (20), and `vx-1236-course-findings-intake`, `vm-271-phone-editor-design` — 37 distinct files under `App/Variorum/VariorumTests/` between them. None of piece 1's candidate files is among them: `FirstRoundRoadTests`, `Phase9cAuthWiringTests`, `SyncBeforeRoundTests`, `ProdTestRoadTests`, `TierAndOnboardingTests`, `SyncWalkFenceTests`, `Protection/SyncReachabilityTriggerTests`, `Protection/TypedUnlockRetryOccasionTests`, `Protection/FirstRoundAfterTheActTests`, `Protection/FirstRoundAfterTheReopenTests`, `Phase8ServicesTests`, `KeptDefaults*`. Every further file is checked before its first edit and listed here. **YIELDED: none** (piece 1's files).
- **Before piece 1's edits (2026-12-13 ~23:3x, after `git fetch`):** the 14 files it then changed — clean (`vx-1170` `2af3a7c71`, `vx-1232` `41b4059bb`, `vx-1323` `fe9dca909`).
- **Before the PROPOSAL's commit (2026-12-14 00:06, after `git fetch`):** the 18 files under `App/` this session changed (`git diff --name-only c94d07d9a HEAD -- App`) against `vx-1170` `ee71e1d80`, `vx-1232` `d88f43d1d`, `vx-1323` `9302f5e5c` — 0 shared with any. The levers table's own fence column is PIECE 3's (00:05).

## PIECE 2 — THE ACCOUNT (headless, from the kept log; READ ONLY)

**The run read:** the tag fold's merge gate, whole Mac, the test app in front (`Tools/active-host`): `~/dev/variorum/App/Variorum/DerivedData/vx1186-evidence/vx1186-gate-mac-test.log` (8,051,008 bytes, 72,978 lines; read by a script, never whole). Its own line: "✘ Test run with 7029 tests in 1231 suites failed after 2766.239 seconds with 16 issues (including 15 known issues)." (its one failure is not this unit's to judge — read for seconds only). Its code is the merged tree this branch holds but for this run's test changes (A-1324-22).

**How it was read (MEASURED; the readers are kept as text: `probes/u5b-account.py.txt`, `probes/u5b-tables.py.txt`, `probes/u5b-vocab.py.txt`):** every Swift Testing end line, the U+200B prefix of a parameterized test's line stripped and its "with N test cases" read, the run's own line excluded; each test placed in the innermost suite open when it ended (the hosted run is serial: suite start and end lines nest); each suite's display name mapped to its TYPE and file by the test target's `@Suite` attributes (all 1,215 suites with a test mapped, none left over). **6,995 test end lines sum to 2,764.715 s against the run's 2,766.239 s** — 1.5 s outside every test, as VX-1261's profile found. A suite's seconds here are its OWN tests' (a parent's nested suites are not counted twice).

**Classes** are VX-1261's (`notes/plans/vx-1261/unit-1-profile.md`, PIECE 2: FIX · TURN · CLOCK-PIN · CLOCK-SIT · SEED · SERV · NEVER · SWEEP · SCAN · WORK · MOUNT). **Ev. V** = the class carried from VX-1261's table, where the suite stands under the same name (its BEFORE seconds beside it, a normal-host run at 3,265.5 s on older code — S-5: a different host shape, a different tree, before the left-windows teardown and before L2); **Ev. R** = a reading from the file's wait vocabulary (`u5b-vocab.py`, counts by pattern). The fence column is as of `git fetch` at 00:00 (`vx-1170` `eac9ae16d`, `vx-1232` `11fc9cdf3`, `vx-1323` `e51d982a3`; none merged).

**Since then (the brief's served-copy note):** the seeded-store template now serves the Welcome arrangement's world (12 tests of `SampleLibraryWelcomeTests`) and the four Sherlock worlds (7 functions); their seed seconds in the tables below are this log's, from before the template — they are not counted as a fixed wait anywhere in PIECE 3, and no row proposes an edit to those five suite files' builders.

### The fifty slowest suites (this run's seconds)

| # | Seconds | Tests | Suite (TYPE) | File | Class | Also | Ev. | VX-1261 BEFORE s | Fence |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 81.2 | 16 | `SampleLibraryWelcomeTests` | `SampleLibraryWelcomeTests.swift` | SEED |  | V | 84.6 | — |
| 2 | 66.9 | 27 | `BookOutlineLandingTests` | `BookOutlineLandingTests.swift` | CLOCK-PIN | TURN | V | 67.5 | vx-1232 |
| 3 | 61.0 | 18 | `SampleLibraryTests` | `SampleLibraryTests.swift` | SEED |  | V | 58.2 | — |
| 4 | 49.6 | 8 | `ModeSwitchFeelTests` | `ModeSwitchFeelTests.swift` | FIX | CLOCK-PIN | V | 49.8 | — |
| 5 | 49.3 | 12 | `NoteOpenLandingTests` | `NoteOpenLandingTests.swift` | FIX | CLOCK-PIN | V | 49.9 | — |
| 6 | 48.7 | 41 | `TakesArticleScrollTests` | `TakesArticleScrollTests.swift` | TURN | CLOCK-PIN | V | 59.0 | — |
| 7 | 45.6 | 9 | `ReadingFlowLandingTests` | `ReadingFlowLandingTests.swift` | CLOCK-PIN | MOUNT | V | 45.0 | — |
| 8 | 45.4 | 8 | `LibraryControlsGeometryTests` | `LibraryControlsFlowTests.swift` | FIX | SWEEP | V | 184.2 | — |
| 9 | 45.3 | 7 | `ReadNoteLandingTests` | `ReadNoteLandingTests.swift` | CLOCK-PIN | SEED | V | 46.7 | — |
| 10 | 42.2 | 11 | `TourEntryTests` | `TourTests.swift` | TURN | SEED | V | 51.2 | — |
| 11 | 40.4 | 11 | `FirstRunDrillTests` | `Protection/FirstRunDrillTests.swift` | SERV | CLOCK-SIT | V | 40.9 | — |
| 12 | 38.5 | 5 | `OfflineTypedUnlockRetryRoadTests` | `Protection/OfflineTypedUnlockRetryRoadTests.swift` | SERV | CLOCK-SIT | V | 38.6 | — |
| 13 | 37.6 | 18 | `LaunchFurnitureTests` | `LaunchFurnitureTests.swift` | SEED |  | V | 37.2 | — |
| 14 | 37.5 | 1 | `InlineEditorWidthReflowTests` | `InlineEditorWidthReflowTests.swift` | TURN | SWEEP | V | 38.4 | — |
| 15 | 35.7 | 2 | `TakesSeededEntryLandingTests` | `TakesExpansionMemoryTests.swift` | CLOCK-PIN | FIX | V | 38.2 | vx-1170 |
| 16 | 34.1 | 38 | `WriteTakesPanelRoutedCommandTests` | `WriteTakesPanelRoutedTests.swift` | MOUNT | TURN | V | 47.1 | — |
| 17 | 33.5 | 3 | `CommentPanelReleaseTests` | `CommentPanelHostLifecycleTests.swift` | NEVER |  | V | 33.4 | — |
| 18 | 28.2 | 1 | `ReadingFlowEstimateMeasureTests` | `ReadingFlowEstimateTests.swift` | SEED | WORK | V | 29.4 | — |
| 19 | 27.5 | 5 | `LibraryReturnPlaceMountTests` | `LibraryReturnPlaceMountTests.swift` | FIX |  | V | 28.1 | — |
| 20 | 26.6 | 2 | `VX350NarrowLibraryTests` | `LibraryControlsFlowTests.swift` | FIX | SWEEP | V | 106.0 | — |
| 21 | 25.1 | 5 | `TakesBoardSoakTests` | `TakesBoardSoakTests.swift` | WORK | TURN | V | 35.3 | — |
| 22 | 22.9 | 3 | `VX895SearchFacetHeaderTests` | `VX895SearchFacetHeaderTests.swift` | FIX | SWEEP | V | 24.0 | — |
| 23 | 22.9 | 7 | `BookTagsSwitchPlaceTests` | `BookTagsSwitchPlaceTests.swift` | MOUNT |  | V | 23.3 | — |
| 24 | 22.3 | 11 | `PrinceFreshStoreTests` | `PrinceFreshStoreTests.swift` | SEED |  | V | 23.4 | — |
| 25 | 20.4 | 14 | `MastheadLayoutTests` | `MastheadLayoutTests.swift` | TURN | SWEEP | V | 22.6 | — |
| 26 | 20.4 | 1 | `BookMastheadRowHeightTests` | `BookMastheadRowHeightTests.swift` | TURN | SWEEP | V | 22.2 | — |
| 27 | 20.1 | 20 | `MembershipChoiceTests` | `MembershipChoiceTests.swift` | TURN |  | V | 24.6 | vx-1232 |
| 28 | 19.8 | 7 | `LaunchSeedTombstoneTests` | `LaunchSeedTombstoneTests.swift` | SEED |  | V | 19.6 | — |
| 29 | 19.6 | 5 | `LibraryInfiniteScrollTests` | `LibraryInfiniteScrollTests.swift` | MOUNT | CLOCK-SIT | V | 19.5 | — |
| 30 | 19.5 | 5 | `BookMastheadModeRowMountedTests` | `BookMastheadModeRowTests.swift` | TURN | SWEEP | V | 19.7 | vx-1232 |
| 31 | 18.7 | 5 | `BookIndexColumnHeightsTests` | `BookIndexColumnHeightsTests.swift` | CLOCK-PIN | TURN | V | 18.5 | — |
| 32 | 18.7 | 11 | `TakesEntryBandTests` | `TakesEntryBandTests.swift` | CLOCK-PIN | TURN | V | 21.1 | — |
| 33 | 18.6 | 12 | `TakesArticleWatchTests` | `TakesArticleWatchTests.swift` | CLOCK-PIN | TURN | V | 20.3 | — |
| 34 | 18.5 | 3 | `CalmButtonDisabledFaceTests` | `CalmButtonDisabledFaceTests.swift` | WORK | SWEEP | V | 19.0 | — |
| 35 | 18.0 | 4 | `RefontGapTopTests` | `RefontGapTopTests.swift` | SWEEP | TURN | V | 20.0 | — |
| 36 | 17.0 | 9 | `SidebarSectionWindowMountTests` | `SidebarSectionWindowTests.swift` | FIX | CLOCK-SIT | V | 16.7 | — |
| 37 | 17.0 | 2 | `ReadNoteHeightsCalibrationTests` | `ReadNoteHeightsTests.swift` | SEED |  | V | 17.5 | — |
| 38 | 16.8 | 5 | `FirstRoundAfterTheActTests` | `Protection/FirstRoundAfterTheActTests.swift` | SERV | CLOCK-SIT | V | 17.1 | — |
| 39 | 16.5 | 11 | `LandingOffsetTests` | `LandingOffsetTests.swift` | FIX |  | V | 20.9 | — |
| 40 | 16.4 | 13 | `TutorialBooksLessonTests` | `TutorialBooksChapterTests.swift` | SEED | MOUNT | V | 20.7 | — |
| 41 | 16.4 | 13 | `VX347CommitLeavesMountTests` | `VX347CommitLeavesMountTests.swift` | TURN | MOUNT | V | 28.7 | — |
| 42 | 16.2 | 8 | `MCPSharedIconClickTests` | `MCPSharedIconClickTests.swift` | MOUNT |  | V | 16.2 | — |
| 43 | 15.5 | 17 | `FindAndReplaceTests` | `FindAndReplaceTests.swift` | TURN |  | V | 15.9 | — |
| 44 | 15.0 | 2 | `IndexTierMetricsTests` | `IndexTierMetricsTests.swift` | SWEEP | MOUNT | V | 16.3 | — |
| 45 | 14.6 | 7 | `WriteTopAirTests` | `WriteTopAirTests.swift` | SWEEP | TURN | V | 20.6 | — |
| 46 | 14.3 | 2 | `NoLiteralColourTests` | `NoLiteralColourTests.swift` | SCAN |  | V | — | — |
| 47 | 14.3 | 4 | `SearchBandQuoteBesideATagTests` | `SearchBandQuoteBesideATagTests.swift` | FIX | SWEEP | V | 15.3 | — |
| 48 | 14.1 | 4 | `WingMarqueeIdleCostTests` | `WingMarqueeIdleCostTests.swift` | WORK |  | R | — | — |
| 49 | 14.0 | 3 | `CommentPanelHostLeavingTests` | `CommentPanelHostLifecycleTests.swift` | NEVER |  | V | — | — |
| 50 | 13.6 | 3 | `ReadingFlowTitleLinesTests` | `ReadingFlowTitleLinesTests.swift` | CLOCK-PIN | MOUNT | V | — | — |

Fifty slowest suites by primary class: SEED 8 suites 283.5 s · FIX 9 suites 269.1 s · CLOCK-PIN 8 suites 263.1 s · TURN 9 suites 240.7 s · SERV 3 suites 95.7 s · MOUNT 4 suites 92.9 s · WORK 3 suites 57.6 s · NEVER 2 suites 47.6 s · SWEEP 3 suites 47.6 s · SCAN 1 suites 14.3 s

### The hundred slowest tests

| # | Seconds | Test | Suite (TYPE) | Class | Also |
|---|---|---|---|---|---|
| 1 | 37.5 | `theLiveNoteIsAsTallAsItsTextAfterTheWindowNarrowsAndWidens(_:)` | `InlineEditorWidthReflowTests` | TURN | SWEEP |
| 2 | 34.4 | `withThePanelClosedEachWidthHasOneLineCount(voice:)` | `LibraryControlsGeometryTests` | FIX | SWEEP |
| 3 | 28.2 | `theEstimateIsWithinTheStatedBoundOfEverySherlockStory()` | `ReadingFlowEstimateMeasureTests` | SEED | WORK |
| 4 | 24.4 | `atNarrowRoomsTheFieldIsNeverAPillAndTheRowFits(voice:)` | `VX350NarrowLibraryTests` | FIX | SWEEP |
| 5 | 20.4 | `theModeRowSitsAtOneHeightInEveryMode(voice:)` | `BookMastheadRowHeightTests` | TURN | SWEEP |
| 6 | 18.1 | `openTakesEnteredOnAnotherBlockLandOnceAndStay(style:)` | `TakesSeededEntryLandingTests` | CLOCK-PIN | FIX |
| 7 | 17.7 | `theWalksNoteLandsOnceAndStays(_:)` | `TakesSeededEntryLandingTests` | CLOCK-PIN | FIX |
| 8 | 14.3 | `theBandDrawsTheTagAlonesCountsLine(voice:)` | `SearchBandQuoteBesideATagTests` | FIX | SWEEP |
| 9 | 14.0 | `noViewPaintsALiteralColour()` | `NoLiteralColourTests` | SCAN |  |
| 10 | 13.0 | `thePanelTakesItsWidthFirstAndStaysWholeOnTheWindow(voice:)` | `BookListPanelWidthTests` | SWEEP | MOUNT |
| 11 | 12.4 | `aDismissedPopoverLetsGoOfItsPanelsModelAndItsObservation()` | `CommentPanelReleaseTests` | NEVER |  |
| 12 | 12.1 | `herStep9TheNetworkComingBackHealsItByItself()` | `OfflineTypedUnlockRetryRoadTests` | SERV | CLOCK-SIT |
| 13 | 11.9 | `theCardSitsInTheBandAboveTheWordsCardAndItsLeavingMovesNothing(withWord…` | `TourOfferCardTests` | TURN | SWEEP |
| 14 | 11.4 | `theDrawnCountsLineIsThePickedFacetsOwnNumbers(voice:)` | `VX895SearchFacetHeaderTests` | FIX | SWEEP |
| 15 | 11.4 | `theDrawnGroupsHeaderFollowsEveryFacetPick(voice:)` | `VX895SearchFacetHeaderTests` | FIX | SWEEP |
| 16 | 11.2 | `aResizeSweepHasOneAnswerPerWidthBothWays(voice:)` | `BookMastheadModeRowMountedTests` | TURN | SWEEP |
| 17 | 11.2 | `theEditFacesDerivedHeightsAreNearWhatItsRowsDraw(_:)` | `ReadNoteHeightsCalibrationTests` | SEED |  |
| 18 | 11.1 | `theTakePanelsNestedCommentsSheetLetsGoOfItsPanel()` | `CommentPanelReleaseTests` | NEVER |  |
| 19 | 10.5 | `aDisabledCalmButtonIsVisiblyDistinctAndQuieterInEveryVoiceAndRole()` | `CalmButtonDisabledFaceTests` | WORK | SWEEP |
| 20 | 10.4 | `atRestTheFirstHeaderDrawsOneLine(voice:dark:)` | `VX349ListHeaderRestTests` | FIX | SWEEP |
| 21 | 10.4 | `theSheetSaysWhyForAFieldOfOnlyPunctuationAndNothingMatchesOtherwise(voi…` | `SearchEmptyAnswerSentenceTests` | FIX | SWEEP |
| 22 | 10.2 | `theListsSwitchMovesNoPageFromWhereItCanBeClicked(voice:)` | `BookListTagsSwitchPlaceTests` | SWEEP | MOUNT |
| 23 | 10.0 | `aDismissedSheetLetsGoOfItsPanel()` | `CommentPanelReleaseTests` | NEVER |  |
| 24 | 9.9 | `theSearchDoorOpensTheFieldBelowAndTypingNeverMovesTheLines(voice:)` | `VX350SearchToggleMountTests` | FIX | SWEEP |
| 25 | 9.6 | `randomizedBoardSoakHoldsEveryInvariant(seed:)` | `TakesBoardSoakTests` | WORK | TURN |
| 26 | 9.5 | `anExistingStoreNeverGainsThePrinceAtLaunch(_:)` | `PrinceFreshStoreTests` | SEED |  |
| 27 | 9.2 | `openingACollapsedStoryLandsAtItsTopWithThreeStoriesExpanded()` | `BookOutlineLandingTests` | CLOCK-PIN | TURN |
| 28 | 9.0 | `theFieldCollapsesOnFocusLossOnceTheNoteCarriesATag()` | `MastheadTagDoorTests` | TURN |  |
| 29 | 8.9 | `herScrollToTheVeryEndClampsToTheLastNoteAndNinePointsUpTheTopEdgeAnswer…` | `BookOutlineLandingTests` | CLOCK-PIN | TURN |
| 30 | 8.9 | `aRevealOfAFarChaptersFirstStoryLandsAtThatChaptersHeading()` | `ReadingFlowLandingTests` | CLOCK-PIN | MOUNT |
| 31 | 8.8 | `onTheRealStoryTheReadFaceLandsAColdFarBlockAtItsAnchorAndItStays()` | `ReadNoteLandingTests` | CLOCK-PIN | SEED |
| 32 | 8.6 | `theSlotHeightHandleFollowsThePointerOneToOneInsteadOfHalfOfIt()` | `TakesSlotDragTests` | TURN |  |
| 33 | 8.6 | `aModeRoundTripAfterAReopenStillRevealsTheCaret()` | `NoteOpenLandingTests` | FIX | CLOCK-PIN |
| 34 | 8.5 | `theLibraryComesBackWhereSheLeftItThroughTheShell(openedFromARow:)` | `LibraryReturnRoadTests` | FIX |  |
| 35 | 8.5 | `onTheRealStoryTheEditFaceLandsAColdFarBlockCentredAndItStays()` | `ReadNoteLandingTests` | CLOCK-PIN | SEED |
| 36 | 8.3 | `noShippedWordSpeaksTheRetiredVocabulary()` | `DeadVocabularyTests` | SCAN |  |
| 37 | 8.2 | `aGapTopRefontKeepsHerLineAtTheTop(_:)` | `RefontGapTopTests` | SWEEP | TURN |
| 38 | 8.1 | `aModeSwitchIntoWriteFlashesTheCaretsLineAndAReopenDoesNot()` | `ModeSwitchFeelTests` | FIX | CLOCK-PIN |
| 39 | 8.1 | `restoreTutorialPutsTheGuideOnWelcome()` | `SampleLibraryWelcomeTests` | SEED |  |
| 40 | 8.0 | `aFlowTornDownMidLandingLeaksNoDoneIntoTheNextFlow()` | `ReadingFlowLandingTests` | CLOCK-PIN | MOUNT |
| 41 | 7.9 | `theOrderPopoverNeverOutlivesItsBoard()` | `BookcaseMastheadPopoverTests` | TURN |  |
| 42 | 7.8 | `"A fresh store seeds the tutorial with the new chapter AND both books; …` | `EncryptionExplainedDrillTests` | SEED |  |
| 43 | 7.8 | `aPageLandingReDrawsNoRowAlreadyBuilt(cards:)` | `LibraryInfiniteScrollTests` | MOUNT | CLOCK-SIT |
| 44 | 7.8 | `aClickIntoTheLandedBlockDuringTheHoldDoesNotMoveThePage(_:)` | `ReadNoteLandingTests` | CLOCK-PIN | SEED |
| 45 | 7.8 | `theMastheadsRowIsTheWidthsOwnAnswerThroughEveryState(voice:)` | `BookMastheadMountedTests` | TURN | SWEEP |
| 46 | 7.6 | `theBarKeepsItsScrubberAndSpeaksApproximately()` | `PagedReadViewTests` | MOUNT | CLOCK-PIN |
| 47 | 7.5 | `theReadEditLivePaneIsItsReadTierLineForLine(_:_:)` | `IndexTierMetricsTests` | SWEEP | MOUNT |
| 48 | 7.5 | `writeOpensAtTheStart(_:)` | `NoteOpenLandingTests` | FIX | CLOCK-PIN |
| 49 | 7.5 | `theBookIndexsLivePaneIsItsReadTierLineForLine(_:_:)` | `IndexTierMetricsTests` | SWEEP | MOUNT |
| 50 | 7.4 | `everyOrderFormDecidesAtItsOwnLineAndNoActiveTabMovesIt(voice:)` | `BookMastheadModeRowMountedTests` | TURN | SWEEP |
| 51 | 7.3 | `theColumnDoesNotMoveUnderALandingWhileTheBookIsStillLoading()` | `BookIndexColumnHeightsTests` | CLOCK-PIN | TURN |
| 52 | 7.2 | `randomizedCompareBoardSoakHoldsEveryInvariant(seed:)` | `TakesBoardSoakTests` | WORK | TURN |
| 53 | 7.2 | `theAnswerSheetComesBackWhereSheLeftIt()` | `LibraryReturnPlaceMountTests` | FIX |  |
| 54 | 7.2 | `aRevealOfTheTwelfthStoryWithElevenUnloadedAboveLandsAndHolds()` | `ReadingFlowLandingTests` | CLOCK-PIN | MOUNT |
| 55 | 7.2 | `lessonOneTheThreeKinds()` | `TutorialBooksLessonTests` | SEED | MOUNT |
| 56 | 7.1 | `ritualOneTheClassicsWalk()` | `TutorialBooksRitualTests` | SEED |  |
| 57 | 7.0 | `aClaimedElsewhereStoryComesBackIntoAnOwnedBookAsACopy()` | `SampleLibraryWelcomeTests` | SEED |  |
| 58 | 6.9 | `theTitleLinesAreRealizedOnlyWithTheirNearStories()` | `ReadingFlowTitleLinesTests` | CLOCK-PIN | MOUNT |
| 59 | 6.9 | `theClassicsSeedReadsPristineAndAForeignTagStillEdits()` | `SampleLibraryWelcomeTests` | SEED |  |
| 60 | 6.8 | `anEntryLandingStillReachesAFarBlockWithFansOpenAboveIt(style:)` | `TakesExpansionRemountTests` | CLOCK-PIN | MOUNT |
| 61 | 6.8 | `theFlowRealizesOnlyTheNearStoriesAtTheMount()` | `ReadingFlowLandingTests` | CLOCK-PIN | MOUNT |
| 62 | 6.7 | `aReopenLetsGoOfTheOutgoingSessionsPendingLoad()` | `OfflineTypedUnlockRetryRoadTests` | SERV | CLOCK-SIT |
| 63 | 6.7 | `stepsOneAndTwoNeverPutTheCaretBackInTheQuickEntry()` | `CaptureTourFocusTests` | TURN |  |
| 64 | 6.6 | `theRestoreDoorArrangesAnExistingStoreAdoptingHerWelcome()` | `SampleLibraryWelcomeTests` | SEED |  |
| 65 | 6.6 | `aSecondArrangementWritesNothing()` | `SampleLibraryWelcomeTests` | SEED |  |
| 66 | 6.6 | `theLockLetsGoOfTheOfflineUnlocksPendingLoad()` | `OfflineTypedUnlockRetryRoadTests` | SERV | CLOCK-SIT |
| 67 | 6.6 | `aSignOutLetsGoOfTheOfflineUnlocksPendingLoad()` | `OfflineTypedUnlockRetryRoadTests` | SERV | CLOCK-SIT |
| 68 | 6.6 | `herOfflineTypedUnlockSyncsAtTheNextRoundOnceTheVaultAnswers()` | `OfflineTypedUnlockRetryRoadTests` | SERV | CLOCK-SIT |
| 69 | 6.5 | `arm3_theCastleSetUpUnderAlwaysAskRunsItsFirstRound()` | `FirstRunDrillTests` | SERV | CLOCK-SIT |
| 70 | 6.5 | `theExplicitRestoreStillMintsAndAWholeCopyReadsPresent(_:)` | `LaunchSeedTombstoneTests` | SEED |  |
| 71 | 6.5 | `arm4_theCastleSetUpUnderTouchIDRunsItsFirstRound()` | `FirstRunDrillTests` | SERV | CLOCK-SIT |
| 72 | 6.5 | `arm5_theCastleJoinRunsItsFirstRound()` | `FirstRunDrillTests` | SERV | CLOCK-SIT |
| 73 | 6.5 | `theTakePanelsNestedSheetKeepsTheDraftForTheReopen()` | `CommentPanelHostLeavingTests` | NEVER |  |
| 74 | 6.5 | `aSharedSherlockStoryLeavesSherlockPlainAndForksNothing()` | `SampleLibraryWelcomeTests` | SEED |  |
| 75 | 6.4 | `aCaretOffThePageLandsAtTheTopAirNeverFlush()` | `ModeSwitchFeelTests` | FIX | CLOCK-PIN |
| 76 | 6.4 | `aCaretLineMidBandComesBackExactly()` | `ModeSwitchFeelTests` | FIX | CLOCK-PIN |
| 77 | 6.4 | `aCaretLineInTheBottomRoomRisesTheMinimumIntoTheBand()` | `ModeSwitchFeelTests` | FIX | CLOCK-PIN |
| 78 | 6.4 | `anExistingStoresLaunchIsNeverRetrofitted()` | `SampleLibraryWelcomeTests` | SEED |  |
| 79 | 6.4 | `aMissingPrinceIsRestoredBeforeTheTourStartsOnTheBookcase()` | `TourEntryTests` | TURN | SEED |
| 80 | 6.4 | `aBookDeletedWhereverIsNotReMintedAtLaunch(_:)` | `LaunchSeedTombstoneTests` | SEED |  |
| 81 | 6.3 | `aStoryOwnedElsewhereComesBackIntoAPlainBookAsACopy()` | `SampleLibraryWelcomeTests` | SEED |  |
| 82 | 6.3 | `rapidClickingAcrossExpandedStoriesSettlesWithProseOnScreen()` | `BookOutlineLandingTests` | CLOCK-PIN | TURN |
| 83 | 6.3 | `theClassicsDoorSpeaksAReceiptWhenItsArrangementWrote()` | `SampleLibraryWelcomeTests` | SEED |  |
| 84 | 6.3 | `theArrangementTagsTheClassicsAndMintsNoGathering()` | `SampleLibraryWelcomeTests` | SEED |  |
| 85 | 6.3 | `aStoreWithNoCopyAndNoTombstoneStillSeeds(_:)` | `LaunchSeedTombstoneTests` | SEED |  |
| 86 | 6.2 | `theSignedInRoadMintsNoGuideAheadOfItsCorpus()` | `LaunchFurnitureTests` | SEED |  |
| 87 | 6.2 | `theClassicsDoorMintsTheGatheringOnWelcomeAndAdoptsOnASecondPress()` | `SampleLibraryWelcomeTests` | SEED |  |
| 88 | 6.2 | `restoringSherlockSaysStoriesCameBack()` | `SampleLibraryWelcomeTests` | SEED |  |
| 89 | 6.1 | `"Each sample book's reserved tag is stamped on the live clock; the book…` | `SampleLibraryTests` | SEED |  |
| 90 | 6.1 | `theRowsWearTheTablesGeometry(voice:)` | `LibraryListFaceTests` | SWEEP | MOUNT |
| 91 | 6.1 | `theListComesBackWhereSheLeftItDeepInTheLibrary()` | `LibraryReturnPlaceMountTests` | FIX |  |
| 92 | 6.1 | `aModeSwitchMidLandingLeavesTheOutlinesLandingNoDoneToWrite()` | `OutlineLandingTeardownTests` | CLOCK-PIN |  |
| 93 | 6.1 | `randomizedCanvasBoardSoakHoldsEveryInvariant(seed:)` | `TakesBoardSoakTests` | WORK | TURN |
| 94 | 6.1 | `theCardsComeBackWhereSheLeftThem()` | `LibraryReturnPlaceMountTests` | FIX |  |
| 95 | 6.0 | `theTitleLeadsWithRowTwoAndReachesPastTheOldCenteredMeasure()` | `MastheadLayoutTests` | TURN | SWEEP |
| 96 | 6.0 | `theCaptureAtAGapTopNamesHerLine(_:)` | `RefontGapTopTests` | SWEEP | TURN |
| 97 | 6.0 | `withTheSettingOffAModeSwitchIntoWriteDoesNotFlash()` | `ModeSwitchFeelTests` | FIX | CLOCK-PIN |
| 98 | 5.9 | `deepInABookATitlesToggleLeavesTheLineSheWasReadingWhereItWas()` | `ReadingFlowTitlesPlaceTests` | CLOCK-PIN | MOUNT |
| 99 | 5.9 | `theLineDrawsWhereTheDropWouldLandOnEveryAxis()` | `OpenListDragMountTests` | FIX |  |
| 100 | 5.8 | `thePageFacesDerivedHeightsAreNearWhatItsRowsDraw()` | `ReadNoteHeightsCalibrationTests` | SEED |  |

Hundred slowest tests by primary class (each test carries its suite's class): FIX 20 tests 209.9 s · SEED 24 tests 187.7 s · CLOCK-PIN 17 tests 149.2 s · TURN 12 tests 140.7 s · SWEEP 7 tests 58.4 s · SERV 8 tests 58.0 s · NEVER 4 tests 40.0 s · WORK 4 tests 33.4 s · SCAN 2 tests 22.3 s · MOUNT 2 tests 15.4 s

### What changed since VX-1261's table, and where the fixed turns still are (MEASURED seconds; the mechanisms are VX-1261's, carried)

- **Concentration:** the fifty slowest suites hold 1,412.2 s (51 % of the run); the hundred slowest tests 915.0 s (33 %). VX-1261's BEFORE: 1,751.5 s and 1,158.0 s of 3,264 s.
- **L2 shows:** the Library controls rig's two suites, 184.2 + 106.0 s then, are 45.4 + 26.6 s now.
- **The left-windows teardown brought down three of L5's named suites to their measured alone pace** (VX-1261's A1–A3 alone medians beside): `OutlineRoomTests` 24.8 → **6.1** s (alone 5.9), `TakesCardHeightTests` 24.2 → **12.7** (alone 11.6), `VX347CommitLeavesMountTests` 28.7 → **16.4** (alone 13.5); and in part `WriteTakesPanelRoutedCommandTests` 47.1 → **34.1** (alone 25.9). Their remaining seconds are their own turns, not the late-run stretch.
- **Where the fixed turns still are — the suites whose seconds are their own fixed waits, barely moved:** `TakesArticleScrollTests` 59.0 → 48.7 · `TourEntryTests` 51.2 → 42.2 · `InlineEditorWidthReflowTests` 38.4 → 37.5 · `MastheadLayoutTests` 22.6 → 20.4 · `BookMastheadRowHeightTests` 22.2 → 20.4 · `BookMastheadModeRowMountedTests` 19.7 → 19.5 · `MembershipChoiceTests` 24.6 → 20.1 · `FindAndReplaceTests` 15.9 → 15.5 · `TourOfferCardTests` 14.8 → 12.1. TURN among the fifty slowest: 12 suites 346.1 s then, 9 suites 240.7 s now.
- **The fixed-SECONDS family (FIX) is now the largest share outside the seeds and the clock-pinned landings** — 9 suites, 269.1 s among the fifty — and most of it is the Library's surfaces with their own copies of the L2 rig's old fixed settle (`LibraryReturnPlaceMountTests` 27.5, `VX895SearchFacetHeaderTests` 22.9, `SearchBandQuoteBesideATagTests` 14.3, and beyond the fifty `VX349ListHeaderRestTests` 10.4, `SearchEmptyAnswerSentenceTests` 10.4, `VX350SearchToggleMountTests` 9.9, `LibraryReturnRoadTests` 8.5), plus Write's settle-hop family (`ModeSwitchFeelTests` 49.6, `NoteOpenLandingTests` 49.3, `LandingOffsetTests` 16.5 — VX-1261's L6: no readable end signal, a seam).
- **L9's rows now:** `CalmButtonDisabledFaceTests` 18.5 s (19.0), `NoLiteralColourTests` 14.3 s, `DeadVocabularyTests` 9.4 s (fenced: `vx-1232`).
- **Seeds (not this session's):** SEED is 8 suites, 283.5 s among the fifty in this log; the template's two recipes have since been served (above).
- **The rest is pinned clocks, services and real work** — CLOCK-PIN 263.1 s (the landings' holds and quiet looks the tests pin, S-3), SERV 95.7 s, WORK 57.6 s, NEVER 47.6 s (VX-229's and VX-257's 150 drained turns: the runner keeps the panel — VX-1261's L8, after its holder).

## PIECE 1 — THE IDLE-COMMIT SWEEP MARKS (F-1324-3; VX-1320's remainder)

**The mechanism (TRACED; product read only).** `IdleCommitScheduler.sweepNow()` writes its low-water mark `IdleCommitSweepMark.<variant>` (`markDefaultsKey(for:)`; `Variorum` and `Variorum-dev`) through a `saveMark` closure that defaults to `UserDefaults.standard` (`App/Variorum/Shared/IdleCommitScheduler.swift`); the value is the sweep's cutoff, now − `idle_commit_hours`, written only when it is later than the stored mark and every candidate's ask succeeded. `AppServices.init` composes the scheduler with that default (`App/Variorum/Shared/AppServices.swift`), and `AppServices.start()` launches it as a main-actor task (a sweep, then an hourly re-sweep); `stop()` cancels the task. In a test host `UserDefaults.standard` IS the Debug app's own domain — where `IdleCommitSweepMark.Variorum-dev` is the Debug app's LIVE mark (the Debug app runs the dev store), so a test that starts dev-variant services moves the Debug app's next real sweep window (MEASURED in the kept exports: both marks present — `Variorum` `2026-12-14T00:56:01.620Z` → `03:59:45.996Z` across 5a's L2; `Variorum-dev` `2026-12-14T02:30:26.204Z`, unchanged there). **After `stop()`:** GRDB's async read checks cancellation as it starts and cancels its statements in flight (`SerializedDatabase.execute`, the package's GRDB as vendored), so a cancelled sweep writes only if its last store access had already returned — its main-actor continuation then runs `saveMark` with no further await (no candidates) or after asks that, cancelled, throw (no write).

**Who reaches it (TRACED):** 16 test-side `AppServices(` compositions in 10 files, 14 suites through them — compose AND start (the mark can move): `Phase9cAuthWiringTests` (real + dev), `FirstRoundRoadTests` (real + dev), `ProdTestRoadTests` (dev), `SyncReachabilityTriggerTests` (real), `TypedUnlockRetryOccasionTests` (dev by default), and through `FirstRoundWorld.composeServices` (real) `FirstRoundAfterTheActTests`, `FirstRoundAfterTheReopenTests`, `FirstRunDrillTests`, `OfflineTypedUnlockRetryRoadTests`, `PairFollowDoneDurableTests`; compose, never start: `SyncBeforeRoundTests`, `HostedSyncStatusReadTests`, `SyncWalkFenceTests`. And one scheduler with its default persistence: `IdleSweepMarkTests.aDevStoreSweepNeverAdvancesTheRealStoresMark` (`Phase8ServicesTests.swift`), which REMOVES both marks before and after — the Debug app's live dev mark included — every run. No product code composes services on a test road (the only other `AppServices(` is the app's scene `.task`).

**The change (`6694ac989`, `d0c6829d7`; compiled at `5e03bd4d2`, `adef77354`):**
- **`KeptIdleSweepMarks.swift` (new):** the trait `.keptIdleSweepMarks` — 5a's `KeptDefaults(domain: nil, keys:)` naming every variant's mark (`AppDatabase.StoreVariant.allCases` through `markDefaultsKey(for:)`), a task-local `keeping` flag inside it, and one `await MainActor.run {}` after the body (the throw path included) before the put-back: a sweep continuation already queued on the main actor runs — and writes — before the marks are put back, by the main queue's order. `KeptIdleSweepMarks.expectKept()` records an issue at its caller's line, by name, when the running test is not inside the trait. No line of 5a's `KeptDefaults*.swift` changed.
- **The guard:** `KeptIdleSweepMarks.expectKept()` immediately before each of the 16 compositions (two expression bodies gained `return`) and before `IdleSweepMarkTests`' default-persistence scheduler. So a suite that reaches a composition without the trait fails by name where it composes, however many helpers stand between (the reminder suite's guard's shape). A new composition SITE needs its own guard line — the same limit as the reminder suite's guard.
- **The trait** on the 14 suites and `IdleSweepMarkTests` (15 attributes). `IdleSweepMarkTests`' own removals stay; the trait puts the found values back after them.

**The pins (`KeptIdleSweepMarksTests.swift`, new):** `theTraitNamesEveryVariantsMark`; `aSweepInsideTheScopeLeavesBothMarksAsFound` (the planted marks; inside the scope a real scheduler with DEFAULT persistence sweeps an empty store at a 2100 clock — premise: the real mark moved — and the dev mark is removed; after the scope both are the planted values; the pin's own `defer` puts back what it found before planting, so a red leaves the domain as found); `theMarksAreKeptOnlyInsideAScope` (the guard's decision in and out of scope and in a started task); `aWriteQueuedOnTheMainActorLandsBeforeThePutBack` (a main-queue block queued in the body holds the main thread 200 ms and then writes the real mark; after the scope it is the planted value — **red without the hop** by a 200-ms margin, green with it by the queue's order). **Red when the put-back is taken out (PENDING, the window):** the second pin, with `KeptDefaults.putBack` made a no-op or the trait's delegation removed (a probe mutant, as 5a's L3 read its mutants), and the fourth with the hop removed.

**What stays a reading, said plainly:** a sweep whose store access returned before `stop()` but whose continuation is queued on the main actor only after the scope's hop (GRDB's thread stalled between its block's return and the actor's return for the whole of the test's teardown), or a test that throws before it stops its services (a failing test; its sweep may write after the put-back). Neither is reachable by construction from the test side; strict would be the app's line — the scheduler handed the test bootstrap's defaults as its reminder ledger already is, or `stop()` returning its task to await — a product question, offered, not needed.

**The hosted leg (for the window, after the ruling):** the four pins, the 14 suites and `IdleSweepMarkTests` by TYPE (15 + 1 = 16 entries), the Debug domain exported before and after — predicted 0 keys changed, the guard silent; a probe leg (mutants: the put-back a no-op; the hop removed; one reaching suite's body run bare) predicted red as written above.

## PIECE 3 — THE LEVERS TABLE (nothing converted; the architect rules which rows are built)

**Seconds** are this run's own (the fold gate's whole Mac run, in front, PIECE 2). **Removed** is a PREDICTION (READING) with its arithmetic, never a measurement: L2's measured rate on the same surface is the yardstick — an event wait took 0.096 s (median 2 turns) where a fixed settle stood (`notes/plans/vx-1261/unit-3-slow-classes.md`, WINDOW 1, READ), and the Library suites ran at 1.00–1.02 times their alone pace in a whole run. **Fence** as of `git fetch` at 00:05: `vx-1170` `ee71e1d80`, `vx-1232` `d88f43d1d`, `vx-1323` `9302f5e5c`, none merged. **Kind:** test-side (this run may build it) · seam (needs an app line — written out, not built) · not a lever. **Measured against:** S-2's like for like — the suites alone, three launches a side, alternating, on ONE product set with a knob that switches the old fixed wait back on (the template's precedent, A-1324-23 (2)), else two sets; plus L2's instruments (an audit knob that keeps turning for the old wait's length after each new wait and records any read that moved — 0 moved is the evidence; a hold of the event — green, later; an event that never comes — red by name at the wait).

| # | Lever (suites, this run's seconds) | Sites, and the event each waits for | Removed (READING) | Fence | Kind | Status of the trace |
|---|---|---|---|---|---|---|
| **A** | **The Library catalog's own copies of L2's old fixed settle**: `VX895SearchFacetHeaderTests` 22.9 · `SearchBandQuoteBesideATagTests` 14.3 · `VX349ListHeaderRestTests` 10.4 · `SearchEmptyAnswerSentenceTests` 10.4 · `VX350SearchToggleMountTests` 9.9 — **67.9 s**, of which the fixed floor is ≈ 60 s (each file's private `settle(seconds)`: a forced draw, a 30-ms pump, a yield, a 20-ms sleep until the time is up) | **The mount** (1.0–1.5 s): the catalog's first render reports its frames (`LibraryPanelOracle`) or draws its slots (`LibrarySearchDrawnOracle`); the mount's own listing read lands (`listedGeneration == searchGeneration && listedQuestion == askedQuestion`); the theme store's first emission lands (`theme.settings` = the store's) — then the caller's reads equal across one more forced draw. **After an awaited `model.search()`** (0.4–0.8 s): the read has landed already — the drawn slots / frames held across one more draw. **After a synchronous model write** (`pressSearchToggle`, `pickScope` — VX-895's deliberate render of the click before its read lands): the frames / drawn slots held across one more draw (a draw, no clock). **VX-349's pixel reads** (1.5 s mount, 0.8 s after a clip scroll): the positive event (the notes region reported, the listing landed), then the bitmap equal across one more forced draw. **No clock on these roads** (TRACED): C8's paging needs a next page (3–6 notes here); the place memory's rest watch notes a place and moves nothing; no return landing is owed | **≈ 50–55 s** (VX-350's toggle: 7 waits a voice → ≈ 2 s from 9.9, unit 3's FOR THE ORCHESTRATOR 1 said ≈ 8 s; VX-895: ≈ 40 waits → ≈ 4 s + mounts from 22.9; the other three likewise ≈ 75–80 %, L2's measured −74.6 %) | **all five free** | **test-side** — one new helper file (the L2 rig's shape over a mounted `LibraryCatalogView`: the act's own event, the catalog's reads landed, the theme landed, the caller's reads held across one more draw, `HostedEventWait.bound`, failing by name; the listing hold through the model's existing DEBUG `listingAnswerGate` for the late and never legs; the audit knob); L2's rig itself untouched | **TRACED** — every site read; each event named above |
| **B** | **L9 — pixel loops and a source scan compared in bulk**: `CalmButtonDisabledFaceTests` 18.5 · `NoLiteralColourTests` 14.3 (and `DeadVocabularyTests` 9.4, fenced — row YIELDED) | CalmButton: per pixel `colorAt(x:y:)` with an sRGB conversion in a Debug build, over whole bitmaps per voice × role; 8 fixed run-loop slices before each `cacheDisplay` (a draw nothing races — `cacheDisplay` renders synchronously; the slices let SwiftUI's update land: the event is the button's frame held across one more forced layout). NoLiteralColour: every view file read and searched needle by needle with `range(of:)` | **≈ 15–22 s** (VX-1261's L9 ≈ 20–30 s counted DeadVocabulary) | free · free (DeadVocabulary `vx-1232`) | **test-side** — the bitmap read through its bytes once its format is checked (8-bit RGBA, sRGB — any other format keeps the old road), compared with `memcmp`; the scan's needles as one compiled pattern a file; **the verdict and the failure report byte-identical** on the same tree, and a constructed offender in each scan's reach still caught | READING — loops read at the helper level; byte format not yet checked against the rendered reps |
| **C** | **VX-823's return-place suites**: `LibraryReturnPlaceMountTests` 27.5 · `LibraryReturnRoadTests` 8.5 — **36.0 s** | **Clocks ARE on this road** (TRACED, `LibraryPlaceScroll.swift`): her scroll's 0.7 s stands for the rest watch noting the place (`restInterval`) — event: `LibraryPlaceTrace`'s "rest noted" line for the key (the DEBUG sink a pin installs); `scrollToTheEnd`'s 0.4 s × four stalls stands for paging (`LibraryCatalogPaging`'s rest) — event: a page landed or none left, **not yet named**; the trip's 0.4 s is a draw (the old view leaving); the arrival is already an event (`until: arrived`); **the 1.0 s "no late snap" past the hold's last check has NO test-side moment** — `endHold()` writes no trace line and `holding` is private | ≈ 10–15 s if the paging event is named and the hold's wait stays (READING) | free · free | test-side for the rest and the trip; **seam** for the hold's end — the app line: in `LibraryPlaceScroll.endHold()`, `trace("hold ended")` (DEBUG-only through the existing `trace`), which lets the absence check wait for the hold's end instead of 1.0 s | PARTLY TRACED — the paging event and two of the three suites' remaining sites owed |
| **D** | **The tour in the real shell**: `TourEntryTests` 42.2 (`TourOfferCardTests` 12.1, `CaptureTourFocusTests` 6.7 beside it) | `settle(turns: 40) { false }` at each test's real-shell mount (11 tests ≈ 2 s each), `turns: 30` / `turns: 10` before some steps; the steps after are already predicate waits. The mount's event: the shell's launch reads landed (the store open, the Prince's restore, the Bookcase's first draw) — **NOT NAMED** | ≈ 15–20 s if named (READING) | free | test-side if the shell's launch has a readable end; else the 40 turns stay | NOT TRACED past the call sites |
| **E** | **The Outline's live note across fifteen widths**: `InlineEditorWidthReflowTests` 37.5 (one test, two voices) | 30 steps × 25 fixed turns after a window resize, then the editor's frame against its text's height (the claim); 10 + 20 turns at the mount. The event: the live pane's height report for the new width — **NOT NAMED**; it runs through the editor seam (the "18k C2 deferral" its header names decides WHEN a report is made), and "the frame and the text held across one more draw" alone would be a quiet read after an act whose report may come from another queue (A-1324-6 forbids it as the event). `notes/TEXTKIT2_NOTES.md` §0, §3, §4 owed before any conversion | ≈ 25–30 s if named (READING: 750 turns a voice → ≈ 2–4 a step) | free | test-side if the report has a readable end; else a **seam** (a DEBUG count of the pane's height reports) | NOT TRACED (editor seam) |
| **F** | **The masthead sweeps**: `MastheadLayoutTests` 20.4 · `BookMastheadRowHeightTests` 20.4 (and `BookMastheadModeRowTests.swift`'s `BookMastheadModeRowMountedTests` 19.5 + `BookMastheadMountedTests` 9.1, fenced — row YIELDED) | `settle(until: { false }, maxTurns: 6/8)` after each state × mode × width × voice; 12/14/40-turn settles per mode. The event: a mode or state switch is a synchronous model write → the masthead's frames held across one more draw — **a READING**: no site read past its call; whether a mode switch mounts a pane (a landing clock) in these suites is not checked | ≈ 20–28 s for the two free suites (READING) | free · free | test-side | NOT TRACED per site |
| **G** | **The Takes article's settles**: `TakesArticleScrollTests` 48.7 | 54 `{ false }` settles of 2–20 turns, two boards a test, around the pinned `takesArticle` landings (C1 — S-3 keeps their pace); VX-1260's R4 already moved five pins onto the landing's own end. The remaining sites' events: the landing's DONE or the board's frames after it — **NOT NAMED** per site; the board mounts live panes (editor seam reading owed) | ≈ 15–25 s (READING) | free (since `vx-1170`'s latest tip) | test-side | NOT TRACED |
| **H** | **Write's take panel's fixed turns**: `WriteTakesPanelRoutedCommandTests` 34.1 (25.9 alone at VX-1261) | 21 fixed-turn sites beside event waits around the take panel's sheet | ≈ 8–12 s (READING) | free | test-side | NOT TRACED |
| **I** | **Find and replace's drained turns**: `FindAndReplaceTests` 15.5 | 25 `pump()` calls — six SYNCHRONOUS nested run-loop slices each (no main-queue block runs inside one) — after each step | ≈ 8–10 s (READING) | free | test-side | NOT TRACED past the helper |
| — | **Not levers here** | Write's settle-hop family (`ModeSwitchFeelTests` 49.6, `NoteOpenLandingTests` 49.3, `LandingOffsetTests` 16.5, `ModeSwitchCarryTests` 9.3): no readable end of the hop — VX-1261's L6, a **seam** (`HostedEventWait.swift`'s header); the pinned landings (CLOCK-PIN, S-3); the real services' settle debounce (L7, a seam); VX-229/VX-257's 150 drained turns (`CommentPanelReleaseTests` 33.5, `CommentPanelHostLeavingTests` 14.0 — L8, after L1's holder; a shorter bound alone is forbidden); the seeds (unit 4's template) | — | — | — | — |

**YIELDED today (a file an open branch has changed; their seconds for VX-1266's remainder):**
- **Only because of the polish round (`vx-1232`), free at its merge:** `MembershipChoiceTests` 20.1 s (`settle(until: { false })` — 60 rounds of 10 yields — after every act; TURN) · `BookMastheadModeRowTests.swift` 28.6 s (`BookMastheadModeRowMountedTests` 19.5 + `BookMastheadMountedTests` 9.1; row F) · `DeadVocabularyTests` 9.4 s (row B) · `BookOutlineLandingTests` 66.9 s (CLOCK-PIN with `{ false }` settles between steps — mostly pinned landings) · `LanePlusLandingTests` 9.8 s (`MintArrivalScrollTests`).
- **Because of Takes & Compare (`vx-1170`):** `TakesExpansionMemoryTests.swift` 46.1 s (`TakesSeededEntryLandingTests` 35.7 + `TakesExpansionRemountTests` 10.4; CLOCK-PIN) · `TakesFindBoardTests` 11.9 s.
- `vx-1323` fences none of these.

**RECOMMENDED (for the ruling):** build **row A** in this session — every site traced, one mechanism already measured on the same surface (L2: −74.6 %), five free files and one new helper, ≈ 50–55 s off a whole run; then **row B** if the bitmap format check holds (mechanical, verdict byte-identical), ≈ 15–22 s. **Row C** after its paging event is traced, with the hold's app line to her (or the hold's wait kept). **Rows D–I** each need a trace this session has not made (E and G through the editor seam, TEXTKIT2 owed): a later session, or VX-1266's remainder ticket with this table's rows — not built on a reading.

## FOR THE ORCHESTRATOR (at PROPOSAL)

1. **The ruling asked:** which rows of THE LEVERS TABLE are built. Recommended: A now (traced), B next (after its format check), C after its paging trace; D–I not built on a reading.
2. **An app line offered for row C (A-1324-5, not built):** `LibraryPlaceScroll.endHold()` gains `trace("hold ended")` — the existing DEBUG `trace` (`LibraryPlaceTrace`), no release effect — so the "no late snap" absence check waits for the hold's end instead of a fixed 1.0 s. Without it that one wait stays.
3. **Piece 1 found a second leak, not only the one F-1324-3 named:** tests that start DEV-variant services (`Phase9cAuthWiringTests`, `FirstRoundRoadTests`, `ProdTestRoadTests`, `TypedUnlockRetryOccasionTests`) write `IdleCommitSweepMark.Variorum-dev` — the Debug app's LIVE sweep mark (the Debug app runs the dev store) — and `IdleSweepMarkTests` removes both marks every run. The trait now covers both. What that did to her Debug app until now: its next idle sweep's window started from a test's cutoff (the store is replaceable content; the sweep's posture is "losing a mark merely widens the next sweep", and a test-advanced mark NARROWS it — idle insurance commits for dev-store notes touched in the skipped window were not asked). A line for VX-1320's closing, not a new ticket unless you judge it one.
4. **Piece 1's residual** (PIECE 1, "What stays a reading") — the strict road is product-side (the scheduler handed the test bootstrap's defaults); offered, not needed.
5. **The window (piece 5), after the ruling:** piece 1's leg (16 TYPE entries; the Debug domain exported around it; the probe mutants), and each built row's alone legs (three a side, a knob switching the old fixed wait back on, a QUIET machine), the audit and the forced legs. One product set at the final tree; none is kept now (`vx1324-u5b-after` deleted at your word).
6. **The kept log's reader** is text under `probes/` (A-1324-1); nothing in `~/dev/variorum` was written.

## THE BUILD TO A-1324-26 — rows A and B (NOT STARTED: this session returned at its context line; the plan below is for the session that builds them)

**Neither row mounts a pane or the editor** (row A mounts `LibraryCatalogView`, row B a calm button and a source scan), so `notes/TEXTKIT2_NOTES.md` is not owed for them (the brief's rule; said here as the ruling asks).

**Row A — one new file, `App/Variorum/VariorumTests/LibraryCatalogEventWait.swift`, in the Library rig's shape (L2, `notes/plans/vx-1261/unit-3-slow-classes.md`, PIECE 2; the rig in `LibraryControlsFlowTests.swift` untouched):**
- `@MainActor enum LibraryCatalogEventWait` with `wait(_ event: String, _ window:, _ hosting:, model: LibraryCatalogModel, theme: ThemeStore, settings: ThemeSettings, old seconds: TimeInterval, landed: () -> Bool = { true }, reads: () -> String) async throws`: turns of `HostedEventWait.turn`, each followed by one more forced draw (`HostedEventWait.draw`) and a read; it returns when `landed()`, the catalog's reads have all landed (`model.listedGeneration == model.searchGeneration && model.listedQuestion == model.askedQuestion` — the model's seams, confirmed at `LibraryCatalogModel.swift` lines 440, 522, 833–834), the theme holds the test's settings (`theme.settings == settings`, read from the store before the mount), AND `reads()` equals the value a turn before, also taken after landing; minimum two turns; bound `HostedEventWait.bound`; expiry fails BY NAME through `#require` ("‹event›: not landed and held still within 10 s — the act's event …; reads asked/listed generation …; the theme landed …; last ‹reads›").
- **Three knobs, env-read once, every one OFF in an ordinary run and never passed by a gate or a skill:** `VARIORUM_LIBRARY_FIXED_SETTLE=1` — each call runs the site's OLD fixed settle of `seconds` instead (the like-for-like measuring road on one product set, A-1324-23 (2)'s precedent); `VARIORUM_LIBRARY_WAIT_AUDIT=1` — after each wait keep turning for the site's old `seconds` and record an issue by name if `reads()` or the model facts moved; `VARIORUM_LIBRARY_WAIT_LISTING_HOLD=<ms>|never` — every listing read the test did not await (the mount's own) held through the model's DEBUG `listingAnswerGate` (`LibraryCatalogModel.swift:531`), its generation recorded before the test's own awaited searches so those are exempt (the rig's `ListingHold`, rebuilt in the new file).
- **Per suite, each private `settle(…, seconds)` call replaced at its site by the wait, `seconds` passed as the old value; the private settle helper kept only as the knob's old road or removed if unused; every `#expect`/`#require` line byte-identical (L2's whitespace-normalized script check over the file before and after):**
  - `VX350SearchToggleMountTests` — 7 sites a voice (`:103` mount 1.2 s; `:116` conditional close, `:126` open, `:140` ×3 typed, `:151` focus, `:158` close, 0.5 s each); reads: `LibraryPanelOracle` root/controls/searchField/searchToggle frames + `model.searchFieldOpened`, `model.query`.
  - `VX895SearchFacetHeaderTests` — `withMountedSearch` `:158` mount 1.0 s, `:162` after the awaited search 0.8 s; `pick` `:177` after `pickScope` (the click's own render — a draw) and `:179` after the awaited search, 0.4 s each; reads: `LibrarySearchDrawnOracle` slots `.groupsHeader`, `.countsLine`, `.echo` for the session + `model.searchState.scope`, `model.isSearching`.
  - `SearchBandQuoteBesideATagTests` — `:164` mount 1.0 s; `ask` `:168` 0.6 s; reads: drawn `.countsLine`, `.echo`.
  - `SearchEmptyAnswerSentenceTests` — `:158` mount 1.0 s; `ask` `:112` 0.6 s; reads: drawn `.emptyAnswer`, `.countsLine`.
  - `VX349ListHeaderRestTests` — `:154` mount 1.5 s, `:177` after the clip scroll 0.8 s (PIXELS): reads: `LibraryPanelOracle.notesRegionFrame` + a digest of the cached bitmap (the file's own `Pixels(hosting)` capture, hashed), so the pixels must hold across one more draw.
- **The old-to-new table** in this record (each site: file:line, old seconds, the event, the reads), and **the forcings as L2 did them:** the audit leg (0 moved over every wait of the five suites); the late leg (the mount's read held past the old mount settle — green, later); the never leg (red by name at the mount's wait, once per case).

**Row B:**
- `CalmButtonDisabledFaceTests`: first the format check — the cached rep is 8 bits a sample, 4 samples a pixel, its colour space sRGB (as `colorAt(…).usingColorSpace(.sRGB)` reads it); then compare through `bitmapData` bytes (`memcmp` a row) where the format holds, the old per-pixel road where it does not; a probe pin compares the two roads pixel for pixel on every rep the suite draws (identical, or the bulk road is not built). The 8 fixed run-loop slices before each `cacheDisplay` are NOT touched (not traced to an event).
- `NoLiteralColourTests`: each file's needles as one compiled pattern (escaped literals, alternation), the matches mapped back to the needle so the report lists the same (file, needle) pairs in the same order; verdict and failure report byte-identical on the tree (both roads run once in the probe and compared); a constructed offender in the scan's reach still caught.

**Then:** the probe (scratchpad only, `ZZU5b…`, kept as text under `probes/`): piece 1's mutants (a copy of the trait whose put-back is a no-op; one without the hop; a reaching suite's body run bare against inside the trait, the marks planted first) and row B's two-road comparisons; the WINDOW PLAN (piece 1's leg — 16 TYPE entries, the Debug domain exported before and after; the probe; rows A and B alone, three launches a side, the fixed-settle knob off and on alternating, a QUIET machine; the audit, late and never legs); the fence re-checked; then WAITING for the one build at the final tree (made in a pinned checkout, A-1324-25).
