# VX-1232 BATCH 4, PHASE B — the sweep's fixes on this run's surfaces (VX-1276)

*The implementer's record (A-1232-8). The brief is `notes/plans/vx-1232-execution-plan.md`, "BATCH 4 — PHASE B BRIEF", with the orchestrator's additions (the navigator end zone's dead band; the Book Panel's D2 seat; suspect 1 held for leg C's verdict) and the coordinator's sharpening (a fix that changes what a DROP DOES is PROVISIONAL `P-1232-B4-<n>`; a change to a ruled landing is a STOP). Nothing here is canon; what canon or another file should say is under FOR THE ORCHESTRATOR.*

**Not done (said first):** everything below is IN PROGRESS. Suspect 1 (the laned gathering's card line) waits for leg C's verdict; fix 7 (the book page's declared payload type) waits for leg E's verdict. No hosted run, no stage, no app launch by this session.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: CLAUDE.md and its canon; the plan's ARCHITECT'S RULINGS (A-1232-16 whole), THE FENCE, ENVIRONMENT TRAPS, BATCH 4 — LEG A, READ, LEGS D AND B, READ, the PHASE B BRIEF; the sweep record's inventory (S1–S10b, R1–R26, the suspects); the walk reports `batch-4-look-a.md`, `-b.md` (B not driven yet); batch 2's record (VX-1228, VX-1230, its window plan); `notes/SessionResiliencyProtocol.md`; SurfaceContracts' "Inside a book"; the code named | DONE |
| 1 | This record, LIVE STATUS first | DONE (this commit) |
| 2 | PART A — the oracle and the one rule, kept on the old tree (no behaviour change) | DONE (`a222560ed`; compiled — `bft-A4` TEST BUILD SUCCEEDED in `DerivedData/vx1232-b4`) |
| 3–7 | B1 — fixes 1 to 5's LIGHT (one mechanism: the page's and navigator's targets read the one rule through one hover state per face): note rows' no-ops dark (1), a chapter over rows lights its boundary (2), headings' no-ops dark (3), the end zones' overlay line (4), a note over an end zone lights where it lands (5's light) | WRITTEN, NOT YET COMPILED — the coordinator's QUIET (no new build until LIFT); committed as written (this commit) |
| 7b | B2 — fix 5's REACH: the end zones reach up over the gap above them; the navigator's zone fills the room under the last row (the dead band) — PROVISIONAL `P-1232-B4-1` (a drop in the old dead band now acts) | WRITTEN, NOT YET COMPILED (QUIET) — this commit |
| 8 | B3 — fix 6: the Book Panel's rows light by the book's one rule (a note over a chapter row under its name — D2; no-ops dark — D3; a chapter over a note row at its boundary — D5); no panel end zone added (the walk's reading names none owed) | WRITTEN, NOT YET COMPILED (QUIET) — this commit |
| 9 | Fix 7 — the declared payload type: leg E CONFIRMED the hazard (the coordinator, relayed: a card on the sidebar minted a note titled `book-post:<uuid>`; a card in Write's text inserted the raw string) — IN SCOPE | part A `3024355e8` (the token, its declaration, the pins) and the wiring (this commit) WRITTEN, NOT YET COMPILED (QUIET) |
| 10 | Suspect 1 — the laned gathering's card line: leg C CONFIRMED both halves (the plan's "LEGS C, E AND J, READ"); built to the orchestrator's verdict — a cross-lane hover over a card or navigator row lights the LANE (its heading's line, its rows' quiet outline — P-1232-B2-2's face), an in-lane hover lights nothing; the drop acts unchanged | WRITTEN, NOT YET COMPILED (QUIET) — this commit; pins `LanedCardDropTests` |
| 11 | Both trees built; the WINDOW PLAN | WAITING FOR LIFT (the coordinator's QUIET, the stage held by vx-1086's merge gate from 17:54 for ~95 min). Next, in order: (1) `build-for-testing` of the fixed tree into `DerivedData/vx1232-b4` (part A's tree — incremental); compile fixes, each its own commit naming its piece; (2) the old tree by the traps' recipe — `git worktree add --detach ../variorum-vx-1232-b4-old HEAD`, then reverse newest first ONLY the product files of `d9909fc5a`, `4afd2dc48`, `b2052653f`, `28fab62e9`, `688dbd2c1`, `e94b93de0` (and any compile-fix commit's product files) — never a test file, never part A (`a222560ed`) or fix 7's part A (`3024355e8`) — into `DerivedData/vx1232-b4-old` (packages copied, no build database cloned); (3) the WINDOW PLAN below, with the reg list derived mechanically (193 top-level suite types in the 104 test files that read a changed symbol — the derivation is in this record's scratch note, re-run on the final tree) |
| 12 | The re-walk checklist | DONE (below) |

**Machinery (the resiliency protocol's honesty line):** part A was built and compiled before the coordinator's QUIET (a merge gate's ~85 minutes, no new build until LIFT); B1, B2, B3, fix 7 and suspect 1 were then WRITTEN and committed without a compile, each commit saying so, and read once as their reviewer before the build (`d9909fc5a`). The first build after LIFT may need compile fixes: each is its own commit, named for its piece.

## THE ONE MECHANIC (what was built, one pointer per piece)

- **One rule** — `Features/BookView/BookDropLine.swift` (`BookDropLine.line(carrying:over:…)`): what is in flight (`BookStructureModel.inFlight`, recorded where the payload is made) and the target under the cursor (`.note` · `.chapter` · `.end`) answer where the line stands — `aboveNote` · `underChapterName` · `beforeChapter` · `afterChapters` · `bookEnd` — or nil (nothing lights). It reads only the book's own planners: `postDropOutcome` (unchanged), `chapterDropTarget` (unchanged), `chapterLanding` (the chapter drag's no-op rule, now its ONE home — `moveChapter(_:before:)` and `BookPanelBrain.dropPlan` read it) and `postDropChanges` (does a plan move what the book shows). A drop that refuses WITH its road (`needsManualOrder`) lights where it was offered — A6, judged good.
- **One target** — `LaneDropTarget` (`BookLanes.swift`) now serves a book's note rows (page cards, open notes' headers, navigator rows) and end zones as well as the headings; new seat `.aboveRow`, new `lineInset` (the end zones draw their line where the gap they reach over ends).
- **One hover state per face** — `BookView.bodyDropHover` / `navigatorDropHover` (set by a target's arrival, cleared only by ITS leaving); `bookDropLine(_:)` computes the line ONCE per body (O(entries), only while a drag hovers).
- **Suspect 1 (laned gatherings)** — `BookView.bodyLaneRowHover` / `navigatorLaneRowHover` + `litLane(by:)`: a row's hover lights its LANE (the heading's `laneDropTarget` lit by its own hover OR a row of its lane; the rows' `laneRowOutline`, P-1232-B2-2's face); in-lane nothing. The drops are unchanged.
- **The Panel** — `BookPanelModel.inFlight`/`dragToken(_:)`, `BookPanelBrain.dropLine` (the same rule on the panel's lines: `.above(line)` / `.below(line)`), `PanelDropSite` draws top or bottom.
- **The declared type (fix 7)** — `Features/BookView/BookDragToken.swift` (`BookDragToken`, `io.lduarte.variorum.book-item`, declared in `VariorumInfo.plist`; `View.bookDrag(_:)`); `LaneDropTarget` takes only that type and hands the dispatcher the same words.
- **The oracle** — `LaneDropProbe` regions and lines for note rows (`LaneDropSite.noteName`), end zones (`endName`) and the unfiled heading's line (`unfiledHeadingName`); `BookPanelDropProbe` for the panel's rows (DEBUG only).

## THE PINS (suite TYPE · test · red on old?)

| Suite | Tests | On the OLD tree |
|---|---|---|
| `BookDropFaceTests` (hosted) | `onThePage…`/`inTheNavigator…ANoteRowLightsOnlyWhereTheDropChangesTheOrder` · `…AChapterOverANotesRowLightsTheBoundaryItLandsAt` · `…AChapterHeadingLightsOnlyWhereItsDropActs` · `…TheEndZoneDrawsItsLineOverTheZone` · `…ANoteOverTheEndZoneLightsWhereItLands` (each ×2: page, navigator) · `theNavigatorsEndZoneTakesTheWholeRoomUnderTheLastRow` · `thePagesEndZoneReachesUpToTheLastRow` | RED, all 12 |
| `BookPanelDropLineTests` (hosted) | `aNoteOverAChapterRowLightsUnderTheChaptersName` (D2) · `aNoteLightsNothingWhereTheDropChangesNothing` (D3) · `aChapterOverANotesRowLightsTheBoundaryItLandsAt` (D5) · `aNoteDroppedOnAChapterRowJoinsItAtItsTop` (guard) | RED 3; the guard GREEN |
| `LanedCardDropTests` (hosted) | `onThePageACardOfAnotherLaneLightsThatLane` · `inTheNavigatorARowOfAnotherLaneLightsThatLane` · `onThePageACardOfTheNotesOwnLaneLightsNothing` · `inTheNavigatorARowOfTheNotesOwnLaneLightsNothing` | RED, all 4 |
| `BookDragPayloadTests` (source walk + the token) | `everyBookDragHandsADeclaredToken` · `noBookTargetTakesAString` · `theTokenIsNeverText` (guard) | RED 2; the guard GREEN |
| `BookDropLineRuleTests` (pure) | 10 — the rule's spec | GREEN on both (the rule is part A, kept: a spec, not a red-on-old pin) |
| `ChapterDropLineTests` (batch 2's) | its chapter guards moved off walk→garden (now a no-op that lights nothing) to harbour over walk and garden | GREEN on both |
| `DragTypeDeclarationTests` | the new token's line | GREEN on both (the token and its declaration are part A, kept) |

## PROVISIONALS (for HER BUNDLE and VX-1286)

- **P-1232-B4-1 — the end zones' reach (result-class: a drop there now acts).** Built: the navigator's chapter end zone takes the WHOLE room under the last row — up over the 20-pt gap after the last group and down to the list's foot — and the page's reaches up over the column's 10-pt gap; their line stands where the gap ends. Before: the navigator's 28-pt zone started 20 pt under the last row and its lit bar pushed it 22 pt further down, so the band the walk held in (14–47 pt) neither lit nor acted. Alternatives: (b) keep the old 28-pt band and only draw its line as an overlay (the bar no longer pushes, so the band lights where it stands, but the gap and the room below stay dead); (c) close only the gap (no fill to the list's foot).
- **P-1232-B4-2 — a note over a chapter end zone lights where it lands; the landing unchanged.** The drop files the note out of every chapter at its own place in the book's order (`postDropPlan(.unfiled)` writes no position — kept, the coordinator's word). Built: the line stands above the unfiled note it will precede, else at the book's end; a note already unfiled lights nothing. Alternatives (each a landing change, hers): the end zone refuses a note (no light, no act); the drop puts the note LAST among the unfiled, where the end line would then always be exact.

## FOR THE ORCHESTRATOR

1. **Fix 7's other halves — accept sides on others' ground, written down, not edited:** (a) **Wings** — the sidebar's import drop (`Features/Library/SidebarView.swift`, `.onDrop(of: [.fileURL, .plainText])` → `ImportModel.importText`) mints a note from ANY plain-text drag; the Library row's payload is a bare note id as plain text (`Features/Library/LibraryCatalogView.swift`, `postRow`'s `.draggable`) — E5 minted a note of its id, E6 made a note an owned member of a Bookcase book with no sheet; the stuck "Imported 1 note." foot is the same surface. (b) **Takes & Compare** — Write's editor inserts any plain-text drag as words (`Features/Editor/EditorTextView.swift`, the drop through the paste flag); Lenses' grip (`Features/Takes/LensesBoardView.swift`, `lens-move:`) and Compare's (`CompareBoardView.swift`, `compare-move:`) payloads are plain text — after fix 7 they no longer light a book's cards (E3), but they still reach the sidebar's import and any editor. (c) **Nobody's** — the Pool row's bare id (`Features/Pool/PoolPostsView.swift`), the Snippets area's plain-text drops (`BlocksAreaView.swift`), the Bookcase book row's `.onDrop(of: [.plainText])` (`Features/Shelf/ShelfView.swift`). After fix 7 none of these take a BOOK's drag any more.
2. **Residuals of the same class, not built (scope):** (a) a book in a STAMP order: a note held over another chapter's card lights that card's top, while the order (not the card) places it in that chapter — the laned verdict's class (the honest light would be under that chapter's name; a one-line change in `BookDropLine.postLine`); (b) a gathering with NO lanes: a card lights its top and the drop is the teaching offer (C2's class; not walked — R10); (c) a note cannot be dropped at the END of a chapter, nor of a flat book (no slot after a group's last row takes a note) — not a false light, a missing target; (d) the Book Panel has no end zone (the walk's reading names none owed).
3. **Not changed, as ruled:** the pointer's "+" badge (A-1232-16 c); the landings (every drop act is the one it was — the rule only decides the light; the end zone's reach is P-1232-B4-1).

## THE RE-WALK CHECKLIST (only the drags this phase changed; THE LOOK's rules; the dev store as legs A–E left it)

| Row | Where · the gesture | What the captures must show |
|---|---|---|
| RW1 | "Shared name" ▸ Outline, manual order: garden's 2nd card held over ITS OWN card, then over the card right after it, then over another chapter's card; dropped on the last | nothing lit over its own card or the next; one line above the other chapter's card; the drop lands there |
| RW2 | the page: harbour's heading held over a card in garden's top half, then its bottom half (harbour's own boundary), then a card in the last chapter's bottom half | the line at garden's heading top (never on the card); nothing for its own boundary; the line at the end (or at "unfiled" if it shows) |
| RW3 | the page: a heading held over itself and over the heading after it; a note already FIRST in a chapter held over that chapter's heading | nothing lit in all three |
| RW4 | the page's end zone: a chapter held over it (the zone must not move — compare a still before the hold); a chapter note held over it; dropped; then the now-unfiled note held over the zone again | the line over the zone's top; for the note, the line where it lands (the book's end, or above the unfiled note it will precede); it lands unfiled as before (put it back with Move to Chapter); nothing lit for a note already unfiled |
| RW5 | the navigator: RW1–RW4's holds on its rows; then a chapter row held at 5, 15, 30, 45 pt and deep (≈150 pt) under the last row, and dropped at 15 pt and at the deep hold (put back between) | every hold under the last row lights the end; both drops land the chapter last (the dead band gone — B5) |
| RW6 | the Book Panel (a "Shared name" note in Write): D1, D2 (a note on the next chapter's row), D3 (own row, next row), D4, D5 (a chapter over a note row in a chapter's top half, then the last chapter's bottom half) | D2's line UNDER the chapter row's name; D3 nothing; D5's line above the boundary's chapter row, then under the last row |
| RW7 | "this week" ▸ Outline: a monday card held over a thursday card (C1); over another monday card (C2); the same in the navigator (C4) | C1: thursday's heading line + the thursday cards' quiet outline, no line between cards; C2: nothing lit (a drop still speaks the bind offer); C4 as C1/C2 |
| RW8 | the payload (two windows, as leg E): a card dropped on the sidebar's empty area; a card dragged into Write's text; a Lenses ⠿ grip held over a book card; then a card moved inside its book (A1) and a List row drop in "this week" (batch 2's W4) | no note minted, no words typed, the card lights nothing under the lens grip; the in-book drags still work |
| RW9 | Terminal: RW1's last hold and RW6's D2 hold | the same lines in the voice's ink |
| RW10 (A-1232-18 (1), code-traced, not walked) | "Shared name" ▸ Outline, the order dial → Created ↑ as a LOOK (A6's road — never "Save as this book's order"): garden's 2nd card held over harbour's 1st card, then over harbour's 2nd, then over garden's 1st; the same holds on the navigator's rows; drop once on a harbour card; then "Back to manual order" | over harbour's cards: harbour's heading lit UNDER its name and harbour's cards (and navigator rows) wearing the quiet outline — no 2-pt line between cards, and the light stays while passing from card to card; over garden's 1st: nothing lit, and a drop there speaks the needs-a-manual-order refusal; the harbour drop files the note into harbour where the order places it (put back with Move to Chapter) |
| RW11 (A-1232-18 (2), code-traced, not walked) | a gathering with NO lanes (make one through New Gathering with the lane chip off — the dev store's gatherings are laned): a card held over another card on the page, then over the navigator's rows; dropped once | nothing lit anywhere (no line between cards, no outline); the drop speaks the teaching offer ("Turn into a book to arrange by hand?") as before |

## PART 2 — the build, the two ruled extensions, the window (a fresh implementer; A-1232-18)

**Not done (said first):** no hosted leg has run (the window is the orchestrator's) — every RED and GREEN below is PREDICTED, PENDING the window; nothing is walked — part 1's fixes wait for the re-walk (RW1–RW9) and part 2's two extensions are code-traced only (RW10, RW11). **READY (19:21):** both trees built (`** TEST BUILD SUCCEEDED **` each), the binary checks passed, the WINDOW PLAN exact.

### LIVE STATUS (part 2)

| # | Piece | State |
|---|---|---|
| P2-0 | Reading: CLAUDE.md and its canon; the plan's ENVIRONMENT TRAPS, THE FENCE, A-1232-16 with (g), A-1232-18, THE MERGE-IN PLAN, the batch-4 READ sections, the PHASE B BRIEF; part 1's record whole; every phase-B diff whole (`a222560ed^..7dab0b2f6`); SurfaceContracts' "Lanes in a gathering" (the false-offer rule's canon line) | DONE |
| P2-1 | A-1232-18 part A, kept on the old tree: `BookDropLine.intoChapter(String?)` declared and the Book Panel's reading of it (`BookPanelBrain.dropLine`: under the chapter's name; under "unfiled") — nothing yields it on that tree | WRITTEN, NOT YET COMPILED (QUIET) — `130640de2` |
| P2-2 | A-1232-18 (1) and (2), the fix and the pins | WRITTEN, NOT YET COMPILED (QUIET) — `3c1fdc20c` |
| P2-3 | At LIFT: `build-for-testing` of the fixed tree into `DerivedData/vx1232-b4`; compile fixes, each its own commit named for its piece (a fix to a KEPT file — part A, `3024355e8`'s token and plist, `130640de2`, any test — stays on the old tree; a fix to reversed product code is reversed with it) | **DONE** — LIFT 19:07. `bft-fixed-1` FAILED on one test file (`BookDragPayloadTests`: `exportedContentTypes` needs `import CoreTransferable`) — fix `6da046b64`; `bft-fixed-2` FAILED on one (`LanedCardDropTests`: `RunLoop.run(until:)` from an async context) — fix `ee185490d`; **`bft-fixed-3` (19:12–19:14) `** TEST BUILD SUCCEEDED **`** at the code of `ee185490d`. Every product file of part 1 and part 2 compiled as written (both fixes are TEST files, kept on the old tree) |
| P2-4 | The old tree by the traps' recipe into `DerivedData/vx1232-b4-old` | **DONE** — `~/dev/variorum-vx-1232-b4-old` detached at `6da046b64`, the seven reversed (clean), `ee185490d`'s test fix applied (its tests now byte-identical to the fixed tree's); **`bft-old-1` (19:14–19:20) `** TEST BUILD SUCCEEDED **`** |
| P2-5 | The WINDOW PLAN made exact (SHAs, counts) | **DONE — READY** (below) |

### What part 2 built (one pointer per piece)

- **The chapter-whole light** — `BookDropLine.postLine`: a NOTE held over a note's row whose plan names no slot (`plan.anchor == nil` — every stamp-order drop into another chapter, and the pin boundary's anchor-less edges) answers `.intoChapter(plan.sectionID)`, never `.aboveNote` of the hovered row. The faces: `BookView.chapterHeadingDrop` lights its under-name seat for it (page and navigator); `BookView.rowDrop` outlines the page's cards of that chapter (`structure.chapterID(of:)`, read only while the line is `.intoChapter`); `navigatorNoteRow(chapterLit:)` outlines the navigator's rows (computed once per group); `unfiledHeadingDropLine` draws the "unfiled" heading's under-name line for `.intoChapter(nil)` (its top line stays `.afterChapters`'); the Book Panel draws under the chapter row's name (the panel has no outline face — the heading's line alone).
- **In-chapter no-ops light nothing** — `BookDropLine.postLine`: `.needsManualOrder` answers nil (it was `offered(hover)`, now deleted). READING R-B4P2-1 — CONFIRMED by the orchestrator at LIFT (recorded under A-1232-18): the brief's "in-chapter no-ops light nothing" is read as covering the re-place a stamp order refuses with its road (the drop moves nothing; its refusal still speaks — the laned in-lane rule, where the offer speaks and nothing lit), on cards AND on the note's own chapter heading (the same branch of the rule). Part 1 had judged that refusal lit where offered. If only the `.nothing` drops were meant, the one line `case .nothing, .needsManualOrder:` splits back and `BookDropLineRuleTests`' two nil lines for g2/garden flip. Light-class only — not a PROVISIONAL for her (A-1232-16 (g)).
- **A gathering with no lanes lights nothing** — `BookView.rowDrop` returns nil there (the page's `bookDropRow` lights `bookDrop?.lit ?? false`); the navigator row lights only in a book. Dead state removed with it: `OutlinePostRow.dropTargeted`, `OutlinePostRow.dropLights`, `BookView.postDropTarget` (each was read only by the old fallbacks). The drop and its teaching offer are unchanged.
- **Comments the diff falsified, corrected in place:** `BookStructureModel.dropLights`' doc ("Elsewhere every site lights as it always did").

### The pins (part 2)

| Suite TYPE · test | On the OLD tree (all of phase B's product reversed) | On part 1's tip (for the record; not a window leg) |
|---|---|---|
| `BookDropLineRuleTests.aStampOrderLightsTheChapterANoteJoinsAndNothingInsideItsOwn` (pure; renamed from part 1's `aStampOrderLightsTheRefusalWithItsRoadAndNothingAtItsOwnSlot`) | RED (part A's rule: `.aboveNote("w0")`, `.aboveNote("g2")`, `.underChapterName("garden")`) | RED, the same |
| `BookDropLineRuleTests.thePanelLightsTheChapterANoteJoinsInAStampOrder` (pure) | RED (`.above(note:w0)`, `.above(note:u)`, `.above(note:g2)`) | RED |
| `BookDropFaceTests.onThePageAStampOrderedBookLightsTheChapterANoteJoins` · `.inTheNavigatorAStampOrderedBookLightsTheChapterANoteJoins` (hosted) | RED (every card lit a 2-pt line at its own top; harbour's heading dark) | RED (a 2-pt line above the hovered harbour card; the re-place lit) |
| `LanedCardDropTests.onThePageACardOfAGatheringWithNoLanesLightsNothing` · `.inTheNavigatorARowOfAGatheringWithNoLanesLightsNothing` (hosted; their offer guard green on both) | RED (the card's line at its top) | RED (the rows' own `dropLights`) |

`BookDropLineRuleTests` therefore reads 9 GREEN on both trees and 2 RED on old (part 1's record said 10 green on both: the stamp test moved under part 2's rule).

### Old-tree reversal list (exact at P2-4; newest first)

Reverse ONLY the product files (`App/Variorum/Variorum/**`) of: no compile-fix commit (both, `6da046b64` and `ee185490d`, are test files — kept) · `3c1fdc20c` (part 2's fix) · `d9909fc5a` · `4afd2dc48` · `b2052653f` · `28fab62e9` · `688dbd2c1` · `e94b93de0`. KEPT: part A `a222560ed`, fix 7's part A `3024355e8` (the token, its plist declaration), part 2's part A `130640de2`, every test file, every record.

**Rehearsed (18:33, files only — no build):** a throwaway worktree detached at `266d81370`, the seven reversed newest first with `git show <c> -- App/Variorum/Variorum | git apply -R` — every one applied clean; against part A (`a222560ed`) the product then differs in exactly `BookDragToken.swift` (new), `VariorumInfo.plist` (the declaration) and part 2's part A (`BookDropLine.swift` +6, `BookPanelModel.swift` +8 −1) — the intended old tree. The throwaway removed; it is re-made at LIFT after the compile fixes.

## PART 2 — THE WINDOW, RUN (2026-12-13 20:58–21:03, the orchestrator, claim `vx-1232`, QUIET, normal host; each leg through `Tools/assert-tests-ran`)

- **O1 (old):** "✘ Test run with 44 tests in 7 suites failed after 134.067 seconds with 86 issues." — RED on EXACTLY the predicted 27, checked name-by-name (no off-list red, no on-list green, no hollow pin); 44 executed, 7/7 suites, load 2.9.
- **F1 (fixed):** "✔ Test run with 44 tests in 7 suites passed after 29.049 seconds." — 44/44; the `NavigatorListFill` minHeight risk did not bite.
- **F2 (fixed, `TEST_RUNNER_VARIORUM_LANE_FLASH_REPS=15`):** "✔ Test run with 2 tests in 1 suite passed after 28.640 seconds." — fifteen `blank=[]` lines.
- **F3, run 2026-12-13 22:01–22:13 on the MERGED tree `vx1232-b4m` (code `603200c7a`), QUIET, load 6 at start:** "━ Test run with 1155 tests in 198 suites passed after 743.189 seconds with 4 known issues." — executed 1,155, 198 of 198 suites started (the four merge-in re-run suites among them), 0 restarts, no failing test; the 4 known issues are IndexTierMetricsTests' standing ones. (A first start at 21:57 was STOPPED ~1 min in at the coordinator's correction — a phone build was still compiling; killed by its own pid, re-run clean at the machine's CLEAR.)
- After each leg: zero instances, zero `.ips`, no Problem Reporter. **The fixes are settled against the old tree.** F3 runs ONCE on the merged tree after the merge-in (dec11's agreed shape, the plan's THE MERGE-IN PLAN); the result bundles are the scratchpad's `b4-window/`.

## PART 2 — WINDOW PLAN (every leg `test-without-building` on prebuilt trees; nothing built and no source edited inside the window)

**1. The products (headless, no stage) — BUILT:**
- **FIXED** — the code of `ee185490d` (every later commit is `notes/` only: from the repo root, `git diff --stat ee185490d HEAD -- ':(exclude)notes'` must print nothing), in `App/Variorum/DerivedData/vx1232-b4` (part A's tree, incremental): `cd ~/dev/variorum-vx-1232/App/Variorum && xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1232-b4`. Built: `bft-fixed-1` FAILED (one test file — `6da046b64`), `bft-fixed-2` FAILED (one test file — `ee185490d`), **`bft-fixed-3` 19:12–19:14 `** TEST BUILD SUCCEEDED **`** — the final fixed tree. No new warning in a phase-B file (the three `outlineSpace` Sendable-closure warnings in `BookView.swift` are batch 5's and older). Run description `DerivedData/vx1232-b4/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun`.
- **OLD** — `~/dev/variorum-vx-1232-b4-old`, a throwaway worktree detached at `6da046b64`, the seven product commits reversed newest first — every one applied clean:
  ```zsh
  P=App/Variorum/Variorum
  for c in 3c1fdc20c d9909fc5a 4afd2dc48 b2052653f 28fab62e9 688dbd2c1 e94b93de0; do git show $c -- $P | git apply -R; done
  git show ee185490d -- App/Variorum/VariorumTests/LanedCardDropTests.swift | git apply   # the later test fix, kept
  ```
  KEPT on it: every test file as the fixed tree has it (`diff -rq` of the two `VariorumTests/` folders: no difference); part A `a222560ed`; fix 7's part A `3024355e8` (`BookDragToken.swift` and its plist declaration); part 2's part A `130640de2`. **Checked after the reversal:** against `a222560ed` the product differs in exactly `BookDragToken.swift` (new), `VariorumInfo.plist` (+10) and `130640de2`'s two files (`BookDropLine.swift` +6, `BookPanelModel.swift` +8 −1). Its DerivedData `App/Variorum/DerivedData/vx1232-b4-old` (in THIS worktree) made with only `SourcePackages/` APFS-copied from `vx1232-b4`, `workspace-state.json` repointed (its own packages; the local package at the throwaway worktree); no build database. **Built: `bft-old-1`, 19:14–19:20, `** TEST BUILD SUCCEEDED **`**:
  `cd ~/dev/variorum-vx-1232-b4-old/App/Variorum && xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath ~/dev/variorum-vx-1232/App/Variorum/DerivedData/vx1232-b4-old`
- **Binary checks after both builds — PASSED (19:21):** each `.xctestrun` (FIXED 19:14:21, OLD 19:20:05, each written by its own build) names only its own tree's sources (`~/dev/variorum-vx-1232` ×4; `~/dev/variorum-vx-1232-b4-old` ×4). Each test binary (FIXED 19:14:20, OLD 19:20:03) holds the pins' strings once each — `R-1233-18 END`, `the premise: the book reads in a stamp order`, `a card of a gathering with no lanes lights nothing` — and no probe string (`ZZ<digits>`, `ZZVX`: 0; no scratchpad folder). Demangled `Variorum.debug.dylib` private symbols, FIXED / OLD: `BookView.navigatorNoteRow(_:indented:bookLine:chapterLit:)` 1 / 0 and `navigatorNoteRow(_:indented:)` 0 / 1; `BookView.chapterHeadingDrop(_:line:hover:face:)` 1 / 0 and `chapterHeadingDrop(_:state:face:)` 0 / 1; `BookView.rowDrop(_:dropLine:litLane:)`, `litLane(by:)`, `bookDropLine(_:)`, `endZoneDrop(line:hover:face:reach:)`, `endZoneLit(_:)`, `dropHover(_:_:)`, `laneRowHover(_:_:)`, `View.unfiledHeadingDropLine(_:tokens:probe:)` present / absent.
- **After the window:** `git worktree remove --force ~/dev/variorum-vx-1232-b4-old` (the OLD products in `DerivedData/vx1232-b4-old` kept until the re-walk is read).


**2. Preconditions at the GO and after EVERY leg** (the earlier batches' list): zero Variorum instances by path (`pgrep -lx Variorum`; `pgrep -lf "MacOS/Variorum$"`; the installed app's folder only ever bracketed, `/Applications/[V]ariorum.app/Contents/MacOS`); `git status --porcelain` shows nothing of this batch's; `uptime` and other `xcodebuild`/`swift-build`/`swift-frontend`; the count of new `~/Library/Logs/DiagnosticReports/Variorum-*.ips`; `pgrep -fl "Problem Reporter"`; the frontmost app.

**3. The commands** (zsh, from `~/dev/variorum-vx-1232/App/Variorum`; `W` a fresh session-scratch folder; each leg in its own session — perl `POSIX::setsid` — polled in calls well under three minutes):

```zsh
X=DerivedData/vx1232-b4m/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
# X repointed 2026-12-13 21:55: F3 runs ONCE on the MERGED tree (dec11's agreed shape; vx1232-b4 ran O1/F1/F2 and was deleted for disk; its result bundles are the window's record).
XO=DerivedData/vx1232-b4-old/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
pins=(BookDropFaceTests BookPanelDropLineTests LanedCardDropTests BookDragPayloadTests BookDropLineRuleTests
  ChapterDropLineTests DragTypeDeclarationTests)
pins=(${pins/#/-only-testing:VariorumTests/})
flash=(-only-testing:VariorumTests/LanePlusFlashTests)
reg=(
  AddToBookMintTests ArrivalArmsTests ArrivalsDoorPlacementTests AscentKindWordsTests BindDoorTests BookAnchorTests
  BookArchivedLineTests BookArrivalsReviewTests BookArrivalsTests BookAscentDeclarationTests
  BookCardHeightStabilityTests BookCardTagsTests BookCarryLiveBlockTests BookCarryTests BookcaseDragFaceTests
  BookChooserOrderTests BookCollectingDoorsTests BookCopyFamilyTests BookDropTests BookEditHereRiderTests
  BookFilterBarTests BookFocusFoldTests BookFoldDisclosureTests BookFootDoorsTests BookHeightManifestTests
  BookIndexCarryAnchorTests BookIndexCarryBlockTests BookIndexColumnHeightsTests BookIndexEditingTests
  BookIndexLandingTests BookIndexTakesTests BookIndexToOutlineBlockLandingTests BookIndexToOutlineCarryTests
  BookLanesFacesTests BookLeavingRegistryTests BookLeavingSavepointTests BookListAIMarksFaceTests
  BookListAIMarksHoldTests BookListAIMarksHostTests BookListAIMarksMountedTests BookListModeRulesTests
  BookListMountedTests BookListPanelMountedTests BookListPanelRuleTests BookListPanelStateTests
  BookListPanelWidthTests BookListRowsTests BookListSelectionTests BookListTagsSwitchPlaceTests
  BookListTitleClickTests BookMastheadFitsItsColumnTests BookMastheadModeRowMountedTests BookMastheadModeRowRuleTests
  BookMastheadMountedTests BookMastheadRowHeightTests BookMastheadSourceTests BookMastheadStableWidthsTests
  BookMintArrivalTests BookMintDoorsLandSourceTests BookMintLandingTests BookNamePerWingDoorTests
  BookNavigatorFloorTests BookNavigatorFollowTests BookNavigatorViewedPairTests BookNoteBoxOpenDoorTests
  BookNoteBoxSubjectTests BookNoteStepTests BookNoteTitleMenuTests BookOpenDoorMountTests BookOpenDoorRuleTests
  BookOpenDoorShellTests BookOraclesOwnershipTests BookOrderConversionTests BookOrderDialNamesTests
  BookOrderDialSavesTests BookOutlineCostTests BookOutlineFacesTests BookOutlineHeightsTests BookOutlineLandingTests
  BookOutlineRowsTests BookOutlineTravelTests BookOutlineViewedTests BookPageKeepHomeTests BookPanelActingTests
  BookPanelBrainTests BookPanelDeclarationTests BookPanelDragGateTests BookPanelMCPMarksTests
  BookPanelOpenNoteMarkTests BookPinBoundaryTests BookPinRegistryTests BookPinStoreTests BookPlaceMemoryTests
  BookReadMintSourceTests BookReadMintTests BookReadTitlesTests BookRedesignMountTests BookRenameRepaintTests
  BookSearchTests BookSettingsSheetTests BookStateDoorsTests BookStructureModelTests BookTagChordTests
  BookTagsSwitchHostsTests BookTagsSwitchPlaceTests BookTagsSwitchTests BookViewDropGateTests BookViewTests
  BookWindowRoadTests CalloutEmojiPickerTests CalloutSwatchTests CapabilityRegistryTests CompareLeavingSavepointTests
  ConfirmCommaWordsTests DebugOracleTwoWindowTests DivergeDoorTests DocumentImportDoorTests DuplicateBookNameDoorTests
  EditorRouterActiveTests EmptyBookFirstMintTests EmptyLaneDropTests GatheringRuleGateTests IndexClickCaretTests
  IndexLandingCaretTests IndexTierMetricsTests InlineEditorWidthReflowTests JournalBooksTests LandingAuthorityTests
  LandingFloorTests LandingSignpostTests LaneDropLineTests LaneEditFacesTests LaneMintFacesTests LaneMoveFacesTests
  LaneReorderTests LaneTagsSwitchTests ListLaneRowDropTests MCPSharedIconClickTests MCPSharedRowsRulesTests
  MCPSharedRowsTests MembershipChoiceTests MintArrivalScrollTests ModesSherlockMeasureTests NavigatorReadRowsTests
  NewNoteInBookTests NoteBoxCompositionTests NoteBoxCopyTests NoteBoxGeometryTests NoteBoxHeightTests NoteBoxSlotTests
  NoteBoxStateTests OutlineCollapseFaceTests OutlineExpandPageTests OutlineFirstHeadingGapTests
  OutlineLandingTeardownTests OutlinePlaceKeepingTests OutlineRoomTests OutlineWritingSurfaceTests OwnershipBadgeTests
  PageDomainTests PagedReadViewTests PagePaginatorTests PaneBookBlurTests PaneLineMetricsScopeTests
  PrivateMarkFaceTests ProseGutterTests ReadingFlowLandingTests ReadingFlowTitlesPlaceTests ReadNoteLandingTests
  ReadPageRoomTests RemoveReleaseDoorTests ScrubAndOutlineTests SharedMarkDoorTests ShellChromeTests
  SidebarNoteBoxDoorFacesTests SidebarNoteBoxTakesCellClickTests SpreadBookViewTests SurfaceSizeMemoryTests
  TagColorDoorTests TagColorFacesTests TagMatchListOverPageTests TagPathHeadingIdentityTests TourClosingCardTests
  TourEndCardAsideGateTests TourEndCardTests TourEngineTests TourEntryTests TourPoolTuckTests TourScriptTests
  TourSpotlightTests TutorialCurrencyTests TutorialMCPChapterTests VocabularySweepTests VX1134TagNameInkTests
  VX1157UnusedTagLanesTests VX889GatheringMintWingTests
)
reg=(${reg/#/-only-testing:VariorumTests/})
# regm (2026-12-13 21:55) = reg + the merge-in's four re-run suites, for the one merged-tree leg.
regm=($reg -only-testing:VariorumTests/CapabilityRegistryTests -only-testing:VariorumTests/ShellChromeTests -only-testing:VariorumTests/DragTypeDeclarationTests -only-testing:VariorumTests/WingsPaneTests)
regm=(${(u)regm})
# normal:  xcodebuild test-without-building -xctestrun "$X|$XO" -destination 'platform=macOS' \
#            -resultBundlePath "$W/<leg>.xcresult" "${sel[@]}" 2>&1 | tee "$W/<leg>.log"; print -r -- "xcodebuild exit: ${pipestatus[1]}"
# then:    ../../Tools/assert-tests-ran "$W/<leg>.xcresult" "$W/<leg>.log" --expect-at-least <N>
```

`pins` is the phase's five pin suites and its two guard suites: **44 `@Test` declarations** (`BookDropFaceTests` 14 · `BookPanelDropLineTests` 4 · `LanedCardDropTests` 6 · `BookDragPayloadTests` 3 · `BookDropLineRuleTests` 11 · `ChapterDropLineTests` 3 · `DragTypeDeclarationTests` 3). `flash` is the lane "+" flash guard (2). `reg` is every top-level suite type of the 112 test files that name a type or a source file phase B changed (`BookView`, `BookView.swift`, `BookStructureModel`, `BookLanes`, `BookPanelView`, `BookPanelModel`, `BookPanelBrain`, `LaneDropTarget`, `LaneDropProbe`, `LaneDropSite`, `BookDropLine`, `BookDragToken`, `LaneDragSource`, `BookListView`, `NavigatorListFill`, `VariorumInfo`/`UTExportedType`, `BookPanelDropProbe`, `chapterLanding`, `postDropChanges`, `Features/BookView`) ∪ the brief's named (`CapabilityRegistryTests`, `ShellChromeTests`, `ListLaneRowDropTests`, `LaneDropLineTests`, `MintArrivalScrollTests`, `BookOutlineCostTests`, `OutlineExpandPageTests`, `OutlineCollapseFaceTests`) ∪ the lane and gathering suites (`BookLanesFacesTests`, `EmptyLaneDropTests`, `LaneEditFacesTests`, `LaneMintFacesTests`, `LaneMoveFacesTests`, `LaneReorderTests`, `LaneTagsSwitchTests`, `GatheringRuleGateTests`, `VX1157UnusedTagLanesTests`, `VX889GatheringMintWingTests`, `BindDoorTests` — the teaching offer) ∪ the book page's keep and landing suites a symbol grep misses (`BookAnchorTests`, `BookCarryTests`, `BookChooserOrderTests`, `BookFilterBarTests`, `BookHeightManifestTests`, `BookNavigatorFloorTests`, `BookOutlineHeightsTests`, `BookReadTitlesTests`, `BookWindowRoadTests`, `DivergeDoorTests`, `PaneBookBlurTests`, `ReadNoteLandingTests`, `ScrubAndOutlineTests`, `BookPageKeepHomeTests`, `OutlinePlaceKeepingTests`, `BookOutlineFacesTests`, `BookOraclesOwnershipTests`, `BookcaseDragFaceTests`) — **minus** `pins`' seven and `LanePlusFlashTests` (each in its own leg): **196 types, 1,141 `@Test` declarations** (derived mechanically over every file under `VariorumTests/` but the ignored scratchpad, extensions counted to their types; every name a TOP-LEVEL type; none of the six env-gated suites batch 5 met is in it). Known issues: `IndexTierMetricsTests`' standing four.

**4. The legs, in order** (OLD first). No leg takes the screen's front: every one is the normal host.

| Leg | Products · selection · knobs · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1** — the pins RED ON OLD | `XO` · `pins` · — · 44 | "✘ Test run with 44 tests in 7 suites failed after … with ≥ 27 issues"; `assert-tests-ran` exits 1 (RED). **Exactly these 27 tests fail:** `BookDropFaceTests` — all 14 (part 1's twelve: `onThePage…`/`inTheNavigator…` × `ANoteRowLightsOnlyWhereTheDropChangesTheOrder` · `AChapterOverANotesRowLightsTheBoundaryItLandsAt` · `AChapterHeadingLightsOnlyWhereItsDropActs` · `TheEndZoneDrawsItsLineOverTheZone` · `ANoteOverTheEndZoneLightsWhereItLands`, and `theNavigatorsEndZoneTakesTheWholeRoomUnderTheLastRow`, `thePagesEndZoneReachesUpToTheLastRow`; part 2's two: `onThePageAStampOrderedBookLightsTheChapterANoteJoins`, `inTheNavigatorAStampOrderedBookLightsTheChapterANoteJoins`) · `BookPanelDropLineTests` — 3 (`aNoteOverAChapterRowLightsUnderTheChaptersName`, `aNoteLightsNothingWhereTheDropChangesNothing`, `aChapterOverANotesRowLightsTheBoundaryItLandsAt`) · `LanedCardDropTests` — all 6 (`onThePageACardOfAnotherLaneLightsThatLane`, `inTheNavigatorARowOfAnotherLaneLightsThatLane`, `onThePageACardOfTheNotesOwnLaneLightsNothing`, `inTheNavigatorARowOfTheNotesOwnLaneLightsNothing`, `onThePageACardOfAGatheringWithNoLanesLightsNothing`, `inTheNavigatorARowOfAGatheringWithNoLanesLightsNothing`) · `BookDragPayloadTests` — 2 (`everyBookDragHandsADeclaredToken`, `noBookTargetTakesAString`) · `BookDropLineRuleTests` — 2 (`aStampOrderLightsTheChapterANoteJoinsAndNothingInsideItsOwn`, `thePanelLightsTheChapterANoteJoinsInAStampOrder`). GREEN: `BookPanelDropLineTests.aNoteDroppedOnAChapterRowJoinsItAtItsTop`, `BookDragPayloadTests.theTokenIsNeverText`, `BookDropLineRuleTests`' other nine, `ChapterDropLineTests` 3 of 3, `DragTypeDeclarationTests` 3 of 3. **A pin GREEN here is HOLLOW: recorded, never "fixed".** (Slow by design: an awaited line that never draws on the old tree waits its full settle, ≈ 6 s each) | ≈ 5 |
| **F1** — the pins GREEN ON FIXED | `X` · `pins` · — · 44 | "✔ Test run with 44 tests in 7 suites passed"; the `R-1233-18 END (page|navigator)` lines show the zone unmoved while lit | ≈ 3 |
| **F2** — the flash guard at 15 presses, FIXED | `X` · `flash` · `TEST_RUNNER_VARIORUM_LANE_FLASH_REPS=15` · 2 | "✔ Test run with 2 tests in 1 suite passed"; 15 `VX-1148 FRAMES` lines, every one `blank=[]` (the drop targets' rows must not bring the flash back) | ≈ 1 |
| **F3** — every suite that reads a file phase B changed, FIXED | `X` · `reg` · — · 1100 | "Test run with 1141 tests in 196 suites passed after ≈ 800 s with 4 known issues" (`IndexTierMetricsTests`' standing four); no failure; `skipped:` lines read. **Watched in it:** `CapabilityRegistryTests`, `ShellChromeTests`, `DragTypeDeclarationTests`' siblings (the declared type — the merge-in's three), `ListLaneRowDropTests` and `LaneDropLineTests` (the target's new type: a List row and a lane heading take only the book's token), `BookOutlineCostTests` (one hover state per face re-renders the body while a drag hovers — never at rest), `BookNavigatorFollowTests` and `BookNavigatorFloorTests` (the navigator's rows now stand in at least the list's visible height — `NavigatorListFill`), the source-walk suites that read `BookView.swift`'s drag spellings (`EmptyLaneDropTests`, `BookFootDoorsTests`, `BookMintDoorsLandSourceTests`, `BookReadMintSourceTests`, `VocabularySweepTests`) | ≈ 15 |

**5. Order and length:** O1, F1, F2, F3 — ≈ 24 minutes of legs, ≈ 30 with the checks. **QUIET preferred** for O1, F1 and F3 (mounted pages, real pointer events in the book suites) and for F2 (a frame sampler).

**6. After the window (no stage):** the throwaway worktree removed (`git worktree remove --force ~/dev/variorum-vx-1232-b4-old`; the OLD products kept until the re-walk is read); every leg's own line written into this record against its prediction.

## MERGE-IN — `origin/main` (Wings) into this branch (the merge-in implementer; the plan's THE MERGE-IN PLAN)

**Not done (said first):** the merged tree is NOT YET BUILT — the coordinator's STAGE QUIET held every build until LIFT; no hosted run (F3 and the merge-in legs — `CapabilityRegistryTests`, `ShellChromeTests`, `DragTypeDeclarationTests` — are the orchestrator's next window); no stage claim, no app launch. VX-1335 untouched (it needs the tag fold's resolver, not on main); the fold's F3 hunk in `BookSettingsSheet.lanesSection` untouched (the fold has not merged). `notes/KnownFlakes.md` needed nothing (Takes & Compare has not merged; Wings did not touch the file).

### LIVE STATUS (merge-in)

| # | Piece | State |
|---|---|---|
| M0 | Reading: CLAUDE.md and its canon; the plan's THE MERGE-IN PLAN, THE FENCE (A-1232-7's answered asks), ENVIRONMENT TRAPS, A-1232-16, A-1232-18, LIVE STATUS; this record whole (PART 2: the declared types and the pins) | DONE |
| M1 | `git merge origin/main` — main at `cd9fb0cb1` (verified: `git log origin/main -1`); three conflicts resolved, both sides whole; ONE merge commit | DONE — `a18428467` (parents `3a2ed9b65`, `cd9fb0cb1`), pushed |
| M2 | The hand-read: the plist's drag types, `Registry/Capability.swift`, `CapabilityRegistry.swift`, and each side's API use against the other's changes | DONE — no collision (below) |
| M3 | The two "Home first" comments, corrected in place for the merged tree | DONE — `c7b267d89`, pushed |
| M4 | This section | DONE (this commit) |
| M5 | At LIFT: `build-for-testing` of the merged tree into `App/Variorum/DerivedData/vx1232-b4m`; compile fixes, each its own commit | **DONE** — LIFT 21:18 (the coordinator's; headless only, a walk holds the screen). `bft-b4m-1` 21:18:53–21:28:35 `** TEST BUILD SUCCEEDED **` at `603200c7a` with NO compile fix (below, THE BUILDS AT LIFT) |
| M6 | At the same LIFT: a MAIN-REFERENCE product — main exactly as merged in (`cd9fb0cb1`), built in a throwaway detached worktree into `App/Variorum/DerivedData/vx1232-mainref`, for her settled gate exception (main's own product must fail the find-bar test alone, three launches, if it is the whole-Mac run's only red) | **DONE** — `bft-mainref-1` 21:29:01–21:40:07 `** TEST BUILD SUCCEEDED **`, no fix (main's code untouched); the throwaway worktree removed, the products kept (below) |

### What conflicted and how each resolved

Main brought 126 files (Wings, VX-1086). Five files changed on both sides since the merge base `6a5aeebcb`; three conflicted, all one shape — both efforts declared new drag types — and each resolution keeps both sides whole, ours first, then main's:

- **`App/Variorum/VariorumInfo.plist`** — `UTExportedTypeDeclarations` keeps `io.lduarte.variorum.reorder-row` (batch 3, VX-1274/VX-1275), `io.lduarte.variorum.book-item` (phase B, fix 7) and `io.lduarte.variorum.wing-card` (Wings, VX-1088). `plutil -lint`: OK.
- **`App/Variorum/VariorumTests/DragTypeDeclarationTests.swift`** — `tokens` keeps `ReorderRowToken`, `BookDragToken` and `WingCardDragToken`, each with its own side's comment.
- **`App/Variorum/VariorumTests/CapabilityRegistryTests.swift`** — `theContextMenusRenderExactlyTheDeclaredContextDoors`' union keeps `BookSettingsSheet.contextMenuCapabilities` and `MintGatheringSheet.contextMenuCapabilities` (`[.moveLaneUp, .moveLaneDown]`) and `WingsPane.contextMenuCapabilities` (`[.reorderWing]`). Main's second hunk in the file (`WingsPane.surfaceCapabilities` in the surface union) merged clean.
- **`Registry/Capability.swift`, `Registry/CapabilityRegistry.swift`** — merged clean (ours: comment lines on the lane acts; main's: five Settings ▸ Wings ids, `showAllWings`, the ⌘1–⌘9 comment).

### The hand-read (on the merged tree)

- **The plist's drag types:** seven identifiers, each declared ONCE, each `UTTypeConformsTo` exactly `public.data`; the sources' `UTType(exportedAs:)` name exactly the same seven, once each (`App/Variorum/Variorum` and `App/Variorum/Shared`); no `UTImportedTypeDeclarations` on either side. **Left for the run's final comment pass, not edited here:** the comment leading the declarations lists where the app's drags are used and now names Settings ▸ Wings (main's edit) but not this branch's two (the sheets' reorder lists, a book's own drags), and it still says `DragTypeDeclarationTests` "pins all three". Both are this branch's omissions, older than the merge, and the list never claimed to be exhaustive.
- **The registry:** `CapabilityID` has 261 cases, all distinct; `CapabilityRegistry.all` declares 261 ids, each exactly once, and the two sets are equal — no case was dropped and none is declared twice. The lane acts (`renameLane` … `addLanesForTagFamily`) and main's six new ids (`reorderWing`, `setWingColor`, `setWingInAllWings`, `setWingInAllStarred`, `setStarredScope`, `showAllWings`) each appear once. **No two acts claim one door:** the gathering sheets render `moveLaneUp` / `moveLaneDown` (verbs `BookLanesCopy.moveUpVerb` / `moveDownVerb`, `.contextMenu`, book scope); Settings ▸ Wings renders `reorderWing` (verb "Move Wing", `.surface` + `.contextMenu`, app scope). Different ids, renderers and verbs; neither side added a shortcut label.
- **Cross-side API use:** none of this branch's added lines call an API main changed (`WingsModel`'s init, `SearchScope`, `TagSwatchFace` / `TagColorDoor`, `StarTarget`, the search queries' `wingID` plumbing). Main's added lines call this branch's changed `TagsViewModel.message(_:)` (new `Features/Library/LibraryCatalogTagActs.swift`), `OpsRefusalCopy.message(for:)` and `OpsRefusalCopy.sentence(for:roads:)`; all three have the same signatures on the merged tree. One consequence, for the orchestrator: a non-operations failure in the Library's tag acts now reads the Mac's plain sentence through `OpsRefusalCopy.macPlainWords(for:)` (P-1232-B5-4, VX-1196), not "Operation failed: …". That matches VX-1196's intent, and no main test pins the old words (searched).
- **Compile:** NOT CHECKED — no build before LIFT (M5).

### The two comments (C) — before and after

On the merged tree both doors list from `WingsModel.destinations(from:)`, which filters `WingsModel.rows`: her order through `WingOrder` (`Sources/VariorumCore/Domain/WingOrder.swift`), with Home first only until she places it. "Home first" was no longer true, so both comments now use the words Wings' own comments use (`WingsModel.rows`, `WingNumberKeys`, `QuickNoteView`, the ⌘1–⌘9 capability):

- `App/Variorum/Variorum/Core/Views/BookRowMenu.swift` (`.moveToWing`):
  - before: `// 13i-d U5b: the other wings from the book's OWN wing, Home first.`
  - after: `// 13i-d U5b: the other wings from the book's OWN wing, in her order` / `// (\`WingOrder\` — Home first until she places it).`
- `App/Variorum/Variorum/Features/BookView/BookSettingsSheet.swift` (`wingDestinations(for:wings:)`'s doc):
  - before: `/// VX-829: the wings the row offers — every OTHER wing than the book's` / `/// own, Home first, and none at all while the door cannot act` / `/// (\`WingBookMoveDoor.drawn\`, the Bookcase row's one rule — P-2).`
  - after: `/// VX-829: the wings the row offers — every OTHER wing than the book's` / `/// own, in her order (\`WingOrder\` — Home first until she places it), and` / `/// none at all while the door cannot act (\`WingBookMoveDoor.drawn\`, the` / `/// Bookcase row's one rule — P-2).`

Only the false clause changed. `BookRowMenu`'s line keeps its `13i-d U5b` batch id, which CLAUDE.md's comment rule bars; it is named here for the final comment pass, not removed in a merge-in.

### FOR THE ORCHESTRATOR (merge-in)

1. **The re-run owed on the merged tree** (THE MERGE-IN PLAN): `CapabilityRegistryTests`, `ShellChromeTests` and `DragTypeDeclarationTests`, plus F3. `WingsPaneTests` names `WingCardDragToken` and `CapabilityRegistry.all`, and the context-menu union now includes `WingsPane`, so Wings' own pane suite is a natural extra.
2. **Seen on main's ground, not touched (for dec11 / Wings):** other "Home first" sentences remain in MCP files — `Features/MCP/MCPGrantPicker.swift`, `MCPGrantSheet.swift`, `MCPDoor.swift`, `Sources/VariorumCore/Queries/MCPGrantPlaces.swift`, `Sources/VariorumMCP/MCPReadTools.swift`, `MCPToolCatalog.swift`. Where read (`MCPGrantPlaces.wingChoices`), the code does put Home first unconditionally, so "Home first" is still true there; but "then every live wing in switcher order" now names an order the switcher no longer uses, because the switcher places Home by her choice. Whether the grant lists should follow `WingOrder` is Wings' or her call.
3. **For the final comment pass:** the plist's leading comment (above) and the `13i-d U5b` id on the corrected `BookRowMenu` line.

### THE BUILDS AT LIFT (headless; nothing launched, nothing hosted)

- **MERGED** — the code of `603200c7a` (the merge `a18428467` + the comments `c7b267d89`; later commits are `notes/` only). `App/Variorum/DerivedData/vx1232-b4m`, made with only `SourcePackages/` APFS-copied (`cp -cR`) from `vx1232-b4` and `workspace-state.json`'s four DerivedData paths repointed to `vx1232-b4m` (the local package stays this worktree); no build database. `cd ~/dev/variorum-vx-1232/App/Variorum && xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1232-b4m` — **`bft-b4m-1` 21:18:53–21:28:35, `** TEST BUILD SUCCEEDED **`, exit 0, zero `error:` lines, NO compile fix needed.** Products: `DerivedData/vx1232-b4m/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` (21:28; names only `~/dev/variorum-vx-1232`), `Debug/Variorum.app` (bundle id `io.lduarte.Variorum.debug`, `codesign -v` OK) with `PlugIns/VariorumTests.xctest` (21:28:30). The built `Info.plist` declares the seven drag types in the source plist's order; the debug dylib exports `WingCardDragToken`, `BookDragToken`, `ReorderRowToken`, `WingsPane` and `BookDropLine` symbols (both sides' code is in it); the test binary holds no probe string (`ZZ<digits>`/`ZZVX`: 0; the scratchpad folder empty).
- **MAIN-REFERENCE** — main exactly as merged in, `cd9fb0cb1`, no edit of any kind. A throwaway worktree `~/dev/variorum-vx-1232-mainref` (`git worktree add --detach … cd9fb0cb1`). Its DerivedData `App/Variorum/DerivedData/vx1232-mainref` lives in THIS worktree and was made with only `SourcePackages/` APFS-copied from `vx1232-b4`. `workspace-state.json` was repointed: its four DerivedData paths to `vx1232-mainref`, and the local package entry's identity, location, path and subpath to `variorum-vx-1232-mainref` (the `-b4-old` recipe). No build database. Neither side changed `Package.swift`, `Package.resolved` or the project, so the cloned packages are main's own pins. The command: `cd ~/dev/variorum-vx-1232-mainref/App/Variorum && xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath ~/dev/variorum-vx-1232/App/Variorum/DerivedData/vx1232-mainref`. **`bft-mainref-1`, 21:29:01–21:40:07: `** TEST BUILD SUCCEEDED **`, exit 0, zero `error:` lines.**
  - **Products:** `DerivedData/vx1232-mainref/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` (21:40); `Debug/Variorum.app` (bundle id `io.lduarte.Variorum.debug`, `codesign -v` OK); `PlugIns/VariorumTests.xctest` (21:40:00).
  - **It is main's product:** the xctestrun names only `~/dev/variorum-vx-1232-mainref`. The built `Info.plist` declares main's five drag types (no `reorder-row`, no `book-item`). The debug dylib has `WingCardDragToken` and none of `BookDragToken`, `ReorderRowToken` or `BookDropLine`.
  - **The test is there:** the test binary holds `commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus`, a test of `TakesFindBoardTests`.
  - **The worktree is gone, the products are kept:** `git worktree remove --force ~/dev/variorum-vx-1232-mainref` ran after a clean `git status`.
  - **What still runs:** the xctestrun's `SourceFilesCommonPathPrefix` and `SourceFiles` keys name the removed worktree. They are source metadata and running does not need them. The find-bar test reads nothing from disk; I checked its file, which has no `#filePath` and no file read. A suite that walks the sources through `#filePath` (for example `DragTypeDeclarationTests`' scan) would find no sources on this product, so it serves the find-bar test alone, as asked.

## THE R2-1 RED PRODUCT (2026-12-13 ~23:40, the orchestrator's instrument)

Round 2's pin `aFrozenBookLightsNothing` rides no earlier product, so its old side is a dedicated build: the throwaway worktree `~/dev/variorum-vx-1232-r21-old` at the branch tip with ONLY the R2-1 guard reversed (`git show 3348841cb -- …BookDropLine.swift | git apply -R`; verified 0 guard lines, the pin kept), packages cloned and repointed, built `build-for-testing` into `…/vx1232-r21-old` ("TEST BUILD SUCCEEDED"). Its legs, in any window before the gate: **R2-O** — `BookDropLineRuleTests` on the r21-old products, expect the ONE new test red and the suite's other eleven green; **R2-G** — the same suite green on the GATE's own tree. The worktree and products go at the closeout tidy.

**R2-O, RUN (2026-12-13 23:28, claim `vx-1232`, 6 min):** "✘ Test run with 13 tests in 1 suite failed after 0.005 seconds with 4 issues." — the one red is `aFrozenBookLightsNothing` (four assertions, four issues), the other twelve green on the reversed-guard products. **Red-on-old proven**; R2-G (the same suite green) rides the gate tree's window.

## THE DELTA WINDOW, RUN (2026-12-13 22:49–22:56, the orchestrator, claim `vx-1232`, QUIET, load 2.4–2.8 at the legs' starts; each through `Tools/assert-tests-ran`)

- **O1′ (the red tree `b4f-old`):** "✘ Test run with 43 tests in 6 suites failed after 26.923 seconds with 24 issues." — RED on EXACTLY the eight pins by name, the other 35 green; no hollow pin (`expandAllMountsOnlyTheSurfacesTheNearBandReaches` red on old included).
- **F1′ (fixed):** "✔ Test run with 43 tests in 6 suites passed after 26.981 seconds." — and the measurement line `R1-1 EXPAND ALL: cardsInBand=37 firstTurn=6 settled=16` (the first turn mounts 6 surfaces against 37 cards in the band).
- **F2′ (fixed):** "✔ Test run with 2 tests in 1 suite passed after 28.363 seconds." — fifteen `blank=[]` lines.
- **F3′ (fixed, `regf` 72 types):** "✔ Test run with 578 tests in 72 suites passed after 312.953 seconds." — 72 of 72 suites, no failing test.
- Zero instances, zero `.ips`, no Problem Reporter after each leg. **Round 1's fixes, the fold's merge-in and VX-1335 are settled hosted.** The throwaway worktree `…-b4f-old` goes after the re-walk is read (the products kept until then).

## ROUND 1 FIXES, THE SECOND MERGE-IN (the tag fold) AND VX-1335 (a fresh implementer; the plan's THE LADDER, ROUND 1 — the dispositions are binding)

**Not done (said first):** no hosted run, no stage claim, no app launch by this session — every RED and GREEN below is PREDICTED, PENDING the orchestrator's window; the re-walk (R1-3) and the lane-drag timing row (R1-6) are the orchestrator's. Not made, by the brief's scope (FOR THE ORCHESTRATOR, below): the Lanes section's two add doors and the rule editor's lane title, lane-save receipt and name prompt still match a lane's stored ids (the same class as VX-1335); the Collecting sentences' colour of a retired term; `ShelfViewModel`'s four raw refusal lines (R1-2's siblings, ticketed); the `OutlineRunRow` rename (the final comment pass). Every piece was written under the QUIET without a compile; the GAP build (X10) is its first compile.

### LIVE STATUS (round 1 fixes)

| # | Piece | State |
|---|---|---|
| X0 | Reading: CLAUDE.md and its canon; the plan's THE LADDER (ROUND 1's table), A-1232-16 with (g), A-1232-18, THE FENCE, ENVIRONMENT TRAPS, THE MERGE-IN PLAN; this record whole; the fold's record on main (`notes/plans/vx-1186-execution-plan.md` — BATCH 2's deliverables 2 and 4 and "Face lines owed"; `notes/plans/vx-1186-ladder-r1-opus.md` — MINOR-3); VX-1335's description (Linear, read) | DONE |
| X1 | A — `git merge origin/main` (main at `ca4b76e09`: the fold's merge `3fa5cc415` plus four notes-only commits after it — checked: `git diff --stat 3fa5cc415 origin/main` names only `notes/`) | DONE — `6beb495fa`, merged clean, pushed. `RuleEditor.swift`, the one code file both sides changed, read whole after the merge (below) |
| X2 | B — VX-1335 + the colour halves | DONE — oracle `7b9b38feb` (kept on the red tree), fix + pins `a391f2bde` |
| X3 | C — R1-1 | DONE — `f9d46b8e8` |
| X4 | D — R1-2 | DONE — `3c8c88772` |
| X5 | E — R1-4 | DONE — `5845f0907` |
| X6 | F — R1-5 | DONE — seam `8d2ab3f4c` (inert, kept on the red tree), fix + pins `f7799aefc` |
| X7 | G — R1-7 | DONE — `1261ccdbf` |
| X8 | H — R1-8's two ids | DONE — `f5c019557` |
| X9 | I — this record and the WINDOW PLAN | DONE (this commit; the build lines filled at X10) |
| X10 | J — at GAP (22:14): `vx1232-b4f`, then its red tree `vx1232-b4f-old` | FIXED BUILT — **`bft-b4f-1` 22:18:59–22:30:40 `** TEST BUILD SUCCEEDED **`, exit 0, NO compile fix** (every piece compiled as written; the only warnings in a touched file are `BookView.swift`'s three older `outlineSpace` Sendable-closure lines). Binary checks passed (below). **OLD: `bft-b4f-old-1` 22:31:11–22:37:35 `** TEST BUILD SUCCEEDED **`**, exit 0. **READY** — both trees built; the window plan exact. The coordinator's QUIET from 22:36 held every later act (no build, no test) |

### The merge-in's hand-read (`RuleEditor.swift`, whole, on the merged tree)

The fold's lines (`outflowRoots`, read through `Queries.liveRootIDs` over the stored outflow; `liveTagIDs` counting a retired entry whose survivor is live; `outflowLabel` and the save's member offer naming the survivor) and this branch's lines (`mintLaneOrder`, `quickPathLanes`, the two `moveQuickPathLane` doors, the mint's lanes in the sheet's order) touch different functions and different state: the mint mode has no stored reading, so no fold reaches its draft, and the stored-reading load never reads the mint's order. No semantic collision. Every other file the fold changed is one this branch never touched (`git diff --name-only` of the two sides: `RuleEditor.swift` alone in common).

### ROUND 1's fixes, one by one

| Finding | Commit(s) | The mechanism, traced | The fix | The pin · red on old, how |
|---|---|---|---|---|
| **VX-1335** + R1-M3's two colour halves (the fold's F3, as the second merger) | `7b9b38feb` oracle (kept), `a391f2bde` fix + pins | Gathering Settings' Lanes rows named a lane by `model.wingTags.first { $0.id == id }` over the lane's STORED id and coloured the name (`TagRef.id`) and the rule's term by it; a copy the fold retired is neither a live tag nor in the window's colour book (`TagColorBook` is built from the live vocabulary), so the row read "(deleted tag) — #walk" with no colour, while the page, List and Index (`Queries.storedLanes`) read the survivor. The rule editor's term pill (`RuleEditorModel.namedTag`) got the survivor's PATH from `tagPaths` but answered `.id(retired)` for its colour | `BookSettingsModel.tagRoots` (`Queries.liveRootIDs` over the rule's, outflow's and lanes' ids, in the one read beside `paths`; `paths` now also carries each survivor's path) and `shown(_:)` — a lane with its rule read through the roots, for the WORDS only (the rows' `laneName`/`laneRowRuns`; every write still starts from the stored set, so nothing stored is rewritten). `RuleEditorModel.termRoots` (the rule's and lanes' ids) and `namedTag` reading the survivor's row | `BookSettingsSheetTests.aLaneNamingARetiredCopyReadsAsItsSurvivorByNameAndColour` (hosted; reads the probe's rows, which the oracle commit records through the same helpers the row draws) · `RuleEditorTests.aTermNamingARetiredCopyWearsItsSurvivorsColour` (hosted; the model). Red tree: `a391f2bde`'s product files reversed, the oracle kept — PREDICTED RED: "(deleted tag) — #walk" and two colourless runs; `namedTag` `.id(copy)`, no colour |
| **R1-1** | `f9d46b8e8` | `BookView.expandedRowBirth` answered born-near for EVERY newly opened row whose card the page last reported inside the expanded rows' near band (top < 2 × 2,500 pt); "expand all" opens every card at once, so each card the band held (about forty on a capped book) mounted its read surface in the act's first frame | `BookViewModel.singlyOpenedPostID` (`@ObservationIgnored`): set by `expand` and `focus`, cleared by `expandAll`, `collapseAll` and a collapse of that note; `expandedRowBirth` honours only that id. A single opening is unchanged | `BookOutlineCostTests.expandAllMountsOnlyTheSurfacesTheNearBandReaches` (hosted): a capped book of tall notes (`withCappedBook(paragraphs: 12)` — the default text byte-identical), the cards in the band counted first (premise ≥ 20), then the materialization delta of the act's FIRST turn must be under half of them; the settled delta is printed, not asserted (see the note under the window plan). Red tree: `f9d46b8e8`'s product files reversed — PREDICTED RED (first turn ≈ the cards in the band) |
| **R1-2** | `3c8c88772` | `ReadingsViewModel.message`'s last arm returned `"The operation was refused: \(op)"` — the case's name and its id on a face (walked live, H7) | the arm speaks `OpsRefusalCopy.macWords(for:) ?? OpsRefusalCopy.message(for:roads: .mac)`, `TagsViewModel`'s shape. `ShelfViewModel`'s four `refuse(String(describing:))` lines untouched (outside the member, ticketed) | `RawErrorWordsTests.theBookFacesWordEveryOtherRefusalByTheTable`: `message(.containerNotFound(id: "n-1"))` holds neither the case's name, the id nor "refused:", and equals the Mac's table words. Red tree: reversed — PREDICTED RED |
| **R1-4** | `5845f0907` | `BookDropLine.postLine` answered `.underChapterName` for every note over a chapter heading, while the plan lands an unpinned note BELOW a pinned run (manual order) and names no slot in a stamp order, where the chapter's own cards light it whole (`.intoChapter`) — two faces for one drop; the case doc false | the heading routes through `landedLine`: under the name where the landing is the chapter's top (above its first note); the landed line otherwise (above the first unpinned note); `.intoChapter` where no slot is named. The two case docs and the rule's doc corrected. The faces already draw `.intoChapter` on a heading exactly as under-name (plus its rows' outline) | `BookDropLineRuleTests.aNoteOverAChaptersHeadingLightsWhereItLands` (new — the reviewer's pinned-led chapter → `.aboveNote("g0")`; the stamp order's heading = its card's line) and the stamp-order line of `.aStampOrderLightsTheChapterANoteJoinsAndNothingInsideItsOwn` — **a justified flip** (`.underChapterName("harbour")` → `.intoChapter("harbour")`, the ruling's own change). Red tree: reversed — PREDICTED RED, both |
| **R1-5** | `8d2ab3f4c` seam (inert, kept), `f7799aefc` fix + pins | the book's `inFlight` (and a laned gathering's lane-move record) and the Book Panel's `inFlight` were cleared only by a drop landing on the book; a cancelled drag, or one dropped in another window, left the thing in flight until the next drag; both docs said SwiftUI gives no drag-ended signal — false (`ReorderLineList` reads `onDragSessionUpdated` `.ended`) | `View.bookDrag(_:ended:)` watches the source's drag session and calls `ended` at its end; every book drag source names `BookStructureModel.dragEnded` (the page's cards and headings, the navigator's rows, the List's rows through `LaneDragSource`), which clears `inFlight` and the lane-move record; the panel's two drags watch their session and call `BookPanelModel.dragEnded`. The drop acts on its payload alone, so either order lands. Three docs corrected (the book's, the panel's, `LaneMoveDoor.endDrag`'s) | `BookDragPayloadTests.aDragsSessionEndEndsItsFlight` (state transition on both models) and `.everyBookDragEndsItsFlightAtItsSessionsEnd` (the sources). Red tree: `f7799aefc`'s product files reversed, the inert seam kept — PREDICTED RED, both |
| **R1-7** | `1261ccdbf` | `dropLights`' `.post` arm had no caller left (every caller asks of a lane's heading or "unfiled") and its doc said it was live | deleted, with its sentence | the compile |
| **R1-8** | `f5c019557` | `RuleEditor`'s quick-path comment carried "ladder round 1, O-F12"; `BookRowMenu`'s Move to Wing comment "13i-d U5b" | both ids dropped (and RuleEditor's history clause beside it); each comment stays true | none (comments) |

### FOR THE ORCHESTRATOR (round 1 fixes)

1. **Same class as VX-1335, not made (outside the brief's named lines):** (a) the Lanes section's add doors — "+ add lane" offers a tag whose lane names a retired copy of it again (`GatheringLaneEdits.addableTags(model.wingTags, lanes:)` over the stored ids), and "a lane for each tag under…" would append a second lane for that child (`addableFamilies`/`appendingFamily` over the stored ids) — a fix computes the offer through `model.shown` but must still append to the stored set (a write-side care, not a one-line read); (b) `RuleEditor`'s lane title, lane-save receipt and add-mode name prompt (`tags.first { $0.id == id }?.name` — the fold's record lists them as rider notes with VX-1335) — each a one-line read through `termRoots`, which now exists; (c) the Collecting sentences' term colour for a retired id (`CollectingCopy.ruleRuns` / `taggedHereSentence` colour by the stored id; their words already read the survivor) — readable through `BookSettingsModel.tagRoots`, which now exists.
2. **R1-1's pin, read honestly:** the finding names the act's first frame ("births every near-band card … in one frame"), so the assertion is on the first turn's delta. The settled delta is printed only: born far, the expanded rows' fill is the near band's own (a mounted surface starts empty, the rows under it rise, more reports say near — hysteresis keeps them), unchanged by this rule and unmeasured on either tree; a settled cap could not be set without a measurement. If the window shows the first-turn delta GREEN on the red tree (the born-near rows' `onAppear` deferred past the first turn), the pin is hollow as written and is recorded, not fixed.
3. **R1-4's edge, said plainly:** a manual-order drop that names no slot (an empty chapter; a chapter holding none of the note's own pin run) now answers `.intoChapter` on the heading where it answered `.underChapterName`. On the page and navigator the heading draws the same under-name line for both (`chapterHeadingDrop`), plus its rows' quiet outline (none in an empty chapter); the panel draws under the chapter's row for both. Landings untouched (A-1232-16 (g)).
4. `notes/copy-pass/all-user-facing-strings.md` still lists `"The operation was refused: \(op)"` under `ReadingsViewModel.swift` (and an older `TagsViewModel.swift` line) — the closeout's copy-list correction.

### WINDOW PLAN (round 1 fixes; every leg `test-without-building` on prebuilt trees; the selections are TYPE names; each through `Tools/assert-tests-ran`)

**1. The products (headless, built at the GAP):**
- **FIXED** `vx1232-b4f` — the code of `f5c019557` (later commits `notes/` only: `git diff --stat f5c019557 HEAD -- ':(exclude)notes'` prints nothing), `App/Variorum/DerivedData/vx1232-b4f` (SourcePackages APFS-cloned from `vx1232-b4m`, `workspace-state.json`'s four DerivedData paths repointed; no build database): `cd ~/dev/variorum-vx-1232/App/Variorum && xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1232-b4f`. **`bft-b4f-1`, 22:18:59–22:30:40: `** TEST BUILD SUCCEEDED **`, exit 0, zero `error:` lines, no compile fix.** Products: `DerivedData/vx1232-b4f/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun` (22:30; names only `~/dev/variorum-vx-1232`, four times), `Debug/Variorum.app` (bundle id `io.lduarte.Variorum.debug`, `codesign -v` OK) with `PlugIns/VariorumTests.xctest` (22:30). The test binary holds each new pin's string once (`R1-1 EXPAND ALL`, `the survivor wears a chosen colour`, `no raw refusal prefix`, `below the pinned run, where the note lands`) and no probe string (`ZZ<digits>`/`ZZVX`: 0); the debug dylib holds `BookStructureModel.dragEnded()`, `BookPanelModel.dragEnded()`, `BookSettingsModel.shown(_:)` and `RuleEditorModel.adopt(…termRoots:)`.
- **OLD** `vx1232-b4f-old` — a throwaway worktree `~/dev/variorum-vx-1232-b4f-old` detached at `f5c019557`, the five fix commits' product files reversed newest first — every one applied clean:
  ```zsh
  P=App/Variorum/Variorum
  for c in f7799aefc 5845f0907 3c8c88772 f9d46b8e8 a391f2bde; do git show $c -- $P | git apply -R; done
  ```
  KEPT on it: every test file; the VX-1335 oracle `7b9b38feb` (the old tree's `BookSettingsSheet.swift` is byte-identical to that commit's — checked); R1-5's inert seam `8d2ab3f4c` (`dragEnded() {}` on both models — checked); R1-7 `1261ccdbf` and R1-8 `f5c019557` (no behaviour). Checked after the reversal: no `singlyOpenedPostID`, no `termRoots`, no `tagRoots`/`shown`, the heading's `return .underChapterName(target)`, "The operation was refused" back, `bookDrag(_:)` with no `ended:`. Built into THIS worktree's `App/Variorum/DerivedData/vx1232-b4f-old` the same way (SourcePackages cloned from `vx1232-b4f`; `workspace-state.json`'s DerivedData paths repointed to `vx1232-b4f-old` and the local package's identity, location and path to `variorum-vx-1232-b4f-old`; no build database): `cd ~/dev/variorum-vx-1232-b4f-old/App/Variorum && xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath ~/dev/variorum-vx-1232/App/Variorum/DerivedData/vx1232-b4f-old`. **`bft-b4f-old-1`, 22:31:11–22:37:35: `** TEST BUILD SUCCEEDED **`, exit 0, zero `error:` lines.** Products: the xctestrun (22:37) names only `~/dev/variorum-vx-1232-b4f-old` (four times); `Debug/Variorum.app` `codesign -v` OK; its test binary holds the same four pin strings as the fixed one (the pins compile on the red tree). **The two trees differ as intended** (demangled debug-dylib symbols and strings, FIXED / OLD): "The operation was refused" 0 / 1; `termRoots` 33 / 0; `singlyOpenedPostID` 5 / 0; `BookSettingsModel.shown` 9 / 0; both hold `BookStructureModel.dragEnded()` and `BookPanelModel.dragEnded()` (the seam — inert on OLD by source).

**2. Preconditions at the GO and after every leg:** the earlier windows' list (zero instances by path; `git status --porcelain` clean of this batch; load and other builds; new `Variorum-*.ips`; Problem Reporter; the frontmost app).

**3. The selections** (zsh, from `~/dev/variorum-vx-1232/App/Variorum`):

```zsh
X=DerivedData/vx1232-b4f/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
XO=DerivedData/vx1232-b4f-old/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
pins1=(BookSettingsSheetTests RuleEditorTests BookOutlineCostTests RawErrorWordsTests BookDropLineRuleTests BookDragPayloadTests)
pins1=(${pins1/#/-only-testing:VariorumTests/})
flash=(-only-testing:VariorumTests/LanePlusFlashTests)
regf=(
  BookIndexGroupingTests VX1134TagNameInkTests MembershipChipGatheringRowsTests PoolPageTests ShelfModelTests
  BookStructureModelTests LaneMoveFacesTests LaneMintFacesTests GatheringRuleGateTests BookcaseGatheringCountTests
  GatheringCollectReceiptTests GatheringCollectStarReceiptTests BindDoorTests SpawnAndBindLimbTests OutflowChooserTests
  BookArrivalsTests BookArrivalsReviewTests ArrivalArmsTests BookStateDoorsTests WingBookMoveDoorTests BookFilterBarTests
  NoteDeleteUndoTests NoteDeletionActTests BlockDeletionAndRedoTests TrashSurfaceTests NoteTrayTests TagAndFolderTests
  CanvasAndPoolTests SampleLibraryTests BookCardTagsTests RemoveReleaseDoorTests
  LaneEditFacesTests LaneTagsSwitchTests LaneReorderTests BookCollectingDoorsTests BookSettingsArchiveRowTests
  BookDoorsEverywhereTests BookRenameRepaintTests JournalPrivateFaceTests MCPPrivateRowVisibilityTests
  WingDestinationsDeadWingTests MCPAskAndReceiptTests MCPShareFacesTests RuleEditorMakeTagTests TimelineAndReadingsTests
  OutlineCollapseFaceTests OutlineExpandPageTests TagPathHeadingIdentityTests MintArrivalScrollTests BookMintArrivalTests
  BookNoteBoxOpenDoorTests BookOutlineRowsTests BookOutlineLandingTests BookViewTests BookFocusFoldTests
  OutlineWritingSurfaceTests
  BookDropFaceTests BookPanelDropLineTests ChapterDropLineTests LanedCardDropTests BookPanelBrainTests BookPanelActingTests
  BookPanelDragGateTests EmptyLaneDropTests LaneDropLineTests ListLaneRowDropTests BookViewDropGateTests
  BookPinBoundaryTests BookDropTests
  NewNoteInBookTests VocabularySweepTests BookcaseDragFaceTests
)
regf=(${regf/#/-only-testing:VariorumTests/})
# normal:  xcodebuild test-without-building -xctestrun "$X|$XO" -destination 'platform=macOS' \
#            -resultBundlePath "$W/<leg>.xcresult" "${sel[@]}" 2>&1 | tee "$W/<leg>.log"; print -r -- "xcodebuild exit: ${pipestatus[1]}"
# then:    ../../Tools/assert-tests-ran "$W/<leg>.xcresult" "$W/<leg>.log" --expect-at-least <N>
```

`pins1` is the six suites holding the round's eight pins: **43 `@Test` declarations** (`BookSettingsSheetTests` 7 · `RuleEditorTests` 10 · `BookOutlineCostTests` 6 · `RawErrorWordsTests` 3 · `BookDropLineRuleTests` 12 · `BookDragPayloadTests` 5). `regf` (**72 types, 578 `@Test` declarations**, counted mechanically over `VariorumTests/` minus the ignored scratchpad, extensions counted to their types; every name a top-level type, none missing) is the union of: the fold's OWED Mac list from its batch 2 record (deliverable 8, its 31 types less `LanePlusFlashTests`, which has its own leg) and the suites of the test files the fold's merge changed (`BookCardTagsTests`, `RemoveReleaseDoorTests`); VX-1335's neighbours (every suite that mounts or reads `BookSettingsSheet`/`BookSettingsModel` or `RuleEditorModel`); R1-1's (the `expandAll`/`collapseAll`/opening and landing suites, the `LanePlusLandingTests.swift` family, `BookViewTests.swift`'s); R1-4's and R1-5's (every suite reading `BookDropLine`, the drop planner (`postDropPlan`/`postDropOutcome` — `BookViewDropGateTests`, `BookPinBoundaryTests`, `BookDropTests`), `bookDrag`, `LaneDragSource`, `dropLights`, `inFlight`, the panel's drags); R1-2's (`NewNoteInBookTests`, `VocabularySweepTests`, `BookcaseDragFaceTests`). Known issues expected: none in these types (`IndexTierMetricsTests`' standing four is not in the selection).

**4. The legs, in order** (normal host; no leg takes the screen's front):

| Leg | Products · selection · knobs · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1′** — the pins RED ON OLD | `XO` · `pins1` · — · 43 | "✘ Test run with 43 tests in 6 suites failed after … with ≥ 8 issues"; `assert-tests-ran` exits 1. **Exactly these 8 tests fail:** `BookSettingsSheetTests.aLaneNamingARetiredCopyReadsAsItsSurvivorByNameAndColour` · `RuleEditorTests.aTermNamingARetiredCopyWearsItsSurvivorsColour` · `BookOutlineCostTests.expandAllMountsOnlyTheSurfacesTheNearBandReaches` · `RawErrorWordsTests.theBookFacesWordEveryOtherRefusalByTheTable` · `BookDropLineRuleTests.aNoteOverAChaptersHeadingLightsWhereItLands` and `.aStampOrderLightsTheChapterANoteJoinsAndNothingInsideItsOwn` · `BookDragPayloadTests.aDragsSessionEndEndsItsFlight` and `.everyBookDragEndsItsFlightAtItsSessionsEnd`. The other 35 GREEN. **A pin green here is HOLLOW: recorded, never "fixed"** (R1-1's is the one at risk — note 2 above) | ≈ 4 |
| **F1′** — the pins GREEN ON FIXED | `X` · `pins1` · — · 43 | "✔ Test run with 43 tests in 6 suites passed"; the `R1-1 EXPAND ALL:` line printed (cardsInBand ≥ 20, firstTurn < half of it, settled > 0) | ≈ 3 |
| **F2′** — the flash guard at 15 presses, FIXED | `X` · `flash` · `TEST_RUNNER_VARIORUM_LANE_FLASH_REPS=15` · 2 | "✔ Test run with 2 tests in 1 suite passed"; fifteen `blank=[]` lines (R1-1 changes no single opening; the drags' session watch must not bring the flash back) | ≈ 1 |
| **F3′** — the delta regression, FIXED | `X` · `regf` · — · 560 | "✔ Test run with 578 tests in 72 suites passed after ≈ 500–700 s"; no failure; `skipped:` lines read | ≈ 12 |

**5. Order and length:** O1′, F1′, F2′, F3′ — ≈ 20 minutes of legs. QUIET preferred for all four (mounted pages; F2′ a frame sampler; F1′ and O1′ carry the R1-1 first-turn count).

**6. After the window (no stage):** `git worktree remove --force ~/dev/variorum-vx-1232-b4f-old` (the OLD products kept until the window's lines are read); each leg's own line written here against its prediction. The re-walk (R1-3: RW1–RW11 plus leg G and R1-6's lane-drag timing row) runs on `vx1232-b4f`'s `Debug/Variorum.app`.

## ROUND 3 FIXES — R3-1 (the token-identity road, PROVISIONAL P-1232-B4-4) and R3-3 (the docs and ids) (a fresh implementer; the plan's THE LADDER, ROUND 3 — the dispositions are binding)

**Not done (said first):** no hosted run, no stage claim, no app launch by this session — every RED and GREEN below is PREDICTED, PENDING the orchestrator's window. Every piece was written before the GAP without a compile; the gate tree's build is its first compile. No file under `Sources/` is touched (every edit is under `App/Variorum/`).

### LIVE STATUS (round 3 fixes)

| # | Piece | State |
|---|---|---|
| Y0 | Reading: CLAUDE.md and its canon; the plan's THE LADDER (all three rounds), A-1232-16 with (g), THE FENCE, ENVIRONMENT TRAPS; this record whole; the code (`BookDragToken`, `BookView`'s drag sources and `bookDropLine`/`rowDrop`, `BookStructureModel`'s `inFlight`/`acceptDrop`/`postDragPayload`, `BookPanelModel`/`BookPanelView`, `BookLanes`' `LaneDropTarget`/`LaneMoveDoor`/`LaneDragSource`, `ReorderLineList`'s `ReorderRowToken`/`ReorderLineState`) | DONE |
| Y1 | R3-1 seam — the tokens carry their source model's id; every book target and the Panel's rows hand the TOKENS (not their words) to the one dispatcher; inert (no refusal yet), kept on the red tree | WRITTEN, NOT YET COMPILED — `bd4ee8a6d` |
| Y2 | R3-1 fix + pins — the refusal (`acceptDrop`, `BookPanelModel.accept`); pins `BookDropTests.anotherWindowsDragNeitherLightsNorActsHere`, `BookPanelActingTests.anotherPanelsDragNeitherLightsNorActsHere` | WRITTEN, NOT YET COMPILED — `b7f92b52f` |
| Y3 | R3-3 — the docs name the frozen exit; `postLine`'s dead `frozen` dropped; the ladder ids swapped for this record's path | WRITTEN, NOT YET COMPILED — this commit |
| Y4 | At the GAP: the gate tree `vx1232-b4g`, then the R3-1 red product `vx1232-r31-old`; READY | NEXT |
