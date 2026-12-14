# VX-1232 BATCH 4 — THE LOOK, part C: the driver's report (A-1232-9; piece 2b, then assignment L4c)

*The driver's report for two pieces, each on its own GO. **Piece 2b:** batch 5's walk rows (K1, K1L, K1t, K2, K2t, K3, K3g, K3t, K3gt, K3o, K4, K4t, K4o, K6, K6g, K6o; K5 is not drivable) of `notes/plans/vx-1232/batch-5-small-ones.md`, THE WALK CHECKLIST, on `vx1232-b5` with the befores on `vx1232-b5-old` — the K-rows `batch-4-look-b.md` left for their own GO. **Piece 3 (L4c):** the drag sweep's legs F (Takes, Compare, Lenses, the editor), G (the sidebar and the Library), H (the Bookcase) and I (the Pool, Snippets, the Canvas, the other seams) of `notes/plans/vx-1232/batch-4-drag-sweep.md`, THE WALK PLAN — 26 rows on surfaces this run does not own, written down only, on `vx1232-b3`. The brief is `notes/plans/vx-1232-execution-plan.md`, "THE LOOKS FOR BATCHES 3 AND 4 — the drivers' brief". This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and judges.*

**Not done yet (said first):** PHASE 1 only — reading, the helpers compiled, the grants checked, the plan below. Nothing was launched, no pointer, key, System Events or screen-capture tool was run, and no stage claim is held by this session (a Wings stage gate was running at the time: its test host was the one Variorum process on the Mac). Piece 2b waits for its GO; piece 3 waits for its own.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Reading: CLAUDE.md and its loaded canon; the plan's ENVIRONMENT TRAPS, THE LOOK (the preparation rule, I-1232-1, the quit ladder), "BATCH 4 — LEG A, READ", "LEGS D AND B, READ", "LEGS C, E AND J, READ", A-1232-16, the drivers' brief (rows L4b and L4c); `batch-4-look-b.md` whole (its machinery notes and "WHAT THE K-ROWS' GO NEEDS"); batch 5's record (the members' sections, THE WALK CHECKLIST, the window's F2 and the VX-1196 revision); batch 4's record (THE INVENTORY's T&C, WINGS and NONE rows; THE WALK PLAN's shared rules and legs F, G, H, I); `batch-4-look-a.md` (the machinery facts); `Tools/WalkKit/README.md` (the build, the osascript recipe, the pitfalls, VisualWalk and the guard order, the 17y B2 and VX-179 facts) | DONE 17:57 |
| 2 | Helpers in the session's scratch (`l4bc/`), compiled fresh from their sources and each only PARSED (`zsh -n`) — THE HELPERS below | DONE 18:00 |
| 3 | The grants (checked, never prompted) | DONE 18:01 — `AX 1 SCREEN 1`; `AE:com.apple.systemevents notrunning` |
| 4 | The apps | DONE 17:59 — all three present, `io.lduarte.Variorum.debug` 1.7: `vx1232-b5` (15883, executable 16:17), `vx1232-b5-old` (15876, 15:34), `vx1232-b3` (15852, 08:18) |
| 5 | READY to the orchestrator | DONE (this commit) |
| 6 | Piece 2b's GO and claim line | WAITS |
| 7 | Piece 2b, launch 1, `vx1232-b5` | WAITS |
| 8 | Piece 2b, launch 2, `vx1232-b5-old` | WAITS |
| 9 | Piece 2b's quit, defaults duty, SEAM-STOP | WAITS |
| 10 | Piece 3's GO and claim line | WAITS |
| 11 | Piece 3, `vx1232-b3`: legs F, G, H, I | WAITS |
| 12 | Piece 3's quit, defaults duty, DONE | WAITS |

## THE GRANTS

