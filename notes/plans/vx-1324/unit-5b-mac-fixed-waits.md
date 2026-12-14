# VX-1324 UNIT 5, SESSION 5b — the Mac's other fixed waits, measured first; and the idle-commit sweep mark (VX-1266; VX-1320's remainder, F-1324-3)

**NOT DONE (first line, kept current):** everything below is in progress; nothing is built, nothing has run hosted, no wait is converted (none will be before the architect's ruling on PIECE 3's table).

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 5 BRIEF, SESSION 5b; its BINDING PRINCIPLES (S-1…S-6, VX-1260's H-1…H-5), A-1324-1…23 (A-1324-5: no app code; A-1324-4: the fence), F-1324-3, the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**THE QUIET RULE:** immediately before any `xcodebuild`, `swift build` or `swift test`, `[[ -e App/Variorum/DerivedData/vx1324-QUIET ]]` is checked in this worktree; if it exists nothing starts. The flag is the orchestrator's alone.

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none. **Products:** none built yet (mine go to `App/Variorum/DerivedData/vx1324-u5b-…`, one set at a time).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; VX-1260's H-1…H-5; `HostedEventWait.swift`; `vx-1261/unit-1-profile.md`; `vx-1261/unit-3-slow-classes.md` L2 whole; session 5a's record; `KeptDefaults.swift`, `KeptDefaultsTests.swift`) | DONE. `TEXTKIT2_NOTES.md` §0, §3's macOS 27.0 findings and §4 are owed before any pane- or editor-mounting suite is touched (PIECE 4, after the ruling) |
| F | The fence (A-1324-4), before the first edit of each file | IN-PROGRESS — below |
| 1 | The idle-commit mark (F-1324-3): trace, the put-back trait on the suites that compose the app's services, the guard at the composition, the pin | IN-PROGRESS — **COMPILED (MEASURED):** `xcodebuild build-for-testing` (scheme `Variorum`, `platform=macOS`, Debug) at `5e03bd4d2` (its App code = `d0c6829d7`'s: `git diff d0c6829d7 5e03bd4d2 -- App Sources Package.swift` empty) into `DerivedData/vx1324-u5b-after`, 23:49:58 → `** TEST BUILD SUCCEEDED **` 23:59:13 (load 31–40 at the start, other efforts' work beside it); no warning on a line this session wrote (four in touched files, each on an older `try` line); log `DerivedData/vx1324-u5b-after-build1.log`. The product set (3.3 GB) DELETED at the orchestrator's word: piece 1's hosted leg rides the window after the ruling, on the final products. **PENDING:** the hosted leg (the pins and the 14 suites green, the guard silent, the Debug domain 0 keys changed); the record's PIECE 1 section. Earlier: **WRITTEN (PAUSED 2026-12-13 23:4x at the orchestrator's word).** Built in the tree: `KeptIdleSweepMarks.swift` (the trait `.keptIdleSweepMarks` — 5a's `KeptDefaults(appKeys:)` naming both variants' marks, a task-local scope flag, one hop through the main actor before the put-back; no line of 5a's files changed) and `KeptIdleSweepMarksTests.swift` (four pins: the keys, a real sweep inside the scope with the dev mark removed → both planted values back, the guard's scope decision, a write queued on the main actor before the scope ends landing before the put-back); `KeptIdleSweepMarks.expectKept()` before all 16 test-side `AppServices(` compositions and before `IdleSweepMarkTests`' one scheduler with default persistence; `.keptIdleSweepMarks` on the 14 suites that reach them (fence re-checked clean for all 14 files first). **Next:** ONE build (`build-for-testing` into `DerivedData/vx1324-u5b-…`) for the compile check, at the slot the orchestrator gives; then the record's PIECE 1 section (the trace written out, the residual window, the window leg); then piece 2. The earlier trace notes: (2026-12-13 ~23:30). **Found so far (TRACED):** the mark is written only by `IdleCommitScheduler.sweepNow()` (default `saveMark` → `UserDefaults.standard`), which `AppServices.start()` launches as a main-actor task; `stop()` cancels it, and GRDB's async read checks cancellation at its start and cancels statements in flight (`SerializedDatabase.execute`), so after `stop()` a sweep writes only if its second read had already returned. Test-side `AppServices(` compositions: 16 sites in 10 files. Suites that compose AND start (the mark can move): `Phase9cAuthWiringTests` (real + dev), `FirstRoundRoadTests` (real + dev), `ProdTestRoadTests` (dev), `SyncReachabilityTriggerTests`, `TypedUnlockRetryOccasionTests`, and through `FirstRoundWorld.composeServices` — `FirstRoundAfterTheActTests`, `FirstRoundAfterTheReopenTests`, `FirstRunDrillTests`, `OfflineTypedUnlockRetryRoadTests`, `PairFollowDoneDurableTests`. Compose, never start: `SyncBeforeRoundTests`, `HostedSyncStatusReadTests`, `SyncWalkFenceTests`. The scheduler with default persistence: `IdleSweepMarkTests` (`Phase8ServicesTests.swift`) REMOVES both marks in and out — the Debug app's own dev mark included. **Next:** the design (a new trait file composing 5a's `KeptDefaults` with a task-local kept flag, no line of 5a's files changed; the guard at each composition site; a main-actor hop before the put-back; the residual window said plainly), then the edits after a fence re-check, the pin, one build |
| 2 | The account, from the kept log (headless) | DONE (this commit) — PIECE 2 below; the readers kept as text (`probes/u5b-account.py.txt`, `u5b-tables.py.txt`, `u5b-vocab.py.txt`) |
| 3 | THE LEVERS TABLE, then RETURN with PROPOSAL | IN-PROGRESS — tracing the candidate rows' sites |
| 4 | The build, to the ruling | NOT-STARTED — waits for the ruling |
| 5 | The window plan, READY | NOT-STARTED |

## FENCE CHECK (A-1324-4)

- **Before the first edit (2026-12-13, after `git fetch origin`):** the open branches on the remote — `vx-1170-takes-compare-follow-ups` `a2b072613` (67 files against main), `vx-1232-lanes-tags-polish-2` `9e791b3de` (83), `vx-1323-tag-delete` `6690e92d6` (20), and `vx-1236-course-findings-intake`, `vm-271-phone-editor-design` — 37 distinct files under `App/Variorum/VariorumTests/` between them. None of piece 1's candidate files is among them: `FirstRoundRoadTests`, `Phase9cAuthWiringTests`, `SyncBeforeRoundTests`, `ProdTestRoadTests`, `TierAndOnboardingTests`, `SyncWalkFenceTests`, `Protection/SyncReachabilityTriggerTests`, `Protection/TypedUnlockRetryOccasionTests`, `Protection/FirstRoundAfterTheActTests`, `Protection/FirstRoundAfterTheReopenTests`, `Phase8ServicesTests`, `KeptDefaults*`. Every further file is checked before its first edit and listed here. **YIELDED: none yet.**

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
