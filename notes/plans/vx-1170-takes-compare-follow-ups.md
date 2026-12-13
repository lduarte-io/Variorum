# VX-1170 — Takes & Compare follow-ups: the two bugs she meets, the fresh-pane flicker at its root, and the small finds since 1.0

**STATUS: OPEN — kicked off 2026-12-13 (an overnight /architect-phase run at her word; she is away).**
Ticket: VX-1170 (umbrella; the members are its sub-issues) · Branch: `vx-1170-takes-compare-follow-ups` · Worktree: `~/dev/variorum-vx-1170` (the Pro) · PR: one, titled `VX-1170: …` · Wave 2 · the wave's one editor-seam effort · Stage coordinator: dec11.

## FOR A LATER READER

*(Written at the closeout from the settled facts. Until then: read LIVE STATUS, then the ARCHITECT'S RULINGS.)*

## Kickoff message (her words, pasted 2026-12-13 into the `vx-1170` window; the same text stands in `notes/handoffs/vx-1321-handoff.md`)

> /architect-phase VX-1170
>
> Takes & Compare follow-ups. The members are VX-1170's sub-issues; skip the Done and Canceled ones. Read first: `notes/TEXTKIT2_NOTES.md` in full (VX-788 sits on the editor seam, and every reviewer of this run reads it in full too); `notes/plans/vx-1260-what-the-gate-sees.md`, its FOR A LATER READER and the find-bar race's trace; `notes/plans/vx-1261-faster-test-runs.md`, its FOR A LATER READER and the bisect brief for VX-953; SurfaceContracts' sections for Takes and Compare.
>
> First, the two bugs I meet in the app. **VX-953:** the margin-grid landing test fails every time it runs alone and passed on 2026-11-04. Bisect it first (eleven candidate commits), fix what the bisect finds, then look in the Debug app and say whether the quarter-second jump shows. **VX-1293:** the find bar can open with the keyboard in a read-only paragraph. Its tests are in place and marked as known issues against it; the fix removes those marks, and a gate line says so. Then the rest of the members, the flicker's root (VX-788) with its own design note before code.
>
> The fence. You own the Takes and Compare boards and the editor seam (`PaneSurface`, `EditorTextView`, `BlockRangeIndex`); you are the wave's only editor-seam effort. The tag fold (VX-1186) owns `Sync/`, `Domain/RuleGrammar` and the tag queries; the polish round (VX-1232) owns lanes, gatherings and book pages, and sweeps the app's drags — a bad drag it finds on your boards comes to you as a note, not as its edit; Wings (VX-1086) owns the Library, the sidebar and Settings ▸ Wings. The night's test logs for both bugs are kept in the main checkout's ignored `App/Variorum/DerivedData/vx1260-evidence/` and `vx1261-evidence/`: read them there, never move them.
>
> This is an overnight run and I am away: do not wait for me. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. The stage coordinator is dec11, a session on this Mac: announce yourself to it and take every stage act and your merge through it. What needs me is held and bundled for the morning while the rest continues; anything I should try with my own hands goes onto VX-1286.

## Her words that bind this run

- The kickoff above, whole.
- VX-1170's description: VX-788 "is in on her word — 'why would we keep VX-788 out for being editor seam? that's not necessarily an issue.'" and "ok i'm going to wait for the takes & compare umbrella then." (2026-12-03).
- VX-1194, ruled at her VX-1166 handoff (2026-12-03): "Count whitespace as blank". The one-take form refuses a take holding only spaces or line breaks as it refuses an empty one; the whole-fan form skips it and counts it with the empty ones; her doors and the wire's `take_to_block` alike; a red-on-old pin first.
- VX-953 (QUESTIONS #296's addendum, R-1321-3): a confirmed bug under Takes & Compare, the bisect first.
- VX-1293 (R-1233-38, `notes/handoffs/vx-1233-handoff.md`): the app-side fix runs with Takes & Compare; the harness run's tests are marked as known issues against it.
- VX-794's ticket: "any build waits on her taste call."
- Her gate rule (the skill's "Reading a gate"); the written list is `notes/KnownFlakes.md`. VX-953 is a bug, never a flake.
- Standing: R-1233-30 (Opus implements and cold-reviews every diff, the editor seam included; a Fable review only at her word — none was called for this run).

## THE ROSTER (the sub-issue listing, read 2026-12-13 at kickoff; re-listed before the ladder)

Fourteen members, all Todo at the listing; none Done or Canceled. The listing governs (VX-953 and VX-1194 are seated and absent from the umbrella's description).

| Member | Kind · evidence · priority | One line |
|---|---|---|
| VX-953 | Bug · Confirmed · Medium | Margin grid: returning to the walk's note lands 2.5–3 pt off and corrects a quarter-second later; `TakesSeededEntryLandingTests` fails every time alone; passed 2026-11-04 |
| VX-1293 | Bug · Confirmed · Medium | The find bar can open with the keyboard in a read pane, when ⌘F lands just after a landing correction's pass |
| VX-788 | Debt · Confirmed · Medium (Editor) | Every fresh `PaneSurfaceView` is born at the 24-pt seed and pays a zero-width two-pass: the flicker class root |
| VX-787 | Improvement · Confirmed · Low | Compare: a re-ordered lineage pair still partially rebuilds under the order toggle (healed by VX-788 at the source) |
| VX-792 | Bug · Confirmed · Low | Takes: every return shows the empty-state face for a moment; margin grid's header reads "style: stack" during it |
| VX-794 | Improvement · Confirmed · Low | Margin grid: one landing shape's first paint sits low for ≤87 ms (any build waits on her taste call) |
| VX-784 | Bug · Confirmed · Low | Takes: a round trip to an off-page block reveals it with visible hops (the ride-through road) |
| VX-786 | Bug · Suspected · Low | Takes: a fan bloomed only by follow-the-scroll keeps stale wash/page state when it collapses (probe first) |
| VX-783 | Bug · Confirmed · Low | Takes: the callout draws the whole stored emoji where the contract says one grapheme |
| VX-789 | Bug · Confirmed · Low | Compare: "make outline note" pressed twice quickly mints two outlines |
| VX-791 | Debt · Confirmed · Low | The Takes and Compare boards write state during view update (4,600+ console warnings per suite run) |
| VX-651 | Bug · Confirmed · Medium | The bar's "in note" count reads short by the moved block's words after ⌥⌘Z of Move Take, until the next act |
| VX-650 | Bug · Suspected · Low | ⌥⌘Z of Move Take into a Block Below leaves the un-made block as a "block" row in the Trash |
| VX-1194 | Improvement · Confirmed · Low | Turning takes into blocks makes a block of a take that holds only spaces or line breaks (ruled) |

Related and NOT members: VX-1289 and VX-1290 (Standalone at her word, her roadmap session); VX-701 (the Esc test's half, closed in VX-1260); VX-1316 (blocked by this run; starts after it merges).

## WHAT IS KNOWN GOING IN (each with its record)

- **VX-953** (`notes/plans/vx-1261-faster-test-runs.md` F-1261-4/-8/-10, A-1261-11/-13, the VX-953 BISECT BRIEF; `notes/plans/vx-1261/unit-2-leftovers.md` PIECE 3 both sections; `notes/plans/vx-1233/inv-vx-701.md` §9.4). `TakesSeededEntryLandingTests.theWalksNoteLandsOnceAndStays(_:)` (the suite's TYPE name; its file is `TakesExpansionMemoryTests.swift`), case `w2MarginGridP25toP35`: red alone 3 of 3 and in every 35-suite Takes slice; case `w2MarginGridP23toP33` red most times; green in every whole-Mac run, the one after VX-1261's teardown included, at solo pace — so "a whole run hides it by being slow" is not the explanation. Traced to the bound: the entry landing's last aim leaves her row 2.5–3 pt above home (17.0–17.5 pt against 20.0; `LandingPolicy.takesArticle`'s tolerance is 0.5 pt) while the margin cards above still grow (content 4,771 → 4,971 pt), and the watch's first quiet look (`LandingAuthority.arm(after:)`, 0.25 s) corrects once — the correction the pin forbids. In the red runs the board aims 26 times inside 500 ms; in the green whole runs 9–10 times and rests home. It was 9 of 9 green on VX-770's fix tree on 2026-11-04. Eleven commits touched the landing's files since (`git log --since=2026-11-04` over `TakesArticleScroll.swift`, `LandingAuthority.swift`, `TakesBoardLayout.swift`, `TakesBoardView.swift`, `PaneSurface.swift`), among them VX-782's callout-frame layout fix (`51480a73b`), VX-926 U4's defaults seam (`0440e4a19`), VX-1141 H1's comment pass, VX-982's batches 3–4. Not bisected; not walked in the app.
- **VX-1293** (`notes/plans/vx-1233/inv-vx-701.md` §9, whole; `notes/plans/vx-1260-what-the-gate-sees.md` A-1260-7, A-1260-9, F-1260-2, F-1260-5; `notes/plans/vx-1260/unit-1-esc-pin.md`). When the bar's one focus request (`TakesFindBar`'s `.onAppear` writing `fieldFocused = true`) lands after a landing correction's pass has re-laid the lazy column, SwiftUI's focus bridge (`FocusBridge.moveFocus(to:designatedPlatformResponder:)`) calls `makeFirstResponder` with a READ pane in place of the field; nothing asks again; typing goes nowhere and Esc does not close the bar. 25 of 25 forced cases on four trees; real in an active app (5 of 5 under `Tools/active-host`); one activated sighting AFTER the landing had ended (F-1260-5), so some other pass can misroute too. The tests: a forced test in `TakesFindBoardTests` wrapped as a known issue naming VX-1293 (not intermittent), and the Esc boundary pin's intermittent known-issue branch for the misrouted state (A-1260-9). The fix's shapes on record, none built: (a) the bar asks again, bounded; (b) the bar is presented after the column's pending pass; (c) an AppKit field that makes itself first responder at attach; (d) a read pane that refuses the keyboard unless her click asks.
- **VX-788 / VX-787** (`notes/plans/fixes/vx-770-takes-compare-window.md`, FOR A LATER READER and BATCH 4 RECORD, R-B4-1/-2). Any freshly made pane is measured at install before it has width; its real height lands a turn later through the width hook and the publisher's heal; a board of fresh panes re-laying at once is the visible flicker. VX-757's fix keyed Compare's rows by `spineID` so a same-order toggle re-makes no pane; a pair whose kin sit in a different order still re-keys the rows that move, and their panes pay the two-pass (VX-787).
- **VX-967's trace did not land on VX-788** (`notes/plans/fixes/vx-982-editor-take-panel-fixes.md`, "VX-967 — THE TRACE AND HER CHOICE"): the rail's jump was the article measure changing (680 → 680 + 16 + rail), not the pane seed; it was eased (R-982-8, `TakesRailGlide.swift`). Nothing there is repeated here.
- **The landing family** (VX-770's FOR A LATER READER; TEXTKIT2_NOTES §5's `TakesArticleScroll` rows): one re-aim per height change (`reaimWhereTheColumnReEstimated`), `landingTargetJustMoved`, the watch's quiet look; VX-756's fix deliberately excluded the ride-through/reveal road (VX-784); VX-794's ≤87 ms low first paint is "the designed convergence while margin grid's late card heights arrive".
- **`takeToBlockBelow` / `takesToBlocks`** (OperationContracts, "The split taxonomy"): one undo entry whose inverse tombstones every minted block and un-archives every source take; "a block the operation minted vanishes with the undo when untouched" (Structural undo and redo). The wire's `take_to_block` wraps either (MCPSpec, THE STRUCTURAL ACTS; `skipped_blank_takes`).

## THE UNITS (one acceptance unit per implementer session; strictly sequential; A-1170-1)

| # | Unit | Members | Kind | Acceptance evidence (named before the first spawn) |
|---|---|---|---|---|
| 1 | The margin-grid landing: bisect, mechanism, fix | VX-953 | UI (a landing) | The bisect's step table naming the first bad commit (or "the machine"); the mechanism traced past "the last aim rests off home"; the fix red-on-old by behavioural revert; the suite alone 3 of 3 passing and the 35-suite Takes slice once; a Debug-app look at the margin-grid return before and after, saying whether the quarter-second jump shows |
| 2 | The find bar keeps the keyboard | VX-1293 | UI (a door) | The forced test and the boundary pin with NO known-issue mark naming VX-1293, passing; red on old by behavioural revert; `TakesFindBoardTests` under `Tools/active-host`, three fresh launches; her click elsewhere after ⌘F still wins (pinned); a Debug walk of ⌘F during an entry landing |
| 3 | The fresh pane's first measure: the design note | VX-788 (+ what it says of VX-787, VX-791, VX-794) | Design (no code) | `notes/plans/vx-1170/design-vx-788.md`: the seed and the two-pass traced in code and measured on a bare rig and a mounted board; the options with their costs against TEXTKIT2_NOTES; one recommended; one Opus cold read of the note against TEXTKIT2_NOTES and P-3 before any seam line is written; the architect's ruling |
| 4 | The fresh pane's first measure: the build | VX-788, VX-787 (+ VX-791 where the note shows the same seam) | UI (the pane component) | The note's pins (a fresh pane is never shown at a pre-width height; red on old); the pane suites and both boards' suites; VX-787's re-ordered pair measured before and after; a Debug walk of Compare's order toggle and a Takes open, both voices |
| 5 | The Takes return | VX-792, VX-784, VX-786 (probe first) | UI (a board's return) | Per member a red-on-old pin (VX-786: the probe is the confirm — red proceeds, green is record-only); the landing suites; a Debug walk of the round trips, the landing story read for hops |
| 6 | Move Take into a block: blank takes, and what ⌥⌘Z leaves | VX-1194, VX-650 (trace first), VX-651 | Operations + their doors | The operations' state-transition tests (whitespace refused and skipped; the undo's residue); the wire's `take_to_block` pins; the bar's count pin; the core package suite; a Debug walk of ⌥⌘⏎ then ⌥⌘Z with the Trash and the bar read |
| 7 | The small board finds | VX-783, VX-789 (+ VX-791 if unit 4 did not take it) | UI (two boards) | Per member a red-on-old pin; the boards' suites; walk rows in the acceptance walk |
| L | The ladder | the whole diff | review | A fresh Opus cold reviewer per round, `notes/REVIEW_PROMPT.md` verbatim, TEXTKIT2_NOTES read in full first (and MCPSpec in full: the wire's `take_to_block` changes); fixes by a fresh implementer; cap five rounds |
| W | The acceptance walk | every member with a face | use | One walk of the Debug app on the dev store under one claim, both voices for the face rows |
| G | The merge gate | — | gate | Whole Mac under `Tools/active-host`; the core package (unit 6); the phone suites only if `Shared/` changed; read by her gate rule; the gate line says VX-1293's known-issue marks came off |

VX-794 is in no unit (A-1170-4).

## THE CAST

Fable orchestrates (this session, `vx-1170`). One `opus-implementer` at a time (Opus, xhigh), fresh per unit; one `opus-reviewer` at a time (Opus, xhigh), fresh per ladder round and for unit 3's design read. No Fable review was called. Implementer and reviewer may each run at most one Sonnet subagent, read-only, for an external fact. The orchestrator never implements (CLAUDE.md's cast rule, verbatim).

## PREFLIGHT (2026-12-13; said plainly where it was partial)

Read by the orchestrator, itself: CLAUDE.md and its loaded canon (CoreDescription, OverallModel, AppSpec); `notes/TEXTKIT2_NOTES.md` in full; `notes/OperationContracts.md` in full; `notes/MCPSpec.md` in full (unit 6 changes an operation the wire calls); SurfaceContracts' "The note" section whole (Takes, Compare, the editor language, her doors); `notes/SessionResiliencyProtocol.md`; `notes/PhaseSizingGuidance.md`; `notes/REVIEW_PROMPT.md`; `notes/KnownFlakes.md`; `notes/plans/workflow-transition-2026-10-06.md`; the master plan's In flight section and latest closeout; `notes/handoffs/vx-1321-handoff.md`'s checklist and this run's kickoff; VX-1260's FOR A LATER READER with the find-bar findings and rulings, and `inv-vx-701.md` §9 whole; VX-1261's FOR A LATER READER, its VX-953 findings and rulings, the bisect brief, its ENVIRONMENT TRAPS, and unit 2's two PIECE 3 sections; VX-770's FOR A LATER READER; VX-982's FOR A LATER READER and VX-967's trace; every member's ticket in full; VX-1170's description and relations.
**Partial, said plainly:** `notes/QUESTIONS.md` (1.1 MB) was searched for every member and read at #259 (VX-794), #291's addendum (VX-1194), #295, #296 and its addendum, not read whole. The master plan's phase table and running order (history) were not re-read. `notes/TICKETS.md` was read for this run's tickets and the open Takes & Lenses and Editor rows (the rider candidates), not whole. No product code was read by the orchestrator at preflight: each brief sends its implementer to the code, and each batch's adjudication reads what it rules on.

## BINDING PRINCIPLES

Her kickoff, her gate rule and CLAUDE.md bind first. Then the 13b constitution and its application notes, carried byte-verbatim from the `/architect-phase` skill:

### The architectural rules (the 13b constitution, P-1…P-9 — PRESERVED BYTE-VERBATIM from `notes/plans/phase-13b-make-it-work.md`; phase-specific names inside them — D3/D4, Stage 0/1, `TakesViewModel` — are the rules' provenance and worked examples, kept as written; the rules themselves are general and BINDING in every phase this skill runs)

- **P-1 — One capability registry.** Every user-facing act is declared
  exactly once: verb, scope (block/take/post/book), per-mode availability
  rule, its doors (menu / context / bar / shortcut / palette), and its
  refusal copy. Surfaces render their doors FROM the registry; gating is
  data, never per-view if-statements. A registry-walk test asserts every
  declared door exists and every rendered door is declared. This kills the
  D3/D4 class structurally — the capability matrix stays green by
  construction instead of by audit.
- **P-2 — Fire-and-DO (R115).** A rendered door either performs the act —
  including any mode-switch choreography, done visibly for the user — or
  delivers the operations layer's real refusal. A door that can never act in
  its context isn't rendered. Lecture-and-redirect is retired.
- **P-3 — One text surface, one liveness authority.** ONE TK2 surface
  component (live + read modes; one measurement brain — the width-gated
  remeasure; the shared canary) that every pane composes; the live editor
  core's identity machinery (`BlockRangeIndex`, crystallization) becomes its
  live mode, not a sibling implementation. "What text does this pane show,
  and is it live" is answered by ONE pure, unit-tested authority
  (`PaneTextAuthority`); views never re-derive it. Its invariants stated as
  code: exactly one live pane; the live pane is buffer-authoritative; read
  panes are projection-authoritative once caught up.
- **P-4 — Broadcasts carry signals, never decisions.** NotificationCenter
  may announce that something happened (mode changed, post opened); no
  listener derives business state or availability from a broadcast, and no
  flow's correctness depends on broadcast ordering. Cross-feature flows
  route through composition. (Stage 0's survey enumerates today's
  notification bus; Stage 1 disciplines it.)
- **P-5 — The friction doctrine (R116).** Repeated pushback against a rule
  marks an under-architected feature. The response is never another patch:
  write the feature's DESIGN MEMO — intended behavior whole, edge cases
  enumerated on paper, refusal wordings, undo story — get the author's
  rulings on the product-flavored edges, then build to the memo. Happy path
  ships first, but the edges are *decided at design time*, not discovered by
  the author. First two memos owed: **merge** and **the W ceremony**.
- **P-6 — The tutorial is the executable spec (R113).** The guided tutorial
  flow is the contract for every happy path. It stays green — automated
  where the harness allows, screenshot-walked otherwise — and any change
  that breaks a tutorial step is a regression by definition.
- **P-7 — Find bugs before she does.** Every layer keeps a proactive
  harness: the ops-layer soaks (exist), the board/view-model invariant soak
  (Stage 1), the registry walk (P-1), the per-batch scripted screenshot
  walkthrough. Red-on-old stays absolute: no bug-class fix without a pin
  that fails on the pre-fix code.
- **P-8 — Standing law, consolidated.** P1–P3 performance invariants bind
  the rebuilt layer exactly as they bind the substrate (invalidation ∝
  realized rows; one live editor; virtualized long views). Overlays, never
  rendering attributes. Chrome `fixedSize` texts always carry a `lineLimit`
  (the b6dae25 class). `Theme/VoiceControls.swift` is THE chrome vocabulary.
  Complexity lives in the store; restraint lives in the UI.
- **P-9 — No god objects in the frontend either.** A view model mixing
  board layout, text authority, and gesture routing splits by concern
  (`TakesViewModel` at 890 lines is the standing counterexample). Same
  hygiene rule as the substrate, applied where it was being waived.

### Applying the constitution — precisions proven in 13b's build record (added 2026-07-22 at the author's EOL-directive review; the P-1…P-9 block above stays byte-verbatim — these bind the same way, as application notes)

- **P-1's scope is the ROUTED vocabulary, grown incrementally.** The
  registry covers acts routed through shared doors (menu bar, bottom
  bars, take-card context menus, shortcuts, the ⌘K palette);
  surface-local doors that already work are NOT retro-declared
  wholesale — the registry grows to cover them as work touches them
  (the 1b scope call, reviewer-sustained). Acts whose ONLY doors are
  inline on cards/rows declare the `.surface` door case rather than
  mis-filing under `.contextMenu` (the 3D precedent).
- **P-3 keeps TWO deliberate surface kinds.** The FULL-DOCUMENT editor
  (`EditorTextView` + `BlockRangeIndex` + crystallization/reconciler —
  the app's riskiest, best-tested identity machinery, AppSpec §15 risk
  1) is never absorbed into the pane surface; the PANE surface
  (`PaneSurface`) is the one component every pane composes. Both kinds
  consult the ONE authority (`PaneTextAuthority`) and the ONE per-post
  autosave coordinator (`AppSession.autosave(forPost:)`). Any liveness
  extension (cross-post editing, canvas cards) extends the authority's
  one-live-ring contract ON the authority — never a second liveness
  mechanism beside it.
- **Layer placement:** storage-coupled code lives feature-side, never
  in the shared `Registry/`/`Surface/` layers; the storage owner keeps
  its plumbing — cross-seam moves route bytes through a few NAMED
  internal primitives on the owner rather than exposing storage
  internals (the 3C seam). Parity refactors keep every pre-move name
  as computed forwards/typealiases so every existing pin compiles and
  passes UNMODIFIED — zero test edits is the parity proof (the 3C
  pattern).
- **The overlay/sink delivery law (the starved-host and N14 classes,
  each ended in 13b only after recurring adjacent):** every
  equality-gated sink delivers its stored state AT WIRE TIME — wiring
  is the delivery — and overlay geometry refreshes trigger on EVERY
  input axis (storage edits, width reflows, AND the first post-layout
  display pass); state computed before layout exists is garbage that
  equality gates then freeze. The closing form for any recurrence of a
  fixed class is the sweep table: instance × host/path, each cell
  FIXED-with-named-pin or provably SAFE with the mechanism stated.

**This run's additions (the architect's, binding on every unit):**

- **S-1 — the pin holds what it held.** No fix in this run loosens a tolerance, lengthens a wait or narrows an expectation to turn a test green. VX-953's pin keeps "zero corrections"; VX-1293's tests lose their known-issue marks and nothing else.
- **S-2 — a seam line follows a measurement.** No line in `PaneSurface`, `EditorTextView`, `BlockRangeIndex`, `PaneMeasurement` or `PaneTextAuthority` is written before the mechanism it changes is traced in code AND measured (a bare rig or a mounted board, the numbers in the unit record). A measured TextKit/AppKit/SwiftUI fact the fix rests on gets a `TK(…)` tag, a pin, and its row in TEXTKIT2_NOTES §5 (and a §3 entry when it is new).
- **S-3 — the landing has one authority.** Landing fixes extend `LandingAuthority` and `TakesArticleScroll`'s existing road (one re-aim per height change, the watch's quiet look); no second corrector, no curtain, no added delay that hides a correction (the curtain was weighed and refused at VX-770 as unruled product behaviour).
- **S-4 — MEASURED · TRACED · READING on every claim** in a unit record, as VX-1260 and VX-1261 wrote them. A reading is never recorded as a measurement.
- **S-5 — the fence is a stop.** A change that needs a file another effort owns (below) stops and returns before the line is written.

## ARCHITECT'S RULINGS (repo-first; A-1170-n)

- **A-1170-1 — the units and their order** are the table above: the two bugs she meets first, VX-953 before VX-1293 (her order; both sit in the Takes article's landing machinery, so the second builds on the first's tree); then VX-788's note, its cold read and its build; then the Takes return, the Move Take trio, the small finds; one ladder over the whole diff; one acceptance walk; the gate. A unit that finds a second unit in its way hands back with its record.
- **A-1170-2 — the bisect's shape (dec11's ask, taken).** Every candidate tree is built headless first, each into its own FRESH DerivedData (never an APFS clone of another product folder), from ONE throwaway detached worktree `~/dev/variorum-vx-1170-bisect`; then ONE window runs the suite alone on each product with `test-without-building`, one launch each, in the NORMAL (background) host on every step — the 2026-11-04 pass and VX-1261's reds were both read there. The boundary pair (last good, first bad) gets two more launches each inside the same window so the boundary stands on three. VX-770's fix tree and today's main are in the set, so "is it a commit at all" is answered by the same window. Where the first bad candidate and the last good one are not adjacent in history, the commits between them are bisected too (a second short window): the first bad CANDIDATE is not called the cause while other commits sit in its range — test-harness commits included, since the red goes with how fast the test's turns run. Products are deleted as soon as the verdict is recorded.
- **A-1170-3 — windows run in the implementer's hands, stage traffic in the orchestrator's.** An implementer builds headless, leaves its WINDOW PLAN in its unit record, commits, pushes and ends its turn with READY; the orchestrator sends REQUEST/READY to dec11 and resumes the implementer with the GO and its exact claim line; the implementer claims, runs, releases and returns one result line per leg, which the orchestrator relays. An implementer never messages dec11 and never claims without the relayed GO.
- **A-1170-4 — VX-794 is not built.** Its ticket holds any build for her taste call, and S-3 refuses the curtain. Unit 3's note says what the fresh-pane fix would do to that landing shape's first paint, and unit 4 measures it before and after; the numbers go to her bundle with the ticket.
- **A-1170-5 — VX-650 is traced before anything is built, and its product question is PROVISIONAL.** The contract already says a block an operation minted "vanishes with the undo when untouched" (OperationContracts, Structural undo and redo), so the spec-defensible reading is that an untouched un-made block is not a thing she put in the Trash and should not list there. How (the inverse's own road, or the Trash listing's predicate) follows the trace; a change to the Trash listing's predicate is `Queries` code the Library's surface reads, so the unit names it to the orchestrator before writing it (Wings' fence, S-5).
- **A-1170-6 — VX-1194 is built to her ruling, in the operation.** `takeToBlockBelow` refuses a take holding only spaces or line breaks with the refusal an empty take gets; `takesToBlocks` skips it and counts it with the empty ones; the wire inherits both through the shared body. The contract lines change in place (OperationContracts; MCPSpec's `take_to_block`), one pointer each. A tool description changes only where a sentence would otherwise be false, and each changed sentence is shown to her in the bundle (VX-1253's four descriptions are hers and are not touched).
- **A-1170-7 — no rider is taken.** The roster is fourteen members; the open Low and Medium tickets in the touched Areas are listed for her in HER BUNDLE as the kickoff's rider offer, none built without her word.
- **A-1170-8 — the gate's shape.** Whole Mac under `Tools/active-host` (dec11's rule while she is away), the tree being the last whole-target run's tree; the core package under the width cap (unit 6 changes `Operations+TakeStructure.swift`); the phone suites if anything under `App/Variorum/Shared/` changed. The gate line quotes each run's own result line and says that VX-1293's known-issue marks came off (the count of known issues drops by what those marks recorded).
- **A-1170-9 — sizing, said to her.** The umbrella holds one phase-sized unit (VX-788, the pane component's first measure) and thirteen small ones under one theme; seven implementer sessions and a ladder. That is inside the guidance's two-unit line and long for one night: the run goes in the units' order and, if the night ends first, closes at a clean seam with the remaining units' briefs written (the skill's deferral rule) rather than rushing the seam.
- **A-1170-10 — VX-1293's fix shape is the architect's ruling on the implementer's measured proposal, PROVISIONAL for her.** `inv-vx-701.md` §9.6 called the product-side roads hers to rule; her kickoff orders the fix, so it is built to the ruling and the road taken leads the bundle. The ruling's test, set before any proposal: the fix must hold in the 25-of-25 forced order AND in F-1260-5's order (a misroute after the landing has ended), must never take the keyboard back from a click or a key of hers made after ⌘F, and must not make a read pane refuse her selection or copy.

## FINDINGS (what the run found; each owned)

*(none yet)*

## Review foci (written at plan time, before any implementation; each is a mandatory check for the cold reviewer)

1. **Red-on-old, per member.** For every Bug member's fix, locate its pin and the hosted run that showed it failing on the pre-fix code by a behavioural revert. A pin green on both sides is a hollow finding and is recorded, not fixed.
2. **VX-1293's marks are gone and nothing else changed in what the tests hold.** No `withKnownIssue` naming VX-1293 remains in the tree; the forced test and the Esc boundary pin assert the field's focus plainly. The fix never takes the keyboard from a click or key of hers made after ⌘F, and no read pane lost selection or copy.
3. **VX-953's pin is unchanged in what it holds** (zero corrections on the second entry; the 0.5-pt tolerance). The fix is in the app's landing unless the bisect named a test-side cause, and then the record says which and why. No wait was lengthened and no tolerance loosened (S-1).
4. **The editor seam against TEXTKIT2_NOTES, read in full.** No TextKit 1 API; the fallback canary kept; no layout forced from a mid-document location on a whole-post surface; a frame read with `options: []` used as a position only in `.layoutAvailable`; every new measured fact tagged `TK(…)` with its pin and its §5 row; `PaneMeasurement` still the one measurement brain and `PaneTextAuthority` the one liveness authority (P-3); exactly one live pane.
5. **VX-788: no pane is shown at a height computed before it had width,** and the cure does not add a board-wide relayout: cost stays ∝ realized rows (P1, P3); the overlay/sink delivery law holds (no state computed before layout is frozen by an equality gate); the A47c guard machinery is byte-unchanged unless the design note ruled otherwise, with its reason.
6. **No new write during view update,** and VX-791's console count is measured before and after on the same suites.
7. **The operations (unit 6).** Exact state-transition tests for the whitespace refusal and skip and for what the undo leaves; undo and redo exact-row; writes sync-shaped (S1–S5: tombstones, never row removal; tiny writes); the wire's `take_to_block` answers as her doors do and shows no raw Swift case (the refusal chain's walk pin); OperationContracts' and MCPSpec's lines changed in place and true.
8. **Landing fixes extend the one authority (S-3):** no second corrector, no curtain, no delay that hides a correction; the VX-756 pins pass unmodified.
9. **The fence.** No file under `Sources/VariorumCore/Sync/`, `Domain/RuleGrammar`, the tag queries, the lanes, gatherings and book pages, the Library, the sidebar or Settings ▸ Wings changed — or each crossing is named in the record with the owning effort's agreement.
10. **P-1 and P-2:** any door this run adds or changes is declared once in the capability registry and its refusal is the operations layer's own; the registry walk passes.
11. **Comments** follow CLAUDE.md's rule in every touched file: what is true now and why, one pointer at most; no dates, ticket ladders or status words; comments the diff falsified are corrected in place; test oracle explanations and measured TK2/AppKit mechanism notes kept.

## The fence (her kickoff; S-5)

Mine: `App/Variorum/Variorum/Features/Takes/` (the Takes and Compare boards), the editor seam (`Surface/PaneSurface.swift` and the `Surface/` pane files, `Features/Editor/EditorTextView.swift`, `Shared/EditorBrain/BlockRangeIndex.swift`), `Sources/VariorumCore/Operations/Operations+TakeStructure.swift` and the wire's `take_to_block` body for unit 6, and their tests. Agreed with VX-1232 through dec11 (2026-12-13): the note masthead's `.zIndex(1)` hunk in `Features/Takes/PostDetailView.swift` and the transition at `Features/Tags/MastheadTagCluster.swift:160` are VX-1232's to edit (VX-1225) — no unit of this run touches either. Not mine: `Sources/VariorumCore/Sync/`, the tag schema, `Domain/RuleGrammar` and the queries that read a rule's or a lane's tags (VX-1186); lanes, gatherings and book pages, and the app's drags (VX-1232 — a bad drag it finds on these boards comes here as a note); the Library, the sidebar and Settings ▸ Wings (VX-1086). `notes/TEXTKIT2_NOTES.md`, `notes/OperationContracts.md`, `notes/MCPSpec.md`, `notes/SurfaceContracts.md` and AppSpec change only at the closeout, by the orchestrator, as contract lines; the shared ledgers (master plan, `notes/TICKETS.md`, `notes/QUESTIONS.md`, `notes/AppSpecRecord.md`) only at the merge moment on latest main.

## Kept for this run (READ ONLY, in the MAIN checkout's ignored build folder)

- `~/dev/variorum/App/Variorum/DerivedData/vx1261-evidence/` — VX-953's logs (`whole-u2/whole-u2.log` is the passing whole run; the solo and slice reds). Kept until VX-953 and VX-499 close.
- `~/dev/variorum/App/Variorum/DerivedData/vx1260-evidence/` — VX-1293's logs (the gate's runs, `active-1/`, `whole-1/`). Kept until VX-1258 and VX-1293 close.
- Read them in place with `LC_ALL=C grep -a` or a script, never whole; copy nothing into the repo but numbers and short quoted lines; never move, edit or delete them.
- This run's own red logs go to `~/dev/variorum/App/Variorum/DerivedData/vx1170-evidence/` and stay until the failure's ticket closes (dec11's rule; a worktree is removed at its merge).

## ENVIRONMENT TRAPS (binding; every unit brief carries this section — an implementer reads it here)

- Work ONLY in `~/dev/variorum-vx-1170` on branch `vx-1170-takes-compare-follow-ups` (unit 1's old trees: ONLY in the throwaway `~/dev/variorum-vx-1170-bisect`, from which nothing is ever committed). Never write in `~/dev/variorum` (main's checkout — READ `notes/TICKETS.md` and the kept evidence there; WRITE only a red log into `App/Variorum/DerivedData/vx1170-evidence/`) or any other effort's worktree (`~/dev/variorum-vx-1186`, `-vx-1232`, `-vx-1086`, `-vm-271`).
- Instance checks: `pgrep -lx Variorum` and `pgrep -lf "MacOS/Variorum$"`, discriminated by PATH (the test host matches mid-run). Never quit or kill a real-store instance. No Release build, nothing into `/Applications`. Never put the literal path of the installed app's executable folder in a command line — write it with a bracket, `/Applications/[V]ariorum.app/Contents/MacOS`. Never an `mcp__variorum__*` call.
- Headless work needs no stage and runs freely: `swift build` / `swift test` on the package (a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`), and `xcodebuild build` / `build-for-testing` from `App/Variorum/` (scheme `Variorum`, destination `platform=macOS`, configuration exactly `Debug`; `-derivedDataPath DerivedData/vx1170-u<N>[-<leg>]` — gitignored, about 3 GB each; a revert product gets its OWN fresh folder, never an APFS clone of another product folder; delete a set when its unit closes). NEVER add a custom build configuration. Three other efforts compile on this Mac tonight: build one tree at a time.
- **EVERY `xcodebuild test` / `test-without-building` run, every simulator run, every Debug-app launch and anything on screen needs a HELD stage claim, and the claim comes only through the orchestrator** (dec11 coordinates; claim name `vx-1170`). An implementer never claims on its own, never messages dec11, and never runs a hosted test or launches the app until the orchestrator's message carries the GO with the exact claim line. It prepares a WINDOW PLAN (below), commits and pushes, and ends its turn with the word READY; the orchestrator resumes it inside the window. After the window: `Tools/stage release --who vx-1170`, then the result line. A pre-approved renew is spent only at the minute the GO names, never early (`Tools/stage renew` resets the claim to now plus N).
- **The result line of every hosted run quotes the run's own line** ("Test run with N tests in M suites passed|failed after … with K issues (including J known issues)"), gives the executed and skipped counts against the suites named, names EVERY failing test, and adds: restarts ("Restarting after unexpected exit" means a missing verdict), zero instances by path, the count of new `~/Library/Logs/DiagnosticReports/Variorum-*.ips` since the leg began, and `pgrep -fl "Problem Reporter"`.
- **Every timing carries its conditions:** `uptime` at the leg's start and end, the tree's SHA, the products folder, the host (normal or `Tools/active-host`), and what else was running. No machine-wide load generator. A timing-sensitive leg asks for a QUIET machine in its READY (the landing's verdicts turn on pace).
- Hosted tests: suite-level `-only-testing` with TYPE names (never file names — a wrong name runs 0 tests silently; a nested suite is named by its PARENT), the list a zsh ARRAY with its count stated; every run through `Tools/assert-tests-ran` with a fresh result bundle (`Tools/assert-tests-ran --help` prints the invocation convention; on an old tree that lacks the tool, run this worktree's copy by path against that tree's bundle); read the `skipped:` lines; "Executed 0" is no verdict; Swift Testing's count includes skipped tests. zsh `pipestatus` for piped exits. A knob reaches the test host as `TEST_RUNNER_<NAME>=…` in front of `xcodebuild` (the prefix is removed in the host). Every suite that can make a window carries the `.leftWindowsLetGo` trait (VX-1261's coverage scan fails by name on a new suite without it).
- **`xcodebuild` can rewrite `Package.resolved` upward** (VX-781): after every build, `git status --porcelain` in the built tree; a rewritten lockfile is restored in this worktree and RECORDED for an old tree (its verdict then says which pins it ran on). Resolve with the lockfile's own versions (`-disableAutomaticPackageResolution`) wherever the tree builds that way.
- Walks and looks: the DEV-STORE Debug build only (`io.lduarte.Variorum.debug`), launched from the unit's own products folder, under the held claim; `cliclick` + `Tools/WalkKit/` (read `Tools/WalkKit/README.md` first); after a launch dismiss a What's New sheet if one shows; stay signed out and never Resume Sync; dev-store content is the agents' to arrange; Castle values, if a lock screen is met, come ONLY from `~/.variorum/dev-castle.env` and are never written anywhere; a walk restores the dev store's resting posture before release. Captures go to a gitignored `*-screens` folder inside the worktree; `git status --porcelain` is clean at the release. Never auto-open a viewer on a capture.
- The kept logs are large: read them with `LC_ALL=C grep -a` or a script, never whole. They are READ ONLY.
- Waiting: synchronous foreground waits only. Start a long build or run in its own session (perl `POSIX::setsid`; this Mac has no `setsid(1)`) and poll its log in separate short calls, each well under three minutes (`grep -q '<EXIT LINE>' <log> && break; sleep 5`); never `tail -f | grep -m1`; never `&` or `run_in_background` for a run whose result you act on. A build or test is stopped only by the PID your own command started — never `pkill` or `killall` by pattern.
- Throwaway probes live ONLY under the ignored `App/Variorum/VariorumTests/scratchpad/` (every file under `VariorumTests/` compiles into the hosted target), are named `ZZ…` so they sort last, are deleted before the unit's final build, and their source is kept as text under `notes/plans/vx-1170/probes/` when they produced evidence.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commit, never bypassed); the unit record's LIVE STATUS from the FIRST commit, flipped in the same commit as each piece; every unverified claim marked PENDING; commit BEFORE any behavioural revert, name the revert in the record before it starts, restore with `git restore --staged --worktree <file>` and verify with `git diff` empty. Never `git checkout <commit> -- <file>`. Never `git add -A`; add by path. Never rewrite pushed history. No attribution trailer on any commit.
- Commit messages say `Part of VX-<member>` and state the traced mechanism and the pin. The repo is PUBLIC: every commit message and note is public copy — no personal identifiers, no absolute home paths (write `~/…`), no session scratch paths in tracked files.
- **STOP-AND-RETURN (say what and why in the unit record, commit, push, end your turn, before writing the line):** any file outside the fence above — `Sources/VariorumCore/Sync/`, `Domain/RuleGrammar`, the tag queries, lanes, gatherings and book pages, the Library, the sidebar, Settings ▸ Wings; any schema or migration; `Package.swift` or a dependency; a scheme, test plan or project file; a canon or skill file, CLAUDE.md; any sentence the app says about encryption or backups. Also: a design fork the brief reserves for the architect, and an invented product behaviour the spec does not state.
- Decisions the brief does not make come back to the orchestrator in the unit's record under FOR THE ORCHESTRATOR. Do NOT write to `notes/QUESTIONS.md`, the master plan, `notes/TICKETS.md`, `notes/AppSpecRecord.md`, the canon contract files, this plan file or Linear — the orchestrator owns them.
- Comments in code follow CLAUDE.md's comment rule: what is true now and why, at most one pointer; no dates, no ladder, round or unit ids, no status words. Test oracle explanations and measured TextKit/AppKit mechanism notes (with their `TK(…)` tag) are kept.
- No subagents, except at most one Sonnet subagent (`model: "sonnet"`), read-only, for an EXTERNAL fact. Repo reading is never delegated.
- Watch your context: past about 400k tokens, commit, write what remains in the record's LIVE STATUS, and return.

**The WINDOW PLAN an implementer leaves in its unit record before READY:** (1) each built tree's SHA and its DerivedData path; (2) each leg — the TYPE-name array with its count, the knobs, the host (normal or `Tools/active-host`), the expected totals, and the predicted reading named before it runs; (3) each forced or reverted leg — exactly what is forced or reverted, what is predicted RED and what stays green; (4) minutes per leg, honestly; (5) whether the leg wants a QUIET machine.

## STAGE & COORDINATION

dec11 holds the Pro's stage for wave 2 (announced 2026-12-13; four efforts share it). The protocol as dec11 gave it: REQUEST early (what, minutes, claim name) · READY separately, only when built and able to start NOW · GO only from dec11 with the exact claim line — a free stage is never an invitation · RELEASE, then ONE result line: the run's own result line quoted, the executed count against the suites named, any new `.ips` or Problem Reporter. `-only-testing` silently drops FILE names and NESTED suites. The whole-Mac merge gate runs under `Tools/active-host` while she is away; product code after the last whole-target run may earn one more. `Shared/EditorBrain/BlockRangeIndex.swift` compiles into the phone app, so a change there adds the phone suites to the gate; `Operations+TakeStructure.swift` adds the core package. Merges serialize through dec11: ask with the tip after merging `origin/main` in; merge commit only.

## LIVE STATUS (the orchestrator flips rows; an implementer flips its own unit record's lines in its own commits)

| # | Piece | State |
|---|---|---|
| 0 | Kickoff: worktree, branch, in-flight row (`a4e707c85` on main), the announce to dec11, preflight, this plan | DONE 2026-12-13 |
| 1 | Unit 1 — VX-953 (record `notes/plans/vx-1170/unit-1-landing.md`) | NOT STARTED — the brief is below |
| 2 | Unit 2 — VX-1293 (record `notes/plans/vx-1170/unit-2-find-bar.md`) | NOT STARTED — the brief is below |
| 3 | Unit 3 — VX-788's design note (`notes/plans/vx-1170/design-vx-788.md`) and its cold read | NOT STARTED — brief written before its spawn |
| 4 | Unit 4 — VX-788's build, VX-787 | NOT STARTED |
| 5 | Unit 5 — the Takes return (VX-792, VX-784, VX-786) | NOT STARTED |
| 6 | Unit 6 — Move Take (VX-1194, VX-650, VX-651) | NOT STARTED |
| 7 | Unit 7 — the small board finds (VX-783, VX-789; VX-791 here or in unit 4) | NOT STARTED |
| L | The ladder (`notes/plans/vx-1170/ladder.md`) | NOT STARTED |
| W | The acceptance walk | NOT STARTED |
| C | The final comment pass, the closeout, the handoff | NOT STARTED |
| G | The merge gate and the merge ask to dec11 | NOT STARTED |

## TICKETS FILED BY THIS RUN (triaged at the closeout; listed in the handoff)

*(none yet)*

## HER BUNDLE (held for her; each built to the stated default and flipped at her word)

- **The rider offer (A-1170-7; nothing built).** Open Low and Medium tickets in the Areas this run touches, cheapest while the code is open: VX-1205 (Terminal's Takes header wraps at mid width), VX-1217 (⌃⌘↑/↓ step the take panel), VX-1220 (⌘K over a sheet over the panel), VX-242 (Lenses board ring edges; "Compare unexamined"), VX-315 (Compare lines up the named block pairs), VX-700 (Terminal's lens-column headers in system sans), VX-1306 (`BlockRangeIndex.swift`'s comments still carry history), VX-327 (the decoration layer may place callouts at the top for unlaid paragraphs — probe first), VX-702 (the settle hop's consumers miss frame-constant edits). Hers to seat in a later run or to add here.
- **VX-794** stays unbuilt for her taste call (A-1170-4); unit 4's before-and-after numbers will stand here.
- **Sizing (A-1170-9):** said above; nothing asked.

## UNIT BRIEFS

### UNIT 1 BRIEF — the margin-grid landing: bisect, mechanism, fix (VX-953)

`TakesSeededEntryLandingTests.theWalksNoteLandsOnceAndStays(_:)`, cases `w2MarginGridP25toP35` (red alone every time) and `w2MarginGridP23toP33` (red most times), in `App/Variorum/VariorumTests/TakesExpansionMemoryTests.swift`. It was 9 of 9 green on VX-770's fix tree on 2026-11-04. You find what moved it, trace the mechanism past "the last aim rests off home", propose the fix, and — after the architect's ruling — build it with its pin, then look at the landing in the Debug app. Your record is `notes/plans/vx-1170/unit-1-landing.md` (a NOT DONE first line kept current, LIVE STATUS from your first commit; MEASURED · TRACED · READING on every claim).

**Required reading, yourself, before anything else:** CLAUDE.md and the canon it loads · this plan whole (WHAT IS KNOWN GOING IN, S-1…S-5, A-1170-2 and A-1170-3 are your contract; ENVIRONMENT TRAPS binds) · `notes/SessionResiliencyProtocol.md` · `notes/TEXTKIT2_NOTES.md` IN FULL · in `notes/plans/vx-1261-faster-test-runs.md`: F-1261-4, F-1261-8, F-1261-10, A-1261-11, A-1261-13 and the VX-953 BISECT BRIEF · in `notes/plans/vx-1261/unit-2-leftovers.md`: both PIECE 3 sections (the kept logs' table, legs V1a–V1c) · `notes/plans/vx-1233/inv-vx-701.md` §9.3–9.4 · in `notes/plans/fixes/vx-770-takes-compare-window.md`: FOR A LATER READER, BATCH 1 RECORD's mechanism and THE W2 CYCLE (where this arm went 9 of 9 green; the tree's commit) · SurfaceContracts, "The note", the Takes line · `TakesExpansionMemoryTests.swift` whole · the landing's product files (`Features/Takes/TakesArticleScroll.swift`, `LandingAuthority` and its policy, `TakesBoardLayout.swift`, `TakesBoardView.swift`'s landing spend, the margin grid's card measurement, `Surface/PaneSurface.swift`'s measure and publish road) · `Tools/assert-tests-ran --help` · `Tools/WalkKit/README.md` before piece 6.

**The pieces.**
0. **What a whole run has that a solo launch lacks — from the kept logs, before any build.** Set the arm's landing story in the passing whole run (`~/dev/variorum/App/Variorum/DerivedData/vx1261-evidence/whole-u2/whole-u2.log`, READ ONLY) beside its story in the failing solo and slice runs kept in the same folder: how many aims, over how long, where the row rested, whether the quiet look corrected, and every input to the landing that differs (a default's value, a remembered or estimated height, the window's size, what the session remembers of the note, which suites ran before). Name the difference if the logs show it and say what one short leg would confirm it; put that leg in your window. This may answer the case without a bisect — say so if it does, and still run piece 1.
1. **The candidate set.** VX-770's fix tree (the commit its record names for the 9 of 9), today's branch tip, and the commits between that touched the landing's files or this test: re-derive the list with `git log` (the eleven named in unit 2's record are `git log --since=2026-11-04` over `TakesArticleScroll.swift`, `LandingAuthority.swift`, `TakesBoardLayout.swift`, `TakesBoardView.swift`, `PaneSurface.swift`) and say how; add any commit that changed `TakesExpansionMemoryTests.swift` or the helpers this test waits with. Record the ordered list with each SHA, its date and its one-line subject before building.
2. **Build every candidate headless, one at a time** (A-1170-2): each tree checked out in the ONE throwaway worktree `~/dev/variorum-vx-1170-bisect` (`git worktree add --detach`; removed with `git worktree remove` before you return; nothing is ever committed from it), `build-for-testing` into its OWN fresh `-derivedDataPath` (keep the products under this worktree's ignored `App/Variorum/DerivedData/vx1170-u1-<n>-<shortsha>/` so one folder holds one tree), the lockfile trap checked after each. A tree that does not build on today's Xcode is recorded with its error's first lines and skipped, never patched.
3. **ONE window: the suite alone on every product** (`test-without-building`, the type-name array `(TakesSeededEntryLandingTests)`, count 1, the NORMAL host, QUIET asked for), one launch each in history order, then two more launches each for the boundary pair. A step's verdict is its launches' own result lines with the failing cases named. Write the WINDOW PLAN, commit, push, end your turn with READY. If the first bad candidate and the last good one are not adjacent in history, list the commits between them, build those (bisecting, not all of them, if they are many) and ask for a second short window.
4. **The mechanism.** Read the first bad commit's diff and say what in it moves the landing's last aim, hop by hop (TRACED), or say plainly that the commit is named and the hop is not. If every tree is red today, the machine changed under it and not the repo: say so with the versions, and trace on today's tip from the test's own readings (the W2 trace, the landing story, the signpost) why the last aim rests 2.5–3 pt off home while the cards above still grow, and why the re-aim road (`reaimWhereTheColumnReEstimated`, `landingTargetJustMoved`) does not take it home before the watch's quiet look. Either way answer in plain words: after she returns to the walk's note in the margin grid, does the page move again, how far, how long after.
5. **RETURN with the case and the proposal — build nothing yet.** One of: the app's landing (a product fix: say exactly which line of the existing road misses and what the smallest extension of that road is — S-3 binds: no second corrector, no curtain, no delay); the test's own staging or pace (then S-1 binds: say what the test wrongly assumes and why the app is right); the machine. With it: the red-on-old plan (the existing pin is the pin: red on the tip, green on the fix, red again on the behavioural revert) and what a walk would show. Commit, push, end your turn with PROPOSAL.
6. **After the ruling: the fix, its pin, the window, the look.** Build to the ruling. Headless: the fix product and the revert product (each its own folder). One window: the suite alone three launches on the fix (all green), once on the revert (red by the named cases), the VX-756 family's suites (`TakesArticleScrollTests`, `TakesLateRemeasureReaimTests`, `TakesExpansionMemoryTests`' other types, `TakesFindBoardTests`) and the 35-suite Takes slice once on the fix. Then, in the same or a second claim, **the look in the Debug app**: the dev-store Debug build of the PRE-fix tip and of the fix, the walk's note (40 blocks, margin grid, fans open, as the test stages it — arrange dev-store content freely), the return from Write into Takes on another block; read the app's own landing story and signpost for the hop and capture the frames around it. Say in one plain sentence each: on the old code, does the page visibly move about 3 pt a quarter-second after landing; on the fix, does it.

**What you return (each time your turn ends):** READY with the window plan · or PROPOSAL with the step table, the first bad commit (or "the machine"), the mechanism, what her hands would see and how it was read, and the proposal · or DONE with the fix as built, each leg's result line, the look's two sentences, the final SHA, what you did not verify, anything under FOR THE ORCHESTRATOR, and your context size.

### UNIT 2 BRIEF — the find bar keeps the keyboard (VX-1293)

When ⌘F lands just after a pass that re-lays the Takes article's lazy column, the bar opens with the keyboard in a read pane: typing goes nowhere and Esc does not close it. You fix it in the app, take the known-issue marks off its tests, and show the fix holds in every order on record. Your record is `notes/plans/vx-1170/unit-2-find-bar.md` (a NOT DONE first line kept current, LIVE STATUS from your first commit; MEASURED · TRACED · READING on every claim).

**Required reading, yourself, before anything else:** CLAUDE.md and the canon it loads · this plan whole (WHAT IS KNOWN GOING IN, S-1…S-5, A-1170-3 and A-1170-10 are your contract; ENVIRONMENT TRAPS binds) · unit 1's record whole (it worked in the same landing machinery; build on its tree) · `notes/SessionResiliencyProtocol.md` · `notes/TEXTKIT2_NOTES.md` IN FULL (the 18l-c U7 finding on a detached first responder is this family) · `notes/plans/vx-1233/inv-vx-701.md` WHOLE and the forcing's text `notes/plans/vx-1233/probes/ZZVX701ProbeTests.swift.txt` · in `notes/plans/vx-1260-what-the-gate-sees.md`: FOR A LATER READER, A-1260-4, A-1260-7, A-1260-9, F-1260-2, F-1260-5 · `notes/plans/vx-1260/unit-1-esc-pin.md` and unit 3's record where it measures the boundary pin in the active host · SurfaceContracts, "The note" (Takes; "Her own doors land her pending typing first") · `TakesFindBoardTests.swift` whole, `PaneFindFaceTests` · the product files: `Features/Takes/TakesFindBar.swift`, `TakesFindController.swift`, `TakesFindPlan.swift`, `TakesBoardView.swift`'s find routing, `Surface/PaneSurface.swift`'s keyboard claims (the attach claim, `noteLiveness`, the find request, the detach drop) · `Tools/active-host` (read it; its `--help`).

**The pieces.**
1. **The red, plainly.** On your starting tree remove the known-issue wraps that name VX-1293 (the forced test's, and the boundary pin's intermittent branch) in a throwaway commit-first edit and build that product: it is the red-on-old. Record what each test asserts once unwrapped. Do not otherwise change what either test holds (S-1); the repetition knob stays.
2. **Measure the roads before choosing** (probes under the ignored scratchpad, their text kept under `notes/plans/vx-1170/probes/`): in the forced order (the correction decided, its pass run, then ⌘F) and with the test app active — (i) does a second focus request a turn later land on the field (road a); (ii) does presenting the bar after the column's pending pass avoid the misroute (road b), and does it also hold in F-1260-5's order (a misroute after the landing has ended — name the pass that ran before ⌘F there if you can reach it); (iii) does an AppKit-level claim by the field itself when it attaches (road c, the panes' own attach-claim pattern) hold in both orders; (iv) what SwiftUI's focus bridge is resolving when it picks a read pane (which panes are focusable to it, and whether a read pane can be taken out of SwiftUI's focus resolution without losing her click-to-select and copy — road d, the least contained). Each with counts over repetitions, in the normal host headless-built and run in your window.
3. **RETURN with the proposal — build nothing yet.** The road you recommend against A-1170-10's test (holds in the 25-of-25 forced order AND in F-1260-5's order; never takes the keyboard back from a click or a key of hers made after ⌘F; no read pane loses selection or copy), what it changes, what it leaves, and the pins it needs beyond the two unwrapped tests (at least: her click into a pane after ⌘F keeps the keyboard where she clicked; a second ⌘F with the bar up still re-asks). Commit, push, end your turn with PROPOSAL.
4. **After the ruling: the fix and its pins.** Build to the ruling. The two tests stand unwrapped; the new pins beside them. Headless: the fix product and the revert product (each its own folder). One window: `TakesFindBoardTests`, `PaneFindFaceTests`, `TakesEntryBandTests`, `TakesFindReplaceTests` and the VX-756 landing suites on the fix in the normal host; `TakesFindBoardTests` under `Tools/active-host`, three fresh launches (the forced test's repetitions all holding the field); the revert product once (red by the unwrapped tests, by name). Then **the walk**: the dev-store Debug build, a note long enough to land with corrections, Takes entered on a far block, ⌘F pressed inside the landing several times and typed into; Esc closes the bar. Say in plain words what you saw.
5. **The gate's sentence.** Count the known issues `TakesFindBoardTests` records before and after (the run's own result lines), so the gate line can say by how many the whole run's count drops.

**What you return (each time your turn ends):** READY with the window plan · or PROPOSAL (piece 3) · or DONE with the fix as built, each leg's result line, the walk's words, the known-issue counts, the final SHA, what you did not verify, anything under FOR THE ORCHESTRATOR, and your context size.

### UNIT 3 BRIEF — the fresh pane's first measure: the design note (VX-788; no product code)

Every freshly made pane is born at a 24-pt seed, is measured at install before it has width, and gets its real height a turn later through the width hook and the publisher's heal; a board of fresh panes re-laying at once is the flicker. You write the design note that says exactly what happens, what it costs, and how to cure it at the source. You write NO product code. The note is `notes/plans/vx-1170/design-vx-788.md` (a NOT DONE first line kept current, LIVE STATUS from your first commit; MEASURED · TRACED · READING on every claim).

**Required reading, yourself, before anything else:** CLAUDE.md and the canon it loads · this plan whole (S-1…S-5; A-1170-4; ENVIRONMENT TRAPS binds) · units 1 and 2's records whole (unit 1's mechanism may be this seam's: the margin grid's late card heights) · `notes/SessionResiliencyProtocol.md` · `notes/TEXTKIT2_NOTES.md` IN FULL (the first-measure findings of 18k and 18l, the VX-246 findings on unlaid and ahead-laid fragments, the high-water mark, the A47c cull, the detached first responder, the frame-constant display-pass finding) · in `notes/plans/fixes/vx-770-takes-compare-window.md`: FOR A LATER READER and BATCH 4 RECORD (VX-757's trace, R-B4-1, R-B4-2) · in `notes/plans/phase-13b-make-it-work.md`: where `PaneSurface`, `PaneMeasurement` and the overlay/sink delivery law were settled (the 3C seam, the starved-host and N14 classes) · SurfaceContracts, "The note" · the code: `Surface/PaneSurface.swift` whole and the `Surface/` files it composes (the measurement brain, the publisher and its heal, the width hook, the render restore), every host that makes panes (the Takes article rows and fan cards, the margin grid's cards, Compare's columns, Lenses, Read's index surface, Canvas cards), and their pins (`PaneSurfaceTests`, `TakePaneMeasureTests`, `PaneRenderRestoreClipTests`, the Compare flicker pins).

**The note's sections.**
1. **What happens, traced and measured.** Where the 24-pt seed is set and why it exists; the order of events for one fresh pane from make to settled height (make, install, the zero-width measure, the width hook, the heal), with the height at each step; how many layout passes a host runs for one fresh pane and for a board of N. Measure on a bare rig (headless where the brain allows) and on mounted boards in a window (probes under the ignored scratchpad, their text kept under `notes/plans/vx-1170/probes/`): the heights and the pass count for Takes stack, margin grid and Compare, both voices.
2. **The sweep table — instance × host** (the delivery law's closing form): every place a pane is made fresh (a row realized by the lazy column, a fan opening, a take flip, Compare's re-keyed rows, a mode switch's remount, a width change that re-makes), each cell with what the user sees today (a visible re-lay or none) and why.
3. **What depends on today's behaviour.** Every consumer of the seed and of the late height: the landing's re-aim road (`reaimWhereTheColumnReEstimated`, `landingTargetJustMoved`), the publisher's equality gates, the A47c guard, the render restore, the pins that assert the two-pass or a height sequence. A cure that changes when a height arrives changes these: say how for each.
4. **The options, each with its mechanism, its cost and its risks against TEXTKIT2_NOTES** — at least: (a) the host hands the pane its width before the first measure, so the first height is real; (b) a pane is born at its last real height for the same take, text and width (a session memory), falling back to today's road; (c) panes survive re-keying (VX-757's road extended) so fewer are fresh; and any better road you find. For each: does it hold cost ∝ realized rows (P1, P3); does it keep `PaneMeasurement` the one brain and `PaneTextAuthority` the one authority (P-3); does it ever force layout where TEXTKIT2_NOTES forbids; what happens when the first width is wrong or changes; what a first measure "can differ from the settled layout" (18k) does to it.
5. **What the cure does to the neighbours:** VX-787 (the re-ordered pair's remaining rebuild — healed, or still owed); VX-791 (find the boards' own write during view update: is it this seam's height report, and would the cure remove it — measure the console count on one board suite); VX-794 (the margin grid landing's low first paint — would it move, shrink or stay; numbers, nothing built: A-1170-4); VX-953's mechanism as unit 1 settled it.
6. **The recommendation and its build plan:** one option (or a combination), the files and the order, the pins that are red on old (a fresh pane is never shown at a height computed before it had width), the pins that must pass unmodified, the revert that shows red, the walk rows, and what is deliberately left.
7. **What you did not verify.**

You get one window for section 1's mounted measurements (WINDOW PLAN, READY, as every unit). When the note is whole, commit, push, and end your turn with NOTE READY.

**Then (the orchestrator's acts, not yours):** one fresh Opus cold reader checks the note against TEXTKIT2_NOTES in full, P-3 and the delivery law before any seam line is written; the architect rules; unit 4 builds to the ruling.

### UNIT 5 BRIEF — the Takes return (VX-792 · VX-784 · VX-786, in that order)

Three finds on the road back into Takes. Your record is `notes/plans/vx-1170/unit-5-takes-return.md` (NOT DONE first line, LIVE STATUS, MEASURED · TRACED · READING).

**Required reading, yourself:** CLAUDE.md and its canon · this plan whole (S-1, S-3; ENVIRONMENT TRAPS binds) · every earlier unit's record (units 1 and 4 changed this machinery) · `notes/SessionResiliencyProtocol.md` · `notes/TEXTKIT2_NOTES.md` IN FULL · in `notes/plans/fixes/vx-770-takes-compare-window.md`: FOR A LATER READER, BATCH 1 RECORD (the landing's map, R-756-2: the ride-through road the fix left out), BATCH 3 RECORD (`TakesOpenFanRule`, R-B3-3), the singles' `forgetPages`, and the walk's W4 look row · SurfaceContracts, "The note", the Takes line (the open-fan memory; "a fan that collapses to its one take closes, by any road") · the code: `TakesBoardView.swift`, `TakesViewModel.swift`, `TakesArticleScroll.swift`, `LandingAuthority`, `TakesOpenFanRule.swift`, the page memory, and their suites.

**The pieces.**
1. **VX-792 — the board never claims an emptiness it has not read.** Before its projection arrives the board draws "Nothing here yet — make the first block here…" for a few hundred milliseconds, and margin grid's header reads "style: stack" during those frames. Pin first, red on old: a mounted board before its first projection draws no empty-state sentence, and its header speaks the note's stored fan style from the first frame. The pre-projection face is the bare page — no new sentence, no spinner (PROVISIONAL P-1170-1: nothing is said until something is known). A note that truly has no block still shows the empty-state sentence once the projection has said so.
2. **VX-784 — the ride-through road lands without hops.** A ⌘1 ⌘2 round trip with her block scrolled off the page reveals it from quiet and can hop on a seeded board (the walk saw two). Trace it on the VX-756 map first; the pin stages the round trip with the block off the page and holds zero corrections, red on old. The fix extends the existing road (S-3). If the trace shows the hop is the remembered page honestly giving way to a reveal (R-18l-13: "her block is revealed only if that page does not show it"), say so and RETURN before building: what "no visible hop" means there is the architect's to rule.
3. **VX-786 — probe first (Suspected).** With follow-the-scroll ON, a fan bloomed only by the scroll never enters the open-set memory, so the collapse sweeps may not reach its wash and page state when it collapses to one take. Write the probe as the pin: red confirms and the fix proceeds through the pure rules (`TakesOpenFanRule`, `forgetPages`); green means record-only, and the ticket closes on the probe's evidence.
4. **The window and the walk rows:** fix and revert products headless; one window — the three pins on the fix, each red on its revert, the landing suites and the Takes board suites; the walk rows for the acceptance walk (a return into Takes in stack and margin grid; the off-page round trip with the landing story read; a scroll-bloomed fan collapsing).

**What you return:** READY with the window plan · or a RETURN with the question · or DONE with each member's mechanism, pin, result lines, walk rows, final SHA, what you did not verify, FOR THE ORCHESTRATOR, your context size.

### UNIT 6 BRIEF — Move Take into a block: blank takes, and what ⌥⌘Z leaves (VX-1194 · VX-650 · VX-651)

One operation family and its doors. Your record is `notes/plans/vx-1170/unit-6-move-take.md` (NOT DONE first line, LIVE STATUS, MEASURED · TRACED · READING).

**Required reading, yourself:** CLAUDE.md and its canon · this plan whole (A-1170-5, A-1170-6; S-5; ENVIRONMENT TRAPS binds) · `notes/SessionResiliencyProtocol.md` · `notes/OperationContracts.md` IN FULL · `notes/MCPSpec.md` IN FULL (the wire's `take_to_block` calls these operations) · SyncSpec §5 and §7's summary in OverallModel §6 (writes stay sync-shaped; you touch no `Sync/` line) · `notes/plans/vx-1166-execution-plan.md`, ledger row 13 and BATCH 2 — RECORD (where VX-1194 was traced) · `notes/plans/fixes/vx-601-run-takes-editor-quick-fixes.md`, the C-walk findings 1 and 3 (VX-650, VX-651) · the code: `Sources/VariorumCore/Operations/Operations+TakeStructure.swift`, `Operations+MCPEdits.swift`'s `take_to_block`, the structural undo's registration for these two operations, `Queries.isTrashRow` and the Trash listing's block rows (READ ONLY unless the orchestrator says otherwise), `TakesBottomBar`'s note total and the projection cache it reads, and their tests.

**The pieces.**
1. **VX-1194 — whitespace counts as blank (her ruling).** Pin first, red on old, in the operations' state-transition suite: `takeToBlockBelow` on a take holding only spaces or line breaks refuses exactly as on an empty take (`emptyTakeCannotBecomeABlock`), nothing written; `takesToBlocks` skips such a take and counts it with the empty ones, and with no other take holding text refuses `noConvertibleTakes`. One rule for "blank" in one place (see how `edit_take` already treats a blank take as stored and share that rule; never a second definition). The wire inherits through the shared body: pin `take_to_block` both ways (`skipped_blank_takes` counts the whitespace take; the one-take form answers her door's refusal words through the one refusal chain). Her doors' refusal copy is unchanged unless it says "empty" where it is now false — then RETURN the sentence, before and after, for the bundle.
2. **VX-650 — trace, then return (A-1170-5).** After ⌥⌘Z of Move Take into a Block Below, the block the move minted shows as a "block" row in the Trash. Trace why this undo's tombstone lists where others (a `newBlock`'s undo, a divide's) do not — or show that they all do. State-transition test first: after the undo, what rows exist and what `Queries.isTrashRow` says of the un-made block. RETURN with the mechanism and the smallest change that makes an untouched un-made block not a Trash row (the contract: it "vanishes with the undo when untouched"; one she edited since goes to the note's tray), naming every file it would touch — the Trash listing is the Library's surface, so nothing there is written before the orchestrator answers.
3. **VX-651 — the bar's "in note" count after the undo.** After ⌥⌘Z of Move Take the bar reads short by exactly the moved block's words until the next act: the note total is the model's projection cache lagging the structural undo's projection beat. Pin first, hosted, red on old: Move Take, ⌥⌘Z, then the bar's total equals the note's words with no further act. Fix the cache's refresh at its source (the projection after a structural undo), never by recounting the corpus (P1). The adjacent nit rides: the take panel's receipt line still showing after ⌥⌘Z has undone the move — clear it on the undo, pinned.
4. **The window and the walk rows:** `swift test` for the operations and the wire headless (no stage); fix and revert products; one window — the hosted pins on the fix and red on the revert, the Takes board and bottom-bar suites, the MCP wire suites that cover `take_to_block`; the walk rows (⌥⌘⏎ on a whitespace take refuses in words; ⇧⌥⌘⏎ skips it; ⌥⌘⏎ then ⌥⌘Z, the Trash and the bar read).

**What you return:** READY · or RETURN (piece 2's question, any copy sentence) · or DONE with each member's mechanism, pins, result lines (core and hosted), walk rows, the exact contract sentences that change in OperationContracts and MCPSpec (proposed text, for the orchestrator to land), final SHA, what you did not verify, FOR THE ORCHESTRATOR, your context size.

### UNIT 7 BRIEF — the small board finds (VX-783 · VX-789; VX-791 if unit 4 did not take it)

Your record is `notes/plans/vx-1170/unit-7-small-finds.md` (NOT DONE first line, LIVE STATUS, MEASURED · TRACED · READING).

**Required reading, yourself:** CLAUDE.md and its canon · this plan whole (ENVIRONMENT TRAPS binds) · every earlier unit's record · `notes/SessionResiliencyProtocol.md` · `notes/TEXTKIT2_NOTES.md` IN FULL · SurfaceContracts, "The note" ("a callout's leading glyph is one grapheme"; Compare holds Outline) · in `notes/plans/fixes/vx-770-takes-compare-window.md`: R-B2-2, R-B4-3 and BATCH 4 RECORD's VX-740 (the outline mint's resume) · the code: `TakesCalloutFrame.swift`, Write's callout glyph rule (find its one home), `CompareBoardView.swift` and `CompareModels.swift`'s "make outline note" door and mint, and their suites.

**The pieces.**
1. **VX-783 — one grapheme.** The Takes board draws the whole stored emoji string where Write takes the first grapheme. Pin first, red on old (a callout whose stored glyph holds two graphemes draws one on the Takes board). The rule has ONE home: the board calls Write's, never a copy.
2. **VX-789 — one press, one outline.** The header door mints on every press; two quick presses make two notes. Pin first, red on old: two presses delivered before the first mint lands make exactly one note and one column. The guard lives where the mint is decided (the model), holds only while a mint is in flight, and a press it swallows does nothing silently — it is the same act already under way, not a refusal (P-2).
3. **VX-791 — only if LIVE STATUS says it is yours.** Find the boards' own write during view update (the console's "Modifying state during view update"), move it off the render pass, and measure the warning count on the same board suites before and after (a counted grep of each run's log). No behaviour changes; the boards' pins pass unmodified.
4. **The window and the walk rows:** fix and revert products; one window — the pins on the fix and red on the revert, the Takes and Compare board suites; walk rows (a two-grapheme callout on the Takes board; "make outline note" pressed twice quickly).

**What you return:** READY · or DONE with each member's mechanism, pin, result lines, walk rows, final SHA, what you did not verify, FOR THE ORCHESTRATOR, your context size.
