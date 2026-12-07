# VX-1261 handoff — the test harness, part two: faster test runs

## Your checklist

1. **Read the report and answer its four questions: `notes/plans/vx-1261/report-more-than-one-process.md`.** It is the biggest saving left. Two test apps ran side by side and finished two halves in 125 seconds instead of 256; the same tests in both broke each other through the Debug app's shared settings. The first question is whether you want the run split at all; nothing about it was changed.
2. **A Takes test fails every time it is run alone (VX-953) — a bug lead for Takes & Compare.** Returning to the walk's note in the margin grid, the page lands 2.5–3 pt off and corrects a quarter-second later; the test that forbids the correction failed alone 3 times of 3 on main and in every 35-suite Takes run. It passes in every whole-Mac run, and nobody knows why yet. It passed on 2026-11-04. Not bisected, not pinned, not walked in the real app. Its brief for a bisect is ready in the plan. Where it sits and its priority are yours.
3. **VX-1266 stays open: three things in your ticket are not built.** (a) A seeded-store template for tests where the sample library is only a premise (about 120–160 s more off the Mac run; brief ready, one session). (b) The other fixed waits (about 100–170 s, many sites). (c) The phone's run: only its account is written (`notes/plans/vx-1261/unit-4-phone.md`), nothing shortened. About four-fifths of its 927 seconds is fixed waits after each act; turning them into waits for the event is the one big lever there — roughly 6 to 9 minutes off a 15-minute run, estimated from the log, not measured. The phone run does not slow down late the way the Mac's did. I stopped at two levers so the run could reach its review and gate. Say the word and the next harness run takes them, in that order or another.
4. **Three ways to save time that are yours to choose; none is built.** (a) One xcodebuild option, `-collect-test-diagnostics never`, stops Xcode collecting the system log after a run. Before tonight that collection cost about three minutes a whole run; with the log now 97% smaller it costs about half a minute, so the option would save about 15–30 s. It would change every gate's command and take that log out of the kept evidence. (b) A small signal in the app so tests that open a note in Write can wait for the editor's settle instead of a fixed time (about 40–60 s). (c) A line in the app so the first-run drills need not sit through the sync session's real 3-second settle (about 50–70 s).
5. **The "before" line is VX-1260's gate run, not a fresh run.** Same code, an hour before this run began, quiet, its log kept. Say the word and a fresh one is measured.
6. **The report's file was written by me.** The session that measured it had its own write of that file refused by its harness, which told it to return the text; I placed the text and corrected two wordings. If you would rather I never finish a subagent's refused write, say so.
7. **A masthead layout test failed once with one test app (VX-499, reopened).** It passed in every other run of the night. It did not show at the gate. Its file carries tonight's one-line trait, so if it shows at a later gate it wants a trace, not a wave-through..

Items 1 to 6 are QUESTIONS #296. The three time-savers are VX-1315, VX-1316 and VX-1317 (Needs Lillian).

## The two lines you asked for

