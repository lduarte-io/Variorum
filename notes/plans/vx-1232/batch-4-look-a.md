# VX-1232 BATCH 4 — THE LOOK, part A: the driver's report (A-1232-9, assignment L4a)

*The driver's report for the first half of batch 4's drag sweep on this run's surfaces: legs A (the book page), D (the Book Panel) and B (the navigator and its seams) of `notes/plans/vx-1232/batch-4-drag-sweep.md`, THE WALK PLAN. The brief is `notes/plans/vx-1232-execution-plan.md`, "THE LOOKS FOR BATCHES 3 AND 4 — the drivers' brief", row L4a. This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and judges.*

**Not done yet (said first):** legs D and B are NOT driven yet — the coordinator stopped the look at the seam after leg A (its message: finish the leg, quit, push, stop; a fresh GO for the remaining legs follows). Leg A is driven whole, A6 included. The machine was NOT quiet: load 136–199 for A1–A5 (batch 5's builds), 29 by A6; every load is written below. The captures are in the coordinator's folder, `App/Variorum/DerivedData/vx1232-b3-screens/batch4-a/` (the GO's instruction; the walk plan named `vx1232-b4-screens/`).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Reading: CLAUDE.md and its loaded canon; the plan's ENVIRONMENT TRAPS, THE LOOK, "BATCH 2 — THE LOOK, READ", the drivers' brief (row L4a), A-1232-16, INCIDENT I-1232-1; batch 4's record (THE INVENTORY, THE WALK PLAN — legs A, D, B with their dressing, gestures and capture names); `notes/plans/vx-1232/batch-3-look.md` (THE REMAINDER's machinery facts); batch 2's and batch 1's look reports (the recorder line, the drag shape, the quit by pid); `Tools/WalkKit/README.md` (the build, the osascript recipe, the pitfalls, VisualWalk, the 17y B2 and VX-179 facts) | DONE 15:26 |
| 2 | Helpers in the session's scratch: `walk-cap`, `walk-scroll`, `words-guard`, `vis-tcc`, `vis-foreign`, `vis-win` compiled from `Tools/`; this session's own `l4drag.zsh` (one guarded drag through one or more held targets: the hover move, a region still WITH the cursor at each held target, the release, the after still, an optional settled window still), `l4click.zsh`, `l4keys.zsh` (keys.sh after ≥ 6.5 s with no act of the kit), `l4cap.zsh`, `l4rec.zsh` — each only PARSED (`zsh -n`), never executed; the earlier drivers' `now` and `quit-pid` (source read) reused; the guard's Space helper `Tools/WalkKit/wl2` present | DONE 15:25 |
| 3 | The grants (checked, never prompted) | DONE 15:20 — `AX 1 SCREEN 1`; System Events' Automation grant `granted`. See THE GRANTS for a check that hung |
| 4 | The app | DONE — `App/Variorum/DerivedData/vx1232-b3/Build/Products/Debug/Variorum.app` present: `io.lduarte.Variorum.debug` 1.7 (15852), executable written 08:18 (batch 3's tree at `cf0c29a35`) |
| 5 | READY to the orchestrator | DONE (this commit) |
| 6 | The GO and the claim line | DONE — claim `vx-1232`, held by the coordinator from 16:07:42 (50 minutes); the look ran 16:08:15–16:19:59 and stopped at the seam on the coordinator's word |
| 7 | The dressing (Shared name, Manual order; the note titles below) | DONE 16:09–16:11:45 — garden's five notes titled note A … note E |
| 8 | Leg A — A1–A5 (A6 optional) | DONE 16:12:09–16:19:45, A6 included; every moved note and chapter put back |
| 9 | Leg D — D1–D6 | PENDING — after the coordinator's fresh GO |
| 10 | Leg B — B1–B7 | PENDING — after the coordinator's fresh GO |
| 11 | The app quit by pid, zero instances; the defaults diff; this report committed by path and pushed | SEAM after leg A: quit 16:19:56 by pid, zero instances 16:19:59, no Problem Reporter, no new `.ips`; the defaults diffed (below); this commit |

## THE GRANTS

Checked at 15:20, before any GO, with the compiled `vis-tcc` (checks only, `askUserIfNeeded: false`): **`AX 1 SCREEN 1`**, and `AE:com.apple.systemevents granted`.

**A check that hung (said plainly):** the same `vis-tcc` call also asked about the one event the walk sends the dev app (`io.lduarte.Variorum.debug@quit`). That question did not return for 2 min 16 s. At that moment another effort's Debug instance was running (Wings' walk under its own stage claim `vx-1086`, claimed 15:18:29: the app from `~/dev/variorum-vx-1086-pin2/…/pin-b4/…`, pid 47268). The call is a permission query: it sends no Apple Event, posts no pointer or key event and shows no prompt. I ended it with `kill -TERM` to its own pid (49506, my command's child) at 15:22:46. The quit question is not asked again; the walk's quit is batch 2's `quit-pid` (`NSRunningApplication.terminate()` after the bundle id and path checks), which worked on this Mac in every earlier look.

## THE ORDER AND THE PLAN FOR THE WINDOW

- **Before the first launch:** zero Variorum instances by path; her app not running (`guard.sh --author`); Ambient not running; no foreign window above the normal level (`vis-foreign`); `uptime`; `defaults export io.lduarte.Variorum.debug -` diffed later against the export the GO names. The appearance is `dark` (read 15:26) and is not changed.
- **The launch:** `open -n` on the app above; the pid by path; the window's rect from `vis-win`; a What's New sheet dismissed if it shows. The app stays signed out; Resume Sync is never pressed; no Castle or posture change; no `mcp__variorum__*` call.
- **Every act:** `guard.sh --author` first, then the activation, then the full guard at every point (built into the helpers); acts ≥ 3 s apart, keys only through `keys.sh` and only after ≥ 6.5 s with no act (batch 3's machinery fact).
- **Every drag:** the hover move first (off the source and back onto its centre in four steps over 0.4 s, then 1 s at rest); a region still WITH the cursor 0.6 s after arriving over each target; the release; a region still 0.3 s after it; for the rows the plan names, a window still about 1 s later (`…-settled-w0.png`).
- **Recordings:** one per leg (`leg-A.mov`, `leg-D.mov`, `leg-B.mov`; a `-2` part if a leg outruns its limit), `screencapture -v -x -k -V<limit> -R<window rect>` in its own session, started before the leg's first drag.
- **Captures:** only under the ignored `App/Variorum/DerivedData/vx1232-b4-screens/`, named as the walk plan names them.
- **The dressing, as I mean to do it unless the GO says otherwise:**
  1. "Shared name" in Manual order. Batch 2's look left it walk chapter 2 · garden 5 · harbour 2. The rows' "walk chapter" needs four or more notes (A1, D1, B1 hold the 2nd over the 4th), so the rows run in the chapter that holds five, and the report names it.
  2. Every note in that chapter shows the same kind of title (the dates "2026-12-05" and "2026-12-13"), so a move inside the chapter could not be read on a still. Before the first drag I give that chapter's notes distinct titles **"note A" … "note E"** in their order, each set in Write's title field by a paste (`pbcopy`, ⌘V through `keys.sh`, ⏎), with a still proving the focus before every paste. Titles only: no order, chapter or text changes. This is said here so the orchestrator can stop it with the GO.
- **Put back:** each row's moved content per the walk plan (Move to Chapter ▸ for the unfiled drops, a drag or the row menu for a chapter moved). What could not be put back is listed under WHAT WAS MADE OR CHANGED.

## THE ROWS

### Launch 1 (legs A; the seam after it)

| App | Zero instances before | Launch | pid | Quit (`quit-pid`: the quit Apple Event to the pid, bundle id and path checked) | Zero instances after |
|---|---|---|---|---|---|
| `vx1232-b3` 1.7 (15852) | 16:08:15 (no Variorum process of any path; her app not running; Ambient off; no foreign window above the normal level) | `open -n` 16:08:20 | 77976 | 16:19:56 | 16:19:59 |

The first capture (16:08:30) showed the Bookcase, not a lock screen; no What's New sheet; the window at 229,155, 1270 × 840 pt; "Sync off (dev store)", signed out. Resume Sync was never pressed. The voice (Study) and the appearance (dark) were not touched.

**How each drag was made** (`l4drag.zsh`): the guards; the hover move (off the source to the named point, back onto the press point in four steps 100 ms apart, 1 s at rest); the press (`dd:`); 4 then 8 pt toward the first target, 120 ms apart; then steps of at most 30 pt, at least 12, 40 ms apart, to each target; at each held target a REGION still with the cursor (`screencapture -x -C -R229,155,1270,840`) 0.6 s after arriving (under this load the still itself took up to about 4 s — the times below are the still's); the release (`du:`) at the last target; a region still 0.3 s later (`…-after.png`, no cursor); for the rows marked, a window still about 1 s later (`…-settled-w0.png`, `walk-cap`, 2×). A "pass" point is a point the pointer went through with no wait and no still. All points are SCREEN points.

### The dressing (16:09:04–16:11:45)

"Shared name" was found in Manual order: walk chapter 2 notes (both "2026-12-05", empty) · garden 5 (three "2026-12-05", "2026-12-13" with the text "garden one", an empty "2026-12-13") · harbour 2 ("2026-12-13" with "harbour one", an empty "2026-12-13"). Walk chapter holds two, so the rows' "walk chapter" (the chapter whose 2nd note is held over its 4th) is **garden**. Each of garden's five notes was opened in Write ("open ↗" on its card), its title field clicked (696,247; a still proved the focus in the field before the first paste), and the title pasted: `pbcopy`, then `keys.sh` ⌘A · ⌘V · ⏎, after at least 6.5 s with no act; then the toolbar's ← (482,206). **garden now reads note A · note B · note C · note D ("garden one") · note E.** Only titles changed. Proof still: `A1-before-w0.png` (the page and the navigator after the dressing).

### Leg A — the book page (recording `leg-A.mov`: `screencapture -v -x -k -V540 -R229,155,1270,840`, launched 16:12:09.221, ended at its 540-s limit, 16:21:09; the file 540.015 s, 15,373 frames, H.264 2540 × 1680, avg ≈ 28.5 fps, readable; load at its launch 136.58 62.81 36.60, at its end 41.69 72.19 63.73)

| Row | Files | Gesture (screen points) | Times (wall · rel to the recorder's launch) | Load at the stills |
|---|---|---|---|---|
| A1 (R1) | `A1-before-w0.png` · `A1-held.png` · `A1-after.png` · `A1-settled-w0.png` | the page at its top, every card closed. garden's 2nd card **note B**, centre 1081,661 (hover off to 701,661) → held over garden's 4th card **note D**, middle 1081,795 → dropped there | press 16:12:16.1 (6.9) · arrived 16:12:20.1 · held still 16:12:21.3 · release 16:12:21.4 (12.1) · after still 16:12:27.0 (5.7 s late — load) | 143.6 · 152.4 |
| A2 (R1 no-op) | `A2-held-own.png` · `A2-held-next.png` · `A2-after.png` | garden's 2nd card (now **note C**) 1081,661 (hover off to 701,661) → pass 1081,691 (30 pt off) → held over its OWN card 1081,661 → held over the card right after it (**note B**) 1081,721 → released over the page's left gutter 695,661. The "already first in the next chapter" hold was skipped: note C is not first in harbour | press 16:12:56.6 (47.4) · own still 16:13:04.9 · next still 16:13:10.9 · release 16:13:15.6 (66.4) · after 16:13:16.4 | 114.4 · 112.1 · 114.8 |
| A3 (R12) | `A3-before-w0.png` · `A3-held-top.png` · `A3-held-bottom.png` · `A3-after.png` · `A3-settled-w0.png` | the page scrolled (`walk-scroll 1100 600 7`, then `-5`, then `2`) so garden's cards and harbour's heading stand on the page together (walk chapter's 1st card then sits under the toolbar, so garden — the rows' "walk chapter" — is the chapter held over). **harbour's heading, pressed on its NAME 786,747** (hover off to 701,747) → held over garden's 1st card (top half, **note A**) 1081,401 → held over garden's last card (bottom half, **note E**) 1081,669 → dropped there | press 16:15:11.3 (182.1) · top still 16:15:16.9 · bottom still 16:15:21.4 · release 16:15:21.5 (192.3) · after 16:15:23.2 | 197.0 · 197.0 · 199.1 |
| A4 (R11 no-op) | `A4-held-own.png` · `A4-held-next.png` · `A4-after.png` | the same scroll. **garden's heading name 781,353** (hover off to 701,353) → pass 781,383 (30 pt off) → held over its OWN name 781,353 → held over the heading right after it (harbour's name 786,747) → released over the left gutter 695,600 | press 16:15:48.5 (219.3) · own still 16:15:57.1 · next still 16:16:04.6 · release 16:16:08.8 (239.6) · after 16:16:10.1 | 176.3 · 175.8 · 174.1 |
| A5a (R13) | `A5-before-w0.png` · `A5a-held.png` · `A5a-after.png` · `A5a-settled-w0.png` | the page scrolled to its end (`walk-scroll 1100 600 15`): the zone between harbour's last card (foot ≈ y 813) and "+ new note in this book" (y 899). Walk chapter's heading is off the page there, so **the navigator's "walk chapter" row 520,315** (the plan's alternative; hover off to 640,315) → held over the zone 1081,845 → dropped there | press 16:16:59.7 (290.4) · held still 16:17:08.2 · release 16:17:08.4 (299.2) · after 16:17:09.3 | 138.4 · 138.4 |
| A5a put back | `A5a-putback-held.png` · `A5a-putback-after.png` · `A5a-putback-settled-w0.png` | walk chapter had landed last; put back by a drag: the navigator's "walk chapter" row, now 520,589 (hover off to 640,589) → held over the navigator's "garden" row 510,315 → dropped; the settled still shows walk chapter · garden · harbour again | press 16:17:37.2 (328.0) · held 16:17:43.4 · release 16:17:43.5 · after 16:17:47.2 | 119.8 · 117.0 |
| A5b (R3) | `A5b-held.png` · `A5b-after.png` · `A5b-settled-w0.png` | the page at its end with garden at the top. garden's 1st card **note A** 1081,309 (hover off to 701,309) → held over the zone 1081,848 → dropped there | press 16:18:02.2 (353.0) · held 16:18:08.5 · release 16:18:08.9 (359.7) · after 16:18:09.4 | 91.3 · 91.3 |
| A5b put back | `A5b-putback-w0.png` | note A had become "unfiled" (its own heading at the page's end, and in the navigator). Put back: right-click on its card 1080,851 (16:18:23.3), then `keys.sh` type-select "move to chapter" · → · "garden" · ⏎ (16:18:36.2). The still shows garden reading note A · note C · note B · note D · note E, no unfiled | — | — |
| A6 (R1, stamp order) | `A6-before-w0.png` (Created ↑ chosen: garden reads note C · note B · note A · note D · note E) · `A6-held.png` · `A6-after.png` (with the toast) · `A6-settled-w0.png` · `A6-restored-w0.png` | the navigator's order dial "Manual order ▾" 607,286 → its menu → `keys.sh` type-select "created" · ⏎ (Created ↑; never "Save as this book's order"). garden's 2nd card **note B** 1081,368 (hover off to 701,368) → held over its 4th **note D** 1081,501 → dropped. Then "Back to manual order" (593,323) in the navigator: Manual order again, garden note A · note C · note B · note D · note E | press 16:19:26.1 (436.9) · held 16:19:30.8 · release 16:19:31.3 (442.1) · after 16:19:31.7 · back to manual 16:19:42.5 | 28.7 · 28.7 |

Navigation stills used to find the points went to the session's scratch and are not kept (except those copied in above as `…-before-w0.png` and the put-back stills).

## WHAT WAS MADE OR CHANGED IN THE DEV STORE

- **Shared name, garden:** its five notes are titled **note A · note B · note C · note D · note E** (were three "2026-12-05", "2026-12-13" with "garden one", an empty "2026-12-13"; titles only). After leg A garden reads **note A · note C · note B · note D · note E** (A1 moved note B under note C; A5b's put-back returned note A to garden's top). The chapters read walk chapter (2) · garden (5) · harbour (2), as found; no unfiled note. The order is Manual, as found.
- The five retitled notes were each opened in Write once (they now stand in the sidebar's Open list); nothing was typed in their text.
- Nothing else was written. The voice is Study and the appearance dark, as found.

## THE DEBUG DEFAULTS

At the seam (after leg A's quit), `defaults export io.lduarte.Variorum.debug` diffed by key name against `~/.variorum/dec11-debug-defaults-pre-vx1232-sweep1.plist`: **1394 keys before, 1394 after. Added: none. Removed: none.** Changed: `IdleCommitSweepMark.Variorum-dev` · `currentBlock.<id>` · `openNotes.remembered.ids` · `openNotes.remembered.recency` · `variorum.backup.log` · `variorum.calmAsks.passphrase.<id>.launches` (ids elided).

## GIT

This report is the only file this session changes; it is committed by path. The seam commit's message carries SEAM-STOP. At 15:26 the worktree held batch 5's implementer's uncommitted files (`Features/BookView/BookView.swift`, `VariorumTests/EmptyBookFirstMintTests.swift`); this session touches neither. Pushes follow a fetch and a check that the remote is not ahead (a `git pull --rebase` would refuse over another session's uncommitted file).
