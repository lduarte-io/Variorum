# VX-1232 BATCH 4 — THE LOOK, part B: the driver's report (A-1232-9, assignment L4b)

*The driver's report for the second half of batch 4's drag sweep on this run's surfaces — legs C (a laned gathering), E (the String payloads across surfaces) and J (the Terminal-voice re-takes) of `notes/plans/vx-1232/batch-4-drag-sweep.md`, THE WALK PLAN — and for batch 5's walk rows (K1, K1L, K1t, K2, K2t, K3, K3g, K3t, K3gt, K3o, K4, K4t, K4o, K6, K6g, K6o) of `notes/plans/vx-1232/batch-5-small-ones.md`, THE WALK CHECKLIST. The brief is `notes/plans/vx-1232-execution-plan.md`, "THE LOOKS FOR BATCHES 3 AND 4 — the drivers' brief", row L4b. This report records what was driven and where each capture is. It carries no verdicts: the orchestrator reads the raw captures and judges.*

**Not done yet (said first):** PHASE 1 only — reading, helpers compiled, grants checked, apps confirmed. Nothing has been launched, no pointer, key, scroll or capture tool has run, and no stage claim is held by this session. Every row below is PENDING the GO.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Reading: CLAUDE.md and its loaded canon; the plan's ENVIRONMENT TRAPS, THE LOOK (the preparation rule, I-1232-1), "BATCH 2 — THE LOOK, READ", "BATCH 4 — LEG A, READ", the drivers' brief (row L4b as amended) and A-1232-16; batch 4's record (THE INVENTORY's RUN, T&C, WINGS and NONE rows; THE WALK PLAN's shared rules and legs C, E, J); batch 5's WALK CHECKLIST and its members' sections; the earlier drivers' reports (`batch-4-look-a.md`, `batch-3-look.md`, `batch-2-look.md` — the points, the recorder line, the drag shape, the quit by pid, the voice switch through ⌘K); `Tools/WalkKit/README.md` (the build, the osascript recipe, the pitfalls, VisualWalk and the guard order, the 17y B2 and VX-179 facts) | DONE 16:46 |
| 2 | Helpers in the session's scratch (`l4b/`): `walk-cap`, `walk-scroll`, `words-guard`, `vis-tcc`, `vis-foreign`, `vis-win` compiled from `Tools/`; `quit-pid` compiled from batch 2's driver's source (read whole: the quit Apple Event to one pid, after the bundle-id and path checks); new and read-only: `winhit` (lists the pid's windows; says which window holds a point) and `screens` (the display's frame). Scripts written, each only PARSED (`zsh -n`), never executed: `drag.zsh` (L4a's guarded multi-target drag with the hover move, plus a foreign-window check per point and a two-window guard mode for leg E — guard.sh's author, frontmost and Space checks, then `winhit` per point, because guard.sh's point check reads the pid's LARGEST window only), `click.zsh` (left click, right-click, or a move only), `keys.zsh` (keys.sh after ≥ 6.5 s with no act), `scroll.zsh` (walk-scroll under the guard order), `cap.zsh` (a region still, or one window by id), `rec.zsh` (a region recording in its own session), `launch.zsh`, `quit.zsh` | DONE 16:52 — see THE PARSE CHECK below for one fact |
| 3 | The grants (checked, never prompted) | DONE 16:48 — `AX 1 SCREEN 1`; System Events' Automation grant `notrunning` (System Events not running; every earlier look read it `granted` once running). The dev app's quit event was NOT asked (that question hung for 2 min 16 s in L4a's check) |
| 4 | The apps | DONE 16:47 — all three present, `io.lduarte.Variorum.debug` 1.7: `vx1232-b3` (15852, executable 08:18, batch 3's tree), `vx1232-b5` (15883, executable 16:17, batch 5's FIXED tree at the code of `48376a71a`), `vx1232-b5-old` (15876, executable 15:34, batch 5's OLD tree) |
| 5 | READY to the orchestrator | DONE (this commit) |
| 6 | The GO and the claim line | PENDING |
| 7 | Launch 1, `vx1232-b3`: leg C (C1–C4), leg E (E1–E6, E7 optional), leg J (J1–J3, J-restored) | PENDING |
| 8 | Launch 2, `vx1232-b5`: K3, K3g, K1, K1L, K2, K6, K6g, K4 in Study; then K1t, K3t, K3gt, K2t, K4t in Terminal; Study restored | PENDING |
| 9 | Launch 3, `vx1232-b5-old`: K3o, K6o, then K4o (optional) | PENDING |
| 10 | Every app quit by pid, zero instances; the defaults diff; this report committed by path and pushed | PENDING |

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

*(PENDING the GO.)*

## WHAT WAS MADE OR CHANGED IN THE DEV STORE

*(PENDING.)*

## THE DEBUG DEFAULTS

*(PENDING — diffed by key name after the last quit against the export the GO names.)*

## GIT

This report is the only file this session changes; it is committed by path (`git commit <path>`), after a fetch and a check that the remote is not ahead.
