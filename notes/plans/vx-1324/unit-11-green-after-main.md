# VX-1324 UNIT 11 — the green PR after main: the merged tree read, rebuilt from scratch, its legs again, and a trial against the one open feature branch (PR #83; A-1324-38, A-1324-40)

**NOT DONE (first line, kept current):** at PLANNED-FIRST — steps 1, 2, 3, 6 and 7 of PIECE 1 are done and their answer is below (predicted reds: none, on this tree and on the combined tree); step 4's counts are done; of step 5's five pin scripts one has run (the hosted-run pins), four are owed; the legs' predictions (the WINDOW PLAN) are not yet written; the build is RUNNING (PIECE 2, started early at the orchestrator's word); no leg has run.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 11 BRIEF; A-1324-36, -38 and -40 govern it; the ENVIRONMENT TRAPS bind, read with this worktree's path (`~/dev/variorum-vx-1324-green`, branch `vx-1324-what-ran-green`). Evidence classes on every claim: **MEASURED** (a named run or command's output) · **TRACED** (code or history read by me) · **READING** (not yet shown) · **PENDING** (a window or a build owes it).

**Runs I started that are still alive:** the Mac `build-for-testing` (PIECE 2), its own session, started 12:08:07, log `App/Variorum/DerivedData/vx1324-green-build3.log`. **Reverts in flight:** none. **Probes in the tree:** none (no `scratchpad/` folder in either test target). **The real stage:** never claimed, renewed or released by this session.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading, myself: CLAUDE.md and its canon; `notes/SessionResiliencyProtocol.md`; the plan's FOR A LATER READER, her words, ENVIRONMENT TRAPS, STAGE & COORDINATION, A-1324-36/-38/-40, THE LADDER (green PR), THE READ BEFORE A WHOLE MAC RUN, UNIT 11 BRIEF; `unit-9-what-ran-green.md` whole; `notes/KnownFlakes.md` | DONE |
| 1.1 | What main brought | DONE — below |
| 1.2 | The two guards against main's files | DONE — predicted reds none |
| 1.3 | The coverage scan against main's files | DONE — predicted line "907 files, 334 make a window, 403 helpers, opt-outs none", 0 uncovered |
| 1.4 | The counts | DONE — main 7,151, here 7,165 (+14); L1 44, M 99, L2 114, the guard pins' pair 11 |
| 1.5 | The five pin scripts | IN-PROGRESS — hosted-run pins "0 failing of 38"; the mutants, the comment-only pair and press-exit-two OWED |
| 1.6 | The trial against `origin/vx-1170-takes-compare-follow-ups` | DONE — merges clean, no file changed by both, predicted reds none |
| 1.7 | The fence | DONE — no edit proposed, so nothing to fence |
| 2 | The build (from scratch, `DerivedData/vx1324-green`) | RUNNING — started 12:08:07 at `f34f23cfb` (the orchestrator moved it ahead of PLANNED); read PENDING |
| 3 | The window (L1, M, L2) | NOT-STARTED — WINDOW PLAN to be written; runs only on a relayed GO |

## THE ANSWER FIRST (steps 2, 3 and 6)

- **Main's new files: predicted reds none.** No test file main added or changed composes the app's services, mints a test bootstrap, writes the reminder suite by name, or names any symbol of the 51 files that reach a guarded helper; and the scan, run on the merged tree, finds every window-making test covered (MEASURED by a validated port of the scan; below).
- **Combined tree with the feature branch: predicted reds none.** `origin/vx-1170-takes-compare-follow-ups` at `1e39235f5` merges with this branch's `f34f23cfb` without conflict (`git merge-tree --write-tree`, tree `07abfb5a1`); no file, under any path, is changed by both branches against main; on that tree the scan reads "915 files, 340 make a window, 409 helpers", 0 uncovered, 0 unparsed; none of the feature branch's 13 Mac test files reaches either guard.

## STEP 1 — WHAT MAIN BROUGHT (MEASURED)

