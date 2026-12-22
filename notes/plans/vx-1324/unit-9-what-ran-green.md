# VX-1324 UNIT 9 — the branch of what ran green: the parked units' code taken back out, the rest compiled and run again (A-1324-38)

**NOT DONE (first line, kept current):** every piece of the brief and every fix of the ladder's round 1 that is mine is done and shown; the short leg for the two guard pins ran green as predicted (THE SHORT LEG, READ). Nothing of this unit is owed. What remains is the orchestrator's: the PR, its gate, the closeout.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 9 BRIEF; A-1324-36 and A-1324-38 govern it; her words, the BINDING PRINCIPLES, the review foci and the ENVIRONMENT TRAPS bind, read with this worktree's path (`~/dev/variorum-vx-1324-green`, branch `vx-1324-what-ran-green`). Evidence classes on every claim: **MEASURED** (a named run or command's output) · **TRACED** (code or history read by me) · **READING** (not yet shown) · **PENDING** (a window or a build owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none (the worktree is fresh and carries none). **The real stage (`~/.variorum`):** never claimed, renewed or released by this session. **THE QUIET:** `~/dev/variorum-vx-1324/App/Variorum/DerivedData/vx1324-QUIET` existed at this session's start; no `xcodebuild`, `swift build` or `swift test` runs in this turn.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading, myself: CLAUDE.md and its canon; `notes/SessionResiliencyProtocol.md`; the plan whole; unit 3's record whole; unit 6's record whole; session 5a's record whole; session 5b's record — PIECE 1, ROW A AS BUILT, ROW B AS BUILT and what follows them; unit 4's AS BUILT, FOR THE ORCHESTRATOR and FENCE; unit 2's PIECE 3; unit 2b's PIECE 2 and 3; unit 1b's C1 and C2 | DONE |
| 1 | The classification, on paper first | DONE (this commit) — PIECE 1 below: 89 files, **61 KEEP, 28 PARK, 0 MIXED** |
| 2 | The one removal commit, and its three checks | DONE (this commit) — PIECE 2 below: 22 files back to main's text, 6 removed; the three checks shown |
| 3 | Compile: one Mac `build-for-testing` from scratch | DONE — `** TEST BUILD SUCCEEDED **` at `6ecc23479`, 05:05:19 → 05:10:30; 0 errors; no warning on a line this run changed (PIECE 3, THE BUILD, READ) |
| 4 | The headless pins, re-run | DONE (this commit) — 35 of 35 and 17 of 17; 21 of 21 and 14 of 14; 9 of 9 (PIECE 4 below) |
| 5 | The three green legs again (WINDOW PLAN, READY, the GO) | DONE (this commit) — THE WINDOW, READ below: L1 43 of 43, M 98 of 98, L2 114 of 114, each as predicted; the guards silent; the Debug domain 0 / 0 / 0 at every export; the products kept |
| 6 | The final comment pass | DONE (this commit) — PIECE 6 below: one comment corrected (`Tools/hosted-run`'s header named a ruling id); every other added comment read and kept; the driver's pins re-run after it: 35 of 35, 17 of 17 |

## PIECE 1 — THE CLASSIFICATION (TRACED from the branch's history; MEASURED by the commands quoted)

**The list.** `git diff --name-only origin/main...HEAD -- App Tools .claude Sources Package.swift` at the cut (`5d5ee856f`, the parked branch's tip and this branch's) names **89 files, not the brief's 88**: 3 skills, **9 under `Tools/`** (the brief counted 8; the ninth is `Tools/WalkKit/README.md` beside `castle-walk-lib.zsh`, `first-run-walk.sh`, `pins/press-exit-two.zsh`, `assert-tests-ran`, `comment-only`, `comment-only-pins.zsh`, `hosted-run`, `hosted-run-pins.zsh`), 13 phone test files and 64 Mac test files — those two counts as the brief has them. Nothing under `Sources/` or `Package.swift`. `origin/main` is `0112928e0`; the merge-base is `41356184a` (the branch's one merge of main, `eab3edc40`, has it as its second parent); between them main changed `notes/TICKETS.md` only (`git diff --stat 41356184a origin/main -- App Tools .claude Sources Package.swift` is empty), so main's content and the merge-base's are the same for every file here. The merge commit carries no resolution of its own (`git show --cc --name-only eab3edc40` lists no file).

**How each file was classed.** `git log --no-merges --format=%h origin/main..HEAD -- <file>` for every file, and each of the 40 code commits on the branch named by its unit from its subject (all 40 read): KEEP — unit 3 (`c8f77054c`, `5bf5045a6`, `acbf2f212`), unit 6 (`9e534552f`, `eddc0fe09`, `6be259c65`, `348c170f9`), session 5a (`81dcf6906`, `300eb7c50`, `ac195f952`, `41dee4d0b`), the idle-commit marks, session 5b's piece 1 (`6694ac989`, `d0c6829d7`, labelled IM below); PARK — unit 2 (`2a36cb609`, `a8e5bd624`, `7a01efd45`, `e4f7584ae`, `fd3a51967`, `45c424b20`, `92331dc87`), unit 2b (`3de6c64ed`, `29b549942`, `1258cf238`, `580cc9bcb`), unit 1b (`83bc7eeab`, `77c05f880`), unit 4 (`18b51e878`, `229e47d73`, `373dba35a`), session 5c's row A (`98c8b2b47`, `af899cd57`, `5e7ca40f4`, `902781889`, `f2395fc75`, `7b46c70aa`, `346fe9a35`, `b81fd858f`) and row B (`90592b98d`, `9928c248f`, `83e43e555`). The commits whose subject did not name the file were read by their file lists: `41dee4d0b` (5a's READY) touched only `LeftWindowsLetGo.swift`, which the yield later put back to main's text, so it is in no row; `7b46c70aa` touched only `VX349ListHeaderRestTests.swift`; `346fe9a35` only `LibraryCatalogEventWait.swift`; `45c424b20` only `MobileStoreMoments.swift`.

**THE MIXED CASE THE BRIEF ASKED ME TO FIND: there is none.** No file is touched by both a kept and a parked commit (MEASURED by the script below over all 89; the five files touched by two units — `FirstRoundAfterTheActTests`, `FirstRoundAfterTheReopenTests`, `FirstRunDrillTests`, `OfflineTypedUnlockRetryRoadTests`, `PairFollowFacesTests` — are touched by 5a AND the idle-commit marks, both KEPT). So no file is split by hunk; every parked file goes back to main's content whole, and every kept file stays byte for byte as the parked branch's tip has it.

**What leaves with no file of its own in the list, checked:** no kept file names a parked symbol. Before the removal, `git grep` for `SeededStoreTemplate|LibraryCatalogEventWait|VARIORUM_SEED_TEMPLATE|VARIORUM_LIBRARY_|VARIORUM_SCANS_ONE_BY_ONE|VARIORUM_PHONE_|StoreMoment|MobileSurfaceWaits` (and `StoreImage`, `withWelcomeLibraryWorld`, `withSherlockWorld`, `SurfaceWait`, `WaitedSurface`, `SurfaceChange`, `MobileSourceScans`) over `App Tools .claude Sources Package.swift` hits the 28 parked files and three files that are NOT in the branch's diff — `LibraryControlsFlowTests.swift`, `LibraryListFaceRigTests.swift`, `LibraryListHeaderDarkFaceTests.swift`, byte-identical to main — whose hits are main's own knobs under the `VARIORUM_LIBRARY_` prefix (`VARIORUM_LIBRARY_RIG_AUDIT`, `VARIORUM_LIBRARY_RIG_LISTING_HOLD`, `VARIORUM_LIBRARY_LIST_FACE…`), not the parked ones (`VARIORUM_LIBRARY_FIXED_SETTLE`, `VARIORUM_LIBRARY_WAIT_AUDIT`, `VARIORUM_LIBRARY_WAIT_LISTING_HOLD`). No kept file is among the hits.

**The fence (A-1324-4), before the first edit (`git fetch origin`, then `git diff --name-only origin/main...origin/<branch>` against the 89):** `vx-1170-takes-compare-follow-ups` `4fc95ee7f` (93 files), `vx-1232-lanes-tags-polish-2` `94531535a` (96), `vx-1232-comment-pass` `06df7b617` (90), `vx-1323-tag-delete` `81edca53d` (218), `vm-271-phone-editor-design` `b6e979eae` (3), `vx-1363-graph-table` `b1ebb8051` (1) — **0 shared with any. YIELDED: none.** (Every remote branch newer than main is in that list; `vx-1236-course-findings-intake` is older than main and merged.)

### The table (every file; the branch's commits on it, oldest first, by unit)

Units: U3 = unit 3 (the run driver) · U6 = unit 6 (the walk kit and the skills) · 5a = session 5a (the test debts) · IM = the idle-commit marks (session 5b's piece 1) — all KEEP; U2 = unit 2 (the phone's absences) · 2b = unit 2's rider (the phone's scans) · 1b = unit 1's session 1b (the phone's event waits) · U4 = unit 4 (the seeded-store template) · 5c-A / 5c-B = session 5c's rows A and B (the Library waits; the two scans) — all PARK.

