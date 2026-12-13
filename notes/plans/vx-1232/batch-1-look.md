# VX-1232 BATCH 1 — THE LOOK, the driver's report (A-1232-9)

*The driver's report for batch 1's live look. The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 1 — THE LOOK, the driver's brief"; the rows are `notes/plans/vx-1232/batch-1-flash.md`, "THE LOOK (A-1232-9) — the walk checklist" (L0–L5), plus L6 from the brief. This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and judges.*

**Not done by this session (said first):** rows L0–L6 are NOT yet driven — this session is waiting for the orchestrator's GO and claim line (phase 1 ends at READY). No app has been launched, nothing on screen touched, no screen captured.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Read: CLAUDE.md and its canon; the plan's ENVIRONMENT TRAPS, THE LOOK, BATCH 1 — THE WINDOW, the driver's brief; the record's walk checklist; `Tools/WalkKit/README.md` (Build the helpers, the osascript recipe, Pitfalls met, VisualWalk, 17y B2's and VX-179's drag and walk facts) | DONE |
| 2 | The walk helpers built into the session's scratch (`walk-cap`, `walk-scroll`, `words-guard`, `vis-tcc`, `vis-foreign`); the guard's Space helper `Tools/WalkKit/wl2` compiled (gitignored) | DONE |
| 3 | The terminal host's grants checked (no prompt) | DONE — see THE GRANTS |
| 4 | Both apps confirmed | DONE — see THE APPS |
| 5 | READY to the orchestrator | DONE (this commit) |
| 6 | The GO and the claim line | PENDING |
| 7 | L0 — the setup | PENDING |
| 8 | L1 — OLD, the lane "+" three times | PENDING |
| 9 | L2 — FIXED, the lane "+" three times | PENDING |
| 10 | L2b — FIXED, one press in the other voice | PENDING |
| 11 | L3 — FIXED, an open note collapsed to its card (a BEFORE for A-1232-11) | PENDING |
| 12 | L4 — FIXED, a mid-page card expanded then collapsed | PENDING |
| 13 | L5 — OLD, L4's two acts | PENDING |
| 14 | L6 / L6b — FIXED, a card dragged between lanes, three round trips; then with a note open above | PENDING |
| 15 | The report table filled, committed by path, pushed; DONE to the orchestrator | PENDING |

## THE GRANTS (checked 2026-12-13 04:08, before the GO; checks only, never a prompt)

- The responsible process: the `variorum` tmux server (the `vx-1232` window), the same process tree the orchestrator's window ran under at 03:41–03:58.
- `vis-tcc` (`Tools/VisualWalk/helpers/vis-tcc.swift`, `askUserIfNeeded: false`): **`AX 1 SCREEN 1`** — Accessibility and Screen Recording both held.
- Automation for System Events: `vis-tcc` answered `notrunning` (System Events was not running, so the check cannot answer without launching it, and phase 1 launches nothing). The same process tree drove System Events through `Tools/active-host` in the window's legs O2 and F4 (03:44, 03:46; "the front held, 0 resigns"), so the grant has been exercised from this host within the hour. The check for the Debug app's quit event did not answer within 20 s (the app not running; killed by the time limit). No foreign window above the normal level other than the Ambient show (below) — so no pending consent prompt.

## THE APPS (confirmed 2026-12-13 04:09; nothing launched)

| Tree | Path (in this worktree) | Bundle id · version | Binary written |
|---|---|---|---|
| FIXED | `App/Variorum/DerivedData/vx1232-b1/Build/Products/Debug/Variorum.app` | `io.lduarte.Variorum.debug` · 1.7 (15765) | 04:05:42 (the final build, no probe) |
| OLD | `App/Variorum/DerivedData/vx1232-b1-old/Build/Products/Debug/Variorum.app` | `io.lduarte.Variorum.debug` · 1.7 (15759) | 03:38:17 |

The two `Variorum.debug.dylib`s differ (sha-256 prefixes `b4589e544767cab0` fixed, `6af6aa6265fa3c05` old). The branch's and main's `MARKETING_VERSION` are both 1.7 and the dev defaults' `variorum.whatsNew.lastVersion` is 1.7, so no What's New sheet is expected. Instances at 04:09: zero Variorum processes of any path (her app not running).

## BEFORE THE GO — what was found

- **The stage:** held by `dec11` as `HOLD: coordinator queue` (claimed 03:58:49). The Ambient show is running (`tea-garden`, pid 87698, since 03:59) as a full-screen window at layer 1000. A non-`HOLD:` claim ends it through the stage hook; before the first act this driver checks that no Ambient window covers the screen (`vis-foreign`, `pgrep -x Ambient`) and, if one still does, stops and reports — ending it is not the driver's.
- **The machine:** HID idle about 4.4 hours at 04:09; the display 1728 × 1117 pt at 2×, 120 Hz.
- **Recorder:** `screencapture -v -x -V <s> -R<x,y,w,h>` over the book window's rect (variable rate, one frame per presented screen update, up to the display's 120 Hz); each file's codec, size, frame count and average rate read by `ffprobe` and written in the table.

## THE ROWS (filled after the GO)

*(pending)*

## WHAT WAS MADE IN THE DEV STORE

*(pending)*

## LAUNCHES AND QUITS

*(pending)*

## ANYTHING THAT STOPPED THE DRIVER

*(nothing yet)*