`origin/main` is `c6818f982`; the merge-base of this branch's last code commit `0a27152ca` with it is `41356184a`. Main's first-parent commits since: three PR merges and five notes-only commits (`0112928e0`, `5131946c3`, `2424a7f4b`, `3bdc6082f`, `c6818f982`: no file under `App`, `Tools`, `.claude`, `Sources` or `Package.swift`).

| PR | Mac test files (`App/Variorum/VariorumTests/`) | Phone test files |
|---|---|---|
| #81 the polish round (`f0ad0d096`) | A: `BookDragPayloadTests`, `BookDropFaceTests`, `BookDropLineRuleTests`, `BookPanelDropLineTests`, `ChapterDropLineTests`, `EmptyBookFirstMintTests`, `LanedCardDropTests`, `LaneReorderTests`, `ListLaneRowDropTests`, `NewGatheringLanesListTests`, `OutlineFirstHeadingGapTests`, `RawErrorWordsTests`, `SettingsAccentInkTests`, `TagMatchListOverPageTests` (14). M: `BindDoorTests`, `BookMastheadModeRowTests`, `BookOrderConversionTests`, `BookOrderDialSavesTests`, `BookOutlineCostTests`, `BookOutlineLandingTests`, `BookOutlineViewedTests`, `BookPanelTests`, `BookStateDoorsTests`, `BookStructureTests`, `BookViewDropGateTests`, `CapabilityRegistryTests`, `DeadVocabularyTests`, `DragTypeDeclarationTests`, `EmptyLaneDropTests`, `LaneMoveFacesTests`, `LanePlusLandingTests`, `MembershipChoiceTests`, `RuleEditorTests`, `VX1134TagNameInkTests` (20) | none |
| #84 the tag-delete build (`d22abbc6e`) | A: `DeadGatheringFacesTests`, `LeftoverFacesTests`, `TagDeleteDoorTests`, `TagDeletionWordsTests` (4). M: `BindDoorTests`, `BookFacesWordsTests`, `LaneEditFacesTests`, `OutflowChooserTests`, `RuleEditorTests`, `SpawnAndBindLimbTests`, `TagAndFolderTests`, `TagColorFacesTests`, `VX889GatheringMintWingTests`, `WingSwitcherTests` (10). D: `VX1157UnusedTagLanesTests` | A: `MobileBookPageLeavesTests`, `MobileLeftoverTests`, `MobileTagDeleteDoorTests`; M: `MobileShellTests`, `MobileTagsTests` |
| #82 VX-1363's alarm (`478098b03`) | A: `zzzAAGraphTableAlarmTests` (1) | none |

Net over the three (files named by two PRs counted once): Mac 19 A, 28 M, 1 D; phone 3 A, 2 M. Beside them main changed 139 files outside the two test targets and `notes/` (product, core and core tests).

**The PR's own files did not move (MEASURED):** `git diff --name-only origin/main HEAD -- . ':!notes'` names the 61 files of the PR, and `git diff 0a27152ca HEAD` over those 61 is empty — they are byte-identical to the tree unit 9's legs and short leg ran. Every one of the 192 non-notes files that differs between `0a27152ca` and `HEAD` is one main changed, and each equals main's text (`git diff origin/main HEAD` over them empty). The two merges carry no resolution of their own (`git show --cc` lists no file for `201be99c4` or `f34f23cfb`), and nothing outside `notes/` changed after `201be99c4`.

## STEP 2 — THE TWO GUARDS (TRACED from the sources; MEASURED by the greps quoted)

