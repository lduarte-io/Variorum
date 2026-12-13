# VX-1232 BATCH 2 — THE LOOK, the driver's report (A-1232-9)

*The driver's report for batch 2's live look. The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 2 — THE LOOK, the driver's brief"; the rows are `notes/plans/vx-1232/batch-2-drags.md`, "THE WALK CHECKLIST" (W-T, W1–W8). This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and the trace log, and judges.*

**Not done by this session (said first):** nothing has been driven yet. Phase 1 (before the GO) is done: the reading, the helpers, the grants, both apps confirmed. No app launched, nothing touched on screen, no capture of the display.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Read: CLAUDE.md and its canon; the plan's ENVIRONMENT TRAPS, THE LOOK, "BATCH 1 — THE LOOK, READ", "BATCH 1 — THE RE-DRIVE, READ", this driver's brief; the record's walk checklist (W-T, W1–W8); batch 1's look report; `Tools/WalkKit/README.md` (the sections THE LOOK names) | DONE |
| 2 | The walk helpers built into the session's scratch: `walk-cap`, `walk-scroll`, `words-guard`, `vis-tcc`, `vis-foreign`, a pid quitter (the quit Apple Event to one pid, bundle id and path checked first), a guarded drag helper, a region recorder in its own session, a clock, a defaults key-name diff. The guard's Space helper `Tools/WalkKit/wl2` is present and newer than its source | DONE |
| 3 | The terminal host's grants checked (checks only, no prompt) | DONE — `AX 1 SCREEN 1`; Automation for System Events `notrunning` (nothing launched in phase 1) |
| 4 | Both apps confirmed | DONE (table below) |
| 5 | READY to the orchestrator | DONE (this commit) |
| 6 | The GO and the claim line | PENDING |
| 7 | W-T — the trace of the drag back (FIXED, `VARIORUM_TRACE_DROPS=1`) and its saved log | PENDING |
| 8 | W7 — FIXED, a card opened and closed mid-page (a note with text never opened; an empty note) · W7o — OLD, the same | PENDING |
| 9 | W1, W2, W3 — the chapter heading's line (page; navigator) | PENDING |
| 10 | W4, W5, W6 — List's drop among a lane's notes | PENDING |
| 11 | W1t, W4t — the other voice | PENDING |
| 12 | W8 — only if the dev store holds a tag-grouped reading | PENDING |
| 13 | Both apps quit by pid, zero instances; the defaults diff; this report committed by path and pushed | PENDING |

## THE GRANTS (checked 2026-12-13 05:47, before the GO; checks only, never a prompt)

- `vis-tcc com.apple.systemevents` (`askUserIfNeeded: false`): **`AX 1 SCREEN 1`**, `AE:com.apple.systemevents notrunning`.
- At 05:48: her app not running (no process by the `/Applications` path); zero Variorum instances of any path; `Ambient` not running; load 14.81 23.60 40.24.

## THE APPS

| Tree | Path (in this worktree) | Bundle id · version | Executable written |
|---|---|---|---|
| FIXED | `App/Variorum/DerivedData/vx1232-b2/Build/Products/Debug/Variorum.app` | `io.lduarte.Variorum.debug` · 1.7 (15794) | 2026-12-13 05:38:47 |
| OLD | `App/Variorum/DerivedData/vx1232-b2-old/Build/Products/Debug/Variorum.app` | `io.lduarte.Variorum.debug` · 1.7 (15793) | 2026-12-13 05:44:28 |

Both are signed with the development identity. The captures folder `App/Variorum/DerivedData/vx1232-b2-screens/` does not exist yet; its path is ignored by `.gitignore`'s `DerivedData/` rule (checked with `git check-ignore`).

## HOW THE CAPTURES WILL BE MADE (as batch 1's driver did on this Mac)

- Recordings: `screencapture -v -x -k -V<seconds> -R<the book window's rect>`, started in its own session, raw and uncut; `-k` rings every click and every drag's release. The rate and frame count of each file are read with `ffprobe` and written here.
- Drags: a guarded `cliclick` sequence — the author check, the activation, the full guard at the press point and the target; press (`dd:`) at the card's centre read from a still taken just before; 4 then 8 pt toward the target with 120 ms waits; 12 steps 40 ms apart to the target; a region still WHILE HELD; release (`du:`) after the hold; a region still 0.3 s after. Every press and release with its wall-clock second.
- Keys only through `Tools/WalkKit/keys.sh`; the trace log saved with `/usr/bin/log` by its absolute path (her shell's `log` function shadows it).
