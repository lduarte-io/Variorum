# VX-1170 UNIT 3 — the fresh pane's first measure: the design note (VX-788; no product code)

**NOT DONE (first line, kept current):** nothing of the note's seven sections is left open; NOT done in this unit: the app's natural display cycle was not measured (the harness drives layout itself), the empty pane's committed height was not read, six hosts and four instances were not staged (§7), and road (e) — the recommendation — is measured on the replica only. NOTE READY for the cold read and the architect's ruling.

The brief is `notes/plans/vx-1170-takes-compare-follow-ups.md`, UNIT 3 BRIEF (sections 1–7). S-1…S-5, A-1170-3, A-1170-4 and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run or log) · **TRACED** (code or history, read by me) · **READING** (not yet shown) · **PENDING** (a window owes it). This unit writes NO product code; the note is what the cold reader and the architect rule on before any seam line is written.

**Runs I started that are still alive:** none. The first product build (`u3-build.zsh`, 15:39 → 15:43) FAILED on the probe file alone ("cannot find 'ZZ788Probe' in scope" — a misspelt type name; the product's own targets compiled; its log kept beside the product as `build-1-failed.log`); the probe was fixed in place (the type name, and its sampling calls' `act:` closures labelled so Swift's forward-scan cannot bind them to an optional closure parameter). **The rebuild after the QUIET lift: TEST BUILD SUCCEEDED** (incremental, the same folder `App/Variorum/DerivedData/vx1170-u3`, 16:06:54 → 16:13:16, load 2.2 at the start, 122.7 at the end with other efforts' builds; tree `4895af3ff` — its `App`/`Sources` byte-identical to unit 2's last product commit `aa94d18ba`; the probe sha256 `6992eb93…`, equal to its kept text; no warning in the probe file; porcelain empty before and after; 3.3 GB). **Reverts in flight:** none (none is planned — no product code). **Probes in the tree:** none — the window's probe (`App/Variorum/VariorumTests/scratchpad/ZZVX788FirstMeasureProbeTests.swift`) deleted after the window; its text kept as `probes/ZZVX788FirstMeasureProbeTests.swift.txt`, its readings as `probes/u3-P1-lines.txt`. **The bare rig** is a standalone `swiftc` program, never in any build of the app: it lives in the session's scratch folder, its text kept as `probes/ZZVX788BareRig.swift.txt`, its output as `probes/u3-rig-out/` (a deviation from "probes only under the ignored test scratchpad", said plainly: every file under `VariorumTests/` compiles into the hosted target, and a top-level program there would break that build).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| R | Required reading: CLAUDE.md and its canon; the plan whole; units 1 and 2's records whole; `SessionResiliencyProtocol`; TEXTKIT2_NOTES in full; VX-770's FOR A LATER READER and BATCH 4 RECORD (VX-757, R-B4-1, R-B4-2); the 13b plan's PaneSurface / PaneMeasurement / delivery-law passages (Stage 1a's move table, the starved-host sweep, N14, N27); SurfaceContracts "The note" | DONE (`74cf1983b`) |
| C | The code: `Surface/PaneSurface.swift` whole; `ProseGutter`; the hosts' pane sites (Takes article cell, stack cards, fan cards, Compare cells and fan, Write's take panel, Canvas, the Blocks workbench, Read ▸ edit, the book Index); the margin grid's measured-height sink (`TakesBoardLayout`); the read tier's own road; the pins named in the brief | DONE |
| A | The bare rig, headless (Parts A, B, C) | DONE — run 15:33–15:35 (load 76–84, three other efforts building); output in `probes/u3-rig-out/` |
| 1 | §1 What happens | DONE — traced, the rig, and the window's mounted numbers (§1.4, §1.5) |
| 2 | §2 The sweep table | DONE — the staged cells MEASURED, the rest TRACED / READING |
| 3 | §3 What depends on today's behaviour | DONE |
| 4 | §4 The options | DONE — (a) (b) (d) (e) measured on the rig, (c) traced; (e) found after the window |
| W | The product build; the WINDOW PLAN; READY; the window | DONE — the first build failed on the probe alone (15:43), fixed; QUIET held 15:40–16:07; the rebuild SUCCEEDED 16:13; the window 16:23–16:26:32 (R0 red by the click pin's reduced line, P1 and L2 green; 32 of 32), read below; the probe file deleted and the product folder deleted after the note |
| 5 | §5 The neighbours (VX-787, VX-791, VX-794, VX-953) | DONE — MEASURED |
| 6 | §6 The recommendation and its build plan | DONE — road (e); road (d) held behind a named trigger |
| 7 | §7 What I did not verify | DONE |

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

### 1.3 Passes and writes, one pane and a board of N — the replica (MEASURED, rig Part B)

The replica is the component's measurement road and nothing else (the seed, the install write, the width-gated hook, the bounded heal with its frame lever, `.frame(height:)`), mounted the way `TakePaneMeasureTests` mounts a pane: an `NSHostingController` in a borderless window never ordered in, driven by `layoutSubtreeIfNeeded` and 16-ms pumps. Text: two paragraphs (60 + 40 words), width 400. Rows E are road (e) (§4): today's road with no publish before the pane has width.

| Run | State writes | Measures | "Modifying state…" | Pane layout passes | First frame SwiftUI assigned | Realized panes |
|---|---|---|---|---|---|---|
| one pane, today's road (both voices) | 3 | 3 | **1** | 4 | 400 × **24**, then 257 Terminal / 284 Study within the same driven layout | 1 |
| one pane, road (e) (both voices) | 2 | 2 | **0** | 4 | as today | 1 |
| a VStack of 20, today's road | 60 | 60 | **20** | 80 | 24, then real | 20 |
| a VStack of 20, road (e) | 40 | 40 | **0** | 80 | as today | 20 |
| a LazyVStack of 60 in a 700-pt ScrollView, today's road | 69 | 69 | **23** | 50 | 24 | 22 |
| the same, road (e) | 44 | 44 | **0** | 50 | as today | 22 |
| the same, road (d) | 0 | 12 | **0** | 12 | the real height | 6 |

On the replica the lazy column realized rows against the seed (22 panes where 6 fill 700 pt). **The real Takes article did not (§1.4):** 14 panes realized at the first committed pass and 14 at the end.

### 1.4 Mounted boards — the real component (MEASURED, window P1, `probes/u3-P1-lines.txt`; the normal host, inactive app, load about 4)

The real `PaneSurfaceView` and the real boards in titled windows ordered in, driven by the board suites' own turn (`layoutSubtreeIfNeeded`, `layoutIfNeeded`, `displayIfNeeded`, a 20-ms pump, a yield, a 20-ms sleep), sampled at every main run-loop pass after Core Animation's commit.

| Case (both voices unless named) | Panes | Committed first at the 24-pt seed | Committed first OFF their settled height (> 3 pt) | Ever off | Height steps per pane | Pane layout passes | "Modifying state…" in the case |
|---|---|---|---|---|---|---|---|
| S1 bare pane, two wrapping paragraphs / one short line / empty, READ | 1 each | 0 | 0 | 0 | 1 | 2 | **1** each |
| S1 the same, LIVE | 1 each | 0 | 0 | 0 | 1 | 2 | **2** each |
| S2 Takes stack, 40 blocks, every fan open | 14 | 0 | 0 | 0 | 1 | 2 | **14** |
| S3 Takes margin grid, the same note | 9 | 0 | 0 | 0 | 1 | 2 (22 over 9: the cards take one more same-width pass) | **9** |
| S4 Compare mount, same-order and re-ordered pairs | 16 | 0 | 0 | 0 | 1 | 2 | **16** |
| S5 order toggle, same-order pair (off, on) | 16 → 16 | — | — | 0 | — | — | **0**, 0 (no pane re-made) |
| S5 order toggle, re-ordered pair, off | 16, of which **6 re-made** | 0 | 0 | 0 | 1 | 2 | **6** |
| S5 order toggle, re-ordered pair, on | Terminal 12 (4 re-made) · Study 10 (3 re-made) | 0 | 0 | 0 | 1 | 2 | **6**, 6 |

- **No pane was ever committed at the seed or off its settled height, in any staging, in either voice.** Every pane's first committed frame was its final height; the two-pass of §1.2 completes inside the pass that makes the pane, before Core Animation commits. The 152 warnings of the run all fall inside the cases' markers, one per fresh READ pane and two per fresh LIVE pane; the re-ordered pair's "on" toggle shows 6 for 3–4 re-made panes (the 2–3 extra are kept panes rewriting their text in that update — a READING).
- **The content steps a board still takes after its first pass are not the panes':** the stack's article grew once, 5188 → 5325 pt (Terminal, +31 ms) and 5431 → 5626 (Study, +24 ms), with no pane changing height and no sink write — the lazy column's own estimate refining (TEXTKIT2 §5's `reaimWhereTheColumnReEstimated` row); margin grid's grew once, **6702 → 7508 pt (+806, +26 ms) and 6730 → 7612 (+882, +33 ms), exactly when the board's measured-height store took its 4 writes** — the composer sink's one deferred turn, with every card's pane already at its height.
- **NOT SHOWN:** the empty pane's height. It held one height for its whole sampling (no step), but the probe printed heights only for panes that moved, so whether that height is the floor's 24 or the settled 29 / 34 of the rig (§1.2) is not read.

### 1.5 What VX-788's premise comes to, measured

The mechanism is exactly as traced — the seed, the zero-width install measure (a garbage no-wrap value), the real height from the width hook, a `@State` write during the view update per fresh pane — and **none of it reached a committed frame in any staging measured** (the harness, both voices, every board). The real-app evidence agrees at its grain: VX-770's W15 walk of the Compare toggles on the re-ordered pair, in the Debug app at about 13 frames a second, saw each change "land in ONE frame … nothing re-grows" (`notes/plans/fixes/vx-770-takes-compare-window.md`, W15). What is measured real is **the write during view update** (one per fresh read pane, two per live, SwiftUI's "undefined behavior" — VX-791's source on these boards) and **the garbage install value** (computed, published and superseded within the pass — the delivery law's "state computed before layout exists", a latent hazard the coalescing hides). Whether the app's natural display cycle (not the harness's driven layout) ever commits a seed frame is NOT SHOWN by either instrument (§7).

