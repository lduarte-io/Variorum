# VX-1170's eight hosted windows beside VX-1363's state switches, side by side (for vx-1324)

**What this is.** A DERIVED extract for vx-1324's VX-1363 trace (through dec11): the eight hosted stage windows of this run that dec11 named — four whose stretch held a switch of the Mac's page-keeping state (claims near 19:22, 03:24, 05:59, 09:32) and four whose stretch did not (near 01:38, 05:02, 05:20, 06:42) — each with its claim, its legs in the order run, each leg's suite types exactly as selected, its product and host, and what ran beside it; then the analysis dec11 asked for. Nothing here was measured anew: every line is read from this run's own records, and every claim carries its source in brackets (key below). Times are local, 2026-12-13 evening into 2026-12-14 morning. Written by a read-only extractor; no product, record or probe of the run was changed.

**Source key.** `U4-…` = `unit-4-pane-guard.md` (`-P` THE PREVIEW, READ · `-V2` THE V2 REBUILDS, DONE · `-D` THE DECIDING PART, READ · `-W` THE WIDER PART, READ · `-T1` WINDOW 1, READ · `-TV` THE VERIFICATION WINDOW, READ). `U5-…` = `unit-5-takes-return.md` (`-WP` WINDOW PLAN · `-WR` WINDOW RESULTS · `-REV2` REV2 BUILT · `-DX` DX1 RUN). `U6-…` = `unit-6-move-take.md` (`-LS4` LIVE STATUS row 4 · `-WP` WINDOW PLAN · `-WR` WINDOW RESULT). `U7-…` = `unit-7-small-finds.md` (`-LS` LIVE STATUS rows 6–7 · `-A` WINDOW SLOT A, READ · `-B` WINDOW SLOT B, READ). `LR1-…` = `ladder-r1-fixes.md` (`-B` LIVE STATUS row B · `-WP` THE WINDOW PLAN · `-W` THE WINDOW, READ). `AW-…` = `acceptance-walk.md` (`-LS` LIVE STATUS · `-P` PRODUCTS · `-N` THE NAT x5, READ · `-A` PART A · `-B` PART B — READ). `FW3-…` = `fw3-fix.md` (`-5` §5 · `-6` §6 · `-7` §7 · `-8` §8 · `-9` §9). `PLAN-…` = `notes/plans/vx-1170-takes-compare-follow-ups.md` (F-1170-12, F-1170-17, the VX-1363 notes). `P:<file>` = the driver as run, under `probes/`. `AH` = `Tools/active-host`'s header. **`EV`** = NOT a record section: the host-start stamp ("Test Suite 'Selected tests' started at …") or copy time of a leg's log in the main checkout's ignored `App/Variorum/DerivedData/vx1170-evidence/` (kept only for red and probe legs); used where a record gives no per-leg time, and marked. **`WNAT`** = the NAT ×5 driver's own `PROGRESS` file in this worktree's ignored `DerivedData/vx1170-walk-nat/`. **`X1324`** = vx-1324's own record `notes/plans/vx-1324/unit-10-the-switch.md` (FOR WHOEVER TAKES THIS UP §1, and question (e)) on its branch — external to this run, used only for the state's dated readings.

## Named type lists (the arrays exactly as the drivers held them)

- **S35** — unit 1's 35 Takes types [P:u5-window, P:u7-window-a/b, P:lr1-window-slice; identical in each]: `TakeCardDoorTests TakeChoiceBadgeTests TakeDoorFlushFirstTests TakeLabelLineTests TakePaneDurabilityTests TakePaneMeasureTests TakeToBlockDoorTests CopyAllTakesDoorTests TakesArticleRenderTests TakesArticleScrollTests TakesArticleWatchTests TakesBarTakeCountTests TakesPanelBlockLabelTests TakeMovedReceiptWordingTests TakesProseFaceTests TakesBoardSoakTests TakesBoardTests QuitFinalizeSurfacesTests TakesBufferConvergenceTests TakesPresentationTests LensesReorderTests TakesCalloutOneLawTests TakesCardHeightTests TakesChooseRingTests TakesDivideTests TakesEmptyBlockFaceTests TakesEmptyStateTests TakesEntryBandTests TakesExpansionMemoryTests TakesExpansionRemountTests TakesSeededEntryLandingTests TakesLateRemeasureReaimTests TakesSlotSplitExpandAllTests TakesExpansionCostTests TakesFindBoardTests`
- **C8** — Compare's eight [P:u7-window-b, P:lr1-window-slice]: `CompareAnchorWholeTests CompareCompositionTests CompareLensesAlignmentTests CompareOnePlacementTests CompareOutlineMintColumnTests CompareToggleIdentityTests CompareVersionsTests CompareViewModelTests`. **The 43** = S35 + C8, in that order.
- **EX14** — unit 5's added fourteen [P:u5-window `EXTRA`]: `ArticleLandingProjectionArmTests LandingAimTests ComfortBandAndFlashTests TakesLandingTests TakesPreProjectionFaceTests TakesScrollBloomCollapseTests TakesStalePagesRuleTests TakesPagerAfterCloseTests TakesCollapsedFanRoadsTests TakesOpenFanRuleTests TakesCollapsedFanWashTests TakesCommentFeedLivenessTests TakesRailGlideFirstShowingTests TakesRailGlideTests`. **The 49** = S35 + EX14 (no overlap).
- **H1-22** — unit 6's H1 [U6-WP]: `MoveTakeUndoCountTests WriteWordCountFlipTests TakesBarTakeCountTests TakesPanelBlockLabelTests TakeMovedReceiptWordingTests TakesProseFaceTests TakeToBlockDoorTests CopyAllTakesDoorTests WriteTakesPanelRoutedCommandTests MCPWireRefusalSweepTests MCPEditFacesTests TutorialMCPChapterTests IAAndTrashShapeTests LifecycleFacesTests TrashBookNotesTests TrashEmptyBlockSweepTests TrashMultiSelectTests RecoveryDoorsTests TrashFirstPaintTests TrashListingRestartTests TrashMessageBandTests SnippetGroupTrashTests`
- **H** — the F-W-3 pair [P:fw3-window]: `TakesFindKeyHoldTests TakesFindBoardTests`. **LAND9** [P:fw3-window]: `TakesArticleScrollTests TakesLateRemeasureReaimTests TakesExpansionMemoryTests TakesExpansionRemountTests TakesSeededEntryLandingTests TakesSlotSplitExpandAllTests TakesExpansionCostTests TakesEntryBandTests TakesFindReplaceTests`.
- **The active host's two** — every `Tools/active-host` leg also runs `ActiveHostHoldTests` (first) and `ActiveHostCloseTests` (last), which the script adds to an `-only-testing` selection [AH]; that is why an active leg of 2 types reads "4 suites".
- A **test-level** selection (`-only-testing:VariorumTests/<Type>/<test>()`) is written `Type/test()`; it runs one test of the type, a different launch shape from the type whole.

