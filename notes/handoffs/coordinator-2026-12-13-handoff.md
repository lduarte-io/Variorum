# Coordinator handoff — wave 2 (the 2026-12-13 window, closed 2026-12-22)

*The wave's coordinator (dec11) ran the stage from 2026-12-13 to 2026-12-15. The Mac was restarted on 2026-12-21 and every wave-2 session ended with it. One session closed the wave alone on 2026-12-22, at your word of that day, as the run VX-1387, and wrote this. The first section is yours; everything under it is the record.*

## FOR YOU — ONE PAGE

**Where things are.** Wave 2 is closed and on main: Takes & Compare (PR #85), the harness tools (PR #83) and the closing run (PR #86: Codex connects, the board snapshot keeps only the two Variorum boards, the whole Mac test run goes in four processes). One shared test run covers all three, and main's code equals the tested tree file for file. Nothing crashed. One timing test failed and passed alone three times of three, so the run reads "passed with one named flake", never green. Nothing was released, installed or deployed.

### What changed for a writer (on main, waiting for 1.7)

- **Find in Takes:** what you type right after ⌘F goes into the find field, not into your note.
- **Takes and Compare:** no empty flash coming back to Takes; one emoji on a callout; a take of only spaces never becomes a block; drags show a line only where a drop will land.
- **Codex** connects and gets its tools.
- Earlier in the wave, already on main: all wings in one Library, tags that survive a merge in sync, the lanes polish, tag deletes that say what goes with the tag.

### Five decisions (each is built to a default; your word flips it)

1. **The gate's one failing test, read as a flake on a line I added myself.** A timing check in `BookViewTests` failed once (295 ms, limit 270) and passed alone three times; nothing merged touches it. Your gate rule allows a provisional line; VX-1388 fixes the check. *Recommended: keep the line until then.*
2. **The find bar's cure (VX-1293): keep or reverse.** In the real app every word reached the field and the note was never touched. Known limit: a dead-key accent typed in the first moment can lose its accent. *Recommended: keep, after you try it.*
3. **VX-1363, the test app's crash: close or keep open.** It can no longer end a gate, since each test app runs a quarter of the tests. Its cause is still unknown and was not looked for. I left it open and kept its 3.6 GB test checkout. *Recommended: park it and drop the checkout.*
4. **Two sentences for the phase skills** (QUESTIONS #303 (b)). The block you approved word for word still describes one single run; CLAUDE.md already carries the rule. *Recommended: yes.*
5. **The deploy that goes with 1.7: marker 16 as built, or 17.** With 16, a test build of main from the two weeks before 2026-12-13 fails confusingly after the deploy; released builds, 1.6 included, get the clean "update first" either way. With 17 that test build refuses cleanly too, but the app changes after tonight's test run and needs one more. *Recommended: 16, and install 1.7 on every device right after the deploy.*

### With your hands (all on VX-1286)

- ⌘F in Takes as the board arrives, typing at once; then a dead-key accent.
- Entering Takes on a margin-grid note with takes open: the text is in place at once.
- Compare's "track paragraphs" switch, a few times.
- "make outline note" pressed twice (VX-789 is your call: it still makes two).
- Codex with your own setup, once 1.7 is installed. It was proven against the test library only.
- The earlier comments on VX-1286 for Wings, the lanes polish and the tag delete.

### What still stands between main and releasing 1.7

Seven open tickets carry the 1.7 label (the live board, read 2026-12-22 08:19):

- **VX-1286**, your look, and **VX-1293**, decision 2.
- **VX-1259**, the release notes: the draft is on the ticket and in the session's last message, and is committed at your yes.
- **VX-1202**, the docs umbrella, waiting on your own items.
- **VX-1219**, your look at the glide's speed "in the released build": the label looks stale.
- **VX-784** and **VX-794**, two small landing faults in Takes, not new in 1.7. *Recommended: take the label off.*

Beyond the board: the server deploy (decision 5), the phone's build, and your word to release.

## State at the close (2026-12-22 08:23)

- **Your real library:** untouched. `/Applications/Variorum.app` is the release 1.6 (14054), as before. Its one safety copy is `Backups/safety-copies/A1-20261124-pre-1.5-install` in the app's container; nothing was added or pruned. No real-store instance is running. Your app was open when the run began; you quit it yourself at 05:14 after the signal went up.
- **The test library (Debug):** as it was, with one more client row, `codex-mcp-client`, denied (the use test's own, put back by denying it). The Debug app is quit; its settings were compared across the gate: 1,408 keys, none added, removed or changed.
- **The stage:** free since 08:01. The signal is off. Simulators are shut down.
- **main:** `01ee71647` (the board snapshot, the first since the fix). The three merge commits: `4a4951672` (PR #85), `53e200587` (PR #83), `6a45c780c` (PR #86). `git diff --stat 13220346c origin/main -- . ':!notes'` prints nothing.
- **In flight:** two rows left in the master plan's table, neither of this wave (VX-284, VM-271).
- **Tickets born on 2026-12-22**, by priority: VX-1387 (the run, Done) · VX-1388 (Medium, Bug, Todo: the timing check) · VX-1391 (Medium, Bug, Todo: Write's grip lights a line at its own slot) · VX-1389 (Low, Debt, Todo) · VX-1390 (Low, Debt, Todo) · VX-1392 (Low, Improvement, Needs Lillian: the Takes header's style menu) · VX-1393 (Low, Improvement, Parked: a malformed MCP `initialize`). The earlier tickets of the wave are in each effort's handoff.
- **The per-effort handoffs**, for reference only: `vx-1086-handoff.md`, `vx-1186-handoff.md`, `vx-1232-handoff.md`, `vx-1323-handoff.md`, `vx-1170-handoff.md`, `vx-1324-handoff.md`, `vx-1387-handoff.md`. Their open questions are QUESTIONS #297 to #303.

## The exceptions ledger

*Sections A to I are the coordinator's own ledger, kept through the night of 2026-12-13/14 and copied here whole; "I" in them is dec11. Three places it left open are filled in by the closing session and marked so. The closing session's own entries follow under "2026-12-22". Clock times without a date are 2026-12-13 evening or 2026-12-14.*

### A. Let through, or asked to be
**A1. PR #80 (tag fold, VX-1186) MERGED ON A RED GATE at her word.** "✘ Test run with 7029 tests in 1231 suites failed after 2766.239 seconds with 16 issues (including 15 known issues)." Sole failure `TakesFindBoardTests.commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus`, "Known issue was not recorded". Not on the flake list; failed alone 2 of 2 ⇒ I ruled RED and held it. Asked: "may the tag fold merge with that one failure named in its record, once those five checks pass?" — "yes" (21:04). Trace: main's own product (cd9fb0cb1) failed the same 12-launch comparison, 0/18 recorded on each side ("Test run with 8 tests in 1 suite failed after ~9 s with 2 issues (including 1 known issue)."). The five revert legs each red on their own pin only.
- STILL UNEXPLAINED: main recorded it 15/15 that morning, Wings' gate recorded it ~18:20, 0/18 at 20:51, vx-1232's gate 1 recorded it again ~00:50. Ruled out: display sleep, the Debug defaults. Cure = vx-1170's VX-1293 fix.
**A2. Her second "yes" (vx-1232, 21:08):** only that test, only as SOLE red, only if main fails it alone the same night. Not needed in gates 1 and 2 (the test recorded its mark in both); MET in gate 3 on every condition (B3). USED: PR #81 merged 12-14 10:44 (f0ad0d096) on it.
**A2b. The order waived, and tag delete's terms (her words, 12-14 ~10:43):** "yeah? lines and tags can merge before the crash fix. and tag delete can merge if the find bar test is its only failure." (asked with the condition that main fails that test alone the same night). USED: PR #84 merged 12-14 11:52 (d22abbc6e). Its whole Mac: "✘ Test run with 7150 tests in 1250 suites failed after 2908.399 seconds with 15 issues (including 14 known issues).", the find-bar test its only failure, main's own product failing it alone 3 of 3 (11:23). It too got through in the Mac's good state.
**A2c. One whole run for three (her "yes", 12-14 12:2x):** VX-1170's gate, #83's gate and the wave's last run on main are ONE run, on a throwaway tree holding both. It stands as the wave's last run only if main's code afterwards equals that tree file for file. [Filled in by the closing session: her ruling of 2026-12-21 replaced this with one run in separate processes for all three. It ran on 2026-12-22 on the tree `13220346c`; after the third merge `git diff --stat 13220346c origin/main -- . ':!notes'` prints nothing.]
**A3. Known issues the fold ADDED:** VX-1334's 8, VX-1187's 2. The total still reads 15 because older ones left, so the number hides it.
**A4. No line added to `KnownFlakes.md` by me;** refused one for the find-bar test (it fails alone = a bug).

### B. Gates that failed, and reruns
**B1. VX-1232 gate 1 (95549c295) RED, 12-14 00:58.** Host crashed (Variorum-2026-12-14-005836.ips: AttributeGraph's one per-process table full, "exhausted data space"), 7,071 executed; second segment "✘ Test run with 999 tests in 169 suites failed after 364.586 seconds with 1 issue". Crash bystander `TourOfferCardTests.theCardSits…` (alone 3 of 3). Also `BookViewTests.realizationCostStaysFlatAsTheReadingGrows` 288.668 ms vs 282.004 (alone passed; the branch's own code ⇒ line 3). Cause = the suite's growth, VX-1363: main and the branch climb alike. Rerun whole, nothing waived.
**B2. VX-1232 gate 2 (5e9f07964) RED, 12-14 02:34.** The same host crash (Variorum-2026-12-14-023449.ips, "precondition failure: exhausted data space"), 42 minutes in as before. Before it: 6,037 tests passed and none failed; the cost test passed, the find-bar test recorded its mark. Second segment "✘ Test run with 1035 tests in 177 suites failed after 380.494 seconds with 1 issue." = the close suite, a consequence. The count script: "executed 7071 (passed 7064, failed 2, expected failures 5) - skipped 34 … VERDICT: HOST CRASH (3)". MERGE HELD until VX-1363 is fixed. The table read meant for the run's end misfired at its start (my shape, vx-1232's trigger), so it says nothing. Not waived, not split (a split is hers, R-1233-38).

**B3. VX-1232 gate 3 (f7a4d433b, code 5e9f07964), 12-14 03:59–04:48: whole, no crash, ONE red = the find-bar test under her second yes.** "✘ Test run with 7105 tests in 1247 suites failed after 2890.846 seconds with 15 issues (including 14 known issues)." Sole failure `TakesFindBoardTests.commandFRight…MisroutesTheFieldsFocus` rep 1, "Known issue was not recorded". Main's own product (3fa5cc415, main's code) failed it alone 3 of 3 the same night (04:49–04:50). Never "clean": passed on her word with that one failure named. The merge was still held, for her order that VX-1363 land first. A caution for her: it got through because the Mac was in the state that frees test pages (checked 25 s before, table 10.3 MB at ten minutes), not because the crash was fixed.

**B4. The combined gate (d3dc6d248), 12-14 12:45: NOT STARTED.** The 25-second read said KEPT ("✔ Test run with 10 tests in 1 suite passed after 29.850 seconds.", every page alive, 81.6 MB), so a whole run would have crashed. Ten more reads to 15:59, all KEPT (eleven in all, the last "✔ Test run with 10 tests in 1 suite passed after 28.103 seconds."); asked Lillian for two halves at 12:47. [Filled in by the closing session: twenty-three reads to 12-15 15:41, all KEPT, and no answer. The Mac was restarted on 2026-12-21; her ruling of that day made separate processes the standing shape, and the gate ran in four parts on 2026-12-22.]

### C. Reds met on the way, and what became of them
- VX-1086: "✘ Test run with 391 tests in 54 suites failed after 84.449 seconds with 3 issues." (WingsPaneTests menu-dot colour: the pin read the bitmap wrong; fixed, later proven red by revert) · "✘ Test run with 367 tests in 51 suites failed after 240.333 seconds with 1 issue." (untagByPathTakesEachNotesOwnTagOff: its own, fixed) · batch 1's Timeline pin HOLLOW (green with its own revert, "✔ Test run with 2 tests in 1 suite passed after 0.334 seconds."), replaced, later red :142 · one revert leg ran on a half-built product (exit 65, no line) = counted as nothing, rerun.
- VX-1232: "✘ Test run with 983 tests in 184 suites failed after 662.948 seconds with 6 issues (including 4 known issues)." (MintArrivalScrollTests: its own regression, fixed) · "✘ Test run with 1396 tests in 254 suites failed after 1014.177 seconds with 5 issues (including 4 known issues)." (VM62MacRefusalWordsPinTests: its own; rerun "━ Test run with 1396 tests in 254 suites passed after 1012.484 seconds with 4 known issues.").
- VX-1170: first fix for VX-1293 red on its own click pin 3/3 ("✘ Test run with 12 tests in 1 suite failed after 24.614 seconds with 2 issues (including 1 known issue).") = a background host never routes the click ⇒ pin reduced there (E1) · its VX-788 guard broke a return ("✘ Test run with 291 tests in 43 suites failed after 221.158 seconds with 2 issues (including 1 known issue)."), reframed, slice then "━ Test run with 291 tests in 43 suites passed after 222.139 seconds with 1 known issue."
- VX-1324: R4 A "✘ Test run with 5 tests in 1 suite failed after 28.510 seconds with 4 issues." (its own new test; fixed, then 6 passed) · R5 AUDIT "✘ Test run with 12 tests in 5 suites failed after 77.685 seconds with 4 issues." (the Terminal block cursor's blink in a whole-bitmap read; its check is being narrowed; OWED: AUDIT + the NEVER leg again) .
- VX-1363's first fix (cut the key-view links at the sweep) MISSED every prediction in its proving leg L0k, 03:20: the rig passed ("✔ Test run with 10 tests in 1 suite passed after 30.399 seconds.") but all four mounts stayed alive, 81.6 MB in use, as without it. The cut did run (2,058 views a mount), so that fix is REFUTED, not just unproven; I had told her the cause was settled on the trace alone. L0c (nine releases, 03:30) was VOID: no window became key, so even the untouched control was freed. L0ca (the same nine in front, 03:37) was VOID too: the windows were key and the control was still freed, so "a window that has been key" is refuted as the cause. Two theories down; what differs between the rig that keeps pages and the one that doesn't is the open lead. L0c8/L0c8a (the page kept open twice as long, 03:43): freed again, so that is ruled out too. L0b (the ORIGINAL rig, unchanged, 03:42): freed 4 of 4, where it had kept 4 of 4 until 03:19 ⇒ keeping depends on a state of the machine, not yet named. The Debug defaults are ruled out by my own exports. At 06:28, after a walk, the same rig KEPT again ("✔ Test run with 10 tests in 1 suite passed after 30.580 seconds.", 81.6 MB in use). System Events is ruled out from the system log. The nine releases ran again in that state with a valid control (06:29): ALL NINE kept the page, so none is the fix. In that state the find-bar test records its misroute again: ONE state of the Mac causes both (this explains A1's flips). Also ruled out: the pasteboard, the host's own window, and every helper process I compared. What switches it is UNKNOWN; a 25-second read (L0b) says which state the Mac is in.
- VX-1323 batch 4, 05:27: "✘ Test run with 296 tests in 29 suites failed after 64.572 seconds with 5 issues." (theThreeFacesSpeakTheOneHome, theRoundOneLaneFixesAreWiredAtTheirDoors: two older source-text pins, VX-45's and VX-1037's, over lines batch 4 changed on purpose; the pins are being moved, each to be shown red again, and the 29 types run whole again). Rerun 05:56: "✔ Test run with 296 tests in 29 suites passed after 63.698 seconds."; with each thing the pins guard broken on purpose, exactly those two went red.
- VX-1324's alarm, 05:07: its legs passed, but its own check caught the line reading 12.6 MiB in use against the outside read's 997K; corrected, rerun, all checks hold.

- VX-1170's round 1 window, 06:00: one leg ran 0 tests (a wrong path); no verdict was read from it, and it was run again.

- VX-1323's batch 4 walk, 06:08: two faults every test had missed: the sentence explaining a gathering that can't show anything is cut off on the Outline face, and deleting that gathering from its own page leaves an empty page behind. Both fixed; a third cold round is reading those fixes (asked by me at 06:56: they had landed after round 2, unread), and a re-walk is owed. ROUND 3 FOUND A MAJOR in them (07:0x): any way of sending an open book to the Trash left its page as an empty shell, this run's own tag delete included; fixed for every road. ROUND 4 (0 major) then found the PHONE had the same fault by its tag delete; fixed; its two tests fail without the fix and pass with it ("✔ Test run with 108 tests in 20 suites passed after 151.440 seconds."), and round 5 found nothing major.

- VX-1170's walk, part A, 06:52–07:44: four faults in the real app that every test had passed over. (1) F-W-3: find opened just as a note's Takes board arrives, typing at once, writes the search word INTO HER TAKE, 3 of 8 tries (first reported as 4; the trace re-read the captures), and can lose letters; VX-1170 would have closed VX-1293 and filed this as a Medium ticket, I kept it open for her; traced at 08:1x and a cure is being built (P-1170-6, hers to confirm or reverse). (2) F-W-2: the header's "make outline note" still makes two notes on a double press, though its new tests are green. (Traced 08:0x: the guard works as ruled, only while the first note is being made; a real double press is slower than that. Now a question for her, VX-789.) (3) F-W-4: "close all" on a deep stack leaves the page blank for at least 5.5 s. (4) F-W-1: Compare's first opening drew six panes at the wrong height for about 1 ms, once. Compared with main at 08:07: (1) is WORSE on main (3 of 4 whole words into the take at the fast pace, one lost; the branch 0 whole words, 1 of 8 split); (3) is the same on main, filed as VX-1376. The cure for (1) ran at 09:32: every board pin green and the revert red as predicted, BUT the new code had two faults of its own, caught by its own tests (an accented letter doubled while the keys were held; the listener left in place after the hold). Both fixed and rerun at 10:00: "━ Test run with 35 tests in 4 suites passed after 28.089 seconds with 1 known issue."; without the fix, exactly the predicted tests failed. ROUND 3 FOUND A MAJOR in the cure at 10:2x: Return, Shift-Return and Escape typed while the keys are held were replayed wrongly, and letters behind an Escape were lost; also, the clipboard test would have dropped an image or file she had copied. Fixed; ROUND 4 closed the ladder with nothing major, its last nine small fixes read by VX-1170's orchestrator alone. The window ran at 12:00: without the cure exactly the twelve predicted tests failed ("✘ Test run with 46 tests in 4 suites failed after 37.220 seconds with 23 issues (including 1 known issue)."); with it all passed but ONE new test, which failed with the cure and passed without it, so it proved nothing and was REMOVED (two other tests cover that case). RE-WALK in the real app, 12:24: 19 of 20. Every word reached the find field and the note never changed, but an accented letter typed in the first moment after ⌘F lost its accent, 3 of 3, which FAILED that rep's pre-written criterion. It goes in as a known limit on VX-1293, told to her at 12:3x. [Filled in by the closing session: no answer yet; it is decision 2 on the page above.]

- VX-1323 after round 3, 07:46: "✘ Test run with 319 tests in 34 suites failed after 118.951 seconds with 4 issues." = its two new sentence pins, both voices; the test's own recorder held nothing (its reading, not proven: a mend from round 3 drops the record). I let its walk go on to look at the real page: ten pictures show both sentences whole in both voices, so the fault is in the test's recorder. Leg A ran whole after the mend, 09:09: RED AGAIN, "✘ Test run with 322 tests in 34 suites failed after 143.488 seconds with 6 issues.", the same three pins; alone at load 4 the same. Its first explanation was incomplete. A diagnostic at 09:30 showed the page draws the sentence whole inside the test too, and exactly how the test's recorder loses it; the recorder is being repaired, and the pins' own expectations stand. 23 pictures at 09:45 then showed the longest sentence was still cut on the other three pages in a narrower window; fixed. CLOSED 10:27: "✔ Test run with 362 tests in 40 suites passed after 115.442 seconds."; without the fixes each sentence test failed for being cut off. Its phone leg beside it ran only 2 of 4 named suites (two names were file names, dropped silently); it was not counted; the real types ran at 08:05: "✔ Test run with 40 tests in 11 suites passed after 11.282 seconds."

### D. Withdrawn or dropped
VX-784's fix (DX on the revert: "✘ Test run with 305 tests in 49 suites failed after 246.374 seconds with 11 issues (including 1 known issue)." = revert-expected only ⇒ the fix caused the margin-grid and three find-bar reds; ticket stays open with the trace) · the fold's heal (VX-1325, hers) · VX-1349 closed as a misreading, no bug · the gate-2 teardown in two vx-1232 suites (never built green).

- At her word (03:22): VX-1324's timed legs, template part B and all phone windows are PARKED unmeasured; every saving in them stays a prediction.

### E. Weaker than it reads
1. VX-1170's click pin is whole only with the app in front; a background gate runs it reduced.
2. The VX-788 flicker was NEVER reproduced by any test, on old code either.
   SINCE 06:05 one reading came close (F-1170-17): three re-made Compare panes stood at the wrong starting height for about 4 ms, once in 206 readings, not when run again alone. Five more runs at 06:45: ONE showed it again (both toggle-on cases, 4–5 ms, one drawn pass); the other four clean. VX-1170 proposed closing VX-787 with a reworded sentence and a ticket for the trace; I kept it open for her, because it is what's left of her own report (VX-757, Compare's "track paragraphs" toggle). RECORDED at 07:xx in the real app: 24 toggles at 120 Hz, 666 frames, no frame with a wrong height (`App/Variorum/DerivedData/vx1170-evidence/a1-toggle20.mov` in the main checkout).
3. VX-1270 (her "takes a second"): measured 0.49–0.55 s over six drops; "her second was load" rests on ONE slow drop (~2.1 s at load 54).
4. The find-bar test's mark claims certainty; main's code shows rep 1 is pace-sensitive.
5. VX-1170's VX-770-era bisect step gave NO VERDICT (VX-604 launch issue); 4 of 6 old trees don't compile from public history.
6. Crash cause VX-1363: the table is measured from outside; "the suite fills it" is still a reading until the probe.

7. The end-of-run table reading (VX-1363's alarm) is checked against an outside read up to the 256 MiB step (06:37, with four pages kept); only the last step, 1 GiB, is unchecked. Its 1 GiB ceiling is an outside reading.

### F. Not checked, or reduced
- Wings: nobody looked at a mixed-wing bulk pick, a real Move Everything, multi-colour dots in Cards/Timeline (→ VX-1286).
- VX-1232: K4 Settings ring; F1t–F3t match list in Terminal; H1 hint fade; G3; OLD "before" pictures. The Open list's row drag is DEAD (3 takes) → VX-1337.
- VX-1232 no phone leg (I verified: nothing in Shared/, VariorumMobile; the one core file comment-only).
- Review depth: the fold (a `Sync/` diff) closed at ONE round, 0 major. VX-1232: round 2's major typed by its orchestrator and read by round 3; round 3's final fixes had only its orchestrator's line-by-line check.
- The keychain was not compared after the old host opened the dev store (ruled out by reading the code).
- VX-1324 at its cutover (02:20), by its own table: every timing leg and everything on the phone has NEVER run, so each saving is still a prediction; its walk-helper changes were never tried in a live walk; `first-run-walk.sh --self-test` was refused by the auto-mode check and not run.
- VX-1323's walk: every face was read from accessibility; words-guard (VX-1333) withheld every capture, so NOBODY has seen the delete confirms, the pane's line or the sweep as a picture. For her hands (VX-1286).
- VX-1323's phone window, 05:36: "━ Test run with 420 tests in 78 suites passed after 465.904 seconds with 6 known issues.", but xcodebuild then hung ten minutes and was stopped by its own PID, so there is no EXECUTE line behind that result.
- EVERY in-front gate tonight (Wings' merge, the fold's merge, VX-1232's three runs) SKIPS one test that only runs with the app in the background: `TagColorEscapeTests.escapeAddressedToThePopoversOwnWindowAbandonsTheDraft` (QUESTIONS #295 (b)). It was not run beside any of them; Wings and the fold merged without it. Found 06:15. CLOSED 06:40: run in the normal host on VX-1232's build, which holds all three efforts' code; 4 of 4 passed, that test executed.
- VX-1170's acceptance walk will not stage the two-grapheme callout (U7-W1): the only road needs a custody-class key unwrap, refused. Its hosted pins stand; the look is hers (VX-1286).
- VX-1170's walk, closed 08:56: not driven: the Takes filter's apply (synthetic clicks don't reach its popover) and the two-grapheme glyph; both on VX-1286 for her hands.
- VX-1323's ladder closed at its cap of five rounds (0 major in rounds 4 and 5). The repair of the recorder behind its three sentence pins comes after the last round, so no round reads it: its orchestrator and one separate sanity pass do.
- VX-1323 on the phone: the page leaving after a tag delete is unproven on one road (a note open over the gathering's page, then Settings, delete, Back). Hers, on a device.

### G. Broken quiet, and other incidents
- 08:04:28–41: vx-1232's look driver, with no claim, posted real pointer events into vx-1170's window. 16 repetitions excluded and re-run ("✔ Test run with 5 tests in 3 suites passed after 158.841 seconds."). Rule since: no pointer tool outside a held claim, not even a dry run.
- 04:43: vx-1170's oldest bisect host OPENED the dev store; the guard caught it; restored from my copy, re-compared unchanged.
- Builds inside a quiet: vx-1086 15:13 (load 7.6→31; legs accepted) · a SIGSTOPped xcodebuild kept compiling ~15:40 · vx-1186 ~20:58 (minutes, inside vx-1232's phase B; its loads read 2.9/2.4) · vx-1324 21:55 (inside F3's start; partly mine).
- 09:05–14:35: the weekly usage limit stopped every session; an app was left open and the dev store in Terminal; a claim lapsed mid-walk. Nothing lost.
- 02:21: vx-1323's window was closed by accident; its batch 5 implementer was cut off mid-command. All work was committed and pushed (2d1e8e52e, clean tree).
- ~03:10: in vx-1323's walk a right-click meant for a tag row landed on a Bookcase row; its menu was dismissed with Esc, nothing pressed.

### H. My own mistakes
1. GO #44 said "nothing building" before I had read my own check. Corrected at once.
2. I never sent vx-1324 the 21:49 quiet as its own message, so it built inside it.
3. I told her the crash was memory; it is a fixed table. Corrected.
4. I passed on per-suite "keeps" that were peaks.
5. GO #5 at load ~155 (four builds at once); one pin there came out hollow, which the load did not cause.
6. I let the fold assume its gate had moved the dev store to v1_40; checked late, false.
7. At 02:40 I told her the test app was "still running"; it was the relaunched host, the crash was six minutes old. I had counted processes without reading the crash folder.
8. I told her and two sessions that vx-1232's 76 extra tests pushed the run over the limit and that main had ~1% left. Wrong: both crashes came ~6,000 tests in, where Wings and the fold had passed; the state of the Mac decides it. I also had vx-1232 delete b4g2, which a rerun could have used.
9. I accepted three in-front gates without asking for the background-only test beside them.

### I. My calls she may want to undo
vmmap never inside a gate · frozen gate tips · harness timings always behind feature work · the closed efforts' global DerivedData and two leftover Debug width keys deleted · vx-1232's comment sites folded into its gate tip instead of a second PR.

**Added 12-14 14:05 (section H, mistake 11):** I used the find-bar test's forced misroute as a second reader of the Mac's state (log, VX-1363, told Lillian). W4 printed 0 of 5 misrouted between two KEPT rig reads (13:45:57, 13:59:15): not a reliable reader. W4's five forced reps were GREEN on the revert, so only the narrowed-window pin witnesses the cure there. "✘ Test run with 21 tests in 1 suite failed after 53.619 seconds with 2 issues (including 1 known issue)." Deviation: B2's kept diff applied with git apply -C0.

### 2026-12-22 — the closing session's entries ("I" is the session that ran VX-1387)

**Let through.**
- **The shared gate's one red was read as a flake, on a line I added to the list myself** (A-1387-11). The summary line: "IN 4 PARTS, tree 13220346c (clean): 7225 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7191 of at least 7191 (1806 + 1789 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 1, known issues 16; thin margin: none; VERDICT: RED (1) — part 1 RED". Part 1: "✘ Test run with 1808 tests in 326 suites failed after 593.375 seconds with 10 issues (including 9 known issues)." The failure: `BookViewTests.realizationCostStaysFlatAsTheReadingGrows()`, 295.43 ms against a limit of 269.6. Traced: no changed file is on its road; sixteen kept runs show margins of 2.4 to 51 ms; it failed once before, on 2026-12-14 (B1 above). Alone, in front, on the same products, right after: three passes of three. Never green: passed with one named flake. The line on `notes/KnownFlakes.md` is PROVISIONAL and hers to strike; VX-1388 is the ticket.
- **One gate for three pull requests**, at her ruling (A2c above). Checked after the third merge.
- **Nothing was waived.** Her earlier yeses on the find-bar test were not used: the gate's only failure was the timing check, and no find-bar test failed.

**Gates that failed, and reruns.**
- **The rehearsal (05:28–06:18, a provisional tree, not the gate): whole, no crash, THREE reds**, all Takes & Compare's: `PanePublishDoorTests.everyPaneStateWriteLeavesThroughThePublishDoor`, `StatusSeamVocabularyTests.theBoardsStatusLineIsWrittenOnlyThroughItsClassedDoors`, `TutorialCurrencyTests.theStartHereLessonsChromeWordsAreTheBuildsOwn`. Three source-text checks that the effort's later units had outrun and that none of its last targeted legs ran. Fixed on its branch (four files, ten lines: two locals renamed, a count, a source string, a comment): "━ Test run with 115 tests in 8 suites passed after 108.691 seconds with 1 known issue."; one scoped cold review, nothing major. The gate was then built fresh on the final tree.
- **The gate's part 1**, above. Parts 2 to 4: "━ Test run with 1811 tests in 294 suites passed after 809.539 seconds with 6 known issues." · "✔ Test run with 1805 tests in 353 suites passed after 737.549 seconds." · "━ Test run with 1816 tests in 300 suites passed after 716.196 seconds with 1 known issue."

**Reds met on the way.**
- VX-1385's pins, red on the old code as meant: "✘ Test run with 7 tests in 1 suite failed after 3.279 seconds with 9 issues."
- The first use test with the real Codex client stopped itself: two single keys were pressed on the Pro's keyboard while it stood between acts (05:19:52, 05:24:20). Nothing was half done. The second ran under a rule I made (a lone event between acts is written down and waited out; QUESTIONS #303 (d)) and met no event.

**Weaker than it reads.**
- The real Codex client was proven at the Debug door on the test library only, by her fence. Her own setup and her real library's door are untried (VX-1286).
- The run driver's stop of a hung `xcodebuild` has only its headless checks behind it: the phone run that closed VX-1313 met no hang.
- VX-1363 is not fixed. The split keeps the table under its ceiling (the fullest part held 370.0 MiB in use, its highest page at 473.0 MiB of 1,024). Two rig reads were taken: KEPT at 05:18 ("✔ Test run with 10 tests in 1 suite passed after 30.953 seconds.") and FREED at 06:45 ("✔ Test run with 10 tests in 1 suite passed after 19.573 seconds."). The rehearsal began after the first and the gate after the second, and in both runs the parts' tables grew to hundreds of MiB all the same, so a read at a run's start does not say what the run itself met. What switches the state was not looked for.
- The four parts are cut by test count, and a part's table reading depends on which suites it holds. Two whole runs in parts are all the evidence there is.

**Not checked, or reduced.**
- Review depth: VX-1387's ladder closed at ONE round (0 blocker, 0 major, 5 minor, 4 nits; all nine fixed with their pins and read line by line by me, not by a second reviewer). Takes & Compare's last ten lines had one scoped round.
- The first use test ran on a product from before the review's last fix; it was repeated whole on the final product, and only the second counts.
- The three efforts' closing texts (the FOR A LATER READER sections, the handoffs, the canon lines) were written by one implementer session and landed by another; I read each main commit's file list and its non-notes diff (empty each time), not every sentence.
- At the last merge, `notes/MCPSpec.md` conflicted (two contract lines in one long paragraph: this run's and Takes & Compare's). Resolved by keeping both sides' sentences whole; I compared the result against each side myself. Code was not involved, and main's code still equals the tested tree.
- `first-run-walk.sh`'s new press handling has not met a live walk (VX-1310 stays open for it).
- The one test that runs only in the background (`TagColorEscapeTests`) ran beside the gate in a normal host: "✔ Test run with 4 tests in 1 suite passed after 3.583 seconds."

**Incidents.**
- Her real app was open at the start. I asked, put up the signal and did the work that needs no screen. She quit it herself at 05:14. I never touched it.
- Two key presses from the Pro's own keyboard during the first use test, above. Not explained.

**My own mistakes.**
1. My trace of the rehearsal's first red was one local short: I ruled one rename where the check's own message said three writes with one inside. The implementer stopped and returned; the second ruling fixed it.
2. I wrote in Takes & Compare's record that no targeted leg had run the first red's suite. False: an earlier leg had, before the offending lines arrived. Corrected in place by the scoped review's finding.
3. Two clock times written from memory were about eleven minutes off. Corrected from the run's own files.
4. I ran the first use test before the review had closed, so it had to be repeated.
5. One Linear relation typed from a remembered id was wrong; I dropped it and named the ticket in words.

**My calls she may want to undo.**
- The provisional flake line, and reading the gate through it.
- The rule for a lone key press during a walk.
- The whole phone suite joining the gate (her December plan for Takes & Compare had left it out).
- Canon typed by me under her ruling of 2026-12-21: the one sentence in CLAUDE.md's Commands. And `notes/MCPSpec.md`'s handshake line for VX-1385.
- VX-1313 closed on a run that met no hang; VX-1363 left open in "Needs Lillian"; VX-1266, VX-1297, VX-1298 and VX-964 parked under the test-harness umbrella with the reason on each.
- The cleanup, below.

## Merges

Eight in the wave. The first five are dec11's; the last three are the closing session's and share one gate.

| # | When | What | Merge | The gate, in the run's own line |
|---|---|---|---|---|
| 1 | 12-13 | Wings (VX-1086), PR #79 | `f3cd1951a` | "━ Test run with 7024 tests in 1231 suites passed after 2813.390 seconds with 15 known issues." |
| 2 | 12-13 | The tag fold (VX-1186), PR #80 | `3fa5cc415` | RED, merged at her word: "✘ Test run with 7029 tests in 1231 suites failed after 2766.239 seconds with 16 issues (including 15 known issues)." The one failure: the find-bar test (A1). |
| 3 | 12-14 | Lanes & tags polish, round 2 (VX-1232), PR #81 | `f0ad0d096` | Passed on her word with one failure named: "✘ Test run with 7105 tests in 1247 suites failed after 2890.846 seconds with 15 issues (including 14 known issues)." (B3). Its first two gates crashed (B1, B2). |
| 4 | 12-14 | Tag delete (VX-1323), PR #84 | `d22abbc6e` | Passed on her word with one failure named: "✘ Test run with 7150 tests in 1250 suites failed after 2908.399 seconds with 15 issues (including 14 known issues)." (A2b). |
| 5 | 12-14 | The graph-table alarm (VX-1363's), PR #82 | `478098b03` | One test file; its leg: "✔ Test run with 13 tests in 4 suites passed after 6.323 seconds." No whole run of its own. |
| 6 | 12-22 | Takes & Compare follow-ups (VX-1170), PR #85 | `4a4951672` | The shared gate, below. |
| 7 | 12-22 | The harness tools that ran green (VX-1324), PR #83 | `53e200587` | The shared gate. |
| 8 | 12-22 | Closing wave 2 (VX-1387), PR #86 | `6a45c780c` | The shared gate. |

**The shared gate** (tree `13220346c`, built fresh after the restart, 06:36–08:01; the full record is `notes/plans/vx-1387/shared-run.md`). Passed with one named flake: `BookViewTests.realizationCostStaysFlatAsTheReadingGrows()`.
- The Mac, in four parts, app in front: the summary line and the four parts' lines are in the ledger above. Every close: "verdict: held the front". No crash report.
- Core, the MCP product first: "✔ Test run with 956 tests in 166 suites passed after 44.199 seconds." · "━ Test run with 4814 tests in 675 suites passed after 191.527 seconds with 15 known issues."
- The phone, whole: "━ Test run with 1346 tests in 243 suites passed after 936.447 seconds with 6 known issues."
- The real Codex client at the Debug door: `"status":"ready"`, `"error":null`.
- Main after the merges equals the tree file for file.

## Stage numbers and timeline

From `stage.log`: 333 claims between 2026-12-13 03:01 and 2026-12-22 08:01; two expired. By holder: dec11 52 holds of its own and 139 on the sessions' behalf; vx-1324 48, vx-1170 29, vx-1232 28, vx-1323 16, vx-1086 9, vx-1186 4; the closing session 8.

- **12-13 03:01** the window opens. Four efforts start: Wings, the tag fold (holding the one `Sync/` slot), Takes & Compare, the lanes polish. Tag delete and the harness run start later, as planned.
- **12-13 evening** Wings merges. The fold's gate fails on the find-bar test alone; it merges at her word.
- **12-14 00:58 and 02:34** the lanes polish's first two gates end in the same crash of the test app (VX-1363). The third runs whole at 03:59.
- **12-14 02:51 onward** the hunt for the crash's cause: two theories refuted, then a state of the Mac found that decides it, read by a 25-second rig.
- **12-14 10:45 to 11:52** the lanes polish, tag delete and the alarm merge, at her words of that morning.
- **12-14 12:45** the combined gate for the last two efforts does not start: the Mac is in the keeping state. dec11 asks to split the run. Twenty-three reads to 12-15 15:41, all KEPT, and no answer.
- **12-21** the Mac is restarted. Her rulings of that day: the whole Mac run in separate processes from now on; the Codex fix and the board fix join the closing run.
- **12-22 04:20** the closing session starts and waits for her to quit her app (05:14). 05:18 a rig read, then the use test. 05:28–06:18 the rehearsal. 06:31 Takes & Compare's fix leg. 06:45–08:01 the gate. Then the three merges, the first snapshot, and this.

## Calls made

dec11's are in section I of the ledger. The closing session's:

- **Four parts**, cut by test count at whole suites, every part with the app in front, the five instrument tests in every part and counted once. A part is run again only for want of a reading or because its app lost the front. The driver is new (`Tools/hosted-run-parts`), built on this run's branch on top of PR #83's branch, because the single-run driver it wraps lived there.
- **One rehearsal before the gate**, on a provisional tree, to learn the driver's behaviour without spending the gate. It found the three reds.
- **The gate tree was thrown away** after the merges. Its commit is kept reachable on the Pro only, under the local ref `refs/kept/vx-1387-shared-gate`, so the equality command in the records still runs there. It can be rebuilt anywhere: `05bff5a94` merged into `53f70a746`, tree `68616628b693`.
- **The order of the closeouts:** each effort's ledgers landed on main right after its own merge, by one closer session, read and pushed by me.
- **Linear:** the seven 1.7 labels were left exactly as found; nothing was relabelled.

## What went wrong, honestly

- The wave sat stranded for a week on one unanswered question (the split), with two finished efforts unmerged. The coordinator kept reading the rig every few hours and could do nothing else. A question that blocks a merge needs a louder road to her than a line in a chat she is not reading.
- Three of the wave's gates were let through with a named failure. Each was her word and each is quoted, but the find-bar test could fail on main for nine days, because its cure was in the last effort to merge.
- Takes & Compare reached its gate with three failing source-text checks of its own. Its targeted legs had been chosen by changed test file, not by what the changed source lines are read by. The rule exists (the closeout's "suites that exercise every changed source file"); it was not applied to the last units.
- The closing session made five mistakes of its own, listed in the ledger. None reached main.
- The handoff pile is the thing she named as taxing, and this wave adds seven effort handoffs and three QUESTIONS bundles. The one page at the top is the attempt to make that readable; it does not make it smaller.

## Cleanup: what went, what was kept, and why

An inventory was written first; nothing live was touched. No build, test or Variorum app was running. Free space on the Pro's data volume went from 81 GB to 122 GB.

**Removed.**
- Six worktrees, each clean and fully pushed: Takes & Compare's and its December gate tree, the two harness checkouts, this run's, and the shared gate tree.
- Three merged branches, local and on GitHub: `vx-1170-takes-compare-follow-ups`, `vx-1324-what-ran-green`, `vx-1387-closing-wave-2`.
- The coordinator's 37 entries under `~/.variorum/`: its exports of the Debug app's settings and its copy of the test library (6.5 MB in all).
- 312 orphaned build folders in Xcode's global DerivedData, all dated inside the wave.

**Kept.**
- `~/dev/variorum-vx-1324-pin4` (3.6 GB): the only checkout the VX-1363 rig runs from. It goes when that ticket closes or parks (decision 3).
- The branch `vx-1324-test-harness-part-three`, local and on GitHub: the parked harness work, never merged or reviewed (VX-1365).
- In the main checkout's ignored `App/Variorum/DerivedData/`:
  - `vx1387-evidence/` (18 MB): the gate's result files, every part's console log, the three alone runs, and the two use tests' walk logs. For VX-1388 (the red's log) and VX-1310.
  - `vx1170-evidence/` (105 MB): for VX-784, VX-1376, VX-1018 and VX-1293.
  - `vx1260-evidence/` (10 GB), `vx1186-evidence/`, `vx1323-evidence/`: each holds a failing find-bar run; they go when VX-1293 closes.
  - `vx-1232-evidence/` (1.7 GB) and `vx1324-evidence/`: the crash logs and the rig's probes; they go with VX-1363.
  - `vx1261-evidence/` (VX-499) and `vx1233-evidence/` (VX-1287).
- The one Xcode DerivedData folder that belongs to the main checkout's own project.
- Her real library's one safety copy.

**Not mine, not touched:** `~/dev/variorum-vm-271` and its branch; the other sessions live on this Mac and their folders; and `origin/vx-1236-course-findings-intake`, a branch from before this wave whose pull request merged on 2026-12-06 — listed here for her, since it looks like a leftover.

## Process notes

- **A whole Mac gate is `Tools/hosted-run-parts run` now**, and its result file is the gate's. A gate line quotes the summary line and each part's own line.
- **Read a failing check's own count before ruling on it.** One rename was ruled where the message named three writes.
- **Clock times come from `date` or a run's files**, never from memory.
- **A targeted leg is chosen by what reads the changed source**, not by which test files changed: source-text checks (the vocabulary, publish-door and tutorial-currency families) belong in every window that touches the files they read.
- **A use test waits for the review to close.** A fix after it means doing it twice.
- **`Tools/vx sync` is safe again**; the bout-start snapshot is back to "commit and push at once".
