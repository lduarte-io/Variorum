# VX-1261 UNIT 1 — the profile: where the hour goes, measured (VX-1266)

**NOT DONE (first line, kept current):** nothing is measured yet — pieces 1–4 are open; no probe is written; no window has run. No test, product file, scheme, canon, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1261-faster-test-runs.md`, UNIT 1 BRIEF; S-1…S-6, A-1261-1…8, the ENVIRONMENT TRAPS and the WINDOW PLAN shape bind. This unit measures and reads; it changes no test. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none (this unit reverts nothing). **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; VX-1266's text under THE ROSTER; `vx-1233-dec-5-sitting.md` THE TEST HARNESS and THE WINDOW's 701-D/701-E rows, "What the whole-target leg adds", INV-701-READ's "Why the real pin passes alone…"; `vx-1260/unit-4-waits.md` Tables 1 and 3 and the second session's settle-hop trace; `HostedEventWait.swift`; `Tools/assert-tests-ran`) | DONE |
| 1 | Piece 1 — the run's time accounted whole (the BEFORE log and bundle) | IN-PROGRESS — the bundle has no per-test start times (`xcresulttool get test-results tests|test-details|activities` carry durations only); the timeline comes from the log's timestamped lines |
| 2 | Piece 2 — what the slowest hundred tests and fifty slowest suites wait on | NOT STARTED |
| 3 | Piece 3 — alone against in-run; what piles up (the probe) | NOT STARTED |
| 4 | The WINDOW PLAN, then READY | NOT STARTED |
| 5 | The window, read | NOT STARTED |
| 6 | Piece 4 — the levers table, the recommended order and cut | NOT STARTED |
| 7 | Cleanup: probe deleted (source kept as text), `git status --porcelain` empty | NOT STARTED |

## THE BEFORE RUN (the evidence read; READ ONLY, nothing copied but numbers and short lines)

`~/dev/variorum/App/Variorum/DerivedData/vx1260-evidence/gate/normal/`: `normal.log` (153,752,041 bytes, 1,413,944 lines), `normal.xcresult`, `meta.txt`, `assert.txt`, `focus.log`.

- `meta.txt`: START 2026-12-06 17:17:44, load 1.18 1.95 2.57; products `vx1260-final`, sha `22c318245`, no knobs; xcodebuild exit 0; END 18:15:07, load 1.49 2.56 2.65.
- The run's own line: "━ Test run with 6952 tests in 1216 suites passed after 3265.475 seconds with 15 known issues."
- `assert-tests-ran`: executed 6919 (passed 6914, failed 0, expected failures 5), skipped 33, from the result bundle — GREEN.
- The bundle's summary: `startTime` 17:17:45.605, `finishTime` 18:14:55.702 (3,430.1 s); xcodebuild's own "3429.801 elapsed -- Testing started completed" at 18:14:55.667.

## FOR THE ORCHESTRATOR

*(None yet.)*