| # | File (`App/Variorum/` left off) | Main has it? | The branch's commits that touch it, oldest first (unit) | Class |
|---|---|---|---|---|
| 1 | `.claude/skills/architect-phase/SKILL.md` | yes (M) | `9e534552f` U6 `348c170f9` U6 | **KEEP** |
| 2 | `.claude/skills/run-phase/SKILL.md` | yes (M) | `9e534552f` U6 `348c170f9` U6 | **KEEP** |
| 3 | `.claude/skills/stage-coordinator/SKILL.md` | yes (M) | `9e534552f` U6 `348c170f9` U6 | **KEEP** |
| 4 | `VariorumTests/AppBootstrapOffMainTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 5 | `VariorumTests/FirstRoundRoadTests.swift` | yes (M) | `d0c6829d7` IM | **KEEP** |
| 6 | `VariorumTests/KeptDefaults.swift` | no (A) | `300eb7c50` 5a | **KEEP** |
| 7 | `VariorumTests/KeptDefaultsTests.swift` | no (A) | `300eb7c50` 5a | **KEEP** |
| 8 | `VariorumTests/KeptIdleSweepMarks.swift` | no (A) | `6694ac989` IM | **KEEP** |
| 9 | `VariorumTests/KeptIdleSweepMarksTests.swift` | no (A) | `6694ac989` IM | **KEEP** |
| 10 | `VariorumTests/LeftWindowsCoverage.swift` | yes (M) | `81dcf6906` 5a | **KEEP** |
| 11 | `VariorumTests/LeftWindowsCoverageTests.swift` | yes (M) | `81dcf6906` 5a | **KEEP** |
| 12 | `VariorumTests/LibraryHandOffTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 13 | `VariorumTests/LibraryPortabilityDoorTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 14 | `VariorumTests/MCPStopRoadsDoorTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 15 | `VariorumTests/MCPWillLockRoadRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 16 | `VariorumTests/OutlineRoomTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 17 | `VariorumTests/Phase8ServicesTests.swift` | yes (M) | `d0c6829d7` IM | **KEEP** |
| 18 | `VariorumTests/Phase9cAuthWiringTests.swift` | yes (M) | `d0c6829d7` IM | **KEEP** |
| 19 | `VariorumTests/ProdTestRoadTests.swift` | yes (M) | `d0c6829d7` IM | **KEEP** |
| 20 | `VariorumTests/Protection/EmptySlotMakeMineRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 21 | `VariorumTests/Protection/FirstRoundAfterTheActTests.swift` | yes (M) | `300eb7c50` 5a `d0c6829d7` IM | **KEEP** |
| 22 | `VariorumTests/Protection/FirstRoundAfterTheReopenTests.swift` | yes (M) | `300eb7c50` 5a `d0c6829d7` IM | **KEEP** |
| 23 | `VariorumTests/Protection/FirstRunDrillTests.swift` | yes (M) | `300eb7c50` 5a `d0c6829d7` IM | **KEEP** |
| 24 | `VariorumTests/Protection/MakeMineRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 25 | `VariorumTests/Protection/OfflineTypedUnlockRetryRoadTests.swift` | yes (M) | `300eb7c50` 5a `d0c6829d7` IM | **KEEP** |
| 26 | `VariorumTests/Protection/OtherLibrariesDeleteRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 27 | `VariorumTests/Protection/PairFollowFacesTests.swift` | yes (M) | `300eb7c50` 5a `d0c6829d7` IM | **KEEP** |
| 28 | `VariorumTests/Protection/PlaintextExportBringInRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 29 | `VariorumTests/Protection/PreDesignLandingsRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 30 | `VariorumTests/Protection/PreDesignStartFreshRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 31 | `VariorumTests/Protection/ProtectionCrossingRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 32 | `VariorumTests/Protection/ProtectionFacesRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 33 | `VariorumTests/Protection/ProtectionRestoreReceiptTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 34 | `VariorumTests/Protection/ProtectionRoadRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 35 | `VariorumTests/Protection/ProtectionRoadTestSupport.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 36 | `VariorumTests/Protection/RoadAccountSurfaceTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 37 | `VariorumTests/Protection/RoadIdleDialRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 38 | `VariorumTests/Protection/RoadJoinFollowSurfaceTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 39 | `VariorumTests/Protection/RoadKeyDoorSurfaceTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 40 | `VariorumTests/Protection/RoadLockRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 41 | `VariorumTests/Protection/SecretCheckModelTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 42 | `VariorumTests/Protection/SetPassphraseRowRereadRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 43 | `VariorumTests/Protection/SyncReachabilityTriggerTests.swift` | yes (M) | `d0c6829d7` IM | **KEEP** |
| 44 | `VariorumTests/Protection/TypedUnlockRetryOccasionTests.swift` | yes (M) | `d0c6829d7` IM | **KEEP** |
| 45 | `VariorumTests/Protection/WordsCardAfterAccountActTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 46 | `VariorumTests/Protection/WordsLedgerCarryRouteTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 47 | `VariorumTests/SettingsLockCloseTests.swift` | yes (M) | `300eb7c50` 5a | **KEEP** |
| 48 | `VariorumTests/SyncBeforeRoundTests.swift` | yes (M) | `d0c6829d7` IM | **KEEP** |
| 49 | `VariorumTests/SyncWalkFenceTests.swift` | yes (M) | `d0c6829d7` IM | **KEEP** |
| 50 | `VariorumTests/TakesEntryBandTests.swift` | yes (M) | `ac195f952` 5a | **KEEP** |
| 51 | `VariorumTests/TierAndOnboardingTests.swift` | yes (M) | `d0c6829d7` IM | **KEEP** |
| 52 | `VariorumTests/TrashSearchModelTests.swift` | yes (M) | `ac195f952` 5a | **KEEP** |
| 53 | `Tools/WalkKit/README.md` | yes (M) | `eddc0fe09` U6 `6be259c65` U6 | **KEEP** |
| 54 | `Tools/WalkKit/castle-walk-lib.zsh` | yes (M) | `eddc0fe09` U6 | **KEEP** |
| 55 | `Tools/WalkKit/first-run-walk.sh` | yes (M) | `eddc0fe09` U6 | **KEEP** |
| 56 | `Tools/WalkKit/pins/press-exit-two.zsh` | no (A) | `eddc0fe09` U6 | **KEEP** |
| 57 | `Tools/assert-tests-ran` | yes (M) | `5bf5045a6` U3 | **KEEP** |
| 58 | `Tools/comment-only` | no (A) | `9e534552f` U6 | **KEEP** |
| 59 | `Tools/comment-only-pins.zsh` | no (A) | `9e534552f` U6 | **KEEP** |
| 60 | `Tools/hosted-run` | no (A) | `c8f77054c` U3 `acbf2f212` U3 | **KEEP** |
| 61 | `Tools/hosted-run-pins.zsh` | no (A) | `c8f77054c` U3 `5bf5045a6` U3 `acbf2f212` U3 | **KEEP** |
| 62 | `VariorumMobileTests/MobileBookFixesTests.swift` | yes (M) | `580cc9bcb` 2b | **PARK** |
| 63 | `VariorumMobileTests/MobileLibraryPagingRulesTests.swift` | yes (M) | `7a01efd45` U2 | **PARK** |
| 64 | `VariorumMobileTests/MobileLookSourceTests.swift` | yes (M) | `29b549942` 2b | **PARK** |
| 65 | `VariorumMobileTests/MobileNoteHoldTests.swift` | yes (M) | `fd3a51967` U2 | **PARK** |
| 66 | `VariorumMobileTests/MobileNoteOpenOnceTests.swift` | yes (M) | `e4f7584ae` U2 `92331dc87` U2 | **PARK** |
| 67 | `VariorumMobileTests/MobileRawErrorPinTests.swift` | yes (M) | `3de6c64ed` 2b | **PARK** |
| 68 | `VariorumMobileTests/MobileRenderedPixels.swift` | yes (M) | `83bc7eeab` 1b | **PARK** |
| 69 | `VariorumMobileTests/MobileShelfPerfTests.swift` | yes (M) | `a8e5bd624` U2 | **PARK** |
| 70 | `VariorumMobileTests/MobileStoreMoments.swift` | no (A) | `2a36cb609` U2 `45c424b20` U2 | **PARK** |
| 71 | `VariorumMobileTests/MobileStructuralTests.swift` | yes (M) | `1258cf238` 2b | **PARK** |
| 72 | `VariorumMobileTests/MobileSurfaceDriver.swift` | yes (M) | `83bc7eeab` 1b | **PARK** |
| 73 | `VariorumMobileTests/MobileSurfaceWaits.swift` | no (A) | `83bc7eeab` 1b | **PARK** |
| 74 | `VariorumMobileTests/MobileSurfaceWaitsTests.swift` | no (A) | `77c05f880` 1b | **PARK** |
| 75 | `VariorumTests/CalmButtonDisabledFaceTests.swift` | yes (M) | `9928c248f` 5c-B `83e43e555` 5c-B | **PARK** |
| 76 | `VariorumTests/LibraryCatalogEventWait.swift` | no (A) | `98c8b2b47` 5c-A `af899cd57` 5c-A `346fe9a35` 5c-A `b81fd858f` 5c-A | **PARK** |
| 77 | `VariorumTests/ModesSherlockMeasureTests.swift` | yes (M) | `18b51e878` U4 | **PARK** |
| 78 | `VariorumTests/NoLiteralColourTests.swift` | yes (M) | `90592b98d` 5c-B `83e43e555` 5c-B | **PARK** |
| 79 | `VariorumTests/ReadNoteHeightsTests.swift` | yes (M) | `18b51e878` U4 | **PARK** |
| 80 | `VariorumTests/ReadNoteLandingTests.swift` | yes (M) | `18b51e878` U4 | **PARK** |
| 81 | `VariorumTests/ReadingFlowEstimateTests.swift` | yes (M) | `18b51e878` U4 | **PARK** |
| 82 | `VariorumTests/SampleLibraryWelcomeTests.swift` | yes (M) | `18b51e878` U4 `229e47d73` U4 | **PARK** |
| 83 | `VariorumTests/SearchBandQuoteBesideATagTests.swift` | yes (M) | `5e7ca40f4` 5c-A | **PARK** |
| 84 | `VariorumTests/SearchEmptyAnswerSentenceTests.swift` | yes (M) | `902781889` 5c-A | **PARK** |
| 85 | `VariorumTests/SeededStoreTemplate.swift` | no (A) | `18b51e878` U4 `229e47d73` U4 `373dba35a` U4 | **PARK** |
| 86 | `VariorumTests/SeededStoreTemplateTests.swift` | no (A) | `18b51e878` U4 `229e47d73` U4 `373dba35a` U4 | **PARK** |
| 87 | `VariorumTests/VX349ListHeaderRestTests.swift` | yes (M) | `f2395fc75` 5c-A `7b46c70aa` 5c-A `b81fd858f` 5c-A | **PARK** |
| 88 | `VariorumTests/VX350SearchToggleMountTests.swift` | yes (M) | `98c8b2b47` 5c-A | **PARK** |
| 89 | `VariorumTests/VX895SearchFacetHeaderTests.swift` | yes (M) | `af899cd57` 5c-A | **PARK** |

