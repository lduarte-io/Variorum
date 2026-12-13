# VX-1232 BATCH 2 — the book page's and the List's note drags (VX-1270 · VX-1228 · VX-1230), led by batch 1's two residuals (A-1232-10, A-1232-11)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 2 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done by this session (said first):** everything below is PENDING until its row says otherwise. No `xcodebuild` and no `swift build`/`swift test` until the orchestrator's message says batch 1's look is done (A-1232-12). No hosted run, no stage claim, no walk: the window and the live drag walk are the orchestrator's.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading (CLAUDE.md and its canon; the plan's KICKOFF, ROSTER rows, BINDING PRINCIPLES, ARCHITECT'S RULINGS, FENCE, TRAPS, BATCH 1 — THE WINDOW and this brief; batch 1's record; SessionResiliencyProtocol; SurfaceContracts "The Bookcase and books"; OperationContracts in full; the dec-5 sitting's THE LOOK 1/3/4/5 and R-1233-8/-13/-18; VX-1151's BATCH 5 and 5b) | DONE (docs); the code: IN PROGRESS |
| 1 | This record, LIVE STATUS first | DONE (this commit) |
| 1a | A tag-path heading keeps its identity under an insert above it (A-1232-10) — `Part of VX-1258` | **STOP-AND-ASK — one line in `Features/Library/LibraryInfoPanel+Library.swift` (Wings' ground) needs dec11's word before it is written; nothing of 1a is written yet.** The design, the ask and the pins are below ("1a — THE TAG-PATH HEADING'S ID") |
| 1b | A note collapsing to its card never draws that card blank (A-1232-11) — `Part of VX-1258` | CODE + PINS COMMITTED (this commit; written before any build — compile PENDING the builds, red/green PENDING the window). See "1b — A ROW BORN NEAR" below |
| 2 | VX-1270 — the drag's stutter: measured first, then fixed with a red-on-old pin | INSTRUMENT COMMITTED (the live drop trace — this commit); the trace by reading below; the hosted timing probe and the fix NEXT, after 1c (the brief's order). Not built (QUIET) |
| 3 | VX-1228 — the chapter heading's line under the chapter's name for a NOTE in flight | CODE + PIN COMMITTED — part A `4d7132a4b` (the one mechanic and the oracle), part B this commit (the seat by what is in flight). Not built (A-1232-12); red/green PENDING the window. See "VX-1228" below |
| 4 | VX-1230 — List takes the drop among a lane's notes through the one move road | CODE + PINS COMMITTED — part A `a66eb6a4a` (the pins, the pure names), part B this commit (the rows' drop and the lit target). Not built (A-1232-12); red/green PENDING the window. See "VX-1230" below |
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

## VX-1228 — A CHAPTER HEADING'S LINE (R-1233-13)

**Where a note dropped on a chapter's heading lands today (traced by reading — kept, not changed):** every chapter heading's drop is `acceptDrop(items, chapter: .chapter(id), post: .chapter(id))` → `filePost` → `postDropOutcome` → `postDropPlan(.chapter(id))`: the note joins that chapter (`assignPostToSection`) and, in a hand-ordered book (`repositionsOnDrop` — the stored sort is manual and no look is on), lands at the TOP of its own pin-run there (`before:` the run's first note — the first slot for an unpinned note in a chapter without pinned notes, the first slot under the pinned group for an unpinned note where pinned notes lead, the pinned group's first slot for a pinned note). Under a stamp order the position is the order's, and a re-place inside the note's own chapter refuses with the road (`needsManualOrder`). **So the note does NOT land at the chapter's end** — the brief's conditional `P-1232-B2-1` (keep an end landing) does not arise; the line under the name is the exact slot in the common case. The two cases where it is approximate are recorded as PROVISIONAL `P-1232-B2-1` (re-cast, below).

