# VX-1397 — the orchestrator's look at today's split, and two additions to batch 0

*Written 2026-12-23 by the orchestrator while batch 0's implementer is live, as a file of its own so that nothing of the implementer's is touched. It folds into the run's record (`vx-1397-split-holds-still.md`) at the next seam.*

## 1. The look (2026-12-23, 23:22–23:25, the Debug app on the dev store, under the stage claim `vx-1397`)

The build: this branch's Debug app, whose app code is main's at `e5661b292`. The window: 1270 × 840 pt (a laptop-size window), dark, the sidebar shown, two panes of about 520 pt each. The notes: "vx1170 landing walk" (40 blocks) in the right pane, an untitled three-paragraph note dated 2026-11-06 in the left. Twelve captures, kept outside the repo. The machine was loaded by other builds, so these are shapes, never timings. Read by eye from the captures; every number below is approximate until batch 0 measures it.

| # | What was done | What the app did |
|---|---|---|
| 1 | The right pane active in Write, scrolled so P13 stood near the top, one word selected in P14. Then the LEFT pane made active (by its name line). | The right pane **jumped to the top of its note** (P01 at the top). Its header went from the masthead (title, "in no book", the icon row) to the one name line "vx1170 landing walk · write … click to edit": **the first line of prose moved up by about 53 pt**. Its bottom bar ("block 14/40 · block ▾ · more ▾") went away, so the text also ran lower. No selection showed. |
| 2 | The right pane made active again (by its name line, so no click landed in the text). | The place came back (P13 near the top, as left). **The selection did not**: no word was selected; the bar said block 14, so the caret's block was kept. |
| 3 | The same with the right pane in Takes (⌘2), the page at P12–P15. | Away: again **the page jumped to the top of the note**; the header became the name line "· takes"; the Takes tool row and its two-row bottom bar went away; **the prose column's left edge and measure changed** (the lines broke differently). Back: the place returned. |
| 4 | The left pane's note remembers Blocks. Made active, it mounts the Blocks workbench. | **The workbench is wider than its pane and draws outside it on both sides**: about 60 pt over the sidebar on its left (covering the Open list's shortcuts and the sidebar's title) and under the other pane on its right. Inactive, the same note is three paragraphs of plain prose, and the only sign of its mode is the word "blocks" in the name line. |

So, seen in the app and not only read in the code: leaving a pane loses its place at once (it does not wait for the return); the header and the bottom bar both change the text's frame; the selection is lost; Takes does not keep its geometry either; and VX-328's fault is not the Library's alone — a surface wider than its pane overflows it, and Blocks does it in the left pane.

Not looked at: Find, text undo, Read, Lenses, Compare, a side panel, two windows, the large-display width, the divider dragged. Those are batch 0's.

## 2. Addition to batch 0, part C — the overdraw is a class, measure the class

VX-328 named the Library in the right pane. The look found the Blocks workbench doing the same in the left pane. So part C widens:

- For every surface a pane can hold — the seven note modes (Write, Takes, Read, Lenses, Compare, Blocks, Canvas), the Library (List, Cards, Timeline, with and without its info panel), the Bookcase, a book in each of its modes, the Pool, Snippets, Archived, the Trash — find **the narrowest pane width at which it still draws inside its pane**, and what it does below that (overflows left, right or both; by how much; what it covers).
- Record it as one table: surface × its floor × what happens at the laptop-size split × at the large-display split, in both voices where the floor differs.
- The red pin states the invariant once, for every surface: **nothing a pane holds draws outside that pane's frame**, at either window size and with the divider at its extremes (`PaneLayout.minimumFraction`).
- Trace where the overflow comes from (a fixed or minimum width inside the surface that the pane does not enforce or clip), and in part D say what each build shape does about it. This table is what the question to the author about which modes are offered side by side will be asked from, so it must be complete.

## 3. An objection on the record, with its owner and its retest

An independent read of this wave's scope raised two things about this run. Both are recorded here with an owner and the retest that settles each; only that reader or a fresh reader closes them.

