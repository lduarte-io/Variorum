# VX-1324 — orchestrator handoff at the context cutover (2026-12-14 02:20)

Written at the author's word, before the orchestrator's context was compacted. The plan is still the one record (`notes/plans/vx-1324-test-harness-part-three.md`: rulings A-1324-1 … A-1324-30, findings F-1324-1 … 5, LIVE STATUS, HER BUNDLE, every unit's brief). This file is the map to it: where the run stands, what to do next, and — at her ask — **what was done to tests, by what approach, and what has actually run.** Verify, never trust: every SHA and claim below is checked against the repo before it is relied on.

## THE KICKOFF TO PASTE AFTER COMPACTION

> You are the orchestrator of VX-1324 (the test harness, part three), continuing after a context compaction; I am here. Read, in this order and in full: `notes/plans/vx-1324/orchestrator-handoff.md` (this run's cutover handoff: start at WHAT TO DO NEXT); the run-state memory `vx-1324-run-state.md` (the live session handles and the two sessions' addresses are there, nowhere else); then `notes/plans/vx-1324-test-harness-part-three.md` — its ARCHITECT'S RULINGS from A-1324-20 on, FINDINGS, LIVE STATUS, WHERE THE ORCHESTRATOR GOT THINGS WRONG, YIELDED and HER BUNDLE (the earlier rulings and the unit briefs as you need them). Then check the machine before you act: `git -C ~/dev/variorum-vx-1324 status` and `log --oneline -5`, the four pinned checkouts, `Tools/stage status`, whether `App/Variorum/DerivedData/vx1324-QUIET` still exists, and `pgrep` for any build of this run. The stage coordinator is dec11; nothing goes on the stage and no build starts under a QUIET without its word. VX-1363 (the test host running out of AttributeGraph table space) is the run's first unit until its numbers are in. Do not re-derive what the plan has ruled, and do not start a ladder, a merge or a whole-target run before telling me where things stand. Begin by telling me, in a few lines, what you found the state to be and what you will do first.

## WHERE THE RUN STANDS (one screen)

- **Branch** `vx-1324-test-harness-part-three`, worktree `~/dev/variorum-vx-1324`, tip `d7a17b9bc` at this writing; 126 commits ahead of `origin/main` (`41356184a`), main merged in once (`eab3edc40`, the tag fold). Outside `notes/`: 85 files, +4,369 −544. **Nothing of this run is on main but its in-flight row. No cold review has run. No whole-target run has run. No merge gate has run.**
- **Four pinned checkouts** (A-1324-25; each a detached worktree, stage products are built in them, nothing is ever committed from them; ALL FOUR are removed at the close): `~/dev/variorum-vx-1324-pin` at `373dba35a` (the template; its set deleted) · `-pin2` at `797a2095a` (the Mac's fixed waits; set deleted, the window's evidence kept in its `DerivedData/vx1324-u5c-window`) · `-pin3` at `269aa50ba` (the phone's scans; set deleted) · `-pin4` at `1f212f43e` (VX-1363's probe; **its base Mac set IS built**, `DerivedData/vx1324-u8`, and the three probe files are copied into its ignored scratchpad).
- **A QUIET is on** since 01:40 (the flag file exists in the main worktree) until the polish round's whole-Mac gate ends, about 03:10; dec11 lifts it by message. The orchestrator removes the flag at the lift and answers every QUIET call from `pgrep`, with PIDs.
- **Product sets were given up for disk** (A-1324-28): every set but pin4's is deleted and each window's READY is withdrawn until its set is rebuilt at a lift.

## WHAT TO DO NEXT, IN ORDER

1. **At dec11's lift (about 03:10):** remove the flag; resume unit 8's session to run ONE incremental build in pin4 (the build line and the legs are in `notes/plans/vx-1324/unit-8-graph-table.md`, PIECE 4). dec11 then gives L0r and L0 first on the stage (REQUEST 6): the table's size, bytes in use and highest page before and after `BookOutlineCostTests`, the inside reading beside a forked-corpse reading. Pass dec11 the numbers whole. Ask dec11 for the one corpse read the polish round's gate took in its last minute.
2. **If L0r shows the inside reading equals the outside one (A-1324-30):** build the standing end-of-run read as VX-1363's own small PR — one new test file, a last suite sorted just before the in-front road's close suite, printing the table's step and high-water against the ceiling, asserting nothing; branch `vx-1363-graph-table-census` off main in its own worktree; a fresh `opus-implementer`; an `opus-reviewer` cold review; a short targeted leg; merged through dec11 ahead of this run's PR. Then the rest of unit 8's legs, one by one in build stretches (L0d, L0rS, L0h, L1a/L1b, L2), L0f last and alone; then a ruling on what, if anything, lets SwiftUI's own windows or the host's own window go.
3. **The Mac's fixed waits (session 5c):** one from-scratch build in pin2 at a lift, then AUDIT again (predicted 0 moved of 96) and NEVER (red on purpose, 14 issues), about 10 minutes untimed; then the timed legs, about 15 minutes on a quiet machine.
4. **The template (unit 4):** rebuild in the first pin at `373dba35a` with its probe; part B (the timing legs), about 22 minutes on a quiet machine.
5. **The phone:** unit 1's window 1, unit 2's window and the scans' window, each rebuilt on the MERGED tree in a pin first (A-1324-28). After window 1: session 1a writes its PROPOSAL for the wait's shape, the orchestrator rules it (A-1324-6), and a fresh session 1b converts the eight slowest suites. This is the run's largest lever (270–415 s of the phone's 928 s, an estimate) and nothing of it is built.
6. **Then:** session 5a's yielded header and VX-1296 once the branches that fence them have merged; unit 7 (VX-1316) only if Takes & Compare has merged (A-1324-9); one whole phone run and one whole-Mac run as the AFTER lines (A-1324-3, A-1324-20/22: the phone's BEFORE is the tag fold's gate line, "━ Test run with 1336 tests in 240 suites passed after 928.055 seconds with 6 known issues."; the Mac's is set with dec11); the final comment pass; the roster re-listed; the ladder (Opus, `notes/REVIEW_PROMPT.md` verbatim, up to five rounds); the merge gate through dec11; the closeout ritual; all four pins removed.

