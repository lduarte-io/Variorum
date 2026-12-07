# Coordinator handoff — 2026-12-06 window (dec5)

The Pro's stage coordinator for wave 1. The window opened 2026-12-06 at 04:40 and ran overnight into 2026-12-07 at her kickoff (`notes/handoffs/vx-1233-handoff.md`). The wave was the harness part one (VX-1260), then part two (VX-1261), beside the docs and comment pass (VX-1202); the tag-delete memo (VX-1278) joined it. Her words: "I am away overnight: your calls are yours, and anything that needs me is held for the morning."

Her standing instruction was to start VX-1261 myself once VX-1260 had merged and closed. I did that at 18:51: Fable, by her clock rule ("if after 4pm, start on fable. otherwise start on opus"), with the kickoff pasted word for word. Her gate rule (VX-1235) bound every gate read below. Each gate line quotes its run's own result line.

## Her checklist

1. **Wave 1 is merged, all six PRs** (table below): VX-1278's memo (#67) and its label correction (#69), VX-1202's docs PR (#68) and comment PR (#70), VX-1260 (#71) and VX-1261 (#72). Every effort is closed, its worktree and branch gone. The Sync/-custody slot is empty.
2. **Bugs the night found that you meet in the app** (each on its ticket with the night's numbers):
   - **VX-1258, the lane "+" flash: about two presses in five** (26 of 93 presses across VX-1260's windows). Traced: inserting the note re-keys the rows after it. SwiftUI rebuilds those rows on their empty placeholders, and the switch to real content lands a main-queue pass later, so they draw blank for about 50–110 ms. Whether a frame is drawn in that gap depends on when the book's database re-fetch delivers the new note. VX-1260 pinned only that traced state as a known issue against VX-1258 (P-1260-1, provisional, yours to confirm) so gates stay readable. **The flash itself is not handled; the ticket's priority is yours to raise.**
   - **VX-1293, the find bar opening with the keyboard in a read pane, is real in an active app** and not only in the background test app. It misrouted 5 of 5 when forced in an active host, and 2 of 15 under load after the landing had ended. VX-1260 accepts only that traced misroute as an intermittent known issue (A-1260-9, provisional). The app-side fix is VX-1293, under Takes & Compare (wave 2).
   - **VX-953 is a regression on main.** `TakesSeededEntryLandingTests.theWalksNoteLandsOnceAndStays(_:)`, the margin-grid cases, is red when run alone (3 of 3, and in six slice runs). It is green in every whole run tonight, and was green 9 of 9 on 2026-11-04. Traced so far: the landing's last aim leaves the row 2.5–3 pt off home, and the quiet look corrects it a quarter-second later (possibly a small visible jump). Leftover windows are ruled out as the cause. It was not bisected (eleven candidate commits; the brief is kept in VX-1261's plan). **A bug lead for you.**
   - **VX-499's Terminal twin** (`MastheadLayoutTests.thePathChipAndTheTagClusterNeverIntersectInTerminal()`, `:562`) failed once with one test host. It is reopened under VX-1216 and was not seen again, its gate included.
3. **Calls I made overnight that are yours to confirm or overturn:**
   - **VX-1260's phone gate leg accepted without a re-run.** xcodebuild hung after the verdict and was stopped (that PID only), so the result bundle is incomplete. Swift Testing's own line was whole, green and equal to the phone baseline: "━ Test run with 1335 tests in 239 suites passed after 926.653 seconds with 6 known issues." The hang is VX-1313.
   - **VX-1202's PR 2 phone leg waived.** Its six `App/Variorum/Shared/` files are comment-only by my own comment-stripped comparison. 268 Swift files are identical with comments stripped; only the Castle walk's `LifecycleFixture.swift` and `LifecycleProse.swift` differ, which the plan named.
   - **VX-1261's phone leg ruled not owed:** its diff is `App/Variorum/VariorumTests/` only.
   - **VX-1261's BEFORE line** is VX-1260's normal whole-Mac gate leg, run on the same code with the machine quiet: "━ Test run with 6952 tests in 1216 suites passed after 3265.475 seconds with 15 known issues."
   - **Two test hosts at once (VX-1267's measurement) allowed under one claim, in a shape I set:**
     - no pointer or key-window suites;
     - the Debug defaults exported before and diffed after, by me and by the session;
     - any leak reported first, then restored openly key by key.

     A leak happened mid-window (`takesGridCols = 1` left by one two-host leg, removed by the next). The domain ended identical to before.
   - **My conditions for a known-issue pin at a gate**, set for VX-1258 and kept for VX-953:
     - a named mechanism;
     - a matcher admitting only the traced state, red on forced bad states;
     - the gate line naming it as added by the run.

     For VX-953 also: the bisected commit, a Confirmed Bug ticket naming the visible effect, and a QUESTIONS entry, with no pin without the bisect. VX-953 never reddened a gate, so no VX-953 pin exists.
4. **Held for you by the sessions:**
   - VX-1260's QUESTIONS #295 (its four calls) and VX-1261's #296 (its six calls);
   - VX-1202 in Needs Lillian (VX-949, and the VX-1253 and VX-1254 drafts);
   - VX-1315, VX-1316 and VX-1317 (Needs Lillian, VX-1261's three time-savers);
   - VX-1261's report on running the Mac tests in more than one process, `notes/plans/vx-1261/report-more-than-one-process.md`;
   - the sessions' own handoffs: `vx-1278-handoff.md`, `vx-1202-handoff.md`, `vx-1260-handoff.md`, `vx-1261-handoff.md`.
5. **The Fable limit stopped both wave orchestrators at about 09:20**, after your weekly reset at about 05:58. vx-1260's claim lapsed unreleased at 09:23; I held the stage for it and read its evidence. You switched both sessions to Opus. VX-1202 dropped its PR 2 Fable review at your word (R-1202-5).
6. **Leftovers for your hands:**
   - **Global DerivedData from before this window, at your word:** VX-1151's orphan `~/Library/Developer/Xcode/DerivedData/Variorum-dqlfxbpfvxbxjibxytrpnfsjuudy` (4.7 GB; its workspace is gone; VX-1151 merged on 2026-12-05), and 26 per-run folders from 2026-12-05 with no `info.plist` (about 0.7 GB; VX-1233's sitting runs). I deleted only this window's 203 per-run folders (about 5.4 GB).
   - **Kept evidence (VX-1268)** in the main checkout's ignored `App/Variorum/DerivedData/`:
     - `vx1260-evidence` (10 GB), until VX-1258 and VX-1293 close;
     - `vx1261-evidence` (171 MB), until VX-953 and VX-499 close;
     - `vx1233-evidence` (368 MB), kept by VX-1233 "until VX-701 closes" — VX-701 closed tonight, so it can go at your word.
   - **The Debug app's container Preferences holds 31,341 per-test UUID plists** (VX-964's debris; VX-1320 names a related settings leak). A sweep is yours or VX-964's.
   - **The closed sessions' tmux windows** in the Pro's `variorum` session (vx-1202, vx-1260, vx-1261, vx-1278, and dec5's own) are left open; I never close another session's window.
   - Disk: 70 GiB free at close (94 at the window's start; the low point was 48).
7. **Your real store and `/Applications`: untouched all window.** No install and no A1 owed; the one A1 copy (`A1-20261124-pre-1.5-install`) is the newest, so there was nothing to prune. Your app never ran during any stage act; every GO checked it.

## Merges

| # | Effort | PR | Merge commit | Gate (the run's own line) | Notes |
|---|---|---|---|---|---|
| 1 | VX-1278 tag-delete memo | #67 | 14a1ba4d6 | none owed (notes only) | Born VX-1294, VX-1295 |
| 2 | VX-1278 label correction | #69 | 853fde5c9 | none owed (notes only) | Your road: its own PR. I declined a relay to carry it in my PR (its harness had refused a direct commit on main). |
| 3 | VX-1202 PR 1, docs | #68 | cbe7a24ce | none owed (skills, CLAUDE.md, notes, one card outside the build) | Changed the coordinator skill: your gate rule, the Dec 3 lessons, VX-1268's run rules |
| 4 | VX-1202 PR 2, comments | #70 | c767d17ac | "✔ Test run with 362 tests in 57 suites passed after 84.666 seconds." (57 types; 355 executed, 7 skipped by capture gates) | Held the Sync/-custody slot 11:30 to its merge (about 13:20) (comment-only Sync/ and Protection/; the review read SyncSpec, CastleRules and TEXTKIT2_NOTES first); phone leg waived |
| 5 | VX-1260 what the gate sees | #71 | 98fc80039 | core "━ Test run with 4567 tests in 633 suites passed after 134.109 seconds with 15 known issues." · activated Mac "━ Test run with 6952 tests in 1216 suites passed after 3370.909 seconds with 16 known issues." · normal Mac "━ Test run with 6952 tests in 1216 suites passed after 3265.475 seconds with 15 known issues." · phone "━ Test run with 1335 tests in 239 suites passed after 926.653 seconds with 6 known issues." (bundle incomplete, VX-1313) | Known issues added by this run, all named in the gate: the forced Esc test (VX-1293), the lane "+" flash pin (VX-1258, P-1260-1), the Esc boundary's misroute branch (A-1260-9) |
| 6 | VX-1261 faster test runs | #72 | 5d9331175 | core "━ Test run with 4567 tests in 633 suites passed after 125.258 seconds with 15 known issues." · MCP "✔ Test run with 925 tests in 159 suites passed after 26.419 seconds." · activated Mac "━ Test run with 6968 tests in 1218 suites passed after 2791.689 seconds with 15 known issues." · normal Mac "━ Test run with 6968 tests in 1218 suites passed after 2713.958 seconds with 16 known issues." | No known issue added; watch items VX-953 and VX-499 not sighted. **The whole Mac run is 551.5 s faster (16.9%)**: the per-test teardown on 545 suites and the Library rig's event waits. Phone not owed. |

## Stage numbers and timeline

- **GOs issued: 25.** Stage time by session: vx-1260 368 min, vx-1261 274 min, vx-1202 2 min.
- **Claims:** one claim EXPIRED unreleased (vx-1260, 09:23:44, its orchestrator stopped at the Fable limit). Three renews were spent; one was spent early (14:26, which reset a 45-minute claim to end at 14:41; harmless).
- **Crash reports:** one all window, from VX-1261's own throwaway probe (20:41, `AutoreleasePoolPage::badPop` in its run-loop instrument). I read it, closed its Problem Reporter, and macOS later moved the report to `Retired/`.
- **QUIET** ran for every whole-Mac run and every timing leg; it was lifted after each window's last timing leg.

Times are MST; `~/.variorum/stage.log` is the full record.

**2026-12-06**

- 04:40 hold; Ambient between windows all night.
- 05:11–06:15 vx-1260 units 1–2 (the Esc race forced red, the soak's settle red on old and green on new).
- 06:16–07:19 vx-1260 whole Mac, red on the lane "+" flash; the alone check reproduced it 1 in 3.
- 08:03–08:07 the activated road's legs.
- 08:08–09:23 the whole activated hour (the claim lapsed unreleased at the Fable limit; the run had ended at 09:09).
- 11:34–12:32 unit 3's fixes, unit 4's waits.
- 13:08–13:10 vx-1202 PR #70's gate.
- 13:18–14:33 unit 4's race rows; unit 5's flash trace and pin, including a fresh iPhone 17 Pro iOS 26.2 created and deleted.
- 16:00–16:07 vx-1260 ladder fix window.
- 16:14–18:47 **vx-1260 merge gate** (activated, normal, phone).
- 18:51 **VX-1261 started by me** (Fable).
- 19:32–20:03 vx-1261 profile.
- 20:39–21:03 leftovers probe (the probe crash; VX-953 red alone 3 of 3).
- 21:47–22:30 the teardown's two windows (leftover-content windows 125 → 0 of 147; host 1,637 → 441 MB).
- 22:37–23:27 unit 2's whole Mac, green, 2,932.7 s.
- 23:55–00:25 the Library rig, 279.8 → 71.1 s.

**2026-12-07**

- 00:48–01:00 the two-host measurement (VX-1267).
- 02:11–02:14 ladder fix window.
- 02:48–04:22 **vx-1261 merge gate** (activated, then normal; its driver released the claim itself).

## Calls I made

- **Gates read by your rule, red where red.**
  - VX-1260's first whole Mac: a red on main's `LanePlusFlashTests.aLanesPlusDrawsNoBlankFrame`. Not on any written list, so a red whatever the alone check showed. The alone check reddened 1 in 3, so it was no flake; it was traced to VX-1258's mechanism.
  - Rule 4 was applied to the next merge.
  - Pins against VX-1258 and VX-1293 were accepted only under the conditions in the checklist.
- **The Sync/-custody slot went to vx-1202 for PR 2's comment-only Sync/ and Protection/ lines**, after checking that vx-1260 touched nothing under `Sources/`. I held the merge until its review record showed SyncSpec, CastleRules and TEXTKIT2_NOTES were read in full: `BlockRangeIndex.swift` (the editor seam) was in the diff.
- **Declined vx-1278's relay** to carry its notes fix in my PR after its harness refused a commit on main (permission laundering). I surfaced it to you; your road was its own small PR (#69).
- **Held the stage for vx-1260 after its claim expired** ("HOLD FOR vx-1260"). I read its activated-run result from its evidence files read-only, so the record didn't wait for the limit, then returned the stage to the normal queue.
- **Started VX-1261 myself** (your standing instruction): 18:51 ≥ 16:00, so Fable, with the kickoff pasted word for word from the handoff, paragraph breaks kept.
- **Gave the merge GOs** after checking, every time: ancestry; the non-notes delta since the gated tree; a trial merge or zero overlap against the other open branch; GitHub's mergeable state.
- **Deleted this window's 203 per-run global DerivedData folders** (no `info.plist`, dated inside the window, with no xcodebuild running), and my own and vx-1261's Debug-defaults exports in `~/.variorum/`.

## What went wrong, honestly

- **My first watcher on a whole-Mac GO fired at once.** Its 10-minute warning was wider than the 10-minute bridge claim. I fixed the script to give a bridge claim a 2-minute warning.
- **vx-1260's claim lapsed at 09:23 with nobody told in time.** My T−10 watcher fired at 09:13. I chose not to message a session mid-activated-run, and armed a closer watcher instead. When I did message, at 09:21, its orchestrator had already stopped at the Fable limit. No harm: the run had ended at 09:09, the stage was clean, and I held it for vx-1260 after expiry.
- **I carried a session's wrong type name into my ledger** (`TakesExpansionMemoryTests.theWalksNoteLandsOnceAndStays` for what is `TakesSeededEntryLandingTests`), and mixed up the A-1260-8/-9 ids. Both were corrected by the sessions before any gate.
- **My crash-report check missed that macOS had moved the 20:41 report into `Retired/`.** For one check it read as "no reports at all". From then on I counted by time across both folders.
- **A stray `cat >>` of mine with no input hung one memory write.** I stopped it and removed the empty file it made.
- **I counted Debug-defaults keys by a different method than the sessions** (1,377 versus 1,389): the same domain, no change. Noted, so the two counts aren't read as a drift.

## Process notes

- **A runner that releases its own claim at the run's end** (VX-1261's driver) removes the lapse risk a usage limit creates. Worth the skill's recommendation for any long window.
- **A comment-only waiver can be checked mechanically.** A small comment-stripping comparison over merge-base..tip (string- and nesting-aware) settled VX-1202's phone waiver. A `Tools/` script for it would make the dec3 waiver rule a one-liner.
- **Activated runs overnight worked cleanly:** the author guard read HID idle at 10,000–77,000 s every time, and no session ever needed an override. Daytime activated windows will meet the guard; ask her for the hour.
- **Crash reports move to `DiagnosticReports/Retired/`.** Count new ones by time (`find … -newermt`) across both folders.
- **The two-host measurement's shape worked:** defaults exported by both sides, leaks reported then restored openly. It is reusable if a parallel-run design ever comes back to her.
- **`-collect-test-diagnostics never` cuts xcodebuild's post-verdict tail from about 10 s to 3.5 s** per targeted run (95 → 28 MB per bundle). Whether gates should use it is VX-1315, hers.
