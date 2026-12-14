# VX-1324 UNIT 9 — the branch of what ran green: the parked units' code taken back out, the rest compiled and run again (A-1324-38)

**NOT DONE (first line, kept current):** pieces 1 (the classification) and 2 (the removal, its three checks shown) are DONE. NOT done yet: piece 3 (the Mac build — waits for the QUIET to lift and the orchestrator's word), piece 4 (the headless pins), piece 5 (the three green legs — the window plan is owed, then READY and a GO), piece 6 (the comment pass). Nothing has been built or run.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 9 BRIEF; A-1324-36 and A-1324-38 govern it; her words, the BINDING PRINCIPLES, the review foci and the ENVIRONMENT TRAPS bind, read with this worktree's path (`~/dev/variorum-vx-1324-green`, branch `vx-1324-what-ran-green`). Evidence classes on every claim: **MEASURED** (a named run or command's output) · **TRACED** (code or history read by me) · **READING** (not yet shown) · **PENDING** (a window or a build owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none (the worktree is fresh and carries none). **The real stage (`~/.variorum`):** never claimed, renewed or released by this session. **THE QUIET:** `~/dev/variorum-vx-1324/App/Variorum/DerivedData/vx1324-QUIET` existed at this session's start; no `xcodebuild`, `swift build` or `swift test` runs in this turn.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading, myself: CLAUDE.md and its canon; `notes/SessionResiliencyProtocol.md`; the plan whole; unit 3's record whole; unit 6's record whole; session 5a's record whole; session 5b's record — PIECE 1, ROW A AS BUILT, ROW B AS BUILT and what follows them; unit 4's AS BUILT, FOR THE ORCHESTRATOR and FENCE; unit 2's PIECE 3; unit 2b's PIECE 2 and 3; unit 1b's C1 and C2 | DONE |
| 1 | The classification, on paper first | DONE (this commit) — PIECE 1 below: 89 files, **61 KEEP, 28 PARK, 0 MIXED** |
| 2 | The one removal commit, and its three checks | DONE (this commit) — PIECE 2 below: 22 files back to main's text, 6 removed; the three checks shown |
| 3 | Compile: one Mac `build-for-testing` from scratch | NOT-STARTED — waits for the lift and the orchestrator's word |
| 4 | The headless pins, re-run | NOT-STARTED |
| 5 | The three green legs again (WINDOW PLAN, READY, the GO) | NOT-STARTED |
| 6 | The final comment pass | NOT-STARTED |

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
