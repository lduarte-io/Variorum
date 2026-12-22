# VX-1387 — the shared whole run (the plan's row S): one tree, one build, the whole Mac in four parts, for Takes & Compare, PR #83 and this run

**DONE 2026-12-22 08:01 (first line, kept current):** every leg of the shared gate has run on the frozen tree `13220346c` — the core package, the whole Mac in four parts (PASSED WITH ONE NAMED FLAKE, read under her gate rule; never called green), the one test the in-front road skips, the whole phone target, and VX-1385's use leg on the Debug door. The check after the three merges is read too: main's code equals this tree, file for file (the last line below). Every prediction below was written before the run.

## THE TREE (measured)

- **This run's branch:** `53f70a746` (`vx-1387-closing-wave-2`; it holds main `014f1678f` and PR #83's branch at `78c121df6`, merged in at `37710eb0c`).
- **Takes & Compare:** `05bff5a94` (`vx-1170-takes-compare-follow-ups`; its code is `d660c3548`'s — the tip above it is notes).
- **PR #83:** `78c121df6` (`vx-1324-what-ran-green`), unmoved since 2026-12-14.
- **Main:** `014f1678f` (this run's in-flight row above `c6818f982`; notes only).
- **The shared tree:** `13220346cc61164aa1a170b21019a4bcbc9aada8`, tree hash `68616628b6932259abcd4b7d57f8260fd2d7f58e` — a merge of Takes & Compare's tip into this run's tip, in a throwaway detached worktree (`~/dev/variorum-vx-1387-shared`; never pushed, never a PR, nobody commits in it; removed after the merges are checked against it).
- **The union is exact:** the shared tree against this run's tip is Takes & Compare's diff against main, mirrored (156 files, 21,960 lines one way and 473 the other); against Takes & Compare's tip it is this run's diff, mirrored (149 files). No file is changed by both. The raw `@Test` count of the Mac target is 7,225.

## THE PREDICTIONS (written before anything runs)

- **The Mac target:** 7,225 tests in 1,262 top-level types (the rehearsal's fresh enumeration of the provisional tree read exactly that; no test was added or removed since: the changes after it are ten lines in four Takes & Compare files, a comment in one test file, and this run's tools, canon and package tests). Executed 7,191, skipped 34, known issues 16 (the fourteen standing ones — `IndexTierMetricsTests`' 4, the comment panel's 9, `ringHoldsIt` — and PR #83's two guard pins), expected failures 6, FAILED 0. No VX-1293 mark among them: Takes & Compare removed both.
- **The parts,** as the rehearsal cut them: 1,803 · 1,806 · 1,800 · 1,811 tests and the 5 instrument tests in each; their own lines about "1808 … with 9 known issues", "1811 … with 6 known issues", "1805 … passed" and "1816 … with 1 known issue".
- **The graph table,** if the Mac is still in the keeping state: each part's own line near the rehearsal's (236 MiB in use with as much again held by the compressor in part 1; 187 in part 2; 91 in part 3; 338 in part 4), every one under half the ceiling. In the other state, a few MiB each.
- **The core package** on this tree: MCP "… 956 tests in 166 suites passed" (main's 944, Takes & Compare's 1, this run's 11); core "… 4814 tests in 675 suites passed … with 15 known issues" (the standing fifteen: VX-1334's 8, the Castle pair's 5, VX-1187's 2).
- **`TagColorEscapeTests` in the normal host** (the one test the in-front road skips): "✔ Test run with 4 tests in 1 suite passed …", `escapeAddressedToThePopoversOwnWindowAbandonsTheDraft()` executed.
- **The Debug app's settings** across the whole run: 0 keys added, removed or changed (VX-1320's closing read; the rehearsal read exactly that over 1,408 keys).

## THE WINDOW (one claim, `vx-1387`; the app in front for the four parts)

1. Before: no Variorum instance by path, her app not running, `Tools/WalkKit/guard.sh --author` passing, crash reports counted, `uptime`, the Debug settings exported.
2. The rig read (a data point; the fourth pin's old set, nothing built into it).
3. `../../Tools/hosted-run-parts run --claim vx-1387 --xctestrun <the shared product's run file> --evidence DerivedData/vx1387-shared-w/whole --expect-at-least 7191` from the shared tree's `App/Variorum`. Its plan is read in the first minute: 7225 tests in 1262 types, 0 not placed.
4. `TagColorEscapeTests`, normal host, `Tools/hosted-run --targeted --gate`.
5. The Debug settings exported again and compared key by key.
6. VX-1385's use leg on this product's app (a fresh runner; `notes/plans/vx-1387/unit-1-codex-handshake.md`, piece 4).
7. Release; instances, crash reports, Problem Reporter.

## THE REHEARSAL (2026-12-22 05:28–06:18; not the gate — recorded in the plan as F-1387-4)

On the provisional tree `0496e52fb`, the pre-fix driver, the keeping state: whole, no crash; three reds, all Takes & Compare's, since fixed there (its plan's THE CLOSING SESSION). Its result file and the failing lines are kept in the main checkout's ignored `App/Variorum/DerivedData/vx1387-evidence/rehearsal/` until the merges.

## THE RESULTS (each line quoted from the run's own files; the shared tree `13220346c` = vx-1170 `05bff5a94` · PR #83 `78c121df6` · vx-1387 `53f70a746` · main `014f1678f`)

**The build** (06:36:45 → 06:42:17, from scratch, `DerivedData/vx1387-shared`): "** TEST BUILD SUCCEEDED **", 0 errors, the tree clean after.

**The core package on this tree** (headless, width 24): MCP — "✔ Test run with 956 tests in 166 suites passed after 44.199 seconds." · core — "━ Test run with 4814 tests in 675 suites passed after 191.527 seconds with 15 known issues." (the standing fifteen: VX-1334's 8, the Castle pair's 5, VX-1187's 2). Both as predicted.

**The rig, right before the gate** (leg R41, 06:45, the fourth pin's old set): "✔ Test run with 10 tests in 1 suite passed after 19.573 seconds." — every mount FREED, the region at 64 MiB, 1.1 MB in use. (At 05:18 the same rig read KEPT: F-1387-3.)

**THE WHOLE MAC, IN FOUR PARTS, THE APP IN FRONT** (`Tools/hosted-run-parts run`, 06:45:48 → 07:35; the claim `vx-1387`; the fresh enumeration "7225 tests in 1262 top-level types, 0 disabled, 0 errors"; the plan's proof "no type is in two parts; 321 + 291 + 350 + 297 + 3 = 1262 types, the enumeration's, type for type; 1803 + 1806 + 1800 + 1811 + 5 = 7225 tests, the enumeration's"; the products' checksum the same around every part; no restart, no crash report, no Problem Reporter, no input from outside in the whole window):

- part 1 — "✘ Test run with 1808 tests in 326 suites failed after 593.375 seconds with 10 issues (including 9 known issues)." — by name 1808 of 1808 with one result: executed 1806 (passed 1802, failed 1, expected failures 3), skipped 2. "graph table: step 1024 of 1,024 MiB (that ceiling is an outside reading); 370.0 MiB in use now, the highest page in use ends at 473.0 MiB; 102.5 MiB more held by the compressor, live or let go (12 map entries from 0x7012bb8000; pid 7239, host up 594 s; macOS 27.0.1)". Its close: "verdict: held the front".
- part 2 — "━ Test run with 1811 tests in 294 suites passed after 809.539 seconds with 6 known issues." — 1811 of 1811: executed 1789, skipped 22. "graph table: step 256 of 1,024 MiB (…); 184.2 MiB in use now, the highest page in use ends at 184.2 MiB (6 map entries from 0x7000000000; pid 11669, host up 810 s; macOS 27.0.1)". "verdict: held the front".
- part 3 — "✔ Test run with 1805 tests in 353 suites passed after 737.549 seconds." — 1805 of 1805: executed 1801, skipped 4. "graph table: step 256 of 1,024 MiB (…); 108.9 MiB in use now, the highest page in use ends at 109.0 MiB (6 map entries from 0x7000000000; pid 15616, host up 738 s; macOS 27.0.1)". "verdict: held the front".
- part 4 — "━ Test run with 1816 tests in 300 suites passed after 716.196 seconds with 1 known issue." — 1816 of 1816: executed 1810, skipped 6. "graph table: step 1024 of 1,024 MiB (…); 339.0 MiB in use now, the highest page in use ends at 339.0 MiB (12 map entries from 0x7016ee8000; pid 18821, host up 717 s; macOS 27.0.1)". "verdict: held the front".
- **The driver's summary:** "IN 4 PARTS, tree 13220346c (clean): 7225 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7191 of at least 7191 (1806 + 1789 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 1, known issues 16; thin margin: none; VERDICT: RED (1) — part 1 RED" · "failed: VariorumTests/BookViewTests/realizationCostStaysFlatAsTheReadingGrows() (part 1)" · "no result: none" · "more than one result: none" · "a result and not in the enumeration: none".

Every count is the prediction (7,225 · 7,191 · 34 · 16 known issues, none of them VX-1293's). The three reds of the rehearsal are gone. One test failed.

**THE ONE FAILING TEST, TRACED** (ruled A-1387-11 in the plan). `BookViewTests.realizationCostStaysFlatAsTheReadingGrows()` — "Expectation failed: large < small * 5 + 50"; its own print: "Phase 10 Step 4: book-view first realization — 20 posts 43.922333 ms · 200 posts 295.4345 ms" (limit 269.6 ms). It times ONE first layout of a 20-note book page and ONE of a 200-note page.
- *Not from the code under the gate:* the book page's first layout builds no pane surface (`PaneSurface` is named in the BookView folder only in comments and in the Index's edit pane, which this mount does not make), and no file the three branches changed is on its road (their app files are `Features/Takes/*`, `Surface/PaneSurface.swift` and one comment in `Features/MCP/`; `Queries.assembleReading` is untouched).
- *What the kept logs show:* in sixteen whole-ish runs between 2026-12-04 and 2026-12-14 the large layout was 4.97 to 6.26 times the small one — above 5 in fifteen — so the check passes only on its added 50 ms; the margin was 2.4 ms at its thinnest, about 20 ms at the median. It failed once before, in the polish round's first gate on 2026-12-14 (288.668 ms against 282.004), on other code.
- *Alone, right after, on the same products, in front, three times* (07:35–07:36): "✔ Test run with 11 tests in 3 suites passed after 7.036 seconds." (33.754792 ms · 194.202916 ms) · "✔ … passed after 7.065 seconds." (34.625291 · 195.124459) · "✔ … passed after 7.213 seconds." (34.499375 · 195.702125) — the same reading main's own runs give.
- *What made that one moment slow is not traced past this:* it ran about six minutes into a host that was holding swept pages (370 MiB of graph table by the part's end), which is also where its December failure sat.
- **The gate's line, by her rule: the whole Mac run PASSED WITH ONE NAMED FLAKE: `BookViewTests.realizationCostStaysFlatAsTheReadingGrows()`.** It is on `notes/KnownFlakes.md` since today, provisionally, by this session acting as the wave's coordinator, with its ticket VX-1388; the sighting is on that ticket; it passed alone right after; the run's own changes do not touch the code it covers; it did not fail in the whole run before this one (the rehearsal). The line and the ticket are hers to strike.

**`TagColorEscapeTests`, normal host** (07:36, `Tools/hosted-run --targeted --gate`): "✔ Test run with 4 tests in 1 suite passed after 3.583 seconds." — executed 4, skipped 0; "✔ Test escapeAddressedToThePopoversOwnWindowAbandonsTheDraft() passed after 0.821 seconds." As predicted.

**The Debug app's settings across the whole gate** (exported 06:45 and 07:36; VX-1320's closing read): 1,408 keys before and after; 0 added, 0 removed, 0 changed.

**The state of the Mac, said plainly.** The rig read FREED forty seconds before part 1, and part 1's own host then ended with 370 MiB of the table in use — a keeping host's reading (a let-go host's is a few MiB). So the gate, like the rehearsal, ran on hosts that kept their pages, and the rig's reading did not hold for the next host. Both whole runs got through in that state because no host ran more than a quarter of the target; the fullest table was 473 MiB of 1,024. Nothing here says what switches the state, and nothing was tried to find out.

**VX-1385's use leg, on this product's own app and door** (07:38:08–07:41:24; a fresh runner; record `notes/plans/vx-1387/unit-1-use-leg-2.md`): the installed Codex client (`codex-cli 0.179.0`, a separate home, fenced) — `CLIENT says mcpServer/startupStatus/updated {"durationMs":138,"environmentId":null,"error":null,"failureReason":null,"name":"variorum-dev","status":"ready",…}` and `MODEL was offered: list_my_activity`; the pane's own words "Connection request — codex-mcp-client", then "connected now · approved · nothing shared"; a call on the same connection answered `"isError":false`. Put back: the client denied, the app quit, nothing left running. The input watcher's two marks in this window (07:38:38, 07:41:11) are the walk's own clicks.

**THE WHOLE PHONE TARGET** (A-1387-10; 07:45–08:01; the standing phone-suite simulator, booted and left to settle to load 5.9; through `Tools/hosted-run --whole`; the product built from this tree 07:37:04–07:38:12, "** TEST BUILD SUCCEEDED **"): "━ Test run with 1346 tests in 243 suites passed after 936.447 seconds with 6 known issues." — executed 1333 (passed 1330, failed 0, expected failures 3), skipped 13; the command ended by itself. As predicted: main's own last whole phone run read 1346 in 243 with 6 known issues.

**After the window** (08:01): the simulator shut down, the stage released, no Variorum instance, 0 crash reports, no Problem Reporter, the shared tree clean at `13220346c`.

**THE GATE LINE, for the three merges** (Takes & Compare at `05bff5a94` · PR #83 at `78c121df6` · VX-1387 at `53f70a746` · main `014f1678f` = the shared tree `13220346c`): the whole Mac in four parts, the app in front — "IN 4 PARTS, tree 13220346c (clean): 7225 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7191 of at least 7191 (1806 + 1789 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 1, known issues 16; thin margin: none; VERDICT: RED (1) — part 1 RED" — **passed with one named flake: `BookViewTests.realizationCostStaysFlatAsTheReadingGrows()`** (VX-1388; alone 3 of 3 right after; not on the changed code's road); the fullest graph table 473.0 MiB of 1,024 (part 1); `TagColorEscapeTests` in the normal host "✔ Test run with 4 tests in 1 suite passed after 3.583 seconds."; core MCP "✔ Test run with 956 tests in 166 suites passed after 44.199 seconds." and core "━ Test run with 4814 tests in 675 suites passed after 191.527 seconds with 15 known issues."; the phone "━ Test run with 1346 tests in 243 suites passed after 936.447 seconds with 6 known issues."; the Debug settings unchanged key for key; the real Codex client `"status":"ready"` at the Debug door.

**Main after the merges equals this tree, file for file:** YES, read 2026-12-22 after the third merge: `git diff --stat 13220346c 6a45c780c -- . ':!notes'` prints nothing. The three merge commits: PR #85 `4a4951672` (Takes & Compare), PR #83 `53e200587`, PR #86 `6a45c780c` (this run).
