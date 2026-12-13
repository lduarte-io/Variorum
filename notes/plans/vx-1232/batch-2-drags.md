# VX-1232 BATCH 2 — the book page's and the List's note drags (VX-1270 · VX-1228 · VX-1230), led by batch 1's two residuals (A-1232-10, A-1232-11)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 2 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done by this session (said first):** everything below is PENDING until its row says otherwise. No `xcodebuild` and no `swift build`/`swift test` until the orchestrator's message says batch 1's look is done (A-1232-12). No hosted run, no stage claim, no walk: the window and the live drag walk are the orchestrator's.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's KICKOFF, ROSTER rows, BINDING PRINCIPLES, ARCHITECT'S RULINGS, FENCE, TRAPS, BATCH 1 — THE WINDOW and this brief; batch 1's record; SessionResiliencyProtocol; SurfaceContracts "The Bookcase and books"; OperationContracts in full; the dec-5 sitting's THE LOOK 1/3/4/5 and R-1233-8/-13/-18; VX-1151's BATCH 5 and 5b) | DONE (docs); the code: IN PROGRESS |
| 1 | This record, LIVE STATUS first | DONE (this commit) |
| 1a | A tag-path heading keeps its identity under an insert above it (A-1232-10) — `Part of VX-1258` | NOT STARTED |
| 1b | A note collapsing to its card never draws that card blank (A-1232-11) — `Part of VX-1258` | CODE + PINS COMMITTED (this commit; written before any build — compile PENDING the builds, red/green PENDING the window). See "1b — A ROW BORN NEAR" below |
| 2 | VX-1270 — the drag's stutter: measured first, then fixed with a red-on-old pin | NOT STARTED |
| 3 | VX-1228 — the chapter heading's line under the chapter's name for a NOTE in flight | NOT STARTED |
| 4 | VX-1230 — List takes the drop among a lane's notes through the one move road | NOT STARTED |
| 5 | Headless builds — fixed `DerivedData/vx1232-b2`, old `DerivedData/vx1232-b2-old` | NOT STARTED — waits for the orchestrator's word (A-1232-12) |
| 6 | The WINDOW PLAN and the walk checklist, then READY | NOT STARTED |

No revert is in flight in this worktree.

## 1b — A ROW BORN NEAR (A-1232-11)

**The mechanism (batch 1's F6 and its record, not re-measured here):** a note collapsing from open to its card changes form, so its row is a NEW `OutlineRunRow`; every new run row started `near = false` and drew its manifest-height `Color.clear` until its first geometry report's `DispatchQueue.main.async { near = true }` had run and a later body drew it — the card blank in the first sampled frame after the collapse, 8 reps of 8 on both of batch 1's trees.

**The fix as built** (`BookView.swift` only):
- `OutlineRunRow` gains an explicit `init(…, bornNear:, …)`: `_near = State(initialValue: bornNear)`. A `@State` keeps the value a view is born with and drops every later initializer's, so only the first install reads it; every later change is still the row's own reports through `NearBand.decide` and the hop (unchanged).
- `BookView.runRowBornNear(_:)`: the page's last reported top and height for the anchor (`landingBox.page.tops` / `.heights` — fed by every row's report in `outlineAnchorMoved`, emptied by `forgetViewedPair` when the Outline leaves) through `NearBand.distance` and `NearBand.decide(…, near: false, …)` — the one rule. No known place ⇒ born far, as every row was.
- `smallRow` passes `bornNear: runRowBornNear(row.id)` at all five `OutlineRunRow` sites.

**Checked against batch 1's list (its FOR THE ORCHESTRATOR 1b):**
- *The face oracle:* a born-near row's first body records `real: true` and draws `content()` in the same body — no lie.
- *Height learning:* `if near { learnOutlineRowHeight }` in the geometry action — a born-near row's first report is of its real content, so the manifest learns the card's true height, never the placeholder's.
- *The `near` decision:* unchanged — only the initial value moved; a born-near row whose first report says far flips through the same hysteresis (far only beyond 3 × the margin).
- *The known place:* for a collapsing note it is the OPEN row's last report (`page-<id>`, the same anchor); the open row's top is the card's top, and its taller height only widens the overlap test, so the card is born near exactly when the open note stood in the band.
- *A first mount:* `landingBox.page` is empty (a fresh `BookView`, a second pane, or a return after `forgetViewedPair`), so every row is born far — the mount realizes only what its own reports find near (P3). Pinned as a guard: `BookOutlineCostTests.aFirstMountDrawsOnlyTheRowsNearThePage` (green on both trees by construction).
- *A stale place:* a row that left the column and came back (a note removed and re-added) is born by its last place; its first report corrects through the hop — at worst one row draws real content for one turn.
- *`@State` initial values:* passed through `init`, no `onAppear`.

**The pins:**
- `OutlineCollapseFaceTests.aNoteCollapsingToItsCardNeverDrawsItsPlaceholder` (`LanePlusLandingTests.swift`, the flash guard's sampler and rig): a flat book of twelve; note 1 opened and settled (40 turns), then collapsed, sampled at the guard's run-loop order; eight reps in one mount. Claim: no sampled frame shows the card, standing on the page, as its placeholder. Non-vacuity per rep: the card's row was made anew (`BookOutlineRowMakes`), frames were sampled, the last frame shows the card drawn and shorter than the open note. Prints `A-1232-11 COLLAPSE:`. **Predicted RED on the old tree** (8 of 8 reps, the probe's measurement), GREEN on the fixed.
- `BookOutlineCostTests.aFirstMountDrawsOnlyTheRowsNearThePage` — the guard: at the 400-row cap, every row drawn real stands inside the band and every row past it is a placeholder; prints `FIRST MOUNT FACES:`. Green on both trees.

**The one-line reverse:** the old tree reverses this commit's `BookView.swift` hunks (`git show <1b> -- App/Variorum/Variorum/Features/BookView/BookView.swift | git apply -R`).
