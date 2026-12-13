# VX-1232 BATCH 3 — THE LOOK, the driver's report (A-1232-9, assignment L3)

*The driver's report for batch 3's live look. The brief is `notes/plans/vx-1232-execution-plan.md`, "THE LOOKS FOR BATCHES 3 AND 4 — the drivers' brief", row L3; the rows are `notes/plans/vx-1232/batch-3-sheets-and-field.md`, "THE WALK CHECKLIST" (S1a–c, S2, S1t, N1–N4, N1t, F1, F1m, F2, F1t/F2t, F3, F3t, H1, W4t′, and the optional OLD rows). This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and judges.*

**Said first — an incident in phase 1 (before any GO, no stage held by this session):** at **08:04:28–08:04:41** a check of this session's new drag helper, meant as a dry run with the pointer tool stubbed out, ran the REAL `cliclick` (the child shell's startup file puts the Homebrew folder ahead of the stub on `PATH`). The real pointer moved to 700,300, then in four steps onto 800,400 (08:04:28.3–08:04:30.8); **pressed at 800,400** (about 08:04:30.8); dragged in small steps to 800,520 (arrived 08:04:34.2), back to 800,400 (08:04:36.8) and to 800,600 (08:04:41.2); and **released at 800,600** (08:04:41.2). No keys were sent; nothing was captured. Under those points stood the windows of **another effort's hosted test run** — VX-1170's test host (`vx1170-u2-tip`, under `Tools/active-host`, started about 07:55), its window at 60,325, 1100 × 732 pt. That run kept going afterwards (its CPU time climbing at 08:05:27). **Any failure or oddity in that run between 08:04:28 and 08:04:42 may be these synthetic events, not the app** — for the orchestrator to pass to the coordinator. Her app was not running. The helper is not dry-run again; in the look it runs only under the GO's claim and its guards.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Reading: CLAUDE.md and its loaded canon; the plan's ENVIRONMENT TRAPS, THE LOOK, "BATCH 2 — THE LOOK, READ", the drivers' brief (L3); batch 3's walk checklist; batch 2's look report; `Tools/WalkKit/README.md` (the build, the osascript recipe, the pitfalls, VisualWalk, the 17y B2 and VX-179 drag facts) | DONE |
| 2 | Helpers in the session's scratch: `walk-cap`, `walk-scroll`, `words-guard`, `vis-tcc`, `vis-foreign` compiled; batch 2's driver's `now`, `rec.zsh`, `quit-pid`, `keydiff.zsh` found there and reused; new: a multi-target guarded drag (the hover move, holds with a still at each target, the release), a region still, a timed click and right-click; the guard's Space helper `Tools/WalkKit/wl2` present (built 04:08, newer than its source) | DONE — **the drag helper's check ran the real pointer: the incident above** |
| 3 | The grants (checked, never prompted) | DONE 08:02 — `AX 1 SCREEN 1`; System Events `notrunning` (nothing launched) |
| 4 | The app | FIXED `App/Variorum/DerivedData/vx1232-b3/Build/Products/Debug/Variorum.app` present at 08:02: `io.lduarte.Variorum.debug` 1.7 (15838), executable written 07:43:05 (batch 3's `bft-fixed-2`; the record says the final build at the code of `cf0c29a35` is still owed, so it may be rebuilt before the GO — the app's path and build are taken from the GO). OLD `…/vx1232-b3-old/…`: no app yet (the optional rows only) |
| 5 | READY to the orchestrator | DONE (this commit) |
| 6 | The GO and the claim line | PENDING |
| 7 | S1a–c, S2 — Gathering Settings ▸ Lanes | PENDING |
| 8 | N1–N4 — New Gathering | PENDING |
| 9 | F1, F1m, F2, F3 — the tag field's list | PENDING |
| 10 | H1 — the Bookcase foot's hint | PENDING |
| 11 | W4t′ — batch 2's re-take, the List in Terminal | PENDING |
| 12 | The voice rows S1t, N1t, F1t/F2t, F3t | PENDING |
| 13 | The optional OLD rows F1o, F3o, S1o, N1o | PENDING (only if minutes and an OLD app) |
| 14 | Every app quit by pid, zero instances; the defaults diff; this report committed by path and pushed | PENDING |

## THE GRANTS

Checked at 08:02, before any GO: `vis-tcc` reads `AX 1 SCREEN 1`; System Events' Automation grant reads `notrunning` (it is checked again at the GO, once System Events runs). No foreign window above the normal level (`vis-foreign 0` empty); Ambient not running; HID idle 2,125 s; her app not running.

## THE ORDER OF THE ROWS (the orchestrator's)

The reorder drags (S1a–c, S2; N1–N4) and the tag field's list (F1, F1m, F2, F3) first; then H1 and W4t′; then the voice rows (S1t, N1t, F1t/F2t, F3t); the OLD rows last, if minutes allow.

## THE REMAINDER — DRIVEN BY THE ORCHESTRATOR (2026-12-13 14:57:39–15:09:42, claim `vx-1232`, dec11's GO; the driver session died at the Opus budget limit mid-look, so the orchestrator's own hands drove these rows under THE LOOK's rules; captures in the same ignored folder)

| Row | Driven | Files |
|---|---|---|
| S1t | Gathering Settings ▸ Lanes ("this week"), Terminal: monday's row pressed after the hover move, held over the gap above tuesday's row; released over its own row (no reorder) | `S1t-held.png`, `S1t-own-held.png`, `S1t-after.png` |
| N1t | New Gathering, Terminal: #machiavelli and #husk-tag picked (TWO tags, not four — the picker was driven by row clicks; the typing road was unavailable, below), the chip pressed ON, the first lane row dragged over the end zone, held, released over its own row; the sheet CANCELLED (no gathering minted) | `N1t-on.png`, `N1t-held.png` |
| The voice restore | ⌘K, "use study voice" typed and entered, at 15:07:39; the Bookcase in Study in the proof still | `restore-study.png` |
| H1 (optional) | ATTEMPTED, NOT SETTLED: 9 s recorded at 38 fps around a star-then-unstar of a catalog row, but STARRING SPEAKS NO BOTTOM-LINE RECEIPT — the hint never left the bar (16 samples steady), so no fade could show. The star was taken off again (net zero). | `H1c.mov` |
| F1t · F2t · F3t · the OLD befores | NOT DRIVEN (the claim's minutes went to the rows above) | — |

**Machinery facts (for the walk kit's record):**
- The Create Gathering SHEET is its own WINDOW (480 pt wide), and it MOVES AND GROWS as rule rows are added — every point must be re-read from a fresh capture of the SHEET's own bounds (`walk-cap` lists it as a second window), never carried across captures of the main window.
- `keys.sh`'s author guard reads the walk's OWN synthetic pointer events as a person at the machine (HID idle 1 s → STOP). The road: a pause of about 6 s with no synthetic events before any `keys.sh` call.
- The morning's unquittable instance did not recur: the per-pid quit Apple Event landed at once this time. (The morning fallback that worked: the quit addressed to the DEBUG BUNDLE ID, after confirming her app is not running.)
- The tag picker popover is also its own window (326 pt wide); `walk-cap`'s window listing is the reliable way to find both.

**Store after the remainder:** the voice Study; a star put on and taken off one row; the N1t sheet cancelled; everything else as the earlier looks left it. Defaults against `~/.variorum/dec11-debug-defaults-pre-vx1232-look3b.plist`: none added, none removed, three bookkeeping changes.