---

## 2. The sweep table — instance × host (the delivery law's closing form)

Every place a `PaneSurfaceView` is made fresh. "Fresh" = `makeNSView` runs (the seed, the zero-width install publish, the width hook's real height, §1.2). TRACED unless marked.

| # | Instance | Hosts | Fresh? | Seen today (and why) |
|---|---|---|---|---|
| 1 | A note's board mounts (entering Takes / Compare / Lenses, a mode switch back, a window opening the note) | Takes (keyed `.id("takes-\(postID)")`), Compare, Lenses, Write's take panel, Canvas | every realized pane | **no wrong-height commit** (MEASURED: S2, S3, S4 — 0 of 39 panes off at any pass); one warning per pane; the board's later content steps are the lazy column's estimate (stack) and the composer sink's deferred turn (margin grid), not the panes |
| 2 | A row realized by a lazy column (mount, scroll, a landing's reveal) | the Takes article's `LazyVStack`; Lenses columns | the row's pane(s) | at mount: no wrong commit, no over-realization (MEASURED, S2: 14 realized from the first pass); a row realized by SCROLLING was not staged (the harness cannot scroll a bound `ScrollPosition` — TEXTKIT2 §3's harness fact) — READING: the same single-pass road |
| 3 | A fan opening | stack cards, carousel / slot split / margin grid cards, Compare's bloomed fan | one pane per card | the panes: no wrong commit at mount (S2/S3 open every fan before mounting); a fan opened on a MOUNTED board was not staged — READING: the same road; in margin grid the card's WRAPPER takes the store's late height one turn later (MEASURED as S3's content step) |
| 4 | A margin-grid / carousel page step (◀ ▶) | the rail renders the visible page only | the new page's cards | not staged — READING as 3 |
| 5 | Compare's re-keyed cells (a toggle on a re-ordered pair — VX-787, R-B4-1) | Compare | the cells that change rows | MEASURED (S5): 6 re-made on "off", 3–4 on "on"; every one committed at its height; VX-770's W15 saw nothing re-grow in the app |
| 6 | A block goes live in Read ▸ edit or the book Index (resting `Text` → a FRESH live pane) | `ReadEditPane`, `BookIndexView` | every going-live | the component in that shape (S1, LIVE) commits no wrong height; the two hosts themselves were not staged |
| 7 | Write's take panel opening, a take added there | `WriteTakesPanel` | each card | not staged — READING as 1 |
| 8 | A Canvas card mounting | `CanvasView` (a pane inside a `ScrollView` inside a fixed card) | one per card | contained by construction: nothing outside the card can move |
| 9 | The Blocks workbench's detail pane (first open) | `BlocksWorkbenchView` | once; later selections re-bind (VX-248) | not staged |
| — | NOT fresh, the same publish road: a kept pane whose TEXT changes (an outside write a read pane adopts, a re-bind, a voice or gap switch) | every host | no | `updateNSView` → `remeasure()` writes `@State` inside the update — the S5 "on" toggle's extra warnings are this road (READING) |
| — | NOT fresh: a width change of a kept pane | every host | no | the width hook re-measures inside layout; not staged in the window |
| — | Out of this seam: the read tier (`ReadPostView`'s own representable) and the full-document editors | Read's calm page, the book view, the inline editor, Write | — | their own roads (a model-held `contentHeight`, VX-82's showing announce, the settle net) |

---

## 3. What depends on today's behaviour (TRACED)

Every consumer of the seed or of the late height, and what each option of §4 does to it.

1. **The landing's re-aim road** (`reaimWhereTheColumnReEstimated`, `landingTargetJustMoved`, the 24-aim pocket, `LandingAuthority`'s quiet look). It hears content-height changes and her row's own moved frames. MEASURED (§1.4): at a mount no pane changes height after its first commit, so the panes give the landing no re-estimates to chase; the steps it does hear come from the lazy column's estimate and the margin grid's sink. Road (e) changes nothing the landing can see; road (d) would change nothing it can see either (the commits are already right). S-3 is untouched by both.
2. **The publisher's equality gates and heal** (`PanePublisher`) and the composer sink (`deliverMeasuredHeight`, `noteMeasuredTextHeight`). Road (e) removes the publish made at a non-positive width — the install's and the liveness occasion's at make (§4 e) — so the sink's first value is always a real one; the heal, the gates and the deferral are unchanged. Road (d) would retire the height half of the publisher and change the A47 divergence remedy (§4 d).
3. **The overlay/sink delivery law.** The install measure is state computed before layout exists; today it is harmless only because the width hook's publish follows in the same pass and the sink coalesces to the last value. Road (e) removes the garbage value at its source instead of relying on the coalescing.
4. **The margin grid's reserve and rows** (`TakesBoardLayout`): read the measured-text store, `nil` = the 110-pt sticky. Unchanged by every option; the store's one deferred turn is the composer contract (`theMeasuredHeightSeamNeverDeliversInsideALayoutPass`) and is what S3's content step measures.
5. **`.frame(height:)` and AD-7.** Kept by (e); removed by (d) (the rig shows the sized representable does not stretch either, Part C `C3`).
6. **The A47 / A47b / A47c guard machinery** (the same-width divergence check, the occasions, the frame lever, the occasion-gated render restore). **Byte-unchanged under road (e)** — with one exception named exactly: the occasion that a read→live transition fires INSIDE `makeNSView` (before the pane has width) measures nothing and publishes nothing under (e)'s guard, as there is nothing to converge yet; every later occasion runs as today. Under road (d) the remedy itself changes (§4 d).
7. **The pins that read the two-pass or a height sequence** (to be re-read by the build, none loosened — S-1). Under road (e): `PaneSurfaceTests`' publish-door source walk (`everyPaneStateWriteLeavesThroughThePublishDoor` and its guard) and the publisher's unit pins (injected scheduler, no SwiftUI) are untouched — the guard lives in the coordinator, not the publisher; `TakePaneMeasureTests`' outcome pins, `TakesCardHeightTests`, `CompareToggleIdentityTests`, `PaneRenderRestoreClipTests`, `PaneLifecycleTests`, `PaneFindFaceTests`, the board soak and the VX-756 landing family must pass unmodified. Under road (d) two pins lose their premise (`everyPaneStateWriteLeavesThroughThePublishDoor`'s `bindings.count >= 2`; `aFrameTheStateCannotMoveIsHealedByTheFrameLever`) and would need the architect's re-statement.

