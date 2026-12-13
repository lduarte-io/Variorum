# VX-1232 BATCH 2 — THE LOOK, the driver's report (A-1232-9)

*The driver's report for batch 2's live look. The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 2 — THE LOOK, the driver's brief" (as amended at 06:00 and 06:30); the rows are `notes/plans/vx-1232/batch-2-drags.md`, "THE WALK CHECKLIST" (W-T, W1–W8), plus W-S from the brief. This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and the trace log, and judges.*

**Not done, or done otherwise than written (said first):**
- **W8 could not be driven.** The readings opened (garden log, harbour review, Untitled) show no tag-path headings: garden log and harbour review are plain books, and Untitled is a gathering with lanes. The other readings on the Bookcase were not opened. These are quicknotes, Elsewhere, Own A, Own B, Own copy and Own del, and none shows a rule tag on the shelf. Shared name has chapters; this week and outdoors have lanes.
- **W5's first drop never became a drag** (`W5-drop-held.png` shows the bare pointer and no drag image; nothing moved). It came right after W4's drag, which ended over an empty band. **The drop was re-driven once with the hover move before the press** (`W5-drop-take2-*`), and that drag moved the note. The ⌥⌘Z followed take 2.
- **The machine was not quiet.** The load is written beside every recording. Every recording but W7-text and W7-empty was made **above load 20**; W-T was made at 80–105.
- **Travel time:** each `cliclick` drag took about 4.0 s from press to arrival over the target on this machine, against about 0.85 s of nominal waits. W-S's half-second is the hold over the target, not the whole gesture.
- **The W-T recording is longer than the leg.** The leg's acts ended at 07:09:13, but the recorder ran to its 480 s limit (07:14:04): it also shows the traced app's quit, the plain relaunch and the start of W1's dressing. It is raw and uncut.
- **Dressing typed into Shared name:** one of the two typed lines landed in each new chapter ("garden one", "harbour one"). Garden's second line did not land, so garden's 2nd and harbour's 2nd new notes are empty. Harbour's 2nd note got no line, to save time.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Reading (phase 1, then the amended brief re-read at the GO) | DONE |
| 2 | Helpers, grants (`AX 1 SCREEN 1`), the apps confirmed (FIXED = the mended `vx1232-b2f`, 1.7 (15814), written 06:26:22; OLD `vx1232-b2-old` 15793; W-S's before `vx1232-b1-old` 15759) | DONE |
| 3 | The GO: claim `vx-1232` held by the coordinator from 07:04:09, 45 minutes | DONE — the look ran 07:04:33–07:28:27; the report was written after. **The claim's 07:44 line was not passed by any act** |
| 4 | W-T — FIXED traced, round A then round B, one recording, the log saved | DONE |
| 5 | W1, W2, W3(a), W3(b) — Shared name (dressed) | DONE |
| 6 | W4, W5 (take 2 with the hover move), W6 — this week ▸ List | DONE |
| 7 | W4t, W1t — Terminal voice, then Study restored | DONE |
| 8 | W7 (FIXED: text, empty) · W7o (OLD: text, empty) | DONE |
| 9 | W-S — outdoors, b1-old then FIXED, closed and open | DONE |
| 10 | W8 | NOT DRIVABLE (see above) |
| 11 | Every app quit by pid, zero instances; the defaults diff; this report committed by path and pushed | DONE |

## THE GRANTS

Checked at 05:47, before the GO: `vis-tcc` reads `AX 1 SCREEN 1`. During the look every `click.sh`/`keys.sh` act ran through System Events with no prompt. At 07:04, before the first launch: zero Variorum instances by path, her app not running, Ambient not running. `guard.sh --author` ran before every act and never refused.

## LAUNCHES AND QUITS (every quit = the quit Apple Event to that pid, bundle id and path checked first)

| App (tree) | Zero instances before | Launch | pid | Quit | Zero instances after |
|---|---|---|---|---|---|
| FIXED `vx1232-b2f`, **`open -n --env VARIORUM_TRACE_DROPS=1`** (W-T) | 07:04:25 | 07:04:33 | 31451 | 07:09:19 | 07:09:23 |
| FIXED `vx1232-b2f`, plain (W1–W6, W4t, W1t, W7) | 07:09:23 | 07:09:32 | 36787 | 07:19:49 | 07:19:54 |
| OLD `vx1232-b2-old` (W7o) | 07:19:54 | 07:19:54 | 48848 | 07:21:23 | 07:21:27 |
| Batch 1's OLD `vx1232-b1-old` (W-S before) | 07:21:27 | 07:21:27 | 49683 | 07:24:53 | 07:24:57 |
| FIXED `vx1232-b2f`, plain (W-S fixed, the W8 check) | 07:24:57 | 07:24:57 | 51028 | 07:28:23 | 07:28:27 |

No What's New sheet showed on any launch. Every launch opened on the dev store, signed out ("Sync off (dev store)"), with the window at 229,155, 1270 × 840 pt. Resume Sync was never pressed, and there was no Castle or posture change. After the last quit there was no Problem Reporter process and no new `Variorum-*.ips` in `~/Library/Logs/DiagnosticReports/`.

## HOW THE CAPTURES WERE MADE

- **Recordings:** `screencapture -v -x -k -V<limit> -R229,155,1270,840`, started in its own session. Output is 2540 × 1680 H.264 at a variable rate (one frame per screen update; 120 Hz time base). `-k` rings every click and every drag's release. "rel" below = seconds after the recorder's launch; a file's first frame can come up to about 1 s after the launch (the file is shorter than its limit by that much).
- **Drags** (helper `drag.zsh`): the author check, the activation, the full guard at the press point and at the target; press (`dd:`); 4 then 8 pt toward the target with 120 ms waits; 12 steps 40 ms apart to the target; then, unless marked "hand-paced", a region still 0.6 s after arriving, WHILE HELD (cursor drawn, `-C`); release (`du:`) once the hold has run from the arrival; a region still 0.3 s after the release (`…-after.png`). A window still came about 1 s later (`…-settled-w0.png`, `walk-cap`, 2×).
- **The hover move** (W-T round B, W-S, W5 take 2): right after the guard, the pointer moved off the card to 380 pt left of the press point (the page's left gutter), then back onto the press point in four steps 100 ms apart (about 0.4 s); then the press.
- **Clicks:** `Tools/WalkKit/click.sh`. **Keys:** `Tools/WalkKit/keys.sh`, System Events, never cliclick.
- Points below are SCREEN points (cliclick's: origin top-left).

## THE ROWS

### W-T — the trace of the drag back (FIXED, traced launch, pid 31451) — the deliverable is the log

- **Log:** `W-T-drops.log` (193 lines; `/usr/bin/log show --start '2026-12-13 07:04:33' --info --style compact --predicate 'subsystem == "io.lduarte.Variorum" AND category == "drops"'`, saved after the quit). Its first lines: `07:04:56.147 trace on`, `07:04:56.362 entries n=33`. It holds 12 `mouse down` lines: 2 for the setup clicks and 10 for the drags.
- **Recording:** `W-T-trace.mov`, 480.05 s, 15,549 frames, avg 32.3 fps; recorder launch 07:06:04.310. **Load 80.01 61.01 36.45 at the start → 99.45 80.41 49.72 at the end of the acts (07:09); 105.07 at 07:08. ABOVE 20.**
- **Setup** (`W-T-setup-w0.png`): this week ▸ Outline; "collapse all" (842,282); "monday" in the navigator (494,715). Monday's heading was at the page's top (name at 773,263) with 5 cards; thursday's heading name was at 777,630 with 4 cards under it. The note dragged is the card that was **monday's 2nd** at the start ("2026-12-13", the log's `92A43E88`). Every trip after the first used **that same note**: once it came back it was monday's 5th card, at 1081,551. Thursday was where it landed each time, as thursday's 5th card, at 1081,886. Every press was at a card's centre, read from the still before.
- Each act's stills: `W-T-<act>-held.png` (while held), `-after.png` (0.3 s after the release), `-settled-w0.png` (about 1 s later). Hold 1.5 s from the arrival.

| Act | Gesture (press → target) | Press (wall · rel) | Release (wall · rel) | The settled still shows |
|---|---|---|---|---|
| **ROUND A** (no hover move) | | | | |
| A1 THERE | 1081,371 → 777,630 | 07:06:11.071 · 6.76 | 07:06:16.959 · 12.65 | the note in thursday (5th); receipt "Moved to thursday — added #week/thursday, removed #week/monday." |
| A1 BACK | 1081,886 → 773,263 | 07:06:29.294 · 24.98 | 07:06:35.138 · 30.83 | the note still in thursday (monday 4, thursday 5) |
| A1 BACK, retry | the same | 07:06:44.072 · 39.76 | 07:06:49.576 · 45.27 | the note in monday (5th); "Moved to monday — added #week/monday, removed #week/thursday." |
| A2 THERE | 1081,551 → 777,630 | 07:07:03.022 · 58.71 | 07:07:08.521 · 64.21 | the note in thursday |
| A2 BACK | 1081,886 → 773,263 | 07:07:16.883 · 72.57 | 07:07:22.378 · 78.07 | the note still in thursday |
| A2 BACK, retry | the same | 07:07:51.403 · 107.09 | 07:07:56.897 · 112.59 | the note in monday |
| **ROUND B BEGINS 07:08:07.332 · rel 123.02** (the hover move before each press) | | | | |
| B1 THERE | hover 07:08:09.363 (125.05); 1081,551 → 777,630 | 07:08:10.711 · 126.40 | 07:08:16.440 · 132.13 | the note in thursday |
| B1 BACK | hover 07:08:26.993 (142.68); 1081,886 → 773,263 | 07:08:28.336 · 144.03 | 07:08:33.840 · 149.53 | the note in monday |
| B2 THERE | hover 07:08:43.413 (159.10); 1081,551 → 777,630 | 07:08:44.764 · 160.45 | 07:08:50.296 · 165.99 | the note in thursday |
| B2 BACK | hover 07:09:00.052 (175.74); 1081,886 → 773,263 | 07:09:01.380 · 177.07 | 07:09:09.658 · 185.35 | the note in monday |

The quit came at 07:09:19.352 (rel 195.04). The "arrived" times are about 4.0 s after each press, so the drop is at the release time above.

### W1, W2, W3 — the chapter heading's line (FIXED pid 36787, Study, the book "Shared name")

**Dressing (made through the app's doors):** Shared name held one chapter, "walk chapter", with 5 notes. In the navigator, "+ new chapter" (511,915) was pressed twice and the chapters named **garden** and **harbour** (07:10). Each chapter's navigator "+" was pressed twice; "garden one" and "harbour one" were typed. The page was scrolled to its top and "collapse all" pressed. **Chapters walk chapter (5), garden (2), harbour (2) before W1.**

| Row | Files | Gesture (screen points) | Times |
|---|---|---|---|
| W1 | `W1-before-w0.png` · `W1-held.png` · `W1-after.png` · `W1-settled-w0.png` | walk chapter's 1st card, centre 1081,414 → held over garden's heading NAME 781,733, 2.0 s, dropped | press 07:11:44.554 · release 07:11:50.542 |
| W2 | `W2-before-w0.png` · `W2-held.png` · `W2-after.png` · `W2-settled-w0.png` | the page scrolled (`walk-scroll 1100 600 15`) so garden's heading (name 781,380) and harbour's heading (name 787,655) are both on the page; harbour's heading pressed on its name 787,655 → held over garden's heading name 781,380, 2.0 s, dropped | press 07:12:14.340 · release 07:12:20.337 |
| W3(a) | `W3a-before.png` (a still just before) · `W3a-held.png` · `W3a-after.png` · `W3a-settled-w0.png` | in the navigator: walk chapter's 1st note row 515,343 → held over the "garden" chapter row's name 504,565, 2.0 s, dropped | press 07:12:33.878 · release 07:12:39.860 |
| W3(b) | `W3b-before.png` · `W3b-held.png` · `W3b-after.png` · `W3b-settled-w0.png` | in the navigator: the "garden" chapter row 504,540 → held over the "harbour" chapter row 506,440, 2.0 s, dropped | press 07:12:50.553 · release 07:12:56.554 |

### W4, W5, W6 — List's drop among a lane's notes (FIXED pid 36787, Study, this week ▸ List)

**Place:** this week ▸ List; "monday" clicked in the navigator (494,715), putting monday's rows at the List's top. Monday 5 rows, thursday 4, tuesday 6 and wednesday 1 were on screen, with tuesday's heading at window y 445.

| Row | Files | Gesture | Times |
|---|---|---|---|
| W4 | `W4-before.png` · `W4-held.png` (held over the tuesday row, cursor drawn) · `W4-off.png` (held over the empty band) · `W4-after-release.png` | monday's 2nd row, centre 1081,295 → held over tuesday's 3rd row 1081,691 (still 1.1 s after arriving) → moved without dropping to the empty band under the toolbar 1081,190 (still 1.1 s after arriving) → released there | press 07:14:15.211 · over tuesday 07:14:19.199 · over the band 07:14:22.594 · release 07:14:24.303 |
| W5 take 1 | `W5-drop-held.png` · `W5-drop-after.png` · `W5-drop-settled.png` | the same row 1081,295 → tuesday's 3rd row 1081,691, held 1.5 s, released | press 07:14:42.606 · release 07:14:48.103. **The held still shows the bare pointer, no drag image; nothing moved** |
| W5 take 2 (the hover move) | `W5-drop-take2-held.png` · `W5-drop-take2-after.png` · `W5-drop-take2-settled.png` (with the bottom bar and its receipt) | hover 07:15:02.205; 1081,295 → 1081,691, held 1.5 s, dropped | press 07:15:03.512 · release 07:15:09.001. The settled still: monday 4, tuesday 7, the note last under tuesday; receipt "Moved to tuesday — added #week/tuesday, removed #week/monday." |
| W5 ⌥⌘Z | `W5-undo-after.png` (0.4 s after) · `W5-undo-settled.png` (2 s after) | `keys.sh` `keystroke "z" using {option down, command down}` | 07:15:17.449. The settled still: monday 5, tuesday 6; the line at the foot "Undid: Move to Lane" |
| W6 | `W6-held.png` · `W6-after.png` · `W6-settled.png` | monday's 2nd row 1081,295 → held over monday's 4th row 1081,355, 1.5 s, dropped | press 07:15:31.427 · release 07:15:36.952 |

### W4t, W1t — the other voice (FIXED pid 36787)

- **Voice before:** Study. **Switched to Terminal** at 07:15:55.772 through ⌘K (`keys.sh`), then "Use Terminal Voice" clicked at 702,693. **Restored to Study** at 07:17:17.643 through ⌘K, then "Use Study Voice" at 698,679; the capture after shows Study's face. Settings was never opened, so `words-guard` was not needed.

| Row | Files | Gesture (Terminal's points) | Times |
|---|---|---|---|
| W4t | `W4t-before.png` · `W4t-held.png` · `W4t-off.png` · `W4t-after-release.png` | this week ▸ List in Terminal: monday's 2nd row 1094,288 → held over tuesday's 3rd row 1094,644 → moved off to the band 1094,190 → released there | press 07:16:13.457 · over tuesday 07:16:17.523 · band 07:16:21.270 · release 07:16:23.096 |
| W1t | `W1t-before.png` · `W1t-held.png` · `W1t-after.png` · `W1t-settled.png` | Shared name ▸ Outline in Terminal: walk chapter's 1st card 1094,400 → held over garden's heading name 795,587, 2.0 s, dropped | press 07:16:53.406 · release 07:16:59.465 |

### W7 — a card opened and closed mid-page (FIXED pid 36787) · W7o — the same on OLD (pid 48848)

**Dressing:** two notes typed into the Bookcase's quick-entry box (07:17–07:18) and filed with ⌘⏎: "W7 never opened. Two afternoons and it still comes back; fork it out whole, because every broken root is another plant by June. {#week/friday}" and the same text starting "W7o never opened". The foot said "Filed in the Pool." Both then stood in this week's friday lane as its 15th and 16th cards, showing their text (friday 14 → 16, the gathering 33 → 35). Neither was opened before its own row.

**Place:** this week ▸ Outline, every card closed. On FIXED the page was scrolled (`walk-scroll` +30, −12, −3) until the target card stood mid-page. Under it were W7o's card, monday's heading and two monday cards. On OLD: "collapse all", then `walk-scroll` +15 and −6, the same shape. **Gesture, each file:** ▸ clicked; a region still 1 s after; ▾ clicked about 4.2 s after the ▸; a region still 1.5 s after. ▾ sits 16 pt left of and 2 pt above the ▸.

| Row | App | File (+ stills) | Note | ▸ point · rel | ▾ point · rel | Length · frames | Load start → end |
|---|---|---|---|---|---|---|---|
| W7 text | FIXED | `W7-text-fixed.mov` (`W7-text-before.png`, `-after-open.png`, `-after-close.png`) | "W7 never opened…" (friday's 15th) | 755,550 · 3.93 (07:19:11.126) | 739,548 · 8.18 (07:19:15.379) | 16.00 s · 485 · 30.3 fps | 9.99 → 13.96 (start of the next) |
| W7 empty | FIXED | `W7-empty-fixed.mov` (`W7-empty-after-open.png`, `-after-close.png`) | an empty friday "2026-12-13", the card above W7's | 755,490 · 3.86 (07:19:33.029) | 739,488 · 8.15 (07:19:37.314) | 16.01 s · 484 · 30.2 fps | 13.96 → 13.40 |
| W7o text | OLD | `W7o-text-old.mov` (`W7o-text-before.png`, `-after-open.png`, `-after-close.png`) | "W7o never opened…" (friday's 16th) | 755,493 · 3.98 (07:20:48.630) | 739,491 · 8.56 (07:20:53.211) | 16.00 s · 466 · 29.1 fps | **25.43 → 25.57 (ABOVE 20)** |
| W7o empty | OLD | `W7o-empty-old.mov` (`W7o-empty-after-open.png`, `-after-close.png`) | an empty friday "2026-12-13", two cards above W7's | 755,323 · 4.09 (07:21:08.039) | 739,321 · 9.30 (07:21:13.246) | 15.51 s · 509 · 32.8 fps | **24.80 → 27.09 (ABOVE 20)** |

### W-S — her own scene, old against fixed (outdoors: lanes garden and walk, one note)

**The gathering as found** (no dressing needed): "outdoors", lanes garden (0) and walk (1). Its one note is "2026-11-05", "owned by "garden log"", text "Notes from the nursery visit". Nothing was open. The same layout held on both apps:
- the card in walk: centre 1081,495;
- garden's heading name: 767,366;
- the card in garden: centre 1081,428;
- walk's heading name: 757,521.

Every drag was **hand-paced**: the hover move before the press, no held still, a hold of 0.5 s from the arrival, then the drop. The travel from press to arrival took about 4.0 s each time (see the first section). The stills after each drop were all read (`…-settled-w0.png`): every one of the 16 drags below moved the note.

| File | App | Drag | Hover · press · release (rel) |
|---|---|---|---|
| `W-S-old.mov` — 100.02 s, 3,795 frames, 37.9 fps; recorder launch 07:22:11.055; **load 65.23 → 66.17 (ABOVE 20)** | `vx1232-b1-old` pid 49683 | t1 THERE (walk → garden) | 4.57 · 5.89 · 10.40 |
| | | t1 BACK | 36.55 · 37.88 · 42.38 |
| | | t2 THERE | 48.19 · 49.54 · 54.06 |
| | | t2 BACK | 60.38 · 61.73 · 66.21 |
| | | t3 THERE | 74.83 · 76.17 · 80.70 |
| | | t3 BACK | 88.91 · 90.25 · 94.75 |
| `W-S-fixed.mov` — 99.03 s, 3,760 frames, 38.0 fps; recorder launch 07:25:27.637; **load 41.41 → 25.68 (ABOVE 20)** | `vx1232-b2f` pid 51028 | t1 THERE | 4.27 · 5.59 · 10.10 |
| | | t1 BACK | 14.92 · 16.22 · 20.71 |
| | | t2 THERE | 25.47 · 26.77 · 31.28 |
| | | t2 BACK | 36.06 · 37.36 · 41.87 |
| | | t3 THERE | 47.65 · 48.96 · 53.47 |
| | | t3 BACK | 59.51 · 60.85 · 65.36 |

The old app's first THERE was driven on its own and read from a still before the other five ran, so its trips are 11–31 s apart. The fixed app's six ran about 10.6 s apart.

**The note OPEN** (its ▸ at 755,482 clicked before the recording; it opens in place under walk). It was dragged by its header's empty right part, press at 1229,478, to garden's name (767,366). Back from the header in garden (1229,411) to walk's name (757,545). **An open note could be dragged: both drags moved it on both apps.**

| File | App | Hover · press · release (rel): THERE / BACK | Length · frames | Load start → end |
|---|---|---|---|---|
| `W-S-old-open.mov` (setup `W-S-old-open-setup.png`; ▸ at 07:24:01.296) | `vx1232-b1-old` | 4.40 · 5.73 · 10.25 / 21.09 · 22.43 · 26.93 | 44.95 s · 1,441 · 32.1 fps | **58.52 → 58.07 (ABOVE 20)** |
| `W-S-fixed-open.mov` (setup `W-S-fixed-open-setup.png`; ▸ at 07:26:42.570) | `vx1232-b2f` | 4.64 · 5.97 · 10.46 / 15.95 · 17.29 · 21.78 | 40.02 s · 1,389 · 34.7 fps | **24.69 → 26.89 (ABOVE 20)** |

The note was closed again (▾ at 739,478) on each app after its open round trip.

### W8 — not drivable (see the first section)

## WHAT WAS MADE OR CHANGED IN THE DEV STORE

- **this week:**
  - Two new notes, "W7 never opened…" and "W7o never opened…". Each is tagged week/friday and stands in the friday lane (in the Pool too, by the quick entry's filing). Each was opened and closed once (W7 on FIXED, W7o on OLD). The gathering went from 33 to 35 notes.
  - Two empty friday "2026-12-13" notes were opened and closed (W7 empty on FIXED, W7o empty on OLD).
  - W-T's note (`92A43E88`) moved monday ↔ thursday four times and ends in **monday** (its 5th card).
  - W5's monday note moved to tuesday and was put back by ⌥⌘Z. It ends in **monday**.
  - W4, W4t and W6 moved nothing; the stills after them show monday 5, tuesday 6.
- **Shared name:**
  - Two new chapters, **garden** and **harbour**, and four new notes: garden 2 ("garden one" and an empty one) and harbour 2 ("harbour one" and an empty one).
  - W1, W3(a) and W1t each moved a walk chapter note into garden. W2 and W3(b) re-ordered the chapters.
  - It ends with **walk chapter 2 · garden 5 · harbour 2** in that order (the Study still after the voice was restored).
- **outdoors:** its one note made 8 round trips walk ↔ garden (4 per app). It ends in **walk**, closed.
- The voice: Study → Terminal (07:15:55) → **Study** (07:17:17). No other setting changed.
- Left untouched as the coordinator asked: the imported 40-block note another effort's look left.

## THE DEBUG DEFAULTS (key names only; ids elided)

`defaults export io.lduarte.Variorum.debug` after the last quit, diffed against `~/.variorum/dec11-debug-defaults-pre-vx1232-look2.plist`: **1390 keys before, 1392 after.**
- **Added:** `currentBlock.<id>` (two keys).
- **Removed:** none.
- **Changed:** `IdleCommitSweepMark.Variorum-dev` · `variorum.backup.log` · `variorum.calmAsks.passphrase.<id>.launches`.

## GIT

`git status --porcelain` at 07:29, before this commit: empty. Batch 3's session committed `a239f1e04`, `ed73e07da` and `ca5849024` on this branch during the look, and this session touched none of them. This report is the only file this session changed. It is committed by path.

## THE CAPTURES (all under the ignored `App/Variorum/DerivedData/vx1232-b2-screens/`; none added to git; 125 files, 177 MB)

- **W-T:** `W-T-drops.log` · `W-T-trace.mov` · `W-T-setup-w0.png` · for each act A1-there, A1-back, A1-backretry, A2-there, A2-back, A2-backretry, B1-there, B1-back, B2-there, B2-back: `W-T-<act>-held.png`, `-after.png`, `-settled-w0.png`.
- **W1–W3:** `W1-before-w0.png` `W1-held.png` `W1-after.png` `W1-settled-w0.png` · the same four for W2 · `W3a-before.png` `W3a-held.png` `W3a-after.png` `W3a-settled-w0.png` · the same four for W3b.
- **W4–W6:**
  - `W4-before.png` `W4-held.png` `W4-off.png` `W4-after-release.png`
  - `W5-drop-held.png` `W5-drop-after.png` `W5-drop-settled.png` · `W5-drop-take2-held.png` `-after.png` `-settled.png` · `W5-undo-after.png` `W5-undo-settled.png`
  - `W6-held.png` `W6-after.png` `W6-settled.png`
- **W4t, W1t:** `W4t-before.png` `W4t-held.png` `W4t-off.png` `W4t-after-release.png` · `W1t-before.png` `W1t-held.png` `W1t-after.png` `W1t-settled.png`.
- **W7, W7o:** `W7-text-fixed.mov` `W7-text-before.png` `W7-text-after-open.png` `W7-text-after-close.png` · `W7-empty-fixed.mov` `W7-empty-after-open.png` `W7-empty-after-close.png` · `W7o-text-old.mov` `W7o-text-before.png` `W7o-text-after-open.png` `W7o-text-after-close.png` · `W7o-empty-old.mov` `W7o-empty-after-open.png` `W7o-empty-after-close.png`.
- **W-S:**
  - `W-S-old.mov` `W-S-old-setup.png`, and for t1–t3 there and back `W-S-old-<trip>-after.png` and `-settled-w0.png` (t1-there has only `-after.png`)
  - `W-S-old-open.mov` `W-S-old-open-setup.png` `W-S-old-open-there-after.png` `-there-settled-w0.png` `-back-after.png` `-back-settled-w0.png`
  - the same set for `W-S-fixed*` and `W-S-fixed-open*`.

The navigation stills used to find the points went to the session's scratch and are not kept.