## TESTS — WHAT CHANGED, BY WHAT APPROACH, AND WHAT HAS ACTUALLY RUN

**Read this table first.** "Compiled" means a `build-for-testing` succeeded with the code in it. "Ran" means a hosted leg on the stage, with its own result line. Anything not marked ran has never executed.

| Unit · members | What changed in tests | Compiled | Ran on the stage |
|---|---|---|---|
| 1 · VX-1266 (phone waits) | NOTHING. Session 1a traced 248 fixed-settle sites in the eight slowest phone suites and classed each by the event it waits for; a read-only probe (six edits to three harness files) exists only as kept text | the base and probe sets were built once; both deleted | never |
| 2 · VX-1297, VX-1298 | a new helper `MobileStoreMoments.swift`; five checks in four phone files now reach their moment before checking an absence | yes, at `412e4d746` (sets since deleted) | **never** |
| 2b · VX-1266 (phone scans) | four phone scan files: each `Regex` built once a scan, a guarded byte road for the comment stripper and the literal reader, a gate in front of the literal-colour scan | yes, once, in pin3 at `269aa50ba` (set deleted) | **never** |
| 3 · VX-1313, VX-1315 | no test file: `Tools/hosted-run`, `Tools/hosted-run-pins.zsh`, the convention text of `Tools/assert-tests-ran --help` | shell | its pins headless: 35 green, 17 of 17 mutants red (re-run by the orchestrator). Every hosted leg below ran THROUGH it, all targeted, none with `--claim` |
| 4 · VX-1266 (template) | two new files (`SeededStoreTemplate.swift`, `SeededStoreTemplateTests.swift`); the world builders of five suites forward to two recipes; twelve Welcome tests ask for the recipe's world | yes, pin at `373dba35a` | part A twice (below); **part B, the timing legs, never** |
| 5a · VX-1314, VX-1320, VX-1299, VX-1312 | the coverage scan sees three more shapes; a put-back trait `.keptDefaults` on 30 suites and `OutlineRoomTests`, with a guard; one yield before two debounce checks; the Takes entry pins keep the arrival from before the mount | yes, at `eab3edc40` | all three legs (below) |
| 5b/5c · VX-1320's remainder, VX-1266 (Mac waits) | a put-back trait `.keptIdleSweepMarks` on 14 suites with a guard before 16 compositions; a new helper `LibraryCatalogEventWait.swift` and five Library suites' waits (row A); two scans on a faster road (row B) | yes at `346fe9a35`; **the last fix (`b81fd858f`, the cursor's frame left out of one read) is NOT compiled** | the untimed legs but one (below); **the timed legs never** |
| 6 · VX-1332, VX-1310, VX-1333 | no test target file: seven lines in each of the three phase skills, `Tools/comment-only` with pins, the two walk helpers' press handling with a pin; the words guard unchanged | shell and Python | pins headless only: 21 green and 14 of 14 mutants red; 9 green, 4 of 9 red on the old helpers. **No walk ran; `first-run-walk.sh --self-test` was refused by the auto-mode check and not run** |
| 8 · VX-1363 | nothing committed in a test target: a probe of three files and a runner, kept as text | **no** | never |

### The approach, the same in every unit (the plan's S-1, S-2, H-1 … H-5)

- **A wait is for the event.** A fixed sleep or a count of turns is replaced only by a wait for the named thing the next line reads, under one wall-clock bound whose expiry fails by name at the wait; never by a smaller number against the same clock. Where the event cannot be named from the code, the wait stays (four phone sites in session 1a's trace; rows C–I of the Mac's table were not built at all for that reason).
- **An absence check keeps a positive event before it,** or it passes over nothing. Where the moment could not be reached from the test side, the check was left exactly as it was and the app line that would reach it was written out for her (A-1324-5) — never written.
- **Nothing pins less, shown rather than argued:** expectation lines compared byte for byte by a script before and after; an AUDIT leg in which each new wait keeps watching for the old wait's length and reports anything that moves; a held-back leg (the event arrives late: green, later); a never-comes leg (red on purpose, failing by name at the wait).
- **Red on the old code or on a forced bad state for every pin:** by mutants of a script, by a probe that replays the old shape beside the new over the same products, or by a behavioural revert in a working tree only.
- **Measured before, measured after, like for like:** one product set with an environment knob that switches the old road back on, legs alternating old and new three a side. **None of these timing legs has run yet**, so every saving in this run is still a prediction.
- **Probes live only in an ignored scratchpad** and are kept as text under `notes/plans/vx-1324/probes/`; none is in a committed tree.

### What ran, with the runs' own lines (all on the Mac, all targeted, all through `Tools/hosted-run`)

| When | Leg | The run's own line | Reading |
|---|---|---|---|
| 12-13 22:32 | 5a L1 — 5 suite types (the scan, the put-back pins, `OutlineRoomTests`, `TrashSearchModelTests`, `TakesEntryBandTests`) | "✔ Test run with 43 tests in 5 suites passed after 30.229 seconds." | as predicted; the scan "887 files, 323 make a window, 390 helpers", 0 uncovered |
| 22:34 | 5a L3 — its probe | "━ Test run with 5 tests in 3 suites passed after 27.936 seconds with 1 known issue." | as predicted; the known issue is the probe's own. Old shapes replayed beside new: VX-1299's old check passes over a late debounce and the new one reads it; VX-1312's old read finds nothing past a held mount and the kept arrival names her row; without the trait the widths are removed and two reminder keys stay, inside it all are as found |
| 22:57 | 5a L2 — the 30 suites that carry the trait | "✔ Test run with 114 tests in 30 suites passed after 131.803 seconds." | green; the guard silent; **one key moved that was not predicted**, `IdleCommitSweepMark.Variorum` (F-1324-3), which session 5b then fixed |
| 23:29 | 4 L1 — the template's pin, first run | "✘ Test run with 5 tests in 1 suite failed after 28.510 seconds with 4 issues." | **RED, not predicted:** every copy refused because no two stores share `sync_outbox.queued_at` (F-1324-4); ruled in A-1324-24 |
| 23:55 | 4 L1 again, after the fix | "✔ Test run with 6 tests in 1 suite passed after 33.748 seconds." | both recipes seeded for real and captured; 6 and 8 asks served as copies; first time the copy road ran end to end |
| 23:56 | 4 L2 — its probe, red on purpose | "✘ Test run with 3 tests in 1 suite failed after 37.279 seconds with 5 issues." | the five planted differences, each caught by name: a changed row, a removed outbox row, the id, clock and random generators each one draw short |
| 12-14 01:31 | 5c P1 — 15 suite types (the idle-commit marks) | "✔ Test run with 98 tests in 15 suites passed after 119.941 seconds." | green; the Debug defaults 0 keys changed across every export |
| 01:33 | 5c PROBE | "━ Test run with 5 tests in 3 suites passed after 62.283 seconds with 1 known issue." | as predicted; both mutants of the idle-commit fix red; row B's two roads agree (the calm button's pixels 0.315 s as bytes against 9.728 s, 0 mismatches over 48 bitmaps; the literal-colour scan 1.702 s against 16.155 s, same offenders in the same order) |
| 01:34 | 5c AUDIT — row A's five suites | "✘ Test run with 12 tests in 5 suites failed after 77.685 seconds with 4 issues." | **RED, not predicted:** 4 of 96 waits "moved" — traced to the quick-entry bar's blinking Terminal cursor inside the audit's own whole-bitmap read; the claim's pixels unmoved, the other 92 at 0. Ruled in A-1324-29; the fix is committed and NOT yet compiled or re-run |
| 01:36 | 5c LATE — a listing held back 1.8 s | "✔ Test run with 12 tests in 5 suites passed after 39.889 seconds." | green; 14 mount waits each held 1.9–2.0 s |

