# VX-1260 UNIT 1 — the Esc pin tells the truth (VX-701)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** piece 1 built and its red-first window RUN (15 of 15 reps misrouted, every premise holding); pieces 2 and 3 not started; no hosted run of any kind (every window waits for the orchestrator's GO); no product file, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 1 BRIEF. Test code only (A-1260-5). Evidence classes on every claim: **TRACED** (code, hop by hop) · **MEASURED** (a named run) · **READING** (not yet proven) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `inv-vx-701.md` §9, §4, §6; the sitting record's THE WINDOW and INV-701-READ's return; TEXTKIT2 §0, §3's 27.0 findings, §4; the vx-984 record's UNIT 4 focus road, C1–C5, A-984-18, A-984-20; QUESTIONS #157 (7); the VX-1233 probe source; `TakesFindBoardTests.swift` whole; `TakesFindController`, `TakesFindBar`, `TakesArticleScroll`'s landing, `LandingAuthority`'s watch, `PaneSurface`'s keyboard claims, read only; `Tools/assert-tests-ran --help`; the architect skill's P-1…P-9) | DONE |
| 2 | Piece 1 — the forced pin, written and built headless | DONE (`9348ee28b`) — `** TEST BUILD SUCCEEDED **` 05:09, `DerivedData/vx1260-u1`, no error and no warning in the file; the pin's strings are in the built `VariorumTests` binary |
| 3 | Piece 1 — the red-first WINDOW PLAN | DONE (this commit) — below |
| 4 | Piece 1 — the red-first window (≥3 fresh launches × ≥5 reps), the orchestrator's GO | DONE (this commit) — WINDOW 1, READ below: 15 of 15 reps record the known issue, every premise holding |
| 5 | Piece 2 — the boundary pin's own waits (H-1) | NOT STARTED — unblocked by row 4 |
| 6 | Piece 3 — the boundary's oracle narrowed, the shared check helper; the two forced bad setups (probe) | NOT STARTED — unblocked by row 4 |
| 7 | The closing window (suite ×3, the bad setups, the helper's other readers) | NOT STARTED |
| 8 | The final tree: probes deleted, `git status --porcelain` empty, the last `build-for-testing` in `DerivedData/vx1260-u1`, its SHA here | NOT STARTED |

## PIECE 1 — THE FORCED PIN (`TakesFindBoardTests.commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus(_:)`)

**The construction (TRACED against the product; untested until the red-first window).**

- **Showing 1** is the Esc pin's, now a shared helper (`showTheEntryThenLeaveAtTheTop`): the entry reveals block 40 (an event wait, the one wall-clock bound, failing by name), her hand ends the landing and scrolls the clip to the top, then an event wait for the SESSION's memory to read the TOP (`rememberedArticlePlace == .top`, failing by name) — the next mount's restore premise — and the board leaves. (The Esc pin keeps its own copy until piece 2.)
- **Showing 2 is mounted BARE** (`bareMount`, the harness mount's first half, no settle). Why: the harness mount settles until a pane exists and then 8 more turns; alone that ends at 531–631 ms on the landing's clock, before HOP 2 (724–747 ms), but a whole-target run stretches turns about 1.7× (INV §9.3), which would carry the mount's own settle past HOP 2 and lose the order. The poll owns every turn from the mount on.
- **The poll for the second correction:** the probe's `hop2` turn shape — forced layout and display, a 20-ms pump, then 20 ms of one-millisecond sleeps with a check after EVERY await. Why this is the finest grain: the watch decides a correction in a main-queue `asyncAfter` block (`LandingAuthority.arm`/`look`), which runs only at this main-actor body's awaits (TEXTKIT2 §3, probe 11 — a nested pump runs no main-queue block), so a check after every await sees each correction as soon as it can exist. Exit by: `articleLandingCorrections >= 2` (reached) · `articleLanding == nil` (the landing ended first — premise red by name, with the story's tail) · the wall-clock bound.
- **The decision's moment:** a `CorrectionClock` observes `model.articleLandingCorrections`; Observation's `onChange` fires synchronously inside the watch's decision (the count's `+= 1` is the watch's `aim` closure, `TakesArticleScroll.beginWatch`), so its stamp is the decision on the wall clock the landing runs on. ⌘F's distance from it is the brief's "milliseconds from the correction to ⌘F on the landing's own clock" (the same quantity as the signpost's hand-over `ms` minus `HOP 2 at … ms`).
- **The re-estimate after it:** the story's `content=` after `HOP 2` (written by `watch.contentChanged` from `articleLandingReport` when the column's content height moved). If the await that saw the correction did not already run it, up to three SYNCHRONOUS forced passes (layout, layout, display — nothing paced by a clock or another queue can run between them), then one-millisecond awaits for the run loop's own pass, bounded at 1 s; then the premise.
- **⌘F with no await between the last check and the call.** The premises are read in that synchronous stretch and recorded after `open()`: two corrections exactly · the landing pending · the re-estimate seen after HOP 2 · block 40's pane LIVE and the window's first responder.
- **Pinned plain:** `open()` ended the landing (`articleLanding == nil` right after the call — the claim the boundary pin stops carrying at piece 2, H-4) · the bar's field attached to the window · the state is the field holding the keyboard OR the traced misroute — a READ pane holds it, the KVO trail of first responders since ⌘F holds no LIVE pane (every pane claim, C1–C3, takes the keyboard into a live pane) and never the field's editor, and `fieldHoldsKeyboard` false. Any third state fails by name.
- **The wait after ⌘F (H-1):** `settle(within: 10 s)` — the harness's turn shape (forced layout FIRST, as the pin's settle and the probe's starved cases did: the bar-inserting update is the forced layout right after `open()`), until the field is attached and either a READ pane holds the keyboard or the field's editor holds it AND the model was told. Its expiry fails by name.
- **The known issue** wraps one expectation: the field took the keyboard (`fieldHoldsKeyboard` and the first responder the field's editor). Not intermittent. The day VX-1293 lands, "Known issue was not recorded" is its red-on-old and the plain `held || misrouted` line still passes.
- **Every rep's lines carry** (the known issue's comment prints in the console, as every recorded known issue does — VX-1151's gate log shows the `↳` lines): `rep N`, the story's `HOP 2 at … ms (top was …)` line, ⌘F's ms after the decision, whether the re-estimate ran on its own or after forced passes / awaits, who holds the keyboard, the trail since ⌘F, `fieldHoldsKeyboard`, `NSApp.isActive`, the window's key state and the app's key window.
- **The repetition knob:** `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=N` in front of `xcodebuild` makes the parameterized pin run N reps in one host; unset, one rep (the committed default).

**Shared-harness changes in this file (no other suite uses them — every helper is `private` to `TakesFindBoardTests`):** the harness mount now calls `bareMount` for its window (behaviour identical); new `settle(_:_:within:until:)`, `findField(in:)`, `KeyboardHolder`/`keyboardHolder`, `ResponderTrail`, `CorrectionClock`, `reEstimatedAfterSecondCorrection`, `showTheEntryThenLeaveAtTheTop`, `eventBound`, `raceReps`.

## WINDOW PLAN 1 — the forced pin, red first (every leg RUNS prebuilt products: `test-without-building`, no build, no source or scheme edit inside the window)

1. **The products.** Tree `9348ee28b` (code; every later commit is `notes/` only — check `git diff --stat 9348ee28b HEAD -- ':!notes'`, expected empty). `App/Variorum/DerivedData/vx1260-u1`, `build-for-testing` scheme `Variorum`, `platform=macOS`, `Debug`, `** TEST BUILD SUCCEEDED **` 05:09 (load ≈ 2–3, no other build seen). Run description `DerivedData/vx1260-u1/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` (`InProcessParallelizationEnabled = false` — serial).
2. **Preconditions at the GO:** zero Variorum instances by path (`pgrep -lx Variorum`, `pgrep -lf "MacOS/Variorum$"`, the installed app's folder written bracketed); `git status --porcelain` empty; `uptime` and every other `xcodebuild`/`swift-build`/`swift-frontend` recorded; the `.ips` count in `~/Library/Logs/DiagnosticReports`; Problem Reporter not up.
3. **The command shape, each launch** (from `App/Variorum/`; `W` a fresh session-scratch folder; a fresh result bundle per launch; started in its own session — perl `POSIX::setsid` — and polled in calls well under three minutes; a run at 0 % CPU for three minutes is `sample`d into the scratchpad and only my own PID is stopped):
   `X=DerivedData/vx1260-u1/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` · `only=(-only-testing:VariorumTests/TakesFindBoardTests)` ·
   `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=5 xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' -resultBundlePath "$W/r1-L<n>.xcresult" "${only[@]}" 2>&1 | tee "$W/r1-L<n>.log"` · `print -r -- "xcodebuild exit: ${pipestatus[1]}"` · `../../Tools/assert-tests-ran "$W/r1-L<n>.xcresult" "$W/r1-L<n>.log" --expect-at-least 8`.
4. **Leg R1 — THREE fresh host launches (L1, L2, L3), back to back, five reps each.** The suite is selected by its TYPE name (the parameterized pin is not selectable apart from its suite without a function selector); the suite's seven other tests ride along unchanged.
   - **Predicted, per launch:** the run's own line "Test run with 8 tests in 1 suite passed after … with 6 known issues" (or the same count of tests read off the bundle — `assert-tests-ran` GREEN, ≥ 8 executed): the Esc boundary's one known issue (the pin is unchanged at this tree, and alone it has always recorded) and **five** of the forced pin's — one per rep, each the "the find field took the keyboard" expectation, its `↳` lines reading `rep N: HOP 2 at ~720–760 ms (top was 1.5); ⌘F N ms after it was decided; the re-estimate ran before the poll saw the correction` (or `after k forced pass(es)` in the minority the probe saw — 2 of 27), `the keyboard: block 30's READ pane` (block 30 in all 25 starved probe cases; another READ pane would still be the traced state), `its moves since ⌘F: [block 30's READ pane]`, `fieldHoldsKeyboard=false`, `NSApp.isActive=false, window key=false, the app's key window: none`. No line starting "premise:" and no "a third state", "settled nowhere" or "Known issue was not recorded" anywhere.
   - **The reading:** `grep -a -n "commandFRightAfter" "$W/r1-L<n>.log"` and the `↳` lines under each `recorded a known issue`; the run's own result line; the bundle's verdict. A per-rep table goes into this record: launch × rep — premises (all held / which failed), ms from the correction to ⌘F, how the re-estimate was reached, who held the keyboard, the trail, the known issue recorded or not.
   - **STOP-AND-RETURN (the brief's rule):** if ANY rep holds the field ("Known issue was not recorded", or a known-issue count under five for the pin), or ANY premise fails, or any rep ends in "a third state" or "settled nowhere", the window stops after that launch's read, the reps' lines go into this record, and I return to the orchestrator before building anything on the construction.
5. **Minutes, honestly:** each launch ≈ 1–1.5 min (host launch ≈ 15–30 s; the seven other tests ≈ 8 s alone — VX-1151's re-run; each forced rep ≈ 3–4 s: showing 1 ≈ 1.5 s, showing 2 to HOP 2 ≈ 0.8 s, the settle after ⌘F ≈ 0.2–0.5 s) · checks ≈ 1 min · **≈ 5–6 minutes for the leg.**
6. **QUIET:** preferred, not required — this is the first read of an untested construction, and a forced pass under heavy load lengthens ⌘F's distance from the correction toward the window's unmeasured far edge (66–118 ms, INV §9.3); without quiet the leg runs anyway and every timing carries `uptime`'s load and what else was running.
7. **At the end:** zero instances by path; `git status --porcelain` empty; the new `.ips` count; Problem Reporter not up; `Tools/stage release --who vx-1260`; the result line quoting each launch's own line.

## WINDOW 1, READ — the forced pin, red first (claim `vx-1260`, 05:11:59 → 05:14:08 on 2026-12-06; the coordinator's GO for 10 minutes, NOT quiet)

**Machine (MEASURED):** at the GO the coordinator's pre-checks (05:11) read Ambient off, zero Variorum instances, zero booted simulators, no Problem Reporter, zero Variorum `.ips`; two other sessions were doing notes-only headless work. My own pre-check at 05:12: zero instances by path, `git status --porcelain` empty, the code unchanged since the build (`git diff --stat 9348ee28b HEAD -- ':!notes'` empty), zero `.ips`, no other `xcodebuild`/`swift-build`/`swift-frontend` running, load 2.46 / 6.31 / 4.65.

| Launch | Start → end (load at each) | The run's own line | `assert-tests-ran` |
|---|---|---|---|
| L1 | 05:12:10 (2.16) → 05:12:44 (4.46) | "Test run with 8 tests in 1 suite passed after 16.933 seconds with 6 known issues." | GREEN — executed 8 (passed 6, failed 0, expected failures 2) |
| L2 | 05:12:57 (4.16) → 05:13:25 (4.01) | "Test run with 8 tests in 1 suite passed after 17.019 seconds with 6 known issues." | GREEN — executed 8 (passed 6, failed 0, expected failures 2) |
| L3 | 05:13:32 (3.77) → 05:14:00 (4.04) | "Test run with 8 tests in 1 suite passed after 17.091 seconds with 6 known issues." | GREEN — executed 8 (passed 6, failed 0, expected failures 2) |

Each launch's six known issues are the forced pin's five (one per rep) and the unchanged Esc boundary's one (`escWithNoBuiltPaneForTheRingIsANamedBoundary` passed with its boundary recorded in all three). No line in any log reads "premise:", "a third state", "settled nowhere" or "Known issue was not recorded". At the release: zero instances by path, zero new `.ips`, no Problem Reporter, `git status --porcelain` empty.

**The rep table (MEASURED, each rep's own `↳` line):** every rep's premises held (two corrections, the landing pending, the re-estimate seen after HOP 2, block 40's pane live and holding the keyboard at ⌘F); every rep reads `NSApp.isActive=false, window key=false, the app's key window: none`, `fieldHoldsKeyboard=false`, and the moves since ⌘F `[block 30's READ pane]` — one move, straight from block 40's live pane to block 30's read pane, no live pane and never the field's editor.

| Launch · rep | HOP 2 (landing clock; top was) | ⌘F after the decision | The re-estimate | The keyboard | Known issue |
|---|---|---|---|---|---|
| L1·1 | 688 ms (1.5) | 55 ms | ran before the poll saw the correction | block 30's READ pane | recorded |
| L1·2 | 694 ms (1.5) | 42 ms | before the poll | block 30's READ pane | recorded |
| L1·3 | 704 ms (1.5) | 47 ms | before the poll | block 30's READ pane | recorded |
| L1·4 | 700 ms (1.5) | 23 ms | before the poll | block 30's READ pane | recorded |
| L1·5 | 711 ms (1.5) | 38 ms | before the poll | block 30's READ pane | recorded |
| L2·1 | 703 ms (1.5) | 59 ms | before the poll | block 30's READ pane | recorded |
| L2·2 | 702 ms (1.5) | 34 ms | before the poll | block 30's READ pane | recorded |
| L2·3 | 701 ms (1.5) | 34 ms | before the poll | block 30's READ pane | recorded |
| L2·4 | 703 ms (1.5) | 44 ms | before the poll | block 30's READ pane | recorded |
| L2·5 | 698 ms (1.5) | 36 ms | before the poll | block 30's READ pane | recorded |
| L3·1 | 703 ms (1.5) | 57 ms | before the poll | block 30's READ pane | recorded |
| L3·2 | 695 ms (1.5) | 57 ms | before the poll | block 30's READ pane | recorded |
| L3·3 | 701 ms (1.5) | 44 ms | before the poll | block 30's READ pane | recorded |
| L3·4 | 680 ms (1.5) | 35 ms | after 1 forced pass, 0 ms of awaits | block 30's READ pane | recorded |
| L3·5 | 701 ms (1.5) | 34 ms | after 1 forced pass, 0 ms of awaits | block 30's READ pane | recorded |

**What it shows (MEASURED, 15 reps in 3 fresh hosts):** the construction reaches the starved order every time and the misroute follows every time — the same road INV-701-READ traced (block 30's read pane, one move, no claim), now in a committed pin. Two reps reached the re-estimate by ONE forced synchronous pass and starved exactly like the thirteen whose run loop had run it; so a forced pass stands in for the natural one (the probe's 2 held `hop2` cases were the ones where no pass had run at all). ⌘F fell 23–59 ms after the decision, inside the measured starved window (18–66 ms), on a machine at load ≈ 4. The landing's HOP 2 came at 680–711 ms (the probe's 724–747 ms; same "top was 1.5").

**Not shown here:** the pin inside a whole-target run (A-1260-3: the orchestrator's run after unit 2); the pin in an ACTIVE host (unit 3).