**Totals:** KEEP 61 (3 skills, 9 `Tools/` files, 49 Mac test files: 38 of 5a's — 5 of them also IM's — and 11 IM's alone); PARK 28 (13 phone: U2 5, 2b 4, 1b 4; 15 Mac: U4 7 — `SeededStoreTemplate.swift`, `SeededStoreTemplateTests.swift` and the five suites that forward to it; 5c-A 6 — `LibraryCatalogEventWait.swift` and the five Library catalog suites; 5c-B 2 — `NoLiteralColourTests.swift`, `CalmButtonDisabledFaceTests.swift`); MIXED 0. The PARK set is exactly the brief's list (everything under `App/Variorum/VariorumMobileTests/`; the template, its pin and its five forwards; `LibraryCatalogEventWait.swift`, the five Library catalog suites, `NoLiteralColourTests.swift`, `CalmButtonDisabledFaceTests.swift`), and the KEEP set exactly its four kept units.

### The removal, as it will be made (piece 2)

- **Back to main's content** (`git restore --source=origin/main --staged --worktree -- <path>`; main has each): the phone's `MobileBookFixesTests`, `MobileLibraryPagingRulesTests`, `MobileLookSourceTests`, `MobileNoteHoldTests`, `MobileNoteOpenOnceTests`, `MobileRawErrorPinTests`, `MobileRenderedPixels`, `MobileShelfPerfTests`, `MobileStructuralTests`, `MobileSurfaceDriver` (10); the Mac's `CalmButtonDisabledFaceTests`, `ModesSherlockMeasureTests`, `NoLiteralColourTests`, `ReadNoteHeightsTests`, `ReadNoteLandingTests`, `ReadingFlowEstimateTests`, `SampleLibraryWelcomeTests`, `SearchBandQuoteBesideATagTests`, `SearchEmptyAnswerSentenceTests`, `VX349ListHeaderRestTests`, `VX350SearchToggleMountTests`, `VX895SearchFacetHeaderTests` (12).
- **Removed** (`git rm`; main does not have them): `MobileStoreMoments.swift`, `MobileSurfaceWaits.swift`, `MobileSurfaceWaitsTests.swift`, `LibraryCatalogEventWait.swift`, `SeededStoreTemplate.swift`, `SeededStoreTemplateTests.swift` (6).
- **Not touched:** the 61 kept files; every note under `notes/plans/` (the parked units' records stay: VX-1365 points at them); `LeftWindowsLetGo.swift` (main's text; its yielded header stays fenced).

## PIECE 2 — THE REMOVAL (this commit; MEASURED on the staged tree before the commit)

**Made:** `git restore --source=origin/main --staged --worktree --` the 22 files that main has (each checked present at `origin/main` with `git cat-file -e` first), and `git rm` of the 6 that main does not have (each checked absent there): 22 M, 6 D, 28 paths, nothing else. **What left, and where it stays:** the phone's event waits (unit 1, session 1b: `MobileSurfaceWaits.swift`, its pins, the two harness edits), its absence checks (unit 2: `MobileStoreMoments.swift` and five suites), its scans (unit 2b: four files); the seeded-store template (unit 4: the engine, its pin and its five suites' forwards); the Mac's fixed waits, rows A and B (session 5c: `LibraryCatalogEventWait.swift` and the five Library catalog suites; `NoLiteralColourTests.swift`, `CalmButtonDisabledFaceTests.swift`). Every one stays as written on the parked branch `vx-1324-test-harness-part-three` (kept; VX-1365 holds it), with its record under `notes/plans/vx-1324/`, which this branch keeps too.

