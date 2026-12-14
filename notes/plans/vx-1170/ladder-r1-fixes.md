# VX-1170 — ladder round 1's fixes (the fresh implementer; the brief is `ladder.md`'s fix list, items 1–6)

**NOT DONE (first line, kept current):** nothing is built yet; no hosted test has run. Every red and green below is a PREDICTION until the window. Not this session's: MAJOR 2 (P-1170-5), MINOR 6 (recorded; the closeout's Debt note), NIT 7 (her bundle), NIT 10 (met as amended) — `ladder.md` dispositions them with no code.

Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code or history, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading, myself: CLAUDE.md and its canon; `ladder.md` whole; the plan's ENVIRONMENT TRAPS, S-1…S-5, A-1170-3, A-1170-22/-23 (A-1170-28 extends A-1170-23); `notes/SessionResiliencyProtocol.md`; `notes/TEXTKIT2_NOTES.md` in full; unit 4's record (THIRD SESSION whole: the guard, the seam pin, the straddle pin, `PaneHeightMemory` as built); `Surface/PaneSurface.swift`'s publisher, memory, `makeNSView`/`updateNSView`/`dismantleNSView`, the coordinator's install/measure/uninstall/`textDidChange`/`remeasure`/re-bind/adoption roads; `PaneFirstWidthTests` whole; the straddle pin and its harness; `LeftWindowsLetGo`; every finding site of items 2–6 | DONE |
| 1a | A-1170-28's two pins, committed BEFORE the fix, their reds PREDICTED below | DONE (this commit) — written, NOT yet compiled (they compile with the FIX build; both use only symbols the pre-fix tree has, so they compile on REV too) — THE PINS below |
| 1b | A-1170-28's re-shape (`PaneSurface.swift` only) | NOT STARTED |
| 2 | MINOR 3 — `looks = 2`, the doc, the pins' wait | NOT STARTED |
| 3 | MINOR 4 — the forced test's misroute count line; the key pin records its holder | NOT STARTED |
| 4 | MINOR 5 — the two members moved; the VX-638 doc back on `forgetPages` | NOT STARTED |
| 5 | NIT 8 — the Trash comment without the inventory claim | NOT STARTED |
| 6 | NIT 9 — the column line `.count == 1`; `withEscapedDependencies` on the staged press | NOT STARTED |
| B | Headless: FIX and REV products (fresh folders), the lockfile checked; `swift build` for the core comment | NOT STARTED |
| W | THE WINDOW PLAN; READY | NOT STARTED |

## THE MECHANISM (MAJOR 1, re-traced myself on `a65842eb3`; TRACED)

`PaneHeightMemory` (as built by unit 4) keys an entry by take + role + the text's UTF-16 length + its digest + the type; `remember` appends a NEW key to `order` and drops `order.removeFirst()` past 512, and a re-measure of an existing key changes its value without moving it in `order`. The publisher's `measure` closure calls `rememberMeasuredHeight` on every measure at a real width. A LIVE pane's `textDidChange` ends in `remeasure()` → `publisher.publishHeight()` → `measure` → `rememberMeasuredHeight(height, of: view)` with `view.string` → a key for that keystroke's text. So every keystroke in any live pane, in any role (one process-global pool), appends one key and hashes the whole take; after 512 such keys every entry written before them is gone. A pane re-made after that (`makeNSView` → `publishRememberedHeight(key)` → `recall` nil) publishes nothing before width — the guard-as-first-built posture, which F-1170-13 / unit 4's VSPG measured red on the straddling-row restore ("her block is not realized after the remount").

## THE PINS (1a — committed before the fix; every red below is a PREDICTION)

1. **The eviction pin** — `PaneFirstWidthTests.aRemadePaneKeepsItsRememberedHeightWhileAnotherPaneIsTypedIn(_ live:)` (both cases: A read, A born live), on the seam pin's own rig (`WidthDrivenHost`, the offscreen window, `settle`). A is mounted with no width, given 400, measured, let go (the host emptied); a LIVE pane of another take at width 400 takes `PaneHeightMemory.capacity + 1` = 513 keystrokes through `insertText(_:replacementRange:)` (the real input path: the delegate's `shouldChangeTextIn`, then `textDidChange` → `remeasure`), with two non-vacuity lines (every key landed; every key was measured at a real width — the DEBUG seam's `heightsPublished` grew by ≥ 513); let go; A re-made with no width. Asserts the seam pin's remount lines: ONE publish before width, equal (±0.5) to A's first real height.
   - **Predicted on REV (the pre-fix memory):** RED, both cases, 2 issues each (4) — `heightsPublishedWithoutWidth == 1` reads 0 and `lastPublishedHeight` reads none (-1). Why: A's one entry is older than the 514 keys the typing pane writes (its empty text's first measure + 513 keys), so it leaves; the store then holds only typing keys.
   - **Predicted on FIX:** GREEN ×3 (A read: remembered at its measure; A live: remembered once at its uninstall; the typing pane writes nothing per key and one entry when it goes away).
2. **The consequence staging** — `TakesArticleScrollTests.aShortRowStraddlingTheFoldComesBackAboveItAfterTypingElsewhere()`: the straddle pin's round trip byte for byte in its staging (the straddle pin itself is UNTOUCHED), with `typeInAPaneElsewhere(keys: capacity + 1)` between `control.teardown()`'s settle and the second mount — a bare LIVE pane of a take no board shows, at width 400 in its own offscreen window, 513 keys through the same input path, its two non-vacuity premises as `#require`, let go.
   - **Predicted on REV:** RED, 1 issue, "her block is not realized after the remount" (the GUARD1 posture: after 514 typing keys the store holds none of the control mount's heights, so no re-made pane publishes before width — exactly VSPG's state, red 1 of 1 there and 2 of 2 in the probe's SF legs).
   - **Predicted on FIX:** GREEN ×3 (the control mount's READ panes remembered at their measures; the typing writes one entry, at its uninstall).
   - **On main's code (before VX-788's guard): GREEN — a READING, not run.** Main's install published the no-wrap value at make, which needs no memory (PRE's VSPP/PINP green); a third product would be main's `PaneSurface.swift` under these tests — not in the brief's window, offered if the orchestrator wants it.
