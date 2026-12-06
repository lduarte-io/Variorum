# VX-1260 UNIT 1 — the Esc pin tells the truth (VX-701)

**NOT DONE BY THIS IMPLEMENTER (first line, kept current):** piece 1 written, its build PENDING (not yet known to compile); pieces 2 and 3 not started; no hosted run of any kind (every window waits for the orchestrator's GO); no product file, canon, skill, plan file, QUESTIONS, TICKETS, AppSpecRecord or Linear touched.

The brief is `notes/plans/vx-1260-what-the-gate-sees.md`, UNIT 1 BRIEF. Test code only (A-1260-5). Evidence classes on every claim: **TRACED** (code, hop by hop) · **MEASURED** (a named run) · **READING** (not yet proven) · **PENDING** (a window owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **Probes in the tree:** none.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | Required reading (CLAUDE.md and its canon; the plan whole; `SessionResiliencyProtocol`; `inv-vx-701.md` §9, §4, §6; the sitting record's THE WINDOW and INV-701-READ's return; TEXTKIT2 §0, §3's 27.0 findings, §4; the vx-984 record's UNIT 4 focus road, C1–C5, A-984-18, A-984-20; QUESTIONS #157 (7); the VX-1233 probe source; `TakesFindBoardTests.swift` whole; `TakesFindController`, `TakesFindBar`, `TakesArticleScroll`'s landing, `LandingAuthority`'s watch, `PaneSurface`'s keyboard claims, read only; `Tools/assert-tests-ran --help`; the architect skill's P-1…P-9) | DONE |
| 2 | Piece 1 — the forced pin, written and built headless | IN-PROGRESS — written (WIP commit, this one); the build into `DerivedData/vx1260-u1` PENDING |
| 3 | Piece 1 — the red-first WINDOW PLAN | NOT STARTED |
| 4 | Piece 1 — the red-first window (≥3 fresh launches × ≥5 reps), the orchestrator's GO | NOT STARTED — waits for the GO |
| 5 | Piece 2 — the boundary pin's own waits (H-1) | NOT STARTED — waits on row 4 |
| 6 | Piece 3 — the boundary's oracle narrowed, the shared check helper; the two forced bad setups (probe) | NOT STARTED — waits on row 4 |
| 7 | The closing window (suite ×3, the bad setups, the helper's other readers) | NOT STARTED |
| 8 | The final tree: probes deleted, `git status --porcelain` empty, the last `build-for-testing` in `DerivedData/vx1260-u1`, its SHA here | NOT STARTED |

## PIECE 1 — THE FORCED PIN (`TakesFindBoardTests.commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus(_:)`)

**The construction (TRACED against the product; untested until the red-first window).**

- **Showing 1** is the Esc pin's, now a shared helper (`showTheEntryThenLeaveAtTheTop`): the entry reveals block 40 (an event wait, the one wall-clock bound, failing by name), her hand ends the landing and scrolls the clip to the top, then an event wait for the SESSION's memory to read the TOP (`rememberedArticlePlace == .top`, failing by name) — the next mount's restore premise — and the board leaves. (The Esc pin keeps its own copy until piece 2.)
- **Showing 2 is mounted BARE** (`bareMount`, the harness mount's first half, no settle). Why: the harness mount settles until a pane exists and then 8 more turns; alone that ends at 531–631 ms on the landing's clock, before HOP 2 (724–747 ms), but a whole-target run stretches turns about 1.7× (INV §9.3), which would carry the mount's own settle past HOP 2 and lose the order. The poll owns every turn from the mount on.
- **The poll for the second correction:** the probe's `hop2` turn shape — forced layout and display, a 20-ms pump, then 20 ms of one-millisecond sleeps with a check after EVERY await. Why this is the finest grain: the watch decides a correction in a main-queue `asyncAfter` block (`LandingAuthority.arm`/`look`), which runs only at this main-actor body's awaits (TEXTKIT2 §3, probe 11 — a nested pump runs no main-queue block), so a check after every await sees each correction as soon as it can exist. Exit by: `articleLandingCorrections >= 2` (reached) · `articleLanding == nil` (the landing ended first — premise red by name, with the story's tail) · the wall-clock bound.
- **The decision's moment:** a `CorrectionClock` observes `model.articleLandingCorrections`; Observation's `onChange` fires synchronously inside the watch's decision (the count's `+= 1` is the watch's `aim` closure, `TakesArticleScroll.beginWatch`), so its stamp is the decision on the wall clock the landing runs on. ⌘F's distance from it is the brief's "milliseconds from the correction to ⌘F on the landing's own clock" (the same quantity as the signpost's hand-over `ms` minus `HOP 2 at … ms`).
- **The re-estimate after it:** the story's `content=` after `HOP 2` (written by `watch.contentChanged` from `articleLandingReport` when the column's content height moved). If the await that saw the correction did not already run it, up to three SYNCHRONOUS forced passes (layout, layout, display — nothing paced by a clock or another queue can run between them), then one-millisecond awaits for the run loop's own pass, bounded at 1 s; then the premise.
- **⌘F with no await between the last check and the call.** The premises are read in that synchronous stretch and recorded after `open()`: two corrections exactly · the landing pending · the re-estimate seen after HOP 2 · block 40's pane LIVE and the window's first responder.
- **Pinned plain:** `open()` ended the landing (`articleLanding == nil` right after the call — the claim the boundary pin stops carrying at piece 2, H-4) · the bar's field attached to the window · the state is the field holding the keyboard OR the traced misroute — a READ pane holds it, the KVO trail of first responders since ⌘F holds no LIVE pane (every pane claim, C1–C3, takes the keyboard into a live pane) and never the field's editor, and `fieldHoldsKeyboard` false. Any third state fails by name.
- **The wait after ⌘F (H-1):** `settle(within: 10 s)` — the harness's turn shape (forced layout FIRST, as the pin's settle and the probe's starved cases did: the bar-inserting update is the forced layout right after `open()`), until the field is attached and either a READ pane holds the keyboard or the field's editor holds it AND the model was told. Its expiry fails by name.
- **The known issue** wraps one expectation: the field took the keyboard (`fieldHoldsKeyboard` and the first responder the field's editor). Not intermittent. The day VX-1293 lands, "Known issue was not recorded" is its red-on-old and the plain `held || misrouted` line still passes.
- **Every rep's lines carry** (the known issue's comment prints in the console, as every recorded known issue does — VX-1151's gate log shows the `↳` lines): `rep N`, the story's `HOP 2 at … ms (top was …)` line, ⌘F's ms after the decision, whether the re-estimate ran on its own or after forced passes / awaits, who holds the keyboard, the trail since ⌘F, `fieldHoldsKeyboard`, `NSApp.isActive`, the window's key state and the app's key window.
- **The repetition knob:** `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=N` in front of `xcodebuild` makes the parameterized pin run N reps in one host; unset, one rep (the committed default).

**Shared-harness changes in this file (no other suite uses them — every helper is `private` to `TakesFindBoardTests`):** the harness mount now calls `bareMount` for its window (behaviour identical); new `settle(_:_:within:until:)`, `findField(in:)`, `KeyboardHolder`/`keyboardHolder`, `ResponderTrail`, `CorrectionClock`, `reEstimatedAfterSecondCorrection`, `showTheEntryThenLeaveAtTheTop`, `eventBound`, `raceReps`.
