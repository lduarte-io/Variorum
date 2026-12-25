# VX-1361 — walk 2's finding: a book's row lights for a note it already holds

**What this file is.** The run's second walk drove the Bookcase's rows on 2026-12-25 (01:12:34 to 01:40:29, the Debug app 1.7 (17338) on the dev library). One row did not read as its checklist asks. The fault is in this run's own work (batch 3 built the light a book's row draws under a note in flight), so it is traced and fixed here under the usual rules: a traced mechanism, a pin that is red on the old code, the fix, the build, a window, and the row walked again.

## WHAT THE WALK SAW (the driver's log and stills, read again by the orchestrator)

The rule as built (`Features/Shelf/NoteRowDrop.swift`): a book's row is DARK under a note it already holds; the dark row still takes the drop.

| Time | The drag | The note's truth then | Seen | Still |
|---|---|---|---|---|
| 01:29:42 | "B3w ash", its row in the Library of window 2, onto "B3w plain" in window 1; dropped | not in the book | the whole row outlined; "Added to “B3w plain”."; the note in the book | `C1-held-row` |
| 01:30:03 | the same row again, onto the same book; dropped | IN the book | **the row outlined**; the drop said nothing; the book lists the note once | `C2-held-row` |
| 01:30:22 | (the book opened in window 1 and left again) | | the note is listed | `C8-b3w-ash-in-the-book` |
| 01:30:37 | the same row a third time; dropped | IN the book | **the row outlined**; nothing said | `2-C2-held-row` |
| 01:30:54 | "B3w fir", another row of the same list, which lives in that book; let go in the margin | in the book | dark | `2-C2-fir-held-row` |
| 01:31:13 | "B3w ash" again; let go in the margin | IN the book | dark | `3-C2-ash-held-row` |

The orchestrator read `C2-held-row` and `3-C2-ash-held-row` itself: the first shows "B3w plain" outlined under the held row, the second shows it dark, the pointer on the same spot.

So the light was wrong while the SAME row was dragged again, with no other note's drag between. After another note's drag the same row read dark; that reading fits two different explanations (the note's own facts read again, or the other note's facts still held, since that other note is in the book too), and the walk cannot tell them apart.

## WHAT THE ORCHESTRATOR READ IN THE CODE BEFORE THE BRIEF (a reading, not the trace)

- The row's light is drawn live: `ShelfView` draws it while `noteDropTarget == reading.id` and `model.noteDropLights(book)`, and that asks `NoteRowDropRule.lights` of `ShelfViewModel.noteInFlight`.
- `noteInFlight` is a `NoteStanding` read ONCE, from the library, when a note's drag is announced (`.variorumNoteDragBegan`, posted by `NoteDragToken.began`, which the Library's and the Pool's rows call as the payload of `.draggable`). Nothing else writes it: not the board's own drop when it lands, not a change made elsewhere.
- A fresh read at 01:30:03 would have held the book and the row would have been dark. It was lit, so no fresh read reached the board for that drag: either no announcement was made for the repeated drag of the same row, or one was made and not acted on. Which, and why, is the trace's to settle. `NoteDragToken.began`'s doc says the payload is made when the drag begins; nothing in this run ever measured that it is made at EVERY drag of the same row.
- If an announcement is not made at every drag, there is a second fault of the same kind beside the one seen: after a drag of note A and then of note B, a second drag of A would be judged by B's facts.

## THE TRACE, THE OPTIONS AND THE FIX

### LIVE STATUS

**Not done (said first):** no hosted leg has run on this fix, the old state is not built, and nothing of it has been on a screen. That a real drag of a Library or a Pool row says its note at every drag rests on the third walk (THE ROWS FOR THE THIRD WALK).

