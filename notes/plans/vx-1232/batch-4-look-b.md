# VX-1232 BATCH 4 — THE LOOK, part B: the driver's report (A-1232-9, assignment L4b)

*The driver's report for the second half of batch 4's drag sweep on this run's surfaces — legs C (a laned gathering), E (the String payloads across surfaces) and J (the Terminal-voice re-takes) of `notes/plans/vx-1232/batch-4-drag-sweep.md`, THE WALK PLAN — and for batch 5's walk rows (K1, K1L, K1t, K2, K2t, K3, K3g, K3t, K3gt, K3o, K4, K4t, K4o, K6, K6g, K6o) of `notes/plans/vx-1232/batch-5-small-ones.md`, THE WALK CHECKLIST. The brief is `notes/plans/vx-1232-execution-plan.md`, "THE LOOKS FOR BATCHES 3 AND 4 — the drivers' brief", row L4b. This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and judges.*

**Not done yet (said first):** SEAM-STOP after piece 2a. The coordinator then moved the seam up for a merge gate. That message arrived after the last leg had been driven and the app quit, so no leg was cut. Legs C, E and J are driven on `vx1232-b3`; E7 (optional) is NOT driven. The app is quit by its own pid, there are zero instances, and the defaults duty is done. **Batch 5's K-rows and the old app's befores are NOT driven.** They wait for their own GO on `vx1232-b5` and `vx1232-b5-old`; "WHAT THE K-ROWS' GO NEEDS" is at the end. One stray click happened in leg C: C2's toast had faded, so the click opened a note in Write. Nothing was typed; the details are in the C2 row. The machine was not quiet: load 9–96 (every load is written below).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Reading: CLAUDE.md and its loaded canon; the plan's ENVIRONMENT TRAPS, THE LOOK (the preparation rule, I-1232-1), "BATCH 2 — THE LOOK, READ", "BATCH 4 — LEG A, READ", the drivers' brief (row L4b as amended) and A-1232-16; batch 4's record (THE INVENTORY's RUN, T&C, WINGS and NONE rows; THE WALK PLAN's shared rules and legs C, E, J); batch 5's WALK CHECKLIST and its members' sections; the earlier drivers' reports (`batch-4-look-a.md`, `batch-3-look.md`, `batch-2-look.md` — the points, the recorder line, the drag shape, the quit by pid, the voice switch through ⌘K); `Tools/WalkKit/README.md` (the build, the osascript recipe, the pitfalls, VisualWalk and the guard order, the 17y B2 and VX-179 facts) | DONE 16:46 |
| 2 | Helpers in the session's scratch (`l4b/`): `walk-cap`, `walk-scroll`, `words-guard`, `vis-tcc`, `vis-foreign`, `vis-win` compiled from `Tools/`; `quit-pid` compiled from batch 2's driver's source (read whole: the quit Apple Event to one pid, after the bundle-id and path checks); new and read-only: `winhit` (lists the pid's windows; says which window holds a point) and `screens` (the display's frame). Scripts written, each only PARSED (`zsh -n`), never executed: `drag.zsh` (L4a's guarded multi-target drag with the hover move, plus a foreign-window check per point and a two-window guard mode for leg E — guard.sh's author, frontmost and Space checks, then `winhit` per point, because guard.sh's point check reads the pid's LARGEST window only), `click.zsh` (left click, right-click, or a move only), `keys.zsh` (keys.sh after ≥ 6.5 s with no act), `scroll.zsh` (walk-scroll under the guard order), `cap.zsh` (a region still, or one window by id), `rec.zsh` (a region recording in its own session), `launch.zsh`, `quit.zsh` | DONE 16:52 — see THE PARSE CHECK below for one fact |
| 3 | The grants (checked, never prompted) | DONE 16:48 — `AX 1 SCREEN 1`; System Events' Automation grant `notrunning` (System Events not running; every earlier look read it `granted` once running). The dev app's quit event was NOT asked (that question hung for 2 min 16 s in L4a's check) |
| 4 | The apps | DONE 16:47 — all three present, `io.lduarte.Variorum.debug` 1.7: `vx1232-b3` (15852, executable 08:18, batch 3's tree), `vx1232-b5` (15883, executable 16:17, batch 5's FIXED tree at the code of `48376a71a`), `vx1232-b5-old` (15876, executable 15:34, batch 5's OLD tree) |
| 5 | READY to the orchestrator | DONE (this commit) |
| 6 | The GO and the claim line | DONE — piece 2a, a split of the assignment (legs C, E, J on `vx1232-b3` only, then a planned SEAM-STOP); the stage held under `vx-1232` by the coordinator from 17:29:02 (40 minutes); captures under `App/Variorum/DerivedData/vx1232-b3-screens/batch4-b/`; the defaults export `~/.variorum/dec11-debug-defaults-pre-vx1232-sweep2a.plist`; the new duty: delete every key the walk added |
| 7 | Launch 1, `vx1232-b3`: leg C (C1–C4), leg E (E1–E6, E7 optional), leg J (J1–J3, J-restored) | DONE 17:29:34–17:45:59 — C1–C4, E1–E6, J1–J3 and J-restored; E7 NOT driven (optional; the claim's minutes); every write put back but the throwaway "E sink" note (left, below) |
| 8 | Launch 2, `vx1232-b5`: K3, K3g, K1, K1L, K2, K6, K6g, K4 in Study; then K1t, K3t, K3gt, K2t, K4t in Terminal; Study restored | WAITS for its own GO (the coordinator's split) |
| 9 | Launch 3, `vx1232-b5-old`: K3o, K6o, then K4o (optional) | WAITS for its own GO |
| 10 | Every app quit by pid, zero instances; the defaults diff; this report committed by path and pushed | DONE for piece 2a: quit 17:45:59 by pid (the per-pid quit landed at once), zero instances 17:46:00, no Problem Reporter, no `.ips`; the defaults duty done (two added keys deleted — THE DEBUG DEFAULTS); this commit |

## THE GRANTS

Checked at 16:48 with the compiled `vis-tcc com.apple.systemevents` (checks only, `askUserIfNeeded: false`): **`AX 1 SCREEN 1`**, `AE:com.apple.systemevents notrunning`. At the same moment: no Variorum process of any path (`pgrep -lx Variorum`, `pgrep -lf "MacOS/Variorum$"`), her app not running, Ambient not running. The dev domain's appearance reads `dark`; `variorum.whatsNew.lastVersion` reads `1.7` (all three apps are 1.7, so no What's New sheet is expected). The display is 1728 × 1117 pt (visible 1728 × 1084 under the menu bar).

## THE PARSE CHECK (a machinery fact)

`zsh -n` on `launch.zsh` and `quit.zsh` printed `no such file or directory: /ips-baseline`: a parse check still resolves a top-level redirection's target (here against the unset `$L`, so the path was `/ips-baseline`). No command ran, nothing was launched, no file was written (`/ips-baseline` does not exist). The two lines were rewritten without a pipeline; the second parse printed the same for the redirect forms, with the same nothing written. Noted for the walk kit: `zsh -n` is not free of side effects on redirections.

## THE ORDER AND THE PLAN FOR THE WINDOW

**Launch order (three launches, two app changes, each app quit by its own pid before the next):**
1. **`vx1232-b3`** — leg C ("this week"), then leg E (two windows), then leg J (the Terminal holds; Study restored before the quit).
2. **`vx1232-b5`** — every Study K-row first (K3 and K3g at the pages' tops, K1 with its dressing, K1L, K2, K6, K6g, K4 in Settings), then ONE trip to Terminal for K1t, K3t, K3gt, K2t, K4t, then Study restored before the quit.
3. **`vx1232-b5-old`** — K3o, K6o, then K4o if minutes remain.

**Before the first launch:** zero Variorum instances by path; her app not running (`guard.sh --author`); Ambient not running; no foreign window above the normal level (`vis-foreign`); `uptime`. The defaults are diffed after the last quit against the export the GO names.

**Every launch:** `open -n` on the tree's app; the pid by path; the windows by `winhit`; a What's New sheet dismissed if one shows. The app stays signed out; Resume Sync is never pressed; no Castle or posture change; no `mcp__variorum__*` call. **Every act:** `guard.sh --author` first, then the activation, then the full guard at every point and no foreign window over it; acts ≥ 3 s apart; keys only through `keys.sh`, after ≥ 6.5 s with no act. **Every drag:** the hover move first (off the source and back onto its centre in four steps over 0.4 s, then 1 s at rest); a region still WITH the cursor 0.6 s after arriving over each target; the release; a region still 0.3 s after it; for the rows that name one, a window still about 1 s later. Every point is read from a fresh still first; after any voice flip every point is re-read.

**Captures:** legs C, E, J under `App/Variorum/DerivedData/vx1232-b3-screens/batch4-b/` (leg A's folder by the coordinator's word; the walk plan named `vx1232-b4-screens/` — the GO decides); the K-rows under `App/Variorum/DerivedData/vx1232-b5-screens/` (batch 5's checklist). One recording per leg (`leg-C.mov`, `leg-E.mov`, `leg-J.mov`); K6, K6g and K6o each their own short recording.

**The dressing, as planned unless the GO says otherwise:**
- **Leg C:** "this week" ▸ Outline, "collapse all", "monday" clicked in the navigator (batch 2's W-T place). Each move put back with ⌥⌘Z through `keys.sh` after its after-still; C2's offer toast dismissed by its ✕, never its button.
- **Leg E:** window 1 "Shared name" ▸ Outline; window 2 by File ▸ New Window, holding a throwaway note typed into the Bookcase's quick entry as `E sink one. E sink two.` (two blocks). The windows set side by side through System Events (window 1 at 0,33 and window 2 at 864,33, each 864 × 1084), and window 1 set back to 229,155, 1270 × 840 after the leg; window 2 closed by its close button. Each row's effect is put back at once: a note minted by a drop → Delete Note… (to the Trash); words inserted into "E sink" → ⌘Z in window 2; a note added to a book → Remove from This Book. The "E sink" note itself is reported (left, or moved to the Trash at the leg's end).
- **Leg J:** ⌘K "Use Terminal Voice"; J1 = A1's hold (Shared name, the chapter holding five notes — garden, as leg A ran it — its 2nd card over its 4th), J2 = D2's hold (the Book Panel from a Shared name note in Write), J3 = B3's top hold (the navigator); each released over the gutter; ⌘K "Use Study Voice"; `J-restored`.
- **K1 / K1L / K1t (the empty lane):** if "this week" has no empty lane between two filled lanes, one is made by the fewest writes through the app's doors — the one-note lane's note moved out with Move to Lane ▸ and that lane moved up one place with its title line's Move Up (or a lane added with the settings sheet's "+ add lane" for a day no note wears) — and put back after K1t.
- **K2:** the dial picks SAVE on a gathering, so after K2 "this week"'s stored order reads created ↑ where it may have read manual (the same order on a gathering; the dial offers no manual row there). Said in the report with the face read before.
- **K6 / K6o:** new books "K6 empty" and "K6o empty", each with chapters "walk chapter" and "garden" (the navigator's "+ new chapter"); left as made, with the one note each press mints.
- **K6g:** a new gathering laned on two tags no live note wears. If New Gathering's tag picker cannot make a fresh tag, the two tags are made by a quick-entry note `{#k6g/one} {#k6g/two}` filed with ⌘⏎ and then moved to the Trash, so no live note wears them. If neither road works, K6g is reported NOT DRIVABLE.
- **K4 / K4t / K4o:** Settings opened from a surface with no editor focus (⌘, or the app menu's item); `words-guard <pid>` before every Settings capture; the Settings window captured by its own id; closed by its close button.
- **K5** is not drivable (the checklist says so); reported as such.

**What would stop the walk:** her app running or her hands at the machine (`guard.sh` exit 3 or 4 — final); a Variorum process of another path running at launch; a foreign window over a point; the quit Apple Event not landing on my pid — then `sample` for AppKit's drag loop and a second mouse-up (17y B2); if the app still does not quit, I stop and report rather than quit by bundle id (the morning's fallback, which needs her app proven absent and the orchestrator's word).

## THE ROWS

### Launch 1 — `vx1232-b3` (piece 2a: legs C, E, J)

| App | Zero instances before | Launch | pid | Quit (`quit-pid`: the quit Apple Event to the pid; bundle id and path checked) | Zero instances after |
|---|---|---|---|---|---|
| `vx1232-b3` 1.7 (15852) | 17:29:33 (no Variorum process of any path; her app not running; Ambient off; `guard.sh --author` OK; 0 `.ips`) | `open -n` 17:29:34 | 13154 | 17:45:59; gone 17:45:59.8 (her app proven absent first) | 17:46:00 (0 processes of any path, no Problem Reporter, 0 `.ips`) |

The first capture showed the Bookcase. There was no lock screen and no What's New sheet; the window was at 229,155, 1270 × 840 pt; the app read "Sync off (dev store)" and was signed out. Resume Sync was never pressed. The appearance stayed dark throughout.

**How each drag was made** (`drag.zsh`, L4a's shape):
- The guards came first: `guard.sh --author`, the activation, then the full guard at the hover point, the press point and every target, with no foreign window over any of them.
- The hover move came next: off the source to the named point, back onto the press point in four steps 100 ms apart, then 1 s at rest. The press (`dd:`) followed, then 4 and 8 pt toward the first target with 120 ms waits, then steps of at most 30 pt (at least 12) 40 ms apart.
- At each held target a REGION still was taken with the cursor 0.6 s after arriving. The release (`du:`) came at the last target, about 1.2 s after arriving, and a region still (no cursor) 0.3 s after the release. For the rows marked, a `walk-cap` window still (2×) came about 1 s later.
- A "gutter" release is a release over a point with no target.
- After every drag, `sample <pid>` was read for AppKit's drag loop (`_dragUntilMouseUp`). Every count was 0: no drag loop stayed open.
- All points are SCREEN points. "rel" is seconds after that leg's recorder launch.

**Leg E's two-window mode:** guard.sh's point check reads the pid's largest window only. So for leg E, guard.sh ran without a point (the author, frontmost and Space checks), and `winhit` then proved that each point lay inside one of the pid's windows.

**A machinery fact:** a `screencapture -v` recording owns a full-screen window at layer 1498 (owner `screencapture`). `vis-foreign` lists it as a foreign window over every point, so C1's first attempt stopped before any event (exit 9, 17:30:46 — nothing was posted). The helpers now ignore that one owner. Every other foreign window still stops the act.

### Leg C — "this week", a laned gathering (recording `leg-C.mov`: `screencapture -v -x -k -V420 -R229,155,1270,840`, launched 17:30:44.604, ends at its 420-s limit; load at launch 8.81 4.87 7.30)

*Dressing:* "this week" opened through ⌘K ("this week" ⏎). It was found in "as collected" order, with the lanes in this order: monday 5 · thursday 4 · wednesday 1 · tuesday 6 · friday 16 (35 notes). Every card was closed and monday's heading stood at the page's top. "collapse all" was pressed (842,282). The navigator's "monday" was not clicked, because monday already stood at the top. The proof still is `C-before-w0.png`. Monday's cards are all titled "2026-12-01" or "2026-12-13", so a move inside a lane can only be read by the counts.

| Row | Files | Gesture (screen points) | Times (wall · rel) | Load at the stills |
|---|---|---|---|---|
| C1 (R7) | `C-before-w0.png` · `C1-held.png` · `C1-after.png` · `C1-settled-w0.png` · `C1-undone-w0.png` | monday's 2nd card, centre 1081,474 (hover off to 701,474) → held over THURSDAY's 2nd card, middle 1081,869 → dropped there. Then ⌥⌘Z through `keys.sh` | press 17:31:08.551 (23.9) · arrived 17:31:12.8 · held still 17:31:13.5 · release 17:31:14.004 (29.4) · after 17:31:14.5 · ⌥⌘Z 17:31:31.8 (47.2) | 14.41 · 14.41 |
| C2 (R8) | `C2-held.png` · `C2-after.png` · `C2-settled-w0.png` (the offer toast "Turn into a book to arrange by hand? · Bind into a Book… · ✕" in it) | monday's 2nd card 1081,474 (hover off to 701,474) → held over monday's 4th card 1081,594 → dropped there | press 17:31:47.670 (63.1) · held 17:31:52.5 · release 17:31:52.864 (68.3) · after 17:31:53.4 | 18.43 · 18.32 |
| C2's toast — **the stray click (said plainly)** | `C2-strayclick-write.png` · `C2-back.png` | The ✕ was read from the settled still at 1143,890 and clicked at 17:32:06.988 (82.4), about 14 s after the drop. **The toast had already faded.** The click landed on thursday's 2nd card ("2026-12-01") and opened that note in Write. Nothing was typed; the caret stood in its empty text. Back with the toolbar's ← (482,206) at 17:32:27.6 (103.0); the gathering stood as before. The note now stands in the sidebar's Open list | — | — |
| C3 (R9) | `C3-held.png` · `C3-after.png` | monday's 2nd card 1081,474 (hover off to 701,474) → held over monday's OWN heading name 773,366 → released over the page's left gutter 699,474 | press 17:32:44.032 (119.4) · held 17:32:48.8 · release 17:32:53.410 (128.8) · after 17:32:54.0 | 18.99 · 18.99 |
| C4 (R14) | `C4-held.png` · `C4-after.png` · `C4-settled-w0.png` · `C4-undone-w0.png` | the navigator's monday 2nd note row 514,367 (hover off to 699,367) → held over the navigator's thursday 2nd note row 514,542 → dropped there. Then ⌥⌘Z | press 17:33:13.317 (148.7) · held 17:33:18.8 · release 17:33:18.870 (154.3) · after 17:33:19.5 · ⌥⌘Z 17:33:34.7 (170.1) | 28.68 · 28.68 |

What the settled and undone stills show (counts only, no reading):
- `C1-settled-w0`: monday 4, thursday 5; the note stands last under thursday. The receipt reads "Moved to thursday — added #week/thursday, removed #week/monday."
- `C1-undone-w0`: monday 5, thursday 4; the line reads "Undid: Move to Lane".
- `C4-settled-w0` and `C4-undone-w0`: the same pair for C4.

### Leg E — the String payloads across surfaces (recording `leg-E.mov`: `screencapture -v -x -k -V600 -R0,33,1728,1084`, launched 17:35:37.398, ended at its limit; load at launch 32.86 21.04 13.85)

*Dressing:*
- **Window 2** was made with File ▸ New Window (System Events, 17:34:00); it came up on the Bookcase.
- **The two windows were set side by side through System Events** at 17:34:12: window 1 (id 197036) at 0,33 and window 2 (id 197065) at 864,33, each 864 × 1084.
- **The throwaway note** was typed into window 2's Bookcase quick entry as `E sink one.` ⇧⏎ `E sink two.` (held shift: key down, key code 36, key up), then ⏎. It opened in Write in window 2: "2026-12-13", in no book, two blocks ("block 1/2"). Proof still: `E-windows-sink.png`.
- **Window 1** went to "Shared name" ▸ Outline through ⌘K after a click on its toolbar (740,95). Found: walk chapter 2 (both "2026-12-05", empty) · garden 5 (note B · note A · note D · note E · note C — not the order L4a's report left) · harbour 2 · Manual order.

Every region still in this leg covers both windows (0,33,1728,1084).

| Row | Files | Gesture (screen points) | Times (wall · rel) | Load at the stills |
|---|---|---|---|---|
| E1 (R26, W3) | `E1-held.png` · `E1-after.png` · `E1-library.png` · `E1-putback.png` | window 1: walk chapter's 1st card 647,293 (hover off to 267,293) → held over window 1's SIDEBAR in the gap between "Archived" and the "this note" panel, 113,383 → dropped there. Then window 1's sidebar "Library" (65,272) → `E1-library` | press 17:35:42.708 (5.3) · held 17:35:49.2 · release 17:35:49.416 (12.0) · after 17:35:50.4 · Library 17:36:11.5 (34.1) | 33.24 · 33.24 · 45.00 |
| E1 put back | `E1-putback.png` | `E1-library` shows a new note at the top of Notes, **"book-post:BA5EE6C9-4A30-450C-97AD-59719CFD6F03"**, edited 5:35 PM, and the sidebar's foot reads **"Imported 1 note."** Its row was right-clicked (452,662; 17:36:24.4, rel 47.0) and type-selected to "Delete Note" ⏎ (17:36:39.6, rel 62.2). The toast read "Note moved to the Trash — 30 days to put it back." | — | — |
| E2 (R26, T9) | `E2-before.png` · `E2-held.png` · `E2-after.png` · `E2-undone.png` | Window 1 went back to the book (← 254,85) and window 2 was put back in Write (its sidebar "Write", 900,440); window 2 had read **Takes** in `E1-held` (see the note below). Then window 1's walk chapter 1st card 647,292 (hover off to 267,292) → held over window 2's Write text, mid-word in "E sink one." at 1182,210 → dropped there | press 17:37:11.278 (93.9) · held 17:37:17.7 · release 17:37:18.000 (100.6) · after 17:37:18.9 | 30.70 · 30.16 |
| E2 put back | `E2-undone.png` | 0.7 s after the drop, window 2's text read **"E sink obook-post:BA5EE6C9-4A30-450C-97AD-59719CFD6F03ne."**, the inserted run selected, and the bar read "12w in note". Put back with ⌘Z through `keys.sh` (17:37:33.8, rel 116.4). `E2-undone`: "E sink one." / "E sink two.", 6w | — | — |
| E3 (R25, T1) | `E3-before-lenses.png` · `E3-held.png` · `E3-after.png` · `E3-settled-w0.png` (window 2) · `E3-settled-w1.png` (window 1) | Window 2 went to Lenses with ⌘4 (17:37:46.5, rel 129.1). Block 1's ⠿ was read from a full-resolution crop at 1110,305 (block 2's at 1110,348). The ⠿ 1110,305 (hover off to 1300,305) → held over window 1's walk chapter 1st card 649,292 → released there | press 17:38:14.545 (157.2) · held 17:38:20.3 · release 17:38:20.504 (163.1) · after 17:38:21.5 | 43.09 · 43.09 |
| E4 (T1) | `E4-held.png` · `E4-after.png` · `E4-settled-w0.png` (window 1) · `E4-settled-w1.png` (window 2) | Window 2 was put back in Lenses (its sidebar "Lenses", 905,529); `E3-held` shows it reading **Takes**. Then window 1's walk chapter 1st card 647,292 (hover off to 267,292) → held over window 2's Lenses slot 2 ("E sink two.", 1187,359) → released there | press 17:38:58.910 (201.5) · held 17:39:05.3 · release 17:39:05.633 (208.2) · after 17:39:06.4 | 44.35 · 44.35 |
| E5 (W3) | `E5-held.png` · `E5-after.png` · `E5-library.png` · `E5-putback.png` | Window 2's sidebar "Library" (928,271; 17:39:41.6). The Notes row **"V97"**, its middle at 1368,692 (hover off to 1000,692) → held over window 2's empty sidebar under its Open list, 974,742 → dropped there | press 17:40:01.639 (264.2) · held 17:40:13.7 (the still came 7.9 s after arriving — load 96) · release 17:40:13.781 (276.4) · after 17:40:15.1 · library 17:40:19.4 | **95.95** · 95.95 · 95.55 |
| E5 put back | `E5-putback.png` | `E5-library` shows a new note at the top of Notes, **"3C6029C7-3BFE-4666-9FFE-8FBC0D0C54FA"**, edited 5:40 PM; the foot reads "Imported 1 note." Right-clicked (1274,662; 17:40:30.7, rel 293.3) → "Delete Note" ⏎ (17:40:39.2, rel 301.8) → "Note moved to the Trash" | — | — |
| E6 (N6) | `E6-held.png` · `E6-after.png` · `E6-settled-w0.png` (window 2) · `E6-settled-w1.png` (window 1) · `E6-putback.png` | Window 1's sidebar "Bookcase" (73,242; 17:40:53.6). Window 2's Library row **"V97"** 1368,692 (hover off to 1000,692) → held over window 1's book row **"garden log"**, right of its name, at 400,280 → dropped there | press 17:41:10.340 (332.9) · held 17:41:20.9 · release 17:41:21.331 (343.9) · after 17:41:21.8 | 57.64 · 57.64 |
| E6 put back | `E6-putback.png` | `E6-after`: window 2's Library row now reads **V97 · owned by "garden log"**. Before the drop V97 wore no badge, and no membership sheet showed. Window 1 opened garden log (its row, 300,280): 3 notes, V97 last. V97's card was right-clicked (504,374; 17:41:46.4); the menu offers "Release from This Book" where a plain book offers Remove. It was type-selected ⏎ (17:42:00.6, rel 383.2) and the foot read **"Released from "garden log" — it's in the Pool now."** `E6-putback`: garden log 2 notes; V97's badge gone in window 2's Library | — | — |
| E7 (optional) | — | **NOT DRIVEN** (the claim's minutes went to leg J) | — | — |

**Window 2's mode row, as the stills show it (seen, not judged):**
- Window 2 read Write at 17:34:51 (`E-windows-sink.png`) and **Takes** in `E1-held` (17:35:49). Between those two moments the acts were: the click on window 1's toolbar, ⌘K "Shared name" ⏎ into window 1, and E1's drag inside window 1.
- It read Lenses at 17:37:47 (`E3-before-lenses.png`) and **Takes** in `E3-held` (17:38:20). The only act between those two was E3's press on the Lenses ⠿ and the drag.
- `E4-held` (window 2 in Lenses, held over its slot) shows window 2 drawing a DIFFERENT page while the card hovers: "Untitled · in no book", "Nothing here yet — make the first block here, or start writing.", "0w note". After the drop, `E4-settled-w1` shows the E sink note in Lenses again, intact.
- `E3-held` shows, on window 1's walk chapter 1st card, a line at the card's top, the plain arrow pointer, and no drag image or badge.

**Leg E's end:** window 2 was closed by its close button (AX, 17:42:15.8). Window 1 was set back to 229,155, 1270 × 840 (`winhit`: one window, 229 155 1270 840). The "E sink" note is left as made.

### Leg J — this run's lit faces in the Terminal voice (recording `leg-J.mov`: `screencapture -v -x -k -V480 -R229,155,1270,840`, launched 17:42:28.055, ended at its limit 17:50:28 after the app's quit; load at launch 33.62 42.28 27.77)

*The voice:* found in Study. **Switched to Terminal** by ⌘K "use terminal voice" ⏎, then ⌘K "Shared name" ⏎ (one `keys.sh` call, keys posted 17:42:29.6–17:42:35.7). `J-terminal-before.png` shows Terminal, Shared name at its top. **Restored to Study** by ⌘K "use study voice" ⏎ (keys posted 17:45:35–17:45:41.7). `J-restored.png` shows Study's face. The "walk chapter" of rows A1 and D2 is **garden**, as leg A ran it: walk chapter holds two notes.

| Row | Files | Gesture (Terminal's points) | Times (wall · rel) | Load |
|---|---|---|---|---|
| J1 = A1's hold | `J-terminal-before.png` · `J1-held.png` · `J1-after.png` | garden's 2nd card **note A** 1094,630 (hover off to 714,630) → held over garden's 4th card **note E**, middle 1094,766 → released over the page's left gutter 717,630 | press 17:42:54.157 (26.1) · held 17:42:59.1 · release 17:43:04.016 (36.0) · after 17:43:04.5 | 30.89 · 28.74 |
| J3 = B3's top hold | `J3-held.png` · `J3-after.png` | the navigator's **harbour** chapter row 508,587 (hover off to 717,587) → held over the navigator's garden 1st note row **note B** (garden's top half) 503,440 → released over the page's left gutter 717,500 | press 17:43:20.699 (52.6) · held 17:43:25.9 · release 17:43:30.152 (62.1) · after 17:43:30.8 | 25.63 · 25.42 |
| J2's dressing | `J2-before-panel.png` | Two clicks on note B's card's "open ↗" (1397,574 at 17:43:45.3 and 1394,574 at 17:43:56.1) lit the door's hover face and opened nothing. The card's title "note B" (806,574; 17:44:21.0) opened it in Write. The masthead's book icon (1223,242): the first click (17:44:34.2) lit its face only; the second (17:44:46.7) opened the Book Panel ("Shared name": walk chapter 2 · garden note B, A, D, E, C · harbour 2) | — | — |
| J2 = D2's hold | `J2-held.png` · `J2-after.png` | the panel's garden 3rd note row **note D** 1122,434 (hover off to 742,434) → held over the panel's **harbour** chapter row name 1127,512 → released over the editor's empty area at 520,555, inside note B's empty text pane. `J2-after` and `J-restored`: note B still empty, the panel's order unchanged | press 17:45:05.622 (157.6) · held 17:45:10.5 · release 17:45:17.237 (169.2) · after 17:45:18.1 | 29.33 · 28.98 |
| J-restored | `J-restored.png` | Study; note B in Write with the Book Panel open | 17:45:44.5 | 32.09 |

A line that stayed on screen: window 1's sidebar foot showed **"Imported 1 note."** over "Sync off (dev store)" from E1 to the quit. It is visible in every J still.

**The captures** (all under the ignored `App/Variorum/DerivedData/vx1232-b3-screens/batch4-b/`; none added to git):
- Leg C: `leg-C.mov` · `C-before-w0.png` · `C1-held` `C1-after` `C1-settled-w0` `C1-undone-w0` · `C2-held` `C2-after` `C2-settled-w0` `C2-strayclick-write` `C2-back` · `C3-held` `C3-after` · `C4-held` `C4-after` `C4-settled-w0` `C4-undone-w0`.
- Leg E: `leg-E.mov` · `E-windows-sink` · `E1-held` `E1-after` `E1-library` `E1-putback` · `E2-before` `E2-held` `E2-after` `E2-undone` · `E3-before-lenses` `E3-held` `E3-after` `E3-settled-w0` `E3-settled-w1` · `E4-held` `E4-after` `E4-settled-w0` `E4-settled-w1` · `E5-held` `E5-after` `E5-library` `E5-putback` · `E6-held` `E6-after` `E6-settled-w0` `E6-settled-w1` `E6-putback`.
- Leg J: `leg-J.mov` · `J-terminal-before` · `J1-held` `J1-after` · `J3-held` `J3-after` · `J2-before-panel` `J2-held` `J2-after` · `J-restored`.
- Which window each `-settled-w<n>` holds varies: `walk-cap` lists the front window first, and the rows above name it. The navigation stills used to find points stayed in the session's scratch, except those copied in above.

## WHAT WAS MADE OR CHANGED IN THE DEV STORE

- **this week:**
  - C1's and C4's moves were each undone by ⌥⌘Z: monday 5, thursday 4 in `C1-undone-w0` and `C4-undone-w0`. C2 and C3 moved nothing (their settled stills: monday 5, thursday 4).
  - Thursday's "2026-12-01" note was opened once in Write by C2's stray click. Nothing was typed; it now stands in the Open list.
  - The stored order was not touched ("as collected" on this tree).
- **A new note, "E sink one."** ("2026-12-13", two blocks "E sink one." / "E sink two.", in no book, the Pool): **left as made**. Its text is as typed: E2's insertion was undone by ⌘Z.
- **Two notes minted by drops and moved to the Trash:**
  - "book-post:BA5EE6C9-4A30-450C-97AD-59719CFD6F03" (E1, the sidebar's import).
  - "3C6029C7-3BFE-4666-9FFE-8FBC0D0C54FA" (E5, V97's row's text).
  - Both are Trash content now, restorable for 30 days.
- **V97:** E6 put it into garden log as an owned member. "Release from This Book" put it back in the Pool, bookless as before (no badge before or after). garden log holds its 2 notes, as found.
- **Shared name:** no order or chapter changed (the J rows released over gutters). note B was opened in Write once (Terminal, then Study) with its Book Panel shown; nothing was typed in it.
- **The voice:** Study → Terminal (17:42:3x) → **Study** (17:45:4x). The appearance (dark) was not touched.
- **Windows:** a second window was made and closed. The main window was set back to 229,155, 1270 × 840 before the quit.

## THE DEBUG DEFAULTS

After the quit, `defaults export io.lduarte.Variorum.debug` was diffed by key name against `~/.variorum/dec11-debug-defaults-pre-vx1232-sweep2a.plist`: **1394 keys before, 1396 after.**
- **Added (both DELETED at 17:46, the app not running):** `currentBlock.<id>` and `postMode.<id>`, one note id. Re-diffed: 1394 and 1394, none added, none removed.
- **Removed:** none.
- **Changed, LEFT as they are:** `IdleCommitSweepMark.Variorum-dev` · `openNotes.remembered.ids` · `openNotes.remembered.recency` · `variorum.backup.log` · `variorum.calmAsks.passphrase.<id>.launches`.

## WHAT THE K-ROWS' GO NEEDS (the next piece)

- **The order:** `vx1232-b5` first (K3, K3g, K1, K1L, K2, K6, K6g, K4 in Study; then one trip to Terminal for K1t, K3t, K3gt, K2t, K4t; Study restored), then `vx1232-b5-old` (K3o, K6o, K4o if minutes remain). Two launches, each quit by its own pid. Captures under `App/Variorum/DerivedData/vx1232-b5-screens/` (batch 5's checklist), unless the GO names another folder.
- **A fresh defaults export** taken just before the first launch, to diff against.
- **K1's empty lane is one write away:** "this week"'s lanes stand monday 5 · thursday 4 · wednesday 1 · tuesday 6 · friday 16. Moving wednesday's one note to another lane with Move to Lane ▸ leaves an empty lane between two filled lanes. It is put back by the reverse move after K1t.
- **K2 saves** "this week"'s order: the dial's pick saves on a gathering, as THE ORDER AND THE PLAN says above.
- **The quit ladder and the defaults duty** as in piece 2a. Minutes: about as many as this piece, two launches.

## GIT

This report is the only file this session changes; it is committed by path (`git commit <path>`), after a fetch and a check that the remote is not ahead.
