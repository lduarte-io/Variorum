# VX-1170 — Takes & Compare follow-ups: handoff

**Status, 2026-12-22: closed; PR #85, merge `4a4951672`.** The gate has run: the whole Mac passed with one named flake, `BookViewTests.realizationCostStaysFlatAsTheReadingGrows()` (VX-1388), a timing check on code this branch did not change. After the last of the three merges main's code was read against the tested tree: it is the same, file for file. Built overnight on 2026-12-13/14 at your word, closed by the session that is closing wave 2 (VX-1387). The record is `notes/plans/vx-1170-takes-compare-follow-ups.md`; its first section is the page to read.

## Your checklist

**Two choices:**
- [ ] **VX-1293, the find bar: keep the cure, or reverse it.** When you pressed ⌘F on the Takes board and typed at once, the word could go into the take you were in. In December's main it did so 3 times of 4 when the typing began 200 ms after ⌘F. Now the bar holds what you type until its field has the keyboard, then types it there: 19 words of 19 reached the field, none reached the note. If you click before the field is ready, or the field never gets the keyboard, the held words go into the find query. One known limit: an accent typed as two keys (⌥e, then e) in that first moment comes out as a plain "e". The run recommends keeping it.
- [ ] **VX-789, "make outline note" pressed twice.** Two presses during one mint now make one note. A mint lasts tens of milliseconds and a double press takes 100 to 300, so the header can still make two notes at your pace. The ticket's (a) ignores a second press for the length of a double-click after the note appears; that is the run's lean. Its (c) leaves it as it is: each press is an act, and ⌥⌘Z takes one back. (Its (b), counting clicks in the button, is recommended against.)

**Four calls made for you; each stands unless you say otherwise:**
- [ ] The article no longer slides sideways when you enter Takes in margin grid. The glide you ruled still runs when the rail opens or closes on a note you are already looking at (P-1170-2).
- [ ] While Takes is still reading the note, the page is bare; it no longer says "Nothing here yet" for a moment (P-1170-1).
- [ ] A second "make outline note" press while the first is still landing says nothing (P-1170-5). The alternative is "Another structural change is still landing."
- [ ] Two drag bugs were added to this run on your rule about drop lines: Lenses (VX-1351) and Compare (VX-1352) now show a line only where the drop will land (P-1170-4).

**With your own hands (on VX-1286):**
- [ ] Enter Takes on a margin-grid note with fans open: the article is in its place at once. Then open and close a fan and see the glide.
- [ ] Pick a lens in Takes' `show ▾`; the walk could not press that menu.
- [ ] A callout whose stored emoji is two characters, on the Takes board: it should draw one.