**The three checks (each command's whole output):**

1. `git diff --cached --stat origin/main -- App/Variorum/VariorumMobileTests` → *(nothing)*: the phone's test target is main's, byte for byte. (Taken against `origin/main` directly; `origin/main...HEAD` reads the same once committed, since main and the merge-base agree on every file here — PIECE 1.)
2. `git grep --cached -n -E 'SeededStoreTemplate|LibraryCatalogEventWait|VARIORUM_SEED_TEMPLATE|VARIORUM_LIBRARY_|VARIORUM_SCANS_ONE_BY_ONE|VARIORUM_PHONE_|StoreMoment|MobileSurfaceWaits' -- App Tools .claude Sources Package.swift` → 13 lines, all in three files main has and this branch never changed — `LibraryControlsFlowTests.swift` 4, `LibraryListFaceRigTests.swift` 8, `LibraryListHeaderDarkFaceTests.swift` 1 — and the same grep over `origin/main` gives the same 13 lines, byte for byte (`diff` empty): main's own knobs under the `VARIORUM_LIBRARY_` prefix (`…_RIG_AUDIT`, `…_RIG_LISTING_HOLD`, `…_LIST_FACE…`). No parked name is left: the parked knobs (`VARIORUM_LIBRARY_FIXED_SETTLE`, `…_WAIT_AUDIT`, `…_WAIT_LISTING_HOLD`) and the parked types (`StoreImage`, `withWelcomeLibraryWorld`, `withSherlockWorld`, `SurfaceWait`, `WaitedSurface`, `SurfaceChange`, `MobileSourceScans`) grep to nothing.
3. `git diff --cached --stat vx-1324-test-harness-part-three -- <the 61 kept paths>` → *(nothing)*: every kept file is byte-identical to the parked branch's tip (`5d5ee856f`). Beside it: `git diff --cached --name-status vx-1324-test-harness-part-three` lists the 22 M and 6 D above and this record (A) — nothing else, and nothing outside the two test targets but the record; and the staged tree against main names exactly 61 files under `App Tools .claude Sources Package.swift`, the same 61 as PIECE 1's KEEP rows (`diff` of the sorted lists empty).

**No scratchpad probe is carried:** neither test target has a `scratchpad/` folder in this worktree.

## PIECE 3 — THE BUILD LINE (WRITTEN; NOT RUN — a QUIET is on, and the build waits for the orchestrator's word)

One Mac `build-for-testing` from scratch, in this worktree (nothing else of this run builds here, so no pinned checkout is needed — A-1324-25's condition is another session's uncompiled edits in the same tree, and this worktree has only this session). The phone target is main's again, byte for byte (PIECE 2, check 1), so it is not built. Disk: 67 GiB free at the plan (`df -h`); one Mac set is about 3.3 GB.

```zsh
cd ~/dev/variorum-vx-1324-green/App/Variorum
[[ -e ~/dev/variorum-vx-1324/App/Variorum/DerivedData/vx1324-QUIET ]] && print QUIET   # read IMMEDIATELY before; if it prints, nothing starts
git status --porcelain; git rev-parse --short HEAD                                     # empty; the commit the products are built at
[[ -e DerivedData/vx1324-green ]] && print "the folder exists: not from scratch"       # it must not
mkdir -p DerivedData                                                                   # ignored; absent in a fresh worktree
perl -MPOSIX -e 'my $p = fork // die; if ($p == 0) { POSIX::setsid(); open STDIN, "<", "/dev/null" or die; open STDOUT, ">", "DerivedData/vx1324-green-build.log" or die; open STDERR, ">&STDOUT" or die; exec "xcodebuild", "build-for-testing", "-scheme", "Variorum", "-destination", "platform=macOS", "-configuration", "Debug", "-derivedDataPath", "DerivedData/vx1324-green" } print "started $p\n"'
# then poll, each call well under three minutes:
#   for i in {1..30}; do grep -q -E '\*\* TEST BUILD (SUCCEEDED|FAILED) \*\*' DerivedData/vx1324-green-build.log && break; sleep 5; done; tail -3 DerivedData/vx1324-green-build.log
```

**Read after it ends:** the line `** TEST BUILD SUCCEEDED **` (or every `error:` line, each traced before anything else); every `warning:` on a line of a kept file this run changed (`git diff -U0 origin/main...HEAD -- App` gives the lines); the one `.xctestrun` under `DerivedData/vx1324-green/Build/Products/` (session 5a's was `Variorum_Variorum_macosx27.0-arm64.xctestrun`). **Predicted:** SUCCEEDED, no warning on a changed line — the kept code compiled whole twice before with the parked code beside it (session 5a's set at `eab3edc40`; session 5c's at `346fe9a35`, which held 5a's and the marks' files exactly as they are here), and no kept file names a parked symbol (PIECE 2, check 2). What this build shows that no earlier one did: the kept code compiling WITHOUT the parked files beside it — and the committed tree with no probe in it (session 5a's open item, its NOT DONE (5)).

### THE BUILD, READ (MEASURED, 2026-12-14, after the lift the orchestrator relayed)

- **At the start:** the QUIET flag absent (read immediately before); `git status --porcelain` empty; HEAD `6ecc23479`; `DerivedData/vx1324-green` absent (from scratch); another effort's phone `build-for-testing` running beside it (not this run's); load 27.48 33.31 21.37; 57 GiB free.
- **Started 05:05:19** (the build line as written, its own session, pid given by the fork); polled in short foreground calls; **"** TEST BUILD SUCCEEDED **"**, the log last written **05:10:30** — about 5 min 11 s. `grep -c 'error:'` → 0.
- **Warnings:** 226 lines in all; in the kept files, five — `LibraryPortabilityDoorTests.swift:85`, `Phase8ServicesTests.swift:369` and `:418`, `Phase9cAuthWiringTests.swift:374` and `:493`, each "no calls to throwing functions occur within 'try' expression" — and `git blame` puts every one of those five lines in a commit main already has (`17ca9f911`, `6f4c1190b`, `803777d13`, `7d5dc3ddc`, `2ac23d03a`): **no warning on a line this run changed.** (Sessions 5a and 5b saw the same ones.)
- **Nothing was changed to compile**: no kept file leaned on a parked one. This is also session 5a's open item closed: the committed tree compiles with no probe in it.
- **The run description:** `DerivedData/vx1324-green/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` (`$X` in every leg).

## PIECE 4 — THE HEADLESS PINS (MEASURED, 2026-12-14 04:19–04:22, at `d0f6333ab`, this worktree; shell and Python only)

Each script's header and what it calls were read first (TRACED): `Tools/hosted-run-pins.zsh` runs copies of the driver, `Tools/stage` and `Tools/assert-tests-ran` in a temporary folder under a throwaway `HOME`, with `xcodebuild` and `sample` as stubs first on its `PATH` (its own check that `whence -p` finds them there), and its `swift test` case is refused by the driver before anything runs (exit 70, "not-ran"; no mutant takes that refusal out); `Tools/comment-only-pins.zsh` builds throwaway git repositories in a temporary folder; `Tools/WalkKit/pins/press-exit-two.zsh` cuts `press` out of the walk script by its own text and sources the Castle walk library under a throwaway `HOME`, with `vis-ax` a stub and the author check, the activation, `osascript`, `cliclick` and `sleep` functions that only log (the library's `swiftc` lines are inside `wk_setup` and `wk_words_guard_build`, which the pin never calls). None starts a compiler, a test host, a simulator, the app, or a pointer, key or capture tool; none posts to the screen. `first-run-walk.sh` was not run in any form.

| Script | Its own line, as printed (the absolute path written `~/…`) | The record's figure | Seconds |
|---|---|---|---|
| `zsh Tools/hosted-run-pins.zsh` | "hosted-run pins: 0 failing of 35 (under: ~/dev/variorum-vx-1324-green/Tools/hosted-run)" — 35 PASS lines | 35 green (unit 3) | 26 |
| `zsh Tools/hosted-run-pins.zsh --mutants` | "hosted-run mutants: 17 of 17 went red (under: ~/dev/variorum-vx-1324-green/Tools/hosted-run)" | 17 of 17 | 82 |
| `zsh Tools/comment-only-pins.zsh` | "comment-only pins: 0 failing of 21 (under: ~/dev/variorum-vx-1324-green/Tools/comment-only)" | 21 green (unit 6) | 3 |
| `zsh Tools/comment-only-pins.zsh --mutants` | "comment-only mutants: 14 of 14 went red" | 14 of 14 | 2 |
| `zsh Tools/WalkKit/pins/press-exit-two.zsh` | "press-exit-two: 0 failing of 9 (under: ~/dev/variorum-vx-1324-green/Tools/WalkKit/first-run-walk.sh · ~/dev/variorum-vx-1324-green/Tools/WalkKit/castle-walk-lib.zsh)" | 9 green (unit 6) | 1 |

Each exited 0. Load 2.4–2.6 at the time (`uptime`). Afterwards `git status --porcelain` was empty and no `__pycache__` folder was left.

## WINDOW PLAN (piece 5; every leg RUNS prebuilt products with `test-without-building`; no build, source or scheme edit inside the window; NOT timing legs — no QUIET machine asked)

**(1) The tree and the products.** Products: `App/Variorum/DerivedData/vx1324-green` (PIECE 3), built at this branch's commit that READY names; every later commit is notes only (`git diff --stat <built> HEAD -- App Tools .claude` empty at the GO). The run description: the one `.xctestrun` under `DerivedData/vx1324-green/Build/Products/` (read by `ls` at READY and written into each command as `$X`). No probe: the legs run the kept tree as it will merge — the three probes of the records (5a's, the marks' inside 5c's) were evidence for the build, kept as text, and are not run again (the brief).