**What each guard watches.** Neither guard watches anything by itself: each is a call placed at a road, and it records an issue only when a test reaches that call outside its trait's scope (a task-local set by the trait's `provideScope`).
- `KeptIdleSweepMarks.expectKept()` stands before every test-side composition of `AppServices` (whose `start()` launches the idle-commit sweep and writes its mark into the Debug app's own defaults) and before the one scheduler built with its default persistence. On the merged tree: **16 `AppServices(` compositions in ten files, each with its guard on the line before** (`FirstRoundRoadTests` 2, `Phase9cAuthWiringTests` 5, `ProdTestRoadTests` 1, `FirstRoundAfterTheActTests` 1, `FirstRoundAfterTheReopenTests` 1, `SyncReachabilityTriggerTests` 1, `TypedUnlockRetryOccasionTests` 1, `SyncBeforeRoundTests` 2, `SyncWalkFenceTests` 1, `TierAndOnboardingTests` 1), the eleventh file that names `AppServices(` holding it in a string (`OneRefreshAuthorityTests`), plus `Phase8ServicesTests`' default-persistence scheduler (the other two schedulers there pass their own `loadMark`/`saveMark`) — 17 guarded sites, and the pin's own call. **The trait on 14 suites in 14 files**, as unit 9 left it. Main's per-file `AppServices(` counts are identical to this branch's: main added no composition.
- `KeptDefaults.expectKept(suite: PassphraseReminderLedger.testSuiteName)` stands at every road that WRITES the reminder suite: the nine test-bootstrap mints (`AppBootstrap(testStoreURL:…)` — `RoadWorld.bootstrap`, `LockWorld.bootstrap`, `FirstRoundWorld`'s init, and the private makers in `AppBootstrapOffMainTests`, `SetPassphraseRowRereadRouteTests`, `RoadJoinFollowSurfaceTests`, `RoadKeyDoorSurfaceTests`, `RoadAccountSurfaceTests`, `SettingsLockCloseTests`) and the four by-name writers (`PairFollowFacesTests`, `ProtectionRestoreReceiptTests`, and the `ledger` getters of `WordsCardAfterAccountActTests` and `WordsLedgerCarryRouteTests`). The other three `AppBootstrap(` mints are `TestHostInertTests`' inert-host bootstraps, which open nothing and do not reach the suite (session 5a's trace); `SecretCheckModelTests` only reads it. **The trait on 31 suites** (30 with `suite:`, `OutlineRoomTests` with `appKeys:`), as unit 9 left it.

**Main's files against them:** a grep of main's 47 added or changed Mac test files for every guarded road and the vocabulary around them (`RoadWorld|LockWorld|FirstRoundWorld|SyncReachabilityTriggerTests.watching|…ledger|AppBootstrap(|AppServices(|IdleCommitScheduler|testSuiteName|PassphraseReminderLedger|withWiredServices|composeServices|markDefaultsKey|keptDefaults|keptIdleSweepMarks|UserDefaults.standard|UserDefaults(suiteName`) hits three lines only — `LaneEditFacesTests.swift:337`, `TagMatchListOverPageTests.swift:242`, `WingSwitcherTests.swift:227`, each a per-test suite named with a fresh UUID (`"lane-tags-switch-\(UUID())"`, `"TagMatchListOverPageTests.\(UUID())"`, `"wing-tests-\(UUID())"`), which neither guard watches (VX-964's class). **Indirect roads:** the 51 test files that name any guarded road define 79 non-private top-level symbols (types, free functions, top-level bindings; their two extensions, on `AppDatabase` and `AppServices`, add only `fileprivate` members); a whole-word grep of main's 47 files for all 79 hits nothing. **So no test main brought reaches either guard: predicted reds none; no composition outside its trait; no edit proposed.**

## STEP 3 — THE COVERAGE SCAN (MEASURED by a port of the scan, validated against a measured run)

The scan reads the target's sources at run time and has no other way to be run without a build, so it was ported to Python line for line (`probes/u11-leftwindows-scan.py.txt`: the same byte blanking of comments and literals, the same brace walk, the same window classes, helpers to a fixed point, private helpers per file, the same carrier and opt-out rules). **Validated before it was trusted:** on the tree unit 9's L1 ran (`6ecc23479`, from `git archive`) it prints "left-windows coverage: 889 files, 323 make a window, 390 helpers, opt-outs none", 0 unparsed, 0 uncovered — the line that L1 printed, exactly.

| Tree | The port's line | Unparsed | Uncovered |
|---|---|---|---|
| `6ecc23479` (unit 9's L1; the validation) | "889 files, 323 make a window, 390 helpers, opt-outs none" | 0 | 0 |
| `f34f23cfb` (this branch, merged) | **"907 files, 334 make a window, 403 helpers, opt-outs none"** | 0 | 0 |
| `07abfb5a1` (the combined tree, step 6) | "915 files, 340 make a window, 409 helpers, opt-outs none" | 0 | 0 |

`find App/Variorum/VariorumTests -name '*.swift'` (no `scratchpad/` exists) gives 907 in the worktree, matching. **From 889 to 907:** main's 19 added files, less `VX1157UnusedTagLanesTests`. **From 323 to 334 window files:** 11 of main's added files make a window — `BookDropFaceTests`, `BookPanelDropLineTests`, `ChapterDropLineTests`, `DeadGatheringFacesTests`, `EmptyBookFirstMintTests`, `LaneReorderTests`, `LanedCardDropTests`, `ListLaneRowDropTests`, `NewGatheringLanesListTests`, `OutlineFirstHeadingGapTests`, `TagMatchListOverPageTests` — and every one is counted covered; the other 8 added (`BookDragPayloadTests`, `BookDropLineRuleTests`, `LeftoverFacesTests`, `RawErrorWordsTests`, `SettingsAccentInkTests`, `TagDeleteDoorTests`, `TagDeletionWordsTests`, `zzzAAGraphTableAlarmTests`) make none. Of main's 28 changed files, 15 make a window, the same 15 as before main's change, all covered; none dropped out. **From 390 to 403 helpers:** the 11 new files' suite types, and three suites main added inside `LanePlusLandingTests.swift` (`OutlineCollapseFaceTests`, `OutlineExpandPageTests`, `TagPathHeadingIdentityTests`), each named nowhere else but in comments. The target's window classes stay four. **So L1's coverage line is predicted "left-windows coverage: 907 files, 334 make a window, 403 helpers, opt-outs none"**, with 0 uncovered — provided the worktree holds exactly the committed tree when L1 runs (the scan reads the sources at run time).

## STEP 4 — THE COUNTS (MEASURED by reading)

`probes/u9-count-all.py.txt` (unit 9's counter, through its own reader), and the raw count unit 9's reconciliation used (`@Test` at the start of a line):

| Tree | Through the reader | Raw, line-start |
|---|---|---|
| `origin/main` `c6818f982` | 7,148 | **7,151** |
| this branch `f34f23cfb` | 7,162 | **7,165** |
| the difference | +14: `KeptDefaultsTests` 0 → 6, `KeptIdleSweepMarksTests` 0 → 5, `LeftWindowsCoverageTests` 7 → 10 | +14 |

The raw count is tied to a printed number: the tag-delete build's gate ran on `12f5c9e40` (code `a4a4e8a60`), whose Mac test target equals main's before the alarm (`git diff --stat` empty against `478098b03^1`), and printed "Test run with 7150 tests in 1250 suites"; the alarm adds one test — 7,151, the raw count on main exactly. The reader's three short are `MCPSetupTabKeyTests`' three, hidden on both sides alike (unit 9's reconciliation). **So a whole Mac run of this branch should print 7,165 tests, and two known issues more than main's own run (the two guard pins)**; the PR description's "+14 and +2 known issues" stands against a main that now holds 7,151.

**The legs' arrays, re-counted on this tree** (`probes/u9-count-tests.py.txt`): **L1 44** (`LeftWindowsCoverageTests` 10, `KeptDefaultsTests` 6, `OutlineRoomTests` 9, `TrashSearchModelTests` 8, `TakesEntryBandTests` 11); **M 99** (`KeptIdleSweepMarksTests` 5, the other 14 unchanged: 2 7 14 8 14 7 3 1 9 3 5 5 5 11); **L2 114** (unchanged, per type as unit 9's table); the guard pins' pair `KeptDefaultsTests KeptIdleSweepMarksTests` 11.

## STEP 5 — THE PIN SCRIPTS (MEASURED; headless, shell only, as unit 9's PIECE 4 ran them)

| Script | Its own line (absolute path written `~/…`) | Last figure | Seconds |
|---|---|---|---|
| `zsh Tools/hosted-run-pins.zsh` | "hosted-run pins: 0 failing of 38 (under: ~/dev/variorum-vx-1324-green/Tools/hosted-run)" — 38 PASS lines, exit 0 | 0 of 38 | 26 |
| `zsh Tools/hosted-run-pins.zsh --mutants` | PENDING | 21 of 21 | |
| `zsh Tools/comment-only-pins.zsh` | PENDING | 0 of 23 | |
| `zsh Tools/comment-only-pins.zsh --mutants` | PENDING | 15 of 15 | |
| `zsh Tools/WalkKit/pins/press-exit-two.zsh` | PENDING | 0 of 9 | |

Run at 12:08 with load 1.89; the QUIET flag absent (read before). `first-run-walk.sh` is not run in any form.

## STEP 6 — THE TRIAL AGAINST THE OPEN FEATURE BRANCH (MEASURED; read-only: `git fetch`, `git merge-tree`, `git show`, `git grep`)

`origin/vx-1170-takes-compare-follow-ups` read at **`1e39235f5`** (it moved from `cebfc45f8` during this session — another worktree's fetch updates the shared refs); main is wholly in it (merge-base `c6818f982`).
- **(a) The merge:** `git merge-tree --write-tree 1e39235f5 f34f23cfb` exits 0 with tree `07abfb5a1` — **no conflict**.
- **(b) The guards and the scan over that branch's test files:** it adds 8 Mac test files (`MoveTakeUndoCountTests`, `PaneFirstWidthTests`, `ReorderDropLineTests`, `TakesCalloutGlyphTests`, `TakesFindKeyHoldTests`, `TakesPreProjectionFaceTests`, `TakesRailGlideFirstShowingTests`, `TakesScrollBloomCollapseTests`) and changes 5 (`CompareOutlineMintColumnTests`, `LeftWindowsLetGo.swift`, `TakesArticleScrollTests`, `TakesEmptyStateTests`, `TakesFindBoardTests`); no phone test file. The same guard grep over those 13 on its tip hits only per-test suites (`"ReorderDropLine-\(UUID())"`, `"TakesArticleScroll-\(UUID())"`, `"TakesArticleScroll-\(name)"`, `"TakesCalloutGlyph-\(UUID())"`, `"TakesFindBoard-\(UUID())"`, and `MoveTakeUndoCountTests`' `"u6-panel-/u6-bar-/u6-receipt-\(UUID())"`), none watched; the 79 reaching symbols appear only in a comment (`TakesArticleScrollTests.swift:2056`). On the combined tree the scan reads "915 files, 340 make a window, 409 helpers, opt-outs none", 0 uncovered, 0 unparsed: 6 of its 8 added files make a window, each covered. Its change to `LeftWindowsLetGo.swift` adds `@testable import Variorum` and one line in the trait's entry (`PaneHeightMemory.forgetAll()`); the trait's spelling, which the scan keys on, is unchanged.
- **(c) Files both branches change:** none — the intersection of its 138 changed paths and this PR's 115 (against main) is empty.
- **The one line: combined tree: predicted reds none** (from this PR's guards and scan; the feature branch's own tests are its gate's to read).

## STEP 7 — THE FENCE

No edit is proposed by steps 2 or 3, so nothing is fenced. For the record, the feature branch changes the 13 Mac test files named in step 6 (`git diff --name-only origin/main...origin/vx-1170-takes-compare-follow-ups`), `LeftWindowsLetGo.swift` among them (its yielded header sentence stays with that file's next touch, as the plan says).

## PIECE 2 — THE BUILD (RUNNING)

Started 12:08:07 at the orchestrator's word, ahead of PLANNED, at **`f34f23cfb`**: the QUIET flag absent (read immediately before), `git status --porcelain` empty, `DerivedData/vx1324-green` absent (from scratch); 64 GiB free; load 1.77; no other real `xcodebuild` running (the only ones were the hosted-run pins' own stubs in their temporary folder). The line, from `App/Variorum`: unit 9's, with the log `DerivedData/vx1324-green-build3.log`. Commits after it are notes only. **Read PENDING** (the success line, `error:` count, warnings on lines this PR changed, the `.xctestrun`).