**Nothing to do, so that you know:**
- **VX-787** (Compare's flicker when you turn the order on and off) closes with this merge, by your ruling of December 21. The routine rebuild is cured. In some test runs the rebuilt cells were still read at their starting height for 4 to 5 ms; 24 toggles recorded in the app showed none.
- **VX-953's question, answered:** the quarter-second jump did not show in the app. A sideways slide of about 130 points did, and it is gone.
- **VX-784 stays open.** Its one-line fix made the landing worse in the tests and was taken out; the whole trace is on the ticket. One road is yours alone: no reveal at all when you come back to Takes.
- **VX-794** still waits for your taste call, with its numbers in `notes/plans/vx-1170/unit-4-pane-guard.md`.
- **Two wordings are offered, not built:** "That take is blank" for "That take is empty", now that spaces count as blank (C-U6-1), and one clearer sentence in the AI tool `take_to_block`.

## What changed for a writer

- Entering Takes lands once and stays; no slide, no moment of "Nothing here yet", and the header says the right style from the start.
- ⌘F in Takes is safe to type after.
- Moving a take into a block refuses a take that holds only spaces or line breaks; turning all takes into blocks skips it and counts it.
- Undoing either act leaves no stray "block" row in the Trash, and the panel's message goes with it.
- A callout in Takes draws one character, as Write does.
- Drags in Lenses and Compare show no line where nothing would land.

## What the closing session added (2026-12-22)

A rehearsal of the whole Mac run, in four parts, found three failing tests on this branch. All three are tests that read the source code, over lines this run had changed on purpose; no behaviour was wrong. Two local names were changed in the pane component, and two tests were brought up to the code as built. The eight suites around them then passed: "━ Test run with 115 tests in 8 suites passed after 108.691 seconds with 1 known issue." A fifth review round read the change: no blocker, no major.

**The lesson:** one of the three suites had run green in December, and two lines added to the same file later that night were never run against it. A seam file changed after its suites' run gets that run again.

## The gate

One shared run covers this branch, PR #83 and VX-1387, on one tree and one build, with the whole Mac in four processes by your ruling of December 21. The tree, the predictions and every result file are in `notes/plans/vx-1387/shared-run.md`.

- The tree: `13220346c`, which holds this branch at `05bff5a94`, PR #83 at `78c121df6`, VX-1387 at `53f70a746` and main at `014f1678f`. This branch's commits after `05bff5a94` change notes only.
- Core, the MCP product: "✔ Test run with 956 tests in 166 suites passed after 44.199 seconds."
- Core, the core product: "━ Test run with 4814 tests in 675 suites passed after 191.527 seconds with 15 known issues." (the standing fifteen: VX-1334's 8, the Castle pair's 5, VX-1187's 2)
- The whole Mac, part 1: "✘ Test run with 1808 tests in 326 suites failed after 593.375 seconds with 10 issues (including 9 known issues)." · "graph table: step 1024 of 1,024 MiB (that ceiling is an outside reading); 370.0 MiB in use now, the highest page in use ends at 473.0 MiB; 102.5 MiB more held by the compressor, live or let go (12 map entries from 0x7012bb8000; pid 7239, host up 594 s; macOS 27.0.1)"
- The whole Mac, part 2: "━ Test run with 1811 tests in 294 suites passed after 809.539 seconds with 6 known issues." · "graph table: step 256 of 1,024 MiB (…); 184.2 MiB in use now, the highest page in use ends at 184.2 MiB (6 map entries from 0x7000000000; pid 11669, host up 810 s; macOS 27.0.1)"
- The whole Mac, part 3: "✔ Test run with 1805 tests in 353 suites passed after 737.549 seconds." · "graph table: step 256 of 1,024 MiB (…); 108.9 MiB in use now, the highest page in use ends at 109.0 MiB (6 map entries from 0x7000000000; pid 15616, host up 738 s; macOS 27.0.1)"
- The whole Mac, part 4: "━ Test run with 1816 tests in 300 suites passed after 716.196 seconds with 1 known issue." · "graph table: step 1024 of 1,024 MiB (…); 339.0 MiB in use now, the highest page in use ends at 339.0 MiB (12 map entries from 0x7016ee8000; pid 18821, host up 717 s; macOS 27.0.1)"
- The four parts together: "IN 4 PARTS, tree 13220346c (clean): 7225 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7191 of at least 7191 (1806 + 1789 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 1, known issues 16; thin margin: none; VERDICT: RED (1) — part 1 RED"
- How that reads, by your gate rule: **passed with one named flake, `BookViewTests.realizationCostStaysFlatAsTheReadingGrows()`**, and not called green. It is a timing check on a book page's first layout. It passed alone three times of three right after, on the same products; no file the three branches changed is on its road; the rehearsal before it passed it. It is on `notes/KnownFlakes.md` provisionally, with VX-1388: the line and the ticket are yours to strike.
- `TagColorEscapeTests`, the app in the background: "✔ Test run with 4 tests in 1 suite passed after 3.583 seconds."
- The whole phone target, added to this gate because two core rules this branch changed are called by the phone's own doors (A-1387-10): "━ Test run with 1346 tests in 243 suites passed after 936.447 seconds with 6 known issues."
- The Debug app's settings before and after: 1,408 keys; 0 added, 0 removed, 0 changed.
- VX-1293's known-issue marks: this branch removed all of them; the run counted 16, none of them VX-1293's. By name, as written down before the run (`notes/plans/vx-1170/gate.md`): `IndexTierMetricsTests` 4, `CommentPanelHostLifecycleTests` 9, `escWithNoBuiltPaneForTheRingIsANamedBoundary()` in `TakesFindBoardTests` 1 (QUESTIONS #157 (7)), and PR #83's two `theGuardRecordsAnIssueOutsideTheTrait()`, in `KeptDefaultsTests` and `KeptIdleSweepMarksTests`.
- Main's code after the merges equals the tested tree, file for file: yes, read after the third merge (`git diff --stat 13220346c 6a45c780c -- . ':!notes'` prints nothing).

**From the short claim of 2026-12-14, on that day's shared tree; it stands as measured.** With the find bar's second ask taken out, its narrowed-window test fails: "✘ Test run with 21 tests in 1 suite failed after 53.619 seconds with 2 issues (including 1 known issue)." The forced test passed in that same run and proves nothing there; its measured failure is 2026-12-13's. With the height memory's refresh line taken out, its test fails: "✘ Test run with 6 tests in 1 suite failed after 4.615 seconds with 2 issues."; with the line in: "✔ Test run with 6 tests in 1 suite passed after 4.796 seconds."

## Mobile parity

No phone file and no shared file changed (`git diff --name-only origin/main...HEAD -- App/Variorum/Shared` prints nothing). Two core rules do reach the phone's own doors at its next build: a take of only spaces or line breaks no longer becomes a block, and a block an undo took back no longer lists in the Trash. The whole phone target ran in this gate for that reason, and passed (its line is above).

## Tickets filed

Medium:
- [ ] VX-1351 (Bug, fixed here, closes at the merge): Lenses' grip lit a drop line at its own slot.
- [ ] VX-1352 (Bug, fixed here, closes at the merge): Compare drew a landing line where the drop refuses.
- [ ] VX-1391 (Bug, Todo): Write's block grip lights a drop line at its own slot, where a drop changes nothing.
- [ ] VX-1376 (Bug, Todo): a stack board scrolled to its end can go blank until the next scroll; the same on main.
- [x] VX-1349 (Bug, Canceled): measured, not a bug.

Low:
- [ ] VX-1353 (Bug, Todo): the slot-height bar's double-click restore needs two.
- [ ] VX-1354 (Bug, Todo): the reorder grips carry plain text, so any text field takes the drop.
- [ ] VX-1360 (Bug, Todo): coming back to Takes, a row left above the top edge may not come back.
- [ ] VX-1389 (Debt, Todo): the pane writes its height during the view update, by design; decide whether to defer it (A-1170-27).
- [ ] VX-1390 (Debt, Todo): the fifth review round's four small notes, as one ticket.
- [ ] VX-1392 (Improvement, Needs Lillian): the Takes header's style menu sets how every note's takes open, and neither the menu nor the contract says so.

Reopened: VX-1018 (a whole core run hung once more; not since).

`Tools/canon-size`: "132310  total (harness limit 150000, headroom 17690)"; no file of the loaded set changed on this branch.

## Pointers

`notes/plans/vx-1170/`: the unit records, `ladder.md` and `ladder-r5-findings.md` (the reviews), `acceptance-walk.md`, `gate.md` (December's preparation, superseded but for the short claim), `orchestrator-cutover.md` (its THE TESTS: how each pin was shown to fail), `closeout-batch.md`.
