# VX-1324 UNIT 11 — the green PR after main: the merged tree read, rebuilt from scratch, its legs again, and a trial against the one open feature branch (PR #83; A-1324-38, A-1324-40)

**NOT DONE (first line, kept current):** every piece of the brief is done and shown; the three legs ran green exactly as predicted (THE WINDOW, READ). Not done by this unit, and not its own: the whole-Mac gate (the orchestrator's and the stage coordinator's), the PR's description corrected from these figures, and the combined tree with the feature branch run as a whole (read here, never run). The products `DerivedData/vx1324-green` are kept until the orchestrator's word.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 11 BRIEF; A-1324-36, -38 and -40 govern it; the ENVIRONMENT TRAPS bind, read with this worktree's path (`~/dev/variorum-vx-1324-green`, branch `vx-1324-what-ran-green`). Evidence classes on every claim: **MEASURED** (a named run or command's output) · **TRACED** (code or history read by me) · **READING** (not yet shown) · **PENDING** (a window or a build owes it).

**Runs I started that are still alive:** none (the build ended by itself at 12:11:48). **Reverts in flight:** none. **Probes in the tree:** none (no `scratchpad/` folder in either test target). **The real stage:** never claimed, renewed or released by this session.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading, myself: CLAUDE.md and its canon; `notes/SessionResiliencyProtocol.md`; the plan's FOR A LATER READER, her words, ENVIRONMENT TRAPS, STAGE & COORDINATION, A-1324-36/-38/-40, THE LADDER (green PR), THE READ BEFORE A WHOLE MAC RUN, UNIT 11 BRIEF; `unit-9-what-ran-green.md` whole; `notes/KnownFlakes.md` | DONE |
| 1.1 | What main brought | DONE — below |
| 1.2 | The two guards against main's files | DONE — predicted reds none |
| 1.3 | The coverage scan against main's files | DONE — predicted line "907 files, 334 make a window, 403 helpers, opt-outs none", 0 uncovered |
| 1.4 | The counts | DONE — main 7,151, here 7,165 (+14); L1 44, M 99, L2 114, the guard pins' pair 11 |
| 1.5 | The five pin scripts | DONE — 0 of 38; 21 of 21; 0 of 23; 15 of 15; 0 of 9 — each as predicted |
| 1.6 | The trial against `origin/vx-1170-takes-compare-follow-ups` | DONE — merges clean, no file changed by both, predicted reds none (re-read at the tip `244641769`: the same) |
| 1.7 | The fence | DONE — no edit proposed, so nothing to fence; no edit ruled (the orchestrator, after PLANNED-FIRST) |
| 2 | The build (from scratch, `DerivedData/vx1324-green`) | DONE — "** TEST BUILD SUCCEEDED **" at `f34f23cfb`, 12:08:07 → 12:11:48; 0 errors; no warning on a line this PR changed (THE BUILD, READ) |
| 3 | The window (L1, M, L2) | DONE — claim 12:17:44 → released 12:23:49; L1 44 of 44 with 1 known issue, M 99 of 99 with 1 known issue, L2 114 of 114; the coverage line as predicted; both guards silent but for their pins; the Debug domain and the reminder suite 0 / 0 / 0 at every export (THE WINDOW, READ) |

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
| `zsh Tools/hosted-run-pins.zsh --mutants` | "hosted-run mutants: 21 of 21 went red (under: ~/dev/variorum-vx-1324-green/Tools/hosted-run)" — 21 MUTANT lines, exit 0 | 21 of 21 | 88 |
| `zsh Tools/comment-only-pins.zsh` | "comment-only pins: 0 failing of 23 (under: ~/dev/variorum-vx-1324-green/Tools/comment-only)" — exit 0 | 0 of 23 | 6 |
| `zsh Tools/comment-only-pins.zsh --mutants` | "comment-only mutants: 15 of 15 went red" — exit 0 | 15 of 15 | 3 |
| `zsh Tools/WalkKit/pins/press-exit-two.zsh` | "press-exit-two: 0 failing of 9 (under: ~/dev/variorum-vx-1324-green/Tools/WalkKit/first-run-walk.sh · ~/dev/variorum-vx-1324-green/Tools/WalkKit/castle-walk-lib.zsh)" — exit 0 | 0 of 9 | 1 |