---

## 4. The options — mechanism, cost and risks against TEXTKIT2_NOTES

Every option keeps `PaneMeasurement` the one measurement brain and `PaneTextAuthority` the one liveness authority unless said; every measure stays whole-take, pane-scale by construction (the brain's own P1 argument); none forces layout from a mid-document location on a whole-post surface (TEXTKIT2 §3, VX-246) — a pane's document is one take.

### (a) The host hands the pane its width before the first measure
MEASURED on the replica (`B2`): the install write becomes right, and SwiftUI still assigns the first frame at the seed — a `@State` write made in `makeNSView` lands on the next update. A width parameter through nine hosts, some of which know their width only from layout. **Not recommended**: it fixes the value, not when it lands, and the window shows nothing wrong lands anyway. Its useful core is (e).

### (b) A pane is born at its last real height (a session memory)
MEASURED on the replica (`B3`): with the right seed the first frame SwiftUI assigns is right. Covers re-made panes with unchanged take, text and width; not first showings. A second height authority beside the brain's answer (a cache that can be stale). **Not recommended**: the window shows no wrong height committed for it to prevent.

### (c) Panes survive re-keying (VX-757's road extended)
A Compare-only re-layout (cells keyed by column and block at one level, placed by a custom `Layout`). **Not recommended**: S5 measured the re-made cells committed at their heights, and W15 saw nothing in the app.

### (d) The representable sizes itself — `sizeThatFits(_:nsView:context:)`
MEASURED on the replica (Parts B, C): no seed, no state write, no warning; the right first frame; one-layout width changes; live growth followed; no AD-7 stretch; 0 / ∞ probes answered `nil` settle right. Costs and risks: SwiftUI calls it many times (21 for a lone pane; ≈ 12.6 a pane in a VStack; 50–75 in an `HStack`; 2 in a `LazyVStack`) — memoization per (width, text generation) is mandatory and the counts on real boards are unmeasured; the A47 divergence remedy changes (re-ask SwiftUI with `invalidateIntrinsicContentSize()` — unmeasured in a mounted app — and the frame lever retires); two pins lose their premise. **Held, not recommended now**: it is the deeper cure if a seed frame is ever seen committed in the app's natural cycle (the trigger in §6); today it would rebuild the component's convergence machinery to fix a frame no instrument has seen.

### (e) NEW — no height before width (found by this note)
**Mechanism (TRACED):** the coordinator publishes no height, and runs no divergence measure, while the pane has no width (`bounds.width` 0 — the install in `makeNSView`, and the convergence occasion a read→live transition fires there). The seed stays as SwiftUI's placeholder for the one layout it is never committed in (MEASURED, §1.4); the width hook's first measure — the real height, in one measure (§1.2 step 5) — is the pane's first publish, exactly as today's second publish is. **MEASURED on the replica (Part E, both voices):** zero "Modifying state during view update" (today: one per pane), one state write and one measure fewer per pane, the same frames at every sample. **What it removes:** VX-791's per-pane write during view update (the window: 152 of 152 such lines in the probe were fresh panes' — one per read pane, two per live), and the garbage no-wrap value at its source. **What it keeps:** everything else — the seed, `.frame(height:)`, the width hook, the publisher, the heal and its lever, the sink and its deferral, the A47 occasions after make, the A47c restore, liveness, the find face, the undo history. **Risks:** a pane that is never laid out keeps the 24-pt placeholder instead of a no-wrap height (it is never on screen); a live pane born before its window keeps `claimsKeyboardOnAttach` (untouched); a pin that reads the install publish's value — none found (`aFreshPanesMeasurementIsUnchangedByRow16sFix` measures after layout).