Checked at 18:01 with the compiled `vis-tcc com.apple.systemevents` (checks only, `askUserIfNeeded: false`, under a 20-s alarm): **`AX 1 SCREEN 1`**, `AE:com.apple.systemevents notrunning` (System Events not running; every earlier look read it `granted` once running). The dev app's quit event was NOT asked (that question hung for 2 min 16 s in L4a's check). At the same moment: one Variorum process, another effort's test host (`~/dev/variorum-vx-1086-pin2/…/DerivedData/gate-mac/…` — Wings' stage gate); her app not running; Ambient not running. `variorum.whatsNew.lastVersion` reads `1.7` (all three apps are 1.7, so no What's New sheet is expected).

## THE HELPERS (the session's scratch `l4bc/`; nothing here is tracked)

- **Compiled from the repo's sources:** `walk-cap` (`Tools/WalkKit/capture-windows.swift`), `walk-scroll` (`scroll.swift`), `words-guard` (`words-guard.swift`), `vis-tcc`, `vis-foreign`, `vis-win` (`Tools/VisualWalk/helpers/`).
- **Compiled from the earlier drivers' sources, each read whole:** `quit-pid` (the quit Apple Event to ONE pid after the bundle-id check — `io.lduarte.Variorum.debug` — and a path not under `/Applications`); `winhit`, `screens`, `movdur` (read-only window list, display frames, movie durations); `now` (the wall clock, a perl one-liner) and `keydiff.py` (defaults key names only) copied.
- **New, read-only:** `ownerat <x> <y>` — the topmost on-screen normal window at a point (pid, owner, id, frame); `pidwin <pid> [x y]` — the pid's windows at any layer (a popover's window may stand above layer 0).
- **Scripts (L4b's, re-pointed at `l4bc/`, then changed as said):** `drag.zsh` (one guarded drag through held targets — the hover move, a region still WITH the cursor at each held target, the release, the after still, the optional settled window still; **added:** at every point the topmost normal window must be the pid's (`ownerat`), `MULTIWIN=any` takes a point in any of the pid's windows (the strip's ⋯ popover), guard.sh's own exit (3, 4) is passed up unchanged, and `sample` is read for AppKit's drag loop after every release); `click.zsh` (left, right, double-click or a move; the same added checks); `keys.zsh` (`keys.sh` after ≥ 6.5 s with no act); `scroll.zsh`; `cap.zsh` (a region still, or one window by id); `rec.zsh` (a region recording in its own session); `launch.zsh` (only with NO Variorum process of any path, her app absent, Ambient down, `guard.sh --author` passing); `quit.zsh` (the per-pid quit, 30 s, zero instances, Problem Reporter, `.ips` against the launch's baseline). **New:** `fdrag.zsh` — `drag.zsh` with the SOURCE in a Finder window (rows H7 and I3: the press point's topmost normal window must be Finder's; every target checked as `drag.zsh` checks it); `quitladder.zsh` — THE LOOK's ladder after a timed-out quit: a second mouse-up only if `sample` shows the drag loop, the per-pid quit again, and the bundle-id quit only when asked AND all three conditions hold (exactly one Variorum process, its path this tree's product, nothing matching `/Applications/[V]ariorum.app/Contents/MacOS`) — otherwise it stops.
- **The parse fact again:** `zsh -n` on `launch.zsh` and `quit.zsh` printed `no such file or directory: /ips-baseline` (a top-level `$(<…)` resolved at parse time against an unset variable); nothing was written (`/ips-baseline` does not exist) and nothing ran (the process list after it: the one Wings test host only).

## THE ORDER AND THE PLAN

**Shared by both pieces (THE LOOK):** zero Variorum instances by path before each launch and after each quit; her app not running; Ambient down; no foreign window above the normal level; `uptime`. The app stays signed out; Resume Sync is never pressed; no Castle or posture change; a What's New sheet is dismissed if it shows; never an `mcp__variorum__*` call. Every act: `guard.sh --author` first, then the activation, then the full guard at every point, the topmost window the app's, no foreign window over it; acts ≥ 3 s apart; keys only through `keys.sh`, after ≥ 6.5 s with no act; a hover before every press (off the source and back onto its centre in four steps over 0.4 s, 1 s at rest — the traced fact that a synthetic press with no movement begins no drag). Every point is read from the LATEST capture; sheets, popovers, the tag picker and menus are their own windows (`walk-cap` and `pidwin` list them); two first clicks on a SwiftUI door may only light its hover face (read the still, click again). The recorder's own full-screen window (owner `screencapture`) is skipped by the foreign-window check; every other foreign window stops the act. `words-guard <pid>` before any capture that could include Settings. The defaults: diffed after the last quit of each piece against the export the GO names, every key the walk ADDED deleted (the app not running), what changed listed.

### Piece 2b — the K-rows (two launches)

Captures under `App/Variorum/DerivedData/vx1232-b5-screens/` (made at the GO), named for the rows. Faces are window stills (`walk-cap`, 2×); a right-click menu or the dial's menu is a REGION still (a menu is its own window, which a window still does not take); Settings is captured by its own window id after `words-guard`; K6, K6g and K6o each get their own short region recording (`-V8`: about 1.5 s before the press, the press, the rest after), the press's second inside it written down.

**Launch 1 — `vx1232-b5` (FIXED).** The order puts K1's one write and its undo next to each other, with nothing in between that the ⌥⌘Z stack holds:
1. **K3** — ⌘K "Shared name" ⏎, Outline, at the top: `K3.png` (the title, the controls row, "walk chapter" and its first card, garden's heading).
2. **K3g** — ⌘K "this week" ⏎, Outline, "collapse all", at the top: `K3g.png`.
3. **K1's dressing — the empty lane (one write):** "this week" stands monday 5 · thursday 4 · wednesday 1 · tuesday 6 · friday 16. Wednesday's one note: right-click its title → Move to Lane ▸ thursday (type-select through `keys.sh`), a still of the receipt; wednesday is then EMPTY between thursday (5) and tuesday (6). The note's title and card are read and written down first.
4. **K1** (a) right-click in the blank band UNDER wednesday's heading, still `K1a.png` (region, with the cursor), Esc; (b) right-click in the 28-pt band ABOVE a filled lane's name with a filled lane over it — above thursday's name, under monday's last card, not on a card (above tuesday's would be wednesday's room, row (a)'s kind), `K1b.png`, Esc; (c) right-click ON a lane's name line, `K1c.png`, Esc.
5. **K1L** — the mode row's List: right-click the gap under wednesday's heading row, `K1L-gap.png`, Esc; right-click wednesday's heading row, `K1L-heading.png`, Esc. Back to Outline.
6. **⌘K "use terminal voice" ⏎.** **K1t** — K1 (a) and (c) in Terminal: `K1t-a.png`, `K1t-c.png`.
7. **K1's put-back: ⌥⌘Z** through `keys.sh`; the receipt must read "Undid: Move to Lane" and the lanes monday 5 · thursday 4 · wednesday 1 · tuesday 6 · friday 16 again (`K1-undone.png`). If the receipt names anything else, ⇧⌥⌘Z at once and the reverse Move to Lane ▸ wednesday on the note written down in step 3.
8. **K3gt** (this week at the top, Terminal), **K3t** (Shared name at the top), **K2t** (this week: the dial's face `K2t-face.png`; the dial opened, `K2t-menu.png`; Esc — nothing chosen), **K4t** (Settings ▸ General ▸ the palette row: `words-guard`, the Settings window by id, `K4t.png`; closed by its close button).
9. **⌘K "use study voice" ⏎**; a still proving Study (`K-restored-study.png`).
10. **K2** — this week's dial: `K2-face.png`; opened, `K2-menu.png`; "Created ↓" chosen, the bottom bar's receipt within 2 s, `K2-down.png`; opened again, "Created ↑" chosen, `K2-up.png`. *The dial's pick SAVES on a gathering: after K2 "this week"'s stored order reads created ↑ where it read manual — the same order on this tree, whose gathering menu offers no manual row (see the K2 offer below).*
11. **K6** — the Bookcase's "+ New Book": a book **"K6 empty"**; its navigator's "+ new chapter" twice, named **"walk chapter"** and **"garden"**; Outline at the top; `K6-before.png`; the recording `K6.mov` started, walk chapter's "+ new note" pressed inside it; `K6-after.png`. Left as made, with the one note the press mints.
12. **K6g** — two tags no live note wears: a quick-entry note `{#k6g/one} {#k6g/two}` filed with ⌘⏎ (the capture microsyntax makes the two tags), then that note moved to the Trash (its row's Delete Note), so no live note wears them; New Gathering (the Bookcase's "Create Gathering…" door): name **"K6g lanes"**, the two tags picked by row clicks in the picker (the typing road was unavailable in batch 3's look), "a lane for each tag" ON, Create; at the gathering's top, `K6g-before.png`; `K6g.mov` started, the first lane's "+" pressed inside it; `K6g-after.png`. If the picker does not list the two tags, or the gathering cannot be made, K6g is reported NOT DRIVABLE with the still that shows why. Left as made (the gathering, the trashed note, the one note the press mints).
13. **K4** — Settings ▸ General ▸ the palette row in Study: `words-guard`, `K4.png` by window id, closed.
14. The quit by pid (THE LOOK's ladder if it does not land).

**Launch 2 — `vx1232-b5-old` (OLD, the befores), Study throughout:** **K3o** — Shared name at the top, `K3o.png`; **K6o** — a new book **"K6o empty"** with "walk chapter" and "garden", `K6o-before.png`, `K6o.mov` around walk chapter's "+ new note", `K6o-after.png` (left as made); **K4o** (optional) — Settings ▸ General ▸ the palette row, `K4o.png`. Then the quit by pid, the defaults diff, SEAM-STOP.

**K2 — RULED by the orchestrator (18:05): LEAVE IT and report.** K2's two picks leave "this week" stored as created ↑ (it was stored manual). On a gathering that is the same order — a gathering holds no positions, and the fixed tree reads a stored manual as created ↑ (`BookOrderChoices.effective`) — so the fixed dial's face reads "Created ↑ ▾" either way and nothing on the page moves. No store write is taken through the OLD app's dial to restore the stored spelling (the old tree shows faces; it does not write). The changed stored value is reported under WHAT WAS MADE OR CHANGED, for the orchestrator's closeout note to her bundle.

**K5** is not drivable (the checklist says so: the face shows only on a store failure no door can cause; `RawErrorWordsTests` is its evidence).

### Piece 3 — legs F, G, H, I on `vx1232-b3` (written down only; one launch)

Captures under `App/Variorum/DerivedData/vx1232-b3-screens/batch4-c/` (made at the GO), named `<row>-<state>.png` as the walk plan names them; one recording per leg (`leg-F.mov`, `leg-G.mov`, `leg-H.mov`, `leg-I.mov`; a `-2` part if a leg outruns its limit). Held stills are REGION stills with the cursor (the line, the drag image and the pointer's badge show only there). Every change is put back exactly as its row says, and the report says how.

- **Leg F — the dressing:** a throwaway note **"F board"** typed into the Bookcase's quick entry as `F one.` ⇧⏎ `F two.` ⇧⏎ `F three.` ⇧⏎ `F four.` (shift held as a hand holds it) then ⏎ — four blocks, opened in Write; block 2 given two more takes through its block ▾ menu's new-take door (its words read from a still first), a word typed in each; Settings ▸ Editor ▸ "Show the block drag handle on hover (Write)" turned ON (`words-guard` before the Settings still; its state before is written down, and it is turned back to that state at the leg's end); a saved version through ⌘K "Save a Version". Rows F1 (Write's ⠿: held between blocks 3 and 4, over block 1's own top edge, dropped between 3 and 4; ⌥⌘Z) · F2 (a word double-clicked in block 1, dragged into block 3; ⌘Z) · F3 (a snippet from the note's side panel held over block 3's text, dropped; ⌥⌘Z — if no snippet exists, one is made through the Snippets area's own editor and reported) · F4 (Lenses, ⌘4: block 1's ⠿ over block 3's slot, its own slot, the end zone, dropped there; ⌥⌘Z) · F5 (Compare, ⌘5, the saved version beside: block 1's ⠿ over block 3 in its own column, then over the version's column, dropped there — the refusal) · F6 (Takes, ⌘2, the fan style set to slot split — its state before written down and restored after; block 2's height handle up 60 pt, held, released; a double-click restores) · F7 (Write, the side panel's seam 60 pt, held, released; dragged back) · F8 (block 2's block ▾ ▸ Divide choosing takes…; a take card's ✂ along its prose, held, released; Cancel). "F board" and its saved version are left as made (dev-store content), each move on it put back.
- **Leg G:** G1 (the 1st Open row held over the 3rd row's LOWER half, over its own row, dropped on the 3rd's lower half; dragged back) · G2 (the sidebar's seam 40 pt, held, released; dragged back) · **G3 NOT DRIVABLE** (no MCP client in the Debug app's session) · G4 (Library ▸ List: a note row held over the Open list's rows, over Starred, over the Library's own rows, released over the Library's gutter).
- **Leg H (the Bookcase):** the strip read first; if it holds one shelf, a shelf **"b4 shelf"** made through the strip's own "+ shelf" door and one book moved there through its row menu ▸ Move to Shelf (both put back at the leg's end: the book returned to its shelf, "b4 shelf" deleted — or left and reported if its delete would touch a book); the order a–z (its state before written down and restored). H1 (a book onto the OTHER shelf's chip, dropped; dragged back) · H2 (a book onto its OWN shelf's chip, released over the board's gutter) · H3 (an unstarred book onto "starred", dropped, unstarred after through its menu; a starred book held over "starred", released over the gutter) · H4 (All: a book onto another shelf's section header, dropped; dragged back) · H5 (the 1st shelf chip over the 3rd, the chip right after it, itself; dropped on the 3rd; dragged back) · H6 (the ⋯ panel: a row onto another row, dropped; put back — the panel is a popover: `MULTIWIN=any`).
- **Leg I:** I1 (a Pool row held over the sidebar's lists, released over the Pool's gutter) · I2 (a Snippets card held over the Snippets list, released over the gutter) · I4, I6, I5 in that order (F board's Canvas, ⌘7, the bank open: a bank card placed on the board; the placed card's ◢ resized 40 pt; the placed card dragged back onto the open bank — which also puts I4 and I6 back) · I7 (one held still each: the pane divider of an Open Beside — closed after —, Read's contents column seam (⌘3, its outline shown), the Blocks workbench's seam (⌘6), the Canvas tray's seam; each dragged back).
- **The Finder rows last, together: H7 and I3.** A scratch folder `b4-finder` holding one file `b4-import.md` (one line, `b4 import line`) in the session's scratch; the dev window moved to 0,155 (same size) through System Events and a Finder window on that folder opened (`open <folder>`) and set beside it at about 1290,155 (by System Events on the Finder process — no Finder scripting grant is asked). H7: the file held over the Bookcase board, dropped (a Pool note "b4-import"; ⌥⌘Z); the same file held over the sidebar, released over the Finder window (`FINDERREL=1` — a drop onto its own folder moves nothing). I3: the file held over the Snippets area's dashed "drop" zone, dropped (a scrap; deleted with its menu). Then the Finder window closed by its close button, and the dev window set back to 229,155, 1270 × 840.
- **If the claim's minutes run short:** the walk plan's order of worth is F, G, then H, I; the report names every row not driven.

## WHAT WOULD STOP A WALK

- `guard.sh` exit 3 (her app running) or 4 (someone at the machine) — final, never retried around.
- A Variorum process of any path at a launch (`launch.zsh` refuses — e.g. another effort's test host still running), or one appearing beside mine.
- A foreign window over a point (`vis-foreign`), or another app's normal window on top at a point (`ownerat`) — the act stops before any event.
- An app that will not quit by the ladder: the per-pid quit; then, if `sample` shows the drag loop, a second mouse-up and the per-pid quit again; the bundle-id quit only when exactly one Variorum process runs, it is this tree's, and the installed app is absent — any of the three failing stops the walk and it is reported.
- A consent prompt or any system dialog on screen: the author's to answer; the walk stops.
- A grant read false at the GO (Accessibility or Screen Recording): the look is HELD.

## THE ROWS

*(Filled in on each GO.)*

## WHAT WAS MADE OR CHANGED IN THE DEV STORE

*(Filled in on each GO.)*

## THE DEBUG DEFAULTS

*(Filled in after each piece's last quit.)*

## GIT

This report is the only file this session changes; it is committed by path (`git commit <path>`), after a fetch and a check that the remote is not ahead.
