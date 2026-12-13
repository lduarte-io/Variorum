# VX-1170 UNIT 3 — the fresh pane's first measure: the design note (VX-788; no product code)

**NOT DONE (first line, kept current):** READY for the one window (the product built 16:13); sections 1–4 are written from the code (TRACED) and the headless bare rig (MEASURED on a replica of the component's road); section 1's MOUNTED measurements on the real component and boards, the rider leg and VX-791's suite count are PENDING the one window (WINDOW PLAN below); sections 5–7 (the neighbours, the recommendation and its build plan, what I did not verify) are drafted as PENDING and finished after the window. A QUIET order from the coordinator held 15:40–16:07; nothing was compiled or run in it.

The brief is `notes/plans/vx-1170-takes-compare-follow-ups.md`, UNIT 3 BRIEF (sections 1–7). S-1…S-5, A-1170-3, A-1170-4 and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code or history, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it). This unit writes NO product code; the note is what the cold reader and the architect rule on before any seam line is written.

**Runs I started that are still alive:** none. The first product build (`u3-build.zsh`, 15:39 → 15:43) FAILED on the probe file alone ("cannot find 'ZZ788Probe' in scope" — a misspelt type name; the product's own targets compiled; its log kept beside the product as `build-1-failed.log`); the probe was fixed in place (the type name, and its sampling calls' `act:` closures labelled so Swift's forward-scan cannot bind them to an optional closure parameter). **The rebuild after the QUIET lift: TEST BUILD SUCCEEDED** (incremental, the same folder `App/Variorum/DerivedData/vx1170-u3`, 16:06:54 → 16:13:16, load 2.2 at the start, 122.7 at the end with other efforts' builds; tree `4895af3ff` — its `App`/`Sources` byte-identical to unit 2's last product commit `aa94d18ba`; the probe sha256 `6992eb93…`, equal to its kept text; no warning in the probe file; porcelain empty before and after; 3.3 GB). **Reverts in flight:** none (none is planned — no product code). **Probes in the tree:** `App/Variorum/VariorumTests/scratchpad/ZZVX788FirstMeasureProbeTests.swift` (ignored; inert unless `TEST_RUNNER_VX788_PROBE=1`; its text kept as `probes/ZZVX788FirstMeasureProbeTests.swift.txt`; deleted after the window). **The bare rig** is a standalone `swiftc` program, never in any build of the app: it lives in the session's scratch folder, its text kept as `probes/ZZVX788BareRig.swift.txt`, its output as `probes/u3-rig-out/` (a deviation from "probes only under the ignored test scratchpad", said plainly: every file under `VariorumTests/` compiles into the hosted target, and a top-level program there would break that build).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading: CLAUDE.md and its canon; the plan whole; units 1 and 2's records whole; `SessionResiliencyProtocol`; TEXTKIT2_NOTES in full; VX-770's FOR A LATER READER and BATCH 4 RECORD (VX-757, R-B4-1, R-B4-2); the 13b plan's PaneSurface / PaneMeasurement / delivery-law passages (Stage 1a's move table, the starved-host sweep, N14, N27); SurfaceContracts "The note" | DONE (`74cf1983b`) |
| C | The code: `Surface/PaneSurface.swift` whole; `ProseGutter`; the hosts' pane sites (Takes article cell, stack cards, fan cards, Compare cells and fan, Write's take panel, Canvas, the Blocks workbench, Read ▸ edit, the book Index); the margin grid's measured-height sink (`TakesBoardLayout`); the read tier's own road; the pins named in the brief | DONE |
| A | The bare rig, headless (Parts A, B, C) | DONE — run 15:33–15:35 (load 76–84, three other efforts building); output in `probes/u3-rig-out/` |
| 1 | §1 What happens | WRITTEN for the trace and the rig; the mounted numbers PENDING the window |
| 2 | §2 The sweep table | WRITTEN (TRACED); the measured cells PENDING the window |
| 3 | §3 What depends on today's behaviour | WRITTEN (TRACED) |
| 4 | §4 The options | WRITTEN — (a) (b) (d) measured on the rig, (c) traced |
| W | The product build; the WINDOW PLAN; READY | the first build FAILED on the probe file alone (15:43), fixed; QUIET held 15:40–16:07 (the coordinator's order — nothing compiled or run meanwhile); the rebuild SUCCEEDED 16:13; READY returned with the plan below; the window PENDING the GO |
| 5 | §5 The neighbours (VX-787, VX-791, VX-794, VX-953) | DRAFTED; numbers PENDING the window |
| 6 | §6 The recommendation and its build plan | DRAFTED (PROVISIONAL until the window) |
| 7 | §7 What I did not verify | NOT STARTED — written last |

---

## 1. What happens, traced and measured

### 1.1 Where the seed is and why it exists (TRACED)

- `PaneSurfaceView` holds `@State private var height: CGFloat = 24` (`Surface/PaneSurface.swift`, the struct's state) and frames its representable `.frame(height: height)` — an EXACT height, never a floor (13b 3F, AD-7: an `NSViewRepresentable` accepts a tall proposal, so a `minHeight` pane stretched into a slab in the margin grid's tall rows).
- 24 is the floor every publish also applies (`max(measured, 24)` in both the publish closure and the publisher's `measure`), i.e. one line plus insets. The seed exists because a SwiftUI `@State` needs an initial value at the view's first body evaluation, before any `NSView` exists to measure; nothing else in the code reads 24 as a fact.
- `makeNSView` builds the pane with `PaneTextView.makeTakeSurface()` → `NSTextView(usingTextLayoutManager: true)` at a ZERO frame (`widthTracksTextView`, inset 6 × 6), writes the text, styles it, notes liveness, and ends with `coordinator.remeasure()` — the install measure the batch-12 comment names ("the pane measures once at install, BEFORE SwiftUI hands it real width — the width-gated layout hook re-measures when real layout arrives").

### 1.2 One fresh pane, make to settled height (TRACED; the heights MEASURED on the bare rig)

| Step | Where | What happens | Height |
|---|---|---|---|
| 0 | `PaneSurfaceView.body`, first evaluation | `@State height` initialised | **24** (the seed) |
| 1 | `makeNSView` (inside SwiftUI's update) | pane made at a zero frame; text container width = 0 − 2 × 6 = **−12** (MEASURED, rig Part A, `container0=-12.0` in 36 of 36 cases) | — |
| 2 | `makeNSView` → `remeasure()` → `PanePublisher.publishHeight()` → `PaneMeasurement.height` | the INSTALL measure at container width −12: TextKit lays every paragraph out as ONE UNWRAPPED LINE (MEASURED: one paragraph of any length → 29 pt Terminal / 34 pt Study; three paragraphs → 77 / 94; thirty short unwrapped lines → 725 / 904, which is also their real height) — so the install value is right only for text that never wraps, and SHORT for every wrapping paragraph | the no-wrap height |
| 3 | same | `height = max(…, 24)` written into `@State` **during the view update** — SwiftUI logs "Modifying state during view update" (MEASURED on the replica: exactly one per fresh pane); a deferred heal is scheduled (budget 3); `deliverMeasuredHeight` queues the composer's copy for a later turn (margin grid and slot split only) | — |
| 4 | SwiftUI places the view | the first frame: **real width × the SEED** — the install write is NOT applied to the first layout (MEASURED on the replica: the width hook fires on a frame of `400×24.0` in all four one-pane runs of today's road, Part B `B1`) | **24** |
| 5 | `PaneTextView.layout()` | `applyProseGutter()` places the container; `super.layout()`; the prose column's width changed from −1 → `onWidthChange` → `remeasure()` → the real height in ONE measure (MEASURED: the first full measure at a width equals the height after a display pass in a window in 36 of 36 non-empty cases — 18k's "first measure can differ from the settled layout" did not show at pane scale on 27.0.1); `@State` written again, from inside layout | the real height |
| 6 | SwiftUI's next update | `.frame(height: real)` applied; a second layout pass (same width → `onLayoutPass` → the A47 divergence check finds nothing) | the real height |
| 7 | the deferred turn | the heal re-measures (equal), writes the same value, stops; if the frame still disagrees by > 3 pt it pulls the frame itself (the A47b lever) and tries again | — |
| 8 | a later main-queue turn | the composer's measured-height sink receives the LAST value of the burst (coalesced, equality-gated); in margin grid the board's `noteMeasuredTextHeight` changes observable state, the rail reserve and row heights recompute — a board re-render | the card's height |

**The empty pane is a two-pass of its own (MEASURED, rig Part A):** an empty document lays out no fragment, so the brain falls back to `usageBoundsForTextContainer`, which reads 0 until TextKit's first viewport layout: the measure is 12 (insets only) → floored to 24; after a display pass in a window the same pane measures **29 (Terminal) / 34 (Study)**. Who re-measures it after that display in the app, and whether a 24-pt empty block ever stays (5–10 pt short), is PENDING the window (S1 `empty`). 18c's Return and 17o's ＋ new block make empty blocks everyday (the file's own note).

### 1.3 Passes and writes, one pane and a board of N (MEASURED on the replica, rig Part B; the real component PENDING)

The replica is the component's measurement road and nothing else (the seed, the install write, the width-gated hook, the bounded heal with its frame lever, `.frame(height:)`), mounted the way `TakePaneMeasureTests` mounts a pane: an `NSHostingController` in a borderless window never ordered in, driven by `layoutSubtreeIfNeeded` and 16-ms pumps. Text: two paragraphs (60 + 40 words), width 400.

| Run | State writes | Measures | "Modifying state…" | Pane layout passes | First frame | Realized panes |
|---|---|---|---|---|---|---|
| one pane, today's road (both voices) | 3 | 3 | **1** | 4 | 400 × **24** (then 257 Terminal / 284 Study) | 1 |
| a VStack of 20, today's road | 60 (3 per pane) | 60 | **20** | 80 (4 per pane) | every pane at 24 first | 20 |
| a LazyVStack of 60 in a 700-pt ScrollView, today's road | 69 | 69 | **23** | 50 | 24 | **22** |
| the same LazyVStack, road D (§4) | 0 | 12 | **0** | 12 | the real height | **6** |

The last two rows are the P3 finding of this note: **a lazy column realizes rows against the seed.** At 24 pt a row, 700 pt of viewport holds about 22 rows (24 + 8 spacing), so the column builds 22 TextKit views where 6 fill the viewport once they have their real heights — and the extra 16 stay realized after they grow (six turns sampled). Whether the real Takes article does the same at the same scale (its rows carry padding and chrome around the pane, so the seed row is taller than 24) is PENDING the window (S2's REALIZED line).

### 1.4 Mounted boards (PENDING the window — the probe `ZZVX788Probe`, normal host)

One run of the probe on the product: the real `PaneSurfaceView` and the real boards in titled windows ordered in (the board suites' own rig), sampled at every main run-loop pass after Core Animation's commit (unit 1's pass sampler, proven in this harness). Per case: panes ever realized; how many were committed first at the seed and how many first OFF their settled height (> 3 pt, the publisher's slack); the passes at which any pane stood off; the last height change (ms); the article's content height and the margin grid's measured-height writes over time; pane layout passes; the warnings between the case's stderr markers. Cases:

| Case | What | Voices |
|---|---|---|
| S1 | a bare pane, width 400: two wrapping paragraphs, one short line, empty; read and live | both |
| S2 | the Takes board, **stack**, a 40-block note (paragraphs of 20–130 words, an alternate on every third block), every fan open, 1100 × 700 | both |
| S3 | the same note in **margin grid**, every fan open (`takesGridRows` 2, `takesGridCols` 1) | both |
| S4 | **Compare** mounting a same-order pair (8 blocks + its duplicate-as-version) and a **re-ordered** pair (the twin's 2nd block moved to the end, its 5th to the start) | both |
| S5 | on each pair, "follow this note's order" off, then on: panes kept, panes new, passes off | both |

*(Results land here after the window.)*

---

## 2. The sweep table — instance × host (the delivery law's closing form)

Every place a `PaneSurfaceView` is made fresh. "Fresh" = `makeNSView` runs (the seed, the zero-width install measure and the one-turn-late height, §1.2). TRACED unless marked; "seen" = what the user sees today, a READING until the window or a walk measures it.

| # | Instance | Hosts | Fresh? | Seen today (and why) |
|---|---|---|---|---|
| 1 | A note's board mounts (entering Takes/Lenses/Compare, a mode switch back, a window opening the note) | Takes (keyed `.id("takes-\(postID)")`), Compare, Lenses, Write's take panel, Canvas | every realized pane | the article/columns lay out with seed-height rows and grow over the next update(s); the column's content height climbs while the entry landing aims — the re-estimates the landing hears (§3) |
| 2 | A row realized by a lazy column (mount, scroll, a landing's reveal) | the Takes article's `LazyVStack` (one `TakesCellView` pane per row); Lenses columns | the row's pane(s) | a row arriving at the viewport edge is born short and grows; rows below it move; the seed over-realizes at mount (§1.3, MEASURED on the replica) |
| 3 | A fan opening (her ⑂, expand all, a follow-the-scroll bloom, a take minted on a closed block) | stack (`CollapsibleTakeCard` per take), carousel / slot split / margin grid (`miniPaneSurface` per card), Compare's bloomed fan | one pane per card | cards appear one line tall and grow; in margin grid the card's wrapper sizes from the board's measured-height store, which receives the pane's height a turn later still (§1.2 step 8) — the "late card heights" of VX-756/VX-794 |
| 4 | A margin-grid / carousel page step (◀ ▶) | the rail renders only the visible page | the new page's cards | as 3, inside the rail's reserved room (the reserve is page-independent, so the article does not move) |
| 5 | Compare's re-keyed rows (a toggle on a RE-ordered pair — VX-787, R-B4-1) | Compare | the cells that change rows (a view cannot move between parents) | those cells re-make and re-lay (MEASURED on the old tree by VX-757's trace; this tree PENDING S5) |
| 6 | A block goes live in Read ▸ edit or the book Index | `ReadEditPane`, `BookIndexView` (resting `Text`, a FRESH live pane on click) | every going-live | the clicked block collapses to one line for its first frame and regrows — everything below it moves under her pointer (READING; PENDING a measurement — S1's `live` arm measures the component, not these hosts) |
| 7 | Write's take panel opening, or a take added there | `WriteTakesPanel` | each card | cards grow from one line |
| 8 | A Canvas card mounting | `CanvasView` (the pane inside a `ScrollView` inside a fixed-size card) | one per card | contained: the card's frame is fixed, only the inner scroll extent changes — nothing outside the card moves |
| 9 | The Blocks workbench's detail pane (first open) | `BlocksWorkbenchView` | once; later selections re-bind the same pane (VX-248, keyed by `variantID`) | one first-open grow |
| — | NOT fresh, same "one turn late" class: a pane that keeps its identity but whose TEXT changes (an outside write adopted by a read pane, a re-bind to another take with different words, a voice or gap switch) | every host | no | `updateNSView` → `adoptProjectionText`/`rebindIfTakeChanged` → `remeasure()` writes `@State` inside the update: the old height for one update, then the new (READING; the same publish road) |
| — | NOT fresh: a width change of a kept pane (the rail engaging, a window resize) | every host | no | the width hook re-measures inside layout; the frame takes the new height on the next update (MEASURED on the replica only for road D: one layout pass, §4) |
| — | Out of this seam: the read tier (`ReadPostView`'s own representable) and the full-document editors | Read's calm page, the book view, the inline editor, Write | — | their own roads (a model-held `contentHeight`, VX-82's showing announce, the settle net); they share `PaneMeasurement` but not the seed |

---

## 3. What depends on today's behaviour (TRACED)

Every consumer of the seed or of the late height, and what a cure that makes the first height right would change for it.

1. **The landing's re-aim road** (`TakesArticleScroll`: `reaimWhereTheColumnReEstimated` — one re-aim per change of the column's content height, `landingTargetJustMoved` — her row's own moved frame; the 24-aim in-storm pocket; `LandingAuthority`'s quiet look). Today every fresh row and every fresh fan card grows after it is first laid out, and each growth is a content-height change the landing hears and spends an aim on (unit 1's F-1170-1: the pocket spent while "the rows around her are still re-laying"). **A right first height removes those re-estimates at the source**: fewer content steps, fewer aims, the same road. It changes no rule of the road (S-3 holds by construction: nothing is added to it). Risk: the VX-756 family's pins hold OUTCOMES (zero corrections; settled once), not aim counts — they should pass unmodified; any pin that asserts a re-aim count or a content-step sequence would move (none found by name; the unit-4 build greps `aims` in the landing suites before it builds).
2. **The publisher's equality gates and heal** (`PanePublisher`): today's publish fires at install, at the width hook and on every heal turn; the composer sink (`deliverMeasuredHeight`, `noteMeasuredTextHeight`) is equality-gated twice. A cure that sizes the pane right the first time removes the install publish and the width publish's state write; the heal's role (a dropped mid-update write) shrinks with them. **The A47/A47b/A47c guard machinery** (the same-width divergence check, the occasions, the frame lever, the occasion-gated render restore) is independent of the first measure: it answers a frame left stale AFTER convergence. The render restore (A47c) is byte-unchanged under every option below. Under road D the divergence check's remedy changes — the frame is SwiftUI's from the sizing answer, so "re-publish" becomes "ask SwiftUI to size again" (§4 D).
3. **The overlay/sink delivery law** (13b): "every equality-gated sink delivers its stored state AT WIRE TIME … state computed before layout exists is garbage that equality gates then freeze". The install measure IS such state (the no-wrap height, §1.2 step 2). Today it is harmless only because the width hook's publish follows and the sink coalesces to the last value of the burst; a host whose width hook arrived in a LATER turn than the install would hand the composer the no-wrap value first (READING — PENDING S3's WRITES line: more than one write per card would show it). A cure removes the garbage value rather than relying on the coalescing.
4. **The margin grid's reserve and rows** (`TakesBoardLayout.marginCardHeight`, `railRowHeights`, `reservedRailHeight`): read the measured-text store; `nil` resolves to the 110-pt sticky. Unchanged by any option; what changes is how soon and how often the store is written.
5. **`.frame(height:)` and AD-7.** The exact frame is what keeps a pane from stretching into a tall row. Road D removes the frame modifier; the rig shows the sized representable does not stretch either (§4 D, C3).
6. **The pins that read the two-pass or a height sequence** (by name; each to be re-read by the build, none loosened — S-1):
   - `PaneSurfaceTests.everyPaneStateWriteLeavesThroughThePublishDoor` / `theWalkCountsEveryFormOfWritingToABinding` / `theCoordinatorHoldsNoSwiftUIStateOfItsOwn` — a SOURCE walk over the representable's `@Binding`s (it expects ≥ 2: `height` and `canaryMessage`). Under road D the `height` binding is gone; the walk's claim stays true for the canary, and its `bindings.count >= 2` premise would fail — a pin whose premise the cure removes, to be re-stated by the architect, never deleted silently.
   - `PaneSurfaceTests.everyPublishCoalescesIntoOneDeferredTurn`, `theHealReSchedulesWhileTheFrameIsShortAndStopsAtTheBound`, `theHealStopsAsSoonAsTheFrameConverges`, `aDroppedSynchronousWriteIsRepublishedOnTheDeferredTurn`, `anInvalidatedPublisherStopsWriting` — the publisher's unit pins (an injected scheduler, no SwiftUI): untouched if the publisher stays for the canary and the sink.
   - `PaneSurfaceTests.theMeasurementBrainMatchesTheRenderedPaneHeight`, `TakePaneMeasureTests` (`aTallRowNeverStretchesThePaneIntoASlab`, `aStaleTallPaneFrameReconvergesOnTheNextLayoutPass`, `aFrameTheStateCannotMoveIsHealedByTheFrameLever`, `productionOccasionsRunTheDivergenceCheck`, `aLivenessTransitionRunsTheDivergenceCheck`, `aStrandedRenderTierIsRebuiltByAConvergenceOccasion`, `aPaneThatLosesMostOfItsTextShrinksWithinOneTurn`, `aPaneEmptiedCompletelyDoesNotJumpBackToItsTallestHeight`, `aFreshPanesMeasurementIsUnchangedByRow16sFix`) — outcome pins; under road D two of them stage the divergence by corrupting the frame or the state (`corruptFrameSide`) and their remedy changes (§4 D): re-read, never loosened.
   - `TakesCardHeightTests.theMeasuredHeightSeamSettles` / `theMeasuredHeightSeamNeverDeliversInsideALayoutPass` — the sink's settle and deferral: unchanged in meaning under every option (road D must keep the composer's copy deferred).
   - `CompareToggleIdentityTests` — pane IDENTITY across toggles; unchanged (its `VX757-TRACE` lines would show `diverged=0` on re-made cells under a cure).
   - `PaneRenderRestoreClipTests` — the A47c restore's clip shift; untouched.

---

## 4. The options — mechanism, cost and risks against TEXTKIT2_NOTES

Every option keeps `PaneMeasurement` the one measurement brain and `PaneTextAuthority` the one liveness authority unless said; every measure stays whole-take, pane-scale by construction (`PaneMeasurement`'s own P1 argument — "the document" is one take; never a whole-post surface, never a mid-document forced layout — TEXTKIT2 §3's VX-246 rule is not reached).

### (a) The host hands the pane its width before the first measure

**Mechanism:** each host passes its pane's width into `PaneSurfaceView`; `makeNSView` sizes the view before the install measure, so the install publish writes the real height. **MEASURED on the replica (Part B, `B2`, both voices): the install write becomes right (257 / 284 instead of 53), and SwiftUI still places the first frame at `400 × 24` — the seed.** A `@State` write made in `makeNSView` lands on the NEXT update, so (a) changes the value written, not when it lands. **Cost:** a width parameter threaded through nine hosts, some of which know their width only from layout (Compare's columns, the margin cards) — a second source of truth for width that can disagree with layout (then today's two-pass, plus a mismatch). **Verdict:** does not cure the first frame by itself. Its useful half — never publishing a height measured at a non-positive container width — is a one-line guard inside the component, no host change.

### (b) A pane is born at its last real height (a session memory)

**Mechanism:** a session-scoped memory, keyed by the take and a text identity (and stamped with the width and the typography fingerprint, the `SurfaceSizeMemory` precedent), seeds `@State` through `State(initialValue:)` when the pane is made; falls back to today's road on a miss. **MEASURED on the replica (`B3`): with the right seed the first frame is right (`400 × 257`).** It covers the RE-made panes whose take, text and width did not change: VX-787's re-keyed cells, the mode switch's remount, lazy re-realization on scrolling back, a page step back, Read ▸ edit's second click on the same block. It does NOT cover a first showing (a note opened for the first time this session, every fresh fan, every new take), new text, or a new width. **Cost:** a dictionary lookup per pane make (P1-clean), memory bounded by takes shown (pruned with the note). **Risks:** a second height authority beside the brain's answer — a stale entry (a voice switch not in the key; text changed on another device) is a WRONG seed, corrected only by today's road a turn later; the install measure still writes the no-wrap height into the right seed (on the replica it was superseded within the same layout; in the app PENDING) — so (b) needs (a)'s guard. P-3: the memory is a cache of the brain's answers, not a second brain, but it is one more thing that can disagree with it.

### (c) Panes survive re-keying (VX-757's road extended)

**Mechanism (TRACED):** today a Compare cell cannot keep its view when it moves to another row (R-B4-1: a SwiftUI view cannot move between parents); a board laid out by a custom `Layout` that places cells keyed by (column, block) at ONE level, by computed row offsets, would keep every cell's pane across re-orderings. **Covers** VX-787 only (and nothing on the Takes boards, Read ▸ edit, first showings). **Cost:** a Compare board re-layout (its alignment and gutter pins re-read). **Verdict:** a Compare-local reduction of how often the class fires, not a cure of the class.

### (d) The representable sizes itself — `NSViewRepresentable.sizeThatFits(_:nsView:context:)`

**Mechanism:** SwiftUI asks the representable for its size with the proposed width DURING its own layout; the pane sets its frame width (if it differs), measures through `PaneMeasurement`, and answers `(width, height)`. No `@State height`, no `.frame(height:)`, no seed, no install publish, no width-hook publish; the composer's sink is fed from the answer (still deferred). **MEASURED on the replica (Parts B and C):**

| Question | Answer (both voices where run) |
|---|---|
| First frame of a fresh pane | the real height (`B4`: 257 Terminal / 284 Study at the first sample) |
| State writes · "Modifying state…" lines | 0 · 0 (one pane, a VStack of 20, a LazyVStack) |
| Lazy column at mount | 6 panes realized for a 700-pt viewport (today's road: 22) |
| Calls per pane | one pane in a fixed-width frame: 21; a VStack of 20: 253 (≈ 12.6 a pane); a LazyVStack: 2 a pane; an `HStack` beside a 600-pt rail: 50; an `HStack` beside a flexible sibling: 75 |
| Proposals seen | the real width (every case); `0` and `∞` only in the flexible `HStack` (answered `nil` → the layout still settled right, 346 × 328 = the measure) |
| A width change (420 → 260) | the right height after ONE layout pass (`C2`: 260 × 416 = the measure at 260), 4 calls |
| A live pane grows by typing | the frame follows (`C1`: 284 → 460 at the first sample after `insertText`), with OR without `invalidateIntrinsicContentSize()` — SwiftUI re-asked 8 times unprompted (why it re-asks is NOT SHOWN — a READING: the text view invalidates its intrinsic size as its layout changes) |
| The AD-7 slab (a row taller than the pane) | no stretch (`C3`: 444 × 240 = the measure, beside a 600-pt rail) |

**Cost:** each call at an unchanged width is a warm measure (Part A: 0.002–0.05 ms after the first layout at that width); a call at a NEW width re-lays the take (0.02–1.2 ms per take at pane scale, Part A, under load 76–84) — and a probe that alternates widths would re-lay each time (TEXTKIT2 §3, VX-246: a width change returns fragments to `.none`). So the answer must be memoized per (width, text generation) — the same discipline as today's width gate — and SwiftUI's call counts on the REAL boards measured before the build commits to it (the window measures today's road only; the build's first piece measures D's counts on the real boards). P1/P3: bounded by realized panes; fewer realized panes at mount than today (MEASURED on the replica).
**What it keeps:** `PaneMeasurement` (the sizing answer calls it — still the one brain); `PaneTextAuthority` (liveness untouched); the canary's publish; the A47c render restore (byte-unchanged); the composer sink (deferred, coalesced, gated).
**What it changes, said plainly:** the A47/A47b convergence remedy. Today a stale frame is re-published through `@State` and, when the state cannot move it, pulled by the frame lever. Under D the frame is SwiftUI's answer: a stale answer is healed by asking SwiftUI to size again (`invalidateIntrinsicContentSize()` on the pane — whether that re-asks in a mounted app is the one fact to MEASURE first in the build, S-2), and the frame lever retires (it would fight SwiftUI's own sizing). The publish-door source walk (§3, item 6) loses its `height` binding.
**Risks against TEXTKIT2_NOTES:** (1) 18k's "first full measure can differ from the settled layout" — not seen at pane scale (36 of 36 equal), but the same-width divergence check must stay as the belt, re-wired to the re-ask; (2) the empty document's pre-layout 12-pt measure (§1.2) — D answers 24 there exactly as today, so the empty pane's 24 → 29/34 step remains unless the brain's empty fallback is fixed (a sub-option: the empty document's height from the font's line height, not from the pre-layout usage bounds — one change inside the one brain, MEASURED value to match: 29 / 34); (3) SwiftUI's call count is SwiftUI's, version-keyed — a `TK(macOS 27.0.1; pin: …)` fact with a pin that bounds the calls per realized pane on a mounted board; (4) the sizing runs INSIDE SwiftUI's layout pass and writes the text view's frame width there — legal AppKit (the rig did it in every run without a layout-recursion warning) but a new kind of write in that pass; the pane must never write SwiftUI state from it.

### Not an option

A curtain (draw nothing until converged) or a delayed reveal — S-3 refuses it for landings and it hides the class instead of curing it; and making panes taller by default (a larger seed) — it trades short-then-grow for tall-then-shrink.

---

## 5. What the cure does to the neighbours (DRAFT — the numbers PENDING the window)

- **VX-787 (a re-ordered pair's remaining rebuild under the order toggle):** the cells that change rows are still re-made under every option but (c) — what changes under (d) is that a re-made cell is born at its right height, so the rebuild stops being visible as a re-lay. "Healed by VX-788 at the source" in the sense the ticket says: the re-make stays, the flicker goes. Numbers PENDING S5 (panes new, passes off, on this tree).
- **VX-791 (the boards' write during view update):** on the replica the fresh pane's install write is exactly one "Modifying state during view update" per fresh pane, and road D makes zero. The window counts the real component's per pane (S1) and a board suite's total (L2, `TakesCardHeightTests`) — if S1 reads one per pane and the board suite's count tracks its fresh panes, the seam's install write is the source and D removes it; any remainder is another writer, named then. PENDING.
- **VX-794 (margin grid's low first paint, ≤ 87 ms):** two parts measured separately in S3 — (i) the cards' panes standing off their height (the pane two-pass: D removes it), (ii) the board's measured-height store lagging the pane by a deferred turn (the sink: D does NOT remove it — the composer's copy stays deferred by contract). A-1170-4: numbers only, nothing built for it. PENDING.
- **VX-953 (unit 1's mechanism):** the glide was the cause and is fixed (A-1170-15); the fresh panes' growth is the backdrop the in-storm pocket spends against (F-1170-1). A right first height shrinks the content steps the landing hears at a mount (S2/S3's CONTENT lines say by how many); it does not touch the glide's rule or the landing's road.

## 6. The recommendation and its build plan (DRAFT — PROVISIONAL until the window's numbers)

**Recommended (PROVISIONAL): road (d) — the pane sizes itself through `sizeThatFits`, answered by the one brain, memoized per width and text generation; with (a)'s guard implicit (no publish at a non-positive width) and the empty-document fallback fixed inside the brain if S1 shows the 24-pt empty pane reaching the screen.** (b) and (c) are not needed for the class once D holds; (b) stays the fallback road if the build's first measurement finds SwiftUI's call counts on real boards unbounded.

**The build plan (TRACED; the pins' red-on-old readings PENDING the window, which measures today's road on the same stagings).**

*Files — one component (P-3), in this order:*
1. `Surface/PaneSurface.swift` alone for the cure:
   - `PaneSurfaceRepresentable` answers `sizeThatFits(_:nsView:context:)`: a finite positive proposed width → the coordinator's answer at that width (the frame width set if it differs, `PaneMeasurement.height`, floored); `nil` for a `nil`, zero or infinite width (MEASURED on the rig: the layout settles right). The answer is memoized per (width, text generation) — the generation bumps on every road that writes the pane's characters or base attributes (`textDidChange`, `adoptProjectionText`, `rebindIfTakeChanged`, the font/gap re-attribution) — so repeated proposals at one width cost a lookup and a probe at another width re-lays once.
   - `@State height`, `.frame(height:)` and the representable's `height` binding go; the publisher keeps its canary half and the composer's measured-height sink (still deferred, coalesced and gated — `theMeasuredHeightSeamNeverDeliversInsideALayoutPass` keeps its meaning).
   - The install `remeasure()` at a zero frame goes (no height is ever computed at a non-positive container width — (a)'s guard).
   - Every remaining height trigger (the width hook, a text adoption, a re-bind, the re-attribution, a live edit, the A47 divergence check and its occasions) becomes: drop the memo, `invalidateIntrinsicContentSize()` on the pane (ask SwiftUI to size again), and hand the composer its copy on the deferred turn. The A47b frame lever retires with the state it existed for (an equal-value `@State` write cannot move a frame — there is no `@State` left). **The one fact to MEASURE before that line is written (S-2):** that `invalidateIntrinsicContentSize()` makes SwiftUI re-ask a mounted representable in the app (the rig saw a live pane re-asked without it, cause not shown).
   - The floor: `24` becomes one line of the pane's own font plus the insets IF the window shows the empty pane committed at 24 and settling at 29 / 34 — the settled empty height, so no converged pane moves; a pane-local floor, never a change to `PaneMeasurement`'s fallback (the brain's two whole-post callers stay byte-unchanged).
   - The A47c render restore, the occasions' wiring, the canary, liveness, the find face, the undo history: byte-unchanged.
2. No host file changes (the nine hosts compose `PaneSurfaceView` exactly as today). `TakesBoardLayout`, the landing files and `PaneTextAuthority` untouched.

*Pins — red on old (each by a behavioural revert to today's seed road, its own product):*
- `aFreshPaneIsNeverCommittedAtAHeightComputedBeforeItHadWidth` — a bare pane (two wrapping paragraphs; both voices; read and live): every committed frame, from the first pass after the mount, within 3 pt of the settled height (today: 24 first — PENDING S1).
- `aBoardsFreshPanesAreCommittedAtTheirSettledHeights` — the Takes article (stack, fans open), margin grid's cards, Compare's cells: zero panes first committed off (today PENDING S2–S4).
- `aReorderedPairsRemadeCellsArriveAtTheirHeights` (VX-787) — the order toggle on a re-ordered pair: the re-made cells first committed at their settled heights (today PENDING S5).
- `aLazyColumnRealizesOnlyWhatItsViewportNeedsAtMount` — realized panes at the first pass ≤ the settled realized count plus one row (only if S2 shows the over-realization on the real article).
- `anEmptyPaneIsCommittedAtOneLineFromTheFirstPass` — only if S1 shows the 24 → 29 / 34 step on screen.
- The TK fact's pin: `sizeThatFits` calls per realized pane on a mounted Takes article and a margin-grid fan stay under a stated bound (the bound read from the build's own first measurement), tagged `TK(macOS 27.0.1; pin: …)` with its TEXTKIT2 §5 row.

*Pins that must pass unmodified:* the VX-756 landing family (`TakesArticleScrollTests`, `TakesLateRemeasureReaimTests`, `TakesExpansionMemoryTests`, `TakesSeededEntryLandingTests`), `TakesCardHeightTests`, `CompareToggleIdentityTests`, `PaneRenderRestoreClipTests`, `PaneLifecycleTests`, `PaneFindFaceTests`, `TakesBoardSoakTests`, the publisher's unit pins, and `TakePaneMeasureTests`' outcome pins. **Re-stated by the architect, never loosened (S-1):** `PaneSurfaceTests.everyPaneStateWriteLeavesThroughThePublishDoor` (its `bindings.count >= 2` premise loses `height`) and `TakePaneMeasureTests.aFrameTheStateCannotMoveIsHealedByTheFrameLever` (its premise — a `@State` that cannot move a frame — is removed by the cure); their claims (no state escapes the door; a stale frame heals) are re-pinned in the new form before the old form is retired.

*Walk rows (the acceptance walk, both voices):* enter Takes on a long note in stack and in margin grid with fans open — no row grows after its first paint (a frame burst at the mount); open a fan — the cards appear at their height; Compare's order toggle on a re-ordered pair — the moved cells appear at their height; Read ▸ edit, click a three-line block — it does not collapse to one line and regrow; ＋ new block — the empty line does not step; type a paragraph into a live pane — it grows line by line.

*Deliberately left:* roads (b) and (c); the read tier's own road and the full-document editors; the composer sink's one deferred turn (VX-794's part (ii) — a contract, not a defect); any other writer during view update the window finds (named, not chased).

## 7. What I did not verify

*(Written last.)*

---

## WINDOW PLAN (one window; normal host only; every leg RUNS the one prebuilt product, `test-without-building`; no build, no source edit, no revert inside the window)

1. **The product:** tree `4895af3ff` (`App`/`Sources` byte-identical to `aa94d18ba`, unit 2's staging edit included) + the probe file in the ignored scratchpad (sha256 `6992eb93…`), built headless into `App/Variorum/DerivedData/vx1170-u3` (xctestrun `Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`) (runner `probes/u3-build.zsh.txt`; `-disableAutomaticPackageResolution`; the lockfile checked). The probe is inert unless `TEST_RUNNER_VX788_PROBE=1`. No active-host leg is planned (a probe file in the product trips the active host's source-order pins — unit 1's P2).
2. **Preconditions at the GO:** zero Variorum instances by both strict forms, discriminated by path (the installed app's folder only ever written bracketed); `git status --porcelain` empty; `uptime` and every other `xcodebuild`; the `Variorum-*.ips` count; Problem Reporter not up.
3. **The command, each leg:** `probes/u3-leg.zsh.txt` (unit 2's runner, window folder `DerivedData/vx1170-u3-window/`), started in its own session (perl `POSIX::setsid`), polled for `<LEG>.done` in calls under three minutes; knobs through the environment as `TEST_RUNNER_…`; `Tools/assert-tests-ran` on a fresh bundle; red and probe logs copied to `~/dev/variorum/App/Variorum/DerivedData/vx1170-evidence/u3-<LEG>.log`.
4. **The legs, in this order:**

| Leg | TYPE array (count) · knobs · host | `--expect-at-least` | Predicted (before it runs) | Minutes | QUIET |
|---|---|---|---|---|---|
| **R0 — unit 2's proof leg (the rider, FIRST)** | `(TakesFindBoardTests)` (1) · `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=5` · normal | 12 | "━ Test run with 12 tests in 1 suite passed after ≈25 s with 1 known issue." — NOTHING failing; the one known issue the boundary's `ringHoldsIt` (QUESTIONS #157 (7)); `herClickAfterCommandFKeepsTheKeyboardWhereSheClicked()` passing on its reduced line in the inactive host (A-1170-18, `aa94d18ba`). If it fails it is recorded by name and the window carries on; its disposition is the orchestrator's | 1 | yes |
| **P1 — the probe** | `(ZZVX788Probe)` (1) · `TEST_RUNNER_VX788_PROBE=1` · normal | 3 | "✔ Test run with 3 tests in 1 suite passed" (14 cases: S1 ×2 voices · S2/S3 ×2 boards ×2 voices · S4/S5 ×2 voices; the probe asserts nothing — its reading is its `VX788|` lines and the `VX788MARK` markers). Predicted from the replica: S1 panes born at 24 and first committed off their height for the wrapping text, one "Modifying state…" per fresh pane, the empty pane at 24 then 29/34 (or stuck at 24); S2/S3 more panes realized at the first pass than at the end, content climbing for several hundred ms, margin grid's WRITES about one per card; S5 on the same-order pair 0 new panes, on the re-ordered pair some new panes first committed off | 2 | yes |
| **L2 — VX-791's count on one board suite** | `(TakesCardHeightTests)` (1) · none · normal | 17 | "✔ Test run with 17 tests in 1 suite passed"; the reading is the count of "Modifying state during view update" lines in its log (the suite's own doc recorded 44 in its era) | 1.5 | yes |

5. **Forced or reverted legs:** none.
6. **Minutes, honestly:** R0 ≈ 1, P1 ≈ 2 (14 mounts of 0.5–1.5 s each plus the host), L2 ≈ 1.5, checks and polling ≈ 3 → **about 8 minutes; ask 15, QUIET throughout** (P1's readings are per-pass timings; R0's reduced line is staging-sensitive).
7. **At the end:** zero instances by path; `git status --porcelain` empty; the new `.ips` count; Problem Reporter; `Tools/stage release --who vx-1170`; one result line per leg in the traps' form, every failing test named. After the window (no stage): the probe file deleted from the scratchpad, its text already kept; the product folder deleted once the note's numbers are recorded.

## THE WINDOW, READ (claim `vx-1170`, 16:23:00, the coordinator's GO at 16:22 for 25 minutes; the normal host; QUIET gathered — the first leg started once no compiler ran and the 1-minute load read 7.41)

Product `vx1170-u3` (tree `bf1cc762f`, app code = `aa94d18ba`, the probe inert unless named). Runner `probes/u3-leg.zsh.txt`, window folder `DerivedData/vx1170-u3-window/`; red and probe logs copied to `~/dev/variorum/App/Variorum/DerivedData/vx1170-evidence/u3-<LEG>.log`.

| Leg | Start → end (1-min load at start → end) | The run's own line | Executed / expected | Failing · known |
|---|---|---|---|---|
| R0 — unit 2's proof leg, `(TakesFindBoardTests)` (1), `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=5` | 16:24:00 → 16:24:47 (7.41 → 4.74) | "✘ Test run with 12 tests in 1 suite failed after 25.428 seconds with 2 issues (including 1 known issue)." | 12 / ≥ 12 (passed 10, failed 1, expected failures 1; skipped 0) | **`herClickAfterCommandFKeepsTheKeyboardWhereSheClicked()` at `TakesFindBoardTests.swift:1051` — the REDUCED branch's second line: "the bar never took the keyboard back from her click — it is the find field's editor"** (so the host was inactive, the click did not land on block 38, and the reduced branch's first line, the mouse-down seen, passed) · the known issue `ringHoldsIt` only; the forced test and every other pin passed. Zero instances at both ends, zero `.ips`, no Problem Reporter, no restart |

**R0's reading (TRACED from the pin; the cause NOT SHOWN — the disposition is the orchestrator's):** the pin stages the forced order and opens the bar, but it does not require the bar's first request to MISROUTE before her click. Two roads end with the find field holding the keyboard in an inactive host where the posted click never lands: (i) the bar's one more ask ran over her mouse-down (the gate failing), or (ii) the first request landed on the field directly this time (no misroute to answer — the field held the keyboard from ⌘F, and the click, not delivered, moved nothing), which the reduced line reads as "taken back". This log cannot tell them apart (the pin prints no responder trail); the active host's R2 red and A1–A3 green (unit 2, F-1170-8) stand as they were.

| Leg | Start → end (load) | The run's own line | Executed / expected | Failing · known |
|---|---|---|---|---|
| P1 — the probe, `(ZZVX788Probe)` (1), `TEST_RUNNER_VX788_PROBE=1` | 16:25:06 → 16:25:44 (4.20 → 4.22) | "✔ Test run with 3 tests in 1 suite passed after 25.970 seconds." | 3 / ≥ 3 (28 cases; skipped 0) | none · none. 126 `VX788|` lines; 152 "Modifying state during view update", every one inside a case's markers. Host inactive (`NSApp.isActive=false`) |
| L2 — `(TakesCardHeightTests)` (1) | 16:25:54 → 16:26:17 (4.11 → 3.86) | "✔ Test run with 17 tests in 1 suite passed after 11.448 seconds." | 17 / ≥ 17 (skipped 0) | none · none. **48** "Modifying state during view update"; 0 "cycling between duplicate values"; 0 "tried to update multiple times per frame" |

Executed in all: 12 + 3 + 17 = **32 of 32**. Zero instances at every leg's start and end; zero `Variorum-*.ips`; no Problem Reporter (the runner's end-of-leg `pgrep -fl 'Problem Reporter'` matched my own shell's command text once, in P1's meta — a false match, checked with `pgrep -x`); no restart; `git status --porcelain` clean but for this note at the release (16:26:32). Logs kept: `~/dev/variorum/App/Variorum/DerivedData/vx1170-evidence/u3-R0.log` (red) and `u3-P1.log` (the probe's).