- **The objection:** the second build shape (both panes keep their surfaces mounted) buys a second full editor, with focus and undo problems of its own, and should not be built without a demonstrated need. **Owner:** the orchestrator, at the gate. **What settles it:** batch 0's measurements. The gate's ruling must name, property by property, what the mount rule can and cannot deliver for the done line (the header's height, the first visible line, the selection, Find, undo), and may choose the second shape only where the first is shown not to deliver. Part D of the brief already asks for this; the implementer's recommendation must answer this objection in its own words.
- **Where "done" could still fail:** the header, the place, Find and undo can all hold while a surface still draws over the other pane at a narrow divider. **Owner:** the orchestrator, at the acceptance walk. **The retest, added to the walk:** both tickets reproduced first; the divider dragged and the window resized; Write, Takes and the Library on either side; typing and undo in each pane; clipping, focus, each pane's own place, the inactive pane's read-only behaviour, and what happens when the note already showing is opened in the other pane (ruled: never the same note twice). Mode limits found are brought to the author.

## 4. A neighbour's test owed before either run is called done

The drags run (VX-1361) shares focus and selection with this one. Before either is called done, one drag beside the divider after a pane switch (then cancel, type, Find, undo) is tried on the other's branch. The wave coordinator is told when this run has a build worth trying that on.

## 5. The results predicted before the first run (written 2026-12-23, before any of batch 0's tests ran; asked for by the stage holder so the run is read against it)

The predictions are the orchestrator's, from the look in section 1, the batch's trace, and a reading of the pins. "Fit" is the window size: laptop (1270 × 840) or large (2560 × 1340).

**Part 1 — today's code (`clean`).**

| Test | Predicted | Why |
|---|---|---|
| `SplitFocusStabilityTests.theHeaderKeepsItsHeight` | RED, both fits | the masthead and the name line differ; the look read about 53 pt |
| `….theFirstVisibleLineStaysWhereItIs` | RED, both fits | the pane she leaves shows the top of its note |
| `….thePlaceSheScrolledTheWaitingPaneToIsWhereItOpens` | RED, both fits | nobody reads the read view's scroll place |
| `….theProseColumnKeepsItsEdgeAndItsMeasure` | laptop GREEN or red by a point or two; large RED | under about 736 pt of pane the two columns agree (the look saw the same line breaks at 520 pt); past it the read view runs the pane's full width |
| `….theSelectionIsThereWhenSheComesBack` | RED, both fits | the look: the selected word was not selected on return |
| `….findIsThereWhenSheComesBack` | RED, both fits | the bar lives in the editor's own scroll view, which is destroyed |
| `….commandZStillTakesOutWhatSheTypedBeforeSheLeft` | RED, both fits | the undo history is emptied when the editor is taken down |
| `SplitModeStabilityTests.aPaneComesBackInItsModeOnItsPage` | the mode GREEN in all twelve cases; the page GREEN for Write and Takes; Read, Lenses, Compare and Blocks NOT PREDICTED | the mode is remembered per note; the look saw Write's and Takes's place return; the other four were not looked at, so their first reading is the finding |
| `SplitPaneOverdrawTests.nothingAPaneHoldsDrawsOutsideItsPane` | RED for Blocks at the laptop fit at least; the other surfaces NOT PREDICTED | the look saw Blocks about 60 pt outside its pane on each side |
| `SplitPaneOverdrawTests.aBooksModesStayInsideAPaneOfTheSameShape` | NOT PREDICTED | not looked at |
| `SplitLibraryOverdrawTests.theLibraryStaysInsideItsPane` | GREEN | the trace's belief: VX-350's clip stopped the October sighting |
| `SplitFocusMeasurements.*`, `SplitSwitchMeasurements.*` | no verdict | they print and assert nothing about the split |

**Part 2 — the throwaway build `p1` (both panes kept mounted; nothing else changed).**

| Test | Predicted | Why |
|---|---|---|
| all seven of `SplitFocusStabilityTests`, both fits | GREEN | nothing is taken down, so nothing can move or be lost. Any red here is a finding against the second build shape and is read first |
| `PaneSplitDoorTests.aSplitWindowMountsExactlyOneDetailAndOneCommandHandler` | RED, by design | two details mount; this pin is what the real build must keep green by moving registration from "mounted" to "live" |
| the other tests of `PaneSplitDoorTests` | GREEN | they ask the doors, not the mount |

**Part 3 — the throwaway build `r350` (the Library's clip taken out).** `SplitLibraryOverdrawTests.theLibraryStaysInsideItsPane`: RED. Green here would mean VX-350's clip is not what stopped VX-328, and the trace is wrong.

**Times.** Two tests of `SplitSwitchMeasurements` print milliseconds (`theSwitchItself`, `whatASwitchCosts` at 120 and 1,200 blocks). They assert nothing. The machine was loaded tonight, so they are read as comparisons inside one run (how the cost grows from 120 to 1,200 blocks, today against `p1`), never as absolute numbers. If the gate's ruling turns on a time, that one type is run again in a quiet window first.

## 6. The results predicted before batch 0's second window (written 2026-12-24, before it ran)

The second window re-runs the corrected mode pins, runs the new waiting-pane pin for the first time, and reads a book's modes again (the first run's Study rows for a book were drawn in Terminal and were thrown away).

**Today's code (`clean`).**

| Test | Predicted | Why |
|---|---|---|
| `SplitModeStabilityTests.aPaneComesBackInItsModeOnItsPage` (now comparing the line she was reading) | Write GREEN at both sizes; Takes GREEN at both; Read, Lenses, Compare and Blocks RED at both | the first run: Write's own line came back exactly under the first-line pin, and the laptop case went red only on a raw scroll offset (2400.0 of 11538.0 against 2407.0 of 11546.0); the four other modes came back at the top of the note |
| `SplitModeStabilityTests.aWaitingPaneShowsItsOwnModeWhereSheLeftIt` (new: requirement Q-5) | RED in all twelve cases | a waiting pane shows the read view at the top of the note, or `ReadTakesView`, never the mode's own page |
| `SplitBookTests.aBooksModesStayInsideTheirPane` | RED in both voices | the first run: a book's Book mode spilled 67.5 pt at the laptop's even split |
| the book's live note (a measurement) | no verdict | it prints; read in the code: a book's live note loses its selection and undo when its pane waits |

**The throwaway build `p1` (both panes kept mounted).**

| Test | Predicted | Why |
|---|---|---|
| `aPaneComesBackInItsModeOnItsPage` | GREEN in all twelve cases | nothing is taken down. A red here is the finding that matters most: it would mean a mode does not hold still even when mounted, and unit U2 would be a different size |
| `aWaitingPaneShowsItsOwnModeWhereSheLeftIt` | GREEN in all twelve cases, with one caution | the same reason. The caution: in this build BOTH panes register as the one detail, so the instrument's mode door may reach the wrong pane; a red is first checked against that before it is read as the app's |

## 7. Batch 0's second window — the results, against section 6 (run by the orchestrator, 2026-12-24, 01:18 to 01:26, from the products set aside; the claim `vx-1397`)

The machine's load was 7 to 9 throughout. Nothing here is a time. Logs and result bundles: `notes/plans/vx-1397-screens/runs/part4-p1` and `part4-clean` (local).

**The throwaway build P-1 (both panes kept mounted), run first:** `✔ Test run with 2 tests in 1 suite passed after 180.561 seconds.` One type named (`SplitModeStabilityTests`), one executed, no skipped line.

- `aPaneComesBackInItsModeOnItsPage`: "with 12 test cases passed" — GREEN in all twelve, as predicted.
- `aWaitingPaneShowsItsOwnModeWhereSheLeftIt`: "with 12 test cases passed" — GREEN in all twelve, as predicted. **So a mounted board holds still, in every mode at both sizes, and U2's size stands.**

**Today's code (`clean`):** `✘ Test run with 4 tests in 2 suites failed after 229.288 seconds with 45 issues.` Two types named (`SplitModeStabilityTests`, `SplitBookTests`), two executed, no skipped line.

- `aPaneComesBackInItsModeOnItsPage` (now comparing the line she was reading): eight issues, all in Read, Lenses, Compare and Blocks, at both sizes; none in Write or Takes. As predicted. **The first window's unexplained case is settled:** Write at the laptop size is green once the case compares her line; the first run's red was the instrument comparing raw scroll offsets across a re-estimate of the note's height.
- `aWaitingPaneShowsItsOwnModeWhereSheLeftIt` (requirement Q-5): 35 issues, every one of the twelve cases failing. As predicted.
- `SplitBookTests.aBooksModesStayInsideTheirPane`: RED in both voices. As predicted. Its per-mode floors, Study included, are in the log's failure lines; U3 reads them from there.
- `SplitBookTests.aBooksLiveNoteAcrossASwitch` (a measurement; it passes and prints): **finding F-1 is now measured, not only read.** "book · active: live editor yes · selection {60, 24} · undo true"; "book · waiting: live editor no"; "book · active again: live editor yes · the same one false · selection {0, 0} · undo false". A book's live note loses its selection and its text undo when its pane waits; the page stays (offset 0.0 of 4183.0 throughout).

**Nothing went the other way.** With this window batch 0 is closed: every reading its brief asked for is taken, and the one unexplained case is explained.

## 8. The results predicted before batch U1a's run (written 2026-12-24, 04:26, before any of its tests ran)

**The batch's own code (the flag off in the app, as it ships):** all 432 types of `notes/plans/vx-1397/u1a-suites.txt` GREEN, in three parts: the six new pin types, the eleven types of the tutorial walk, and every existing type whose code names a type this batch changed — none of them edited. The reading rule for any red: it is a red gate, unless the test is one of the three on `notes/KnownFlakes.md` (the masthead's path chip and tag cluster, VX-499; a note minted from the Index arriving live, VX-1287; a book's realization cost, VX-1388) AND it passes alone right after; then the line says "passed with one named flake" and the sighting goes on its ticket the same day. No time is measured in this run.

**The three reverts** (each a throwaway build with part of the batch put back; each runs only the new pins' types). The prediction is the batch record's own table, "The behavioural reverts, named before any of them starts": under `v1` (mounted means live again), `v2` (each guard off, the verdict still delivered) and `v3` (the input unread), the pins that table names go RED and the rest of the new pins stay green. A named pin that stays GREEN under its revert is hollow for that row: it is recorded as hollow and not "fixed". One weakness is known before the run: `v2` turns thirteen guards off at once, so a pin's red there shows that it guards something in that set, not which one; each pin's failure message must show its own symptom, and the cold reviewer is asked to check the pairing.

## 9. Batch U1a's first stage window — the results, against section 8 (2026-12-24, 08:34 to 09:03, the claim `vx-1397`, the test app in front; run by the batch's implementer from the `clean` products)

Section 8 predicted every type green. **Two of the batch's new pins went the other way; no existing test did.**

| Part | The run's own line | Named → executed | The front | Restarts | Load |
|---|---|---|---|---|---|
| 1 (37 types, a quiet Mac) | `✘ Test run with 139 tests in 20 suites failed after 188.927 seconds with 3 issues (including 1 known issue).` — the second host's line only. Whole part, from the result bundle: 268 executed, 264 passed, 3 failed, 1 expected failure, 2 skipped | 37 → 40 suite starts (the 39 expected, one started again after the crash) | `ACTIVE-HOST\|CLOSE FAILED pid=88896 — no hold ran in this host process` — **RED BY NAME** | 1, at 08:40:30 | 2.14 → 2.22 |
| 2 (204 types, beside builds) | `━ Test run with 1302 tests in 208 suites passed after 532.579 seconds with 13 known issues.` | 204 → 208, as expected | `0 resign(s), 0 other app(s) took the front … verdict: held the front` | 0 | 4.31 → 15.16 |
| 3 (190 types, beside builds) | `✔ Test run with 1216 tests in 192 suites passed after 530.312 seconds.` | 190 → 192, as expected | `0 resign(s), 0 other app(s) took the front, 1 posted resign(s) not counted … verdict: held the front` | 0 | 16.42 → 21.76 |

**Part 1's three reds.**

1. `SplitPaneLivenessTests.aWaitingPanesPagesListenToNoArrow` — its wait failed ("the instrument never saw: the page"), and the pin then read past the end of an array in its own code (`SplitPaneLivenessTests.swift:237`). That trap killed the test host at 08:40 (the one crash report of the window, `Variorum-2026-12-24-084027.ips`; the crashed frames are in the test bundle). The crash is the pin's. WHY the page never showed is NOT traced: it can be the pin, or a waiting pane's paged Read not showing what it should.
2. `WaitingEditorTests.herTypingLandsAsThePaneStartsToWait` — "Expectation failed: !h.model.hasOpenTail". Her text reached the store as two blocks; whether the editor's tail is really still open, or the pin looked before the mint ran, is NOT traced. It bears on the ruling's condition (f).
3. `ActiveHostCloseTests.aRunAskedToBeActiveWasActiveFromTheHoldToHere` — follows from the restart.

Everything of part 1 that ran after 08:40:30 ran in a host nobody had brought to the front, so those passes do not count as in-front results: the whole part is owed again.

**Parts 2 and 3:** no red, no restart, no crash report newer than 08:45 (`Retired` included). The 13 known issues of part 2 are marks already inside existing tests (the comment panel's sheets, the read tier line for line); this batch edited no existing test and added no mark. The runner's own file for part 2 says "FEWER SUITES STARTED THAN NAMED" (202 of 204): a miscount of the console log — the result bundle holds a result for every one of the 204 and the run's line says 208. Four named types only skipped in this configuration and checked nothing (`BlockHistoryCommitsCaptureTests`, `DebugOracleSingletonWindowTests`, `NoteExportMenuGateTests`, `TakesMarginGridCaptureTests`).

**What this window settles and what it does not.** Settled: 394 existing test types that name the changed code pass on the batch, in front. Not settled: the 37 types of part 1 (red by name); the two red pins (each to be traced to the pin or to the app before any repair); and no new pin has yet been seen red on the old behaviour, because none of the three reverts has run. Next: the trace and repair, four builds, then two quiet turns (part 1 again; the reverts).

## 10. A freeze in the released app, met by batch U1a's second attempt at part 1 and then confirmed by hand (2026-12-24; ticket VX-1435)

**In the test run (10:57 to 11:08, the claim `vx-1397`).** Part 1 again did not finish: the test app froze at about 11:00 inside the repaired pin `aWaitingPanesPagesListenToNoArrow`, which this time did press Read's switch. The implementer stopped its own run through the runner at 11:07:48. No result line and no close line exist, so the part is red by name; from the console log, 127 passed, 0 failed, 1 skipped, 20 suites started of 37 named; no restart, no crash report; macOS wrote its own CPU report. SwiftUI's last words: "[Invalid Configuration] Geometry action is cycling between duplicate values." **This is not a failure of the batch's new pins:** the pin reached a freeze of the app's own. The reverts were not started.

**By hand, on the released code (11:23 to 11:33, the same claim; the orchestrator).** The build: a Debug build of 1.7 (17117, from `2d1cc8957`), whose Read, pages view and split are the released ones; the dev store; a window of 1270 × 840; two notes of the orchestrator's own, sixty paragraphs each, made through the app and deleted through it afterwards.

| Try | What was done | What the app did |
|---|---|---|
| 1 | Two notes side by side; in the ACTIVE (right) pane: the sidebar's Read (11:24:45), the switch's "read" (11:24:55), then "pages" (11:25:07) | Read and "read": fine, CPU 0. At "pages": 99–100% CPU in every reading (seven over 35 seconds, then a further minute and a half) and no answer for its window. **FROZEN.** |
| — | Two samples of the frozen process (11:26:07, 11:26:38) | the main thread inside `NotePagesView.body` → `flipBar` → `MastheadRowTwo.sizeThatFits` / `plan(width:)` → `TrailingFlow.sizeThatFits` / `plan(width:)` / `minimumLineWidth`: the pages' bottom bar laid out and never settling |
| — | `kill`, restart | ended on the ordinary kill; the restart opened on the Bookcase, CPU 0; both notes whole; the note reopened in Read ▸ read ▸ CONTINUOUS — the pages choice was not remembered, so no second freeze by itself |
| 2 | ONE note, no split, the same window size: "pages" (11:28:07) | no freeze, CPU 0 |
| 3 | That note left in pages; the window narrowed to 950, then to 760 | no freeze at either width |
| 4 | Open Beside again; back into the pane left in pages (11:30:31) | it came back as "continuous"; no freeze |
| 5 | "pages" pressed in that LEFT pane of the split (11:31:15) | **FROZEN** again: 98–100% CPU in six readings, no answer |

So: **2 of 2 in a split, once in each pane; 0 of 1 with one note; not by narrowing a single window to 760.** Not tried: a short note; a single window narrower than 760; whether 1.6 has it. Nothing was lost in these tries (no typing was pending); words typed in the other pane in the moments before the freeze were not tested. The board was searched for an existing ticket (a hang or a layout cycle in Read's pages): none; the nearest neighbour is VX-1125. Filed as **VX-1435** (Bug, Confirmed, High proposed, Needs Lillian); the wave coordinator and the stage holder were told at once. **Its fix is not in this run unless the author says so.**

**What it means for this batch.** The implementer's change to that view is cleared. The pin that met the freeze cannot press "pages" inside a split until VX-1435 is fixed: it is reworked to prove its invariant (a waiting pane's pages listen to no arrow key) on the pages view mounted alone with the verdict handed in, and its in-split case stays in the file, disabled by name for VX-1435, so it shows in the skipped lines and comes back with that fix. Part 1 and the three reverts are owed again on the rebuilt products.

**Two more tries on the released code (11:53 to 11:57, the same claim, the walk kit's guard on every act).**

| Try | What was done | What the app did |
|---|---|---|
| 6, words typed before the freeze | Two sixty-paragraph notes side by side; the right one in Read ▸ read. A token typed into the LEFT note (Write), last key 11:54:50. A click on the place of "pages" in the right note at 11:54:53 only made that pane active; the second click, at 11:54:56, pressed "pages" | **FROZEN** (99% CPU in every reading). The store's write-ahead file was last written at 11:54:50 — the same second as the last key, before the change of pane and before the press — and was not written again while frozen (read at 11:55:16). Plain kill at 11:55:16; clean restart; **the left note opened with the whole token in place.** So the save was the app's own, within a second of the typing |
| 7, short notes | Two notes of three paragraphs side by side; Read, "read", "pages" (11:56:38) | **FROZEN** (99–100% CPU in four readings, no answer). Plain kill, clean restart |

So on the released code: **4 of 4 in a split** (two long, once per pane; one long with typing; one short), 0 of 1 with one note. A note's length does not matter, and typing is not lost beyond its last second. The four notes of these tries were deleted through the app. VX-1435 carries both results.

**One more try on the released code, asked for by the orchestrator after a reading of the code (14:57 to 15:00, the claim `vx-1397`).** The reading: Read's index column sizes itself from the width its row took (`Core/Views/SideColumn.swift`), so the freeze might be the pane's width alone, and one note in a narrow window might freeze too. **The try says no.**

| Try | What was done | What the app did |
|---|---|---|
| 8, one note, narrow | One sixty-paragraph note, no split; Read, "read", "pages" at 1270 wide (14:58:29); the window narrowed straight to 700 while in pages (14:58:41; it accepted 700); then "continuous" and "pages" pressed again at 700 (14:59:19) | No freeze at any step: CPU 0 to 0.7, the window answers. At 700 the surface is drawn wider than its room (the index column over the sidebar's edge, the page cut at the right): it overflows, it does not loop |

A pane in a 700-wide window is about 470 pt, narrower than a split's 519, so **width alone is not the cause; the split is.** What in the split does it is not traced. A correction to this file's earlier sentence about the samples: the frames named there (`NotePagesView.body` and `flipBar`; `MastheadRowTwo` and `TrailingFlow`) are what the main thread was re-doing in each turn of the loop — the pages view's body evaluated again, and the note's masthead row laid out again — and they are not one nested call; the bar itself holds neither of those two layouts. The app opened in another study's wing (MNU); Home was chosen and read back before the note was made, and the app was left on Home's Bookcase.

## 11. Batch U1a's last stage window — part 1 again, then red on the old code (2026-12-24, 16:16 to 16:36, the claim `vx-1397`, a quiet Mac, the test app in front; run by the orchestrator from the set-aside products with the batch's own scripts and a ceiling watcher)

Every leg closed "0 resign(s), 0 other app(s) took the front … verdict: held the front"; no restart, no crash report, no crash window, no hang. Logs and bundles: `notes/plans/vx-1397-screens/runs/u1a/part-1-third`, `red-v1`, `red-v2`, `red-v3` (local).

**Part 1, the batch's own code (`clean`, load 3.56 → 4.80):** `━ Test run with 271 tests in 39 suites passed after 458.626 seconds with 1 known issue.` 37 types named, 39 suites executed (the runner's two beside them); from the bundle, 268 executed, 267 passed, 0 failed, 1 expected failure, 3 skipped. **As predicted (section 8): green.** The known issue is `TakesFindBoardTests.escWithNoBuiltPaneForTheRingIsANamedBoundary`, a mark already inside that existing test; this batch added no mark and edited no existing test. Skipped by name: `aWaitingPanesPagesListenToNoArrow` ("paged Read freezes beside a second note (VX-1435); this case returns with that fix") and two trace tests that always skip. **With parts 2 and 3 of the first window, all 431 types of the batch's list have now passed with the test app in front.**

**The three reverts** (each a throwaway build with part of the batch put back; reds are the expected result; read against the batch record's table, "The behavioural reverts, named before any of them starts").

| Revert | The run's own line | As named | The other way |
|---|---|---|---|
| `v1`, mounted means live (load 4.60 → 3.59) | `✘ Test run with 43 tests in 8 suites failed after 265.272 seconds with 198 issues.` 26 failed, 16 passed, 1 skipped | Red: four of the five per-note latch pins (the fifth, about one surface, green as named); in `SplitPaneLivenessTests` the registration, the boards' claims, the keyboard (both pins), the tray, the menus' facts, the surface born waiting; in `WaitingEditorTests` every pin but the caret-selection-history one; the windows pin with the flag true at both sizes, and not with it false; `PaneVerdictTests`' two. Green as named: the views' identity, the pages alone | `aBoardsRingIsWhereSheLeftIt` went RED though named green ("shell.window.firstResponder === pane": under the old rule the keyboard is not handed back to the board's pane). `aRoutedActAndCommandZReachTheActivePaneAlone` stayed GREEN though named red |
| `v2`, each guard off, the verdict still delivered (load 3.38 → 2.42) | `✘ Test run with 43 tests in 8 suites failed after 237.352 seconds with 28 issues.` 16 failed, 26 passed, 1 skipped | Red: 14 of the 16 named — the waiting pane's keyboard, the tray, the menus' facts, the drop, the right-click, no character by any road, what is written elsewhere, an act still landing, her typing as the pane starts to wait, ⌘S, the caret-selection-history, the two authority-hold pins, the board's ring, and the reworked pages pin (`pagesTurnOnAnArrowOnlyWhileTheirPaneIsLive`) | **`findReplacesNothingInIt` and `aSurfaceBornInAWaitingPaneClaimsNothing` STAYED GREEN.** One red not named: `aRoutedActAndCommandZReachTheActivePaneAlone` ("a.undoManager?.canUndo == true": its ⌘Z half, for the guard "the typing history ends with the claims", which the revert did put back) |
| `v3`, the input unread (load 2.42 → 2.39) | `✘ Test run with 20 tests in 4 suites failed after 154.635 seconds with 37 issues.` 7 failed, 12 passed, 1 skipped | Red: `aPaneKeepsTheVeryViewsItHad`, `exactlyOnePaneIsLiveAndTheOthersWait`, `whetherPanesWaitIsEachWorkspacesOwn` | Four more reds not named, each on its premise (no second surface is mounted there: "editors.count == 2", "shell.editor(in: 1)"): `aBoardsRingIsWhereSheLeftIt`, `aRoutedActAndCommandZReachTheActivePaneAlone`, `aSurfaceBornInAWaitingPaneClaimsNothing`, `whatTheAppHasOneOfFollowsTheActivePane` |

**What this proves and what it does not.**

- **Proved:** every behaviour pin of the batch has gone red under at least one revert and is green on the batch's code. No named pin is hollow as a pin.
- **NOT proved, and recorded as such (not "fixed"):** two GUARDS have no pin that fails when that guard alone is taken out — Find's own gate in a waiting editor (`findReplacesNothingInIt` stays green without it: something else already stops the replacement), and the place a surface arriving in a waiting pane reads (`aSurfaceBornInAWaitingPaneClaimsNothing` stays green without it). Each is either a belt that another guard already covers, or code no pin reaches. Owner: the next batch that touches those files (U1b) — pin each guard by itself, or take it out; and the cold reviewer is pointed at both.
- **Not shown red by any revert, by their nature:** the pins that assert the new pure rule's own answers and the authority's new hold (`aWaitingPaneHoldsItsSurfaceAndIsNotLive`, `aHeldRingIsRememberedAndNotLive`, `aFocusMadeWhileHeldIsTheOneThatIsLiveAfterwards`, `releasingWhatIsNotHeldChangesNothing`): the old code has no such case and no such call, so no behavioural revert leaves them compiling and wrong. They are characterizations of new API.
- **The table's own misses** (three predictions wrong, none against the batch): the board's ring under `v1`, the routed-act pin under `v1` and `v2`, and the four premise reds under `v3`. The weakness named before the run held: `v2` takes thirteen guards out at once, so a red there shows a pin guards something in that set; the two that stayed green are exactly what a one-guard-at-a-time revert would have shown.

**U1a is ACCEPTED on this evidence** (the architect, 2026-12-24): nothing she can see changes; every existing pin passed unedited and in front; the new invariants are pinned and shown red on the old code. Its remainders, each owned: the two unpinned guards (U1b); a block dropped on a waiting Compare board (U1b's first item, the ruling on what stands over a waiting page, row 30); the in-split pages case, disabled by name until VX-1435's fix (batch V1435).

## 12. The results predicted before batch V1435's stage turn (written 2026-12-24, 16:52, before it ran; the turn ENTERS THE LOOP ON PURPOSE, on today's code)

The batch has a cause for VX-1435's freeze that is read, worked out on paper and measured in a small off-screen program of the same nesting — not yet in the running shell. This turn measures it there. Both suites run on the branch's own code, which has today's side column, so **red is the expected result and is also the pins' red on the old code.**

| Suite | Predicted | By what |
|---|---|---|
| `SideColumnRestsTests` (the real side column beside a test page that stops asking after 600 questions) | RED by name: today's column does not come to rest for panes of about 461 to 552 (a leading column) and 496 to 629 (a trailing one); it rests outside those | the paper calculation; off screen the range measured 488 to 580 (Study) and 498 to 590 (Terminal) for Read's own nesting |
| `PagedReadBesideANoteTests` (the three presses in the real shell; at the column's 400th place the pin writes the column's least width from inside the loop, which ends it) | RED by name wherever the pane is in the range: a laptop window's even split, either pane, both voices, 3 and 60 blocks; a large window with its divider set to a laptop pane's width; the contents column dragged to 500. GREEN where the row should rest: the contents column folded away; the column at its least width (240); a large window's even split | the same |
| The same suite's book cases (a book's Read ▸ Pages in a pane of the shell's shape) | GREEN with the navigator at its first width; RED at 250, 300 and 360 | the paper calculation only. **If these go red, a second surface has the fault and the author is told** |

Also predicted: no host crash and no restart; no core spinning longer than about a second in a case (the inside stop), and never past five seconds (the host then ends itself and that one test is lost — which would show as a restart and be reported as one). A case that goes the other way is named in the result, and the gate is not brought on a mechanism the shell contradicts.

**Added 17:10, still before any of it ran: the fix's legs.** The fix is built (`Core/Views/SideColumn.swift` alone: the row is a layout that asks the unchanged width rule with the width it is OFFERED), and both products are set aside: `old` (today's code) and `new` (the fix).

| Leg | Predicted |
|---|---|
| 1, `old`: `SideColumnRestsTests`, `PagedReadBesideANoteTests` | as in the table above: RED by name |
| 2, `new`: the same two suites, `SplitPaneLivenessTests` with its in-split pages case enabled (the flag off and on), and the rest of the 172 types of `notes/plans/vx-1397/v1435-suites.txt` (every type whose code names the side column, its hosts or a changed file; the tour's eleven) | ALL GREEN, and nothing skipped for VX-1435 any more. Twelve of the types judge a time and run on a quiet Mac; three of those are on `notes/KnownFlakes.md` (`BookViewTests`, `MastheadLayoutTests`, `BookMintLandingTests`), and a red in one of them is read by the gate rule, never called green |
| 3, `new`: `SplitPaneOverdrawTests`, `SplitBookTests` (red today, for U3) | RED as today, to batch 0's numbers for every surface but the ones the fix narrows — none of which these two suites hold, by the batch's reading. A number that moves is named: it would mean the fix changed an overflow some pin does hold |

## 13. Batch V1435's first stage turns — leg 1 on today's code, leg 2a on the fix (2026-12-24, the claim `vx-1397`, the test app in front; run by the orchestrator with the batch's own runner and watcher)

**Leg 1, today's products (`old`), 17:57:22 to 17:59:13, load 8.64 → 15.22. It did NOT go wholly as predicted (section 12).**

- **As predicted — the cause, measured in the running shell.** The front was held (`HOLD ACTIVE … at 17:57:29`). The first case of `PagedReadBesideANoteTests.theThreePressesLeaveTheAppAnswering` (Study, pane B, 60 blocks, the laptop window) recorded, by name: "the column never came to rest: NEVER RESTS (400 places and stopped): 251.0 262.0 268.0 273.8 269.2 275.5 271.0 276.8 272.2 278.5 … 7 places come round". The side column's width goes round a short list of values a few points apart, for ever: the batch's mechanism, in the app.
- **The other way — the pin hung the host.** After that issue the log went still. No second case began; the host did not end itself after five seconds; the batch's watcher sent TERM to its own runner after 90 seconds of a still log (exit 143). No run line, no close verdict; `SideColumnRestsTests` never ran. A core spun for about 90 seconds, where the READY had said twenty at most. No host was left, no crash window, no crash report.
- **So:** the ruling at the gate stands on its mechanism. The PINS do not stand yet: with the bug present they must turn red by name and let the host go on to its close, by themselves. A pin that can hang a merge gate does not go into main. That mend is with the implementer, and one more short run on `old` (the watcher at 30 seconds of a still log) is owed, in which `SideColumnRestsTests` must show its red too.

**Leg 2a, the fix's products (`new`, app hash `e1376dbd16fae18e`), 18:02:46 to 18:05:23, a quiet Mac (no build running, load 6.84 → 5.22):** `✔ Test run with 95 tests in 14 suites passed after 147.712 seconds.` 12 types named, 14 suites executed; 95 executed, 95 passed, none skipped; "0 resign(s), 0 other app(s) took the front … verdict: held the front"; no restart. **As predicted: the twelve existing types that judge a time are green on the fix**, the three known-flake suites among them.

**Still owed by the batch:** legs 2b (the other 160 types on the fix) and 3 (the two overflow suites, expected red for U3); the short run on `old` with mended pins; the two new suites and U1a's re-enabled in-split case green on the fix; the orchestrator's walk on the branch's Debug build.

## 14. Batch V1435 — the mended pins on today's column (2026-12-24, 18:20 to 18:29, the claim `vx-1397`, the test app in front; `old-2`, app hash `7e32ed6c3c19e713`; run by the orchestrator, the watcher at 45 seconds of a still log)

**The run ended by itself:** `✘ Test run with 20 tests in 5 suites failed after 470.975 seconds with 27 issues.` 3 types named, 5 suites executed; 20 executed, 15 passed, 5 failed, none skipped. Close: "0 resign(s), 0 other app(s) took the front … verdict: held the front". No restart, no crash report, no crash window; load 5.88 → 5.30. **Every one of the 25 loops entered in the shell (12 in the three presses, 2 with the column brought back, 9 in a book's pages, 2 in the waiting pane's pages; this file first said 26, a miscount) was ended by the pin's own count** ("NEVER RESTS (stopped at 400 places)"); the 20-second watch never acted and the outside watcher never fired. With the bug present the pins turn red by name and the host reaches its close line alone: they are fit for a gate.

**Against the table written before the run** (the batch record, "What leg 1 should show, case by case") — nothing went the other way:

| Test | Shown |
|---|---|
| `SideColumnRestsTests.atEveryWidthAPaneCanHave` | RED on both edges: 14 pane widths with the column leading (the table: about 14), 19 trailing (about 20) |
| `PagedReadBesideANoteTests.theThreePressesLeaveTheAppAnswering` (18 cases) | NEVER RESTS at the laptop's even split in every form (both voices, either pane, 3 and 60 blocks, the other pane waiting or not), in the large window with its divider at 0.77 and 0.76, and with the column at 500. RESTS in the large window's even split, with the divider at its floor, and with the column at 240. As the table says |
| `….theColumnBroughtBackOverThePagesRests` | NEVER RESTS brought back over the pages, both voices; rests folded away |
| `….aBooksPagesLeaveTheAppAnswering` | **A book's Read ▸ Pages has the same fault on today's code.** It rests with the navigator at its first width in every pane; dragged wider it never rests — Study: at 250 in one pane of three, at 300 in two, at 360 in all three; Terminal: at 300 in one, at 360 in two. As the table says |
| `SplitPaneLivenessTests` | `aWaitingPanesPagesListenToNoArrow` RED both ways; the other eleven green (the table said ten) |

**What it settles.** The mechanism is the app's, in both voices and in every form the paper named; the fault's range is a band of pane widths, not narrowness; a second surface (a book's pages beside a note, its navigator dragged wider) has it; and the pins are red on the old code without hanging a host. **Still owed:** the same suites green on the fix (leg 2b, with the other existing types), leg 3, and the orchestrator's walk.

## 15. Batch V1435 — the orchestrator's walk of the fix (2026-12-24, 19:06 to 19:13, the claim `vx-1397`; the fix's Debug app `new-2`, app hash `a2b27c898da4a92c`, on the dev store; a window of 1270 × 840)

Every act through the walk kit's guard; captures kept outside the repo. Read by the process's CPU and by asking the window for its size after each press.

| # | What was done | What the app did |
|---|---|---|
| 1 | Two sixty-paragraph notes of the walk's own, side by side. In the RIGHT pane: Read, "read", "pages" (19:07:41) | **No freeze.** CPU 0 in three readings, the window answers; the still shows two leaves and the pages' bar in the pane. Today's code froze here 4 times of 4 |
| 2 | The LEFT pane made active: Read, "read", "pages" (19:08:20) | **No freeze.** The same |
| 3 | A book ("Elsewhere", read only) opened in the left pane beside the note: Read, then Pages, its navigator at its first width (19:09:16) | No freeze |
| 4 | The navigator dragged wider by its line | Its remembered width went to 221.5 and no further: on the fix a pane of 519 gives the navigator no more room than that. No freeze |
| 5 | The remembered width itself set to 360 (the key a drag writes — as if she had widened the navigator in a full window before splitting); Scroll, then Pages again (19:11:59) | **No freeze.** CPU 0 in three readings, the window answers. Today's code never rests there (section 14) |

Seen and not this batch's: in both panes the pages' surface is drawn a little wider than its pane (over the sidebar's edge on the left, cut at the right). That is the overflow U3 fixes.

**Not walked, for want of time:** the contents column folded away and brought back over the pages; the column dragged by its line in a note; a note's side panel; the columns sliding in and out. The first is held by a pin (red on today's code; its green on the fix is leg 2b's); the drags and the slide are held by no pin and are owed a look before the batch closes.

**Left as found:** the two notes deleted through the app; the one width key the walk set (`bookNavigatorWidth`) removed again; the app quit on Home's Bookcase. Twice the pointer's left button read as held after an act (one drag along the navigator's line, one click on a sidebar row) and was released at the same point, as the stage holder's rule for it says; a note for whoever owns the walk kit's clicks.

## 16. Batch V1435 — legs 2b and 3 on the fix (2026-12-24, 21:40 to 22:09, the claim `vx-1397`, the test app in front; `new-2`, the app's code `a2b27c898da4a92c`, the tests `70a1a2412b7b5f1b`, both checked against the record before the turn; run by the second orchestrator with the batch's own runner and watcher, typed from the runner's head)

Both legs ran in one claim, renewed once (22:02:57) at the stage holder's word because leg 2b left under ten minutes. Both closed "0 resign(s), 0 other app(s) took the front … verdict: held the front". No restart, no crash report by time, no Problem Reporter, no host left, no crash window. The watcher never acted. Evidence: `notes/plans/vx-1397-screens/runs/v1435/new-2-rest` and `…/new-2-overdraw` (local).

**Leg 2b, the 160 types that judge no time (21:40:45 to 22:02:48, load 1.84 → 3.12). As predicted (section 12): ALL GREEN, and nothing skipped for VX-1435.**

`━ Test run with 978 tests in 162 suites passed after 1304.755 seconds with 4 known issues.` From the bundle: 968 executed, 968 passed, 0 failed, 10 skipped.

- *Against the list's 974 tests:* the list's 974 and the road's four (its hold and its close, two tests each) are the 978. Of the 974, 964 executed and 10 were skipped by marks those tests already carry: two of a capture harness (`BlockHistoryCommitsCaptureTests`), seven of the suite that runs only when asked for and alone (`DebugOracleSingletonWindowTests`), one of the menu-gate test that has never executed (`NoteExportMenuGateTests`).
- *Types named against types run:* all 160 named types are in the result bundle, and the road's two beside them. The runner's own line says "named 160 · … suite starts 156": it counts start lines, and the three types above are skipped whole and print none.
- *The four known issues* are `IndexTierMetricsTests`' four named cases (a trailing run of blank lines laid out short, `notes/TEXTKIT2_NOTES.md` §3), marks inside an existing test. This run added no mark.
- *The batch's own pins, each by its own line:* `✔ Test theThreePressesLeaveTheAppAnswering(_:) with 18 test cases passed after 114.905 seconds.` · `✔ Test theColumnBroughtBackOverThePagesRests(_:) with 2 test cases passed after 14.769 seconds.` · `✔ Test aBooksPagesLeaveTheAppAnswering(_:_:) with 8 test cases passed after 118.557 seconds.` · `✔ Test atEveryWidthAPaneCanHave(_:) with 2 test cases passed after 39.554 seconds.` · `✔ Test aWaitingPanesPagesListenToNoArrow(_:) with 2 test cases passed after 20.866 seconds.` (U1a's case in a split, enabled again, the flag off and on). "NEVER RESTS" is in the log 0 times. **So the pins that were red by name on today's column (section 14) are green on the fix: red on the old code, green on the new, as the guard asks.**

**Leg 3, the two overflow suites (22:03:02 to 22:09:29, load 3.16 → 2.11). As predicted: RED by name, as on today's code.**

`✘ Test run with 7 tests in 4 suites failed after 376.644 seconds with 6 issues.` 2 types named, 4 suites executed (the road's two); 7 executed, 5 passed, 2 failed, none skipped. `nothingAPaneHoldsDrawsOutsideItsPane` failed in the same four cases as in batch 0's first window; `aBooksModesStayInsideTheirPane` in both voices, as in its second window; `aBooksLiveNoteAcrossASwitch` passed, as it did there.

Against batch 0's numbers, fault by fault:

| What | Today's code (batch 0) | The fix |
|---|---|---|
| Faults per case (right pane laptop Terminal · the same in Study · left pane laptop Terminal · right pane large Terminal) | 30 · 30 · 15 · 12 | 30 · 30 · 15 · 12 |
| Every width ("284.0 pt of surface in a 155.7-pt pane", "565.0 pt …" with the side panel open, and the rest) and every reach past an edge or from the divider | | the same, to the tenth of a point |
| A book's modes, both voices | | the fault lists are the same, character for character |
| **Nine counts of "pixels of the other pane drawn over"** (Takes, Write, Write with its side panel and a snippet group at the narrowest pane, in both voices of the right pane of a laptop window; Write with its side panel in the large window) | for instance 58810, 28726, 174102, 27430 | **87 to 191 pixels MORE** (58944, 28860, 174212, 27586): under 1.4 % of each count |

**What went the other way, named as section 12 asked.** The nine pixel counts. Every number that says how far a surface overflows is unchanged, so no overflow these pins hold moved. What the counts would mean is NOT settled by this run: batch 0's figures come from a tree before batch U1a, so the difference is across U1a's code and the fix together, and the count also depends on what the other pane is showing when it is taken. **The control that settles it is asked for:** the same two suites from `old-2`, which is this same tree with today's column. Equal counts there and here would say the fix moved nothing; they are recorded here when that turn has run. Until then this is an open reading, not a pass.

**Read in leg 2b's log, and not this batch's.** SwiftUI's line "Geometry action is cycling between duplicate values" is in it 102 times, 90 of them in the paged-Read suite: exactly five in each of eighteen cases, and none in the two cases whose other pane keeps its surface. On today's column (section 14's run) the cases whose column came to rest logged the same five, and the cases that never rested seven. So five is what a case logs with today's read view standing in the other pane (each group follows "<OnScrollGeometryChange Modifier> tried to update multiple times per frame"), the loop added two, and the fix took the two away. This is read from the two logs side by side and traced to no line. Owner: batch U1b, whose flip takes the read view out of a split's other pane and whose measurement of what a waiting pane does at a change of pane says whether the five go with it.

## 17. Written before the control runs (2026-12-24, 22:13): what would count against the fix in the nine pixel counts

*What the count is* (`SplitPaneOverdrawTests`, `Strip.difference`): the number of pixels in the other pane's strip that differ from the strip most surfaces leave there. It measures what the overflowing surface DRAWS over the other pane, so it moves with that surface's words as well as with its width. Every width was unchanged in leg 3.

*The control:* the same two suites twice, back to back in one claim and in front: first from `old-2` (this same tree with today's column; the app's code `7e32ed6c3c19e713`, the tests `1817f94f320a8f01`, checked at 22:13), then from `new-2` again (`a2b27c898da4a92c` · `70a1a2412b7b5f1b`). Both runs are predicted RED by name, the same six issues, every width and fault count as in section 16.

- **Against the fix:** `old-2` reads LOWER than `new-2` in those nine places, while `new-2`'s second run repeats its first run's counts. Then the fix changed what is drawn over the other pane; the look alone does not accept the batch, and the difference is traced first.
- **Clears the fix:** `old-2` and `new-2`, run back to back, give the same nine counts, whatever batch 0 read. The difference from batch 0 then came with batch U1a's code or with the day the run was made.
- **Says nothing about the fix:** `new-2`'s second run does not repeat its first. Then the count is not stable from run to run; that is recorded for U3, whose pins these are, and the widths and reaches stand as the measure of overflow.

My expectation, a guess and not a reading: the two runs agree with each other.

*The look that follows in the same claim* (what no pin holds, by eye, on the fix's Debug app from `new-2`, one note of the walk's own): Read's contents column dragged by its line, wider and back to its least; the column folded away and brought back; a note's side panel opened, dragged by its line, closed. What would count against the fix: a line that does not follow the pointer, a column that jumps or does not come to rest (the app's processor not back to idle), a page drawn over its column, or a width remembered that the rule does not allow (under the column's least, or over 640).

## 18. Batch V1435 — the control for the nine pixel counts (2026-12-24, 23:38 to 23:51, the claim `vx-1397`, the test app in front; `old-2` and then `new-2` again, back to back; run by the second orchestrator)

Both runs closed "0 resign(s), 0 other app(s) took the front … verdict: held the front"; no restart, no crash report by time, no Problem Reporter, no host left. Evidence: `notes/plans/vx-1397-screens/runs/v1435/old-2-overdraw` and `…/new-2-overdraw-2` (local). The runs' own records name the tree `c184455e2` beside products built from `5b75c6157`: the turn ran from the set-aside products, whose hashes were read again at 23:29.

| Run | Products | The run's own line | As predicted (section 17) |
|---|---|---|---|
| Control 1, 23:38:44 to 23:45:13 | `old-2`, this tree with today's column | `✘ Test run with 7 tests in 4 suites failed after 378.746 seconds with 6 issues.` | RED by name: 7 executed, 5 passed, 2 failed, the same six issues |
| Control 2, 23:45:14 to 23:51:42 | `new-2`, the fix | `✘ Test run with 7 tests in 4 suites failed after 378.808 seconds with 6 issues.` | the same |

**The nine counts, against the rule written before the run.** `old-2` gives the same nine counts as `new-2`, and `new-2`'s second run repeats its first: across the three runs of tonight (leg 3, control 1, control 2) every pixel count is the same (36 of 36 lines) and so is every other fault. **By the rule, the fix is cleared: it moved nothing.** The counts are also stable from run to run on one tree.

| Surface at the narrowest pane | Batch 0 | `old-2` | `new-2`, twice |
|---|---|---|---|
| Right pane, laptop, Terminal: Write · Takes · Write with its side panel · a snippet group | 28726 · 58810 · 174102 · 27430 | 28860 · 58944 · 174212 · 27586 | the same as `old-2` |
| The same in Study | 16412 · 42607 · 147758 · 14541 | 16577 · 42772 · 147923 · 14732 | the same as `old-2` |
| Right pane, large window, Terminal: Write with its side panel | 105637 | 105724 | the same as `old-2` |

**What the difference from batch 0 is, as far as this run shows.** It came between batch 0's tree and `old-2`'s, which is batch U1a's code, and only in the four surfaces that hold an editor; Read, Lenses, Compare, Blocks, Canvas, the Bookcase, Snippets, a saved version and a book's Outline read the same number in batch 0 and tonight. The differences are about the area of a text caret at this scale (134 in Terminal, 165 in Study for Write and Takes). That is a reading of the numbers and is traced to no line: nothing here says what is drawn there. Owner: U3, whose pins these are, and the cold reviewer of the run's whole diff is pointed at it — say what U1a's code draws over the other pane in those four surfaces that today's code did not.

## 19. Batch V1435 — the look at what no pin holds (2026-12-24, 23:51 to 23:55, the same claim; the fix's Debug app from `new-2`, the app's code `a2b27c898da4a92c`, on the dev store's Home; a window of 1270 × 840, Terminal, dark; one note of the walk's own)

Every act through the walk kit's guard, the pointer's left button read after every click and drag, six stills read (kept outside the repo). After every act the app's processor read 0 to 0.6 %.

| # | What was done | What the app did |
|---|---|---|
| 1 | The note opened in Read, on `edit` | The contents column at its first width, 340 |
| 2 | The column's line dragged right by 120 | The line followed the pointer: the width remembered is 461, and the still shows the line there and the page re-wrapped beside it |
| 3 | The line dragged far left, past the column's least | The column stopped at its least: 240 remembered, 240 drawn |
| 4 | "outline" pressed, and pressed again | The column folded away and came back at 240; the page took the room and gave it back |
| 5 | The note's side panel opened (References) | The panel at its first width, 420; the masthead, the column and the page moved left inside the window, nothing over anything |
| 6 | The panel's line dragged left by 100 | 521 remembered and drawn; Read's own column kept its 240 and the page stood between them, narrow and whole |
| 7 | The line dragged far right, past the panel's least | 280 remembered: the panel's least |
| 8 | The line dragged back, and the panel closed by its icon | 421, then the page as in row 3 |

**Against what section 17 said would count against the fix:** no line that failed to follow the pointer; no column that jumped or failed to come to rest; no page drawn over its column; no remembered width outside the rule (240 to 461 for the contents column, 280 to 521 for the panel). **Nothing counted against it.** "pages" was not pressed.

*Not seen by this look:* the slide itself, which stills do not show (the states before and after each slide are right); a book's navigator dragged (the first orchestrator's walk, section 15, row 4, dragged it); the second voice.

**Left as found, and what is left, named.** The note was sent to the Trash through the app (its row's menu, Delete Note…; the toast seen; the Open list as at launch, nobody else's note opened); the app quit from Home's Bookcase. Against an export of the Debug app's preferences taken before the launch: the two width keys the drags wrote (`readModeIndexColumnWidth`, `noteSideColumnWidth`) were deleted again, both having been unset before; two keys the app added are still there, the Trash note's own memories (`currentBlock.F9FBD79C-…` and `postMode.F9FBD79C-…`), named to the stage holder; three keys the app writes at every launch changed. **One slip of the walker's:** after the drag in row 6 the left button read as down. The stage holder's rule is to release it at that act's own end point; the next act was instead begun there (a press at the same point) and ended with the button up. From then the helper released at the end point by itself, and the button never read down again.

## 20. Batch V1435 is ACCEPTED (the architect, 2026-12-24, 23:56)

On this evidence: the cause confirmed in the running shell and the pins red by name on today's column, with the run ending by itself (sections 13 and 14); the twelve timed types and the other 160 green on the fix, every pin of the batch by its own line, nothing skipped for VX-1435 (sections 13 and 16); the two overflow suites red as on today's code, and the one reading that went the other way settled by a control whose rule was written first (sections 16 to 18); the first orchestrator's walk, with no freeze in a note's pages in either pane nor in a book's pages beside a note (section 15); and the look at the columns dragged and folded (section 19). No existing pin was edited by the batch but U1a's own case, which came back enabled as its brief asked.

**What the acceptance does not rest on, and who owns it.** The brief's evidence line asks for the three presses by hand in both voices and with a short note, and for paged Read read and turned as before. By hand they were made in one window size with long notes, in either pane; the short note, the second voice and the divider's other places are held by the pins in the real shell (`theThreePressesLeaveTheAppAnswering`, 18 cases, green), and turning the pages by hand was not recorded. Owner: the acceptance walk of batch U1b, which stands in a split in both voices anyway: press "pages" there in each voice, with a three-block note once, and turn a page.

**Still owed by the closeout from this batch** (the batch record's own list): the stale sentence in `BookMastheadTitleLine.swift`; a contract line in `notes/SurfaceContracts.md` for the side column's width; the three measured SwiftUI facts for `notes/TEXTKIT2_NOTES.md`; Blocks' own copy of the width rule, which is U3's. The author has been told what she can see of the fix (a side column narrower than before where its row is too wide for its room, never wider). The caution to her stands until 1.8 ships the fix.

**The set-aside products of batches U1a and V1435 may go** (`App/Variorum/DerivedData/vx1397-u1a-variants`, `vx1397-u1a-logs`, `vx1397-v1435-variants`): every leg that was owed from them has run and is read. The two fences in U1b's brief (the fix's file, that folder) are lifted with this acceptance.

## 21. Written before batch U1b's runs (2026-12-25, 00:17; nothing of the batch has run)

**The products** (first 16 of the SHA-256 of the app's code · of the tests; read again by the orchestrator at 00:17): `clean-2` `1cc0db02b25d28df` · `78ef4d9845c21be0` (every part of the clean run); `flip-off-2` `c7e61048b9e97a29` · `f28d11b80c23592e` (the control for the cost suite); `park-unspent` `892fb83e3856cf64` · `143911a496300c94`; the eight first reverts as the batch record lists them. Every run goes through the batch's runner (`Tools/hosted-run --targeted` over `Tools/active-host`, with its watcher), the test app in front. No freeze is expected.

| Run | Types · tests | Predicted |
|---|---|---|
| Part 1, this batch and what it stands on (quiet) | 15 · 70 | GREEN: batch 0's nine pins at both sizes, this batch's five suites, U1a's six, V1435's two. The two pixel-reading cases of `PaneHeaderSignTests` are the least proven instrument: a red there is checked against its picture before it is called the app's |
| Part 2 on the flip, `clean-2` (quiet, nothing else running) | 2 · 5 | The suites pass (they assert only that they could read). One press on a popover closes it, wakes the pane and puts the caret where it fell; the commit is filed. A find bar in each pane: NOT predicted. A change of pane lays out no paragraph again in Write, and gives a board's panes no pass at a new width and no height. The key and its display alike in all three arrangements; the main thread's "whole" the same beside 120 and beside 1,200 blocks; **the process's time net of rest is expected to grow with the note beside, perhaps past the line** (the second turn's reading of the code). SwiftUI's five lines: with the read tier beside, at the act that turns a pane into it; none where the pane keeps its surface |
| Part 2 on today's code, `flip-off-2`, the cost suite alone (quiet, straight after) | 1 · 3 | The suite passes; its rows say "the read tier". The process's time net of rest is expected to grow with the note beside here too. Only the typing test and the main thread's time of a change of pane compare with the flip's |
| Part 3, existing types that judge a time, and the tour's (quiet) | 17 · 134 | GREEN |
| Part 4 | 127 · 776 | GREEN |
| Part 5 | 129 · 881 | GREEN but for ONE red by name: `ShellLandingMountTests.aRemountAfterAFocusRoundTripLandsAtTheRememberedCaret`, on its wait for the note's detail to be unmounted |
| Part 6, red for U3 | 2 · 3 | RED by name as on today's code: the same six issues, the same widths and fault counts as batch V1435's leg 3; the pixel counts WILL differ, since the other pane now draws a whole surface |
| The eight first reverts | the batch's own | each RED as the batch record's table names it, and green where it names green; a pin that stays green under its revert is hollow for that row and is recorded so |
| `park-unspent` | `SplitWaitingPlaceTests` | ONE test red, `aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock` (on "the landing is spent", then on its last wait); the other two green |

**What stops the batch, and what the control decides:** as the ruling "on batch U1b's first report" has it (item 11 and its amendment of 00:17). On the flip, the middle of "whole" beside 1,200 blocks more than 15 % above beside 120 in every one of three rounds, on the main thread's time or on the process's time net of rest, stops the batch. The control clears the flip only if today's code is over the same line AND the flip beside 1,200 is not more than 15 % above today's beside 1,200 in every round.

## 22. Batch U1b — parts 4, 5 and 6 (2026-12-25, 01:49 to 02:15, the claim `vx-1397`, the test app in front; `clean-2`, the app's code `1cc0db02b25d28df`, the tests `78ef4d9845c21be0`; run by the third orchestrator with the batch's runner and watcher, one part at a time)

Every part closed "0 resign(s), 0 other app(s) took the front … verdict: held the front"; no restart; the watcher never acted. Released 02:15:37. Evidence: `notes/plans/vx-1397-screens/runs/u1b/part-4`, `part-5`, `part-6` (local).

| Part | The run's own line | From the bundle | Against section 21 |
|---|---|---|---|
| 4 (01:49:39 to 01:59:48, load 3.58 → 3.69) | `✔ Test run with 780 tests in 129 suites passed after 591.984 seconds.` | executed 774, passed 774, failed 0, skipped 6 | AS PREDICTED: green. The six skipped are capture harnesses and gated probes, marks those tests already carry; four named types are skipped whole, so the log shows 123 suite starts for 127 named |
| 5 (01:59:59 to 02:08:59, load 3.81 → 2.58) | `✘ Test run with 885 tests in 131 suites failed after 512.526 seconds with 5 issues (including 4 known issues).` | executed 875, passed 874, failed 1, skipped 10 | AS PREDICTED: the one failure is `ShellLandingMountTests.aRemountAfterAFocusRoundTripLandsAtTheRememberedCaret`, at `ShellLandingTests.swift:352`, its wait for the note's detail to be unmounted. The four known issues are marks inside existing tests; this run added none |
| 6 (02:09:09 to 02:15:36, load 2.49 → 2.06) | `✘ Test run with 7 tests in 4 suites failed after 377.799 seconds with 6 issues.` | executed 7, passed 5, failed 2 | The same two tests and six issues as predicted; `aBooksLiveNoteAcrossASwitch` passed. **One thing went the other way, inside those issues** (below) |

**What went the other way in part 6.** Faults per case read 30 · 30 · 16 · 12 where batch V1435's control read 30 · 30 · 15 · 12. Compared fault by fault with that control's log (87 fault lines against 88, pixel counts left out): every surface's width and every reach past an edge is the same; the only lines that differ are **Compare at the narrowest pane**, whose "the other pane drawn over" now reaches 200.0 pt from the divider in three cases (36.0 and 32.5 before in the right pane's two laptop cases, and newly present in the left pane's laptop case). Compare's own width and reach did not change, so what differs is what stands in the OTHER pane's strip while this pane is in Compare. It is not traced: it may be the other pane drawing differently (its ink, a caret) or which pane is the active one in that case. Owner: batch U1b's third implementer turn, as a question to trace before anything is built; and the acceptance walk reads one picture of Compare in a narrow pane beside a note. The predicted change in the pixel counts (the other pane now draws a whole surface) is not judged here: U3 owns these pins.

## 23. Batch U1b — the quiet stretch: the measurement, its control, parts 1 and 3 (2026-12-25, 02:25 to 02:56, the claim `vx-1397`, the test app in front; run by the third orchestrator, four runs back to back)

Every run closed "0 resign(s), 0 other app(s) took the front … verdict: held the front"; no restart; the watcher never acted. Released 02:56:58. Evidence: `notes/plans/vx-1397-screens/runs/u1b/part-2`, `part-2-today`, `part-1`, `part-3` (local). The stage holder's own record of the stretch shows one foreign load, the system's indexing service: one core for about 90 seconds every five minutes (02:25:23, 02:30:25, 02:35:27, 02:40:29, 02:45:30, 02:50:30), three cores for about 15 seconds at each end; it fell into the measurement and its control alike.

| Run | Products | The run's own line | From the bundle | Against section 21 |
|---|---|---|---|---|
| Part 2 on the flip (02:25:20 to 02:31:41, load 2.16 → 2.92) | `clean-2` | `✔ Test run with 9 tests in 4 suites passed after 370.656 seconds.` | 9 executed, 9 passed | as predicted: it prints |
| The control (02:31:41 to 02:37:47, load 2.92 → 3.40) | `flip-off-2` | `✔ Test run with 7 tests in 3 suites passed after 352.486 seconds.` | 7 executed, 7 passed | as predicted |
| Part 1 (02:37:47 to 02:54:00, load 3.40 → 3.05) | `clean-2` | `✘ Test run with 74 tests in 17 suites failed after 959.466 seconds with 6 issues.` | 74 executed, 69 passed, **5 failed** | **NOT as predicted** (green was predicted) |
| Part 3 (02:54:00 to 02:56:58, load 3.04 → 4.59) | `clean-2` | `━ Test run with 138 tests in 19 suites passed after 169.182 seconds with 1 known issue.` | 136 executed, 135 passed, 0 failed, 1 expected failure, 2 skipped | as predicted; the known issue is `TakesFindBoardTests.escWithNoBuiltPaneForTheRingIsANamedBoundary`, a mark inside that existing test |

**Part 1's five reds, by name; none is traced.**

| Test | Where it failed |
|---|---|
| `PanePressTests.aClickOnAWordPutsTheCaretOnItAndMovesNoPage`, both sizes | `PanePressTests.swift:58`: after one typed "q" the text is not the text with "q" at the clicked offset. (The measuring suite's press on a popover DID land the caret at the clicked offset with the keyboard that pane's: "caret in B {556, 0}, clicked 556 · the keyboard is B's: true".) |
| `SplitModeStabilityTests.aPaneComesBackInItsModeOnItsPage`, 1 case of 24: laptop, Compare | `SplitFocusStabilityTests.swift:288`: the page does not stand where it was left |
| `SplitWaitingPlaceTests.aBoardSheScrolledWhileItWaitedOpensThere`, 1 case of 5: Compare | `SplitWaitingPlaceTests.swift:37`: active, it does not stand where she scrolled it while it waited |
| `WaitingGuardTests.aSurfaceBornWaitingStandsWhereSheWasInItsNote`, 1 case of 5: Lenses | `WaitingGuardTests.swift:108`: the ring is not on one of her places |
| `PaneHeaderSignTests.aStepOfTheTourLightsTheActivePanesControlAlone` | `PaneHeaderSignTests.swift:151`: the active pane's control reported no frame to the spotlight |

Green in part 1, each by the run's own lines: batch 0's `SplitFocusStabilityTests` (all seven, both sizes) and `aWaitingPaneShowsItsOwnModeWhereSheLeftIt` (twelve cases); 23 of the 24 cases of `aPaneComesBackInItsModeOnItsPage`; U1a's six suites and V1435's two; the replacement pin `aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock` (condition (i) of the ruling's item 1 is met). Two Compare cases here and part 6's Compare reading (section 22) may be one cause. Whether any of the five met the indexing service's peaks is not known: the log carries no times; the bundle does.

**The typing cost, by the rule written before the run** (the middle of each row; rounds 1 · 2 · 3; milliseconds).

| | No split | Beside 120 blocks | Beside 1,200 blocks | 1,200 against 120 |
|---|---|---|---|---|
| The flip, the key itself | 7.13 · 7.39 · 7.25 | 7.05 · 7.30 · 7.28 | 7.24 · 7.29 · 7.00 | the same |
| The flip, its display | 4.56 · 4.58 · 4.76 | 5.29 · 5.10 · 4.88 | 5.03 · 4.90 · 4.85 | the same |
| The flip, main thread "whole" | 51.76 · 60.72 · 58.79 | 55.81 · 59.48 · 60.58 | 60.35 · 64.03 · 62.90 | +8.1 % · +7.6 % · +3.8 %: under the line |
| The flip, every thread, whole less rest | 74.96 · 70.70 · 68.08 | 78.85 · 75.35 · 81.78 | 91.70 · 97.97 · 101.03 | **+16.3 % · +30.0 % · +23.5 %: over the line in every round** |
| Today's code, main thread "whole" | 58.85 · 53.59 · 57.51 | 54.03 · 55.13 · 57.18 | 55.28 · 55.65 · 51.83 | +2.3 % · +0.9 % · −9.4 % |
| Today's code, every thread, whole less rest | 72.66 · 70.54 · 75.03 | 73.22 · 64.98 · 73.11 | 93.72 · 84.13 · 87.72 | **+28.0 % · +29.5 % · +20.0 %: over the same line** |

- **By the rule, the batch stops** on the process's time net of rest, and **the control puts the cost on today's code**: today's code is over the same line in every round, and the flip beside 1,200 blocks against today's beside 1,200 reads −2.2 % · +16.5 % · +15.2 %, which is not above the margin in every round. The growth with the note beside is the same on both: +12.9 · +22.6 · +19.3 ms on the flip, +20.5 · +19.2 · +14.6 ms on today's code (each save has the other pane's whole note read again: VX-618's class).
- **Said beside the rule, because the numbers show it:** in rounds 2 and 3 the flip costs about 10 ms more process time per key-and-save than today's read tier, and about the same more beside 120 blocks (+10.4, +8.7) as beside 1,200 (+13.8, +13.3): an added cost that does not grow with the note. On the main thread the flip's "whole" beside 1,200 blocks is 9 %, 15 % and 21 % above today's, and its stretch at rest is higher beside a note (33 to 40 ms against today's 28 to 34). Round 1's baseline was still rising (the process's rest read 38, 49, 62 ms across its three arrangements), so it is the weakest round. This is at the rule's edge, and it is recorded as that, not as no difference.
- **What she would feel is unchanged:** the key and its display take the same time in every arrangement on both apps.
- **The instrument's limit** (the ruling's amendment): an in-memory, unencrypted library; a floor.

**What a change of pane costs and lays out.** On the flip, 23 of 24 changes laid out no paragraph again, gave no text pane a pass at a new width and published no height (the first, Takes starting to wait just after the page was scrolled, counted seven text panes fewer afterwards; not judged). The main thread's time for a change of pane, with 0.8 s of rest in it: the flip 139 to 179 ms in every mode; today's code 168 to 338 ms, and 648 and 659 ms for Blocks coming live. As the build ruling argued: a waiting surface costs less at a change of pane than the read tier.

**Row 10, a find bar in each pane (not predicted).** A searched "harbor" (2 of 30). B's bar, shown next, opened with "harbor" in its field. B searched "light" (2 of 96): A's field then said "light", while A's selection and its count still stood on "harbor" (2 of 30); ⌘G in A then stepped through "light" (8 of 96). So the two bars share the system's one set of search words, as Find does between any two windows on the Mac, and A's count is stale beside its own field until its next step. **One press on a popover: as predicted.** It closed the popover, woke the pane, put the caret where it fell (556) with the keyboard that pane's; the commit's name filed its commit (0 → 1), the note's books filed none.

**SwiftUI's "cycling" lines: not reproduced by the instrument.** Its four arrangements (the other pane keeping its surface or drawing the read tier; the sidebar shown or hidden) logged none: its acts open, switch and scroll notes in Write and never enter Read's pages. The guess that they are the sidebar lists' own is not supported. Read beside it: part 1's log, whose shell keeps waiting surfaces, holds 20 such lines where the freeze batch's run of the same suites on the read tier held 102. Nothing is built for them.

## 24. Written before the small turn: part 1's five red suites alone (2026-12-25, 03:34; by the fourth orchestrator; nothing of it has run)

**Why this turn.** Part 1 ran from 02:37:47 to 02:54:00 while the system's indexing service took a core for about 90 seconds every five minutes (section 23). The five suites that held a red run again alone, from the same products, before the third implementer turn traces anything: `PanePressTests`, `SplitModeStabilityTests`, `SplitWaitingPlaceTests`, `WaitingGuardTests`, `PaneHeaderSignTests`, from `clean-2` (the app's code `1cc0db02b25d28df`, the tests `78ef4d9845c21be0`, read again at 03:33), through the batch's runner with its watcher, the test app in front. 17 tests of the batch and the road's 4: the run's own line should count 21 tests in 7 suites. None of the five measures a time; each waits on ceilings, so a loaded Mac can turn a wait into a red, and a still machine is asked for.

**How it is read, written first.** A red that repeats here is the app's or the pin's, and the third turn traces which. A red that does not repeat is NOT cleared by one green: it is recorded as "did not repeat alone", held against the indexing windows by its own start and end in part 1's bundle, and stays the third turn's to explain. No fix follows from this turn by itself.

| Test | Predicted |
|---|---|
| `PanePressTests.aClickOnAWordPutsTheCaretOnItAndMovesNoPage`, laptop and large | RED again at both sizes, on `PanePressTests.swift:58`. It missed the same way at both sizes in one run, which reads as a fault and not as load |
| `SplitModeStabilityTests.aPaneComesBackInItsModeOnItsPage`, laptop, Compare | RED again, that one case of 24 (`SplitFocusStabilityTests.swift:288`). Part 6, run half an hour earlier and read from pixels and not from a wait, also had Compare differ at the narrowest pane |
| `SplitWaitingPlaceTests.aBoardSheScrolledWhileItWaitedOpensThere`, Compare | RED again, that one case of five (line 37), for the same reason |
| `WaitingGuardTests.aSurfaceBornWaitingStandsWhereSheWasInItsNote`, Lenses | NOT PREDICTED on a reading: one case of five, on a place read after a wait. A lean only: red again |
| `PaneHeaderSignTests.aStepOfTheTourLightsTheActivePanesControlAlone` | NOT PREDICTED on a reading: it failed on a report that never came (line 151), the shape a loaded Mac produces most easily. If one of the five does not repeat, this is the likeliest |
| Every other test and case of the five suites | GREEN, as in part 1: the other four tests of `PanePressTests` and of `PaneHeaderSignTests`; 23 cases of `aPaneComesBackInItsModeOnItsPage` and the twelve of `aWaitingPaneShowsItsOwnModeWhereSheLeftIt`; the other four boards and the other two tests of `SplitWaitingPlaceTests` (the replacement pin among them); the other cases of `WaitingGuardTests` |
| The run's own line, if all five repeat | failed, 21 tests in 7 suites, 6 issues; the close "verdict: held the front" |

Evidence: `notes/plans/vx-1397-screens/runs/u1b/reds-alone` (local).

## 25. The small turn — part 1's five red suites alone (2026-12-25, 03:58:07 to 04:04:13, the claim `vx-1397`, the test app in front; `clean-2`, the app's code `1cc0db02b25d28df`, the tests `78ef4d9845c21be0`; run by the fourth orchestrator with the batch's runner and watcher; written 2026-12-25, 04:05)

The run's own line: `✘ Test run with 21 tests in 7 suites failed after 354.558 seconds with 6 issues.` From the bundle: executed 21, passed 16, failed 5, skipped 0. The close: "0 resign(s), 0 other app(s) took the front … verdict: held the front". No restart, no new crash report, no Problem Reporter; the watcher never acted; no build ran on the Mac. Released 04:04:19. Evidence: `notes/plans/vx-1397-screens/runs/u1b/reds-alone` (local).

**Against section 24: ALL FIVE REPEATED, each in its same case on its same line.** The three predicted red are red; the two not predicted are red too. Every other test and case of the five suites is green, as in part 1.

**The Mac was not fully still, and the reading does not rest on that.** The stage holder's load record (a sample every 15 seconds) shows the search index above 90 % of a core from about 03:59:54 to 04:01:24 (three cores at 04:00:39) and from 04:02:55 to 04:03:25. So each failing case is read by its own times, in this run's bundle and in part 1's (the index's windows in part 1: 02:40:29 to 02:42:00, 02:45:31 to 02:47:02, 02:50:33 to 02:52:04):

| Test, the failing case | Its line | In this run | In part 1 | Read |
|---|---|---|---|---|
| `PaneHeaderSignTests.aStepOfTheTourLightsTheActivePanesControlAlone` | `PaneHeaderSignTests.swift:151`: `spotlight.frames[.readFaceSwitch]` is nil | 03:58:45, no index activity | 02:42:24, 24 s after a window closed | not load |
| `PanePressTests.aClickOnAWordPutsTheCaretOnItAndMovesNoPage`, laptop and large | `PanePressTests.swift:58`: the text is not the text with "q" at the clicked offset | 03:58:45 to 03:58:55, no index activity | 02:42:25 to 02:42:35 | not load |
| `SplitModeStabilityTests.aPaneComesBackInItsModeOnItsPage`, laptop, Compare | `SplitFocusStabilityTests.swift:288`: `back.stands(where: left, within: Self.tolerance)` | 03:59:41 to 03:59:49; the first sample with the index busy is 03:59:54 | the whole test 02:45:31 to 02:47:00, inside a window | time alone does not clear the index for this case. Against load: the same pin's large-size Compare case passed at 04:00:30, while the index was at its busiest, and the case that fails is the same one twice |
| `SplitWaitingPlaceTests.aBoardSheScrolledWhileItWaitedOpensThere`, Compare | `SplitWaitingPlaceTests.swift:37`: `active.stands(where: waiting, within: 1)` | 04:02:34 to 04:02:42, no index activity | the whole test 02:51:49 to 02:52:23, across a window's end | not load |
| `WaitingGuardTests.aSurfaceBornWaitingStandsWhereSheWasInItsNote`, Lenses | `WaitingGuardTests.swift:108`: the ring is not on one of her places | 04:03:37 to 04:03:46, as the index's second stretch ended | the whole test 02:53:02 to 02:53:39, outside every window | not load |

**What it says and what it does not.** None of the five is a miss made by a loaded Mac: each is the app's or the pin's. It does not say which; that is the third implementer turn's, trace first. The red-on-the-tree-before evidence for any fix of these five is these two runs from `clean-2`.

## 26. THE ARCHITECT'S RULING on the third turn's traces (2026-12-25, 04:25; by the fourth orchestrator, while the turn is still open: it lands here because beside a live implementer the orchestrator writes only this file and the handoff; the record's rulings point here once the turn has ended)

*Ruled on the record's "Third turn" as pushed at `3ca2586c0`. Spot-checked from the repo, not trusted: the kept log of the small turn holds the doubled key ("beginsqq"); `landingEnabled` is set in two places, both in `TakesBoardView`; the turn's diff is six files, one of them the app's (`Core/Views/TourSpotlight.swift`, +11 −1), no fenced file. Nothing of the turn is compiled or run.*

1. **Red 1, a click on a word: the pin's. ACCEPTED, with its mend** (the text taken as a `String`, a copy, before the key). The caret did land: the seven claims before that line passed at both sizes in both runs. What the runs must show: green on the fixed tree, and red by name under `flip-off`.
2. **Red 3, a Lenses board born waiting: the pin's. ACCEPTED: the Lenses case goes**, four cases stay. No Lenses board arrives on a block today, in one pane or two, live or waiting, so the case asked for something the app does nowhere. Whether Lenses should arrive on her block is the class VX-1402 already names (a mode that forgets its place when it is mounted), not this run's. `place-takes` must turn the Takes case red, alone.
3. **Red 4, the tour's ring: the app's. ACCEPTED, with its mend in `TourSpotlight.swift`** (a door says where its ring last stood each time it registers). It is this batch's own: the flip is what lets a door outlive a change of pane. Its pin is the red one, unedited. It gets a revert of its own (the saying-again taken out) that must turn `aStepOfTheTourLightsTheActivePanesControlAlone` red, alone. The cold reviewer is pointed at it: a remembered frame said again, where the layout may have moved while the door was away.
4. **Red 2, Compare's two reds: the mechanism ACCEPTED as traced; road (b), on six conditions.** A jump longer than a page lands among rows the lazy column never drew; they are placed at a pane's 24-pt start and grow; the next run of the board's rows places every row again, three or four rows off. The rig gives the app's own readings to the tenth of a point.
   - (i) **Ticket VX-1469** carries road (a) (a pane as tall as its text the first time it is placed). Nothing of `PaneSurface` is touched in this run: its first height is shared by every board, has measured facts and pins of its own (VX-788), and is a unit of its own; this run opens nothing new.
   - (ii) **The two pins scroll as she scrolls:** in steps shorter than a page, in every mode and at both sizes by the one road, never a special case for Compare. The claim, its tolerance and what it reads do not change. This is the architect's word for the one edit to batch 0's `SplitModeStabilityTests`; the reason: the pin's single jump is no act the done line names, and the fault it met is not the change of pane's.
   - (iii) **The jump stays in view.** In each of the two pins, one case (laptop, Compare, the jump exactly as today) under a known-issue mark that names VX-1469, with a matcher that admits ONLY the traced state: the same note, the same mode, the page EARLIER by whole rows (the first block on the page before the one she left, by no more than six rows, never the top of the note). Anything else fails by name: the top of the note, another mode, a later place, the other note's text. If the jump ever holds still, the mark itself fails, and VX-1469's fix takes it out.
   - (iv) **Not hollow:** under `flip-off` the stepped pin is still red for Read, Lenses, Compare and Blocks at both sizes and green for Write and Takes, as the record's table has it. A stepped case that stays green under `flip-off` is hollow and is recorded so.
   - (v) **"Older than the flip" is said only as far as it is shown.** The mechanism is measured in the rig; that one pane meets it on today's code is READ, and the record and the ticket say so. It is not needed for acceptance.
   - (vi) **The walk reads it by hand:** Compare in a laptop-size split, the scroller dragged far into a long note, then a change of pane: what moved, in rows; and the same after a wheel scroll: nothing. The author is told, as a call made for her and hers to overrule.
   - *Why this does not reopen the build ruling:* under today's rule the same change of pane puts Compare back at the top of its note; with the flip it is three or four rows off after a jump, and still after a wheel scroll. The done line's "first visible line" holds in every mode for the scrolls she makes by wheel; the jump in a narrow Compare is a named remainder with a ticket.
5. **Part 6's Compare reading: the off-screen probe is allowed** (a compile of a few seconds, `nice -n 10`, only while the count of running builds shows one or none). If it agrees (below Compare's floor the row of panes stands taller than the window and the waiting pane's foot goes with it), the cause is Compare's floor: U3's by the build ruling, present on today's code, and nothing is built here; the walk's seventh picture reads it. If it does not agree, the turn ends with what it showed.
6. **Builds:** no `xcodebuild` of this run starts until the orchestrator passes the word.

## 27. Written before the fixed tree's runs (2026-12-25, 04:40; by the fourth orchestrator; nothing of the fixed tree has run)

**The third implementer turn ended READY-3** (04:06 to 04:38, cut once by an account switch and resumed from its own transcript; tip `3480ba71f`; its code is `34b51f47e`). Spot-checked from the repo and the Mac, not trusted: the tree clean and level with origin, no revert in it, no build alive; four products set aside, their hashes read again by the orchestrator and equal to the turn's. Its traces are ruled in section 26. One thing in its report is not taken: "part 2: not needed". **The measuring suites and their control run again on the fixed tree** (item 4 below).

**The products** (the app's code · the tests, first 16 of the SHA-256): `clean-3` `3d07f764b7a52921` · `053882d94c5ebe1a` (every part of the clean run); `flip-off-3` `0487e8216271be6b` · `df6059ca8c937751` (the control of part 2, and the revert `red-flip`); `park-unspent-2` `31768b2b04a80ff9` · `436533152e35ce0e`; `ring-forgotten` `d8ecd0a4cb49f8ec` · `7889a690c37baafb`. The second half of the reverts (`find-gate`, the four `place-…`, `rules-1`, `rules-2`) is built in a later narrow turn, after the first half has run and is deleted. Every run goes through the batch's runner with its watcher, the test app in front. No freeze is expected.

**The quiet block, in the stage holder's order** (about 40 minutes of claim):

| # | Run | Product | The run's own line should count | Predicted |
|---|---|---|---|---|
| 1 | Part 2, the measuring suites (quiet, nothing else running) | `clean-3` | 9 tests in 4 suites | passes; it prints. A key and its display alike in all three arrangements; the main thread's "whole" under the line; the process's time net of rest OVER the line beside 1,200 blocks in every round, as in section 23. One press on a popover and a find bar in each pane as in section 23 |
| 2 | Its control, the cost suite alone (quiet, straight after) | `flip-off-3` | 7 tests in 3 suites | passes; its rows say "the read tier"; over the same line in every round |
| 3 | Part 3, existing types that judge a time, and the tour's (quiet) | `clean-3` | 138 tests in 19 suites, with 1 known issue | GREEN, as in section 23 |
| 4 | Part 1, this batch and what it stands on (may run beside one small build) | `clean-3` | 76 tests in 17 suites, with 2 known issues | **GREEN.** The five former reds: the click on a word green at both sizes; the tour's ring green; the surface born waiting green in its four cases; the two stepped pins green in every case (24 and 5); the two new jump tests each pass with their known issue RECORDED (VX-1469). Everything green in section 25 stays green |

**How a jump test that is NOT recorded is read, written first.** The implementer saw in its rig that the page sometimes held through the first change of pane. If a jump test fails with "known issue was not recorded", that run is red by name; it is read as "the jump held this time" only if the test's own message shows the page where she left it, and the same test then runs alone twice before anything is changed: a mark that does not hold steadily is a fault of the mark, brought back to the architect, never called a cure of VX-1469. If it fails because the matcher refused (the page somewhere the trace does not allow), it is the app's until traced.

**Item 4, why the measurement runs again, and how a second sample is read (written before the run).** No fix of the third turn touches what the suite times, so the same readings are expected. It runs again because the list is run whole on the tree that is accepted, and because the reading of the P3 condition stands at the rule's edge on ONE sample: a second, with its control beside it in the same quiet stretch, measures the same thing. It is read by the same rule (the ruling "on batch U1b's first report", item 11 and its amendment). **If the second sample gives the rule's same answer** (today's code over the line, the flip beside 1,200 blocks not above today's by the margin in every round), the reading stands, and what is told to the author is both tables. **If it gives a different answer by the rule** (in either direction), neither sample is taken alone: both tables go to the author as they are, a third quiet run with its control is asked of the stage holder, and batch U1b is not accepted before it. **The edge itself** (the flip about 10 ms more process time per key-and-save than today's in rounds 2 and 3 of the first sample, not growing with the note): NOT PREDICTED. Whether it repeats is what this sample asks; either answer is told to her in numbers.

**After the quiet block, beside builds:** part 4 from `clean-3` GREEN (780 tests in 129 suites); part 5 GREEN but for the one red by name, `ShellLandingMountTests.aRemountAfterAFocusRoundTripLandsAtTheRememberedCaret` (885 tests in 131 suites, 5 issues of which 4 known); part 6 RED as in section 22: the same two tests and six issues, the Compare strip included (the third turn's probe says why: below Compare's floor a pane taller than the window takes the bottom bar of the pane beside it below the window's foot; U3's).

**The first half of the reverts, only after part 1 is green:**

| Run | Product | Suites | Must go RED | Must stay green |
|---|---|---|---|---|
| `red-park-unspent` | `park-unspent-2` | `SplitWaitingPlaceTests` | `aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock`, on "the landing is spent" and on its last expectation, whose message names the caret it found (the start of the sixth block) | every other test of the suite; the jump test with its known issue recorded |
| `red-flip` | `flip-off-3` | `SplitFocusStabilityTests`, `SplitModeStabilityTests`, `SplitWaitingPlaceTests`, `PaneHeaderSignTests`, `PanePressTests` | as the batch record's first table for `flip-off`: all seven focus pins (the column at the large size only); the stepped `aPaneComesBackInItsModeOnItsPage` for Read, Lenses, Compare and Blocks at both sizes; `aWaitingPaneShowsItsOwnModeWhereSheLeftIt` in all twelve; `aBoardSheScrolledWhileItWaitedOpensThere`, `aPageThatIsNoNotesStandsStillToo`, `theInkFollowsTheActivePaneAndNothingElseMoves`, and in `PanePressTests` the four that need a waiting editor or board; BOTH jump tests red by name, their marks refusing a page at the top of its note | `aPaneComesBackInItsModeOnItsPage` for Write and Takes. A green among the four boards' stepped cases is a hollow pin and is recorded so |
| `red-ring` | `ring-forgotten` | `PaneHeaderSignTests` | `aStepOfTheTourLightsTheActivePanesControlAlone`, on its third step, alone | the suite's other four tests |

When `red-park-unspent` has shown the replacement red, condition (ii) of the ruling's item 1 is met and the old pin is deleted, in the narrow turn that builds the second half.

## 28. The fixed tree's quiet block — the measurement and its control a second time, parts 3 and 1 (2026-12-25, 06:18 to 06:50, the claim `vx-1397`, the test app in front; run by the fourth orchestrator, four runs back to back; written 2026-12-25, 06:53)

Every run closed "0 resign(s), 0 other app(s) took the front … verdict: held the front"; no restart; the watcher never acted; no build ran on the Mac. Both products' hashes were read with the claim and are section 27's. Released 06:50:37. Evidence: `notes/plans/vx-1397-screens/runs/u1b/part-2-fixed`, `part-2-today-fixed`, `part-3-fixed`, `part-1-fixed` (local). The stage holder's load record over part 1: load up to 8.0, the system's indexing above 90 % of a core in 18 of 68 samples. Part 1's meta counts two new crash reports by time, both of a system service (`proactive_event_tracker`, `com.apple.Trial`), none of the app's.

| Run | Products | The run's own line | From the bundle | Against section 27 |
|---|---|---|---|---|
| Part 2 on the flip (06:18:10 to 06:24:31) | `clean-3` | `✔ Test run with 9 tests in 4 suites passed after 370.032 seconds.` | 9 executed, 9 passed | as predicted: it prints. One press on a popover and a find bar in each pane read as in section 23 |
| The control (06:24:31 to 06:30:34) | `flip-off-3` | `✔ Test run with 7 tests in 3 suites passed after 351.820 seconds.` | 7 executed, 7 passed | as predicted: it prints, its rows say "the read tier" |
| Part 3 (06:30:34 to 06:33:32) | `clean-3` | green, with its 1 known issue | 136 executed, 135 passed, 1 expected failure, 2 skipped | as predicted |
| Part 1 (06:33:47 to 06:50:13) | `clean-3` | `✘ Test run with 76 tests in 17 suites failed after 971.369 seconds with 3 issues (including 1 known issue).` | 76 executed, 74 passed, **1 failed**, 1 expected failure | **NOT as predicted** (green with 2 known issues was predicted) |

**Part 1: the five former reds are GREEN** (the click on a word at both sizes; the tour's ring; the surface born waiting in its four cases; both stepped pins in every case), and so is everything that was green before. The first jump test passed with its known issue recorded, on the traced state to the tenth of a point ("left at offset 2400.0 of 8538.0, top pane "B39 …" at 269.5; came back at offset 2400.0 of 8846.0, top pane "B36 …" at 312.0").

**The one red, by name: `SplitWaitingPlaceTests.aCompareSheJumpedFarIntoWhileItWaitedOpensAFewRowsEarlier`** (lines 36 and 35: the expectation failed, its mark REFUSED what it read, so "Known issue was not recorded"). Its message: "waiting, she scrolled it to offset 1811.0 of 8935.0, top pane "B7 begins here, in plain" at 167.0; active, it stands at offset 1811.0 of 9347.0, top pane "B27 …" at 294.0". The page once active is exactly the traced one (the two earlier runs read B27 at 294.0 of 9347 too). What differs is the reading taken WHILE THE PANE WAITED: "B7 at 167.0", where the same act read "B31 at 283.5" in both earlier runs. Seven rows down is not what stands at offset 1,811, so the reading was taken of rows that were not yet the page's. **By the rule written first (section 27) this is the app's until traced.** It is not retried and nothing is changed: the fourth implementer turn opens with its trace (its brief's item 0). Two things the trace must say: whether the waiting board had drawn the rows the jump landed among when the pin read it, or the pin read too soon; and whether she can make this act at all (a press on a waiting pane's scroller wakes the pane, and a wheel scrolls in steps).

**So "only after part 1 is green" is not met as written, and the architect rules the order.** The first half of the reverts may run from the products as built: each is judged on its own named red and on what was green in this run (everything but that one jump test), and the jump test's state in a revert's run is recorded and NOT judged. The part is run again whole from the final tree's product once the red is traced and mended.

**The typing cost, the second sample** (the middle of each row; rounds 1 · 2 · 3; milliseconds; the first sample is section 23's table).

| | No split | Beside 120 blocks | Beside 1,200 blocks | 1,200 against 120 |
|---|---|---|---|---|
| The flip, the key itself | 7.13 · 7.03 · 7.16 | 6.82 · 6.73 · 6.92 | 7.12 · 7.06 · 6.91 | the same |
| The flip, its display | 4.71 · 4.57 · 4.96 | 5.11 · 5.08 · 5.11 | 4.70 · 5.33 · 5.13 | the same |
| The flip, main thread "whole" | 60.64 · 61.80 · 55.66 | 61.91 · 69.08 · 59.33 | 60.30 · 68.55 · 63.60 | −2.6 % · −0.8 % · +7.2 %: under the line |
| The flip, every thread, whole less rest | 72.33 · 74.52 · 75.14 | 80.24 · 82.18 · 77.48 | 89.05 · 96.72 · 95.49 | **+11.0 % · +17.7 % · +23.2 %: over the line in two rounds of three, not in every round** |
| Today's code, the key itself | 3.31 · 6.97 · 6.93 | 6.89 · 7.30 · 7.24 | 7.18 · 6.72 · 7.07 | the same (round 1 alone read 3.31, unexplained) |
| Today's code, main thread "whole" | 50.27 · 56.14 · 61.25 | 57.20 · 60.43 · 56.65 | 55.31 · 51.28 · 58.96 | −3.3 % · −15.1 % · +4.1 % |
| Today's code, every thread, whole less rest | 71.30 · 71.82 · 71.08 | 75.66 · 82.06 · 76.08 | 84.66 · 85.68 · 87.01 | **+11.9 % · +4.4 % · +14.4 %: over the line in no round** |

- **By the rule, this sample does not stop the batch:** the stop asks for more than 15 % in EVERY round, on the flip, and round 1 reads +11.0 %. The flip beside 1,200 blocks against today's beside 1,200 reads +5.2 % · +12.9 % · +9.7 %: not above the margin in any round.
- **That is NOT the first sample's answer** (there the flip was over the line in every round and the control put the cost on today's code, which was over it too). Here neither app crosses the line in every round. Both samples end with "the batch goes on", by different roads. **By what was written before the run (section 27, item 4), a different answer by the rule means neither sample is taken alone: both tables go to the author as they are, a THIRD quiet run with its control is owed, and batch U1b is not accepted before it.** That stands.
- **Said beside the rule, because both samples show it.** (i) What she would feel is unchanged in both: a key and its display take the same time in every arrangement on both apps. (ii) The process's time for one key and its save, net of rest, grows with the note beside on both apps in both samples; only how much differs (the flip +12.9 to +22.6 ms and today's +14.6 to +20.5 ms in the first; the flip +8.8 to +18.0 ms and today's +3.6 to +10.9 ms in the second). (iii) Beside a note the flip read higher than today's in 11 of 12 comparisons across the two samples: beside 1,200 blocks by −2.0, +13.8, +13.3 ms and +4.4, +11.0, +8.5 ms; beside 120 blocks by +5.6, +10.4, +8.7 ms and +4.6, +0.1, +1.4 ms. So the flip adds a few milliseconds of background work per key-and-save. **The first sample read that addition as not growing with the note; the second does not confirm that:** in its rounds 2 and 3 the addition is larger beside the long note (+11.0, +8.5 ms) than beside the short one (+0.1, +1.4 ms). (iv) With no split at all, where the two apps run the same code, the two runs still differ by 1 to 4 ms here and the main thread's stretch at rest by up to 16 ms: that is the size of what one run against another cannot tell apart.
- **How three samples are read, written before the third runs.** Each is read by the same rule. If the third sample is a stop that its own control does not clear (the flip over the line in every round, and today's code either not over it in every round or below the flip by the margin in every round), the orchestrator does NOT accept batch U1b on the measurement: the three tables go to the author and the build waits for her word, because the invariant is hers and one uncleared stop in three is not the orchestrator's to wave away. If the third sample is a stop cleared by its control, or no stop, the reading stands as "the batch goes on", and what is told to her is the three tables with (ii) and (iii) restated from all nine rounds. The third sample runs from the same two products (`clean-3`, `flip-off-3`), which are therefore not deleted before it.
- **The instrument's limit**, as before: an in-memory, unencrypted library; a floor.

## 29. The first half of the reverts on the fixed tree (2026-12-25, 07:19 to 07:30, the claim `vx-1397`, the test app in front; run by the fourth orchestrator, three runs back to back; written 2026-12-25, 07:31)

The three products' hashes were read with the claim and are section 27's. Every run closed "verdict: held the front"; no restart; the watcher never acted; nothing ran beside. Released 07:30:28. Evidence: `notes/plans/vx-1397-screens/runs/u1b/red-park-unspent`, `red-ring`, `red-flip` (local).

| Run | Products | The run's own line | Against section 27 |
|---|---|---|---|
| `red-park-unspent` (07:19:22 to 07:21:05) | `park-unspent-2` | `✘ Test run with 8 tests in 3 suites failed after 91.265 seconds with 3 issues (including 1 known issue).` (8 executed, 6 passed, 1 failed, 1 expected failure) | **AS PREDICTED.** The one red is `aSurfaceMadeAgainComesBackToHerCaretAndNotToTheDoorsBlock`, on "the landing is spent" (line 93) and on its last expectation (line 106), whose message names what it found: "she left her caret at {4, 0}; the surface made again has it at {1171, 0}". Every other test green |
| `red-ring` (07:21:05 to 07:21:47) | `ring-forgotten` | `✘ Test run with 9 tests in 3 suites failed after 33.058 seconds with 1 issue.` (9 executed, 8 passed, 1 failed) | **AS PREDICTED.** `aStepOfTheTourLightsTheActivePanesControlAlone` red on line 151, alone |
| `red-flip` (07:21:47 to 07:30:19) | `flip-off-3` | `✘ Test run with 28 tests in 7 suites failed after 487.124 seconds with 125 issues.` (28 executed, 9 passed, 19 failed) | **AS PREDICTED, and one name more.** All seven focus pins red, the column at the large size only. The stepped `aPaneComesBackInItsModeOnItsPage` red for Read, Lenses, Compare and Blocks at both sizes and green for Write and Takes: not hollow. `aWaitingPaneShowsItsOwnModeWhereSheLeftIt` red in all twelve. `aBoardSheScrolledWhileItWaitedOpensThere` red for all five boards; `aPageThatIsNoNotesStandsStillToo`, `theInkFollowsTheActivePaneAndNothingElseMoves`, and the four of `PanePressTests` that need a waiting editor or board red; `aRightPressLeavesAWindowThatIsNotTheKeyOneAlone` green. Both jump tests red by name, their marks refusing ("Known issue was not recorded"). **Not named in the prediction: `PaneHeaderSignTests.aLitDoorOfTheBarIsLitOnlyInTheActivePane` is red too** (with the flip off the pane beside has no bar of its own to read); recorded, not traced, nothing rests on it |

**What follows.**

- **Condition (ii) of the ruling's item 1 is MET:** the replacement pin is green on the fixed tree (section 28) and red under `park-unspent`, and its message says where the caret went. The old pin `ShellLandingMountTests.aRemountAfterAFocusRoundTripLandsAtTheRememberedCaret` is deleted in the fourth implementer turn.
- **The ring's mend is shown to matter:** its pin is red without it, alone.
- **One more fact for the trace of part 1's red** (section 28): in `red-park-unspent` the SAME jump test PASSED with its known issue recorded, reading the waiting page as "top pane "B31 …" at 283.5", half an hour after it read "B7 … at 167.0" from `clean-3`. The app's code that the test touches is the same in the two products. So the reading taken while the pane waits is not steady from run to run; which of the pin's moment and the board's drawing moves is the fourth turn's item 0.
- `park-unspent-2` and `ring-forgotten` have run and are read: they may go. `flip-off-3` stays: it is the control of the typing measurement's third sample.

## 30. THE ARCHITECT'S RULING on the fourth turn's trace of the one red (2026-12-25, 07:51; by the fifth orchestrator, while the turn is open; it REPLACES item 4 of section 26)

*Ruled on the record's "Fourth turn" as pushed at `f4a006ccb`, read whole. Nothing of the turn is compiled or run. The reader's code was read by the orchestrator before the trace came (`SplitModeStabilityTests.Page.init`: the topmost `PaneTextView` in a window, on the page, with words; nothing asks whether it is hidden).*

1. **The one red is the PIN's: ACCEPTED.** The reader named text panes the lazy column had taken off the page and left hidden in the view tree. The rig that gives the app's readings to the tenth of a point shows, in 48 jumps with four changes of pane each, the old rule naming B7, B31, B39 while B27 and B36 are what is drawn, and the page's pixels the same after every change; a picture kept since batch 0 shows the same in the app for one reading. No wait steadies it, so nothing is mended by waiting.
2. **The word for the one edit to batch 0's file** (`SplitFocusStabilityTests.swift`, `SplitModeStabilityTests.Page.init`): the topmost pane is chosen among the panes nothing hides (`!view.isHiddenOrHasHiddenAncestor` in its guard), and nothing else in that initializer changes. The reason, by condition (a) of the build ruling: the instrument read what is not drawn. What each pin claims, its tolerance and how far it scrolls stay as they are.
3. **Item 4 of section 26 is WITHDRAWN.** The third turn's trace of Compare's two reds ("placed again three or four rows off") described the reader and not the page; road (b) and its six conditions were ruled on it. What follows:
   - **Both known-issue marks come off.** The two jump tests stay, as PLAIN pins of the same act (one jump far into a narrow Compare, then a change of pane; and the same while it waits), under names that say what they now ask; `firstBlock` and `stands(aFewRowsBefore:)` go with the marks.
   - **The stepped scroll stays** in the two pins that have it: it is how she scrolls with a wheel, it ran green whole on the fixed tree, and the jump is pinned beside it. Putting the single jump back would be a third edit to the same pin of batch 0 for no gain in what is claimed.
   - **The plain jump pins are the app's own answer to this trace.** Green from the final product: the page stands in the app after a jump, as the rig says. RED: the page does move in the app, the trace is refuted for the app, and it is the app's until traced again; no mark goes back without that trace.
   - **One printed line in each jump pin, asserting nothing,** taken before the change of pane: the topmost pane by the OLD rule (hidden ones counted), with its first words, its place and whether something hides it, beside what the pin now reads. So the app's own log says what the rig said, or does not. A small helper beside the suite's own extensions in `SplitWaitingPlaceTests.swift`; no line of it in `Page.init`.
4. **Not hollow, on the final tree.** The reader and two pins changed after `red-flip` ran, so the `flip-off` edit is built once more on the final tree, as `flip-off-4`, and run as `red-flip-4` over the same five suites: everything section 29 found red is red again, the two jump pins now red as plain failures (today's code brings Compare back at the top of its note), `PaneHeaderSignTests.aLitDoorOfTheBarIsLitOnlyInTheActivePane` red (now predicted), and `aPaneComesBackInItsModeOnItsPage` green for Write and Takes. `flip-off-3` is not touched: it stays the control of the typing measurement's third sample. `red-park-unspent` and `red-ring` stand as run: neither's named red reads a page through this reader.
5. **What the run from the final product now also carries.** Batch 0's two mode pins and `SplitWaitingPlaceTests` read Takes, Lenses and Compare through this reader, and a green after a jump may have compared one hidden pane with itself (the turn's point 3). So the build ruling's fourth point (a mounted board holds still in every mode) rests, for those three modes, on part 1 from `clean-4`: every case green with the corrected reader. A red there is the app's until traced.
6. **VX-1469 describes a movement nothing has shown.** It is corrected on the board only after part 1 from `clean-4` is read and the walk has compared the page's pixels across a jump and a change of pane in the Debug app: closed with the reason if the page stands; standing as filed if it moves. The call told to the author on 2026-12-25 at 04:25 (Compare's jump left unfixed) is withdrawn on her list today in plain words, as a correction, with what is and is not yet shown.
7. **The order of products** (each a clone of `Build/Products` alone, `df -g /` read before each, none under 40 GB free): `clean-4`, `flip-off-4`, then the seven of the second half in the brief's order. `clean-2` is deleted by the orchestrator now (read by no step since the fixed tree), which makes the room for the ninth.
8. **In READY-4:** the two pins' new names; the diff line of the brief's piece 2, which now shows the old test's deletion, the reader's one line, the two pins and their helper, and nothing else between `clean-3`'s tree and `clean-4`'s; the predictions for part 1 (76 tests less the deleted pin's none: say the count; green, with NO known issue of this batch) and for every revert.

## 31. Written before the final tree's runs (2026-12-25, 08:09; by the fifth orchestrator; nothing of the final tree has run)

**The fourth implementer turn ended READY-4** (07:39 to 08:07; tip `63bfabb99`; its code is `cbf885689`). Spot-checked from the repo and the Mac, not trusted: the tree clean and level with origin, no revert in it, no build alive; the diff since `clean-3`'s tree is three test files (the old pin's deletion; the reader's one line and its doc; the two jump pins made plain, with the helper that prints), read line by line against section 30: as ruled, and no line of the app. Hashes read again: `clean-4` `0b786ffc750ecdae` · `fa2ccfa6beb1335a`; `flip-off-4` `65e3cf9229529fbc` · `c82480f87e17aa63`. The other seven products are in the turn's table.

**The predictions are the record's "Fourth turn" table** ("The runs, and what each must say"), pushed before any run, and they are taken as written: part 1 GREEN, 76 tests in 17 suites with no known issue; the two small runs green, 12 tests in 5 suites each; part 4 green (780 in 129); part 5 green (884 in 131, 4 older known issues); part 6 red by the same two tests and six issues; `red-flip-4` 19 of 28 red by section 29's names with both jump pins as plain failures; the seven of the second half each red by its named pins alone.

**How they are read, written first.**

- **The line each jump pin prints** (in part 1 and in both small runs). The trace of section 30 is SHOWN IN THE APP if a line names, by the old rule, a pane that is hidden and is not the pane the pin reads. A line that says "not hidden", or names the same pane on both sides, shows nothing either way: the rig has then not answered for the app in that run, and the record says that the trace rests on the rig and on the pins' green. The pin's own verdict is the claim either way: green means the page stands.
- **A red in a jump pin, or in any Takes, Lenses or Compare case of the two mode pins or of `SplitWaitingPlaceTests`, is the app's until traced** (section 30, items 3 and 5). The run is not repeated to turn it green, and the walk does not start on it.
- **The small runs are the same 12 tests twice more.** A pin that is green in one of the three runs and red in another is unsteady; an unsteady pin is a fault of the pin and comes back to the architect before acceptance.
- **Part 6 is red by design** (U3's). Its issues are compared by name with section 22's; a seventh is a finding.
- **Each revert is judged on its named reds and its named greens.** A pin that stays green under its revert is hollow for that row and is recorded so. A name red beyond the prediction is recorded, and traced only if acceptance would rest on it.
- **The third sample of the typing measurement** runs from `clean-3` and `flip-off-3` (labels `part-2-third`, `part-2-today-third`), quiet, and is read by section 28's rule alone (its last bullet but one). A run that is itself invalid (the front lost, the Mac not quiet) is no sample.

**What accepts U1b's tests:** part 1 green with no known issue of this batch; both small runs green; parts 4 and 5 green; part 6 the same six issues; all eight reverts red as named, with the first half's two that stand as run (section 29); and a third sample that is not a stop its control does not clear. The walk comes after that, and U1b itself is accepted or refused after the walk.

## 32. The typing measurement's third sample and its control (2026-12-25, 11:54 to 12:07, the claim `vx-1397`, a quiet Mac, the test app in front; `clean-3` and `flip-off-3`, their hashes read with the claim and equal to section 27's; run by the fifth orchestrator, two runs back to back; written 2026-12-25, 12:09, while part 1 of the final tree runs)

Both runs closed "0 resign(s), 0 other app(s) took the front … verdict: held the front"; no restart; no new crash report; the watcher never acted; the stage holder's quiet order was out to every session; the load before the first run was 1.86. Evidence: `notes/plans/vx-1397-screens/runs/u1b/part-2-third`, `part-2-today-third` (local). The table is made by `notes/plans/vx-1397/u1b-typing.py.txt`, which gives sections 23's and 28's tables from their logs to the last digit.

| Run | Products | The run's own line |
|---|---|---|
| `part-2-third` (11:54:49 to 12:01:07) | `clean-3` | `✔ Test run with 9 tests in 4 suites passed after 370.556 seconds.` (9 executed, 9 passed) |
| `part-2-today-third` (12:01:07 to 12:07:07) | `flip-off-3` | `✔ Test run with 7 tests in 3 suites passed after 352.233 seconds.` (7 executed, 7 passed) |

**The typing cost, the third sample** (the middle of each row; rounds 1 · 2 · 3; milliseconds).

| | No split | Beside 120 blocks | Beside 1,200 blocks | 1,200 against 120 |
|---|---|---|---|---|
| The flip, the key itself | 6.31 · 6.85 · 6.83 | 6.51 · 6.62 · 6.49 | 6.93 · 6.68 · 6.80 | the same |
| The flip, its display | 5.42 · 4.72 · 4.48 | 5.24 · 5.14 · 5.20 | 5.16 · 5.60 · 5.03 | the same |
| The flip, main thread "whole" | 51.70 · 57.69 · 62.91 | 52.65 · 58.20 · 62.84 | 64.62 · 59.56 · 60.72 | +22.7 % · +2.3 % · −3.4 %: not over the line in every round |
| The flip, every thread, whole less rest | 74.37 · 69.47 · 74.47 | 79.86 · 76.16 · 76.89 | 94.31 · 91.78 · 91.92 | **+18.1 % · +20.5 % · +19.5 %: over the line in every round** |
| Today's code, the key itself | 6.47 · 6.56 · 6.84 | 6.74 · 6.85 · 6.88 | 6.70 · 7.01 · 6.80 | the same |
| Today's code, main thread "whole" | 57.05 · 51.45 · 55.42 | 54.58 · 55.06 · 55.13 | 54.81 · 56.15 · 48.25 | +0.4 % · +2.0 % · −12.5 % |
| Today's code, every thread, whole less rest | 70.24 · 71.10 · 68.67 | 76.26 · 75.08 · 74.33 | 88.84 · 91.45 · 93.17 | **+16.5 % · +21.8 % · +25.3 %: over the same line in every round** |

- **By the rule (section 28, its last bullet but one; the ruling "on batch U1b's first report", item 11 and its amendment): the third sample is a stop that its control CLEARS.** On the process's time net of rest the flip is over the line in every round; today's code is over the same line in every round; and the flip beside 1,200 blocks against today's beside 1,200 reads +6.2 % · +0.4 % · −1.3 %, above the margin in no round. On the main thread's time the flip is not over the line in every round. **So the reading stands: the cost that grows with the note beside is today's (VX-618's class), and the batch goes on.** There is no fourth sample.
- **The three samples, by the rule:** the first a stop cleared by its control; the second no stop; the third a stop cleared by its control.
- **Said beside the rule, from all nine rounds, in numbers, because the invariant is the author's.**
  - (i) *What she would feel is unchanged in all three samples:* a key takes 6.3 to 7.4 ms and its display 4.5 to 5.6 ms in every arrangement on both apps (one round of today's code in the second sample read 3.3 and 3.0 with no split, unexplained).
  - (ii) *The process's time for one key and its save, net of rest, grows with the note beside on BOTH apps in every one of the nine rounds.* From 120 to 1,200 blocks beside: the flip +12.9 · +22.6 · +19.2, then +8.8 · +14.5 · +18.0, then +14.5 · +15.6 · +15.0 ms; today's code +20.5 · +19.1 · +14.6, then +9.0 · +3.6 · +10.9, then +12.6 · +16.4 · +18.8 ms. Over the 15 per cent line: the flip in 8 rounds of 9, today's code in 6 of 9.
  - (iii) *Beside a note the flip read higher than today's in 16 of 18 comparisons of that same number,* by between −2.0 and +13.8 ms per key-and-save: beside 1,200 blocks −2.0 · +13.8 · +13.3, then +4.4 · +11.0 · +8.5, then +5.5 · +0.3 · −1.2; beside 120 blocks +5.6 · +10.4 · +8.7, then +4.6 · +0.1 · +1.4, then +3.6 · +1.1 · +2.6. *Whether that addition grows with the note is not settled by nine rounds:* it was larger beside the long note in 5 rounds and smaller in 4.
  - (iv) *On the main thread,* one key and the second and a half after it took more time on the flip than on today's code beside 1,200 blocks in 9 rounds of 9 (+5.1 · +8.4 · +11.1, then +5.0 · +17.3 · +4.6, then +9.8 · +3.4 · +12.5 ms), and beside 120 blocks in 8 of 9 (−1.9 to +8.7 ms). Most of it is in the stretch at rest (third sample, beside 1,200: 34.1 · 34.8 · 36.2 ms on the flip against 25.9 · 27.6 · 21.9). With no split, where both apps run the same code, the same number differs from run to run by up to 10 ms either way, so each single difference is at the size of what one run against another cannot tell apart; that all nine point the same way is what is said here. The rule judges the main thread by its growth with the note, and by that it does not stop.
- **The instrument's limit**, as before: an in-memory, unencrypted library; a floor.
- **One press on a popover and a find bar in each pane** read as in section 23 (the two bars share the system's search words; A's count stands stale beside a field that says "light").
- `clean-3` and `flip-off-3` have no further run owed: they go at the stage holder's word.

## 33. The final tree — part 1 (2026-12-25, 12:07:37 to 12:24:09, the claim `vx-1397`, the test app in front, in the same claim as section 32; `clean-4`, the app's code `0b786ffc750ecdae`, the tests `fa2ccfa6beb1335a`, read with the claim; run by the fifth orchestrator; written 2026-12-25, 12:25)

The run's own line: `✔ Test run with 76 tests in 17 suites passed after 972.526 seconds.` From the bundle: executed 76, passed 76, failed 0, no expected failure, skipped 0. The close: "0 resign(s), 0 other app(s) took the front … verdict: held the front". No restart, no new crash report, no Problem Reporter; the watcher never acted; the load before it 2.43. Released by hand at 12:24:15. Evidence: `notes/plans/vx-1397-screens/runs/u1b/part-1-final` (local).

**Against the prediction (the record's "Fourth turn" table; section 31): AS PREDICTED.** Green, 76 tests in 17 suites, NO known issue. Every case of the two mode pins and of `SplitWaitingPlaceTests` in Takes, Lenses and Compare is green with the reader that counts only what is drawn, so the build ruling's fourth point stands for those three modes on this run (section 30, item 5). Both plain jump pins are green.

**The trace of section 30 is SHOWN IN THE APP.** What each jump pin printed before its change of pane:

    [VX-1397] laptop, Compare, jumped while active · topmost pane, the hidden ones counted: "B39 begins here, in plai" at 269.5, hidden · the pin reads: offset 2400.0 of 8538.0, top pane "B36 begins here, in plai" at 312.0
    [VX-1397] laptop, Compare, jumped while it waited · topmost pane, the hidden ones counted: "B31 begins here, in plai" at 283.5, hidden · the pin reads: offset 1811.0 of 8935.0, top pane "B27 begins here, in plai" at 294.0

By the old rule the topmost pane is a hidden one (B39, B31: the very readings the earlier runs printed), and it is not the pane that is drawn (B36, B27: the readings those runs printed after the change of pane). The page stood through the change in both pins. What is still owed before VX-1469 is corrected on the board: the two small runs (the same pins twice more) and the walk's comparison of the page's pixels across a far jump and a change of pane in the Debug app.

## 34. The final tree — the rest of its runs, in pieces (2026-12-25, from 15:19, the claim `vx-1397` taken anew for each piece, the test app in front; `clean-4` `0b786ffc750ecdae` · `fa2ccfa6beb1335a` and the eight reverts, each product's hashes read with its claim; run by the fifth orchestrator; none of these runs is timed, and other sessions' low-priority builds may run beside them)

**Who read what.** At the author's word the orchestrator's model was changed from Fable 5.2 to Opus 5.6 at xhigh effort at 15:42:42 on 2026-12-25; the seat, the claim name, the rules and the stopping point are the same. The rows that ended before 15:42:42 (`small-1`, `small-2`, `part-6-final`) were read before the change, every later row after it. The products, the runner and the predictions did not change with it.

Every run below closed "0 resign(s), 0 other app(s) took the front … verdict: held the front", with no restart and no new crash report, and the watcher never acted, unless its row says otherwise. Evidence: `notes/plans/vx-1397-screens/runs/u1b/<label>` (local). Each row is read against the record's "Fourth turn" table and section 31.

| Run | Product | When, and the load before | The run's own line | Against the prediction |
|---|---|---|---|---|
| `small-1` | `clean-4` | 15:19:10 to 15:23:54 · 3.44 | `✔ Test run with 12 tests in 5 suites passed after 274.883 seconds.` | AS PREDICTED. Its jump pins printed "B39 … at 269.5, hidden" beside the drawn B36 at 312.0, and **"B7 … at 167.0, hidden"** beside the drawn B27 at 294.0: the very reading that turned the fixed tree's part 1 red (section 28) is a hidden pane, and the pin passes over it |
| `small-2` | `clean-4` | 15:23:54 to 15:28:39 · 2.18 | `✔ Test run with 12 tests in 5 suites passed after 273.617 seconds.` | AS PREDICTED. It printed B39 hidden beside B36, and B31 hidden beside B27 |
| `part-6-final` | `clean-4` | 15:28:39 to 15:35:06 · 2.14 | `✘ Test run with 7 tests in 4 suites failed after 376.559 seconds with 6 issues.` (7 executed, 5 passed, 2 failed) | AS PREDICTED, red by name: the same two tests and the same six cases as section 22 (`aBooksModesStayInsideTheirPane` in both voices; `nothingAPaneHoldsDrawsOutsideItsPane` in its same four settings), and the same faults in each case, Compare's strip among them. U3's |
| `part-4-final` | `clean-4` | 16:04:44 to 16:14:33 · 3.06 | `✘ Test run with 780 tests in 129 suites failed after 575.306 seconds with 1 issue.` (774 executed, 773 passed, 1 failed, 6 skipped) | **NOT AS PREDICTED (green).** `SplitLibraryOverdrawTests.theLibraryStaysInsideItsPane`, one case of four: left pane, laptop window, Terminal. Section 35 |
| `red-find-gate` | `find-gate` | 16:14:33 to 16:15:21 · 3.53 | `✘ Test run with 6 tests in 3 suites failed after 37.500 seconds with 2 issues.` | AS PREDICTED: `replaceAllInEveryTakeReachesNoTakeOfANoteThatWaits`, alone |
| `red-place-write` | `place-write` | 16:15:21 to 16:16:07 · 4.29 | `✘ Test run with 6 tests in 3 suites failed after 37.412 seconds with 3 issues.` | AS PREDICTED: the Write case of `aSurfaceBornWaitingStandsWhereSheWasInItsNote`, alone |
| `red-place-takes` | `place-takes` | 16:16:07 to 16:16:52 · 3.16 | `✘ Test run with 6 tests in 3 suites failed after 37.319 seconds with 2 issues.` | AS PREDICTED: the Takes case, alone |
| `red-place-read` | `place-read` | 16:16:52 to 16:17:38 · 2.78 | `✘ Test run with 6 tests in 3 suites failed after 37.471 seconds with 2 issues.` | AS PREDICTED: the Read case, alone |
| `red-place-blocks` | `place-blocks` | 16:17:38 to 16:18:23 · 2.07 | `✔ Test run with 6 tests in 3 suites passed after 37.408 seconds.` | **NOT AS PREDICTED (the Blocks case red): the pin is HOLLOW for its Blocks row.** Section 35 |
| `part-5-final` | `clean-4` | 16:18:23 to 16:27:08 · 3.18 | `━ Test run with 884 tests in 131 suites passed after 501.066 seconds with 4 known issues.` (874 executed, 874 passed, 10 skipped) | AS PREDICTED: green; the four known issues are marks inside existing tests, none of this run's |
| `red-rules-1` | `rules-1` | 16:27:09 to 16:27:45 · 2.71 | `✘ Test run with 12 tests in 4 suites failed after 26.201 seconds with 9 issues.` | AS PREDICTED: its three names, no other |
| `red-rules-2` | `rules-2` | 16:27:45 to 16:28:54 · 3.43 | `✘ Test run with 14 tests in 4 suites failed after 60.984 seconds with 26 issues.` | AS PREDICTED: `aRightPressOpensTheMenuOfALivePage` and all five of `PaneHeaderSignTests` |
| `red-flip-4` | `flip-off-4` | 16:28:54 to 16:37:29 · 3.86 | `✘ Test run with 28 tests in 7 suites failed after 489.012 seconds with 123 issues.` (28 executed, 9 passed, 19 failed) | AS PREDICTED: 19 of 28, name by name and case by case the reds of section 29's `red-flip`, both jump pins now as plain failures; `aPaneComesBackInItsModeOnItsPage` green for Write and Takes |

**The jump pins are steady:** green in three runs of three from `clean-4` (section 33 and the two above), while the hidden pane the old rule would have named changed between them (B31, B7, B31).

## 35. The final tree's runs are read: U1b's tests are NOT ACCEPTED (the architect, 2026-12-25, 16:39)

By section 31's last paragraph, written before any of these runs, two things are missing: part 4 is not green, and one revert of eight is not red. Everything else it asks for is there (part 1, both small runs, part 5, part 6's six issues, seven reverts by name, and a third sample that is no uncleared stop). Neither run was repeated, and the acceptance walk does not start before the two are settled.

**1. Part 4's red: a block's drag grip, drawn in the page BESIDE the Library in four pictures of five.** The test puts the Library into the left pane beside a note, in five states, and takes a 200-pt strip of the OTHER pane beside each; the strip most states leave is the measure. In the failing case the strip beside the FIRST state shown, "Library List", differs from the other four by 71 pixels, reaching 17.0 pt from the divider at an even split and 89.5 pt with the Library at its narrowest. The Library itself is inside its pane in both runs (every reading of the panes is the same, line for line, as in the first part 4, which was green).

*What the mark is, seen (corrected 16:42: this section first said that no picture was kept and guessed at a caret; both were wrong).* The run's bundle holds the test's pictures (`xcrun xcresulttool export attachments --path …/result.xcresult --output-path … --test-id 'SplitLibraryOverdrawTests/theLibraryStaysInsideItsPane(_:)'`). Compared by a script, the pane beside the Library is the same to the pixel in the four later states, and the first differs in one box of 5 × 8 pt; a crop shows Write's six-dot block grip beside the paragraph "A2 …", standing in the four later states and missing in the first. In the green run's pictures the same pane is the same in all five states, and the grip is in none.

*Why, as far as it is read.* Write draws that grip on the block under the pointer and nowhere else (`BlockDecor.noteHover`, `renderHandles`; the setting `hoverHandles`), and hears the pointer through a tracking area that is active in the key window. So the picture depends on where the Mac's pointer rested while the test's window stood under it, and on when AppKit told the page about it: a page that waits still shows the grip under the pointer. *Where the pointer was (16:42; the stage holder's own readings).* It rested at 1000, 569 from the screen's top left: the last click before these runs landed there at 16:02:49, and it still stood there at 16:41:47, after all ten. The test's window has its content at the screen's bottom left (`SplitWorld.mount`), so the pointer lay at 1000, 324 in the window: in the right half, where the note is, and on the sixth and last line of the block "A2", whose lines run from 230.5 to 315.5 with the next block at 339.5 (read from the picture by a script). **It is the very block whose grip is drawn, in the pane the pointer was in.** For the green run of 01:49 the pointer's place was not kept.

**RULED: the red is the INSTRUMENT's.** The test compares pictures of a window on the real screen and lets the pointer into them. No line of the app is changed for it. The fifth turn proposes the mend and the next orchestrator rules it, inside these bounds: the count does not depend on where a pointer rests; no tolerance in pixels; no test that moves the pointer; `SplitPaneOverdrawTests.swift` (batch 0's) changes only in the rig that takes the pictures, never in what its pins claim. Not explained, and nothing rests on it: why the grip was missing in the first state shown. From now on the stage holder parks the pointer in the menu bar before a run in front and names the place; that hides the sensitivity and does not mend it. Whether a waiting page SHOULD light a grip under the pointer is not this test's question; the walk's step 14 reads what a press on it does.

**2. The Blocks row of `aSurfaceBornWaitingStandsWhereSheWasInItsNote` is hollow.** With the Blocks workbench's guard taken out the test stays green. *Read, not measured:* the test asks a DEBUG record of the workbench (`BlocksWorkbenchOracle`) which row is hers, and that record is written only when the row CHANGES; the workbench made before the window lost the keyboard has already written her row there, a workbench born without a row changes nothing, and nothing clears the record between them. Its second claim (the app's own current block) holds whenever the pane's note is registered again. So the test may be reading the surface that is gone. If that is right the guard is needed and right as built, and the pin's reading is at fault; if a trace shows that her row comes back without the guard by some other road, the guard goes, with that reason (the brief's item 5a allows either).

**What follows.** One narrow implementer turn ("Batch U1b, fifth turn", in the record), trace first, each ruled before it is mended; then part 4 whole and `WaitingGuardTests` from the new clean product, and the Blocks revert again on it. No other revert is run again unless the mend touches what it guards. The walk comes after that.

**Decided (16:42, the coordinating session's word): the fifth turn runs, under the next orchestrator, and it is the LAST builder turn of this wave for U1b.** If U1b's tests are then accepted by the rule below, the walk follows in its two halves and then the stop; if they are not, the run stops at the seam before the walk, U1b not accepted, the reasons named, the flip left on in the branch.

**What accepts U1b's tests after the fifth turn, written before it starts.** (i) Part 4 whole from `clean-5` green (780 tests in 129 suites), on its one run; a red there is read, never repeated away. (ii) `WaitingGuardTests` green from `clean-5`, and its Blocks case RED from the rebuilt Blocks revert, alone; or, if the trace shows the guard was never needed, the guard gone with that reason and the case green. (iii) **The other runs of section 34 and part 1 (section 33) stand as read if and only if nothing but test code separates `clean-5` from `clean-4`'s tree** (`git diff cbf885689..HEAD -- App Sources`, quoted). If a line of the app changes, part 1 whole runs again from `clean-5`, with every suite whose code names what changed, and the revert of that line. (iv) The typing measurement stands (section 32) unless what it times is changed.

## 36. The fifth turn (opened 2026-12-25; by the sixth orchestrator; the rulings of the turn land here before anything is mended)

**Its bounds, sharpened at 16:53 before it starts (the coordinating session's word).** The turn changes no line of the app. Section 35's second road for the Blocks row ("the guard gone with that reason and the case green") is closed for this turn: if the trace shows the guard is not needed, that is written and the run stops for the coordinating session's word. VX-1472 is read in the turn and mended nowhere in this wave; U1b's acceptance turns on it only if this build shows it worse than the released app. The rest of section 35's rule for accepting U1b's tests stands word for word.

**RULED on the turn's two traces (17:02; the record's "Fifth turn" as pushed at `e7b89957a`, read whole; the lines each rests on read by the orchestrator in the code; nothing built, nothing run).**

1. **A, the mark beside the Library: the INSTRUMENT's, and its trace is ACCEPTED**, the missing piece of section 35 with it (why the first state had no grip). Turning `hoverHandles` off is refused for the reason the trace gives: the bottom bar's hover ground lies in the same strip and counts too, and the test would write the app's own preference.
2. **A, the mend: ACCEPTED as proposed, all four parts.** The rig's window stands where the pointer is not; `SplitWorld.mount` takes a place that is `.zero` unless told, so every other suite's window stands where it stood; the pure placement has its own small test, and part 4 is **781 tests in 129 suites**. Two conditions. (a) A pointer that has come in during the run turns the case RED under the instrument's own name; its strip is never dropped in silence. (b) The place is asked for in `SplitPaneOverdrawTests.faults` alone; no other suite's mount changes.
3. **`SplitPaneOverdrawTests.nothingAPaneHoldsDrawsOutsideItsPane` gets the same mend,** since it is the same function. `PaneHeaderSignTests` and `SplitBookTests`: no change, for the reasons in the record.
4. **B, the Blocks row: the PIN's; the guard is needed and stays.** Read in the code: the record is written only by `.onChange(of: focusedBlockID)`, a leaving workbench withdraws its panel's record and not its row's, and the seed asks `placeThisRun(in:)` only behind the guard. **The mend is ACCEPTED** with one line more: before the reset, while the window is not the key one, the pin says as a premise that the record holds `mine` (the first workbench did light her row), so that the reset never hides a premise that failed.
5. **What the mended Blocks row asks is new:** no run has yet read the workbench born waiting. Green says the guard works in the app; RED from `clean-5` is the app's until traced, U1b's tests are then not accepted, and there is no further turn in this wave.

**One condition added before any run, and why.** Section 35's rule does not run part 6 again. But the mend changes the rig that part 4's pin and part 6's share, and a rig that had stopped seeing would leave part 4 green. So part 6 runs once more from `clean-5` (label `part-6-five`, about 6.5 minutes), as the proof that the mended rig still sees a surface drawn over its neighbour: the same two tests red in the same six cases as `part-6-final`, with the same surfaces named in each. Pixel counts are compared and any difference is written down; a case that has turned green, or a surface that is no longer named, means part 4's green proves nothing, and U1b's tests are not accepted on it. The rest of section 35's rule stands word for word.

**Written before the fifth turn's runs (17:12; nothing of the turn has run).** The turn ended READY-5; its predictions are the record's "Fifth turn" table, pushed at `454c1d2fe`, and are taken as written. How they are read:

- `guards-five` GREEN, 6 tests in 3 suites. Its Blocks case red on `focusedBlockID == mine` at the end is the app's until traced; red on its premise line is the pin's. Either way U1b's tests are not accepted.
- `red-place-blocks-5` RED by the Blocks case of `aSurfaceBornWaitingStandsWhereSheWasInItsNote` alone, by one issue. Green again: the pin is still hollow, and U1b's tests are not accepted.
- `part-6-five` RED in the same two tests and six cases as `part-6-final`, the same surfaces named, no line of the instrument. A case gone green or a surface no longer named: part 4's green proves nothing.
- `part-4-five` GREEN, 781 tests in 129 suites, 6 skipped, every strip line "5 of 5 surfaces", no line of the instrument.
- A case that says "THE INSTRUMENT, not the app" is no reading of the app: a pointer was moved over the window. It is red by name; whether that run may be made once more is asked of the coordinating session, not decided here.
- Each run counts only if it closed "verdict: held the front".

## 37. The fifth turn's four runs are read: U1b's tests are ACCEPTED (the architect, 2026-12-25, 17:31)

One claim (`vx-1397`, 17:13 to 17:31:10, released by hand), the test app in front, each run made once, by the sixth orchestrator. `clean-5` `d1e984888efc7eb1` · `df56cf6bd29d2f2d`, `place-blocks-5` `0b975c2cec3439f3` · `7f588525c9e5774f`, read again with the claim. The pointer was parked by the stage holder at x 900, y 8 from the top left and never came over a window. None of the runs is timed; other sessions' builds may have run beside them. Every run closed "verdict: held the front", with no restart and no new crash report.

| Run | The run's own line | Load, start and end | As written before it |
|---|---|---|---|
| `guards-five` | "✔ Test run with 6 tests in 3 suites passed after 37.533 seconds." | 3.15 · 2.69 | yes |
| `red-place-blocks-5` | "✘ Test run with 6 tests in 3 suites failed after 37.443 seconds with 1 issue." | 2.69 · 2.01 | yes: the Blocks case alone, on `focusedBlockID == mine`; its premise held |
| `part-6-five` | "✘ Test run with 7 tests in 4 suites failed after 377.120 seconds with 6 issues." | 2.01 · 3.46 | yes, red by design: see below |
| `part-4-five` | "✔ Test run with 781 tests in 129 suites passed after 583.060 seconds." | 3.46 · 3.83 | yes: 775 executed, 6 skipped |

**The five conditions (sections 35 and 36, written before any of these runs).**

1. *Part 4 whole, green on its one run.* Held. Laid beside `part-4-final` test by test: one test is new (`theRigsWindowStandsWhereThePointerIsNot`), one changed (`theLibraryStaysInsideItsPane`, failed then, passed now), none is gone. Its eight strip readings each say "5 of 5 surfaces"; no line of the instrument. 127 types named and 123 suite starts in the log, as in `part-4-final`; every named type has a result in the bundle.
2. *The guards green, the Blocks revert red alone.* Held. The Blocks guard is now held by a pin that turns red without it, and the workbench born waiting lights her row.
3. *The other runs stand.* Held: `git diff --stat cbf885689..HEAD -- App Sources` names `SplitPaneOverdrawTests.swift`, `SplitShellHarness.swift` and `WaitingGuardTests.swift`, 81 insertions and 4 deletions, and nothing else.
4. *The typing measurement* (section 32) stands: the app's machine code in `clean-5` is `clean-4`'s to the byte.
5. *The mended rig still sees.* Held: `part-6-five` is red in the same two tests and the same six cases as `part-6-final`, with 30 · 30 · 16 · 12 faults; the same 37 strip readings with the same pixel counts, and the same 294 pane readings, none differing.

**What this does not say.** The tests are accepted; batch U1b is NOT. Its acceptance is the walk's. That the pointer lit the mark in `part-4-final` is a trace that was read and is consistent with these runs; no run put a pointer there on purpose to show it. The red of part 6 is still red, and is U3's.

**Next:** the acceptance walk, in two halves, from `clean-5`.

## 38. The walk's first half is read: batch U1b is NOT ACCEPTED (the architect, 2026-12-25, 18:24)

Walked 17:53 to 18:21 from `clean-5` on a library of its own, by a fresh walker (the record, "The acceptance walk", "The first half"). Read by me from its rows and numbers; checked on the Mac before the stage was released at 18:23:09: no app alive, the preferences equal to the export (1524 keys, 0 differ), the library's folder the same number, the clipboard empty, the button up. I opened no picture and drove nothing again.

**What held.** The changes of pane themselves, which is what this batch is for: at both sizes, in Write, Takes, Read, Lenses, Compare and Blocks beside Write, only the two headers' ink, the caret and the grip under the pointer changed; the heights, first lines, selections, the scrolled place, the find bar's words and count, and each pane's own ⌘Z were as left. A click on a word, the checkbox, the find field, a tag and the right press held.

**What refuses it: F1.** After Esc (or Done) in Find, the keyboard is in the WAITING note. Letters land in neither note, which is VX-1472 as the released app has it. What this build adds: a ⌘Z there spends one step of the waiting note's undo without a word, so her own word in it can no longer be taken back; and with an older step under it, the next ⌘Z put a letter back into the wrong word ("there wkas a saddle"). Four times out of four the keyboard went to the waiting note; the undo was spent each time ⌘Z was pressed. The rule for this step was written before the walk (the brief's step 9): worse than the released app counts against acceptance. It is worse: her words in a note she is not in can change.

- *How far the comparison is shown.* This build's half is WALKED. The released app's half is READ, not walked: on `main` a read page's text views are built with `allowsUndo: false` or answer with a history that nothing was typed into (`PaneSurface.makeSurface`), so there is no step to spend. Nobody pressed it on the released build.
- *A lead, not a ruling.* The road is in the record's "Fifth turn", C. Two places could hold a mend: the waiting editor's own answers (the keyboard, the undo it offers while it waits), and the keyboard's way back when Find closes (VX-1472 itself). Whoever takes it traces first.

**F3 also stands open against it:** after the window changes size, each pane's words move once, 16 to 32 pt, when that pane is next made active, and in four of six cases the page was drawn out of step with the app's own numbers until then. That is a movement at a change of pane, inside "hold still", and not traced. **F4** (a woken pane's selection stays grey after a press on its bar, until she types) is the batch's too, and small.

**F2 is not this batch's, by reading:** the name's field opens without the keyboard. It happens with one pane alone; this branch changed only the ink in that code, and the line that asks for the keyboard is `main`'s. Not walked on a build of `main`. A ticket of its own: VX-1489.

**The ruling.** U1b is not accepted, and by the bound no further implementer turn starts in this wave. Its tests stay accepted (section 37): they hold what they ask, and none of them asked this. The flip stays on in the branch as it stands, unaccepted; nothing is reverted; nothing of it is called done.

**Owed by whoever resumes, in this order:** F1 traced and mended, with a pin that asks what ⌘Z does while the keyboard is in a waiting note; F3 traced (the same resize driven on `main` first: whose is it?); F4; then the steps of the walk those mends touch, again.

## 39. The walk's second half is read: U1b stays not accepted, and the list for a mend (the architect, 2026-12-25, 19:15)

Walked 18:42 to 19:09 from `clean-5` on the first half's library, by a second fresh walker (the record, "The second half"). It was ordered to complete the list, not for a verdict: section 38 stands. Read by me from its rows; the walker's raw log read for step 17 and F5; `sign.png` opened, `others.png` not. On the Mac before the stage was released at 19:12:47: no app alive, 1524 preference keys with 0 differing, the clipboard empty, the button up, the library's folder the same number.

**Step 17, the freeze fix:** "pages" pressed once by hand beside a second note: 0 to 0.9 % of a core in each of the 20 seconds after it, against 0 to 1 % before. No freeze. One press, one place of the divider, one voice; the other places are V1435's pins' (sections 13 to 20).

**Held:** Compare's far jump (0 pixels differ, by the scroller and by the wheel, so VX-1469 is closed: section 30's withdrawal is now walked); the grip pressed in the waiting pane; the receipt; the tour's ring; typing and undo in each note after every drag; the note already showing is never shown twice. *Not walked:* a standing offer, which only the door for AI clients raises.

**Did not hold, in the batch's own ground:**

- **F3, now with the pointer:** after the window's edge or the divider is dragged, pages move 16 to 66 pt at the next change of pane, and after some drags once more at the one after. The whole run twice, the same numbers. Often the app's own number for the first line does not move with the words.
- **F5, new:** after the divider goes far right and then far left, the right page stands at the note's end, nearly empty, until the next change of pane. Three of three in one order of acts, none of three in shorter ones. In the log: block 58 of 60 at the page's top, at 18:44:41 and again at 19:03:25.
- **F7:** the sign fails when the active note has no name. Its day and the waiting note's name are the same ink in all four looks. I see it in the picture too: nothing in the two headers says which one is active but the back arrow. The waiting Library's header does not mute at all.

**Not the batch's:**

- **F6**, taking hold of the divider a hair inside the waiting pane, or of the window's right edge, makes that pane active. READ, not walked, on `main`: `PaneFocusClick.shouldFocus` there takes any press inside the pane's frame, and the divider's grip lies over both panes' edges. So the released app should do it too. It is in this run's ground all the same (a pane becomes active that she did not choose).
- **F8**, a receipt goes to the other note's bar when the pane changes while it stands. For U2, which says what the other pane shows.
- **F9**, surfaces wider than their pane: U3's, on VX-328.
- The tour's card lets a press through: VX-1490. The sliding wing word: VX-1449, already filed.

**What a mend needs, in order. Nothing of it is started.**

1. **F1:** trace, then mend. Two places could hold it: the waiting editor's own answers (taking the keyboard, the undo it offers while it waits), or the keyboard's way back when Find closes (VX-1472, whose road is in the record's "Fifth turn", C). A pin that asks what ⌘Z does while the keyboard is in a waiting note, and one that asks where the keyboard is after Esc.
2. **F3 and F5:** the same drags driven on a build of `main` first, to learn whose they are. Then the trace. A pin that drags, changes pane twice, and reads the words on the page beside the app's own number: the pins of today read the number, and the number often stood still while the words moved.
3. **F6:** the grip's strip and the window's edge are no press in a pane.
4. **F7:** what says "this one is active" when the name cannot. It is seen by her before it is settled.
5. **F4:** the grey selection after a press on the bar.
6. The walk's steps 9 and 11 again, and every step a mend touches, before U1b is asked about again.

