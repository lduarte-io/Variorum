# VX-1387 — the shared whole run (the plan's row S): one tree, one build, the whole Mac in four parts, for Takes & Compare, PR #83 and this run

**NOT DONE (first line, kept current):** the tree is frozen and its build and core runs are going; nothing of the gate has run. Every prediction below is written before the run.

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

## THE RESULTS

*(PENDING — each line quoted from the run's own files.)*