The first at 12:08 (load 1.89; the QUIET flag absent, read before), the other four at 12:12–12:13 (load 9.15 → 5.17, after the build had ended). The tree clean afterwards; no `__pycache__` left. `first-run-walk.sh` is not run in any form (press-exit-two cuts `press` out of it by text and runs no walk).

## STEP 6 — THE TRIAL AGAINST THE OPEN FEATURE BRANCH (MEASURED; read-only: `git fetch`, `git merge-tree`, `git show`, `git grep`)

`origin/vx-1170-takes-compare-follow-ups` read at **`1e39235f5`** (it moved from `cebfc45f8` during this session — another worktree's fetch updates the shared refs); main is wholly in it (merge-base `c6818f982`).
- **(a) The merge:** `git merge-tree --write-tree 1e39235f5 f34f23cfb` exits 0 with tree `07abfb5a1` — **no conflict**.
- **(b) The guards and the scan over that branch's test files:** it adds 8 Mac test files (`MoveTakeUndoCountTests`, `PaneFirstWidthTests`, `ReorderDropLineTests`, `TakesCalloutGlyphTests`, `TakesFindKeyHoldTests`, `TakesPreProjectionFaceTests`, `TakesRailGlideFirstShowingTests`, `TakesScrollBloomCollapseTests`) and changes 5 (`CompareOutlineMintColumnTests`, `LeftWindowsLetGo.swift`, `TakesArticleScrollTests`, `TakesEmptyStateTests`, `TakesFindBoardTests`); no phone test file. The same guard grep over those 13 on its tip hits only per-test suites (`"ReorderDropLine-\(UUID())"`, `"TakesArticleScroll-\(UUID())"`, `"TakesArticleScroll-\(name)"`, `"TakesCalloutGlyph-\(UUID())"`, `"TakesFindBoard-\(UUID())"`, and `MoveTakeUndoCountTests`' `"u6-panel-/u6-bar-/u6-receipt-\(UUID())"`), none watched; the 79 reaching symbols appear only in a comment (`TakesArticleScrollTests.swift:2056`). On the combined tree the scan reads "915 files, 340 make a window, 409 helpers, opt-outs none", 0 uncovered, 0 unparsed: 6 of its 8 added files make a window, each covered. Its change to `LeftWindowsLetGo.swift` adds `@testable import Variorum` and one line in the trait's entry (`PaneHeightMemory.forgetAll()`); the trait's spelling, which the scan keys on, is unchanged.
- **(c) Files both branches change:** none — the intersection of its 138 changed paths and this PR's 115 (against main) is empty.
- **The one line: combined tree: predicted reds none** (from this PR's guards and scan; the feature branch's own tests are its gate's to read).
- **Re-read at READY (`git fetch`, 12:13):** the tip `244641769`, merge exit 0, files changed by both 0; main still `c6818f982` and wholly in it; no Mac test file of that branch changed since `1e39235f5`, and the combined tree at this tip scans the same ("915 files, 340 make a window, 409 helpers", 0 uncovered).

## STEP 7 — THE FENCE

No edit is proposed by steps 2 or 3, so nothing is fenced. For the record, the feature branch changes the 13 Mac test files named in step 6 (`git diff --name-only origin/main...origin/vx-1170-takes-compare-follow-ups`), `LeftWindowsLetGo.swift` among them (its yielded header sentence stays with that file's next touch, as the plan says).

## PIECE 2 — THE BUILD

Started 12:08:07 at the orchestrator's word, ahead of PLANNED, at **`f34f23cfb`**: the QUIET flag absent (read immediately before), `git status --porcelain` empty, `DerivedData/vx1324-green` absent (from scratch); 64 GiB free; load 1.77; no other real `xcodebuild` running (the only ones were the hosted-run pins' own stubs in their temporary folder). The line, from `App/Variorum`: unit 9's, with the log `DerivedData/vx1324-green-build3.log`. Commits after it are notes only.

### THE BUILD, READ (MEASURED)

- **"** TEST BUILD SUCCEEDED **"**, the log last written **12:11:48** — about 3 min 41 s from scratch. `grep -c 'error:'` → **0**.
- **Warnings:** 228 lines in all. In the 49 files of `App/` this PR changes, five — `LibraryPortabilityDoorTests.swift:85`, `Phase8ServicesTests.swift:369` and `:418`, `Phase9cAuthWiringTests.swift:374` and `:493`, each "no calls to throwing functions occur within 'try' expression" — the same five unit 9 read. None lies in a hunk of `git diff -U0 origin/main HEAD`, and `git blame` on `HEAD` puts each in a commit main holds (`17ca9f911`, `6f4c1190b`, `803777d13`, `7d5dc3ddc`, `2ac23d03a`): **no warning on a line this PR changed.**
- **Nothing was changed to compile.** No edit was ruled, so these products are the tree that merges (its code).
- **The run description:** `DerivedData/vx1324-green/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` (`$X` in every leg).

## WINDOW PLAN (PIECE 3; written before anything runs; every leg RUNS prebuilt products with `test-without-building`; no build, source or scheme edit inside the window; NOT timing legs — no QUIET machine asked)

**(1) The tree and the products.** Products `App/Variorum/DerivedData/vx1324-green`, built at `f34f23cfb`; every later commit is notes only (`git diff --stat f34f23cfb HEAD -- App Tools .claude` empty at the GO, and `git status --porcelain` empty — L1's scan reads the worktree's sources at run time). `X=DerivedData/vx1324-green/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`. No probe.

**(2) The legs**, each from `~/dev/variorum-vx-1324-green/App/Variorum`, started in its own session (perl `POSIX::setsid`, output to `DerivedData/vx1324-green-window3/<LEG>.out`) and polled in short calls for the evidence folder's `result.txt` (written last):

```zsh
../../Tools/hosted-run --targeted --expect-at-least <N> --evidence DerivedData/vx1324-green-window3/<LEG> \
  --note "unit 11: <LEG> on the merged tree's products (f34f23cfb)" \
  -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${only[@]}"
```

with `only=(${^types/#/-only-testing:VariorumTests/})` (TYPE names; each array's count stated; the driver's meta writes the names given against the suites the log shows started); no `--claim` (more legs and exports follow; the claim is released by hand after the last read); `--targeted` adds `-collect-test-diagnostics never`. **The short leg of the two guard pins folds into L1 and M** (accepted by the orchestrator): `KeptDefaultsTests` is in L1 and `KeptIdleSweepMarksTests` in M, so each pin runs there.

| Leg | `types` (count) | Tests | Predicted |
|---|---|---|---|
| L1 | `LeftWindowsCoverageTests KeptDefaultsTests OutlineRoomTests TrashSearchModelTests TakesEntryBandTests` (5) | 10 + 6 + 9 + 8 + 11 = **44** | "━ Test run with 44 tests in 5 suites passed after … seconds with 1 known issue." (about 30 s); executed 44 (passed 43, failed 0, expected failures 1), skipped 0; 5 named / 5 started; the one known issue exactly `KeptDefaultsTests.theGuardRecordsAnIssueOutsideTheTrait()` at `KeptDefaultsTests.swift:116:36`; **the coverage line "left-windows coverage: 907 files, 334 make a window, 403 helpers, opt-outs none"**; in the console "outside `.keptDefaults(suite:)` for it" 1 (the pin's own) and "outside `.keptIdleSweepMarks`" 0 |
| M | `IdleSweepMarkTests FirstRoundRoadTests Phase9cAuthWiringTests SyncBeforeRoundTests ProdTestRoadTests SyncWalkFenceTests HostedSyncStatusReadTests PairFollowDoneDurableTests SyncReachabilityTriggerTests FirstRoundAfterTheReopenTests FirstRoundAfterTheActTests OfflineTypedUnlockRetryRoadTests TypedUnlockRetryOccasionTests FirstRunDrillTests KeptIdleSweepMarksTests` (15) | 2 + 7 + 14 + 8 + 14 + 7 + 3 + 1 + 9 + 3 + 5 + 5 + 5 + 11 + 5 = **99** | "━ Test run with 99 tests in 15 suites passed after … seconds with 1 known issue." (about 120 s); executed 99 (98, 0, 1), skipped 0; 15 / 15; the one known issue exactly `KeptIdleSweepMarksTests.theGuardRecordsAnIssueOutsideTheTrait()` at `KeptIdleSweepMarksTests.swift:106:42`; "outside `.keptIdleSweepMarks`" 1 (the pin's own), "outside `.keptDefaults(suite:)` for it" 0 |
| L2 | `MCPWillLockRoadRouteTests EmptySlotMakeMineRouteTests MakeMineRouteTests PlaintextExportBringInRouteTests PreDesignLandingsRouteTests PreDesignStartFreshRouteTests ProtectionCrossingRouteTests ProtectionFacesRouteTests ProtectionRoadRouteTests LibraryHandOffTests LibraryPortabilityDoorTests MCPStopRoadsDoorTests OtherLibrariesDeleteRouteTests RoadIdleDialRouteTests WordsClipboardLockRouteTests RoadLockRouteTests WordsLedgerCarryRouteTests SettingsLockCloseTests FirstRoundAfterTheActTests FirstRoundAfterTheReopenTests FirstRunDrillTests OfflineTypedUnlockRetryRoadTests PairFollowDoneDurableTests SecretCheckBootstrapTests WordsCardAfterAccountActTests AppBootstrapOffMainTests SetPassphraseRowRereadRouteTests RoadJoinFollowSurfaceTests ProtectionAccountRouteTests ProtectionRestoreReceiptTests` (30) | **114** (per type as unit 9's table) | "✔ Test run with 114 tests in 30 suites passed after … seconds." (about 135 s); executed 114 (114, 0, 0), skipped 0; 30 / 30; no known issue; both guards' sentences 0 |

For every leg: the command's exit 0 by itself, VERDICT GREEN, "mode: targeted" in the meta, restarts 0, no hang after the verdict, new crash reports 0 (by time, `Retired/` included), no Problem Reporter, zero Variorum instances at both ends. **Why main's product changes do not move these predictions (TRACED):** none of the three changed suites' subjects (the Takes article's arrival, the Trash search, the outline's widths) is touched by main — its only Takes-side change is the order of two modifiers on `PostDetailView`'s masthead — and none of the legs' 45 distinct types (50 names; five are in both M and L2) is declared or extended in a test file main changed (MEASURED: the 45 files that declare or extend them share none with main's 47).

**(3) The order, and the Debug defaults around each leg** (reads only):

1. **At the GO:** the orchestrator's claim line, exactly, from the worktree, first. Then: the QUIET flag absent; zero Variorum instances by both strict forms (`pgrep -lx Variorum`; `pgrep -lf "MacOS/Variorum$"`, the installed app's folder written `/Applications/[V]ariorum.app/Contents/MacOS`); no booted simulator; `git status --porcelain` empty and the code equal to the built commit's; no other `xcodebuild` of this session's; `pgrep -fl "Problem Reporter"`; a crash marker touched; `uptime`. A SEAM file is read after each leg only if the GO names one.
2. **E0:** `defaults export io.lduarte.Variorum.debug ~/.variorum/vx1324-u11-E0.plist` (a fresh name; refused if it exists); the reminder suite's plist copied from the Debug container's `Preferences` to `~/.variorum/vx1324-u11-E0-reminder.plist` and counted with `plistlib`; the four `OutlineRoomTests` keys and both `IdleCommitSweepMark.*` values as found.
3. **L1**, then **E1**; **M**, then **E2**; **L2**, then **E3** — each export compared with the one before it by `probes/u9-defaults-diff.py.txt` (keys added, removed, changed; the reminder suite's count), and E3 with E0. **The reminder suite's file is written by the preferences daemon after the fact** (unit 9's E3 caught it one key long, a second before the write): a count that differs from the one before is re-read about 30 s later and compared key by key before anything is said; a difference that stays is a leak and is named.
4. **At the end:** zero instances by both forms; the result lines in the ENVIRONMENT TRAPS' form, one a leg, from each leg's `meta.txt` and `result.txt`; `Tools/stage release --who vx-1324` at once after E3's read. The products stay until the orchestrator's word.

**(4) Predicted, before anything runs:** the three lines above; the coverage line "907 files, 334 make a window, 403 helpers, opt-outs none"; both guards silent but for the two pins' own sentence once each (L1 the kept-defaults one, M the marks' one); **E0 → E1, E1 → E2, E2 → E3 and E0 → E3: 0 keys added, removed or changed** — the four `OutlineRoomTests` keys and both idle-commit marks included; the reminder suite's count the same at every export once its file is written. **Predicted reds: none.** Any failing test, any other guard line, a moved key, or a count off its prediction is mine to explain before anything else.

**(5) Minutes, honestly:** L1 about 1, M about 2.5, L2 about 2.5 (unit 9's same legs: 38 s, 127 s, 142 s wall), the four exports and the reads about 2, the checks at the GO and the end about 2 — **about 10; asking 15.** Not timing legs: no QUIET machine needed. The three legs run in one claim unless the GO asks for a seam.

**(6) A rule of the window:** an unpredicted red ends the window after that leg's read: no further leg starts, the last export is taken, the stage is released, and the red comes back traced before anything else.

## THE WINDOW, READ (MEASURED; claim `vx-1324` 12:17:44 → released 12:23:49 on 2026-12-14, the stage coordinator's GO relayed by the orchestrator; normal host, not timed; products `DerivedData/vx1324-green` at `f34f23cfb`'s code, the tree `e97c31a67` — notes only since, clean)

**The claim:** the orchestrator's exact line, from the worktree — "STAGE RELEASED (was 'coord-for-vx-1324')", then "STAGE CLAIMED by 'vx-1324' for 15 min — release when done: Tools/stage release --who vx-1324". **At the GO (12:17:49):** the QUIET flag absent; zero Variorum instances by both strict forms; no Problem Reporter; no booted simulator; the tree clean at `e97c31a67`, its code equal to `f34f23cfb`'s; no other `xcodebuild`; no seam file (`~/.variorum/dec11-seam`); a crash marker touched; load 7.98. **The seam file was read after L1 and after M:** absent each time, so the three legs ran in the one claim. Each leg ran through `Tools/hosted-run --targeted` with no `--claim`, started in its own session by the small runner kept as `probes/u11-leg.zsh.txt`.

| Leg | Start → end (the driver's meta) | The run's own line | Executed / expected · skipped · suites named / started | Known issue · guard sentences · restarts · new crash reports · Problem Reporter · instances |
|---|---|---|---|---|
| L1 (5 types) | 12:18:03 → 12:18:41 | "━ Test run with 44 tests in 5 suites passed after 29.266 seconds with 1 known issue." | 44 of 44 (passed 43, failed 0, expected failures 1) · 0 · 5 / 5 | `KeptDefaultsTests.theGuardRecordsAnIssueOutsideTheTrait()`, "recorded a known issue at KeptDefaultsTests.swift:116:36" · "outside `.keptDefaults(suite:)` for it" 1 (the pin's own), "outside `.keptIdleSweepMarks`" 0 · 0 · 0 · none · none at both ends. xcodebuild's own 33.7 s; exit 0 by itself; VERDICT GREEN; load 6.29 → 4.16 |
| M (15 types) | 12:19:00 → 12:21:06 | "━ Test run with 99 tests in 15 suites passed after 119.568 seconds with 1 known issue." | 99 of 99 (98, 0, 1) · 0 · 15 / 15 | `KeptIdleSweepMarksTests.theGuardRecordsAnIssueOutsideTheTrait()`, "recorded a known issue at KeptIdleSweepMarksTests.swift:106:42" · marks 1 (the pin's own), kept-defaults 0 · 0 · 0 · none · none. xcodebuild 121.2 s; exit 0 by itself; GREEN; load 3.61 → 1.61 |
| L2 (30 types) | 12:21:23 → 12:23:41 | "✔ Test run with 114 tests in 30 suites passed after 132.475 seconds." | 114 of 114 (114, 0, 0) · 0 · 30 / 30 | none · kept-defaults 0, marks 0 · 0 · 0 · none · none. xcodebuild 134.1 s; exit 0 by itself; GREEN; load 1.58 → 1.59 |

No hang after a verdict (the driver stopped nothing); "mode: targeted" in every meta and result. Each leg's console log, result bundle, `meta.txt` and `result.txt` are in the ignored `App/Variorum/DerivedData/vx1324-green-window3/{L1,M,L2}/`.

**The coverage scan's own line (L1):** "left-windows coverage: 907 files, 334 make a window, 403 helpers, opt-outs none" — exactly as predicted from the port.

**The Debug domain (`defaults export io.lduarte.Variorum.debug` into `~/.variorum/vx1324-u11-E0…E3.plist`, compared by `probes/u9-defaults-diff.py.txt`):** E0 (12:17:57) 1,408 keys — the three widths absent, `readModeOutlineShown` true, `IdleCommitSweepMark.Variorum` `2026-12-14T15:59:58.263Z`, `IdleCommitSweepMark.Variorum-dev` `2026-12-14T16:46:02.144Z`. **E0 → E1 (across L1): added 0, removed 0, changed 0. E1 → E2 (across M): 0 / 0 / 0. E2 → E3 (across L2): 0 / 0 / 0. E0 → E3: 0 / 0 / 0.**

**The reminder test suite** (its plist in the Debug container's `Preferences`, copied at each export and read with `plistlib`): **10,745 keys at E0, E1, E2 and E3.** Its file was written during M (12:20:51) and at L2's end (12:23:41), and the copy re-read at 12:24:18 (the file's time still 12:23:41, so no later write) equals E0's key for key: added 0, removed 0, changed 0.

**At the release (12:23:49, at once after E3 and the instance check):** "STAGE RELEASED (was 'vx-1324')". Then: zero instances by both forms; no Problem Reporter; 0 crash reports newer than the window's marker; no booted simulator; load 1.51.

**Against the predictions:** every leg's line, executed count, skipped count, suite count, known issue, guard count, coverage line and export as predicted; nothing off its prediction.

## WHAT I DID NOT VERIFY

- **A whole Mac run of this tree**, or of the combined tree with the feature branch: neither ran. The 7,165 tests and the two extra known issues are counted by reading, tied to the tag-delete gate's printed 7,150; the combined tree's "no reds" is a reading of this PR's guards and scan over that branch's files, not of that branch's own tests.
- **That no test outside the three legs reaches a guard** — by trace and grep (STEP 2), not by a hosted run; the whole-Mac gate is where a missed road would show, by name.
- **The Swift scan on the combined tree** — read by the validated port only; the Swift scan ran on this tree (L1) and printed the port's line.
- **`first-run-walk.sh`** — not run in any form.
