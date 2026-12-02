# Coordinator handoff — 2026-11-29 (session nov29, the Pro)

**Window CLOSED 2026-11-29 23:25 MST.** One effort ran: VX-1085, Lanes in gatherings. It merged (PR #46) and closed (PR #47) with nothing further owed. The stage is released (FREE), Ambient is off, and no worktree is left but `~/dev/variorum` on main `78d8fbae5`.

> **HANDLED 2026-12-01 (her sitting).** The process notes were accepted into the stage-coordinator skill (`29e463ae6`). VX-1132 rides VX-1151, the pre-1.7 polish run that now gates the deploy and 1.7 (checklist item 2). The MCP rail (item 6) landed as a Pro-only deny of `mcp__variorum__*` in `.claude/settings.local.json` — per-machine, the Air deliberately untouched. The leftovers (item 7): the 15 DerivedData folders and the 11-25 walk run folder are deleted; the Books-Low seating became VX-1151's membership.

## Her checklist

1. **Your real store and app: untouched all night.**
   - `/Applications/Variorum.app` = **1.6 (14054)**, the published release, which you installed through Sparkle at 05:22.
   - Sparkle's Install and Relaunch reopened the app, and it stayed open until you quit it at ~14:20. No session launched it, and no session called its MCP door.
   - The only safety copy is `Backups/safety-copies/A1-20261124-pre-1.5-install` (Nov 24, 115 MB). 1.6 came by Sparkle, so no A1 was taken for it, and nothing was installed this window.
2. **VX-1085's own checklist is yours next:** `notes/handoffs/vx-1085-handoff.md`. In short:
   - **look at "this week"** in the dev store;
   - **the marker-16 deploy window**, then the 1.7 release, in that order (`notes/plans/vx-1085-deploy-checklist.md`);
   - **the 1.7 notes are a draft**, waiting for your word;
   - the dual-reviewer comparison, for your call;
   - QUESTIONS #288;
   - canon headroom 1,051 of 150,000, with a doc pass due at your word.
3. **Main speaks schema marker 16; production is still 15.**
   - Every build from main (the Debug app included) refuses production sync, visibly, until your deploy. That's expected (SyncSpec §12, the VX-329 precedent).
   - Your installed 1.6 syncs normally.
   - The Debug app now calls itself **1.7** and showed a 1.7 What's New. That's main's version bump and the draft notes, not a release.
   - No 1.7 can ship before the deploy, or it refuses sync on both Macs.
4. **VX-1132 (filed by me, your eyes): an idle app burns about one core.** While the toolbar's wing name is too long to fit, its marquee lays out the whole window every frame.
   - Measured on your 1.6: ~60–70% of a core for the app plus ~46% for WindowServer, steady for nine hours, with the app unfocused.
   - Filed as Bug · Confirmed · Performance · Medium, under VX-1086 (Wings), related to VX-844. Raise it or move it as you like.
   - Until it's fixed, a wing name that fits stops the cost, and so does quitting the app.
5. **A fact worth knowing: every Claude session in this repo has `mcp__variorum__*` tools wired to your REAL app's door whenever that app is open.** Each session spawns `/Applications/Variorum.app/Contents/MacOS/variorum-mcp`.
   - Tonight vx-1085's walk planned a "wire mint". It was dropped, and the rule "never an `mcp__variorum__*` call, the Debug door only" went into every brief.
   - Nothing called those tools. If you want a standing rail (a CLAUDE.md line, or a project setting that keeps the server out of build sessions), that's yours to rule; I can draft it.
6. **Your test-notes rider is done.** It went through the Debug app's ordinary Delete:
   - in the Trash, 30 days to put back: "hi there what's up", the one empty Nov 25 garden-log note, and "The long and winding chronicle of the garden…";
   - deleted: the tags "quick test" and "i like this";
   - the field guide stands.
7. **Leftovers, yours:**
   - the 15 no-info DerivedData folders from Nov 12–15 (~0.86 GB, carried from earlier handoffs);
   - the old first-run-walk run folder from 11-25 (carried from nov28, not re-checked);
   - the Books-Low residual-umbrella seating that vx-1085 proposed and didn't mint.

**Tickets born this window:**
- **VX-1132** (mine, above).
- vx-1085's: VX-1133–1139, VM-293, VM-294. They're listed with labels in its handoff.
- VX-1085's auto-assign to you on close was cleared, with assignee null and a re-read showing null.

## Merges

| PR | Merge commit | What |
|---|---|---|
| (direct) | `1527aea21` | board snapshot (bout start) |
| (direct) | `04b0a3262` | VX-1085 kickoff: the in-flight row |
| #46 | `6637af34d` | **VX-1085: lanes in gatherings.** Lanes, tag colours, lane and tag tools on the wire, migration v1_39 (marker 16, deploy HELD for her), the 1.7 release prep. Gate tree `def30c7c1` + the one ruled fix `2de6a01dd`. |
| #47 | `78d8fbae5` | VX-1085 closeout, notes only: canon deltas, SyncSpec §12's two entries (the reconstructed marker-15 and the held marker-16), the record, QUESTIONS #288, PL-87, her handoff. |

The gate for #46 matched both baselines, so the new baselines are:
- Mac: **6,748 tests / 1,182 suites**, the same 14 known: CommentPanelHostLifecycleTests ×9, IndexTierMetricsTests ×4, TakesFindBoardTests ×1.
- Phone: **1,335 / 239, 6 known**.
- Core package: 4,401/610 with 5 known (VX-529), plus 32/4.

## Stage numbers and timeline (from `stage.log`)

| Window | Claim | Minutes | Result |
|---|---|---|---|
| 05:40 | nov29 HOLD | — | window opens |
| 06:42–06:53 | vx-1085 batch 1 hosted pins | 11 | VX-1126 pin red-on-old ✓; VX-1111 record-only; 3 reds found (2 test-pump, 1 probe) |
| 07:04–07:11 | vx-1085 batch 1 re-verify + reverts | 7 | 30/8 green; R-C3 found hollow (B1-S3) |
| 10:42–10:56 | vx-1085 suites leg (batches 1, 4, 5) | 14 | tier B 472/69 green; B4-S1 red; **B4-S2 test-host crash masked by a restart** |
| 20:54–21:22 | vx-1085 combined acceptance + THE WALK | 28 | tier A 70/12 green; walk passed (73 captures); W-1 → VX-1139 |
| 21:42–23:00 | vx-1085 MERGE GATE | 78 | Mac 6,748/1,182 (2 lint reds, fixed by ruling); phone 1,335/239 |
| 23:04 | vx-1085 headless dressing | 1 | stopped unused (no headless road exists — see below) |
| 23:06–23:12 | vx-1085 rider walk | 7 | four deletes done, field guide kept |

The effort held the stage for **146 minutes in 7 windows**. My hold covered the rest. Free gaps were seconds long between bridges, the longest 23:04:51–23:05:16. Nobody else asked for the stage. variorum-ae (stargazing.tech) was idle all night.

## Calls I made

- **Sync/-custody slot → VX-1085** at 05:45, explicit. It was returned at its "nothing further owed" (23:2x).
- **No 1.7 build tonight**, though vx-1085 offered one, for three reasons:
  - your app was running;
  - a release is yours;
  - a marker-16 build would refuse sync before the deploy.
- **The walk was blocked** while your app ran. `guard.sh` check (0) refuses on any `/Applications` Variorum process, and that rail is hardened. I didn't weaken it or work around it. The walk waited, and at your 16:01 word ("my app is quit") it ran.
- **VX-1132 filed** from a 3-second read-only `sample` of your app, symbolicated against the 1.6 dSYM. Your app wasn't touched otherwise.
- **The 4pm relay**, at your word: the Fable review resumed where your usage limit had paused it, and the walk was unblocked.
- **Seam ruling at the merge gate:** a scoped re-run for the two lint fixes instead of a second whole-Mac leg.
  - The fix was confined to `BookSettingsSheet.swift`: Mac-only, no Shared/ or phone reference, and the lint files untouched.
  - The 16 types that mount the sheet re-ran: 136 executed, all green.
  - The phone leg on `def30c7c1` stood.
- **Gate tree amended** from `480ea9297` to `def30c7c1`, the pre-merge release-prep commit (notes + version, the VX-1036 pattern), so the gate tested the true candidate.
- **The rider went through the app's doors** (road a), not held for you, once the headless road proved gone.

## What went wrong, honestly

- **My watcher tripped the walk guard (21:00).** Its command line held the literal text `/Applications/Variorum.app/Contents/MacOS`. `guard.sh`'s `pgrep -f` matched my own process and refused "her app is running". vx-1085 asked rather than bypassing. I stopped the watcher and re-armed it with the bracket form `[V]ariorum`, so it cannot match itself. It cost a few minutes.
- **A stale memory, mine and vx-1085's.** We both believed a headless store road (`StoreUnlock`) existed. It was deleted with the old key road at VX-329/VX-406 (`Package.swift` records it). The result was a dressing claim spent for nothing, and a correct stop before anything custody-adjacent was improvised. The memory is corrected.
- **A test-host crash hid inside a green tier (10:45).** xcodebuild's "Restarting after unexpected exit" skipped the crashed test and merged the counts: "35 tests, 1 issue" was really 34 verdicts plus one test with no verdict. A Problem Reporter window was left on screen; I closed it. That test got its first real verdict (PASS) in the gate's whole-Mac run.
- **Session time drift.** vx-1085's own minutes read high (35 for 11, 17 for 7). Every number here is `stage.log`'s.
- **The walk guard stopped once on the walk's own synthetic event** (its click reset HID idle). vx-1085 re-paced and went on rather than treating it as a person. You were off the Pro, per your word, so no harm, but the guard can't tell its own clicks from yours.
- **Your app stayed open for nine hours after Sparkle's relaunch.** It burned ~1.5 cores (VX-1132) and blocked the walk until you quit it.

## Process notes (proposed for the stage-coordinator skill's traps — yours to accept)

1. **Never put the walk guard's literal pattern in any command line while a walk may run.** Write `/Applications/[V]ariorum.app/Contents/MacOS`. This binds watchers, pgrep checks and sessions' own pipelines alike (vx-1085 tripped its own once too).
2. **"Restarting after unexpected exit" means a missing verdict.** Read the per-launch verdict lines and the `.ips` count. The merged "N tests" over-claims.
3. **`git checkout <commit> -- <file>` STAGES the file.** A file-level revert restores with `git restore --staged --worktree`.
4. **Captures folders need their per-effort `.gitignore` line.** At every walk release, run `git status --porcelain` on the worktree. Tonight's `vx1085-screens/` sat untracked-not-ignored at the root of a PUBLIC repo until I caught it.
5. **Sessions' MCP tools reach her real store whenever her app is open** (point 5 of the checklist). Name it in every walk GO while her app runs.
6. **After a Sparkle install, her app is left running**, which blocks walks and burns CPU (VX-1132). Ask her to quit it at her last word of the night, if walks are planned.
7. **Land the pre-merge release-prep commit before the gate READY.** That keeps the gate tree and the claim line from crossing.
8. **`-only-testing` names must be TYPES.** `BookArchiveFacesTests` is a file holding three types; vx-1085 resolved it right.