**What each face does (the brief's check):**
- **The page** (`chapterHeader`): a NOTE target and a CHAPTER target in one view; its line was an overlay at the top of the heading's 28-pt reach — under the previous chapter's last card, for both kinds. Changed (below).
- **The navigator's chapter rows**: the same drop (`acceptDrop(…, .chapter(id), .chapter(id))`), a NOTE target and a CHAPTER target; its bar was a SIBLING row inserted above the chapter row while targeted (it pushed the row and everything under it down by 2 pt plus the group's spacing). Changed (below).
- **List's chapter headings**: no drop at all — in a book List's rows do not drag (`LaneDragSource` only on a laned gathering) and the headings carry no drop target (`laneTarget(nil)`). Nothing to change; a line for batch 4's inventory.
- The navigator's chapter END zone (`chapterDropAtEnd`, a CHAPTER-only target in practice) and the page's `bodyChapterEndZone`: unchanged.

**Part A (the one mechanic, the oracle — the seat unchanged):**
- `LaneDropTarget.LineSeat.beforeHeading` (new case; alignment `.top`, the target's top edge — R19's place).
- `BookStructureModel.inFlight` (`@ObservationIgnored`) — what a drag in this book carries, recorded where its payload is made: `postDragPayload` records `.post` (its payload unchanged byte for byte), the new `chapterDragPayload(_:)` records `.chapter`; `acceptDrop` clears it.
- `BookView.chapterHeadingDrop(_:state:face:)` — a chapter heading's drop through `LaneDropTarget` (the lane headings' one target: its lit line, its whole-frame hit area, its probe `LaneDropSite(name: <section id>, site: .chapter(id))`). The page's heading and the navigator's chapter row use it; both drags use `structure.chapterDragPayload`. Part A's seat is `.beforeHeading` for every kind: the page's line stands exactly where it stood; the navigator's bar becomes an overlay at the row's top edge (no longer a sibling that pushed the rows down while targeted — the same place, without the jump).

**The pin** (`ChapterDropLineTests.swift`, suite TYPE `ChapterDropLineTests`, hosted, `.serialized`): a hand-ordered book, chapters walk · garden · harbour, two notes each. Light a chapter heading the way a drag does (`LaneDropProbe.Region.targeted`, with the thing in flight recorded by its payload) and read its line (`LaneDropProbe.line`).
- `onThePageANotesLineStandsUnderTheChaptersName` — a walk note in flight over garden's and harbour's headings: the line's top within [foot − 0.5, foot + 1] of the heading target; then walk (a chapter) in flight: the line at the target's top (± 0.5) — the guard.
- `inTheNavigatorANotesLineStandsUnderTheChaptersName` — the same on the navigator's rows.
- `aNoteDroppedOnAChaptersHeadingJoinsItAtItsTop` — the guard on the landing the line points at: the heading's own drop act with a walk note → the note stands first in garden; `inFlight` cleared.
**Predicted:** on the old tree (part A without part B) the two face tests RED on every note claim (the line at the target's top, above the name), their chapter guards green, the landing test green; on the fixed tree all green.

**Part B (the fix):** `LaneDropTarget.LineSeat.chapterHeading(carrying:)` — a `.post` in flight ⇒ `.underName` (the line hangs from the heading's foot, just under the chapter's name: the note joins the chapter at its top); a `.chapter` in flight, or nothing recorded ⇒ `.beforeHeading` (where the chapter lands). `chapterHeadingDrop` passes `.chapterHeading(carrying: structure.inFlight)`. The docs of `LaneDropTarget` and `chapterHeadingDrop` say so. **The one-line reverse:** in `chapterHeadingDrop`, `line: .chapterHeading(carrying: structure.inFlight)` → `line: .beforeHeading` (the old tree reverses this commit's product files: `BookLanes.swift`, `BookView.swift`).

**PROVISIONAL `P-1232-B2-1` (re-cast — the brief's conditional did not arise; the note lands at the chapter's TOP):** built — (a) for a note in flight the line hangs just under the chapter's name on every chapter heading, which is the exact slot in a hand-ordered book unless pinned notes lead the chapter (an unpinned note lands under them) and, under a stamp order, says "into this chapter" (the order places the note). Others: (b) the line at the exact slot — under the chapter's pinned group when pinned notes lead it; under a stamp order no line at the slot (there is none to show) and only the heading lit; (c) under a stamp order, no line at all on a note's re-place inside its own chapter, since that drop refuses with the road (`needsManualOrder`) — the false-offer rule's strictest reading. For VX-1286 (her hands).

## VX-1230 — LIST TAKES THE DROP AMONG A LANE'S NOTES (R-1233-8)

**Before:** in a laned gathering List's rows DRAG (`LaneDragSource`) but only its headings (and an empty lane's section gap) RECEIVE; a note let go over a lane's rows dropped nothing (her look's step 3).

