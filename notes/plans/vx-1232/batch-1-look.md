# VX-1232 BATCH 1 — THE LOOK, the driver's report (A-1232-9)

*The driver's report for batch 1's live look. The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 1 — THE LOOK, the driver's brief"; the rows are `notes/plans/vx-1232/batch-1-flash.md`, "THE LOOK (A-1232-9) — the walk checklist" (L0–L5), plus L6 from the brief. This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and judges.*

**Not done by this session (said first):** **L2b** (one press in the other voice) was not driven. It came last in the coordinator's order and the window's budget ran out, so the voice was never switched and Settings was never opened. **L6's first take is not three clean round trips** (see L6). A second take, driven act by act with a capture after each, is the clean one. **The machine was not quiet:** the coordinator's call; the load is written beside every recording.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Read: CLAUDE.md and its canon; the plan's ENVIRONMENT TRAPS, THE LOOK, BATCH 1 — THE WINDOW, the driver's brief; the record's walk checklist; `Tools/WalkKit/README.md` (the sections THE LOOK names) | DONE |
| 2 | The walk helpers built into the session's scratch (`walk-cap`, `walk-scroll`, `words-guard`, `vis-tcc`, `vis-foreign`, a pid quitter); the guard's Space helper `Tools/WalkKit/wl2` compiled (gitignored) | DONE |
| 3 | The terminal host's grants checked (no prompt) | DONE — AX 1 SCREEN 1 |
| 4 | Both apps confirmed | DONE |
| 5 | READY to the orchestrator | DONE (`0f6143c78`) |
| 6 | The GO and the claim line (`vx-1232`, claimed by dec11 04:11:35, 30 minutes) | DONE |
| 7 | L0 — the setup | DONE (the dev store's "this week" fit; nothing made for it) |
| 8 | L1 — OLD, the lane "+" three times | DONE (two takes) |
| 9 | L2 — FIXED, the lane "+" three times | DONE |
| 10 | L2b — FIXED, one press in the other voice | NOT DONE (the budget) |
| 11 | L3 — FIXED, an open note collapsed to its card (a BEFORE for A-1232-11) | DONE |
| 12 | L4 — FIXED, a mid-page card expanded then collapsed | DONE |
| 13 | L5 — OLD, L4's two acts | DONE |
| 14 | L6 / L6b — FIXED, a card dragged between lanes | DONE (L6 in two takes; L6b one round trip) |
| 15 | Both apps quit by pid, zero instances; the defaults diff; this report committed by path | DONE |

## THE GRANTS (checked 2026-12-13 04:08, before the GO; checks only, never a prompt)

- The responsible process: the `variorum` tmux server (the `vx-1232` window), the same process tree the orchestrator's window ran under at 03:41–03:58.
- `vis-tcc` (`askUserIfNeeded: false`): **`AX 1 SCREEN 1`**.
- Automation for System Events: `notrunning` at 04:08 (nothing launched in phase 1). In phase 2 every `click.sh` act ran through System Events with no prompt.
- Before the first act (04:11:48): `pgrep -x Ambient` empty, no foreign window above the normal level, zero Variorum instances, the stage held by `vx-1232`.

## THE APPS

| Tree | Path (in this worktree) | Bundle id · version |
|---|---|---|
| FIXED | `App/Variorum/DerivedData/vx1232-b1/Build/Products/Debug/Variorum.app` | `io.lduarte.Variorum.debug` · 1.7 (15765), written 04:05:42 |
| OLD | `App/Variorum/DerivedData/vx1232-b1-old/Build/Products/Debug/Variorum.app` | `io.lduarte.Variorum.debug` · 1.7 (15759), written 03:38:17 |

No What's New sheet showed on either launch.

## LAUNCHES AND QUITS

| App | Zero instances before | Launch | pid | Quit | Zero instances after |
|---|---|---|---|---|---|
| OLD | 04:11:48 (no Variorum process of any path) | `open -n` 04:11:51 | 99971 | the quit Apple Event to pid 99971 (`NSRunningApplication.terminate()`, bundle id checked first), 04:15:58 | 04:15:59 (no process by path) |
| FIXED | 04:15:59 | `open -n` 04:16:02 | 5652 | the quit Apple Event to pid 5652, 04:27:03 | 04:27:04 (no process by path) |

Her app was not running at any point; `guard.sh --author` ran before every act.

## HOW THE RECORDINGS WERE MADE

- Recorder: `screencapture -v -x -k -V<seconds> -R229,155,1270,840`, the book window's rect in points (the window stood at 229,155, 1270 × 840 pt, in both apps). The output is 2540 × 1680 px H.264 at a **variable rate, one frame per presented screen update**. The stream's time base is 1/120 s (the display is 120 Hz); each file's average rate is in the table. **`-k` draws a ring at every click and at every drag's release**, so each press and drop can be found in the frames.
- Times: each act's wall clock came from `Time::HiRes`, written as seconds after the recorder's launch ("rel"). The first frame comes at or shortly after the launch. Where a file is shorter than its `-V` limit, its first frame came that much after the launch: L1 by 0.0 s, L5 by about 1.8 s, L6's first take by about 2.1 s. Each file's pairing of clock and frame is in the table.
- Clicks: `Tools/WalkKit/click.sh` (the author check, then activate, then the full guard, then `cliclick c:`). The click lands at the end of each call, so the "after" time is the press.
- Drags: a guarded `cliclick` sequence. Press (`dd:`) on the card body; move 4 then 8 pt with 120 ms waits; 12 steps 40 ms apart to the target; hold there 1.5 or 2.0 s; release (`du:`) with 300 ms after. The drop is about 0.3 s before the "released" time below. The hold over the target fills the 1.5–2.0 s before the drop.
- Load: `uptime`'s 1-, 5- and 15-minute averages at each recording's start and end.

## THE ROWS

All rows ran in the gathering **"this week"** (lanes by weekday: friday, monday, thursday, tuesday, wednesday; order "as collected"), in its Outline. Points are screen points.

| Row | File(s) | App | What was done | Times (rel = seconds after the recorder's launch) | Load start → end | Recording |
|---|---|---|---|---|---|---|
| L0 | `L0-setup.png` (OLD, 04:12, before any press: friday 6 notes, 18 in all, the page at its top); `L0-setup-fixed-before-L2.png` (FIXED, 04:16, friday 11, 23 in all) | both | "this week" opened from the Bookcase (click at 524,727), the page at its top. Its first lane (friday) held 6 notes at the start and the page runs past the fold | — | — | still (`walk-cap`, 2×) |
| L1 (take 1) | `L1-old-lane-plus-take1.mov`; after-still `L1-take1-after.png` | OLD | friday's "+ new note" on its heading clicked at 1399,369 three times, 3 s apart, without scrolling back. Presses 1 and 2 each made a note (18 → 20). After press 2 the page scrolled to land the new note, so press 3 hit the card "2026-12-01"'s "open ↗" and opened that note in Write. Nothing was typed. Back (482,206) returned to the gathering | presses rel 2.96 · 6.92 · 10.81 (3rd = the "open ↗" click); recorder launch 04:12:34.769 | 19.65 38.50 30.57 → 16.31 36.84 30.12 | 14.00 s, 543 frames, avg 38.7 fps |
| L1 | `L1-old-lane-plus.mov` | OLD | Three times: scroll the page to its top (`walk-scroll 1100 600 -80`), wait 2.6 s, then click friday's "+ new note" at 1399,369. Each press made a note (20 → 21 → 22 → 23; friday 8 → 11) and landed it by scrolling the page | scroll-to-top rel 2.29 · 10.23 · 18.06; **presses rel 7.33 · 15.22 · 23.03**; launch 04:14:08.915. The file is 23.99 s, so press 3 has about 1 s after it | 8.41 29.96 28.08 → 7.75 27.75 27.35 | 23.99 s, 777 frames, avg 32.4 fps |
| L2 | `L2-fixed-lane-plus.mov` | FIXED | L1 exactly: scroll to top, 2.6 s, friday's "+ new note" at 1399,369, three times. 23 → 26 notes; friday 11 → 14 | scroll-to-top rel 2.41 · 10.77 · 19.10; **presses rel 7.74 · 16.09 · 24.43**; launch 04:16:29.559 | 14.72 22.68 25.32 → 17.90 22.80 25.28 | 26.00 s, 893 frames, avg 34.3 fps |
| L2b | — | FIXED | NOT DRIVEN (the budget; last in the coordinator's order). The voice was never switched | — | — | — |
| L3 | `L3-fixed-collapse.mov` | FIXED | Before the recording, at 04:17:43, friday's 4th card "2026-12-05" was opened (▸ at 755,622) and left 4 s to settle. Recording: its ▾ at 739,620, once | **▾ rel 3.76**; launch 04:17:47.215 | 29.19 25.01 25.95 → 31.80 25.70 26.19 | 7.87 s, 304 frames, avg 38.6 fps |
| L4 | `L4-fixed-expand-collapse.mov` | FIXED | The page at its top. Friday's 4th card "2026-12-05", with eight or more cards under it on the page: ▸ at 755,622, then ▾ at 739,620 | **▸ rel 3.20 · ▾ rel 7.65**; launch 04:17:18.904 | 21.92 23.44 25.45 → 26.25 24.29 25.72 | 12.01 s, 374 frames, avg 31.1 fps |
| L5 | `L5-old-expand-collapse.mov` | OLD | L4's two acts on the same card at the same points, the page at its top (OLD at 23 notes) | **▸ rel 2.91 · ▾ rel 7.55**; launch 04:15:23.388. The file is 8.16 s for a 10-s limit: the frame at 2.0 s shows the card closed with the pointer on ▸, and the frame at 6.5 s shows it open | 6.57 24.67 26.23 → 7.42 24.26 26.07 | 8.16 s, 318 frames, avg 39.0 fps |
| L6 (take 1) | `L6-fixed-lane-drag.mov` | FIXED | "Collapse all" first (842,282); "monday" in the navigator (494,715) scrolled the page to monday · thursday · tuesday. Driven blind: three times, drag monday's 2nd card "2026-12-01" from 979,371 to a hold over the thursday heading at 900,452; 2.5 s; drag from 979,526 to the monday heading at 900,265; 2.5 s. **From the frames, trip 1 THERE moved nothing. Trip 1 BACK then picked up thursday's card "2026-11-29 monday standup" and moved it to monday.** The later trips are not round trips of one note. Not a clean row; take 2 replaces it | trip 1 there press 3.12 / released 9.72 · back 13.39 / 20.05 · trip 2 there 23.84 / 30.49 · back 34.38 / 41.06 · trip 3 there 44.85 / 51.52 · back 55.26 / 61.92; launch 04:20:56.543 | 24.29 26.09 26.42 → 22.21 25.44 26.17 | 59.91 s, 2326 frames, avg 38.8 fps |
| L6 (take 2) | `L6-fixed-lane-drag-take2.mov`; a window still after every act, `L6-take2-after-act-1.png` … `-9.png` | FIXED | The same lanes, nothing open, the page as in take 1 (monday heading at y≈263, monday's 2nd card at 979,371, thursday heading at y≈452). One continuous recording, started in its own session, with the acts in separate calls and each one's result read from a capture before the next. **THERE:** drag from 979,371 to the thursday heading at 900,452 and hold. The note lands as thursday's 2nd card, at 979,526. **BACK:** drag from 979,526 to the monday heading at 900,265 (or 263) and hold. **In each of the three round trips the first back drag left the note where it was (stills 2, 5, 8), and an identical second back drag (2.0 s hold) moved it (stills 3, 6, 9).** Each THERE moved it on the first try (stills 1, 4, 7) | (press / released, rel) trip 1 THERE 3.58 / 10.22 · back (no move) 20.23 / 26.87 · retry back (moved) 34.97 / 42.11 · trip 2 THERE 49.48 / 56.60 · back (no move) 63.21 / 70.35 · retry back (moved) 78.15 / 85.26 · trip 3 THERE 92.28 / 99.40 · back (no move) 106.65 / 113.79 · retry back (moved) 121.08 / 128.20; launch 04:23:18.523 | 11.64 21.59 24.65 → 10.95 17.19 22.34 | 150.00 s, 5363 frames, avg 35.7 fps |
| L6b | `L6b-fixed-lane-drag-note-open.mov`; stills `L6b-after-there.png`, `L6b-after-back.png`, `L6b-after-retry-back.png` | FIXED | Before the recording, monday's 1st note "2026-12-01" was opened (▸ at 755,311) above the lanes and stayed open. One round trip of monday's 2nd card. **THERE:** 979,401 to the thursday heading at 900,482; it landed as thursday's 2nd card. **BACK:** 979,556 to the monday heading at 900,263. The first back drag left it where it was; the retry moved it | THERE 3.38 / 10.48 · back (no move) 18.33 / 25.43 · retry back (moved) 34.24 / 41.32; launch 04:26:07.625 | 8.76 16.28 21.90 → 6.22 14.40 20.87 | 49.03 s, 1719 frames, avg 35.1 fps |

**Dry runs outside any recording (FIXED), for the orchestrator's reading of L6:**
- 04:18:46 and 04:19:22: monday's 2nd card dragged from 979,371 to a hold at 979,468. That is the gap between the thursday heading and its first card. Holds of 1.5 s and 4 s; nothing moved either time.
- 04:20:08: from 979,371 to the thursday heading at 900,452 with a 4.5 s hold, and a screen capture of the rect taken mid-hold (`L6-dryrun-mid-drag-hold.png`: the card's drag image, the pointer with a green "+", and a line under the thursday heading). The drop moved the note to thursday with the receipt "Moved to thursday — added #week/thursday, removed #week/monday."
- 04:20:35: from 979,526 back to the monday heading at 900,265; it moved back.

## WHAT WAS MADE OR CHANGED IN THE DEV STORE

- **Eight new empty notes, each titled "2026-12-13" and tagged week + friday**, in "this week"'s friday lane: two from L1 take 1, three from L1, three from L2. Friday went from 6 to 14 notes and the gathering from 18 to 26.
- **Monday's 2nd note "2026-12-01"** was moved from monday to thursday and back many times by L6, L6b and the dry runs. It ends in monday (tags week + monday).
- **Thursday's note "2026-11-29 monday standup"** was moved to monday by L6 take 1's misdirected back drag, then dragged back to thursday at 04:23:02, outside any recording. It ends in thursday. The receipt for that drag said "added #week/thursday, removed #week/monday"; its chip reads "thursday", as before.
- The friday note "2026-12-01" was opened in Write once (L1 take 1's third click) and nothing was typed in it.
- UI state left: "this week" opened in FIXED, monday's 1st note left open, "collapse all" pressed once in FIXED before L6. No setting was changed; the voice was never touched. The app stayed signed out, Resume Sync was never pressed, and there was no Castle or posture change.

## THE VOICE

L2b was not driven, so the voice was **never switched and never restored**: the dev store's voice is as it was before the look. Settings was not opened, so the voice was not read by name.

## THE DEBUG DEFAULTS (key names only)

`defaults export io.lduarte.Variorum.debug` after the second quit, diffed against the coordinator's pre-look export: 1387 keys before, 1388 after.
- **Added:** `currentBlock.<a block id>` (one key)
- **Removed:** none
- **Changed:** `IdleCommitSweepMark.Variorum-dev` · `openNotes.remembered.recency` · `variorum.backup.log` · `variorum.calmAsks.passphrase.<the library's id>.launches`

(The ids inside two key names are elided here: the pre-push guard refuses a library id in a public file.)

## GIT

`git status --porcelain` at 04:27, before this commit: ` M App/Variorum/Variorum/Features/BookView/BookListRows.swift`, ` M App/Variorum/Variorum/Features/BookView/BookListView.swift`, `?? App/Variorum/VariorumTests/ListLaneRowDropTests.swift`. All three are batch 2's implementer's, in the shared worktree; this session touched none of them. This report is the only file this session changed. It is committed by path.

## THE CAPTURES (all under the ignored `App/Variorum/DerivedData/vx1232-b1-screens/`; none added to git)

`L0-setup.png` · `L0-setup-fixed-before-L2.png` · `L1-old-lane-plus-take1.mov` · `L1-take1-after.png` · `L1-old-lane-plus.mov` · `L2-fixed-lane-plus.mov` · `L3-fixed-collapse.mov` · `L4-fixed-expand-collapse.mov` · `L5-old-expand-collapse.mov` · `L6-fixed-lane-drag.mov` · `L6-dryrun-mid-drag-hold.png` · `L6-fixed-lane-drag-take2.mov` · `L6-take2-after-act-1.png` … `-9.png` · `L6b-fixed-lane-drag-note-open.mov` · `L6b-after-there.png` · `L6b-after-back.png` · `L6b-after-retry-back.png`.

The navigation stills used to find the points were taken into the session's scratch and are not kept, except those copied above.

## ANYTHING THAT STOPPED THE DRIVER

- L2b was not driven because the budget ran out.
- In L1 take 1 the page's landing scroll moved the "+" from under the third click. L1 was re-driven with a scroll to the top before each press.
- In L6 take 1 a drop that did not take made the next blind drag pick up the wrong card. L6 was re-driven with a capture after every act (take 2).
- Nothing else stopped the look: no guard refusal, no consent prompt, no foreign window, her app never running.

## RE-DRIVE (the plan's "BATCH 1 — THE LOOK, THE RE-DRIVE"; claim `vx-1232` held by dec11 from 04:43:56; driven 04:44–04:51)

**Not done, said first:** nothing in the re-drive's rows was left undriven. L6′'s single back drag did not move the note. The brief allows one try, so it was not repeated, and that note stays in thursday (see the dev store list below). `words-guard` withheld on the Settings window three times (AX error mid-scan), so nothing was captured while Settings was open: the two window captures taken in the same call as the first check, before its answer was read, were deleted unread. The voice was switched through the ⌘K palette instead ("Use Terminal Voice" / "Use Study Voice").

**Before driving (the coordinator's duty 1):** OLD opened at 04:44:34 on the Bookcase, "Sync off (dev store)", the app signed out. "this week" was there with its lanes and **26 notes**, monday 2, as the first drive left it. Nothing was different, so driving went ahead.

**Launches and quits:**

| App | Zero instances before | Launch | pid | Quit (the quit Apple Event to the pid) | Zero instances after |
|---|---|---|---|---|---|
| OLD | 04:44:28 | `open -n` 04:44:28 | 31118 | 04:46:13 | 04:46:14 |
| FIXED | 04:46:14 | `open -n` 04:46:14 | 33024 | 04:51:39 | 04:51:40 |

**The place, the same on both apps:** in "this week"'s Outline, monday was put at the page's top, with thursday's heading and its three cards and tuesday's heading and first card under monday's notes. Before every press:
1. Scroll the page to its top (`walk-scroll 1100 600 -80`).
2. Wait 2.6 s, then click "collapse all" (842,282).
3. Wait 2.6 s, then click "monday" in the navigator (494,715). This puts monday's heading at the page's top.
4. Wait 2.6 s, then press monday's "+ new note" on its heading at 1399,266.

Stills of the place: `L1r-setup.png` (OLD), `L2r-setup.png` (FIXED).

**Making FIXED's monday short again:** L1′ left monday with 5 notes. Before L2′, in FIXED, the "monday" pill's × was clicked on L1′'s three new notes (1325,432, three times, 04:46:48–04:47:10). They left the monday lane and are still in the gathering with the week tag. Monday was back to 2 notes, so L2′ starts from the same place as L1′.

| Row | File | App | Gesture (screen points) | Times (rel = seconds after the recorder's launch) | Monday's notes at each press | Load start → end | Recording |
|---|---|---|---|---|---|---|---|
| L1′ | `L1r-old-lane-plus.mov` | OLD | The place, then monday's "+" at 1399,266, three times | press 1: scroll 2.39 · collapse 7.68 · navigator 11.47 · **PRESS 15.24**. press 2: 18.50 · 23.88 · 27.69 · **PRESS 31.44**. press 3: 34.70 · 40.03 · 43.78 · **PRESS 47.56**. Launch 04:45:10.329 | 2 · 3 · 4 (5 after); the gathering 26 → 29 | 25.39 8.99 10.98 → 38.36 14.97 13.08 | 50.00 s, 1643 frames, avg 32.8 fps |
| L2′ | `L2r-fixed-lane-plus.mov` | FIXED | Exactly as L1′ | press 1: 2.40 · 7.70 · 11.49 · **PRESS 15.33**. press 2: 18.56 · 23.79 · 27.62 · **PRESS 31.41**. press 3: 34.62 · 39.88 · 43.68 · **PRESS 47.50**. Launch 04:47:22.178 | 2 · 3 · 4 (5 after); the gathering 29 → 32 | 33.50 20.18 15.33 → 30.38 21.39 16.05 | 50.00 s, 1612 frames, avg 32.2 fps |
| L2b | `L2b-fixed-lane-plus-terminal.mov`; still `L2b-setup-terminal.png` | FIXED, **Terminal** | Voice switched by ⌘K, "voice", then "Use Terminal Voice" (702,483). The page scrolled to its top, "collapse all" (883,276), "monday" in the navigator (486,712); then one press of monday's "+ new note" at 1406,262. Terminal's layout differs from Study's, so its points differ | **PRESS 3.89**; launch 04:49:58.913 | 5 (6 after); the gathering 32 → 33 | 21.03 21.76 16.90 → 18.40 21.17 16.75 | 9.00 s, 290 frames, avg 32.1 fps |
| L6′ | `L6r-fixed-lane-drag.mov`; stills `L6r-setup.png`, `L6r-after-there.png`, `L6r-after-back.png` | FIXED, Study | Each card's frame was read from a still before its drag; every press at the card's centre. **THERE:** monday's 2nd card "2026-12-01" (frame x 505–1200, y 193–240 window pt), pressed at its centre 1081,371, held over the thursday heading at 900,690, dropped. It landed as thursday's 2nd card. **BACK, at once:** that card (frame y 588–635 window pt), pressed at its centre 1081,766, held over the monday heading at 900,263, dropped. **One try each.** The still after BACK shows the note still in thursday | THERE press 3.71 / released 10.35 · BACK press 18.75 / released 25.36 (the drop about 0.3 s before release; the hold the 1.5 s before the drop). Launch 04:50:58.099 | monday 6 → 5 | 15.09 19.80 16.49 → 15.95 19.51 16.54 | 40.01 s, 1475 frames, avg 36.9 fps |

**The voice:** **Study** before L2b. The capture before the switch shows Study's face, and after "Use Terminal Voice" the face changed to Terminal's. Terminal for L2b. **Restored to Study** at 04:50:30 by ⌘K, "study voice", then "Use Study Voice" (699,478); the capture after shows Study's face. Settings was opened once (⌘,) and closed by its close button without any change.

**Made or changed in the dev store by the re-drive:**
- Seven new empty notes, each titled "2026-12-13" and tagged week + monday: three from L1′, three from L2′, one from L2b.
- L1′'s three new notes had their monday tag removed (pill ×), so they stand in "this week" outside the monday lane. "this week" ends at **33 notes**.
- Monday's 2nd note "2026-12-01" ends in **thursday** (L6′'s THERE moved it; its one back drag did not).
- The voice is back to Study. No other setting changed. The app stayed signed out, Resume Sync was never pressed, and there was no Castle or posture change.

**Debug defaults (key names only, ids elided)** against the coordinator's pre-look export, read after the re-drive's last quit: 1387 keys before, 1388 after.
- Added: `currentBlock.<id>`.
- Removed: none.
- Changed: `IdleCommitSweepMark.Variorum-dev` · `openNotes.remembered.recency` · `variorum.backup.log` · `variorum.calmAsks.passphrase.<id>.launches`.

These are the same names as after the first drive; the voice switch left no defaults key.

**Captures added (the same ignored folder):** `L1r-setup.png` · `L1r-old-lane-plus.mov` · `L2r-setup.png` · `L2r-fixed-lane-plus.mov` · `L2b-setup-terminal.png` · `L2b-fixed-lane-plus-terminal.mov` · `L6r-setup.png` · `L6r-fixed-lane-drag.mov` · `L6r-after-there.png` · `L6r-after-back.png`.