The Debug app's defaults were exported before and after every leg that could write them: 0 keys added, removed or changed in every comparison but the one named above.

### What a reviewer of the tests should look at first

- **Expectation lines that changed** (everything else is byte-identical by script): unit 2 — the shelf's no-wake check now reads the tick count less its marker's own tick, and the release's hold check gained one expectation (`holderCount == 1`) beside its old line; session 5a — one Takes entry line reads the kept arrival instead of the live state; unit 4 — twelve Welcome tests' first two lines became one (setup, not an expectation).
- **Test-only environment knobs added, all off in every ordinary run and passed by no gate:** `VARIORUM_SEED_TEMPLATE=off`; `VARIORUM_LIBRARY_FIXED_SETTLE`, `VARIORUM_LIBRARY_WAIT_AUDIT`, `VARIORUM_LIBRARY_WAIT_LISTING_HOLD`; `VARIORUM_SCANS_ONE_BY_ONE` (the Mac's scans and the phone's).
- **New traits on existing suites:** `.keptDefaults` (30 suites and `OutlineRoomTests`) and `.keptIdleSweepMarks` (14 suites), each with a guard that fails by name where a suite that needs it lacks it.
- **No known-issue mark was added to any committed test.** Every "known issue" in the lines above is inside a probe that is not in the tree.
- **One comparison is deliberately not row-for-row:** the template's pin leaves out `sync_outbox.queued_at`, by name, with a source scan that fails if product code ever does more with that column than declare and insert it (A-1324-24). Review focus 9 is amended for it.
- **Floors kept:** three of unit 2's phone checks keep their old fixed wait in front of the new one (H-4), so they save no seconds.
- **Not built, on purpose:** VX-964 (her choice); rows C–I of the Mac's fixed waits (not traced to their events); the words-guard exception (the trace could not show it safe); every app line (P-A, P-B, P-C, and four offered ones).

