# VX-1232 BATCH 1 — the Outline column's row identity (VX-1258 · VX-1229)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 1 BRIEF". Nothing in this record is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done by this session (said first):** the live look (A-1232-9) — a fresh driver session's (the plan's "BATCH 1 — THE LOOK, the driver's brief"); brief step 6's remainder — the window showed the collapsing note's own card blank for a frame on the fixed tree, and the fix is RULED (A-1232-11) and goes to batch 2 as piece 1b, not built here; the tag-path heading's moving id — RULED (A-1232-10), batch 2's piece 1a, not built here. The window (03:41–03:58, the orchestrator's hands) ran every leg of the WINDOW PLAN; its table, with each run's own line, is the plan's "BATCH 1 — THE WINDOW".

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 1 | This record, LIVE STATUS first | DONE (`191776079`) |
| 2 | The class table (every act that re-makes rows; old tree and fixed tree) | DONE — traced (below) and MEASURED in the window (O4 old, F6 fixed; the measured table below the traced one) |
| 3 | The fix — every Outline row a direct child of the column, keyed by its own id (A-1232-2) | DONE (`19247dfe4`) — the flatter column re-based by hand; compiles (`bft-fixed-3`) |
| 4 | The guard plain again (`LanePlusFlashTests.aLanesPlusDrawsNoBlankFrame`) | DONE (`1912ddaae`) — RED on old (O1 9 of 15 presses, O2 3 of 15), GREEN on fixed (F1–F3 45 of 45, F4 15 of 15 with no blank frame) |
| 5 | VX-1229 — the creation count (`BookOutlineRowMakes`), pinned in `BookOutlineCostTests` | DONE (`1912ddaae`, bounded `4f85c1fa3`) — RED on old (O3: 393 · 393 · 132 · 132 other rows re-made), GREEN on fixed (F5: 0 · 0 · 0 · 0). VX-1229 FIXED with this pin |
| 6 | The one row that is still new (a note collapsing to its card) — measured with the guard's sampler | MEASURED (O4, F6): the collapsing note's own card drew blank for a frame in 8 of 8 reps on BOTH trees, no other row blank on the fixed tree — brief step 6's stop; RULED A-1232-11, batch 2's piece 1b (not built here). The probe's text kept: `notes/plans/vx-1232/probes/ZZVX1232ClassProbeTests.swift.txt`; the probe deleted |
| 7 | Headless builds — fixed `DerivedData/vx1232-b1`, old `DerivedData/vx1232-b1-old` | DONE — both built for the window (`bft-fixed-5`, `bft-old-2`); the throwaway source worktree removed after the window, the OLD products KEPT for the look; the final fixed build with no probe: see THE BUILT TREES |
| 8 | The WINDOW PLAN, then READY | DONE (below); THE LOOK's checklist below it |
| 9 | The window's legs, each against its prediction | DONE — the orchestrator ran every leg (the plan's "BATCH 1 — THE WINDOW"); each against its prediction in "THE WINDOW, READ" below |

No revert is in flight in this worktree. The old tree is the throwaway worktree `../variorum-vx-1232-b1-old` (detached at `4f85c1fa3`, the fix's four product files reverse-applied, the probe copied in), removed after the window.

## THE MECHANISM (settled by F-1260-1; not re-measured here)

`notes/plans/vx-1260/unit-5-known-issues.md`, "THE FLASH GUARD — THE MECHANISM, NAMED". In one line: the column was drawn in SEGMENTS (each run of small rows one `VStack` keyed `"run-" +` its first row's id, each expanded note its own segment); a mint expands its note, so the run after it took a NEW key, every `OutlineRunRow` in it was re-made with `near = false`, and each drew its manifest-height `Color.clear` until its first geometry report's `DispatchQueue.main.async { near = true }` had run and a later body had drawn it — 37 to 113 ms of blank rows under the new note on every press.

## THE FIX AS BUILT (`19247dfe4`)

- `BookView.outlineBody`: ONE `ForEach(rows)` over `BookOutlineRows`' rows, keyed by `Row.id` (the landing anchor). A note row that is expanded draws `postRow(entry).outlineAnchor(row.id, …).zIndex(tagFieldLift(…))`; every other row draws `smallRow(row, rooms:, proxy)` — the five `OutlineRunRow` cases, moved whole out of the old run `VStack` into a `@ViewBuilder` function (the shape `ebc577e19` had). An insert, an expansion or a collapse now changes the identity of no other row; the acted-on note's own row changes form (card ⇄ open note), which it must.
- Kept, each checked against A-1232-2's conditions: **VX-1146's rooms** (`laneRooms(rows)` read by the lane and unfiled headers and `rooms.end` after the `ForEach`, unchanged); **R1-F8's single build** (`let rows = outlineRows` once, handed to the rooms and the `ForEach`); **H-2's pre-mount** (`OutlinePostRow` and `BookViewModel.outlineRowPreMounts` untouched); **the tag field's lift** (each note row's own `.zIndex(tagFieldLift([id]))`, which in a flat column is all the lift needs — the old run-level lift existed only because a run was one view).
- `BookOutlineRows`: the `Segment` type and `segments(rows:isExpanded:)` deleted (no second mechanism); the header says what is true now, carrying the measured why-no-lazy-container trace.
- Comments the flat column made false, corrected in place: `BookOutlineHeights.rowSpacing` ("at both levels" gone), `BookViewModel.outlineHeightManifest` (the same words), `OutlineRunRow`'s doc (identity paragraph), `outlineRows`' doc (lanes named), the `BookOutlineRowsTests` suite doc ("one lazy item" gone), `BookOutlineCostTests`' header ("runs of small rows").
- Retired with its type: `BookOutlineRowsTests.segmentsSplitAtEveryExpandedNoteAndKeepRunsWhole` (pure; it pinned the split that no longer exists).
- `notes/KnownFlakes.md`: VX-1258's half of the known-issue sentence removed (A-1232-7's answer: this run removes VX-1258's half, VX-1293's fix its own).
- The core package is untouched. No editor-seam file, no `Sync/`, no schema.

