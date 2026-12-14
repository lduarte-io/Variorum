# VX-1170 UNIT 4 — the pane guard: road (e) as adjudicated (VX-788 · VX-787 · VX-791's count · VX-794's numbers)

**NOT DONE (first line, kept current):** pieces 2 (the probe's text kept), 3 (the FIX and FIX-clean products), 4 (the window plan), 5, 6 — pieces 0 and 1 are DONE; the PRE product is built. No window run; no revert in flight (none is planned: the PRE product is built from the tree BEFORE the guard commit).

The brief is `notes/plans/vx-1170-takes-compare-follow-ups.md`, UNIT 4 BRIEF (pieces 0–6), governed by A-1170-20 (with A-1170-15/-16, A-1170-19, S-1…S-5 and the ENVIRONMENT TRAPS). The design note is `notes/plans/vx-1170/design-vx-788.md`; its cold read is `notes/plans/vx-1170/design-vx-788-cold-read.md`. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code or history, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading: CLAUDE.md and its canon; the plan whole (A-1170-20, A-1170-15/-16, A-1170-19, S-1…S-5, the fence, ENVIRONMENT TRAPS); the note whole; the cold read whole; `notes/TEXTKIT2_NOTES.md` in full; `Surface/PaneSurface.swift` whole; the probe texts under `probes/` (unit 3's probe, runners, the bare rig and its outputs; unit 1's pass probe); units 1–2's FOR THE ORCHESTRATOR sections (unit 3's note has none); `notes/SessionResiliencyProtocol.md` | DONE |
| 0 | The note amended per the cold read (its own commit) | DONE (this commit) — every finding applied in place as A-1170-20 rules it; the note's AMENDMENTS list says where each landed |
| 1 | Pins first (the seam pin, the two TK facts' pins, the DEBUG observation seam and the DEBUG commit trace), then the guard (NIT 13's shape + MINOR 5's branch guard) — separate commits | DONE — 1a (this commit): `PaneFirstWidthTests.swift` (4 tests) + in `PaneSurface.swift` the DEBUG observation seam (`PaneTextView.notePublishedHeight` and its counters) and the DEBUG `PaneCommitTrace` (launch flag `VARIORUM_TRACE_PANE_COMMITS=1`), no behaviour change; BUILT — the PRE product's first build (`23ec3fd0f`, `DerivedData/vx1170-u4-pre`, 17:04→17:08, no probe) **TEST BUILD SUCCEEDED**; it showed two isolation warnings in the zero-frame pin (a nested func in a nonisolated closure), fixed in the next commit (the voice switched inline, the unused helper gone); no warning in `PaneSurface.swift` but the pre-existing one at the publisher's default scheduler. 1b the guard: DONE (this commit) — `install`'s `measure` closure answers nil at `bounds.width <= 0` (the two TK tags at its comment), `reconvergeIfDiverged` guards only its measure/publish branch (`noteConvergenceCheck()` and `if restoreRender { scheduleRenderRestore() }` byte-unchanged), the publisher's `measure` doc and the width hook's comment corrected in place (both falsified by the guard). `PaneSurface.swift` only |
| 2 | The natural-cycle probe (MAJOR 1, MINOR 7's two empty-pane stagings, the VX-794 landing shape) | DONE — `App/Variorum/VariorumTests/scratchpad/ZZVX788NaturalCycleProbeTests.swift` (ignored; type `ZZVX788NaturalProbe`, inert unless `TEST_RUNNER_VX788N_PROBE=1`; 5 tests: S1 ×2 voices · S2/S3 ×4 · S4/S5 ×2 · S6 ×2 · S7 ×1), sha256 `12f4c7d5a069…`, its text kept as `probes/ZZVX788NaturalCycleProbeTests.swift.txt`; runners `probes/u4-build.zsh.txt`, `probes/u4-leg.zsh.txt` |
| 3 | Headless products: PRE (the guard's revert), FIX, FIX-clean | IN PROGRESS — **PRE BUILT**: `App/Variorum/DerivedData/vx1170-u4-pre`, tree `f9bb1b04b` (pieces 0–1a, NO guard) + the natural probe in the scratchpad (sha256 `12f4c7d5a069…`), 17:09:19 → 17:10:12 incremental over the 17:04 → 17:08 first build, TEST BUILD SUCCEEDED, porcelain empty before and after, 3.2 GB. **The guard's revert IS this product:** no working-tree revert is made; the FIX tree differs from `f9bb1b04b` in `App/` and `Sources/` by exactly the guard commit (checked with `git diff` at the FIX build). FIX and FIX-clean: NOT STARTED |
| 4 | The WINDOW PLAN; READY | NOT STARTED |
| 5 | Walk rows for the acceptance walk | DONE — PIECE 5 below (the flag, the trigger as MAJOR 2 defines it, ten rows) |
| 6 | Dispositions (VX-787, VX-791, VX-794, VX-788's wording) | NOT STARTED — waits on the window |

## PIECE 1 — AS BUILT (TRACED; `PaneSurface.swift` and one new test file)

- **The guard (`5af9b1af3`)**, NIT 13's shape plus MINOR 5's branch guard, exactly as A-1170-20 rules:
  - `PaneSurfaceRepresentable.Coordinator.install` — the `PanePublisher`'s `measure` closure answers `nil` while `view.bounds.width <= 0`. `PanePublisher.publishHeight()` returns at a nil measure without writing or scheduling a heal, and `runTurn()` stops the heal at one, so neither the install's publish nor a heal turn run after the width went to 0 publishes. No `PanePublisher` behaviour change; its `measure` doc ("nil ⇒ the pane is gone") was falsified and is corrected in place.
  - `reconvergeIfDiverged(restoreRender:)` — only the measure and its divergence publish sit under `if view.bounds.width > 0`; `view.noteConvergenceCheck()` and `if restoreRender { scheduleRenderRestore() }` are byte-unchanged lines (the deferred restore already waits for `view.window != nil`).
  - The width hook's comment ("the pane measures once at install") was falsified and is corrected in place. `makeNSView`'s closing `remeasure()` stays: at width 0 it is now a no-op, and a host that ever hands width first would get a real measure (road (a)'s shape).
- **The DEBUG observation seam (`23ec3fd0f`)** on `PaneTextView`: `heightsPublished`, `heightsPublishedWithoutWidth`, `widthAtFirstHeightPublish`, `lastPublishedHeight`, fed by `notePublishedHeight(_:)` from the publisher's `writeHeight` (through the coordinator, so a release build compiles an empty method). The note's §6 asked for a DEBUG seam (the `occasionsFired` precedent); it is `#if DEBUG`.
- **The DEBUG commit trace (`23ec3fd0f`)**, `PaneCommitTrace` at the file's foot inside the existing `#if DEBUG`: a main run-loop observer (before-waiting and exit, order 2,100,000 — after Core Animation's commit) that reads every traced pane's frame and its last PUBLISHED height (it measures nothing). Off until started: `start(sink:)` for pins and probes; a Debug app launched with `VARIORUM_TRACE_PANE_COMMITS=1` starts it at its first pane and writes one unified-log line (subsystem `io.lduarte.Variorum`, category `panecommits`) per commit at which a pane appeared, moved, or began or stopped standing off its published height. Panes register at `install` only while it runs, and leave at `uninstall`.
- **The pins (`App/Variorum/VariorumTests/PaneFirstWidthTests.swift`, type `PaneFirstWidthTests`, `.serialized`, `.leftWindowsLetGo`; 4 tests):**
  - `aFreshPanePublishesNoHeightBeforeItHasWidth(_:)` (read, live; both voices inside) — the SEAM: `heightsPublishedWithoutWidth == 0`, `widthAtFirstHeightPublish > 0`, beside non-vacuity (`heightsPublished > 0`) and convergence. **Predicted RED on PRE** (8 issues: per case and voice, the without-width count and the first publish's width), **GREEN on FIX**.
  - `aPaneMadeAtAZeroFrameMeasuresEveryParagraphAsOneUnwrappedLine()` — TK fact 1's characterization. Predicted GREEN on both.
  - `aStateWriteMadeInMakeNSViewIsNotAppliedToTheFirstLayout()` — TK fact 2's characterization on a test-local representable (it cannot be shown on the real pane after the guard, which no longer writes there). Predicted GREEN on both.
  - `aFreshPanesFirstCommittedFrameIsItsHeight(_:)` (read, live; both voices) — the driven-turn frame GUARD through the commit trace. Predicted GREEN on both (MAJOR 1: never a red-on-old pin; its doc says so).

### The two measured facts — drafts for the closeout (the orchestrator lands them; S-2, MINOR 9)

**TEXTKIT2_NOTES §5 rows (draft):**

| Tag site | The fact | Version | Pin |
|---|---|---|---|
| `PaneSurfaceRepresentable.Coordinator.install` (`measure`) | a `PaneTextView` made at a zero frame measures every paragraph as one unwrapped line (its container is −12 wide) | macOS 27.0.1 | `PaneFirstWidthTests.aPaneMadeAtAZeroFrameMeasuresEveryParagraphAsOneUnwrappedLine` |
| `PaneSurfaceRepresentable.Coordinator.install` (`measure`) | a `@State` write made in `makeNSView` is not applied to the first layout — the view is first placed at the frame computed before the write | macOS 27.0.1 | `PaneFirstWidthTests.aStateWriteMadeInMakeNSViewIsNotAppliedToTheFirstLayout` |

**TEXTKIT2_NOTES §3 entry (draft; PENDING the window's characterizations green — say so if either is red):**
- **macOS 27.0.1 measured findings (VX-788, the VX-1170 run's unit 4 — the bare rig of unit 3 and two characterizations; pinned in `PaneFirstWidthTests`; the record `notes/plans/vx-1170/design-vx-788.md`)** — **A text view built at a zero frame with `widthTracksTextView` lays every paragraph out as ONE UNWRAPPED LINE** (its container is −12 wide at a 6-pt inset): a pane's measure taken before SwiftUI gives it width is right only for text that never wraps (one paragraph 29 pt Terminal / 34 Study whatever its length; thirty short lines 725 / 904, which is also their real height). **And a `@State` write made inside `makeNSView` is not applied to the first layout:** the representable is first placed at the frame computed before the write (a 400 × 24 frame at the width hook even when the install wrote 257), and the write itself is SwiftUI's "Modifying state during view update". **The rule:** a pane publishes no height before its first width (the pane component's `measure` closure); its first height is the width hook's. Re-measure both at the next point release.

## PIECE 5 — WALK ROWS for the acceptance walk (MAJOR 2; both voices; the Debug app from this run's products)

**The instrument:** launch the dev-store Debug app with `VARIORUM_TRACE_PANE_COMMITS=1` in its environment (DEBUG builds only; nothing else changes). Read with `log show --last <n>m --info --predicate 'subsystem == "io.lduarte.Variorum" AND category == "panecommits"'`. Each line: `+<ms>ms panes=<n> new=<a> moved=<b> off=<c> | <role>|<take8> <w>x<h>[ from <h0>] m=<published>[ OFF][ live][ new]; …`.
**The trigger (road (d) re-opens), per MAJOR 2:** a NON-EMPTY pane listed with width > 0 at a height more than 3 pt from where it settles (its last listed height) — in particular a pane whose first listed (`new`) height is 24 and which then `moved`, or any entry marked `OFF`. NOT the trigger: a card wrapper's or the column's step (they are not pane frames — the log never lists them), and an empty pane's step (MINOR 8; (d) does not cure it — recorded as its own reading).
**The rows** (each: the walk's act, then the log read for the trigger; a screen recording at 60 fps or better as corroboration only; the console's "Modifying state during view update" count over the row, on the pre-fix and fix builds where the walk can take both):
1. Enter Takes on a long note in STACK with fans open (⌘2 from Write, and a return after a mode switch).
2. The same in MARGIN GRID with fans open.
3. Compare's order toggle (`follow anchor order`) on a RE-ORDERED pair, off and on.
4. Read ▸ edit: click a three-line block.
5. ＋ new block on a Takes note (an empty live pane — the empty pane's reading).
6. Rows realized by SCROLLING a long Takes note (stack), top to bottom.
7. A fan opened by her click on a mounted, DEEP-scrolled board.
8. A rail page step (◀ ▶) in margin grid.
9. The stack card's own ▸/▾ (a collapsed card expanded).
10. A `show ▾` filter change that moves rows between collapsed and a pane.