**(2) The legs**, each from `~/dev/variorum-vx-1324-green/App/Variorum` as

```zsh
../../Tools/hosted-run --targeted --expect-at-least <N> --evidence DerivedData/vx1324-green-window/<LEG> \
  --note "unit 9: <LEG> on the green branch's products (<built sha>)" \
  -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${only[@]}"
```

no `--claim` (more legs and reads follow each; the session releases after the last export); `--targeted` adds `-collect-test-diagnostics never` (A-1324-7). `only=(${^types/#/-only-testing:VariorumTests/})` — each entry `-only-testing:VariorumTests/<Type>`, TYPE names only; the driver's meta writes the names given against the suites the log shows started. **Each array re-counted on this tree** (MEASURED by reading: `probes/u9-count-tests.py.txt` counts the `@Test` functions in each type's body, its nested types and every `extension` of it, over code with comments and strings blanked; every type is a top-level suite, as each leg's 30 / 15 / 5 suites-started showed when it last ran):

| Leg | `types` (count) | Tests (re-counted here; the record's figure) | Where it last ran green |
|---|---|---|---|
| L1 | `LeftWindowsCoverageTests KeptDefaultsTests OutlineRoomTests TrashSearchModelTests TakesEntryBandTests` (5) | 10 + 5 + 9 + 8 + 11 = **43** (43) | session 5a's L1: "✔ Test run with 43 tests in 5 suites passed after 30.229 seconds." |
| M (the idle-commit marks) | `IdleSweepMarkTests FirstRoundRoadTests Phase9cAuthWiringTests SyncBeforeRoundTests ProdTestRoadTests SyncWalkFenceTests HostedSyncStatusReadTests PairFollowDoneDurableTests SyncReachabilityTriggerTests FirstRoundAfterTheReopenTests FirstRoundAfterTheActTests OfflineTypedUnlockRetryRoadTests TypedUnlockRetryOccasionTests FirstRunDrillTests KeptIdleSweepMarksTests` (15) | 2 + 7 + 14 + 8 + 14 + 7 + 3 + 1 + 9 + 3 + 5 + 5 + 5 + 11 + 4 = **98** (98) | session 5c's P1: "✔ Test run with 98 tests in 15 suites passed after 119.941 seconds." |
| L2 | `MCPWillLockRoadRouteTests EmptySlotMakeMineRouteTests MakeMineRouteTests PlaintextExportBringInRouteTests PreDesignLandingsRouteTests PreDesignStartFreshRouteTests ProtectionCrossingRouteTests ProtectionFacesRouteTests ProtectionRoadRouteTests LibraryHandOffTests LibraryPortabilityDoorTests MCPStopRoadsDoorTests OtherLibrariesDeleteRouteTests RoadIdleDialRouteTests WordsClipboardLockRouteTests RoadLockRouteTests WordsLedgerCarryRouteTests SettingsLockCloseTests FirstRoundAfterTheActTests FirstRoundAfterTheReopenTests FirstRunDrillTests OfflineTypedUnlockRetryRoadTests PairFollowDoneDurableTests SecretCheckBootstrapTests WordsCardAfterAccountActTests AppBootstrapOffMainTests SetPassphraseRowRereadRouteTests RoadJoinFollowSurfaceTests ProtectionAccountRouteTests ProtectionRestoreReceiptTests` (30) | 4 2 2 2 2 4 5 5 8 3 6 6 2 2 2 5 2 5 5 3 11 5 1 2 7 4 1 5 2 1 = **114** (114) | session 5a's L2: "✔ Test run with 114 tests in 30 suites passed after 131.803 seconds." |

**(3) The order, and the Debug defaults around each leg** (reads only; the brief's "exported before and after and compared key by key"):

1. **At the GO:** zero Variorum instances by path (`pgrep -lx Variorum`; `pgrep -lf "MacOS/Variorum$"`; the installed app's folder written `/Applications/[V]ariorum.app/Contents/MacOS`); no booted simulator; `git status --porcelain` empty and the code equal to the built commit's; no other `xcodebuild` of this session's; `pgrep -fl "Problem Reporter"`; `uptime`.
2. **E0:** `defaults export io.lduarte.Variorum.debug ~/.variorum/vx1324-u9-E0.plist` (refused if the file exists — a fresh name each time); the reminder test suite's key count (`io.lduarte.Variorum.vx306-reminder-tests.plist` in the Debug container's `Preferences`, read with `plistlib`); the four `OutlineRoomTests` keys and both `IdleCommitSweepMark.*` values as found.
3. **L1**, then **E1**; **M**, then **E2**; **L2**, then **E3** — each export compared with the one before it by `probes/u9-defaults-diff.py.txt` (keys added, removed, changed; the reminder suite's count), and E3 with E0.
4. **At the end:** zero instances by path; the result lines in the ENVIRONMENT TRAPS' form, one a leg (the run's own line, executed against expected, skipped, every failing test, restarts, new crash reports counted by time with `Retired/`, Problem Reporter — each from the driver's `meta.txt` and `result.txt`); `Tools/stage release --who vx-1324`. The products stay until the orchestrator's word (the ladder and the gate may want them).

**(4) Predicted, before anything runs:**

- **L1** (`--expect-at-least 43`): "✔ Test run with 43 tests in 5 suites passed" (about 30 s); executed 43, skipped 0; suites named 5, started 5; **the coverage line "left-windows coverage: 889 files, 323 make a window, 390 helpers, opt-outs none"** — 887 at session 5a's L1 plus the marks' two new files (`KeptIdleSweepMarks.swift`, `KeptIdleSweepMarksTests.swift`; neither makes or names a window — grep), the parked new files gone: 892 Swift files under the target on the parked tip, 889 here (`find`, the scratchpad skipped as the scan skips it); 0 uncovered. The scan reads the sources from the worktree at RUN time, so the worktree must hold exactly the committed tree. **E0 → E1: 0 keys added, removed or changed** (5a's L1: the four keys as found; `KeptDefaultsTests`' app-domain entry removed in and out); the reminder suite's count unchanged.
- **M** (`--expect-at-least 98`): "✔ Test run with 98 tests in 15 suites passed" (about 120 s); executed 98, skipped 0; 15 named, 15 started; no known issue; **the marks' guard silent** (0 lines holding "outside `.keptIdleSweepMarks`"). **E1 → E2: 0 keys changed** (5c's P1 read 0 / 0 / 0 on the same files).
- **L2** (`--expect-at-least 114`): "✔ Test run with 114 tests in 30 suites passed" (about 132 s); executed 114, skipped 0; 30 named, 30 started; no known issue; **both guards silent** (0 lines holding "outside `.keptDefaults(suite:)`", 0 holding "outside `.keptIdleSweepMarks`" — the five of the 30 that reach a services composition through `FirstRoundWorld.composeServices` carry the marks' trait: `FirstRoundAfterTheActTests`, `FirstRoundAfterTheReopenTests`, `FirstRunDrillTests`, `OfflineTypedUnlockRetryRoadTests`, `PairFollowDoneDurableTests`; the other 25 compose no services — TRACED: the 16 test-side `AppServices(` compositions are in ten files, each with its guard line, and the eleventh file that names `AppServices(` holds it in a string a source scan reads). **E2 → E3: 0 keys changed — including `IdleCommitSweepMark.Variorum`, which session 5a's L2 left moved (F-1324-3) on a tree WITHOUT the marks' trait;** this leg is the first run of the 30 with it. The reminder suite's count unchanged. A mark that moves here anyway is the marks' own stated READING (a sweep's write racing the test's stop; 5b's PIECE 1, "What stays a reading") — said by name and traced, never restored by hand.
- **E0 → E3:** 0 keys differ.

**Predicted reds: none.** Any failing test, a guard line, a moved key, or a count off its prediction is mine to explain before anything else.

**(5) Minutes, honestly:** L1 about 1, M about 2.5, L2 about 2.5, the four exports and the reads about 2, the checks at the GO and the end about 2 — **about 10; asking 15.** Not timing legs: no QUIET machine needed; they may run beside other efforts' builds.

**(6) A rule of the window:** an unpredicted red ends the window after that leg's read: no further leg starts, the last export is taken, the stage is released, and the red comes back traced.

## PIECE 6 — THE FINAL COMMENT PASS (CLAUDE.md's comment rule; the brief: no dates, no unit, leg or ruling ids in code; a comment naming a parked thing corrected in place)

**Read, every one (TRACED):** each comment line the kept diff adds against main — 158 in the Swift files (`git diff -U0 origin/main...HEAD -- App`, the lines that open with `//`, `///`, `/*` or `*`, and the six trailing `//` notes in `LeftWindowsCoverage.swift`'s parser, each naming the shape it steps over: `->`, `T? / T!`, `T<…>`, `Module.T`, `W<T>`, `class W<T>: NSWindow`), and every `#` line and help line the kept diff adds under `Tools/`, plus the README's added lines; then a scan of the same for dates, unit / session / leg / round / batch ids, ruling and finding ids (`[AFRSHP]-1nnn-n`), status words (PROVISIONAL, PENDING, TODO, FIXME, WIP), line-number pointers, future tense, and every parked name.

**Corrected in place (this commit):** `Tools/hosted-run`'s header ended its first sentence "… within the limits A-1324-10 sets a script of this kind." — a ruling id of this run in code. Now: "… a window reads; what it may touch is THE CLAIM and NEVER below." — the two sections of the same header that state those limits. A comment-only change: `zsh -n` clean, and the driver's pins re-run on it: "hosted-run pins: 0 failing of 35" (25 s) and "hosted-run mutants: 17 of 17 went red" (81 s) (MEASURED). It is the one place a kept file now differs from the parked branch's tip; PIECE 2's check 3 was taken before it.

**Kept as they are, with why:**
- **No comment in the kept code names a parked thing** (PIECE 2, check 2, and the scan above).
- **The pointers are one a comment and are tickets** (VX-1299, VX-1312, VX-1313, VX-1315, VX-1333, VX-677) or `notes/`-free file references inside the kit (`Tools/WalkKit/README.md`, `pins/press-exit-two.zsh`).
- **Measured mechanism notes stay** (the comment rule keeps them): the Takes entry landing "measured about 0.3 s in" and the state's 1.2-s life (`TakesEntryBandTests`); the 200-ms main-thread hold in the marks' pin (an oracle's explanation); the README's "On macOS 27.0.1 … AXError -25200" (the measured answer behind the workaround).
- **The dates in `Tools/hosted-run-pins.zsh`** ("Test Suite 'All tests' started at 2026-12-13 20:00:00.000.") are the stub's fixture lines — the shape of an `xcodebuild` log the reader parses — not comments.
- **The three skills' seven lines** are not code: their wording, and their one pointer a line (R-1321-3, VX-1332), are A-1324-16's ruling, and her four gate lines are untouched (unit 6's identity check). Not edited.
- **`LeftWindowsLetGo.swift`'s yielded header** (session 5a's): left as main has it — still fenced by Takes & Compare's open branch (the brief).

## FOR THE ORCHESTRATOR (at PLANNED)

1. **The brief's count is one short:** 89 files against main, not 88 — the ninth `Tools/` file is `Tools/WalkKit/README.md` (unit 6's workaround and press note). It is KEPT like the rest of unit 6.
2. **No file needed splitting:** no file is touched by both a kept and a parked commit, so the removal is 22 whole restores and 6 removals; every kept file was byte-identical to the parked tip at the removal (check 3). The comment pass then changed one kept comment (`Tools/hosted-run`, line 4) — the only kept file that now differs from the parked tip.
3. **The build needs no pinned checkout:** this worktree holds only this session's commits and no uncompiled edit of another session. The build line is PIECE 3; it starts at your word after the lift (the QUIET flag read immediately before).
4. **The stage request, when the build has succeeded:** one window, about 10 minutes of legs, **asking 15**, not timing (no QUIET machine), three legs in this worktree through `Tools/hosted-run --targeted` with no `--claim`, the Debug domain exported around each leg into `~/.variorum/vx1324-u9-E0…E3.plist` (reads only). READY follows the build.
5. **Main must not move into this branch before the window unless the predictions are re-read:** VX-1363's alarm (one new test file in the Mac target) would make L1's coverage line 890 files, not 889, and every whole-run count one more. The predictions are for this tree as committed.
6. **What this window closes beside the brief:** session 5a's open item, the committed tree compiling without a probe (its NOT DONE (5)), is shown by the build; L2 is the first run of the 30 reminder-reaching suites with the idle-commit marks' trait on five of them, so its Debug-domain comparison is the first reading of F-1324-3 closed on those suites. **Not closed here:** VX-1320's whole-run reading (A-1324-21 (4): the reminder suite's count and the Debug domain at both ends of a whole Mac run) — a whole run's, the green PR's gate the natural place.
7. **A-1324-38's remaining steps are yours:** the parked branch's later notes merged into this one before the PR, the roster re-listed, the ladder, the gate. Nothing of those was done here.

## WHAT I DID NOT VERIFY

- **That the reduced tree compiles** — PENDING the build (PIECE 3). Every "kept code needs nothing parked" claim rests on the history (no mixed file) and the grep (no parked name), not on a compiler.
- **Any hosted leg on this tree** — PENDING the window. The three legs' counts are re-counted by reading the sources (43, 98, 114), not by a run.
- **That no Swift `#if` or macro hides a parked name the grep could not see** — the grep reads text; the build is the check.
- **`first-run-walk.sh --self-test`** — not run, in any form (the brief; its earlier refusal by the harness's check).

## THE WINDOW, READ (claim `vx-1324` 05:11 → released 05:17:52 on 2026-12-14, the stage coordinator's GO relayed by the orchestrator; normal host, not timed; products `DerivedData/vx1324-green` at `6ecc23479`, the tree `1fea50fbe` — notes only since, clean)

**The claim:** the orchestrator's exact line, from the worktree — "STAGE RELEASED (was 'coord-for-vx-1324')", then "STAGE CLAIMED by 'vx-1324' for 18 min". **At the GO (05:12:07):** the QUIET flag absent; zero Variorum instances by both strict forms; no Problem Reporter; no booted simulator; 0 `.ips` in `DiagnosticReports/` (with `Retired/`), and a crash marker touched; no SEAM file; load 6.86. **The SEAM file was read after each leg:** absent each time.

| Leg | Start → end | The run's own line | Executed / expected · skipped · suites named / started | Failing tests · restarts · new crash reports · Problem Reporter · instances |
|---|---|---|---|---|
| L1 (5 types) | 05:12:22 → 05:13:00 | "✔ Test run with 43 tests in 5 suites passed after 29.326 seconds." | 43 of 43 (passed 43, failed 0, expected failures 0) · 0 · 5 / 5 | none · 0 · 0 · none · none at both ends. xcodebuild's own 33.4 s; exit 0 by itself; VERDICT GREEN. Load 5.87 → 8.39 |
| M (15 types) | 05:13:09 → 05:15:16 | "✔ Test run with 98 tests in 15 suites passed after 118.560 seconds." | 98 of 98 (98, 0, 0) · 0 · 15 / 15 | none · 0 · 0 · none · none. xcodebuild 120.5 s; exit 0 by itself; GREEN. Load 8.44 → 18.89 |
| L2 (30 types) | 05:15:27 → 05:17:49 | "✔ Test run with 114 tests in 30 suites passed after 134.841 seconds." | 114 of 114 (114, 0, 0) · 0 · 30 / 30 | none · 0 · 0 · none · none. xcodebuild 137.5 s; exit 0 by itself; GREEN. Load 18.74 → 13.08 |

No known issue in any leg; no hang after a verdict (the driver stopped nothing). Each leg's console log, bundle, `meta.txt` and `result.txt` are in the ignored `App/Variorum/DerivedData/vx1324-green-window/{L1,M,L2}/`.

**The coverage scan's own line (L1):** "left-windows coverage: 889 files, 323 make a window, 390 helpers, opt-outs none" — exactly as predicted.

**The guards, from the console logs (`LC_ALL=C grep -a -c`):** "outside `.keptDefaults`" 0 in L1, 0 in M, 0 in L2; "outside `.keptIdleSweepMarks`" 0 in L1, 0 in M, 0 in L2.

**The Debug domain (`defaults export io.lduarte.Variorum.debug` into `~/.variorum/vx1324-u9-E0…E3.plist`, compared by `probes/u9-defaults-diff.py.txt`):** E0 (05:12:15) 1,395 keys — the three widths absent, `readModeOutlineShown` true, `IdleCommitSweepMark.Variorum` `2026-12-14T09:26:30.057Z`, `IdleCommitSweepMark.Variorum-dev` `2026-12-14T09:27:13.327Z`. **E0 → E1 (across L1): added 0, removed 0, changed 0. E1 → E2 (across M): 0 / 0 / 0. E2 → E3 (across L2): 0 / 0 / 0. E0 → E3: 0 / 0 / 0.** So `IdleCommitSweepMark.Variorum`, which session 5a's L2 left moved on a tree without the marks' trait (F-1324-3), did not move across the same 30 suites with it.

**The reminder test suite** (its plist in the Debug container's `Preferences`, copied and read with `plistlib`): **10,612 keys at E0, E1 and E2.** The copy taken for E3 (05:17:52) read 10,613 — one key more, `variorum.calmAsks.passphrase.<id>.launches = 1`. **Traced as the file lagging, not a leak (MEASURED):** the file's own modification time was 05:17:53, one second AFTER that copy — the preferences daemon writes the file after the fact, and the run's host had ended at 05:17:49; the file re-read at 05:18:20 holds 10,612 keys and **equals E2's key for key**, the added key gone. So across L2 the trait removed what a test added, and the copy caught the file between the daemon's two writes. (The Debug domain's exports go through the daemon, so they have no such lag; the reminder suite is a file read, which does.) The container's `Preferences` folder held 32,962 files at E0 (VX-964's debris; not counted per leg).

**At the release (05:17:52, at once after E3):** "STAGE RELEASED (was 'vx-1324')". Then zero instances by both forms; no Problem Reporter; 0 crash reports newer than the window's marker; load 13.31. **The products are kept** (`DerivedData/vx1324-green`, at the orchestrator's word).

**Against the predictions:** every leg's line, count, suite count, coverage line, guard and export as predicted; the one reading off its prediction on its face — the reminder suite's 10,613 at E3 — traced above to the file's late write, the suite equal to E2's once written.

## THE LADDER'S FIXES (round 1, the green PR's cold review at `1e273a008`; its table is the plan's "THE LADDER — the green PR's cold review"; findings 1, 4 and 5 are records, the orchestrator's)

| # | Commit | What changed | Evidence |
|---|---|---|---|
| 2 (MINOR, bug-class) | `e29f2798f` (and `a78c56f23`, the header paragraph rewrapped, comments only) | `Tools/comment-only`: a backtick opens a raw identifier, read to its closing backtick on the same line as a literal — byte for byte, and nothing inside it opens a comment, a string or a regex; an unterminated one makes the file UNREADABLE (never YES). Its header names raw identifiers among what is kept byte for byte. | **Pin first:** `case_raw_identifier` (`raw-ident-line`: `` @Test func `a // b`() { x() } `` → `{ y(); z() }`; `raw-ident-block`: the same change between `` `a /* b` `` and `` `c */ d` ``). **Red on the tool as it stood (MEASURED):** "comment-only pins: 2 failing of 23" — both answered "SAME … comment-only: YES …", exit 0. **Green after:** "comment-only pins: 0 failing of 23". **Its mutant** `raw-identifier-unread` (the handling taken out): "RED raw-identifier-unread — raw-ident-line, raw-ident-block failed against the copy without its rule"; "comment-only mutants: 15 of 15 went red". Over every tracked Swift file (unit 6's sweep probe): "files 2922 unparsed 0 bare-regex spans 29" — no file the fix makes unreadable. |
| 3 (MINOR, PROVISIONAL) | `75b2112e0` | `Tools/hosted-run`: `--gate` beside `--targeted` adds no `-collect-test-diagnostics` (the line that adds it for `--targeted` is unchanged; a gate's leg clears it right after); a gate's command that carries the option with ANY value is refused (72) — a plain targeted run still accepts `never` and refuses another value, so the gate's refusal is the whole run's, not today's targeted one; `--gate` without `--targeted` (with `--whole`, or alone) is refused (70) by name; `meta.txt` and `result.txt` say "mode: targeted --gate (a merge gate's named leg: no -collect-test-diagnostics)". Header and usage say it in the present tense, one pointer (VX-1315). `Tools/assert-tests-ran --help` gains one line: "A merge gate's named leg (the tests the in-front road skips) takes --targeted --gate." | **Pins:** `targeted-gate` (ran, `no-diag`, the bundle, the files, the run's line quoted, `gate-said` — the result and the meta both say the gate's mode, `suites-1`); `gate-whole` (70, not run); `gate-diag-never` (72, not run); `targeted-pass` still pins `--targeted` alone adding the option once; the `convention` pin now also holds the new help line. **Red on the driver as it stood (MEASURED, the new pins against `git show HEAD:Tools/hosted-run`):** "hosted-run pins: 2 failing of 38" — `targeted-gate` and `gate-diag-never`, each refused "unknown option --gate" (70). (`gate-whole` passes on the old driver for that same reason; its own mutant is its red.) **Green after (MEASURED, 05:56):** "hosted-run pins: 0 failing of 38". **Mutants added** (one per new branch): `gate-gets-option` (the clearing line deleted → `targeted-gate` red), `gate-with-whole` (the 70 refusal deleted → `gate-whole` red), `gate-carries-option` (the 72 refusal deleted → `gate-diag-never` red), `gate-unsaid` (the mode's words never set → `targeted-gate` red) — **their run is OWED** (the QUIET). |
| 6 (MINOR, comment) | `68a09fd91` | `Tools/hosted-run-pins.zsh`'s header: "(with --mutants: every mutant went red and the unchanged script passed)" → "(with --mutants: every mutant went red)". `Tools/comment-only-pins.zsh`'s header was checked: it never said it. | comment only |
| 7 (NIT) | `6be8affd1` | `KeptDefaultsTests.theGuardRecordsAnIssueOutsideTheTrait` and `KeptIdleSweepMarksTests.theGuardRecordsAnIssueOutsideTheTrait`: the guard called outside every scope (neither suite carries its trait at suite level, so outside is reachable in both — each test's premise line says so), inside `withKnownIssue("the guard, called outside the trait, records its issue")` matched on the guard's own words (`` `<the scratch suite>` outside `.keptDefaults(suite:)` for it `` and `` outside `.keptIdleSweepMarks` ``) — green exactly when the guard records that issue; a known issue that never comes fails the test. Each doc says it is the check of the guard itself. The only known-issue calls this PR adds. | **WRITTEN, NOT COMPILED** (a build hold). Owed: the build, then the short leg below. |
| 8 (NIT) | `6e83e6ba8` | The three skills: "Four more gate rules" → "Five more gate rules"; the crash-report sentence leaves the comment-only bullet for its own: "- **Crash reports are counted by time** (VX-1332): across `DiagnosticReports/` and `DiagnosticReports/Retired/`, never by a total." Unit 6's record, THE WORDS FOR HER, its identity check and its count follow in place. | **MEASURED** (`probes/u6-gate-check.py.txt`, read-only, 05:57): "b76666b3adb878ca   23 lines" for each of the three skills; "the three sections byte-identical: True"; "her four lines … byte-identical to origin/main's: True" for each. Still PROVISIONAL until she has read them. |
| 9 (NIT, comment) | `68a09fd91` | `KeptDefaults.swift`'s header: "A road into a fixed suite guards itself …" → "A road that writes there guards itself …" (the bootstrap mints and the by-name WRITERS), "… a suite that writes it without the trait is caught where it writes …", and "A road that only reads it is not guarded." | comment only |

### RUNS OWED (none started after 05:59 — the QUIET; the build hold)

1. **The headless pins and mutants, all of them, after the lift:** `zsh Tools/hosted-run-pins.zsh` (predicted "0 failing of 38"), `zsh Tools/hosted-run-pins.zsh --mutants` (predicted "21 of 21 went red" — 17 as before and the four gate mutants), `zsh Tools/comment-only-pins.zsh` ("0 failing of 23"), `--mutants` ("15 of 15 went red"), `zsh Tools/WalkKit/pins/press-exit-two.zsh` ("0 failing of 9"). Run before 05:59 and quoted above: the hosted-run pins (2 of 38 red on the old driver; 0 of 38 on the new), the comment-only pins (2 of 23 red on the old tool; 0 of 23 on the new) and the comment-only mutants (15 of 15).
2. **The build, after the build hold:** the Mac `build-for-testing` again, INCREMENTAL into the kept `DerivedData/vx1324-green` (only test files changed: `KeptDefaults.swift`'s comment and the two pins), read for errors and for warnings on the changed lines.
3. **One short hosted leg** (`Tools/hosted-run --targeted`, no `--claim`, not timed), on those products: `types=(KeptDefaultsTests KeptIdleSweepMarksTests)` (2), `--expect-at-least 11` — 6 + 5 (each suite one test more). Predicted: "━ Test run with 11 tests in 2 suites passed after … seconds with 2 known issues." — executed 11, skipped 0, 2 named / 2 started, the two known issues exactly the two new pins' (each matched on its guard's words, at its `expectKept` call); the console log holding each guard's sentence once (the known issues' own); the Debug domain exported before and after (`~/.variorum/vx1324-u9-E4/E5.plist`): 0 keys changed. The driver's mode line "mode: targeted". About 2 minutes with the exports; asking 5. No other suite is touched by a changed file: `KeptDefaults.swift`'s change is comments only, and the scripts run on no host.

### AFTER THE LIFT (MEASURED, 2026-12-14 06:08–06:12, the tree `0a27152ca`; the flag read absent before each run)

- **The headless pins and mutants, all five, against the predictions in RUNS OWED — every one as predicted:** "hosted-run pins: 0 failing of 38" (27 s) · "hosted-run mutants: 21 of 21 went red" (87 s; the four new ones: "MUTANT gate-gets-option — RED: targeted-gate failed", "MUTANT gate-with-whole — RED: gate-whole failed", "MUTANT gate-carries-option — RED: gate-diag-never failed", "MUTANT gate-unsaid — RED: targeted-gate failed") · "comment-only pins: 0 failing of 23" · "comment-only mutants: 15 of 15 went red" · "press-exit-two: 0 failing of 9". The tree clean afterwards; no `__pycache__` left.
- **The build:** incremental into the kept `DerivedData/vx1324-green` (log `DerivedData/vx1324-green-build2.log`), started 06:10:31, **"** TEST BUILD SUCCEEDED **"**, the log last written 06:11:19 (about 48 s); 0 errors; the three changed Swift files compiled (`KeptDefaults.swift`, `KeptDefaultsTests.swift`, `KeptIdleSweepMarksTests.swift` among its compile lines) and no warning on any of them. **Nothing changed to compile.**
- **The tests this branch adds to a whole Mac run: +14** (MEASURED by reading: `probes/u9-count-all.py.txt` counts every `@Test` in the Mac test target with comments and strings blanked by `u9-count-tests.py.txt`'s own reader, the scratchpad skipped — 7,026 on `origin/main`'s target (from `git archive`) against 7,040 here; none removed; no XCTest `func test…` on either side). Where: `KeptDefaultsTests` +6 (a new suite), `KeptIdleSweepMarksTests` +5 (a new suite), `LeftWindowsCoverageTests` 7 → 10 (+3, the three shapes). The `@Test` count is Swift Testing's "N tests" (a parameterized test counts once).

### THE SHORT LEG, AS IT STANDS (for the GO; not timed; asking 5 minutes)

From `App/Variorum`, the products `DerivedData/vx1324-green` (now at the tree `0a27152ca`'s code; `git diff --stat 0a27152ca HEAD -- App Tools .claude` empty at the GO): E4 `defaults export io.lduarte.Variorum.debug ~/.variorum/vx1324-u9-E4.plist` and the reminder suite's count; then `../../Tools/hosted-run --targeted --expect-at-least 11 --evidence DerivedData/vx1324-green-window/G --note "unit 9: the two guard pins (0a27152ca)" -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${only[@]}"` with `types=(KeptDefaultsTests KeptIdleSweepMarksTests)` (2); then E5. **Predicted:** "━ Test run with 11 tests in 2 suites passed after … seconds with 2 known issues." — executed 11 (6 + 5), skipped 0, 2 named / 2 started; the two known issues exactly the two new pins' (each at its guard's `Issue.record`, matched on its words); each guard's sentence once in the console log; "mode: targeted" in the meta; no restart, no crash report; **E4 → E5: 0 keys changed**, the reminder suite's count unchanged. Zero instances at both ends; `Tools/stage release --who vx-1324` after E5.

### THE SHORT LEG, READ (claim `vx-1324` 06:40 → released 06:41:47 on 2026-12-14, the stage coordinator's GO relayed by the orchestrator; normal host, not timed; products `DerivedData/vx1324-green` at the tree `0a27152ca`'s code)

**The claim:** the orchestrator's exact line — "STAGE RELEASED (was 'coord-for-vx-1324')", "STAGE CLAIMED by 'vx-1324' for 5 min". **At the start (06:41:32):** no QUIET flag; zero Variorum instances by both strict forms; no Problem Reporter; load 4.58; the tree clean, its code equal to the built one; a crash marker touched. **E4:** 1,395 keys; the reminder suite 10,612.

**G (2 types: `KeptDefaultsTests KeptIdleSweepMarksTests`), 06:41:32 → 06:41:47: "━ Test run with 11 tests in 2 suites passed after 0.273 seconds with 2 known issues."** — executed 11 of 11 expected (passed 9, failed 0, expected failures 2), skipped 0; suites named 2, Swift Testing suite starts 2; the command's exit 0 by itself; VERDICT GREEN; "mode: targeted" in the meta and the result; restarts 0; new crash reports 0 (by time, `Retired/` included); Problem Reporter none; instances none at both ends. **The two known issues, exactly as predicted:** `KeptDefaultsTests.theGuardRecordsAnIssueOutsideTheTrait()` ("recorded a known issue at KeptDefaultsTests.swift:116:36", its `expectKept` call) and `KeptIdleSweepMarksTests.theGuardRecordsAnIssueOutsideTheTrait()` ("… at KeptIdleSweepMarksTests.swift:106:42"), each "passed … with 1 known issue". **Each guard's sentence in the console log once:** "outside `.keptDefaults(suite:)` for it" 1, "outside `.keptIdleSweepMarks`" 1 — the two known issues' own. **E4 → E5: keys 1,395 → 1,395, added 0, removed 0, changed 0**; the reminder suite 10,612 at both. Released at once after E5: "STAGE RELEASED (was 'vx-1324')" 06:41:47.

### THE RECONCILIATION — 7,026 counted against the 7,029 the tag fold's gate printed (MEASURED)

- **The trees agree:** the fold's gate ran on `db8556238`, and `git diff --stat db8556238 3fa5cc415 -- App/Variorum/VariorumTests` is empty; since the fold's merge (`3fa5cc415`) main's first-parent commits are notes only; the scheme tests one bundle (`VariorumTests`), and the gate's log has no XCTest test ("Executed 0 tests"). So the 7,029 and main's target are the same tests.
- **The three are tests my counter's reader hid, not tests it cannot see in principle:** the `@Test` attributes at the start of a line, counted on the RAW text, are **7,029 on main** (exactly the gate's number) and **7,043 here**, against 7,026 and 7,040 through the reader. The whole difference is one file, `MCPSetupTabKeyTests.swift` (main's, untouched by this branch): its three tests (`eachTabsCopyCarriesItsClientsName`, the parameterized `aClientsOwnSetupRerunMovesItsApprovedNameWithZeroClicks(…)`, `anAnyClientCopyUnderAnApprovedNameWaitsForHerOK`) sit after an extended regex literal holding a quote (line 66, `` #/VARIORUM_MCP_KEY(?:=|": ")"?…/# ``), which `u9-count-tests.py.txt`'s reader does not know — it opens a string at the quote and blanks the code after it. Two of the three are in the gate's log by name ("Test eachTabsCopyCarriesItsClientsName() passed", "Test anAnyClientCopyUnderAnApprovedNameWaitsForHerOK() passed"); the third is the parameterized one. (`Tools/comment-only`'s own stripper reads extended regex literals; only this throwaway counter did not.)
- **So a whole Mac run on this branch should print 7,043 tests** — main's 7,029 plus this branch's 14 (`KeptDefaultsTests` 6, `KeptIdleSweepMarksTests` 5, `LeftWindowsCoverageTests` +3); the +14 stands, since the hidden file is the same on both sides. Sure: the raw count reproduces the gate's number exactly, and the per-file difference is the one file named. The three earlier legs' counts (43, 98, 114 and 11) are untouched: no suite of theirs is in that file, and each was confirmed by its own run line.