**Part A (the pins and the List's pure names — a pure addition the old tree keeps):** `BookListRows.rowLane(_:)` — a row's lane as the one dispatcher's site (`.chapter(BookLanes.key(i))`, or `.unfiled`) and the heading's key; `BookListRows.rowDropName(_:)` — a row's name in `LaneDropProbe` (`"row-" + id`), its drop region and its lit outline.

**The pins** (`ListLaneRowDropTests.swift`, suite TYPE `ListLaneRowDropTests`, hosted, `.serialized`): a laned week — lanes "starred" (a `.star` rule: the planner refuses every move into it, PROVISIONAL star-lane rule) · monday · tuesday; one starred note, two monday, two tuesday; List mode; a monday note in flight (its payload, the planner's lit set read).
- `aDropOnALanesRowMovesTheNoteIntoThatLane` — **RED ON OLD** at its first claim (no row stands as a target): a tuesday row's region exists, its site is tuesday's; its own drop act moves the monday note into tuesday — the store's tags `{week, tuesday}`, the heading's receipt "Moved to tuesday — added #tuesday, removed #monday.", exactly ONE new ⌥⌘Z entry labelled "Move to Lane", and the note then files under tuesday in the entries (the gathering's order places it).
- `aLanesRowsLightOnlyWhereTheMoveCanWork` — **RED ON OLD** at its first claim: hovering a tuesday row lights tuesday's heading line and BOTH tuesday rows' outline, nothing of monday's or the star lane's, and the light leaves with the hover; hovering a row of the note's OWN lane (monday) lights nothing; hovering the star lane's row lights nothing (the planner refuses); a drop on the note's own lane writes nothing, registers no ⌥⌘Z entry and says nothing.
- `aHoverPassingAlongALaneKeepsItLit` — the mechanism's guard (red on old only by the absent targets): the next row's arrival before the first row's departure leaves tuesday lit.

**Part B (the fix, `BookListView.swift` only):**
- `rowDropTarget(_:)` — every List row of a laned gathering is a drop target through `LaneDropTarget` (no line of its own: `lit: false`): its drop is `acceptDrop(items, chapter: .end, post: <the row's lane site>)` — exactly the lane heading's drop, so `moveNoteToLane`'s ask (a tag beyond the lanes' own), receipt and one ⌥⌘Z entry are the page's, and onto a row of its own lane it is the heading's quiet nothing (`quietIfThere`, nothing written, nothing registered). Its probe: `LaneDropSite(face: .list, name: "row-<id>", site: <lane site>)`. Off a laned gathering `enabled: false` — a book's List is untouched.
- `rowDropHover` (`@State`, the hovered row's id and its lane's key) — set by a row's hover, cleared only by THAT row's leaving, so passing along a lane never drops the light.
- The heading's `laneTarget` lights while its own hover OR a row of its lane is hovered, under the same `dropLights` (the planner's `.plan` only: never the note's own lane — `alreadyThere` — never a lane the planner refuses).
- `rowDropOutline(_:)` — while lit, every realized row of the hovered lane wears a 1-pt outline in the lit line's ink at half strength, the row pick's own shape and inset (`LibraryListRowPick`: radius 6, inset 6 × 1); it takes no hits; its frame is recorded under the row's name in `LaneDropProbe.line` (DEBUG). Cost ∝ the realized rows (the List's lazy column — P1).
- **What a drop among a CHAPTER's rows does in a book's List** (for batch 4's inventory): nothing — in a book List's rows neither drag nor take a drop, and the chapter headings take none.

**PROVISIONAL `P-1232-B2-2` — the lit target in List** (A-1232-5): built — (a) the lane's heading lights its line under the name (as on the page) AND the lane's rows on screen wear the quiet lit outline, so a lit target is under her eyes even when the heading has scrolled off a long lane. Others: (b) the heading's line only; (c) a line at the slot the gathering's order would give the note (a promise the order keeps only for a hand-made position, which a gathering has none of). For VX-1286 (her hands).

**The one-line reverse:** the old tree reverses this commit's `BookListView.swift` hunks (`git show <B> -- App/Variorum/Variorum/Features/BookView/BookListView.swift | git apply -R`) — the rows take no drop, the pins red at their first claims.

## 1a — THE TAG-PATH HEADING'S ID (A-1232-10) — DESIGNED, NOT WRITTEN: ONE LINE ASKED OF dec11

**The trace (batch 1's, confirmed by reading):** `BookOutlineRows.Row.tagHeading(path:ordinal:)`'s id is `"path-\(ordinal)"`, `ordinal` the index of its first note in `rows(flat:)`'s entries, so any insert, removal or move above a heading gives it a new id — a new `OutlineRunRow` that draws its placeholder until its first report's hop.

**Why it needs a line outside the fence.** The Library's info panel composes the SAME rows (`LibraryPreview.book` → `BookOutlineRows.rows(flat:)`) and spells its own ids from the payload: `case .tagHeading(let path, let ordinal): result.append(.heading(id: "path-\(ordinal)", name: path))` (`Features/Library/LibraryInfoPanel+Library.swift`, the `outline(rows:)` switch). The architect's id — the n-th heading of that path — needs the occurrence n in the payload; a third associated value makes that two-element pattern a compile error, and re-using `ordinal` for n would make the Library's ids collide across paths (`heading-path-0` twice — two paths' first headings). No spelling of the Outline's id that is stable can be derived from `(path, first-note index)` alone. **The ask (the only line):** in that switch, `case .tagHeading(let path, let ordinal):` → `case .tagHeading(let path, let ordinal, _):` — a compile accommodation; the Library's ids stay byte-identical (`ordinal` keeps its meaning, the first note's index). Wings' branch does not touch the file today (`git diff --name-only origin/main...origin/vx-1086-wings` holds no `LibraryInfoPanel` path, checked at this commit). If dec11 says no, the alternative is not clean: a payload type whose `description` mimics today's ordinal — I would return with that rather than build it.

**The design once the line is answered (nothing of it written yet):**
- `case tagHeading(path: String, ordinal: Int, occurrence: Int)` — `ordinal` unchanged (the first note's index; the Library's spelling reads it); `occurrence` = how many headings of the same path stand above it in the page's order (0 for the first).
- `Row.id` for a tag-path heading = `"path-\(occurrence)-\(path)"` — injective (the occurrence's digits end at the first `-` after `path-`), and no other Outline anchor starts `path-` (`chapter-…`, `page-…`, `unfiled`, the lanes' `chapter-lane-…`).
- `rows(flat:)` counts each path's headings as it lays them.
- Pattern sites, each by position: `BookOutlineRows.namedTag`, `BookView.smallRow`, `BookListRows.groups` (in my fence) and the asked Library line. No reader of the id's spelling outside the rows themselves except the tests below and the Library (its own spelling, untouched).
- Tests whose literals change with the spelling (kept mechanism): `BookOutlineRowsTests.flatRowsHeadAtEveryTagPathChange` (`["path-0-life", "page-a", "page-b", "page-c", "path-1-life", "page-d"]` — still distinct when a path recurs), `BookOutlineViewedTests.aFlatBookNamesNotesAndNoChapters` and its `adoptedPair(anchor:)` line (`path-0-life`, `path-0-work`), `VX1134TagNameInkTests` (the constructor gains `occurrence: 0`).

**The pins (to write with it):**
- Pure, `BookOutlineRowsTests`: a tag-path heading's id is unchanged by a note inserted above it — a note joining the top group, a note of another path at the top (its own heading new; the others' ids unchanged) — RED on old (`path-2` → `path-3`).
- Mounted, `BookOutlineCostTests` or a new suite beside `OutlineCollapseFaceTests`: a gathering grouped by a tag root (`week` with children `week/monday`, `week/tuesday`; sort newest first, so a new note stands at the top): the gathering's mint (`newPostInGathering` → `arrive`, the general door's road) and a note arriving through the observation, above the headings — `BookOutlineRowMakes` counts no tag-path heading re-made (RED on old: every heading below the insert); and the flash guard's sampler shows no blank frame for the mint.

## VX-1270 — THE DRAG BACK (measured first)

**The live "before"** (the plan's "BATCH 1 — THE LOOK, READ", L6 · L6b; the driver's `batch-1-look.md`): the move itself lands about 70 ms after a drop; every FIRST drag of a just-dropped card back to its old lane never became a drag (no drag image, no line — 4 of 4, take 2's three trips and L6b's one), and the identical second gesture then worked; every drag THERE (from a card that had just come back by a retry) worked first time. Outside the recordings, the dry run's first drag back DID move (04:20:35) — so it is frequent, not certain. Her words fit it: "it takes a second for it to slot into its new home."

**What the trace must tell apart** (each a road a first mouse-down on the just-dropped card could take): (a) the drag never begins — no payload is made (SwiftUI never started a drag session from the card); (b) a drag begins but no target hears it (no `hover … on`); (c) targets hear it but no drop is delivered, or a drop answers false; (d) the dispatcher's road is a quiet nothing (`already there` — the drop read as the note's own lane). The look's frames (no drag image) point at (a), a READING until the trace says so.

**The instrument — `LaneDropTrace` (`Features/BookView/LaneDropTrace.swift`, DEBUG only, and only in a process launched with `VARIORUM_TRACE_DROPS=1`; the `PageMoveTrace` precedent; Release compiles none of it):** to the unified log, subsystem `io.lduarte.Variorum`, category `drops` — `mouse down|up at x,y` (a local event monitor, started when a book's structure model is made), `payload post:<id>` / `payload chapter:<id>` (a drag's payload made — the drag beginning), `begin <id> fresh|kept` (the lane move's flight record), `lit <id> [lane-…]` / `lit <id> dropped (stale)` (the planner's lit set landing), `hover <face>/<name> on|off` and `drop <face>/<name> <payload> → <answer>` for every lane and chapter heading, room and List row (`LaneDropTarget`), every Outline card (`bookDropRow`) and navigator note row, `dispatch <payload> onto <site>` (`acceptDrop`), `move <id> → <lane>: moved|already there|asks|refused`, `end drag <id>`, `entries n=<count>` (each delivery). Content-free: short ids, lane keys, face names, points. Read with `log show --last 5m --info --predicate 'subsystem == "io.lduarte.Variorum" AND category == "drops"'`.

**The live leg it serves (the orchestrator's, PENDING a GO):** the fixed tree's Debug app launched with `VARIORUM_TRACE_DROPS=1`, "this week" as in L6 take 2 (nothing open), THERE · BACK · retry BACK once or twice, a capture after each act, then the log read — the failing BACK's lines (or their absence) name the road.
