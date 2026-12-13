# VX-1232 BATCH 4 — THE LOOK, part A: the driver's report (A-1232-9, assignment L4a)

*The driver's report for the first half of batch 4's drag sweep on this run's surfaces: legs A (the book page), D (the Book Panel) and B (the navigator and its seams) of `notes/plans/vx-1232/batch-4-drag-sweep.md`, THE WALK PLAN. The brief is `notes/plans/vx-1232-execution-plan.md`, "THE LOOKS FOR BATCHES 3 AND 4 — the drivers' brief", row L4a. This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and judges.*

**Not done yet (said first):** PHASE 1 only — reading, the helpers compiled and parsed, the grants checked, the app confirmed. No pointer, key, System Events act, screen capture or launch has been made; no stage is held by this session. Every row below is PENDING until the GO.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Reading: CLAUDE.md and its loaded canon; the plan's ENVIRONMENT TRAPS, THE LOOK, "BATCH 2 — THE LOOK, READ", the drivers' brief (row L4a), A-1232-16, INCIDENT I-1232-1; batch 4's record (THE INVENTORY, THE WALK PLAN — legs A, D, B with their dressing, gestures and capture names); `notes/plans/vx-1232/batch-3-look.md` (THE REMAINDER's machinery facts); batch 2's and batch 1's look reports (the recorder line, the drag shape, the quit by pid); `Tools/WalkKit/README.md` (the build, the osascript recipe, the pitfalls, VisualWalk, the 17y B2 and VX-179 facts) | DONE 15:26 |
| 2 | Helpers in the session's scratch: `walk-cap`, `walk-scroll`, `words-guard`, `vis-tcc`, `vis-foreign`, `vis-win` compiled from `Tools/`; this session's own `l4drag.zsh` (one guarded drag through one or more held targets: the hover move, a region still WITH the cursor at each held target, the release, the after still, an optional settled window still), `l4click.zsh`, `l4keys.zsh` (keys.sh after ≥ 6.5 s with no act of the kit), `l4cap.zsh`, `l4rec.zsh` — each only PARSED (`zsh -n`), never executed; the earlier drivers' `now` and `quit-pid` (source read) reused; the guard's Space helper `Tools/WalkKit/wl2` present | DONE 15:25 |
| 3 | The grants (checked, never prompted) | DONE 15:20 — `AX 1 SCREEN 1`; System Events' Automation grant `granted`. See THE GRANTS for a check that hung |
| 4 | The app | DONE — `App/Variorum/DerivedData/vx1232-b3/Build/Products/Debug/Variorum.app` present: `io.lduarte.Variorum.debug` 1.7 (15852), executable written 08:18 (batch 3's tree at `cf0c29a35`) |
| 5 | READY to the orchestrator | DONE (this commit) |
| 6 | The GO and the claim line | PENDING |
| 7 | The dressing (Shared name, Manual order; the note titles below) | PENDING |
| 8 | Leg A — A1–A5 (A6 optional) | PENDING |
| 9 | Leg D — D1–D6 | PENDING |
| 10 | Leg B — B1–B7 | PENDING |
| 11 | The app quit by pid, zero instances; the defaults diff; this report committed by path and pushed | PENDING |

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

*(PENDING — filled after the GO: per row the files, the gesture with its screen points, the wall clock, the load.)*

## WHAT WAS MADE OR CHANGED IN THE DEV STORE

*(PENDING)*

## THE DEBUG DEFAULTS

*(PENDING)*

## GIT

This report is the only file this session changes; it is committed by path. At 15:26 the worktree held batch 5's implementer's uncommitted files (`Features/BookView/BookView.swift`, `VariorumTests/EmptyBookFirstMintTests.swift`); this session touches neither. Pushes follow a fetch and a check that the remote is not ahead (a `git pull --rebase` would refuse over another session's uncommitted file).