**The one-line reverse that makes each pin red:** the old tree is exactly `git show 19247dfe4 -- <the four product files> | git apply -R` (the column drawn in segments again; the instrument and the pins stay, since they landed in `1912ddaae` before the fix).

## THE GUARD NOW (`LanePlusFlashTests.aLanesPlusDrawsNoBlankFrame`, `1912ddaae`)

The one claim is plain again: `#expect(blankFrames.isEmpty, "no frame shows a row of the page blank: …")`. Gone: the intermittent known issue naming VX-1258, the judge `expectOnlyTheTracedFlash` and the `LaneFlashFrame` type that only it used (nothing else in the repo called either — grepped). Kept: the knob `TEST_RUNNER_VARIORUM_LANE_FLASH_REPS` (one press by default), the two non-vacuity lines (frames were sampled; the new note's row stood on the page), the premises (tuesday's heading and a row under monday on the page, at least five rows shown), and the `VX-1148 FRAMES` line, now printing every blank frame whole with each row's place from the new note and the blank stretch's length in ms. Its doc says RED ON OLD and why one press in three. **What it catches now:** any committed frame, from the press to 0.3 s after the arrival, in which a small row that stood drawn on the page before the press shows its placeholder while on the page — wherever it stands, however short. It cannot pass vacuously: it requires frames, the new row on the page, and the shown rows (it reads only rows of this book, by this book's anchors).

## VX-1229 — the count and its pin (`1912ddaae`)

**The instrument (DEBUG only, `BookView.swift`):** `BookOutlineRowMakes` — each `OutlineRunRow` holds `@State private var birth = BookOutlineRowMakes.Birth()`; a `@State` keeps the first value a view is born with and drops every later initializer's, so a row's body reading a `Birth` serial it has not read before (`see`, in the body beside the face oracle) is a new view SwiftUI made for it. Keyed by the book's id (parallel suites), then the anchor; two numbers per row (the last serial read, the count — `4f85c1fa3`, so it never grows with a DEBUG session; one book mounted once, the pins' shape). It landed with the pins, before the fix, so both trees carry it.

**The pin:** `BookOutlineCostTests.anExpansionOrACollapseReMakesNoOtherRow` — the cost suite's own capped book (300 notes, 100 chapters, 400 rows) mounted at 1200 × 760; premises: 400 rows, the instrument saw every row made at the mount; then for note 4 (near the page's top: 393 rows below it) and note 200 (132 below), expand and collapse, eight turns each: `#expect(remade.isEmpty)` over every row but the acted-on note's own, plus the non-vacuity line that the collapsed note's card WAS counted as made anew. It prints `VX-1229 MAKES: [expand note 4: N other rows re-made (393 below it), …]`.

| Tree | expand 4 | collapse 4 | expand 200 | collapse 200 | Source |
|---|---|---|---|---|---|
| OLD (segments) | **393** | **393** | **132** | **132** | TRACED: every row after the note up to the next expanded note changes parent. MEASURED (O3): "expand note 4: 393 other rows re-made (393 below it)", "collapse note 4: 393 …", "expand note 200: 132 other rows re-made (132 below it)", "collapse note 200: 132 …" |
| FIXED | **0** | **0** | **0** | **0** | MEASURED (F5): "0 other rows re-made" in all four, the collapsed card counted as made anew (the non-vacuity line green) |

Exactly as traced: the old count is the number of rows below the note (∝ the rows below), the fixed count zero. **VX-1229 is FIXED with this pin** (red on old, green on fixed, one window).

## THE CLASS TABLE (every act that changes the Outline column's rows or their keys)