## The eight at a glance

| # | Claim (start → release) | Stretch held a switch? | Legs (host launches) | Products | Host | Types selected | Machine during the legs |
|---|---|---|---|---|---|---|---|
| W1 | 19:22:18 → 19:30:08 (12-13) | YES | 15 (15) | 3 (PRE · FIX · FIXC, unit 4) | normal | 3 | gate cleared 19:25:06, no compiler; load 7.30 → 3.16 |
| W2 | 01:38:32 → 01:51:55 | no | 1 (1) | 1 (REV2, unit 5) | normal | 49 | gate 01:47:20, no compiler; a stalled headless core run beside |
| W3 | 03:24:30 → 03:27:21 | YES | 3 (3) | 3 (FIX · R3 · R4, unit 6) | normal | 22 | not quiet-asked; load 5 → 16 (a build starting in H3) |
| W4 | 05:02:42 → 05:04:55 | no | 7 (7) | 2 (FIX · REV, unit 7) | normal | 9 | NOT quiet: two efforts' builds; load 46 → 60 → 31 |
| W5 | 05:20:27 → 05:24:35 | no | 1 (1) | 1 (FIX, unit 7) | normal | 43 | QUIET, no compiler or test anywhere; 3.88 → 2.37 |
| W6 | 05:59:18 → 06:07:45 | YES | 16 (15; NAT2 never launched) | 2 (REV · FIX, round 1) | normal | 46 | QUIET held; 3.38 at start, 3.19–7.08 in legs |
| W7 | 06:42:37 → 06:46:44 | no | 5 (5) | 1 (round 1's FIX) | normal | 1 | NOT quiet: 13 compilers beside runs 1–3 |
| W8 | 09:32:3x → 09:40:54 | YES | 7 (7) | 2 (FIX · REV, F-W-3) | **active ×4**, normal ×3 | 13 (incl. the active host's two) | QUIET throughout; 2.21–3.83 |

Sources: each window's section below.

---

## W1 — near 19:22 (SWITCH): unit 4's DECIDING PART

- **Claim:** `vx-1170` 19:22:18 → released 19:30:08 on 2026-12-13, the coordinator's GO at 19:21; the gate (no `swift-frontend`, 1-minute load 7.94) cleared 19:25:06, legs 19:25:11 → 19:29:58; driver `u4-window.zsh` mode `decide` [U4-D; P:u4-window]. This is the window the brief named (F-1170-11's S7 runs, 19:25–19:30); unit 4's other windows are in footnote A.
- **Products** (all normal host, inactive app) [U4-D; U4-V2; U4 WINDOW PLAN]: **PRE** `vx1170-u4-pre` = app code `f9bb1b04b` (pins, DEBUG seam, commit trace; NO guard) + the natural-cycle probe v2 · **FIX** `vx1170-u4-fix` = `5af9b1af3` (the guard as first built) + probe v2 · **FIXC** `vx1170-u4-fixclean` = `5af9b1af3`, no probe.
- **Beside it:** the two v2 rebuilds just before — FIX 19:06:31 → 19:07:50, PRE 19:08:01 → 19:11:19 with "another effort's `build-for-testing` beside it, load 11 → 35" [U4-V2]; what held the gate from 19:22:18 to 19:25:06 is not recorded [U4-D]. No walk of this run.

| Leg | Start → end [U4-D] (host start [EV]) | Product · host | Selection · knob |
|---|---|---|---|
| R0 | 19:25:11 → 19:25:56 | PRE · normal | `(TakesFindBoardTests)` · `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=5` — green (1 known) |
| S7P1–5 | 19:25:56 → 19:27:09 (hosts 19:25:58 · 19:26:12 · 19:26:27 · 19:26:42 · 19:26:57) | PRE · normal | `ZZVX788NaturalProbe/s7MarginGridLandingShape()` (test-level) · `TEST_RUNNER_VX788N_PROBE=1` — green ×5 |
| S7F1–5 | 19:27:09 → 19:27:57 (hosts 19:27:14 · :23 · :32 · :41 · :49) | FIX · normal | the same — green ×5 |
| N1 | 19:27:57 → 19:28:46 (host 19:27:59) | PRE · normal | `(ZZVX788NaturalProbe)` · probe knob — green |
| N2 | 19:28:46 → 19:29:30 (host 19:28:48) | FIX · normal | the same — green |
| SRED | 19:29:30 → 19:29:42 (host 19:29:32) | PRE · normal | `(PaneFirstWidthTests)` — red, as predicted |
| SGREEN | 19:29:42 → 19:29:58 | FIXC · normal | `(PaneFirstWidthTests)` — green |

**Types:** `TakesFindBoardTests`, `ZZVX788NaturalProbe`, `PaneFirstWidthTests` (3). **SRED, 19:29:32, is the first hosted run of `PaneFirstWidthTests` anywhere in this run's records** (the type was written in unit 4's piece 1a, `23ec3fd0f`; the preview at 17:52 ran only the natural probe) [U4 LIVE STATUS; U4-P].

