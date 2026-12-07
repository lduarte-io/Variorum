# VX-1261 UNIT 4 — the phone's run, profiled (VX-1266; reduced to its account, A-1261-14)

**NOT DONE (first line, kept current):** piece 3 (the levers table) not yet written. Nothing is built for the phone and nothing will be (A-1261-14: notes only — no build, no test run, no simulator, no stage). Piece 3 of the brief (building the ruled levers on a simulator) is NOT this session's.

The brief is `notes/plans/vx-1261-faster-test-runs.md`, UNIT 4 BRIEF, pieces 1 and 2 only, and its piece 3's levers table without the build, as reduced by **A-1261-14**. S-1…S-6, the ENVIRONMENT TRAPS and the FINDINGS F-1261-1, -6, -7 bind. Evidence classes on every claim: **MEASURED** (the kept phone log, or a record quoting a run's own line) · **TRACED** (code read by me) · **READING** (not shown) · **COUNTED** (a pattern count over the test sources by a script — what a script found by pattern, not a parse; its error is stated where it is used).

**Runs I started that are still alive:** none, and none will be (this unit runs no process but read-only scripts over a log and the sources). **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's A-1261-14, F-1261-1/-6/-7, LIVE STATUS rows 2, 2w, 3, ENVIRONMENT TRAPS, UNIT 4 BRIEF; unit 1's record, pieces 1–2; unit 2's record — the holder, the trigger, the teardown as built; `LeftWindowsLetGo.swift`; VX-1260 unit 4's phone rows R6, R7 and Table 3; the phone target's harness `MobileSurfaceDriver.swift`, `MobileRenderedPixels.swift`, `MobileEditorTestSupport.swift`, and the slow suites' files as cited below) | DONE |
| 1 | Piece 1 — the account (the phone run's 927 s, whole) | DONE (this commit) — the tests are the run to 0.52 s; 80 % of their seconds are fixed `settle(N)` turns (COUNTED); the twenty suites and fifty tests classed; no late stretch (a turn 22.9 → 23.1 ms between halves); the leg's 6-min hang after the verdict (VX-1313) |
| 2 | Piece 2 — what carries over (the Mac's two shapes on the phone) | DONE (this commit) — (A) NO as a cost: the shared harness already empties its window at every test's end, the Mac's trigger has no road (no `@AppStorage` anywhere), and the log shows no reacting; nine files' windows keep content (hygiene). (B) YES: fixed `settle(N)` after every act, the phone's dominant shape |
| 3 | The levers table (ranked by seconds; nothing built) | PENDING |
| 4 | The readers kept as text under `notes/plans/vx-1261/probes/`; `git status --porcelain` empty | PENDING |

## THE EVIDENCE READ (READ ONLY; nothing copied but numbers and short lines)

`~/dev/variorum/App/Variorum/DerivedData/vx1260-evidence/gate/phone/`: `phone.log` (765,629 bytes, 4,928 lines), `meta.txt`, `assert.txt`, `phone-xcodebuild-hang.sample`, `phone.xcresult` (incomplete — no `Info.plist`; xcodebuild was stopped before it wrote the bundle).

- `meta.txt`: START 2026-12-06 18:25:00, load 1.96 4.47 3.99; device `03115B27-…` (a fresh iPhone 17 Pro, iOS 26.2, booted 18:19, `intelligencetasksd` disabled, settled — VX-1260's gate row 8); products `vx1260-final-phone`, tree `4029b6e47`; xcodebuild exit 143 (stopped); END 18:46:55, load 1.75 1.77 2.30; assert exit 0.
- **The tree that ran is the tree I read:** `git diff 4029b6e47 HEAD -- App/Variorum/VariorumMobileTests App/Variorum/VariorumMobile App/Variorum/Shared Sources` is empty, so every TRACED line below is the code that produced the log.
- The run's own line: "━ Test run with 1335 tests in 239 suites passed after 926.653 seconds with 6 known issues."
- `assert-tests-ran` read the console log (the bundle could not be read): "executed 1320 (passed 1320, failed 0, expected failures 0) - skipped 0 - from the console log (distinct names; may undercount)", GREEN.

## PIECE 1 — THE ACCOUNT (MEASURED from the kept log unless marked)

**The run's 926.653 s are the tests' own durations, to half a second.** The log's 1,322 test end lines sum to **926.134 s**: 1,282 plain tests 752.8 s and 40 parameterized tests (108 cases) 173.3 s — unit 1's trap holds here too: a parameterized test's end line says "with N test cases" and begins with a zero-width space. **0.52 s of the run lies outside every test's reported duration.** The counts close: 1,322 executed + 13 skipped = the line's 1,335 (the 13 are one skipped suite, "VM-66 — the speed tests run her paths …", gated by `TEST_RUNNER_VM66_PERF=1` — VM-241's suite); 238 suites with tests + that one = 239. `assert-tests-ran`'s 1,320 is its "distinct names" count: two test names occur in two suites each (`thePlanStaysCheapAtTwentyThousandBlocks()`, `nothingSeededIsJournalShaped()`).

- **One test at a time:** no test starts while another is open (the log's start and end lines, in order).
- **No gap anywhere.** The test lines carry no clock; the app's 1,410 timestamped lines do. At the 116 test ends bracketed by two app timestamps under 0.5 s apart, the wall clock since XCTest's "Test Suite 'All tests' started at 2026-12-06 18:25:07.513" minus the running sum of test durations stays between −0.19 s and +0.55 s, and is 0.55 s at the last test. Not at suite boundaries, not late in the run.
- **The number is stable across runs.** Run records of the last two weeks quote whole phone runs of the same 1,335 tests in 239 suites at 929.1, 930.7, 931.4, 933.7 and 959.3 s (MEASURED in those records; their logs were not read here).

**Outside the run line — the gate's phone leg, whole (MEASURED: `meta.txt`, the log, the hang sample's header and stack; VX-1260's gate row 8):**

| Span | Seconds | What |
|---|---|---|
| 18:19 → 18:25:00 | ≈ 360 | a fresh iPhone 17 Pro iOS 26.2 created, booted by UDID, `intelligencetasksd` disabled, settled to load 2.0 — the protocol's five-minute settle, outside xcodebuild |
| 18:25:00.558 → 18:25:07.513 | 7.0 | xcodebuild starts (the sample's "Launch Time"), installs and launches the host on the simulator; XCTest's "All tests" line |
| 18:25:07.513 → 18:40:34.22 | 926.7 | **the run** (its own line 926.653; the tests 926.134) |
| 18:40:34.22 → 18:46:52 | ≈ 378 | **xcodebuild never exits.** After the verdict, two "IDESchemeActionSDKRecord: operatingSystemBuild = <DVTBuildVersion 24A94232>, error = invalidDigitCount(94232)." lines, then nothing; six minutes at 0 % CPU, the main thread parked in `-[Xcode3CommandLineBuildTool waitForBuildWithBuildLog:…]` → `CFRunLoopRun` → `mach_msg` (all 2,286 samples); sampled at 18:46:52 and stopped by its own PID ("** BUILD INTERRUPTED **", exit 143). The result bundle was never written (no `Info.plist`), so the verdict was read from the console log. VX-1313 |
| → 18:46:55 | ≈ 3 | the runner's end |

So the leg held the stage about 22 minutes for a 15.5-minute run: 6 minutes of the simulator's preparation before it, 6.3 minutes of the hang after it. Whether xcodebuild hangs this way on every phone run is not known from one log (the other records' phone legs do not say).

**By size (all 1,322 tests):** 43 tests of 5 s or more take 329.8 s; 218 of 1–5 s take 521.6 s; 239 of 0.05–1 s take 56.1 s; 822 under 0.05 s take 18.6 s. **By concentration:** the 10 slowest suites 396.1 s (43 %), the 20 slowest 575.3 s (62 %), the 50 slowest 818.2 s (88 %); the 10 slowest tests 115.9 s (13 %), the 50 slowest 362.8 s (39 %), the 100 slowest 545.9 s (59 %).

### Where the seconds go, by class (COUNTED on the sources, set against the log's durations)

**The phone has one dominant wait: `settle(N)`, a fixed count of turns** (TRACED: `MobileSurfaceDriver.swift`, `HostedSurface.settle(_:)`, and `MobileRenderedPixels.swift`, `SceneHostedSurface.settle(_:)`). Each turn is `Task.sleep(for: .milliseconds(20))`, a `Task.yield()` and a forced layout pass ("load-bearing": a `LazyVStack` materializes no rows until its scroll view has laid out). Both harness entries, `withHostedSurface` and `withSceneSurface`, settle 20 turns at the mount before the test's body runs; the bodies then settle a fixed N after each act. The source holds 573 `.settle(` sites in 54 files (COUNTED); by N they run `settle(40)` 252 times in the source, `settle(30)` 122, `settle(60)` 38, `settle(50)` 38, `settle(20)` 40, `settle()` 21, `settle(10)` 23, `settle(1)` 20 (the steps of predicate loops), others a handful.

**A turn costs about 23 ms** (MEASURED ÷ COUNTED): over the 139 tests whose counted turns explain them (≥ 100 counted turns, no fixed sleep, no unresolved loop, not over-read), a test's seconds divided by its counted turns has median 22.96 ms, quartiles 22.76 and 23.93 ms. 20 ms of it is the sleep. The account below prices a turn at 22.9 ms.

**The method, said plainly** (`probes/u4-floor.py.txt`): for every function in `VariorumMobileTests` the script counts the turns of `.settle(N)` (no argument = 20), `settleBar` (12) and the fixed `Task.sleep`s, adds those of the helpers it calls (same file first), multiplies a loop's body by a literal count (`0..<N`, an array literal, a file-level `let` array) and treats a loop that can `break`, `return` or carries a `where` as an event wait (counted 0). Executed tests are matched to their function by suite file and name and multiplied by their cases. It over-reads where a helper name resolves wrongly or a loop multiplies a body that returns early: 11 tests are counted at more than 1.15 × their duration (80 s over-read in all), so each test's counted seconds are CAPPED at its own duration. A loop over a computed array is counted once (it under-reads `MobileSettingsGearTests`' roots, for one). The split below is an estimate of that precision.

| Class (unit 1's) | Tests | Seconds | Share | What it is |
|---|---|---|---|---|
| **TURN** — fixed `settle(N)` turns in mounted tests | 315 | **740.8** (655.8 at the 20-ms sleep alone) | **80.0 %** | the mount's 20 turns and the fixed settles after every act — 952 explicit calls and 396 harness mounts executed (COUNTED) |
| FIX — fixed `Task.sleep`s in those tests | (in the same tests) | 35.2 | 3.8 % | `MobileNoteOpenOnceTests` 7.6 s (VX-1298's absences), `MobileFilterRowGeometryTests`' mount rig 5.6 s (twenty 20-ms sleeps — turns in all but name), `MobileRefusalLineTests` 5.0 s (VX-1297's 1.2-s hold), the rest under 1 s a suite |
| MOUNT — the rest of those tests' seconds | (in the same tests) | 37.6 | 4.1 % | building the surfaces and stores, the acts, the pixel and accessibility reads |
| SCAN — source scans | 5 tests (in 5 suites of 18 tests) | 32.9 | 3.5 % | `noPhoneSourceRendersARawError` 15.5 s, `noErrorsDumpIsLoggedInPublic` 10.6 s, `noPhoneViewPaintsALiteralColour` 3.5 s, `nothingUserFacingNamesTheMac` 1.6 s, `noPhoneStringLiteralSaysSmart` 1.5 s |
| SEED — the seeder's own pins | 24 | 18.1 | 2.0 % | `MobileFirstWriteFurnitureTests` 12.3 s (the first write's seed, one per test), `SampleLibraryManifestTests` 5.7 s (Sherlock seeded twice, Encryption once); the seed is these tests' claim |
| WORK — the perf fixtures and walk | 13 | 16.7 | 1.8 % | `PerfWorlds.big` and `.nineWings` built once per host by the first test that asks (5.3 s, 4.8 s); the 100k walk's measured steps (5.9 s) |
| Everything else — 952 tests that mount nothing the script sees | 952 | 44.9 | 4.8 % | model, query and rule tests |
| **Total** | 1,322 | **926.1** | 100 % | |

The Mac's other classes, on the phone: no CLOCK-PIN or CLOCK-SIT suite reaches the twenty slowest (READING, from VX-1260 unit 4's Table 1 — the phone's product clocks M1–M7 — and Table 3's T6 row: the phone's tests inject or throw those clocks at ≈ 41 sites); SERV has no phone member (no real-services drill); NEVER (a wait that runs to its bound in every run) was not looked for — the predicate waits' bounds are not in the log.

### The twenty slowest suites (Ev.: T = TRACED, the test or its helper read by me; C = COUNTED, classed by the pattern count, not read line by line)

| # | Suite (TYPE) | Tests (cases) | Seconds | First order | Fixed waits counted (s) | Class | Also | Ev. | What the seconds are |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `MobileNoteTrayTests` | 19 | 61.9 | 584 | 61.7 | TURN |  | T | the slowest test read: the mount's 20 turns, then `settle(40)`/`settle(60)` after every activation (the stack sheet, Lenses, the lens, Done, Blocks, Leaving, the disclosure, Put back) — 620 turns, its whole 13.9 s |
| 2 | `MobileBlockSelectionTests` | 14 | 53.1 | 37 | 52.3 | TURN |  | T | `settle(40)` after the mount and after every pick and verb, `settle(80)` after the confirm's write-back, `settle(60)` after a refresh |
| 3 | `MobileScreenEdgeGroundsTests` | 7 (12 cases) | 51.1 | 837 | 48.7 | TURN | SWEEP | T | scene-hosted and drawn to pixels; `settle(40)` at the mount, `settle(50)`/`settle(60)` after each activation, push and tab, `settle(30)` after a scroll; each case light and dark |
| 4 | `MobileNoteTopRowTests` | 6 (12 cases) | 37.8 | 575 | 37.0 | TURN | SWEEP | C | fixed turns explain 98 % of its seconds (COUNTED); not read line by line — Write mounted per case (voice or dark); fixed settles between acts, a predicate wait (`settleUntil`) at some |
| 5 | `MobileTabBarTests` | 13 | 37.1 | 968 | 36.2 | TURN |  | C | fixed turns explain 98 % of its seconds (COUNTED); not read line by line — the shell mounted per test; fixed settles after each tab, push and message |
| 6 | `MobileFilterTests` | 12 | 36.2 | 284 | 36.1 | TURN |  | C | fixed turns explain 100 % of its seconds (COUNTED); not read line by line — the Library mounted per test; fixed settles after each filter door |
| 7 | `MobileTrashTests` | 21 | 35.0 | 1101 | 34.7 | TURN |  | C | fixed turns explain 99 % of its seconds (COUNTED); not read line by line — the Trash room mounted per test; fixed settles after each door and confirm |
| 8 | `MobileVersionsTests` | 17 | 31.9 | 1197 | 31.5 | TURN |  | C | fixed turns explain 99 % of its seconds (COUNTED); not read line by line — the Versions room mounted per test; fixed settles after each door and confirm |
| 9 | `MobileShelfRenderedLayoutTests` | 10 (10 cases) | 26.8 | 878 | 25.9 | TURN | SWEEP | C | fixed turns explain 97 % of its seconds (COUNTED); not read line by line — the shelf mounted at eight screen sizes (one case each); fixed settles per size |
| 10 | `MobileWriteScrollAuthorityTests` | 8 | 25.2 | 1307 | 20.8 | TURN |  | C | fixed turns explain 83 % of its seconds (COUNTED); not read line by line — Write mounted per test; fixed settles after each scroll, return and keystroke |
| 11 | `MobileFilterRowGeometryTests` | 7 | 25.1 | 277 | 22.4 | TURN | SWEEP | T | its own rig `withHostedRow` mounts with twenty 20-ms turns (a `Task.sleep` loop the script counts as sleeps); 3 widths × 5 text sizes (× 2 voices in some) |
| 12 | `MobileFaintOnDoorsRenderedTests` | 3 (10 cases) | 21.7 | 270 | 21.2 | TURN | SWEEP | C | fixed turns explain 98 % of its seconds (COUNTED); not read line by line — scene-hosted, drawn to pixels and read for contrast; each case voice × dark |
| 13 | `MobileSettingsGearTests` | 5 | 19.2 | 846 | 19.0 | TURN | SWEEP | T | 3 roots × 2 voices, each mounted (20 turns) and settled 30 turns — a loop over a built array the script does not resolve |
| 14 | `MobilePhoneControlsTests` | 13 | 17.4 | 622 | 17.4 | TURN |  | C | fixed turns explain 100 % of its seconds (COUNTED); not read line by line — controls mounted per test; fixed settles |
| 15 | `MobileRootTopGivesWayTests` | 5 (4 cases) | 17.4 | 820 | 16.3 | TURN | SWEEP | C | fixed turns explain 94 % of its seconds (COUNTED); not read line by line — the Library mounted per voice; fixed settles after each scroll |
| 16 | `MobileDeletionTests` | 13 | 16.8 | 174 | 16.2 | TURN |  | C | fixed turns explain 97 % of its seconds (COUNTED); not read line by line — rooms mounted per test; fixed settles after each door and confirm |
| 17 | `MobileProtectionPassphraseTests` | 6 | 16.7 | 677 | 16.6 | TURN |  | C | fixed turns explain 100 % of its seconds (COUNTED); not read line by line — the protection screens mounted per test; fixed settles after each door |
| 18 | `MobileNoRawErrorPinTests` | 2 | 15.5 | 768 | 0.0 | SCAN |  | T | the phone app's 101 source files (1.94 MB) through a comment stripper that walks an `Array` of `Character`s and builds a `String` at every position (`has(_:)`), Debug-built |
| 19 | `MobileRefusalLeavesItsNoteTests` | 5 | 15.1 | 792 | 14.2 | TURN |  | C | fixed turns explain 94 % of its seconds (COUNTED); not read line by line — Write mounted per test; fixed settles after each refusal and leaving |
| 20 | `MobileLibraryPagingTests` | 4 | 14.4 | 380 | 11.4 | TURN |  | T | a scroll walk with `settle(6)` per step (an event-ended loop), then fixed `settle(40)` after each act |

**The twenty slowest suites by primary class:** 575.3 s: TURN 19 suites 559.7 s · SCAN 1 suite 15.5 s

### The fifty slowest tests (the class is the suite's unless a column says more; "×N" = a parameterized test's cases)

| # | Seconds | Order | Test | Suite (TYPE) | Fixed turns counted | Class | Also |
|---|---|---|---|---|---|---|---|
| 1 | 15.51 | 768 | `noPhoneSourceRendersARawError()` | `MobileNoRawErrorPinTests` | — | SCAN |  |
| 2 | 13.95 | 601 | `puttingATakeBackClearsTheLensChipsFallbackMarker()` | `MobileNoteTrayTests` | 620 (13.9 s) | TURN |  |
| 3 | 11.72 | 49 | `theExitFollowsTheActsOutcomeNotTheListingsReRead()` | `MobileBlockSelectionTests` | 520 (11.7 s) | TURN |  |
| 4 | 11.57 | 272 | `theNoteTopsMarksClearTheirFloors(dark:)` ×2 | `MobileFaintOnDoorsRenderedTests` | over-read (2180 counted; capped at the test) | TURN | SWEEP |
| 5 | 11.45 | 884 | `theWritingRoomHoldsOnEveryScreen(size:)` ×8 | `MobileShelfRenderedLayoutTests` | 480 (11.0 s) | TURN | SWEEP |
| 6 | 10.90 | 841 | `aScrolledPagesWordsStayOutOfTheStatusBar(dark:)` ×2 | `MobileScreenEdgeGroundsTests` | over-read (600 counted; capped at the test) | TURN | SWEEP |
| 7 | 10.57 | 775 | `noErrorsDumpIsLoggedInPublic()` | `MobileErrorLogPrivacyPinTests` | — | SCAN |  |
| 8 | 10.51 | 50 | `theRealScreenWiresPickingToTheOneDeleteRoad()` | `MobileBlockSelectionTests` | 460 (10.5 s) | TURN |  |
| 9 | 10.25 | 840 | `onAPushedListThePaperRunsUpAndTheBarsRoomDown(dark:)` ×2 | `MobileScreenEdgeGroundsTests` | 420 (9.6 s) | TURN | SWEEP |
| 10 | 9.49 | 578 | `theHashOpensTheTagsInPlaceAndTheSameHashClosesThem(voice:)` ×2 | `MobileNoteTopRowTests` | 400 (9.2 s) | TURN | SWEEP |
| 11 | 9.40 | 842 | `aPagesWordsStopAtTheBandsFoot(dark:)` ×2 | `MobileScreenEdgeGroundsTests` | over-read (540 counted; capped at the test) | TURN | SWEEP |
| 12 | 9.13 | 277 | `theRowsMeasurementsAreOnTheRecord()` | `MobileFilterRowGeometryTests` | — (20-ms sleep loop 8.0 s) | TURN | SWEEP |
| 13 | 9.11 | 843 | `onTheReadPageItsOwnRoomFillsBothStrips(dark:)` ×2 | `MobileScreenEdgeGroundsTests` | 380 (8.7 s) | TURN | SWEEP |
| 14 | 8.67 | 971 | `theBarHasThreeCellsAThirdWideAndFiftySixTall()` | `MobileTabBarTests` | 384 (8.7 s) | TURN |  |
| 15 | 8.24 | 576 | `aShortPageAtItsFootNeverUndoesItsOwnTop(voice:)` ×2 | `MobileNoteTopRowTests` | 360 (8.2 s) | TURN | SWEEP |
| 16 | 8.01 | 604 | `leavingAPageClosesItsNoteAndSavepointsItOnce()` | `MobilePageLeavingTests` | 341 (7.8 s) | TURN |  |
| 17 | 7.64 | 580 | `theBookDoorIsGreyWhileTheNoteIsInNoBook(dark:)` ×2 | `MobileNoteTopRowTests` | over-read (800 counted; capped at the test) | TURN | SWEEP |
| 18 | 7.51 | 846 | `everyRootCarriesTheGearOnItsTopLine()` | `MobileSettingsGearTests` | 330 (7.5 s) | TURN | SWEEP |
| 19 | 7.41 | 40 | `pickingTwoBlocksAndConfirmingDeletesExactlyThoseTwo()` | `MobileBlockSelectionTests` | 300 (6.9 s) | TURN |  |
| 20 | 6.99 | 975 | `insideANoteTheBarIsGoneAndTheVersionsListingWearsIt()` | `MobileTabBarTests` | 300 (6.9 s) | TURN |  |
| 21 | 6.78 | 838 | `inANoteThePaperRunsToBothEdges(dark:)` ×2 | `MobileScreenEdgeGroundsTests` | 260 (6.0 s) | TURN | SWEEP |
| 22 | 6.66 | 662 | `aNoteInWriteWearsTheCreamSheChose(dark:)` ×2 | `MobilePhoneOwnLookTests` | 260 (6.0 s) | TURN | SWEEP |
| 23 | 6.59 | 284 | `theLibrarysFilterRowCarriesHerFiveDoorsAndEachSwitchesTheListing()` | `MobileFilterTests` | 290 (6.6 s) | TURN |  |
| 24 | 6.32 | 820 | `aRealScrollCondensesTheTopAndANudgeReopensIt(voice:)` ×2 | `MobileRootTopGivesWayTests` | 264 (6.0 s) | TURN | SWEEP |
| 25 | 6.30 | 587 | `aDeletedTakeComesBackAndTheReceiptSaysWhere()` | `MobileNoteTrayTests` | 280 (6.3 s) | TURN |  |
| 26 | 6.02 | 317 | `theTabRoadLeavesNoKeyboardOnAHiddenPage()` | `MobileHiddenPageKeyboardTests` | 250 (5.7 s) | TURN |  |
| 27 | 6.00 | 850 | `aNotesActionsOpenSettingsThroughTheWholeShell()` | `MobileSettingsGearTests` | 260 (6.0 s) | TURN | SWEEP |
| 28 | 5.98 | 383 | `aWingSwitchedWhileTheLibraryIsAwayIsHonouredOnTheReturn()` | `MobileLibraryPagingTests` | 250 (5.7 s) | TURN |  |
| 29 | 5.96 | 1115 | `thePurgeDoorsExistNowhereButInTheTrashRoom()` | `MobileTrashTests` | 260 (6.0 s) | TURN |  |
| 30 | 5.93 | 974 | `aPushedListWearsTheBarAndATabTapReturnsToThatRoot()` | `MobileTabBarTests` | 250 (5.7 s) | TURN |  |
| 31 | 5.91 | 588 | `aTakeCanBeEndedEarlyHereAndItAsksEveryTime()` | `MobileNoteTrayTests` | 260 (5.9 s) | TURN |  |
| 32 | 5.69 | 579 | `theSealAndTheDateHeadTheNoteSheet(voice:)` ×2 | `MobileNoteTopRowTests` | 240 (5.5 s) | TURN | SWEEP |
| 33 | 5.56 | 1310 | `aRelayoutAfterHerScrollUpNeverForcesTheRoom()` | `MobileWriteScrollAuthorityTests` | 200 (4.6 s) | TURN |  |
| 34 | 5.50 | 1211 | `theVersionsRowOpensTheRoomThroughTheWholeShell()` | `MobileVersionsTests` | 240 (5.5 s) | TURN |  |
| 35 | 5.43 | 976 | `theMessageLineClearsTheBarWhereverABarIsOnScreen()` | `MobileTabBarTests` | 230 (5.3 s) | TURN |  |
| 36 | 5.30 | 607 | `theMegaPostIsHundredKShapedWithChromeStaged()` | `MobilePerfFixtureTests` | — | WORK |  |
| 37 | 5.28 | 977 | `aWingLandingAfterAListWasLeftShowsTheBookcaseItself()` | `MobileTabBarTests` | 220 (5.0 s) | TURN |  |
| 38 | 5.21 | 575 | `theIconRowIsWhatStaysAsSheScrolls(voice:)` ×2 | `MobileNoteTopRowTests` | 220 (5.0 s) | TURN | SWEEP |
| 39 | 5.14 | 273 | `theLibrarySearchsPlaceholderClearsTheFloor(voice:dark:)` ×4 | `MobileFieldPlaceholderRenderedTests` | over-read (520 counted; capped at the test) | TURN | SWEEP |
| 40 | 5.11 | 627 | `theFieldIsAtLeastFortyFourTallAndGrowsWithItsText()` | `MobilePhoneControlsTests` | 224 (5.1 s) | TURN |  |
| 41 | 5.05 | 270 | `theFilterRowsUnchosenWordsClearTheFloor(voice:dark:)` ×4 | `MobileFaintOnDoorsRenderedTests` | 200 (4.6 s) | TURN | SWEEP |
| 42 | 5.04 | 271 | `theTrashsPromiseClearsTheFloor(voice:dark:)` ×4 | `MobileFaintOnDoorsRenderedTests` | over-read (520 counted; capped at the test) | TURN | SWEEP |
| 43 | 5.03 | 603 | `aNoteAskedForOnAPageSheLeftNeverStandsThere()` | `MobilePageLeavingTests` | 211 (4.8 s) | TURN |  |
| 44 | 5.00 | 589 | `theDeleteNowConfirmDrivesInsideTheRealBlocksSheet()` | `MobileNoteTrayTests` | 220 (5.0 s) | TURN |  |
| 45 | 4.82 | 611 | `theNineWingShapeSeedsEachWingItsOwnLibrary()` | `MobilePerfFixtureTests` | — | WORK |  |
| 46 | 4.79 | 292 | `theSortDoorRendersOnTheAllFilterOnly()` | `MobileFilterTests` | 210 (4.8 s) | TURN |  |
| 47 | 4.64 | 796 | `theListNeverMovesWhileTheLineShows()` | `MobileRefusalLeavesItsNoteTests` | 200 (4.6 s) | TURN |  |
| 48 | 4.58 | 47 | `thePickingDoorsSpokenNameHoldsTheWordItDraws()` | `MobileBlockSelectionTests` | 200 (4.6 s) | TURN |  |
| 49 | 4.58 | 46 | `whilePickingTheHeaderNeverDrawsOneWordOnTwoDoors()` | `MobileBlockSelectionTests` | 200 (4.6 s) | TURN |  |
| 50 | 4.56 | 283 | `theChromeScalesToXXXLargeAndThenHolds()` | `MobileFilterRowGeometryTests` | — (20-ms sleep loop 4.0 s) | TURN | SWEEP |

**The fifty slowest tests by primary class:** 362.8 s: TURN 46 tests 326.6 s · SCAN 2 tests 26.1 s · WORK 2 tests 10.1 s

### By tenth of run order — and does the phone run stretch late?

| Tenth | Orders | Tests | Seconds | Fixed turns (s, counted, capped) | Turn-dominated tests (≥ 100 counted turns) | Their seconds per counted turn, median (ms) |
|---|---|---|---|---|---|---|
| 1 | 1–132 | 132 | 70.0 | 63.1 | 11 | 22.9 |
| 2 | 133–264 | 132 | 28.8 | 22.8 | 6 | 23.2 |
| 3 | 265–396 | 132 | 148.7 | 102.9 | 19 | 22.9 |
| 4 | 397–528 | 132 | 20.1 | 9.3 | 3 | 23.1 |
| 5 | 529–661 | 133 | 182.7 | 150.5 | 25 | 22.9 |
| 6 | 662–793 | 132 | 120.1 | 89.3 | 18 | 22.9 |
| 7 | 794–925 | 132 | 151.8 | 137.0 | 23 | 23.9 |
| 8 | 926–1,057 | 132 | 55.3 | 45.4 | 9 | 23.7 |
| 9 | 1,058–1,189 | 132 | 73.6 | 58.9 | 14 | 22.9 |
| 10 | 1,190–1,322 | 133 | 74.9 | 61.6 | 11 | 23.1 |

**No — the phone run does not stretch late the way the Mac's did.**
1. **The tenths' seconds follow what runs in them, not their place** (MEASURED): 20–183 s a tenth, the last three among the lightest (55, 74, 75 s), and the counted turn floor rises and falls with them tenth by tenth.
2. **A turn costs the same at the end as at the start** (MEASURED ÷ COUNTED): the median seconds per counted turn of the turn-dominated tests is 22.9–23.9 ms in every tenth — **22.92 ms over the first half's 64 tests, 23.09 ms over the second half's 75 (+0.7 %)**. A turn is a 20-ms sleep plus a yield and a layout pass, so the part that could stretch is the ≈ 3 ms beyond the sleep: 2.9 → 3.1 ms. On the Mac, turn-paced suites ran 1.13–4.20 times their solo pace late in the run (F-1261-1), and the stretch sat exactly in the per-turn work.
3. **The host is small at the run's middle** (MEASURED, one reading): the perf walk at order 617 prints "memory(100k walk) — start 129 MiB · after open 130 MiB · sampled peak 152 MiB" (the host's `phys_footprint`), after 97 mounting tests (126 cases). The Mac's host held 1.65 GB after the 35 Takes suites with their leftovers kept and 441 MB with them let go (units 1 and 2).
4. **What is not measured:** no phone suite run ALONE is kept (this log is the only kept phone run), so the Mac's direct comparison — the same suite alone three times against its seconds in the whole run — does not exist for the phone. That a late phone suite runs at its solo pace is a READING the per-turn constancy above makes strong, not a measurement.

## PIECE 2 — WHAT CARRIES OVER (by reading only; nothing run)

The Mac's two mechanisms (F-1261-1, -6, -7): **(A)** a test's mounted views outlive it — held by the runner's never-popped main-thread pool, into which AppKit's passes autorelease every window while a test awaits — and react when a later test makes a change their graphs subscribe to (a standard-defaults write that changes an `@AppStorage` key they hold; an appearance flip), which is what stretched late Mac tests 1.13–4.20 times; **(B)** fixed waits standing for events. The Mac's built levers: L1, the `.leftWindowsLetGo` trait (empties every window of the test's own classes born during the test, at its end), and L2, the Library rig's fixed settles made waits for their events.

### (A) Do phone tests leave mounted views alive after they end? — NO as a cost; a short list of sites as hygiene

1. **The phone's shared harness already does at every test's end what the Mac's teardown does** (TRACED). `withHostedSurface` (`MobileSurfaceDriver.swift`) tears down in a `defer` — so on a throw too — through `HostedSurface.tearDown()`: `host.dismiss(animated: false)`, `window.isHidden = true`, `window.rootViewController = nil`; `withSceneSurface` / `SceneHostedSurface.tearDown()` (`MobileRenderedPixels.swift`) the same; `MobileFilterRowGeometryTests`' own `withHostedRow` the same; `MobileKeyboardBarGeometryTests` removes every hosted subview before hiding. Dropping the root view controller is the iOS counterpart of the Mac's measured cure (`contentView = nil` frees the hosting view and its graph, unit 2's C3/V7); that it frees the hosting controller on iOS is a READING (not measured). One difference: `HostedSurface` keeps its own `host` reference, so the controller lives as long as the `HostedSurface` object does — a plain Swift class that dies with the test's last reference unless something else holds it. The harness mounts run 396 times in this run (COUNTED); 22 files make a `UIWindow` of their own (COUNTED), 14 of them set `rootViewController = nil` at the end.
2. **The sites that leave a window with its content** (TRACED): hidden only, the root view controller or the hosted surface kept — `MobileBlockHistoryTests.swift` `:668`/`:777`, `MobileBorderTraitTests.swift` `:41`, `MobileCommentDraftTests.swift` `:70`, `MobileCommentParkTests.swift` `:70` (six tests), `MobileTakesBrowserTests.swift` `:785`/`:961`, `MobileTakeStructureTests.swift` `:497`, `MobileLivenessTests.swift` `:1060` (it ends editing, then hides); **never torn down, left visible** — `MobileQuickNoteTests.swift` `:984`, `:1056`, `:1103`, `:1151`, `:1305` (five `HostedSurface`s with no `tearDown()` anywhere in the file) and `MobileTravellingDotsTests.swift` `:27`. These nine files hold 136 tests and 14.4 s of the run (MEASURED), most of it in tests that make no window.
3. **Who would hold a dropped window on iOS is NOT shown** (READING). By the usual iOS rule an app must keep its own strong reference to a window it makes (not verified here), so the test's reference would be the owner; what decides is whether the iOS host, like the Mac's, runs the whole run inside a main-thread autorelease pool that is never popped while UIKit's passes autorelease the window into it. The log cannot answer that. **One line pair leans toward release:** the window `0x12fd13740` is named, not hidden, in two consecutive tests (`MobileDeletionTests`, orders 183 and 184); the first test's window was hidden at its teardown, so a visible window at that address in the next test is a new window in the freed one's memory — which the Mac's pool made impossible. One pair, not a measurement.
4. **The Mac's trigger has no road on the phone** (TRACED). No `@AppStorage` exists in `VariorumMobile/`, `Shared/` or `VariorumMobileTests/` (grep: zero), and the phone tests write nothing to `UserDefaults.standard` (zero) — so SwiftUI's defaults observer, the road F-1261-7 traced (`setObject:forKey:` → `UserDefaultObserver` → every left graph), subscribes nothing. Appearance: the app's controller is inert in the test host (`MobileAppearanceController(launch:)`, `windows: { [] }` under `.hostingTests`), and the tests style only windows they made (`overrideUserInterfaceStyle` in 3 files, each on its own window). Each test builds its own world — `withEditorWorld` (116 of 155 files) makes a fresh in-memory `AppDatabase` and `AppSession` — so a left view's models belong to a store no later test writes. `MobileEditorStyle` (the editor face's voice, which tests set) is a `nonisolated enum` of `private static var`s, read at render and observed by nothing. Not traced: process-wide UIKit notifications (the keyboard's frame, a text view still holding first responder in a left hidden window).
5. **And the log shows no reacting** (MEASURED): a turn costs the same in the run's second half as in its first (22.9 → 23.1 ms, PIECE 1); every UIKit warning in the log sits inside a test whose own mount explains it — the keyboard feedback generator's 9 lines per keyboard raised (297 in the 26 tests that type into an editor they mounted), the 28 "Unbalanced calls to begin/end appearance transitions", the 73 first-responder notices — and none falls between tests; each of the 48 windows the first-responder notices name appears only in its own test (the one pair in item 3 aside); the host's footprint is 129–152 MiB at order 617.

**Verdict: L1 does not carry over as a lever** — there is no late stretch in this log for it to win back, the shared harness already lets go, and the trigger has no road. What remains is hygiene with no measured saving (item 2's ten files), recorded as such in the levers table.

**Seen in passing — the harness's key window (MEASURED for these lines; FOR THE ORCHESTRATOR 2):** in all 73 "First responder issue detected: non-key window attempting reload - allowing due to manual keyboard" lines (orders 40–1,312), the key window is the same window, `0x10170d460` (402 × 874, the device's own size, visible), and the first-responder window is the test's own — 44 of them at 393 × 852, `HostedSurface`'s default size, a window the harness has just sent `makeKeyAndVisible()`. So at those moments the harness's window was not the key window, though `MobileSurfaceDriver.swift`'s header calls the key window deliberate ("`accessibilityActivate()` and real alert presentation both need one"). What `0x10170d460` is (the host app's own scene window is the likely reading) is not shown; the tests pass. Not a speed lever.

### (B) Fixed settles standing for events — YES: the phone's dominant shape, 80 % of the run

- **Where** (TRACED at the sites read; the totals COUNTED): the harness's 20-turn mount settle (`MobileSurfaceDriver.swift` `withHostedSurface`, `MobileRenderedPixels.swift` `withSceneSurface`, `MobileFilterRowGeometryTests.swift` `withHostedRow`'s twenty 20-ms sleeps) — 396 mounts executed; and the bodies' fixed `settle(N)` after each act — 573 sites in 54 files, 952 calls executed, 28,859 turns.
- **What each stands for** (TRACED at three suites): `MobileNoteTrayTests.puttingATakeBackClearsTheLensChipsFallbackMarker` — a `settle(40)` or `settle(60)` after each of twelve activations, each standing for "the sheet this door presents (or dismisses) is up and laid out" or "the put-back landed and the page re-read"; `MobileBlockListTests.swift` `:318`–`:345` — `settle(40)` after the mount and after each pick, `settle(80)` after the confirm's write-back (the act's own `Task` and the listing's re-read); `MobileScreenEdgeGroundsTests.swift` `:124`–`:447` — `settle(50)`/`settle(60)` after each activation, push and tab, `settle(30)` after a `setContentOffset`. Then the test reads labels, frames or pixels.
- **The shape a conversion would reuse already exists in pieces, never on the harness** (TRACED): `settleUntil` (`MobileNoteTopRowTests.swift` `:85`, private — `settle(1)` until a predicate, bounded at 150 turns), the mounts' `for _ in 0..<300 { if … { break }; await surface.settle(1) }` (`MobileNoteTopTests.swift`), `settle(attempts:_:)` (`MobileBooksTests.swift` `:411`), and `eventually` helpers in four files.
- **The fixed sleeps** (TRACED by VX-1260 unit 4, R6 and R7, ticketed VX-1297 and VX-1298): `MobileNoteOpenOnceTests` (nine sleeps of 0.5–2 s), `MobileRefusalLineTests` `:160` (1.2 s), `MobileRefusalSeamTests` `:63`, `MobileLibraryPagingRulesTests`, `MobileShelfPerfTests`, `MobileNoteHoldTests`: absences checked after a fixed time — the Mac's L6/L7 kind (an event the app gives a test no signal for), ≈ 10–13 s of this run (COUNTED: their fixed sleeps, `MobileNoteOpenOnceTests` 10.1 s of them; `MobileRefusalLineTests`' 10-ms layout loops are turns and sit with the settles above).
- **How the Mac's L2 carries:** the same move — each fixed settle becomes a wait for its act's event under a bound that fails by name, and a geometry read waits for the frames to hold across one more forced pass (unit 3's L2) — at 573 sites instead of one rig. The Mac's measured precedent: the Library rig's four suites alone, 279.8 s → 71.1 s (unit 3).

### The Mac's other levers, on the phone (reading)

| Mac lever | On the phone | Ev. |
|---|---|---|
| L3 — a seeded-store template | No: the phone's seeding tests are the seeder's own pins (`MobileFirstWriteFurnitureTests`, `SampleLibraryManifestTests` — 18.1 s, the seed is their claim), and the perf worlds are already built once per host (`PerfWorlds.big.get()`) | TRACED |
| L4 — xcodebuild's log archive | Not readable here: the bundle was never written. What this leg lost after its verdict was VX-1313's hang (≈ 378 s), not a collection | MEASURED |
| L5 — the other fixed turn counts | Folded into (B): on the phone they ARE the run | COUNTED |
| L6, L7 — waits that need a seam | The phone's fixed-sleep absences above (VX-1297, VX-1298), ≈ 10–13 s | TRACED by VX-1260 |
| L8 — VX-229's release waits | No phone counterpart found; a wait that runs to its bound every run was not looked for | READING |
| L9 — scans compared in bulk | Yes: five source scans, 32.9 s; the two largest (26.1 s) run every source line through `MobileNoRawErrorPinTests.strippingComments`, which walks an `Array` of `Character`s and builds a `String` at each position for each pattern it tries (`has(_:)`), Debug-built, over the phone app's 1.94 MB (101 files) and then `Shared/`'s 2.36 MB (159 files) | TRACED |
| L11 — more than one process | Not measured for the phone; a split, hers (S-4) | — |