| Piece | State |
|---|---|
| The trace | SETTLED 01:54, by a measurement VX-283 made in this app and the code; what it leaves unproven is named below |
| The seam, then the pins, before the fix | DONE (`78c3c8b92`, `f73b5e6ef`; one type's name `2942d00bc`) |
| The fix | DONE (`dd6a02f6c`) |
| Three comments on driven drags in the sidebar | DONE (`37b0b2fa4`), comments only |
| Off screen, before and after | DONE: red as predicted before, green three times of three on the build |
| The build | **"** TEST BUILD SUCCEEDED **", ended 2026-12-25 02:04:35**, from `2942d00bc`, into `App/Variorum/DerivedData/vx1361-b3` |
| P0, F1, F2, the red on old in place, the walk | the orchestrator's |

**Test files this fix touches, named first:** `VariorumTests/BookcaseDropLightTests.swift` (the pins; its rig announces through the seam) · `VariorumTests/DragPayloadTests.swift` (two entries of its list of sources, the spelling of the two rows' payload) · `VariorumTests/OpenListDragTests.swift` (comments only).

### THE TRACE

**1. The payload of a `.draggable` is not made at every drag of the same view.** Three readings, one of them this app's own:
- **Measured on the screen, in this app** (`notes/plans/fixes/vx-283-sidebar-library-polish.md`, U2c's window, driven drags of an Open row, whose source is the same `.draggable`): a first drag logged "`payload=1 preview=1 began=1`" (G1); a row that had been dragged once (G3a) and was dragged again "started a session (22 updates; the payload not re-evaluated)" (G4a). The session's own words reach the source while the drag is held: `initial`, then `active` about every 0.35 s, then `ended`.
- **Reported outside** (the one lookup, 2026-12-25; one unreplicated report, a third-party pull request on macOS 27 with synthetic drags): "SwiftUI evaluates that closure when a drag starts, but only once per row and keeps the value for later drags". Apple's pages for `draggable(_:)`, `draggable(_:preview:)` and `onDrag(_:)` say nothing of when or how often.
- **Walk 2** fits both.
**2. So:** the announcement hung on the payload (`NoteDragToken.began`). The first drag of "B3w ash" announced it and the board read its facts: not in the book. The drop put it there. The second and third drags made no payload, so nothing was announced, and the row was judged by the facts read before the first drop: lit.
**3. The second fault, predicted by the same mechanism:** A, then B, then A again judges A by B's facts. Walk 2's last row (dark, after "B3w fir", which is in that book too) fits it and does not prove it. **The fix closes it**, by the session: each drag says its own note.

**Ruled out by reading:** a fresh announcement that was not acted on. Every one that is heard either reads the library again or leaves nothing in flight, and both are dark. The board's model outlives the walk's visit to the book (`RootView` keeps it), so its old reading was still there at 01:30:37.

**What stays UNPROVEN without the screen:**
- That a Library or a Pool row's own session speaks at a repeated drag. It was measured on an Open row, whose source is the same `.draggable` with the same `onDragSessionUpdated`.
- What makes SwiftUI make a row's payload again. In VX-283's G4a the list's own record of its drag had been cleared between the two drags (by reading) and the payload was not made again; VX-1232's traced look (2026-12-13, `notes/plans/vx-1232-execution-plan.md`, W-T, round B) measured the other side: one card of a book's page moved there and back four times, a landing each time, and every drag made its payload. So a row that a landed move has redrawn makes it again, and a row at rest since its last drag does not. The fix does not depend on the answer; the walk does (below).
- That this mechanism is what walk 2 saw: it fits every row of its table, and no trace ran beside that walk.

No probe is needed to choose the fix: it is right whether a payload is made once or every time.

**Tried and failed:** a throwaway program that hands a hosted row mouse events in a window never ordered in, to count its payloads. In five forms no press reached SwiftUI, so it answered nothing. Nothing above rests on it.

### THE ROADS WEIGHED

| Road | For and against |
|---|---|
| (a) the board reads the standing again as a hover reaches a row, and after its own drop, for the note last announced | Shown off screen. Closes the same row again and a change made elsewhere. Leaves A, then B, then A wrong. **Taken in half: the read at the hover. The read after the drop adds nothing to it** |
| (b) the board learns the note from the held item | **Not taken.** Apple's page for `DropInfo.itemProviders(for:)`: "This function is only valid during the `performDrop()` action." Users report a load during the hold that answers only as the drag leaves (macOS 15), and a crash with file promises |
| (c) the note is said by something that happens at every drag | **Taken: the drag's session**, heard in this app at a drag whose payload was not made again. Closes A, B, A. Eight of the app's other drags already hear their session this way, for its end |

(c) names the note; the half of (a) says what the note is now. Neither does the other's work.

### THE FIX (`dd6a02f6c`)

- **`Core/Views/NoteDragToken.swift`** — `began` is gone. `View.saysNoteInFlight(_:)` announces the note at a session's `initial` and at each `active`; `ended` says nothing, since it was measured to arrive 1.8 s after a release, when another row may be in flight.
- **The two rows** (`LibraryCatalogView`, `PoolPostsView`), one line each: `.draggable(NoteDragToken(noteID: …)).saysNoteInFlight(…)`.
- **`ShelfViewModel`** — `noteDragSaid(_:)` keeps the id, and reads only for a note not heard yet (for a hold that reached a row before the first word); `noteReachedARow()` clears what was read and reads again. The last read asked for is the one kept.
- **`ShelfView`** — the row's hover calls it. **What a drop does, its words and the dark row that takes it are untouched.**
- **Cost (P1):** one read of one note's own books and the gatherings' rules per book row the hold reaches, on the reader pool; nothing while a row draws, nothing on a keystroke. A drag's words come about three a second and read nothing after the first.
- **What can be seen of it:** a row lights when its read answers, not at the instant of arrival, on every row and not only the first.

**A limit, by reading:** if one row's session went on saying `active` after another row's drag had begun, each such word would make the board judge by the first note until the second's next word (about 0.35 s), and so again and again until the first session ends; the one end that was timed came 1.8 s after a cancelled release, and no record shows an `active` after a release. A late word can be told from a new drag, by the session's id (`DragSession.id`); the rule by it is VX-1468's.

**No PROVISIONAL call:** no behaviour is chosen here; the rows now do what the contract says. **Canon: no change.** `notes/SurfaceContracts.md`, "What a drag lights on the Bookcase", says a row stays dark over a book that holds the note and that every window hears what is in flight; both are what the fix makes true.

### THE PINS

| The pin | On the code before the fix, off screen | After |
|---|---|---|
| `BookcaseDropLightTests.aBookTheNoteWasJustDroppedInIsDarkForItsNextDrag`: lit, dropped, held again with nothing said between | **RED, 1 issue**, `:560` "a plain holds the note now: dark" | green |
| `.aNoteChangedElsewhereIsJudgedByWhatItIsNow`: taken out of a book, and tagged for a gathering, by other doors, with nothing said between | **RED, 2 issues**, `:585` "b holds it no longer holds it: lit" · `:586` "f collects shows it already: dark" | green |
| `DragPayloadTests.aNotesRowSaysItsNoteWheneverItIsDragged`, a source pin: each row says its own note through its session, and nothing else says one | **RED, 3 issues**: "a Library row's drag is followed by …" · "a Pool row's drag is followed by …" (`:349`) · "the session's words say the note: []" (`:353`) | green |
| `DragPayloadTests.everyDragHandsADeclaredToken` (standing; its two entries name the new spelling) | red, 4 issues, for the spelling alone (`:196` twice, `:204` twice) | green |
| `BookcaseDropLightTests.theNoteSaidLastIsTheOneJudged`, a GUARD: A, B, A, each said | green | green |

**What the pins do not show:** a drag. The A, B, A fault has a source pin and the guard, and no pin that drives it.

### EVERY OTHER READER

| Reader | Now |
|---|---|
| `NoteStanding`, `NoteRowDropRule.lights` | unchanged but for one doc line; `whatTheRuleReadsOfAHeldNote` and `aGatheringLightsOnlyWhereTheDropWouldWrite` ask them as they did |
| `ShelfViewModel.noteInFlight` | read by `noteDropLights` alone |
| `acceptNotes`, `addPost`, `OnBoardDrop` | untouched; `MembershipChoiceTests` and `DragPayloadTests.aNoteDroppedOnABooksRowJoinsTheBook` hand them a token as before |
| `BookcaseDropLightTests`, four older bodies | they lift a note through the rig's `Board.lift` (announce, then the token's pasteboard) where they called `began`; what they ask is unchanged |
| `DragPayloadTests.payload(of:)` | finds each row's payload by its spelling, `NoteDragToken…`, as before |
| `DragTypeDeclarationTests` | the token's type, unchanged |
| The suites that read the source of `ShelfView`, `LibraryCatalogView` or `PoolPostsView` | none asks for a changed line, by a search of the test target for the drag's names; they compile, and F1 and F2 run those on their lists |

### THE SAME MECHANISM ELSEWHERE (found while reading, NOT fixed: another unit, the orchestrator's call)

Ten other places record what is dragged inside the payload's closure. If a payload is kept there too, a repeated drag of the same thing records nothing. **None is proven.**
- **The Open list, and it may be this run's own regression.** `OpenListDragState.dragging` is set in the closure and cleared at the session's end. On main a row's drop stood always and acted on its token. Since round 1's fix (`3ab99fd65`) the drops stand only while `dragging` is set. So an Open row dragged, let go over nothing, and dragged again would find **no target, and the move would not land**; on main only the line would be missing. G4a was a row of this very list, after a cancel. Walk 1's S9 (down, then up, both landed) ran on the build before that change. The AI section's rows (`MCPTrailSection`) have the same shape.
- **The Wings pane, `ReorderLineList`, the Book page and the Book Panel, the grips in Lenses and Compare:** the same record, cleared at the end; a repeated drag would draw no line.
- **The Bookcase's books and shelves** (`dragInFlight`, never cleared): the same thing again is right; A, then B, then A is judged as B.
- **If the walk shows it,** the road is the one used here: say what is dragged at the session's `initial` and `active`. Several comments say the payload is made when the drag begins (`DragChipCanvas`, `ReorderLineList`, `OpenListDrag`, `ShelfViewModel.dragInFlight` and others); that is true of a row's first drag only, and they are left for that unit.

### THE CHECKS (print-only programs, no window ordered in; `probes/note-row-light-offscreen.txt`)

- **`BookcaseDropLightTests`, all thirteen bodies, sixteen with their cases:** on the library built from `a6f9a5166`, 14 as asked and the two new pins red by the 3 issues above. On the fixed Bookcase files compiled into the program, before the build, 16 of 16. **On the build itself, 16 of 16 three times over, 171 questions, 0 issues, 0 windows on screen.**
- **`DragPayloadTests`, its five that need no editor or store:** on the pins' tree, the two reds above; on the fixed tree, five as asked.
- **Standing source pins on the fixed tree:** `DeadVocabularyTests` (4), `NoLiteralColourTests` (2), `ChromeLineLimitTests` (1), `RawErrorSweepTests` (2), `StatusSeamVocabularyTests` (2): 57 questions, 0 issues. **Not read:** `CopyRegisterPinTests`, `AlertCancelSweepTests` and `OpenListDragFaceTests`' source reads; F1 runs them.
- **The left-windows scan:** 925 files, 346 make a window, 0 uncovered, nothing unparsed.
- **The four core suites that read the app's sources** (02:07:45, `core-w2-pins.log`): "✔ Test run with 6 tests in 2 suites passed after 15.157 seconds." and "✔ Test run with 16 tests in 3 suites passed after 1.620 seconds." The filter was by file name this time, so it took eleven tests more than round 3's.
- **`Tools/canon-size`:** "132649  total (harness limit 150000, headroom 17351)".

**Machinery, said plainly.** TWO starts of the app's build, where the brief allowed one: the first (01:59:17 to 02:00:45) failed in the test target on one ambiguous name, `Tag`, which the print-only reading could not show because it does not import Testing; the second (02:00:56 to 02:04:35) is the product. No other build ran at either start. Small compiles at `nice -n 10`, some while other efforts held the stage; one core run, ended 02:07:45; nothing compiled after it. The programs' 80 preference files were removed. One program's folder was a name an earlier session had used in the shared scratch folder, so some of that session's throwaway files there may be overwritten; nothing in the repo or the build folders was touched by it. No debugger, sampler or tracer; no stage claim; no app started.

## THE WINDOW PLAN

**1. The product.** `App/Variorum/DerivedData/vx1361-b3`, built from `2942d00bc` (2026-12-25 02:04:35); the app's signature verifies. Every commit after it is `notes/` only (`git diff --stat 2942d00bc HEAD -- App Sources Tests Package.swift` prints nothing).

**2. The commands** are round 1's (`ladder-round-1.md`, THE WINDOW PLAN: `X`, `pins`, `reg`, as they stand), and one line for P0:

```zsh
p0=(-only-testing:VariorumTests/BookcaseDropLightTests -only-testing:VariorumTests/DragPayloadTests)
```

**3. The legs, in this order; P0 first and alone, and stop there if it is not green.** The counts are from the declarations, a parameterized test once. Two suites moved: `BookcaseDropLightTests` 10 to 13, `DragPayloadTests` 7 to 8. Both are in `pins`, neither in `reg`. `OpenListDragTests.swift` changed in comments only and is not in P0.

| Leg | Selection · `--expect-at-least` | Predicted, before it runs |
|---|---|---|
| **P0** | `p0` · 21 | "✔ Test run with 21 tests in 2 suites passed", no issue, no restart |
| **F1** | `pins` · 229 (225, and the four new) | "✔ Test run with 229 tests in 35 suites passed" |
| **F2** | `reg` · 700, unmoved | "✔ Test run with 702 tests in 115 suites passed", two skipped by their own knob |

**4. RED ON OLD, in place (O-1361-6's road), at the orchestrator's word.** Six product files go back to the pins' commit `f73b5e6ef`, uncommitted, and no test file:

```zsh
cd ~/dev/variorum-vx-1361; P=App/Variorum/Variorum
for f in Core/Views/NoteDragToken.swift Features/Library/LibraryCatalogView.swift Features/Pool/PoolPostsView.swift \
         Features/Shelf/NoteRowDrop.swift Features/Shelf/ShelfView.swift Features/Shelf/ShelfViewModel.swift; do
  git show f73b5e6ef:$P/$f > $P/$f; done
```

**It serves round 3's red on old in the same build.** Round 3 puts back `Features/Pool/SnippetsSurface.swift` and `Features/Pool/BlocksAreaView.swift` to `bdebca902`; no file is in both lists, neither list's files name a symbol the other's fix added, and no test does. The state has not been compiled as a whole.

| Leg | Selection · `--expect-at-least` | Predicted, before it runs |
|---|---|---|
| **O1** | `p0` and `SnippetsDropTests` · 32 | 32 tests in 3 suites. **Exactly these 7 fail, by 14 issues**; 25 pass |

| The red | Issues |
|---|---|
| `BookcaseDropLightTests.aBookTheNoteWasJustDroppedInIsDarkForItsNextDrag` | 1 |
| `BookcaseDropLightTests.aNoteChangedElsewhereIsJudgedByWhatItIsNow` | 2 |
| `DragPayloadTests.aNotesRowSaysItsNoteWheneverItIsDragged` | 3 |
| `DragPayloadTests.everyDragHandsADeclaredToken` | 4 |
| `SnippetsDropTests`' three, as `ladder-round-3.md` names them | 4 |

What each prints stands in THE PINS above and in round 3's table. The way back: `git restore --worktree` of the eight, an empty `git diff`, a clean `git status`, one more incremental build.

## THE ROWS FOR THE THIRD WALK

The app is the one in `vx1361-b3`, or a copy of it. Two windows as in walk 2: the Library in window 2, the Bookcase in window 1. Three notes: **A** in no book, **B** in the book "P", **C** in no book. "P" is a plain book; "Q" another, holding neither. Hold about a second on each row before the still. Do not scroll, sort or search the list between drags of the same row unless the row says so: a redrawn row may make its payload again and hide the fault.

| # | Drag | Must show | What it settles |
|---|---|---|---|
| N1 | A onto P; drop | P outlined; "Added to “P”." | the premise |
| N2 | A onto P again, at once; drop | **P dark**; nothing said; P lists A once | walk 2's fault |
| N3 | A onto Q; let go in the margin | Q outlined | the note is still heard, not merely dark |
| N4 | B onto P; let go in the margin | P dark | B judged as B |
| N5 | C onto P; let go; then B onto P; let go; then C onto P; let go | outlined · dark · **outlined** | A, then B, then A: the last is dark if the session does not speak at a repeated drag |
| N6 | A taken out of P by its own menu; the same row onto P; let go | **P outlined** | a change made elsewhere |
| N7 | A tagged so that a gathering shows it; the same row onto that gathering; let go | dark | the same, for a gathering |
| N8 | N1 and N2 with a Pool row, a fourth note in no book | as N1 and N2; a note that joined a book leaves the Pool, so N2 needs its row still drawn, else NOT DRIVABLE | the Pool's own line |
| N9 | A drag that crosses P and Q slowly without a stop | each row's light comes and goes with the pointer; say if it lags to the eye | the read at every row |

**N5's last drag is the one that proves the session on a repeated drag of the Library's row; N2 and N6 can pass by the read at the hover alone.** If N5's last is dark, the session did not speak: the note's id has to come by another road, and this record's (c) is wrong for that row.

**For THE SAME MECHANISM ELSEWHERE, one row more, and it matters:**

| # | Drag | What each outcome means |
|---|---|---|
| R1 | One Open row dragged out over the note's text or the margin and let go; then the SAME row, after a hover off the list and back, dragged down one place and dropped | The line stands and the row moves: that list is not touched by this. **No line and no move: a regression of this run** (round 1, finding 1), to fix before the merge. A line and no move, or a move and no line: say which |

## UNIT 2 — the run's own work that leaned on a payload being made at every drag — **NOT COMPILED, NOT RUN**

### LIVE STATUS

**Not done (said first):** nothing of this unit has been compiled, run or read off screen. It was written by reading alone, in the quiet part of the night (02:12 to 02:25); every red below is a prediction.

| Piece | State |
|---|---|
| The trace, three surfaces | DONE, by reading |
| The seam: a drag's session names its row; heard as before | WRITTEN (`90fa2a9dd`) |
| The pins, before the fix | WRITTEN (`1350081cc`), four test files |
| The fix | WRITTEN (`6b2ed4195`), six product files |
| Compile, the pins read off screen before and after, the scan and the source pins, the ONE build | NOT BEGUN: at the orchestrator's word |
| P0, F1, F2, the red on old in place, the walk | the orchestrator's |

**What the next session does first, after the word:** read the pins on the old code by a print-only program (the library in `vx1361-b3` is the tree of `2942d00bc`, before the seam, so the six product files of `1350081cc` are compiled into the program or the seam's three signatures are given to it as text); then on the fix; then the left-windows scan, the standing source pins, the build. `unit-2-patches.txt` held the three commits while they waited; it is spent and can be removed.

**Test files this unit touches, named first:** `OpenListDragTests.swift` · `SidebarImportDropTests.swift` (one call's spelling) · `MCPTrailTests.swift` · `BookcaseDragFaceTests.swift` · `DragPayloadTests.swift`.

### THE TRACE

| Surface | Where the record is set and cleared | What stands on it | A repeated drag here | On main (`6ad788f43`) |
|---|---|---|---|---|
| **(a) the Open list** | set by `began` in the payload's closure (`SidebarView.openRow`), nowhere else; cleared by the session's end and by a drop | the halves, the row's own drop and the end zone (`OpenListDropInFlight`), the halves' hits, the line | **no target of the list's stands: no line, and the drop does not land.** The column's import behind them takes no such token | the targets always stood, and a drop acts on its token: it landed, with no line |
| **(b) the AI section's rows** | set by `began` in `beginDrag()`, the payload; cleared the same two ways | both halves (`if drag.inFlight(in:)`), the line | **the same: no line, no landing** | the halves always stood: it landed, with no line |
| **(c) the Bookcase's books and shelves** | set by `ShelfViewModel.beginDrag` in the payload, and by every other window's announcement; never cleared, only replaced | the lights of the shelves' names, "starred", the panel's rows and the section headers; not the drops, which act on their token | the same thing again is right. A, then B, then A again is judged as B | the same rule on the same record, so A, B, A in one window was wrong there too |

**(a) and (b): agreed.** Both are regressions of this run, by `3ab99fd65` and `3614d5e5a`: the targets were made to stand only on a record that a repeated drag does not set. `OpenListDropDoor.perform`'s own doc says a drop never depends on the drag having been seen to begin; since those two commits it did.

**(c): agreed in part.** Within one window it is as old as the rule. **What this run added is the case across two windows:** a board now hears what another window drags (batch 3), so A here, B in the other window, A here again is judged as B, where on main this window's record would still have said A. What would be seen, with A on Work and B on Ideas: over Ideas' name, dark where the drop files A there; over Work's name, **lit where the drop does nothing**; the headers the same; "starred" by B's star; and after a book, a shelf dragged again would be judged as that book, so an outline where its line belongs. What a drop does is right in every case.

**What bounds the fault in (a) and (b): a cancelled drag, not a landed one.** A row that moved is redrawn and makes its payload again (VX-1232's W-T); a row let go over nothing is not (VX-283's G4a, an Open row after a cancel). So the rows of the third walk begin with a cancel, and walk 1's S9, which landed both ways, could not have shown it.

### THE PINS (before the fix; each asks the state or the model, no window)

| The pin | What it will read before the fix, and why |
|---|---|
| `OpenListDropDoorTests.aRowDraggedAgainIsInFlightByItsSessionAlone`: a drag ends; the same row's session says `initial`, then, after another end, `active` alone, and no payload is made; the drops stand, the line is at the target, a later word moves neither, the end takes both down | **RED, 4 issues**, two a word: "a is dragged again, and the drops stand" (the old state hears only the end, so `dragging` stays nil) and "the line at c's top" (no line without `dragging`) |
| `OpenListDropDoorTests.aDropEndsItsOwnDragAndNeverTheNext`: a word after the drop starts nothing; the next drag is heard, whether the drop or the end came first; another row's late end does not end it | **RED, 3 issues**: the two "next drag" lines and "a's late end does not end b's drag". Its first line is a guard, green on both sides |
| `MCPTrailHandModelTests.aRowDraggedAgainIsInFlightByItsSessionAlone` · `.aDropEndsItsOwnDragAndNeverTheNext`: the same two, on the section's own state | **RED, 4 issues · RED, 3 issues**, for the same reasons |
| `BookcaseDragFaceTests.whatIsDraggedAgainIsWhatIsJudged`: A, B, then A by its session; four lights for a book, a late end, two lights for a shelf | **RED, 7 issues**: all seven lines after the first repeat (the seam's `dragSessionUpdated` hears nothing, so B is judged) |
| `DragPayloadTests.whatIsInFlightIsSaidByTheDragsSession`, a source pin: each of the five sources says itself through its session; the two lists' payloads say nothing | **RED, 2 issues**: `openListDrag.began(` and `drag.began(` are each still said once by a payload. Its five wiring lines are green from the seam on |
| Edited in place, green on both sides | `OpenListDragFaceTests.eachRowIsATargetedDropOnMainsRoadAndNoSessionFormRemains` (the row's session line with the row's own note, where it asked for the payload's `began`) · `DragPayloadTests`' entry for the Open row's payload · the spelling of six calls that now name their row |

**What no pin shows:** that a real session speaks at a repeated drag of these rows. For the Open row it was measured (G4a); for the AI section, the Bookcase's rows and names it is the walk's.

### THE FIX

- **(a) `OpenListDragState.dragSessionUpdated(_:of:)`**: `initial` and `active` say which row is in flight; `ended` ends that row's drag and no other's. The Open row's payload says nothing any more. Nothing needs it to: `initial` was measured 15 ms after it, on a pointer that has not left the row.
- **One thing the road needed here that the note's did not:** these drops STAND on the record. A session goes on speaking until its end, measured 1.8 s after a release, so a word after a landed drop would leave the list's targets standing over rows at rest, eating their clicks. `landed` holds from the list's own drop to the session's end (or the next session's `initial`), and a word in between starts nothing. It is not set when the end came first, so no order of the two can deafen the next drag.
- **(b) `MCPTrailDragState`**: the same, line for line, on its own state.
- **(c) `ShelfViewModel.dragSessionUpdated(_:of:)`** (in `BookcaseStrip.swift`, which imports SwiftUI; the model does not), through one helper, `View.saysBookcaseDrag(_:to:)`, on the book's row, the strip's names and the panel's rows. **The payload keeps its own announcement here:** `dragInFlight` is not observed and a target asks once, as its hover begins, so on a thing's first drag the record made with the payload is the earliest there is. It closes A, B, A in one window and across two.
- **What a drop does, says and moves is untouched;** what lights where changes for a repeated drag alone.
- **Cost:** about three words a second while a drag is held; (a) and (b) write nothing after the first, (c) writes one unobserved value a board.

**The lines of `Features/MCP/MCPTrailSection.swift`** (the numbers before this unit, at `2942d00bc`), for the MCP run:
- `:238-239` a comment · `:241` the session's call names its row (`of: entry.id`)
- `:248` `beginDrag()`'s comment · `:250-251` its `drag.began(entry.id)` gone, the token returned as before
- after `:314` one new private value, `landed`
- `:331-334` `dragSessionUpdated`, its comment and its body · `:338` in `ended()`
- As it stands now (`6b2ed4195`): `:238-239`, `:241`, `:248-249`, `:251`, `:315-317`, `:334-349`, `:353-356`.
- Nothing else: no view, no word, no row order, nothing the section lists, nothing of the wire.

### COMMENTS

Corrected in the files of the fix: `OpenListDrag.swift` (its head, `began`, the halves), `SidebarView.openRow`, `MCPTrailSection` (two), `ShelfViewModel.dragInFlight` and `dragBegan`, `BookDragSource`, the Bookcase drag's notification. **Left for the ticket**, each saying that a payload is made when a drag begins: `Core/Views/DragChipCanvas.swift:115` · `Core/Views/ReorderLineList.swift:94` · `Features/Settings/WingsPane.swift:220` · `Features/Takes/TakesStructureController.swift:328` and `CompareBoardView.swift:913` (both also name `ShelfViewModel.dragInFlight` as resting on it, which it no longer does) · `CompareBoardView.swift:2193` · `LensesBoardView.swift:640` · `Features/BookView/BookPanelModel.swift:754` · `BookLanes.swift:288`, `:314` and `:320` · `BookStructureModel.swift:266` · `BookDragToken.swift:39` · in the tests `BookDropFaceTests.swift:22`, `ChapterDropLineTests.swift:17` and `ReorderDropLineTests.swift:20`.

### EVERY OTHER READER (by reading; the whole app and test target searched)

| Reader | Verdict |
|---|---|
| `OpenListDropInFlight`, the halves' hits, the line, `dragInFlight(among:)` | read `dragging` as before; a row closed mid-drag still stands them down |
| `OpenListDropDoor.perform` · `MCPTrailDropDoor.perform` | call `ended()` first, as before; it now also marks the drop |
| The pins that set a flight by hand (`began`, `ended`) in `OpenListDragTests`, `OpenListStarredFilterTests`, `SidebarImportDropTests`, `MCPTrailTests` | `began` and `ended()` keep their names and what they do; none says a session's word after a drop but the new ones |
| `aDropWhoseDragEndsBeforeItsActionStillLands` · `aSessionEndBeforeTheDropsActionStillLands` · `anAISectionRowLandsWhereItsLineShowed` (end first) | the end now names the dragged row, which is the one in flight: cleared as before, and the drop lands on its token |
| `aDragWhoseRowWentAwayLeavesTheRowsDoorsActing` | no session word in it; unchanged |
| `MCPTrailHandModelTests.theFaceRendersItsDeclaredDoors` · `MCPTrailFoldTests` · `MCPIconTwinsTests` | ask for `.draggable(beginDrag())`, the ✕, the symbol, the header: all stand |
| `BookcaseDropLightTests` · `BookcaseDragFaceTests`' older bodies | start a drag by `beginDrag`, unchanged; `mountingTheBoardBeginsNoDrag` still asks that drawing makes no payload |
| `BookcaseCensusMenuTests` · `BookcaseStripChipTests` · `BookcaseMastheadPopoverTests` | read `BookcaseStrip.swift` for other lines |
| The twelve other suites that read `ShelfView.swift`, and those that read `SidebarView.swift` | ask for no changed line |
| `WingsPaneDragState` · `ReorderLineState` | types of their own with the old signature; untouched |

### THE ROWS FOR THE THIRD WALK

**R1 above becomes U1.** A hover off the row and back before every press; let go over the note's text or the margin where it says "let go".

| # | Drag | Must show |
|---|---|---|
| U1 | (a) an Open row X out over the text, let go; X again, down one, dropped | the line in the gap, and X moves |
| U2 | (a) X again at once, up one, dropped; within two seconds click another row's title | the line, X moves, and the click opens that note at once (no target left standing) |
| U3 | (a) X out, let go; another row Y down one, dropped | the line for Y; Y moves |
| U4 | (a) then a text file held over an Open row | the whole column outlined, as at rest |
| U5 | (b) with three rows of one client in the AI section: the first out, let go; the same row again under the last, dropped | the line under the last row; the row lands there |
| U6 | (c) window 1, "last edited" or a–z, All: book A (on Work) out, let go; book B (on Ideas) out, let go; A again, held over "Ideas", then over "Work", let go in the margin | "Ideas" outlined, "Work" dark. On the old code the other way round |
| U7 | (c) A out in window 1, let go; B out in window 2, let go; A again in window 1, held over "Ideas", let go | "Ideas" outlined |
| U8 | (c) the shelf Work's name out, let go; a book out, let go; Work's name again over the last shelf's name, let go | the line in the gap before it, not an outline round it |

**For the ticket, seen or not seen** (one row each: the thing dragged out and let go, then the same thing again onto another place of its own list, dropped; say whether the line shows and whether it lands): **V1** a wing's card in Settings ▸ Wings · **V2** a row of a reorder list (Book Settings' lanes) · **V3** a note's card on the Book page, and one in a laned gathering held over another lane's heading · **V4** a note's row in the Book Panel · **V5** a grip in Lenses · **V6** a grip in Compare.

### THE OLDER SURFACES, FOR THE ONE TICKET (by reading; none changed; all six the same on main)

On each, a thing dragged, let go over nothing and dragged again would set no record, and the drop, which acts on its token, would still land.

| Surface | Set (in the payload's closure) | Cleared | What a repeated drag would show |
|---|---|---|---|
| The Wings pane | `Settings/WingsPane.swift` `token(_:)` → `WingsPaneDragState.began` (the grip and the name, two sources) | its session's end; `placement(_:onto:rows:)` | no line; the card moves |
| The reorder lists (Book Settings' lanes, the mint gathering sheet) | `Core/Views/ReorderLineList.swift` → `began(_:)` | the session's end; `accept` | no line; the row moves |
| The Book page: cards, chapter headings, the navigator, a laned List | `BookView/BookStructureModel.swift` `postDragPayload`, `chapterDragPayload` | `dragEnded`; `acceptDrop` | no line; on a laned gathering **no lane lights at all** (`LaneMoveDoor.dragged` and `lit` are set there too); the drop still files or moves |
| The Book Panel | `BookView/BookPanelModel.swift` `dragToken(_:)` | `dragEnded`; `drop` | no line; the drop lands |
| The grips in Lenses | `Takes/LensesBoardView.swift` `beginDrag(_:)` → `TakesStructureController.beginReorderDrag` | `reorderDragEnded` | no line; the block moves |
| The grips in Compare | `Takes/CompareBoardView.swift` `beginDrag()` → `beginReorderDrag(postID:blockID:)` | `reorderDragEnded` | no line; the block moves |

### THE WINDOW AND THE OLD STATE (plans; the product is not built)

- **P0, the suites this unit changes, 69 tests in 7 suites:** `OpenListDropDoorTests` 18 (was 16) · `OpenListDragFaceTests` 4 · `OpenListDragMountTests` 8 · `SidebarImportDropTests` 11 · `MCPTrailHandModelTests` 9 (was 7) · `BookcaseDragFaceTests` 10 (was 9) · `DragPayloadTests` 9 (was 8).
- **F1, `pins`: 229 to 233** (two, one and one; 35 suites). **F2, `reg`: 700 to 702 executing of 704** (`MCPTrailHandModelTests`' two; 115 suites).
- **One old state for all three fixes, twelve product files, no test file.** `ShelfView.swift` and `ShelfViewModel.swift` are in both of tonight's lists; the older content serves both, since this unit's part of them is one line of wiring and comments.

| Goes back to | Files under `App/Variorum/Variorum/` |
|---|---|
| `bdebca902` (round 3) | `Features/Pool/SnippetsSurface.swift` · `Features/Pool/BlocksAreaView.swift` |
| `f73b5e6ef` (the note's row) | `Core/Views/NoteDragToken.swift` · `Features/Library/LibraryCatalogView.swift` · `Features/Pool/PoolPostsView.swift` · `Features/Shelf/NoteRowDrop.swift` · `Features/Shelf/ShelfView.swift` · `Features/Shelf/ShelfViewModel.swift` |
| `1350081cc` (this unit's pins) | `Features/Library/OpenListDrag.swift` · `Features/Library/SidebarView.swift` · `Features/MCP/MCPTrailSection.swift` · `Features/Shelf/BookcaseStrip.swift` |

- **O1: P0's seven, `BookcaseDropLightTests` (13) and `SnippetsDropTests` (11): 93 tests in 9 suites. Exactly 13 fail, by 38 issues:** this unit's six by 24 (4 · 3 · 4 · 3 · 7, and 3 for `whatIsInFlightIsSaidByTheDragsSession`, since the older `ShelfView` lacks its wiring line too); the note's row's four by 10; round 3's three by 4.

## UNIT 2 — THE BUILD SESSION

(A fresh session's. The one that wrote unit 2 is past its context line; this one takes the work from this record and the three commits.)

### LIVE STATUS

**Not done (said first):** no hosted leg has run on this unit, the old state is not built, and nothing of it has been on a screen. Two bodies of `OpenListDragMountTests` post clicks and three of `DragPayloadTests` need an editor or a store: they were not read off screen, and P0 runs them.

| # | Piece | State |
|---|---|---|
| U0 | The reading: the record, the three commits line by line, every file they touch, the SDK's own declaration of a drag session's words | DONE, 02:26 to 02:32 |
| U1 | What the eye found (below) | DONE: no line the compiler should refuse; one fault in the fix by reading (D1), one gap in a pin (D2), one comment (D4), one suite for the lists (D6) |
| U2 | The pins off screen on the pins' commit | DONE 03:28: RED exactly as predicted, 23 issues; the other 81 bodies green (THE READINGS) |
| U3 | The mends, then the pins and the suites' other bodies | DONE: `3c319da88` (D2's words, red on `6b2ed4195`), `0f37bf18e` (D1), `f59e7d79b` (D4, a comment). On the mended code 87 of 87 bodies green, 1,933 questions, 03:29 |
| U4 | The left-windows scan, the source pins | DONE 03:30: 925 files, 346 make a window, 0 uncovered, nothing unparsed; twenty source pins, 556 questions, 0 issues. The four core suites, by filter, ended 03:40:01: "✔ Test run with 6 tests in 2 suites passed after 14.930 seconds." and "✔ Test run with 5 tests in 2 suites passed after 1.630 seconds." (log `core-u2-pins.log`) |
| U5 | The one build into `App/Variorum/DerivedData/vx1361-b3` | **"** TEST BUILD SUCCEEDED **", exit 0, ended 2026-12-25 03:37:12**, from `f59e7d79b`; ONE start (`bft-u2-fixed-1`, 03:31:16, one other build running); the app's signature verifies |
| U5b | The suites' bodies on the BUILT library | DONE 03:39: 104 tests of twelve suites, 114 readings with their cases, 2,315 questions, **0 issues**, no window on screen; six of `OpenListDragMountTests`' eight and all eleven of `SidebarImportDropTests` among them |
| U6 | The window plan and the old state | CONFIRMED, one suite added to F1 (THE WINDOW PLAN AS IT STANDS) |

### WHAT THE EYE FOUND

**The calls against their signatures: no doubt left.** In the SDK `DragSession.Phase` has `initial`, `active`, `ended(DropOperation)` and `dataTransferCompleted` on the Mac (`ending` is not available there), is `Sendable` and `Hashable`, and prints itself; so the two switches need their `default`, the pins' `[DragSession.Phase.initial, .active]` stands, and a word after the end changes nothing. Every caller of the two states' `dragSessionUpdated` names its row (two in the app, the rest in three test files), each with the right type (`String` on the Open list, `UUID` in the AI section: `rows[0]` is one). The Bookcase's new function is an extension of the model in a file that imports SwiftUI; the model's `beginDrag` is reachable from it, and `dragInFlight` can be read by a pin. The four test files that name a session's word import SwiftUI. No pin reaches a private name; no new name is one Testing also has.

**The doubts.**

| # | Where | What | Expected | The smallest mend |
|---|---|---|---|---|
| **D1** | `Features/Library/OpenListDrag.swift:150` · `Features/MCP/MCPTrailSection.swift:344` | **A late `active` of the last row takes the flight from the next one.** Row a is let go over nothing and its session has not ended yet; row b's drag begins (`initial`: b is in flight); a's session says `active` once more: `landed` is false and `dragging` is not a, so `began(a)` runs. a is in flight and the target is cleared. b's next word takes it back within about 0.35 s and clears the target again. The halves stand all the while, so no `isTargeted` comes until the pointer crosses into another half: the line is out, or judged by a. The drop still lands, by its token. The function's own words are that a row's end ends no other's drag; a row's late word does | the compiler: nothing. The pins as written: green, none asks. One more word in the pin (D2): red on `6b2ed4195` | in `.active`, `dragging != noteID` becomes `dragging == nil` (one condition in each file): a word starts a flight only where none is. `initial` still takes over from whatever stood |
| **D2** | `OpenListDragTests.swift:802` · `MCPTrailTests.swift:675`, `aDropEndsItsOwnDragAndNeverTheNext` | **Does the pin hold its name? In part.** Held: a word after a landed drop starts nothing (green on both sides); the next drag is heard after that session's end, whichever of drop and end came first; another row's late END does not end it. **Not asked:** a next drag that begins BEFORE the last session has ended. By reading, the flag does not eat it (`initial` clears `landed`), and the late `active` does (D1) | green as written | before the last question of each pin: a landed drop, b's `initial`, a's `active`, a's end; then the one question that stands there now. No question is added after a red one, so the old code still reads 3 issues |
| **D3** | the same two functions, `landed` | Two limits, by reading, neither mended: (1) a drag whose first heard word is `active`, begun while the last drop's session has not ended, is not heard until that end; both sessions whose words are on record said `initial` first (VX-283's drags D and G1; for a repeated drag only the count is there). (2) Two landed drops, the second made before the first one's session has ended: the first's end clears the flag, and a late `active` of the second would stand the drops up until its own end | nothing | none. The 1.8 s on record is of a CANCELLED drag; the end after a landed drop has never been measured on either list. Walk row U2 (a click within two seconds of a landing) would show it. If it does, the flag has to know the session (`DragSession.id`), not only that a drop landed |
| **D4** | `Features/Library/OpenListDrag.swift:198-201` | The door's comment says "a drop never depends on the drag having been seen to begin". `land` does not; the targets do, since they stand only once the drag is heard | a comment; no pin reads it | the sentence says what `land` reads and no more |
| **D5** | `Features/Shelf/BookcaseStrip.swift:97-102` | The same late word on the Bookcase: after each such word of a's, until b's next one (about 0.35 s) and for as long as a's session goes on speaking, a hover that begins is judged by a, and stays so for that hover. It is the limit unit 1's record names | nothing | none in this run: nothing is ever cleared there, so what stands cannot tell a late word from a new drag; the session's id can (`DragSession.id`), and the rule by it is VX-1468's |
| **D6** | the lists | `BookcaseStripChipTests` (1 test) reads `BookcaseStrip.swift` by name; unit 2 changed that file, round 1 had not, and neither `pins` nor `reg` holds the suite (batches 1 and 3 had it in theirs). It asks for the chip's fill, on lines that did not change | green | add it to F1: 234 tests in 36 suites |
| **D7** | `Features/Shelf/ShelfView.swift:739` | One more call in the longest chain of the file, the book's row | at worst the compiler gives the chain up as too long to check | only if it says so: the row's drag source and this call become one modifier, in the same file |

**No pin is hollow by reading.** Each new one was followed word by word through the state as the pins' commit has it and as the fix has it: 4, 3, 4, 3, 7 and 2 issues before, none after, as the plan predicts, with D1's mend and without it.

**The counts and the old state, read again:** 69 tests in 7 suites; 233 and 702 of 704; the twelve files, whose three origins fit one another by their signatures; 93 tests in 9 suites, 13 reds by 38 issues. D1, D2 and D4 move none of it. D6 adds one test to F1.

### PART 2, IN ORDER

1. **Before the fix.** The built library is the tree of `2942d00bc`, which has none of this unit, so the two states and the Bookcase's extension go into the program itself as the pins' commit has them (`OpenListDrag.swift`, the drag state of `MCPTrailSection.swift`, the extension); the source pin reads an export of that commit. Five pins in one program, the source walks in another.
2. **On the fix as it stands (`6b2ed4195`):** the same, and D2's added words, to see D1 red before it is mended.
3. **The mends:** D2 with D1 (the pin, then the condition), then D4; each its own commit. The programs again, with every body of the seven suites that needs no window on screen.
4. The scan, the standing source pins, the four core suites.
5. The build; then the programs once more on the built library.
6. The window plan.

**Expected:** six or seven small compile-and-read cycles, one core run, one build, and a second build only if the test target refuses something a program cannot show.

### THE READINGS (print-only programs, no window ordered in)

| The pin | The pins' commit `1350081cc` | The fix `6b2ed4195`, with D2's words | Mended `0f37bf18e` |
|---|---|---|---|
| `OpenListDropDoorTests.aRowDraggedAgainIsInFlightByItsSessionAlone` | RED, 4 | green | green |
| `OpenListDropDoorTests.aDropEndsItsOwnDragAndNeverTheNext` | RED, 3 | **RED, 1**: "a's late words do not end b's drag" | green |
| `MCPTrailHandModelTests.aRowDraggedAgainIsInFlightByItsSessionAlone` | RED, 4 | green | green |
| `MCPTrailHandModelTests.aDropEndsItsOwnDragAndNeverTheNext` | RED, 3 | **RED, 1**: "a row's late words do not end another's drag" | green |
| `BookcaseDragFaceTests.whatIsDraggedAgainIsWhatIsJudged` | RED, 7 | green | green |
| `DragPayloadTests.whatIsInFlightIsSaidByTheDragsSession` | RED, 2 | green | green |

Each red is on the line the record predicted, for its reason. The first column was read with the pins as they stood at that commit, and again at 03:39 with D2's words in them: the same 23 issues, each of the two pins at 3. The programs: `probes/unit-2-offscreen.txt`.

**The mends.** (1) `3c319da88`, test only: in both pins a drop lands, another row's drag begins, and the first row's session says `active` and then its end; the one question that stood there stands after them. (2) `0f37bf18e`: `.active` names the row in flight only when none is named. It changes what the fix does, at the orchestrator's call; the trace is D1. What it rests on: a drag that begins while another row still stands as the one in flight is heard by its `initial`. (3) `f59e7d79b`: the door's comment. Nothing failed to compile, and D7 did not come up.

**Machinery.** One build of the app, eight small compiles of print-only programs (six programs, one of them twice, and the scan) and one core run, all at `nice -n 10`; nothing compiled or run after 03:40:01. No debugger, sampler or tracer; no stage claim; no app started; no preference file left.

**The MCP file since `6b2ed4195`:** one line, `:344`, `dragging != id` now `dragging == nil`.

### THE WINDOW PLAN AS IT STANDS

**The product:** `App/Variorum/DerivedData/vx1361-b3`, built from `f59e7d79b`. Counted again from the declarations:

| Leg | Selection · `--expect-at-least` | Predicted, before it runs |
|---|---|---|
| **P0** | the seven suites · 69 | "✔ Test run with 69 tests in 7 suites passed" |
| **F1** | `pins` and `BookcaseStripChipTests` · 234 | "✔ Test run with 234 tests in 36 suites passed" |
| **F2** | `reg` · 702 | "✔ Test run with 704 tests in 115 suites passed", two skipped by their own knob |
| **O1**, the twelve files back, at the orchestrator's word | P0's seven, `BookcaseDropLightTests`, `SnippetsDropTests` · 93 | 93 tests in 9 suites; exactly 13 fail, by 38 issues |

**The mends move none of O1.** The four files of this unit still go back to `1350081cc`, which has neither the mend nor the comment; the state there hears only an end, so D2's added words change nothing before the one question, and each of the two pins stays at 3 issues: read off screen.