A small row on the OLD tree is re-made exactly when its RUN HEAD changes — the first row after the nearest expanded note above it (or the column's first row) — or when it moves into another run. On the FIXED tree a row is re-made only when its own id leaves the list or its own form changes (card ⇄ open). "Re-made" = a new `OutlineRunRow`, which draws its placeholder until its first report's hop (the flash's mechanism). TRACED by reading the two trees; MEASURED by the probe `ZZVX1232ClassProbeTests` (re-made rows, of them on the page, and sampled frames with a row of the page blank) — MEASURED in O4 (old) and F6 (fixed) — the table after this one.

| Act (its doors) | OLD: rows already in the column re-made | FIXED | Cell |
|---|---|---|---|
| Mint at the END of a lane or chapter (a lane's "+" on its heading, navigator row and List heading; a chapter's "+" the same) | every row after the new note up to the next expanded note — on the page, the rows under the new note (her flash) | none; the new note's own row is new and pre-mounts (H-2) | FIXED — `LanePlusFlashTests.aLanesPlusDrawsNoBlankFrame`; probe rows "mint · monday's lane +", "mint · a chapter's +" |
| Mint after the note she is on, that note a CARD (the general doors — navigator foot, page foot, ⌥⌘N, "+ new entry" — with the note selected or viewed, nothing live) | the rest of the run after the new note | none | FIXED — the same mechanism as the lane "+" (the general doors share `mint` → `arrive`); probe row "general door after a card" |
| Mint after the LIVE (expanded) note (the same doors, a note live) | none: the run after the live note keeps its head (the row after the new note is the row that followed the live note) | none | SAFE on both trees by the run-head rule; probe row "general door after the live note" |
| Expand a card (its ▸; a navigator note click and every focus road, which expand) | every row after it up to the next expanded note — ∝ the rows below (VX-1229) | the note's own row only (it changes form) | FIXED — `BookOutlineCostTests.anExpansionOrACollapseReMakesNoOtherRow`; probe row "expand a card" |
| Collapse a note (its ▾; collapse releases focus) | every row after it up to the next expanded note | the note's own row only: it is a NEW card at a place on the page (brief step 6, next section) | FIXED for the other rows — the same pin; the note's own card MEASURED: blank for a frame on both trees, 8 of 8 — A-1232-11, batch 2 |
| Expand all | every heading after the first note (each becomes its own run's head); every note changes form | headings kept; every note changes form (inevitable) | FIXED for the headings — probe row "expand all"; the notes' change of form is the act |
| Collapse all | every heading after the first expanded note (all rows join one run); every note changes form | headings kept; every note changes form | FIXED for the headings — probe row "collapse all" |
| Lane move (a drag under another lane's heading; Move to Lane ▸) | nothing expanded: none (one run, a `ForEach` move). With a note open: a card crossing an open note is re-made, and where it leaves or lands as a run's head the rest of that run is re-made; moving the LIVE note re-heads the runs on both sides of where it was and where it lands | the moved row keeps its identity (a move); none | FIXED — probe rows "lane move · a card", "lane move · the live note"; **for batch 2 (VX-1270's stutter):** on the old tree a lane move with a note open re-makes rows — evidence, not measured as a stutter here |
| Chapter move (a heading's drag, Move Up/Down) | moving the FIRST chapter, or another chapter to the top, changes the one run's head: EVERY row of the column re-made (the whole page); other moves are `ForEach` moves (nothing open) | none (moves) | FIXED — probe rows "chapter move · chapter 0 to the end", "chapter 3 to the start" |
| The order dial (a saved order or a look) | chaptered: the first heading stays the head, so moves only (nothing open); FLAT book: the first note changes, so EVERY row re-made | none (moves) — but see the tag-path row below | FIXED — probe rows "order dial · newest first", "flat · order dial" |
| Pin / unpin (`.pinNoteInBook`) | chaptered, nothing open: a move; flat book: a note pinned to the top becomes the head — every row re-made | none (a move) | FIXED — probe rows "pin a note", "unpin it" |
| A note arriving through the book's observation (sync, another window, the collect door, an MCP write) | an insert as a run's new head (a flat book's top; right after an open note) re-makes that run; elsewhere one insert | one insert | FIXED — probe rows "a note arriving …", "flat · a note arriving at the top" |
| A note leaving through the observation (removed, archived, deleted, moved out) | a removed run head re-heads its run; the LIVE note leaving joins the runs around it — the rows after it re-made | one removal | FIXED — probe rows "a card leaving", "the live note leaving" |
| The tags switch (hidden · non-rule · all) | none: the row list and its ids do not read the switch (`BookView.outlineRows(structure:entries:)`); the heights re-learn (`BookOutlineHeights.stand(tags:)`) and `near` is untouched | none | SAFE on both trees by that mechanism (the switch's model is the view's `@State`; the probe cannot reach it — not measured) |
| Width or voice change; "show more ›" | width/voice: heights only, no ids; "show more" appends at the end (old: re-made only when the last segment is an open note — the appended rows are new either way) | none | SAFE by mechanism |
| A tag-path heading (a smart book grouped by a tag, `grouping_tag_id`, not laned) under an insert, removal or move ABOVE it | its id is `path-<index of its first note>`, so it changes | **the same** — the id itself moves, independent of the column | **RESIDUAL, not fixed here** — RULED A-1232-10, batch 2's piece 1a |

**MEASURED — the probe's own lines** (`ZZ1232|<tree>|<act>|re-made N of M rows|on the page K of S|blank frames B of F, rows R`; O4 old, F6 fixed; each act from a settled page, the acted-on note excluded where it changes form, a minted note new by definition):

| Act (the probe's) | OLD: re-made · of them on the page · sampled frames with a page row blank | FIXED |
|---|---|---|
| mint · a chapter's + (chapter 0's end) | 30 of 36 · 1 of 7 · 0 of 153 | 0 · 0 · 0 |
| mint · general door after a card (nothing live) | 34 of 37 · 5 of 8 · **2** of 104 (3 rows) | 0 · 0 · 0 |
| mint · general door after the live note | 0 of 38 · 0 · 0 (the run-head rule) | 0 · 0 · 0 |
| expand a card on the page | 33 of 39 · 7 of 9 · 0 of 95 | 0 · 0 · 0 |
| collapse that note | 33 of 39 · 7 of 9 · **3** of 97 (7 rows) | 0 · 0 · 0 |
| expand all | 5 of 39 (the headings after the first) · 1 of 9 · 0 | 0 · 0 · 0 |
| collapse all | 5 of 39 · 1 of 7 · **2** of 94 (1 row) | 0 · 0 · 0 |
| chapter move · chapter 0 to the end | **39 of 39** · 9 of 9 · **1** of 153 | 0 · 0 · 0 |
| chapter move · chapter 3 to the start | **39 of 39** · 8 of 8 · **4** of 100 (2 rows) | 0 · 0 · 0 |
| order dial · newest first (chaptered) | 0 of 39 · 0 · 0 | 0 · 0 · 0 |
| pin a note · unpin it | 0 of 39 · 0 · 0 (each) | 0 · 0 · 0 (each) |
| a note arriving by the observation (mid-chapter) | 0 of 39 · 0 · 0 | 0 · 0 · 0 |
| a card leaving by the observation | 0 of 40 · 0 · 0 | 0 · 0 · 0 |
| the live note leaving by the observation | 14 of 39 · 0 of 8 · 0 | 0 · 0 · 0 |
| flat · mint after the second card | 13 of 15 · 4 of 6 · **2** of 104 (3 rows) | 0 · 0 · 0 |
| flat · a note arriving at the top | **16 of 16** · 7 of 7 · **2** of 97 (6 rows) | 0 · 0 · 0 |
| flat · order dial · newest first | 0 of 17 · 0 · 0 — the fixture's newest note was already first (it had arrived at the top), so the run's head did not change: consistent with the rule; the "first row changes" case went unexercised | 0 · 0 · 0 |
| mint · monday's lane + | 16 of 19 · 4 of 7 · **5** of 188 (3 rows) | 0 · 0 · 0 |
| lane move · a card, monday → wednesday (nothing open) | 0 of 20 · 0 · 0 | 0 · 0 · 0 |
| lane move · the live note, tuesday → thursday | 15 of 20 · 2 of 7 · **1** of 113 (2 rows) | 0 · 0 · 0 |

Every traced cell held where the fixture exercised it; on the fixed tree all twenty-one acts read "re-made 0 … blank frames 0, rows 0". **For batch 2 (VX-1270's stutter):** on the old tree the live note's lane move re-made 15 of 20 rows; on the fixed tree none.

## THE ONE ROW THAT IS STILL NEW — a note collapsing to its card (brief step 6)

On both trees a collapse makes the note a new `OutlineRunRow` at a place on the page; it starts `near = false` and draws its manifest-height placeholder until its first report's hop. Whether that reaches a committed frame is measured by `ZZVX1232ClassProbeTests.aNoteCollapsingToItsCard` (a flat book of twelve notes; note 1, on the page, expanded and settled, then collapsed; the guard's sampler at the same run-loop order; eight reps; per rep the frames that showed the card blank while on the page, and the other rows' blank row-frames). **MEASURED: it shows.** FIXED (F6): the card blank in the first sampled frame after the collapse in 8 of 8 reps (frames [0] in seven, [0, 1] in one, of 91–98 sampled), and no other row blank (0 row-frames each rep). OLD (O4): the same card blank in 8 of 8 (frames [0] or [0, 1]), and with it other rows (4 row-frames per rep, 8 in the first — the re-keyed run after it). So the flatter column removed the collapse's damage to the rows below; the one row that must change form still starts far and its placeholder reaches the first frame. Brief step 6's stop: nothing built here. **RULED A-1232-11** (a small row born at a known near place starts near) — batch 2's piece 1b, its pin grown from this probe's collapse case (red on this tree: 8 of 8).

## THE BUILT TREES

- **Fixed:** the branch's code at `4f85c1fa3` (the fix `19247dfe4` plus the bounded oracle) plus the ignored probe; `App/Variorum/DerivedData/vx1232-b1`, `build-for-testing`, scheme `Variorum`, `platform=macOS`, `Debug` — `bft-fixed-5` (the final): `** TEST BUILD SUCCEEDED **`; `bft-fixed-4` at `19247dfe4`'s code: `** TEST BUILD SUCCEEDED **`, no new warning in a touched file (the pre-existing `outlineSpace` pair in `BookView.swift`'s `outlineAnchor` and `OutlineRunRow` geometry closures, and two actor warnings at `BookOutlineLandingTests.swift:1304–1305` — all untouched lines, all on the old tree too).
- **Old:** `../variorum-vx-1232-b1-old`, re-made detached at `4f85c1fa3`, with `git show 19247dfe4 -- App/Variorum/Variorum/Features/BookView/{BookView,BookOutlineRows,BookOutlineHeights,BookViewModel}.swift | git apply -R` (applies clean; the segments back, the bounded oracle kept), the tests as this branch leaves them, the probe copied in (`cmp` equal); built into `App/Variorum/DerivedData/vx1232-b1-old` (this worktree's) — `bft-old-2`: `** TEST BUILD SUCCEEDED **` (its only warnings in a touched file the pre-existing `outlineSpace` pair). (The first old build, `bft-old-1` at `19247dfe4`, succeeded with its `BookView.swift` byte-identical to the pins commit `1912ddaae`'s — checked by `diff`; its only warnings in a touched file the pre-existing `outlineSpace` pair.)

- **After the window:** the probe deleted from this worktree's ignored scratchpad (its text kept at `notes/plans/vx-1232/probes/ZZVX1232ClassProbeTests.swift.txt`), the throwaway source worktree removed (`git worktree remove --force ../variorum-vx-1232-b1-old`), the OLD products `App/Variorum/DerivedData/vx1232-b1-old` KEPT for the look. The final fixed build at the code of `4f85c1fa3`, no probe, into `App/Variorum/DerivedData/vx1232-b1` (`bft-fixed-final`, 04:05): `** TEST BUILD SUCCEEDED **`; the test binary holds no `ZZ1232|` string and no `ZZVX1232` symbol.

## WINDOW PLAN (every leg runs prebuilt products: `test-without-building`, no build, no source edit inside the window)

**1. The products (both built headless, no stage):**
- FIXED — code `4f85c1fa3` (every later commit is `notes/` only: `git diff --stat 4f85c1fa3 HEAD -- ':!notes'` empty) plus the ignored probe; `App/Variorum/DerivedData/vx1232-b1` — `bft-fixed-5`: `** TEST BUILD SUCCEEDED **`. Run description `DerivedData/vx1232-b1/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`.
- OLD — `../variorum-vx-1232-b1-old` (detached at `4f85c1fa3`; REVERSED: the fix's four product files, `BookView.swift`, `BookOutlineRows.swift`, `BookOutlineHeights.swift`, `BookViewModel.swift` — the column drawn in segments again; KEPT: every test file as this branch leaves them, the instrument `BookOutlineRowMakes` (it landed before the fix; its bounded form after it, kept), the probe); `App/Variorum/DerivedData/vx1232-b1-old` — `bft-old-2`: `** TEST BUILD SUCCEEDED **`. Run description `DerivedData/vx1232-b1-old/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`.
- Checked in the built binaries (`strings`/`nm`): both test bundles hold "VX-1229 MAKES", "ZZ1232|", "VARIORUM_LANE_FLASH_REPS" and "no frame shows a row of the page blank", and NOT "VX-1258: the rows under" (the known issue's words); both apps carry `BookOutlineRowMakes`; the OLD app carries `BookOutlineRows.Segment` (338 symbols), the FIXED app none (re-checked on `bft-fixed-5` and `bft-old-2`, both apps rebuilt 03:38).

**2. Preconditions at the GO, and after EVERY leg:** zero Variorum instances by path (`pgrep -lx Variorum`; `pgrep -lf "MacOS/Variorum$"`; the installed app's folder only ever bracketed); `git status --porcelain` empty in this worktree; `uptime`, other `xcodebuild`/`swift-build`/`swift-frontend`; the new `~/Library/Logs/DiagnosticReports/Variorum-*.ips` count; `pgrep -fl "Problem Reporter"`; the frontmost app.

**3. The commands** (zsh, from `~/dev/variorum-vx-1232/App/Variorum`; `W` a fresh session-scratch folder; each leg in its own session — perl `POSIX::setsid` — polled in calls well under three minutes; a leg at 0 % CPU for three minutes is `sample`d into the scratchpad and only my own PID is stopped):

```zsh
X=DerivedData/vx1232-b1/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
XO=DerivedData/vx1232-b1-old/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
flash=(-only-testing:VariorumTests/LanePlusFlashTests)
cost=(-only-testing:VariorumTests/BookOutlineCostTests)
probe=(-only-testing:VariorumTests/ZZVX1232ClassProbeTests)
reg=(ArrivalArmsTests AscentDoorTests AscentRoutingTests BookAnchorTests BookArchivedLineTests BookArrivalsReviewTests BookArrivalsTests
  BookCardHeightStabilityTests BookCardTagsTests BookCarryLiveBlockTests BookCarryTests BookChooserOrderTests BookEditHereRiderTests
  BookFilterBarTests BookFocusFoldTests BookFoldDisclosureTests BookIndexCarryAnchorTests BookIndexCarryBlockTests BookIndexColumnHeightsTests
  BookIndexEditingTests BookIndexLandingTests BookIndexTakesTests BookIndexToOutlineBlockLandingTests BookIndexToOutlineCarryTests
  BookLanesFacesTests BookLeavingRegistryTests BookLeavingSavepointTests BookListAIMarksFaceTests BookListAIMarksHoldTests
  BookListAIMarksHostTests BookListAIMarksMountedTests BookListModeRulesTests BookListMountedTests BookListPanelMountedTests
  BookListPanelRuleTests BookListPanelStateTests BookListPanelWidthTests BookListRowsTests BookListSelectionTests BookListTagsSwitchPlaceTests
  BookListTitleClickTests BookMastheadFitsItsColumnTests BookMastheadModeRowMountedTests BookMastheadModeRowRuleTests BookMastheadMountedTests
  BookMastheadRowHeightTests BookMastheadSourceTests BookMastheadStableWidthsTests BookMintArrivalTests BookMintLandingTests
  BookNavigatorFollowTests BookNavigatorViewedPairTests BookNoteBoxOpenDoorTests BookNoteStepTests BookOpenDoorMountTests BookOpenDoorRuleTests
  BookOpenDoorShellTests BookOrderConversionTests BookOrderDialNamesTests BookOutlineCostTests BookOutlineFacesTests BookOutlineLandingTests
  BookOutlineRowsTests BookOutlineTravelTests BookOutlineViewedTests BookPageKeepHomeTests BookPinBoundaryTests BookPinRegistryTests
  BookPinStoreTests BookPlaceMemoryTests BookRedesignMountTests BookRenameRepaintTests BookTagsSwitchHostsTests BookTagsSwitchPlaceTests
  BookTagsSwitchTests BookViewTests BookWindowRoadTests CompareLeavingSavepointTests ContextBarTests DebugOracleOwnershipTests
  DebugOracleTwoWindowTests DivergeDoorTests EmptyLaneDropTests IndexClickCaretTests IndexLandingCaretTests IndexTierMetricsTests
  InlineEditorWidthReflowTests LaneDropLineTests LaneEditFacesTests LaneMintFacesTests LaneMoveFacesTests LanePlusFlashTests
  LaneTagsSwitchTests MintArrivalScrollTests MultiBookEditNoteRuleTests MultiBookEditNoteTriggerTests NavigatorReadRowsTests
  NewNoteInBookTests NoteBoxCompositionTests NoteBoxGeometryTests NoteBoxSlotTests OutlineLandingTeardownTests OutlinePlaceKeepingTests
  OutlineRoomTests OutlineWritingSurfaceTests OwnershipBadgeTests PagedAnchorReportTests PageDomainTests PagedReadViewTests
  PagePaginatorTests PaneBookBlurTests PaneFocusCatcherTests PaneHeldModeTests PaneLayoutTests PaneLineMetricsScopeTests PaneMountTests
  PaneSplitDoorTests PaneSplitModelTests PaneUnmountTests ReadingFlowEstimateMeasureTests ReadingFlowEstimateTests ScrubAndOutlineTests
  SharedMarkDoorTests SidebarNoteBoxDoorFacesTests SidebarNoteBoxTakesCellClickTests SpreadBookViewTests TourClosingCardTests
  TourEndCardAsideGateTests TourEndCardTests TourEngineTests TourEntryTests TourPoolTuckTests TourScriptTests TourSpotlightTests
  TutorialBookShapeTests TutorialDeletionActsTests TutorialDoorTests TutorialFannedMatrixTests TutorialLibraryActsTests
  TutorialLookingActsTests TutorialPrivacyChapterTests TutorialStructureActsTests TutorialTakesActsTests TutorialWherePlacesActsTests
  TutorialWritingActsTests VX1134TagNameInkTests)
reg=(${reg/#/-only-testing:VariorumTests/})
# normal:  <KNOBS> xcodebuild test-without-building -xctestrun "$X|$XO" -destination 'platform=macOS' \
#            -resultBundlePath "$W/<leg>.xcresult" "${sel[@]}" 2>&1 | tee "$W/<leg>.log"; print -r -- "xcodebuild exit: ${pipestatus[1]}"
# active:  <KNOBS> ../../Tools/active-host xcodebuild test-without-building -xctestrun "$X|$XO" -destination 'platform=macOS' \
#            -resultBundlePath "$W/<leg>.xcresult" "${sel[@]}" 2>&1 | tee "$W/<leg>.log"; print -r -- "active-host exit: ${pipestatus[1]}"
# then:    ../../Tools/assert-tests-ran "$W/<leg>.xcresult" "$W/<leg>.log" --expect-at-least <N>
```

The regression set `reg` is every top-level suite type of the 68 test files that mount or read the Outline (`BookView(`, `BookViewModel(`, `BookOutlineRows`, `BookOutlineGeometry`, `runRowFaces`, `laneMintDoors`), the brief's named suites (`LaneDropLineTests`, `EmptyLaneDropTests`, the keep-home pair `BookPageKeepHomeTests` · `OutlinePlaceKeepingTests`, the lane faces) and `TutorialWalkTests.swift`'s eleven types: 146 types, 743 `@Test` declarations by grep.

**4. The legs, in order** (OLD first, so a surprise on the old tree stops the window early):

| Leg | Products · selection · host · knobs · `--expect-at-least` | Front? | Predicted, before it runs | Min |
|---|---|---|---|---|
| **O1** — the guard, RED ON OLD | `XO` · `flash` · normal · `TEST_RUNNER_VARIORUM_LANE_FLASH_REPS=15` · 2 | no | "✘ Test run with 2 tests in 1 suite failed after ≈ 28 s with K issues", K ≈ 3–7 (the measured rate: 13 of 30, and 7 of 30 under the pin's knob) — each issue the plain claim "no frame shows a row of the page blank", its rows `(row +1)`, `(row +2)`, `(row +3)` (tuesday's heading and its first two notes); `aLanesPlusNeverEmptiesThePageUnderTheNewNote` green. **K = 0 ⇒ O1b, one more fresh launch; two clean launches ⇒ STOP and say so (the red is not what we think)** | ≈ 1 (+1) |
| **O2** — the guard on OLD, the active host | `XO` · `flash` · `Tools/active-host` · same knob · 6 | **YES ≈ 1** | "✘ Test run with 6 tests in 3 suites failed … with K issues", K ≈ 1–4 (measured 4 and 1 of 15); the same rows; the close "held the front". K = 0 is recorded, not a stop (O1 is the red-on-old) | ≈ 1.5 |
| **O3** — VX-1229's pin, RED ON OLD | `XO` · `cost` · normal · 4 | no | "✘ Test run with 4 tests in 1 suite failed … with 4 issues": `anExpansionOrACollapseReMakesNoOtherRow` — "expand of note 4 re-made 393 other rows (393 stand below it)", "collapse of note 4 re-made 393 …", "expand of note 200 re-made 132 … (132 …)", "collapse of note 200 re-made 132 …"; its premises and the non-vacuity line green; the other three tests green; `VX-1229 MAKES:` 393 · 393 · 132 · 132. **Zero re-made ⇒ VX-1229 hollow (recorded, the pin kept as a guard)** | ≈ 1.5 |
| **O4** — the class table, OLD | `XO` · `probe` · normal · `TEST_RUNNER_ZZ1232_TREE=old TEST_RUNNER_ZZ1232_REPS=8` · 4 | no | "✔ … 4 tests in 1 suite passed" (premises only). The `ZZ1232|old|…` lines, TRACED: rows re-made > 0 for the chapter "+", the general door after a card, expand, collapse, expand all and collapse all (the headings), chapter 0 to the end and chapter 3 to the start (EVERY row), the live note leaving, the flat book's mint, its note arriving at the top and its order dial (every row), the lane "+" (every row after monday's end), the live note's lane move; ZERO for the general door after the live note, the chaptered order dial, pin, unpin, a note arriving mid-chapter, a card leaving mid-run, a card's lane move with nothing open. Blank frames: a reading. The collapse-to-a-card TALLY: a reading (no prediction) | ≈ 2 |
| **F1, F2, F3** — the guard on FIXED, three fresh launches | `X` · `flash` · normal · `TEST_RUNNER_VARIORUM_LANE_FLASH_REPS=15` · 2 | no | "✔ Test run with 2 tests in 1 suite passed" each; all 45 `VX-1148 FRAMES` lines `blank=[]` | ≈ 3 |
| **F4** — the guard on FIXED, the active host | `X` · `flash` · `Tools/active-host` · same knob · 6 | **YES ≈ 1** | "✔ Test run with 6 tests in 3 suites passed"; 15 lines `blank=[]`; held the front | ≈ 1.5 |
| **F5** — VX-1229's pin on FIXED | `X` · `cost` · normal · 4 | no | "✔ Test run with 4 tests in 1 suite passed"; `VX-1229 MAKES:` 0 · 0 · 0 · 0 | ≈ 1.5 |
| **F6** — the class table and the collapse, FIXED | `X` · `probe` · normal · `TEST_RUNNER_ZZ1232_TREE=fixed TEST_RUNNER_ZZ1232_REPS=8` · 4 | no | "✔ … passed"; every `ZZ1232|fixed|…` act line "re-made 0" and "blank frames 0"; the collapse-to-a-card TALLY: THE READING of brief step 6 — 0 of 8 ⇒ the mechanism written in the record; any red rep ⇒ the batch stops after the window with a proposal under FOR THE ORCHESTRATOR, nothing built | ≈ 2 |
| **F7** — every suite that reads the changed column | `X` · `reg` · normal · 700 | no | "Test run with ≈ 743 tests in ≈ 150 suites passed … with 4 known issues" (`IndexTierMetricsTests`' own, the only `withKnownIssue` among these files — window 1 of VX-1260 measured 4); no failure; `LanePlusFlashTests` at its committed one press | ≈ 10 |

**5. Order and length:** O1 (O1b only if needed), O2, O3, O4, F1–F3, F4, F5, F6, F7 — ≈ 25 minutes of legs, ≈ 32 with the checks. **QUIET preferred** for O1, O2, F1–F4 (the flash's rate is the reading) and F7 (book suites post real pointer events); not required for O3, O4, F5, F6. The two legs that take the screen and the keyboard: O2 and F4 (the author guard before each act is final). After the last leg: `Tools/stage release --who vx-1232` only if the orchestrator's GO says the look is a separate claim; otherwise the look follows in the same window.

**6. After the window (no stage):** the probe's text kept under `notes/plans/vx-1232/probes/`, the probe deleted from both checkouts, the throwaway worktree removed (`git worktree remove --force ../variorum-vx-1232-b1-old`), a final `build-for-testing` of the fixed tree with no probe symbol, `git status --porcelain` empty; every leg's own line written into this record against its prediction, the class table's MEASURED column filled.

## THE LOOK (A-1232-9) — the walk checklist (driven by this session when resumed in the window's second part; raw captures only, the verdict the orchestrator's)

Products: OLD `App/Variorum/DerivedData/vx1232-b1-old/Build/Products/Debug/Variorum.app`, FIXED `App/Variorum/DerivedData/vx1232-b1/Build/Products/Debug/Variorum.app`, one at a time, on the dev store, by THE LOOK's rules (the plan file) — `Tools/WalkKit/README.md` read first, the grants checked, `guard.sh --author` before every act. Captures under `App/Variorum/DerivedData/vx1232-b1-screens/`, recordings of the book window's rect, raw and uncut.

| Row | App | What is driven | File(s) |
|---|---|---|---|
| L0 | either | The setup: a laned gathering whose first lane holds two or more notes and whose page runs past the fold, made through the app's doors if the dev store has none (what was made is written down); its Outline at the top of the page | `L0-setup.png` |
| L1 | OLD | One recording: the first lane's "+" on its heading, pressed three times, a beat between, the lane and the rows under it on the page | `L1-old-lane-plus.mov` |
| L2 | FIXED | The same three presses, same gathering, same place | `L2-fixed-lane-plus.mov` |
| L2b | FIXED | One press in the other voice | `L2b-fixed-lane-plus-<voice>.mov` |
| L3 | FIXED | A note open on the page (its ▸), settled, then its ▾ — the card it becomes (brief step 6's face) | `L3-fixed-collapse.mov` |
| L4 | FIXED | A card mid-page with rows under it on the page: ▸ then ▾ (VX-1229's visible face — the rows under it) | `L4-fixed-expand-collapse.mov` |
| L5 | OLD | L4's two acts on the old app, for the before | `L5-old-expand-collapse.mov` |

## FOR THE ORCHESTRATOR

1. **For batch 2's piece 1a (A-1232-10, the tag-path heading's id).** The trace: `BookOutlineRows.Row.tagHeading`'s id is `"path-\(ordinal)"`, the ordinal the index of its first note in `rows(flat:)`'s entries. Readers I know of: `BookOutlineRowsTests.flatRowsHeadAtEveryTagPathChange` ("path-0", "path-3" — its message says ids stay distinct when a path recurs), `BookOutlineViewedTests` (its `path-0`/`path-2` lines, and `adoptedPair(anchor: "path-0", …)`), `BookOutlineViewed.swift`'s `.tagHeading` cases (by case, not by spelling), `BookListRows.swift` (opens by `row.id`), and `LibraryInfoPanel+Library.swift`'s own `path-<ordinal>` (another surface, Wings'). `BookOutlineRowMakes` already counts tag-path headings (they are `OutlineRunRow`s), so the pin can be the VX-1229 pin's shape; the probe's `measure` helper is the shape for "an arriving note above" (`notes/plans/vx-1232/probes/ZZVX1232ClassProbeTests.swift.txt`). No fixture of mine built a tag-grouped gathering: the probe's helpers need one added.
1b. **For batch 2's piece 1b (A-1232-11, a row born near) — what a born-near `OutlineRunRow` must not break:**
   - **The face oracle** records `near` in the body (`BookOutlineGeometry.recordRunRowFace(anchorID, real: near, …)`), the same body that draws content or `Color.clear`; a born-near row's first body must record `true` and draw content together, or the flash guard and the collapse pin read a lie. A face store keeps a removed row's LAST value (the card's `true` from before an expansion stays in `runRowFaces` while the note is open), so a collapse pin cannot rest on the face alone: pair it with `BookOutlineRowMakes` (the card's makes count rose — the row really is new) so it cannot pass on a stale `true`.
   - **Height learning** is gated on `near` in the geometry action (`if near { model.learnOutlineRowHeight(…) }`), and `BookOutlineHeights.learn` keys by shape; a born-near row learns from its first report, which is right only because it draws real content in that body. A born-near row whose first body still drew the placeholder would teach the manifest the placeholder's height (the class `learn`'s own doc forbids).
   - **The `near` decision** stays `NearBand.decide` on every report, through the `DispatchQueue.main.async` hop; a born-near row whose first report says far must still flip to far (the hop is unchanged) — only the initial value moves.
   - **The known place** for a collapsing note is its OPEN row's last report (`outlineAnchor` → `outlineAnchorMoved`, the same anchor `page-<id>`), so the height known is the open note's, taller than the card; the top is the card's top. The band's distance from that top/height is what decides near.
   - **The first mount stays far** (P3; `BookOutlineCostTests`' 400-row cap; the materialization count `BookOutlineMaterialization`, bumped in a card's `.onAppear`, which a born-near card fires at once). A second mount of the same book (mode switch, a second pane) has known places from the first: decide whether those count as "known" — a row realized from a stale place would mount real content at birth for every near row of a re-entered Outline.
   - **`@State` initial values** apply only at the first install of a view — the property a born-near row needs; passing the initial `near` through `init` is enough, no `onAppear`.
   - **The collapse's own preview refresh** (`collapse` → `refreshCardPreviews([id])`) can change the card's shape after it is drawn; a born-near card draws the primed preview at once and may re-shape when the read returns — the "a card grows after its first frame" class the prime-before-publish rule exists for. The window measured no other row blank on collapse, so it did not move the page there; worth the pin's eye.
   - **The collapse pin**: the probe's `aNoteCollapsingToItsCard` — a flat book of twelve, note 1 open and settled (40 turns), collapsed, sampled at the guard's run-loop order; red on this tree 8 of 8, always in frame 0.
2. **`notes/KnownFlakes.md` edited** (VX-1258's half of the known-issue sentence), per A-1232-7's recorded answer; the second merger keeps both halves' edits.
3. **The whole-Mac gate's known-issue count** drops by VX-1258's one intermittent known issue (it recorded in about two runs in seven).
4. **SurfaceContracts** ("Inside a book" — "the note stands at its real height from its first frame, so the page never flashes empty under it") is now true of the rows under the new note too; no line there names the segments, so nothing is falsified. The AppSpecRecord narrative for P-1151-R1-4 (the flattening reverted) is superseded by A-1232-2: yours at the closeout.
5. A stale comment outside this diff, not touched: `BookViewModel`'s remembered-sizes doc ("Outline's lazy column re-realizes an expanded story every time it scrolls back into range") describes the lazy column retired long before this batch — the final comment pass's.

## THE WINDOW, READ (the orchestrator's run, 03:41–03:58; the full table with each run's own line is the plan's "BATCH 1 — THE WINDOW")

Against the WINDOW PLAN's predictions, from the logs:
- **O1** — "✘ Test run with 2 tests in 1 suite failed after 28.475 seconds with 9 issues." RED, 9 of 15 presses — above the predicted 3–7 (the window's load), the predicted shape: the plain claim, the rows +1, +2, +3 under the new note; the sibling test green.
- **O2** — "✘ Test run with 6 tests in 3 suites failed after 29.366 seconds with 3 issues." RED, 3 of 15 (predicted 1–4); the front held.
- **O3** — "✘ Test run with 4 tests in 1 suite failed after 7.411 seconds with 4 issues." RED, exactly 393 · 393 · 132 · 132.
- **O4** — "✔ Test run with 4 tests in 1 suite passed after 68.523 seconds." As traced (the measured class table above), with the flat order dial's fixture note.
- **F1 · F2 · F3** — "✔ Test run with 2 tests in 1 suite passed after 28.355 / 28.310 / 28.330 seconds." 45 of 45 presses `blank=[]`.
- **F4** — "✔ Test run with 6 tests in 3 suites passed after 28.864 seconds." 15 of 15 `blank=[]`; the front held.
- **F5** — "✔ Test run with 4 tests in 1 suite passed after 7.123 seconds." 0 · 0 · 0 · 0.
- **F6** — "✔ Test run with 4 tests in 1 suite passed after 67.523 seconds." Every act re-made 0, blank 0; the collapse-to-a-card stop (above).
- **F7** — "━ Test run with 743 tests in 146 suites passed after 551.247 seconds with 4 known issues." As predicted (`IndexTierMetricsTests`' standing four).

VX-1258's pin is red on old (12 of 30 presses across both hosts in this window) and green on fixed (60 of 60 clean); VX-1229's pin is red on old and green on fixed.