## WHERE THE ORCHESTRATOR GOT THINGS WRONG (also in the plan)

- A build of this run started under a QUIET (21:55): the call first reached me as an aside and my relay crossed with the build. Since then: the flag file, and answers from `pgrep`.
- I told dec11 four waits "returned too early" before the session had traced its audit's red; the cause was a blinking cursor in the audit's own read. Corrected with dec11 the same quarter-hour.
- For some minutes at a time two of my sessions were active at once on disjoint checkouts (a stage leg beside a build poll; unit 8 reading beside a compile fix). CLAUDE.md says one implementer at a time; the exception is said in A-1324-27 and is for VX-1363's urgency only.

## HELD FOR HER (the plan's HER BUNDLE has each in full)

The app lines three seated tickets want against the fence "no app code" (P-A, P-B, P-C, and VX-1299's, the Library hold's and the idle-commit scheduler's, offered) · VX-1333's three options (the words guard was not loosened) · VX-964's choice (traced, not built) · the skills' seven new lines, provisional until read · the refused self-test of the first-run walk script · the BEFORE lines · the sizing (now nine units with VX-1363) · VX-1350 (the Castle walk's own guard, found beside the work) · VX-1363 taken over from the polish round at dec11's word, and its census suite going to main early as its own small PR.

## MACHINERY LESSONS OF THIS NIGHT

- A relay to a working session is read only at its next tool round: anything time-critical needs a mechanism the session checks itself (the QUIET flag).
- Two sessions in one worktree means every build compiles the other's uncommitted work: build stage products in a pinned checkout at the session's own commit.
- A driver's result files are readable by the orchestrator the moment a leg ends: read the run's own line there, and say a red's cause only when it is traced.
- A build log written beside (not inside) a pin's `DerivedData/` shows up as an untracked file in that pin.
- The session handles and the two addresses (dec11, the polish round) survive only in the run-state memory.
