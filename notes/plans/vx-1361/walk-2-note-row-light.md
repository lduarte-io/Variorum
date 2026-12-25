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
- What makes SwiftUI make a row's payload again. In VX-283's G4a the list's own record of its drag had been cleared between the two drags (by reading) and the payload was not made again; nobody has measured a row that was redrawn. The fix does not depend on the answer.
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

**A limit, by reading:** if one row's last `active` came after another row's drag had begun, the board would judge by the first note until the second's next word, about 0.35 s, and then read again.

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

**Not done (said first):** nothing of this unit has been compiled, run or read off screen, and nothing of it is in `App/` yet: the hosted legs of tonight's fix read the app's sources from this worktree while they run, so its code waits for the orchestrator's word as text and patches.

| Piece | State |
|---|---|
| The trace, three surfaces | DONE, by reading |
| The seam, the pins, the fix | planned below as text; into `App/` at the orchestrator's word, in that order, a commit each |
| Compile, the pins off screen before and after, the build | wait for the orchestrator's word |

**Test files this unit touches, named first:** `OpenListDragTests.swift` · `SidebarImportDropTests.swift` (one call's spelling) · `MCPTrailTests.swift` · `BookcaseDragFaceTests.swift` · `DragPayloadTests.swift`.

### THE TRACE

| Surface | Where the record is set and cleared | What stands on it | A repeated drag here | On main (`6ad788f43`) |
|---|---|---|---|---|
| **(a) the Open list** | set by `began` in the payload's closure (`SidebarView.openRow`), nowhere else; cleared by the session's end and by a drop | the halves, the row's own drop and the end zone (`OpenListDropInFlight`), the halves' hits, the line | **no target of the list's stands: no line, and the drop does not land.** The column's import behind them takes no such token | the targets always stood, and a drop acts on its token: it landed, with no line |
| **(b) the AI section's rows** | set by `began` in `beginDrag()`, the payload; cleared the same two ways | both halves (`if drag.inFlight(in:)`), the line | **the same: no line, no landing** | the halves always stood: it landed, with no line |
| **(c) the Bookcase's books and shelves** | set by `ShelfViewModel.beginDrag` in the payload, and by every other window's announcement; never cleared, only replaced | the lights of the shelves' names, "starred", the panel's rows and the section headers; not the drops, which act on their token | the same thing again is right. A, then B, then A again is judged as B | the same rule on the same record, so A, B, A in one window was wrong there too |

**(a) and (b): agreed.** Both are regressions of this run, by `3ab99fd65` and `3614d5e5a`: the targets were made to stand only on a record that a repeated drag does not set. `OpenListDropDoor.perform`'s own doc says a drop never depends on the drag having been seen to begin; since those two commits it did.

**(c): agreed in part.** Within one window it is as old as the rule. **What this run added is the case across two windows:** a board now hears what another window drags (batch 3), so A here, B in the other window, A here again is judged as B, where on main this window's record would still have said A. What would be seen, with A on Work and B on Ideas: over Ideas' name, dark where the drop files A there; over Work's name, **lit where the drop does nothing**; the headers the same; "starred" by B's star; and after a book, a shelf dragged again would be judged as that book, so an outline where its line belongs. What a drop does is right in every case.