## W2 — near 01:38 (no switch): unit 5's DX1

- **Claim:** 01:38:32 by the coordinator's exact line (20 min); the gate (1-minute load 7.57, `swift-frontend` empty) met 01:47:20; the one leg 01:47:24 → 01:51:50; released 01:51:55 [U5-DX]. The claim time matches dec11's ~01:38.
- **Product:** **REV2** `vx1170-u5-rev2` = app code `81c7c5956` with `probes/u5-revert.diff.txt` applied (VX-784's line, VX-792's three lines, VX-786's call reverted), the VX-1349 probe compiled in, inert; normal host [U5-REV2; U5-DX].
- **Beside it:** **a headless, width-capped core `swift test` (unit 6's, NO stage claim) started 01:36:57 at load 45–55 — 95 s before this claim — stalled in `VariorumMCPTests` from about 01:45 (0 % CPU, VX-1018's shape) and was stopped by its own PIDs at 01:49** [U6-LS4]; at the gate the coordinator named it still running [U5-DX]. The leg's start load was `7.04 56.91 59.16` — the 5- and 15-minute loads near 57–59 [U5-DX]. Before: REV2's build 01:11:38 → 01:18:43 with a vx-1324 build beside it [U5-REV2]. No walk of this run.

| Leg | Start → end | Product · host | Selection |
|---|---|---|---|
| DX1 | 01:47:24 → 01:51:50 (host 01:47:29 [EV]) | REV2 · normal | **the 49** (S35 + EX14) — red (4 failing, each the revert's or the stack staging premise's) [U5-DX] |

## W3 — near 03:24 (SWITCH): unit 6's H1–H3

- **Claim:** `vx-1170` 03:24:30 → 03:27:21, dec11's GO; the normal host; no knob; QUIET not asked [U6-WR; U6-WP (5)].
- **Products** [U6-LS4; U6-WP (1′)]: **FIX** `vx1170-u6` (`ffc1848ff`) · **R3** `vx1170-u6-r3` (FIX with VX-739's guard reverted: `updateCaretContext`'s `if !suppressEditProcessing,` → `if`) · **R4** `vx1170-u6-r4` (FIX with `adopt`'s receipt block removed). No probe in any.
- **Beside it:** the three products built just before, one at a time, "two other efforts' builds running beside" — FIX 02:57:30 → 03:01:43, R3 03:01:56 → 03:06:30, R4 03:06:38 → 03:14:33 (load to 63) [U6-LS4]; before those, the two headless per-product core runs 02:52:06 → 02:52:45 (MCP) and 02:52:57 → 02:56:55 (core) [U6-LS4]. Load 5.08 at 03:24:40; H3 ran while "another effort's build [was] starting" (3.96 → 16.30) [U6-WR]. At this GO (~03:25) dec11 relayed that VX-1363's fix's first form "was refuted on the stage" — another effort's stage act near this stretch, timed in dec11's records, not this run's [PLAN, the VX-1363 notes]. No walk of this run.

| Leg | Start → end [U6-WR] (host start [EV]) | Product · host | Selection |
|---|---|---|---|
| H1 | 03:24:44 → 03:25:40 | FIX · normal | **H1-22** — green, 171 tests |
| H2 | 03:25:52 → 03:26:21 (host 03:26:04) | R3 · normal | `(MoveTakeUndoCountTests WriteWordCountFlipTests)` — red by name |
| H3 | 03:26:35 → 03:27:15 (host 03:26:54) | R4 · normal | `(MoveTakeUndoCountTests)` — red by name |

**Types:** the 22 of H1-22 (H2 and H3 are subsets).

## W4 — near 05:02 (no switch): unit 7's SLOT A

- **Claim:** `vx-1170` 05:02:42 → released 05:04:55, dec11's GO; legs 05:02:46 → 05:04:46; driver `u7-window-a.zsh` [U7-A; U7-LS row 7; P:u7-window-a].
- **Products** [U7-LS row 6]: **FIX** `vx1170-u7-fix` (`df67dfe58`) · **REV** `vx1170-u7-rev` (`3c777d339` + R7: four behavioural reverts). Both carry the VX-791 probe, inert unless its knob. Normal host, inactive app.
- **Beside it:** NOT quiet — "vx-1323's and vx-1324's builds beside it, load 46 → 60 → 31" [U7-A]. Before: REV's build 04:53:58 → 05:01:05, "other efforts' runs beside it (load 5.9 → 37.1)" [U7-LS row 6]. No walk of this run.

| Leg | Start (host start [EV]) | Product · host | Selection · knob |
|---|---|---|---|
| A783F | 05:02:46 [U7-LS] | FIX · normal | `(TakesCalloutGlyphTests TakesCalloutOneLawTests)` — green |
| A783R | host 05:03:06 | REV · normal | the same — red by name |
| B789F | between 05:03:30 and 05:03:41 [EV bound] | FIX · normal | `(CompareOutlineMintColumnTests CompareOutlineMintOncePerFlightTests)` — green |
| B789R | host 05:03:41 | REV · normal | the same — red by name |
| C135F | between 05:03:59 and 05:04:09 [EV bound] | FIX · normal | `(LensesReorderDropLineTests CompareReorderDropLineTests LensesReorderTests CompareViewModelTests)` — green |
| C135R | host 05:04:09 | REV · normal | `(LensesReorderDropLineTests CompareReorderDropLineTests)` — red by name |
| D791 | host 05:04:32 → 05:04:46 | FIX · normal | `(ZZVX791ReadArmProbe)` · `TEST_RUNNER_VX791_PROBE=1` — green |

**Types (9):** `TakesCalloutGlyphTests TakesCalloutOneLawTests CompareOutlineMintColumnTests CompareOutlineMintOncePerFlightTests LensesReorderDropLineTests CompareReorderDropLineTests LensesReorderTests CompareViewModelTests ZZVX791ReadArmProbe`. Six product alternations — the most of any of the eight.

## W5 — near 05:20 (no switch): unit 7's SLOT B

- **Claim:** `vx-1170` 05:20:27 → released 05:24:35, dec11's GO; the leg 05:20:30 → 05:24:29; driver `u7-window-b.zsh` [U7-B; U7-LS row 7; P:u7-window-b].
- **Product:** FIX `vx1170-u7-fix` (`df67dfe58`'s app code; the VX-791 probe inert); normal host [U7-B].
- **Beside it:** QUIET — "dec11's machine quiet from 05:20, no compiler or test process anywhere, load 3.88 → 2.37" [U7-B]. No walk.

| Leg | Start → end | Product · host | Selection |
|---|---|---|---|
| SLICE | 05:20:30 → 05:24:29 | FIX · normal | **the 43** (S35 + C8) — green, 291 tests, 54 view-update warnings |

## W6 — near 05:59 (SWITCH): ladder round 1's fix window

- **Claim:** `vx-1170` 05:59:18 → released 06:07:45, dec11's GO; QUIET held by dec11 (no compiler or test process at the start, load 3.38); drivers `lr1-window.zsh` (13 legs) then `lr1-window-slice.zsh` (leg 14, the orchestrator's call); NAT2 and NAT3 by hand after them [LR1-W; P:lr1-window; P:lr1-window-slice].
- **Products** [LR1-WP (1); LR1-B]: **FIX** `vx1170-lr1-fix` = app and test code `5ff293240` + the natural-cycle probe v2 · **REV** `vx1170-lr1-rev` = the same with `probes/lr1-revert.diff.txt` (the height memory exactly as unit 4 built it), no probe. All normal host.
- **Beside it:** the products built just before — FIX 05:41:29 → 05:45:12, REV 05:45:33 → 05:49:14 [LR1-B]. After the release and before dec11's 06:28 reading: the walk app's headless `xcodebuild build` 06:25:45 → 06:27:22 [AW-P]. No walk inside the claim.
- **Per-leg times:** the record gives none; the host starts below are [EV], and the green legs between kept logs are bounded by the neighbouring logs' copy times [EV bound]. The order is the drivers'.

| Leg | Host start | Product · host | Selection · knob |
|---|---|---|---|
| EVR | 05:59:32 | REV · normal | `(PaneFirstWidthTests)` — red by name |
| CSR | 05:59:49 | REV · normal | `TakesArticleScrollTests/aShortRowStraddlingTheFoldComesBackAboveItAfterTypingElsewhere()` (test-level) — red by name |
| EVF1–3 · CSF1–3 · SPF | between 06:00:02 and 06:01:26 [EV bound] | FIX · normal | EVF: `(PaneFirstWidthTests)` ×3 · CSF: CSR's test-level selection ×3 · SPF: `TakesArticleScrollTests/aShortRowStraddlingTheFoldComesBackAboveIt()` (test-level) — all green |
| NAT | 06:01:26 | FIX · normal | `(ZZVX788NaturalProbe)` · `TEST_RUNNER_VX788N_PROBE=1` — green, 33 of 34 verdicts clean (one `seed=3`, F-1170-17) |
| CARD | between 06:02:07 and 06:02:25 [EV bound] | FIX · normal | `(TakesCardHeightTests)` — green |
| FIND | 06:02:25 | FIX · normal | `(TakesFindBoardTests)` (REPS 1) — green; "the first request did not misroute" |
| MINT | between 06:02:44 and 06:02:51 [EV bound] | FIX · normal | `(CompareOutlineMintColumnTests CompareOutlineMintOncePerFlightTests)` — green |
| SLICE | 06:02:51 → 06:06:44 (copy) | FIX · normal | **the 43** — green, 292 tests; its find suite "did not misroute" [EV] |
| NAT2 | — (log 06:06:49) | FIX | `(ZZVX788NaturalProbe)` — **no host launch**: a relative products path, "There are no test bundles available to test." [LR1-W] |
| NAT3 | 06:06:59 → 06:07:41 (copy) | FIX · normal | `(ZZVX788NaturalProbe)` · probe knob — green, 34 of 34 clean |

**Types (46):** the 43, plus `PaneFirstWidthTests`, `ZZVX788NaturalProbe`, `CompareOutlineMintOncePerFlightTests`.

## W7 — near 06:42 (no switch): the acceptance walk's NAT ×5

- **Claim:** `vx-1170` 06:42:37 (for 85 min) → released 06:46:44, dec11's GO for PART A; the NAT ×5 ran, read `seed>0` in NAT4, and by the rule **the walk never launched in this claim** — released at once, nothing launched, the store untouched [AW-N; AW-LS row W; PLAN F-1170-17].
- **Product:** round 1's kept FIX `vx1170-lr1-fix` — the same product as W6's FIX (app code byte-identical to the tip's then) [AW-P]. Normal host.
- **Beside it:** NOT quiet — load 11.69 with 13 compiler processes (other efforts) at the GO; compilers beside each run 13 · 13 · 13 · 1 · 0 [AW-N]. dec11's reading of the state at the GO: ON, read at 06:36 [AW-N]. Before: the walk app's headless build 06:25:45 → 06:27:22 [AW-P]. After: PART A, the walk itself, under a NEW claim 06:52:10 → 07:44:25 (the walk app launched 06:52) [AW-A; AW-LS].

| Leg | Start → end [AW-N; WNAT] | Product · host | Selection · knob |
|---|---|---|---|
| NAT1 | 06:42:46 → 06:43:31 | lr1 FIX · normal | `(ZZVX788NaturalProbe)` · `TEST_RUNNER_VX788N_PROBE=1` — 34 · 34 clean |
| NAT2 | 06:43:31 → 06:44:17 | the same | the same — 34 · 34 |
| NAT3 | 06:44:17 → 06:45:02 | the same | the same — 34 · 34 |
| NAT4 | 06:45:02/03 → 06:45:47 | the same | the same — 34 · 32 (seed 7) |
| NAT5 | 06:45:47 → 06:46:31 | the same | the same — 34 · 34 |

**Types:** `ZZVX788NaturalProbe` (1), five launches.

## W8 — near 09:32 (SWITCH): the F-W-3 fix window

- **Claim:** `vx-1170` 09:32:3x → released 09:40:54, dec11's GO; QUIET throughout — no compiler or test process elsewhere; tree `25a8dae31`; driver `fw3-window.zsh` [FW3-7; P:fw3-window].
- **Products** [FW3-6]: **FIX** `vx1170-fw3-fix` (`55ff69113`: the pins + the fix + the ⌘V fix) · **REV** `vx1170-fw3-rev` (the fix out of its four product files). No probe.
- **Host:** F1, R1, F2, F3 under **`Tools/active-host`** — the test app brought forward, the screen and keyboard taken; N1, R2, W1 normal [FW3-5; FW3-7]. The ⌘V board pin (in every H leg) writes the GENERAL pasteboard ("meadow") for a second or two and restores it [FW3-6].
- **Beside it:** before, FIX fresh at 09:17 plus an incremental build and REV 09:24:39 → 09:28:21 [FW3-6]. After the release and before the next window (10:00:0x): three fresh builds of this run — FIX at 09:44 (+ incremental), REV 09:50:18 → 09:54:11, OLD 09:54:33 → 09:58:28 [FW3-8]. No walk of this run.

| Leg | Start → end [FW3-7] (host start [EV]) | Product · host | Selection |
|---|---|---|---|
| F1 | 09:32:52 → 09:33:40 (09:32:57) | FIX · **active** | **H** + the active host's two — red (8: findings A and B); misrouted |
| R1 | 09:33:40 → 09:34:59 (09:33:44) | REV · **active** | the same — red by the 18 predicted names; misrouted |
| F2 | 09:34:59 → 09:35:43 (09:35:02) | FIX · **active** | the same — as F1; misrouted |
| F3 | 09:35:43 → 09:36:23 (09:35:45) | FIX · **active** | the same — as F1; misrouted |
| N1 | 09:36:23 → 09:37:12 (09:36:25) | FIX · normal | **H** — red (finding B only); misrouted |
| R2 | 09:37:12 → 09:38:21 (09:37:14) | REV · normal | **H** — red, the same 18; misrouted |
| W1 | 09:38:21 → 09:40:42 | FIX · normal (QUIET) | **LAND9** — green, 77 tests |

**Types (13):** `TakesFindKeyHoldTests`, `TakesFindBoardTests`, `ActiveHostHoldTests`, `ActiveHostCloseTests`, and LAND9. ("Misrouted" = the leg's own `VX1293-FORCED … misrouted` line [FW3-7; EV] — see the analysis's §5.)

---

## Footnotes — the run's other hosted windows near the switches

**A. Unit 4's other windows** (dec11's switch list may align to any; each from its own section):
- **The PREVIEW** — 17:52:00 → 17:53:59 [U4-P]: N1 17:52:05 PRE `(ZZVX788NaturalProbe)` + knob; N2 17:53:10 FIX, the same. Normal host.
- **The WIDER PART** — 21:03:50 → 21:17:10, QUIET, driver modes `wider` then `disc` [U4-W; P:u4-window]: CARDPRE (PRE) and CARDFIX (FIXC) `(TakesCardHeightTests)`; LAND1–3 (FIXC) `(TakesSeededEntryLandingTests)`; FINDN (FIXC) `(TakesFindBoardTests)` REPS=5; PANE (FIXC) `(PaneSurfaceTests PanePublishDoorTests PaneUndoLifecycleTests PaneRebindTests CanvasSwitcherRebindTests PaneGoLiveAdoptionTests TakePaneMeasureTests PaneRenderRestoreClipTests PaneFindFaceTests)`; BOARD (FIXC) the 43; AHOST1–3 (FIXC, **active**) `(TakesFindBoardTests)` REPS=5; then ASCF1 (host 21:14:01 [EV]) and ASCF2 (21:15:01) FIXC and ASCP1 PRE `(TakesArticleScrollTests)`. Per-leg times otherwise not recorded (a driver slip at 21:13:35 overwrote two legs' logs) [U4-W].
- **WINDOW 1 (third session)** — 21:54:48 → 21:56:30, QUIET [U4-T1]: SP1 (21:55:00 [EV]) PRE, SF1 (21:55:16) FIX, SP2 (21:55:25) PRE, SF2 (21:55:40) FIX — `(ZZVX1170StraddleProbe)` + `TEST_RUNNER_VX1170S_PROBE=1`; PINP PRE and PINF (21:56:02) FIX — `TakesArticleScrollTests/aShortRowStraddlingTheFoldComesBackAboveIt()` (test-level).
- **THE VERIFICATION WINDOW** — 22:36:32 → 22:48:17, legs 22:40:18 → 22:48:08, QUIET [U4-TV]: VSPN1–3 NEW, VSPG GUARD1 (22:40:49 [EV]), VSPP PRE — the straddle test-level selection; VSEAMN NEW, VSEAMG GUARD1 (22:41:46), VSEAMP PRE (22:42:08) — `(PaneFirstWidthTests)`; VNNEW NEW (22:42:27), VNPRE PRE (22:43:11) — `(ZZVX788NaturalProbe)` + knob; VCARD NEW `(TakesCardHeightTests)`; VBOARD NEW the 43.

**B. Unit 5's main window** — 23:57:24 → 00:11:48, legs 00:01:36 → 00:11:25 (QUIET from leg 5) [U5-WR]: A792F (FIX) and A792R (REV) `(TakesPreProjectionFaceTests TakesEmptyStateTests)`; B786F (FIX) and B786R (REV) `(TakesScrollBloomCollapseTests TakesStalePagesRuleTests TakesPagerAfterCloseTests TakesCollapsedFanRoadsTests TakesOpenFanRuleTests)`; C784F1–3 (FIX) and C784R (REV) `(TakesSeededEntryLandingTests)`; D1349 (FIX) `(ZZVX1170U5S7Probe)` + `TEST_RUNNER_VX1170U5_PROBE=1`; SLICE (FIX) the 49. Normal host throughout.

**C. The F-W-3 SHORT window** — 10:00:0x → 10:03:17 [FW3-9]: S1 10:00:06 FIX **active** and S3 10:00:42 REV **active** — H + the active host's two; S2 10:02:09 FIX normal — H; S4 10:02:50 OLD normal `(TakesFindKeyHoldTests)`. Every leg "did NOT misroute".

**The fifth switch.** dec11's timeline as recorded in this run: the state "OFF at 20:57, ON by 00:14, OFF by 03:29, ON again between 05:56 and 06:28", ON at 06:36 [AW-N; PLAN F-1170-17]; vx-1324's dated reads: "kept 02:51–03:19, freed 03:29–05:56, kept 06:28–07:45, freed from about 10:01" [X1324]. ON = kept and OFF = freed (the two records' words for one reading — they agree at 03:29, 05:56, 06:28 and 07:45). The switch between 20:57 and 00:14 is not one of the eight; its stretch holds FOUR of this run's windows — the wider part's tail (to 21:17:10), window 1, the verification window, and unit 5's main window (footnotes A, B).

---

## THE ANALYSIS

### 1. The strict intersection — EMPTY

**No suite type is present in all four switching windows, so none is present in all four and absent from the four non-switching ones.** It fails at the first pair: W1 (3 types) and W3 (22 types) share NO type at all, and neither do W3 and W8. Pairwise: W1 ∩ W6 = `PaneFirstWidthTests TakesFindBoardTests ZZVX788NaturalProbe`; W1 ∩ W8 = `TakesFindBoardTests`; W3 ∩ W6 = six Takes types from S35 (`CopyAllTakesDoorTests TakeMovedReceiptWordingTests TakeToBlockDoorTests TakesBarTakeCountTests TakesPanelBlockLabelTests TakesProseFaceTests`); W6 ∩ W8 = `TakesFindBoardTests` and eight of LAND9 (all but `TakesFindReplaceTests`). (Computed from the type lists above.)

### 2. The near-misses

- **In all four switching windows but also in a non-switching one:** none (follows from §1).
- **In three of four switching windows and in no non-switching one:** none. The one type in three switching windows, `TakesFindBoardTests` (W1, W6, W8 — not W3), also ran in W2 (the 49) and W5 (the 43).
- **Further out — in two switching windows and no non-switching one: `PaneFirstWidthTests` (W1, W6) — the nearest thing to a suspect the suite level offers.** Across the whole run it ran in exactly THREE windows, and each lies in a switching stretch: W1 (SRED, SGREEN at 19:29:32–19:29:58 — its first hosted run in this run), the verification window (VSEAMN/G/P, 22:41–22:42, inside the fifth switch's 20:57 → 00:14 stretch) and W6 (EVR, EVF1–3, 05:59:32–~06:00:40) [U4-D; U4-TV; LR1-W; EV]. It exists only on this branch, so no other effort's run includes it (a READING from the branch history). **Against it:** it cannot explain W3 or W8 (neither ran it); W1 and W6 switched in OPPOSITE directions (§3); and if §5's reading holds, W6's switch came AFTER its `PaneFirstWidthTests` legs.
- **`ZZVX788NaturalProbe`** — in W1 and W6 (and the verification window), but also W7: five whole-type launches in a row under ON with no switch.
- **Switching-only types (21, each in ONE switching window only):** 16 of W3's (`MoveTakeUndoCountTests WriteWordCountFlipTests WriteTakesPanelRoutedCommandTests MCPWireRefusalSweepTests MCPEditFacesTests TutorialMCPChapterTests IAAndTrashShapeTests LifecycleFacesTests TrashBookNotesTests TrashEmptyBlockSweepTests TrashMultiSelectTests RecoveryDoorsTests TrashFirstPaintTests TrashListingRestartTests TrashMessageBandTests SnippetGroupTrashTests` — Write, MCP-face, Trash and tutorial suites no other window of the eight ran); W8's four (`TakesFindKeyHoldTests TakesFindReplaceTests ActiveHostHoldTests ActiveHostCloseTests`); and `PaneFirstWidthTests` (two windows).
- **Two windows of slice alone never switched:** W2 ran the 49 in one launch (under ON/kept) and W5 the 43 in one launch (under OFF/freed, on the quietest machine of the eight). Every S35, C8 and EX14 type, run that way, moved nothing in either direction.

### 3. With the switch's direction (READING — it leans on dec11's and vx-1324's dated state readings, which are theirs, not this run's)

From the timelines above (and F-1170-12: the forced misroute "still red at Wings' gate at ~18:20", gone by ~20:51 [PLAN]), the windows sat in these states: **W1 kept → freed** (18:20–20:57; "kept" before W1 rests only on the misroute at ~18:20, i.e. on §5's link) · W2 under kept (ON by 00:14, kept at 02:51) · **W3 kept → freed** (03:19–03:29; W3's legs 03:24:44–03:27:15 fill most of that ten minutes) · W4 and W5 under freed (03:29–05:56) · **W6 freed → kept** (05:56–06:28) · W7 under kept (ON at 06:36) · **W8 kept → freed** (07:45–10:01) · and the fifth, freed → kept (20:57–00:14).
- **The three freeing switches (W1, W3, W8) share no type at all**, before any exclusion. A single freeing suite is ruled out at this level.
- **The keeping switches (W6, the fifth):** W6's types minus every type run in the two freed-state non-switching windows (W4, W5) leave exactly **`PaneFirstWidthTests` and `ZZVX788NaturalProbe`** — and BOTH also ran in the verification window inside the fifth switch's stretch (and in no other window there). But W1 ran both as well and its state went the other way; and under kept (W7) a keeping trigger would show nothing, so W7 does not test it. One observation per window; a type's effect may depend on what ran before it in the same window.

### 4. What else distinguishes the groups (nothing separates cleanly)

| | W1 | W3 | W6 | W8 ‖ | W2 | W4 | W5 | W7 |
|---|---|---|---|---|---|---|---|---|
| Host launches | 15 | 3 | 15 | 7 ‖ | 1 | 7 | 1 | 5 |
| Products · alternations | 3 · 5 | 3 · 2 | 2 · 1 | 2 · 4 ‖ | 1 · 0 | 2 · **6** | 1 · 0 | 1 · 0 |
| A red leg | SRED | H2 H3 | EVR CSR | six ‖ | DX1 | three | — | — |
| Test-level selections | S7 ×10 | — | 5 | — ‖ | — | — | — | — |
| Probe knob set | VX788N | — | VX788N | — ‖ | — | VX791 | — | VX788N |
| Active host | — | — | — | **×4** ‖ | — | — | — | — |
| Quiet | gate | no | yes | yes ‖ | gate | **no** | **yes** | no |
| Builds of this run just before / after | v2 rebuilds 19:06–19:11 | three 02:57–03:14 | two 05:41–05:49 · walk app 06:25 | two before · three 09:44–09:58 ‖ | REV2 01:11–01:18 | REV 04:53–05:01 | — | walk app 06:25 |
| Headless run adjacent | — | core runs 02:52–02:56 | — | — ‖ | **stalled core `swift test` 01:36:57–01:49** | — | — | — |
| A walk of this run | — | — | — | — ‖ | — | — | — | PART A after, new claim 06:52 |

(Sources: each window's section. "Alternations" = product changes between consecutive legs; "gate" = the legs waited for no compiler and a load gate.)

- **Size is the nearest group feature:** every switching window made at least 3 host launches on at least 2 products — but W4 (7 launches, 2 products, the MOST alternations of all eight, revert reds by name) did not switch.
- **Test-level selections** appear only in switching windows (W1, W6) — the same 2-of-4 pattern as `PaneFirstWidthTests`, and in the same two windows.
- **Load and quiet do not separate:** W3 switched while loaded and W5 did not switch on the quietest machine; W4 and W7 ran beside many compilers and did not switch.
- **The active host and the pasteboard write** are W8's alone.
- **Headless runs:** the only one adjacent to any of the eight is the stalled core run beside W2 — in the NON-switching group.
- **This run's own walks:** PART A (06:52–07:44) and PART B (08:06–08:56, two claims [AW-LS]) both ran under kept and are followed by kept readings (dec11's "KEPT (read 07:45)" at PART B's start [AW-B]; the 09:32 window's misroute through 09:37 under §5's reading) — no net switch around either.

### 5. A neighbouring signal: the forced find-bar misroute (READING that it tracks the same state)

F-1170-12's machine state — whether `TakesFindBoardTests`' forced test "misroutes" — is read by vx-1324 as moving with the page-keeping state ("the find bar's focus flipping with the same state" [X1324]); this run's records never establish that link. The run's own readings fit it where both are dated: misrouting at ~18:20 and gone by ~20:51 against OFF at 20:57 [PLAN F-1170-12]; misrouting in every W8 leg (09:32:57 → 09:37:14 host starts) and in none of the short window's (10:00:06 on) against kept at 07:45 and freed from about 10:01 [FW3-7; FW3-9; X1324]. **If the link holds, it places two of the switches INSIDE or just AFTER their windows' late legs, not at the windows' starts:**
- **W6:** FIND (06:02:25) and the SLICE's find suite (06:02:51 → 06:06:44) read "did not misroute" (still freed) [LR1-W; EV], so W6's freed → kept switch came after them — during NAT3 (06:06:59, `ZZVX788NaturalProbe`) or after the release (06:07:45) and before 06:28, a stretch holding the walk app's headless build (06:25:45–06:27:22) and other efforts' acts. W6's `PaneFirstWidthTests` legs (05:59:32 → ~06:00:40) were then already over — evidence against it as W6's trigger.
- **W8:** R2's forced test (host 09:37:14) still misrouted (kept), so W8's kept → freed switch came after it — during W1's LAND9 leg (09:38:21 → 09:40:42) or after the release (09:40:54) and before 10:00:06, a stretch holding three fresh builds of this run (09:44 → 09:58:28).
- W1 and W3 cannot be localized this way (W1's only find leg ran unit 2's fixed code, which prints nothing; W3 ran no find suite).

### 6. Caveats, said plainly

- **The eight are dec11's list.** The fifth switch (freed → kept, between 20:57 and 00:14) is attributed to none of them; its stretch holds four other windows of this run (footnotes A, B), two of which ran `PaneFirstWidthTests` and/or `ZZVX788NaturalProbe` (the verification window ran both).
- **A switch's time is a stretch, not an instant** — between two readings by others. "Coincides with a window" means the window lies inside the stretch; W3's stretch is the tightest (03:19–03:29); W8's is the widest (07:45–10:01, narrowed only under §5's reading).
- **Every analysis here is at suite-TYPE level, by the selections as run.** A test-level selection is a different launch shape from its type; whole-type and slice launches of the same type are counted as the same type. Whatever a type writes that outlives its process (defaults, saved state, the pasteboard, agents) is not in these records.
- **The non-switching exclusions assume a trigger acts whatever the state** (a toggle) or acts in the direction the non-switching window's state allowed (§3). A set-only or reset-only trigger run in the state it sets shows nothing.
- **Per-leg start times:** recorded for W1, W2, W3, W5, W7, W8; for W4 and W6 most green legs' times are bounds from neighbouring logs' copy times [EV], since only red and probe logs were kept.
- **What ran beside the windows** is what this run's records say; other efforts' builds, walks and stage acts in the same stretches are in dec11's records, not here.