### Not an option
A curtain or a delayed reveal (S-3), or a taller seed (tall-then-shrink).

---

## 5. What the cure does to the neighbours (MEASURED where the window reached)

- **VX-787 (a re-ordered pair's remaining rebuild under the order toggle):** MEASURED this tree — the toggle re-makes 6 cells (off) and 3–4 (on) on an 8-block re-ordered pair, and every re-made cell is committed at its settled height from its first pass, in both voices; VX-770's W15 walk in the app saw the change land in one frame with nothing re-growing. The re-make itself is inherent (R-B4-1) and costs each re-made cell its make, 2 layout passes and (under (e)) 2 measures — bounded by the moved cells. **Nothing visible to heal**; the ticket's own words ("healed by VX-788 at the source") meet a source that commits nothing wrong. The orchestrator's call: close on this evidence, or keep it for a walk at a finer frame rate.
- **VX-791 (the boards' write during view update):** MEASURED — on the boards staged, the per-pane install write IS the warning: 152 of 152 lines inside the probe's cases, one per fresh read pane and two per fresh live pane; `TakesCardHeightTests` alone logs **48**. Road (e) removes them (replica: 0); unit 4 counts `TakesCardHeightTests` before (48) and after on the same suite, and names any remainder as another writer (the kept-pane `updateNSView` publish road of §2 is the one candidate the window shows — S5's 2–3 extra).
- **VX-794 (margin grid's low first paint, ≤ 87 ms; A-1170-4 — numbers only, nothing built):** MEASURED at a margin-grid mount — no card pane ever stood off its height; the article's content grew **+806 pt (Terminal, 26 ms after the first pass) / +882 pt (Study, 33 ms)** in one step, exactly when the board's measured-height store took its 4 writes. That step is the composer sink's one deferred turn (by contract), not the pane: **no option of §4 moves it**, (e) included. If her taste call ever wants it gone, the lever is the sink's deferral or the 110-pt sticky estimate the reserve starts from — `TakesBoardLayout`, not the pane.
- **VX-953 (unit 1's mechanism):** the glide, fixed (A-1170-15). The fresh panes contribute no content steps after their first commit (§1.4), so they were not part of the pocket's spending at a mount; nothing here touches the glide's rule or the landing's road.

## 6. The recommendation and its build plan

**Recommended: road (e) — no height before width.** One guard in the pane component's coordinator, measured to remove the one real defect the class shows (a SwiftUI state write during every fresh pane's view update, VX-791's source on these boards) and the garbage no-wrap value, while leaving every frame, the convergence machinery and every pin's premise as they are. **Not recommended now: road (d)**, held as the deeper cure behind a named trigger — a committed seed frame seen in the APP's natural display cycle (a walk at 60 fps or better, unit 4's walk row below); the harness and VX-770's 13-fps walk have not seen one, and (d) rebuilds the A47 convergence road and two pins' premises for it.

**The build plan (unit 4).**
*Files — one component (P-3):* `Surface/PaneSurface.swift` only. In `PaneSurfaceRepresentable.Coordinator`: `remeasure()` and `reconvergeIfDiverged(restoreRender:)` do nothing (no measure, no publish, no render restore) while the pane has no width (`view.bounds.width <= 0`); the comment says why (the install measure at a non-positive container width is the no-wrap height — the `TK(macOS 27.0.1; pin: …)` fact below — and a `@State` write in `makeNSView` lands only on the next update). Plus a DEBUG observation seam on `PaneTextView` (the `occasionsFired` precedent): how many heights were published, and the prose column's width at the first one. No host file, no `PanePublisher` change, no landing file, no `PaneTextAuthority` change.

*The TK fact and its row (S-2):* "a `PaneTextView` made at a zero frame measures every paragraph as one unwrapped line (container width −12)" — MEASURED on the bare rig (Part A, 36 of 36) — tagged `TK(macOS 27.0.1; pin: <the new suite>.<the zero-frame characterization>)`, a §5 row in TEXTKIT2_NOTES at the closeout (the orchestrator's), the pin a headless-in-host characterization that asserts the no-wrap value so a point release that changes it is seen.

*Pins (a new suite, `.leftWindowsLetGo`):*
- `aFreshPanePublishesNoHeightBeforeItHasWidth` — read and live panes, both voices: the first published height was measured at the real column width (the seam). **Red on old** (today: the install publish at width 0 — 1 for a read pane, 2 for a live one, MEASURED as warnings).
- `aFreshPanesFirstCommittedFrameIsItsHeight` — the §1.4 oracle as a pin (the pass sampler): S1's bare pane and the Takes stack mount commit no pane off its settled height. Green on old and new (the window) — a GUARD that (e) changes no frame, not a red-on-old pin; said so in its doc.
- The zero-frame characterization (the TK fact's pin).
- The empty pane: one pin that reads its committed height against the settled 29 / 34 (§1.2) — if it is 24 on today's tree that is a separate small defect (the brain's empty-document fallback before any viewport layout) for the architect, NOT built in unit 4 without a ruling.
*The revert:* the guard removed (its own product) — red by the first pin, green on the second.
*Must pass unmodified:* every suite named in §3 item 7, and `TakesCardHeightTests` with its view-update warnings counted before (48, this window) and after.
*Walk rows (the acceptance walk, both voices, the Debug app):* a screen recording at 60 fps or better of (i) entering Takes on a long note in stack and in margin grid with fans open, (ii) Compare's order toggle on a re-ordered pair, (iii) Read ▸ edit clicking a three-line block, (iv) ＋ new block — each read frame by frame for any row standing short then growing (the trigger for road (d)); and the console's "Modifying state during view update" count over the same walk, before and after.
*Deliberately left:* roads (a), (b), (c), (d); VX-794 (the sink's deferral and the 110-pt start — a contract and her taste call); the lazy column's own estimate refinement (stack's +137 / +195); the read tier's and the editors' own roads; the kept-pane `updateNSView` publish road (a write during update of its own — named for VX-791's after-count, not changed by (e)).

## 7. What I did not verify

- **The app's natural display cycle.** Every mounted measurement drove layout the board suites' way (`layoutSubtreeIfNeeded` and friends inside each turn); whether the app's own CA-driven cycle ever commits the seed frame — the flicker as she would see it — is not measured here. VX-770's W15 walk is the only app evidence (13 fps, Compare only).
- **The empty pane's committed height** (§1.4): one height throughout, its value not printed.
- **Hosts and instances not staged:** Lenses, Write's take panel, Canvas, the Blocks workbench, Read ▸ edit and the book Index as hosts (the component was staged LIVE in S1 only), a row realized by scrolling, a fan opened on a mounted board, a rail page step, a width change of a kept pane.
- **Road (d)'s behaviour on real boards** (call counts, the re-ask by `invalidateIntrinsicContentSize()` in a mounted app): replica only.
- **Road (e) on the real component:** replica only (Part E); its build's first pin measures it.
- **The 2–3 extra warnings on the re-ordered pair's "on" toggle:** attributed to kept panes rewriting their text (a READING).
- **R0's red** (unit 2's click pin's reduced line, alone in the normal host): recorded, not chased — which of its two roads ran is not shown.
- Rig timings were taken under load 76–84 (other efforts' builds); they bound cost, they are not benchmarks. Everything here is macOS 27.0.1 / Xcode 27.1.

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