- **Before** (VX-1260's gate, the normal host, quiet, 2026-12-06 17:17–18:15): "━ Test run with 6952 tests in 1216 suites passed after 3265.475 seconds with 15 known issues." xcodebuild's whole wall time: 3,443 s.
- **After** (this run's gate, the normal host, quiet, 2026-12-07 03:36–04:22, the same machine; load 3.3 at its start against 1.2 for the before-run): "━ Test run with 6968 tests in 1218 suites passed after 2713.958 seconds with 16 known issues." xcodebuild's whole wall time: 2,737 s.
- That is 551.5 seconds less on the run's own line (16.9%): 54 min 25 s became 45 min 14 s. Counting Xcode's time before and after the line, 57 min 23 s became 45 min 37 s (706 seconds less, 20.5%). The sixteen known issues were all on main before this run; the one more than the before-run's fifteen is the lane "+" flash (VX-1258), which shows on some runs and not others.
- The same tree with the test app in front: "━ Test run with 6968 tests in 1218 suites passed after 2791.689 seconds with 15 known issues." It held the front for the whole run (2,790 s); before this run that shape took 3,370.9 s.
- The core package: "━ Test run with 4567 tests in 633 suites passed after 125.258 seconds with 15 known issues."
- The phone was not run: nothing this run changed compiles into the phone app (the coordinator's ruling by the gate rule).

## What changed

Test code only — no app code, no scheme or project file, no canon.

- **Each test now lets go of what it mounted.** The test app runs a whole run inside one memory pool that is never emptied, so every window a test awaited on stayed alive with its views, and later tests paid for them whenever a shared setting changed. A one-line trait on every suite that can make a window (545 suite declarations in 313 files) clears each test's own windows when it ends; a scan fails by name if a new suite forgets it.
- **The Library controls row's tests wait for the thing, not a time.** Their four suites alone went from 279.8 s to 71.1 s, with every expectation unchanged.
- **Late tests are back near their solo pace:** the Outline's room 24.8 s → 5.9 s inside a whole run, card heights 24.2 → 12.3. Write's take panel is still stretched (31.2 s against 25.9 alone).
- **The log is 97% smaller**, so Xcode's wait after the result line fell from about three minutes to about half a minute.

The record: `notes/plans/vx-1261-faster-test-runs.md` (FOR A LATER READER at its top). The night's evidence is kept on the Pro in the worktree's ignored build folders until VX-953 and VX-499 close.

`Tools/canon-size`: 129,366 / 150,000 (unchanged: no canon line). MOBILE PARITY: nothing mobile-visible.

## Where I got things wrong

- My first reading of the before-run's log said a quarter of the run was inside no test; I told you so at kickoff. It was a counting error in a throwaway script, corrected within the hour.
- I predicted the whole-Mac run after the teardown would fail by the VX-953 test, and told you whole runs hid it by being slow. It passed, at solo pace. The explanation was a correlation from two logs.
- I estimated 271 files for the trait; it was 313.
- Two items in my notes for you went on saying things the night's later measurements had disproved (that the VX-953 test would fail in whole runs with a pin on offer; that a whole run still spends minutes after its result line). The cold reviewer caught both; they were corrected before this handoff.

## Tickets filed

Tickets filed:
- [ ] VX-1315 (Low, Improvement, Needs Lillian): your call — one xcodebuild option stops Xcode collecting the system log after each run; about 15–30 seconds a whole run, and that log leaves the kept evidence.
- [ ] VX-1316 (Low, Improvement, Needs Lillian): tests that open a note in Write wait fixed times; a small signal in the app would let them wait for the thing (about 40–60 s). Needs a line in the app.
- [ ] VX-1317 (Low, Improvement, Needs Lillian): the first-run drills sit through the sync session's real 3-second settle twice per arm (about 50–70 s). Needs a line in the app, next to sync code.
- [ ] VX-1318 (Low, Bug, Todo): a keystroke in the Library's search field asks three listing reads in the test app; whether the real app does is not checked. Under the Search umbrella (VX-1114).
- [ ] VX-1314 (Low, Debt, Todo): the scan that checks every window-making suite carries the teardown does not see three unusual ways of making a window; none is in the tests today.
- [ ] VX-1319 (Low, Debt, Todo, Docs): TEXTKIT2_NOTES §3 should say what was measured about the test runner's memory pool. Under the docs umbrella (VX-1202).
- [ ] VX-1320 (Low, Debt, Todo): tests leave things in the Debug app's settings — a reminder test suite that never empties (9,659 entries), and three width keys removed without being put back.

Reopened or moved: VX-953 reopened from Parked (the Takes test that fails alone) · VX-499 reopened from Done and seated under the harness umbrella (the masthead test's one failure) · VX-1266 stays open with its remainder written on it · VX-1267 closes with the merge (its questions are #296).
