# VX-1361 BATCH 3 — the Bookcase's and Snippets' drops (VX-1357 · VX-1358 · VX-1337's book-row half)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 3 BRIEF", with the orchestrator's notes for this batch (LIFT given; no app build until BUILDS FREE; one walk serves batches 2 and 3). Nothing here is canon; what canon or another batch should take from it is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no hosted run of this batch has been green. Its one hosted leg (F1, by the orchestrator, at `419fdaa84`) was RED, for a fault in the pins' rig that is traced and mended; no session of this batch claimed the stage or launched the app. **The old tree is checked out and NOT BUILT.** Every RED and GREEN below is PREDICTED, PENDING the window; nothing is walked, and batch 2 was never walked either (its rows ride this walk).

*Three sessions wrote this; the third's own section is THE FIX SESSION. The first (to `6f7f6fc48`) wrote every piece without one compile. The continuation read that diff as its reviewer and carries the builds and the window plan; what it found is under THE CONTINUATION'S READ.*

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: the brief's records, SurfaceContracts (The app, The Library, The Bookcase and books, Doors: Import), VX-1232's legs H and I with their kept stills, batch 1's walk stills | DONE |
| 1 | The traces | DONE (`4988ae5cb`; below) |
| 2 | The seam, kept on the old tree | WRITTEN, COMPILED on the fixed tree with no fix (`62be09aee`) |
| 3 | The pins | WRITTEN (`adbe72af0`, edited since by `8fba2177b`, `079e817fb` and `419fdaa84`), all COMPILED on the fixed tree with no fix |
| 4 | The fixes: the Bookcase (`2bbd5da37`) · Snippets (`ae10151c9`) · read back once (the commit after) · the board's own target (`94c471ac5`, replaced by `079e817fb`) | WRITTEN, COMPILED: the app compiled and linked with no fix and no new warning in a touched file |
| 5 | The continuation's read of the product diff, before any build | DONE — two edits: the import pin's words (`8fba2177b`), the board's own target (`94c471ac5`) |
| 5b | Two print-only probes (`probes/drop-answers.swift.txt`, `probes/light-after-a-drop.swift.txt`) | RUN: one pin and one phrase of P-1361-B3-8 falsified, one product fault of this batch found (WHAT THE PROBES ANSWERED) |
| 5c | The two mends, on the orchestrator's call O-1361-4 | DONE: the outline goes out after a drop (`079e817fb`); a shelf dropped where it stands, said truly (`419fdaa84`) |
| 5d | The fixed tree, `DerivedData/vx1361-b3` (replaced by row 5h) | BUILT at `419fdaa84` (`bft-b3-fixed-3`: "** TEST BUILD SUCCEEDED **", exit 0 at 06:29:37; no compile fix in any of the batch's builds). An earlier build at `94c471ac5` was never run |
| 5e | The early check for a DEBUG-only name · the counts by declaration · the checklist against batch 2's | DONE at `419fdaa84` |
| 5f | The old tree's first checkout, at `419fdaa84` | Replaced by row 5i |
| 5g | The red first leg (F1, 2026-12-24 06:32): **the third session, THE FIX SESSION** (its own section below) | DONE: the traps stopped (`c0e54caa4`); the seven failures traced to one cause in the RIG, shown off screen and mended (`78f81b752`), the product right and unchanged; P0 then passed hosted, 14 of 14, with a warning outside every test, traced; its first mend overruled (O-1361-5) and taken out, the pin re-shaped as called (`c5ec3fcb6`); every test file the run touched read for traps, older ones mended in four (`a01d0c0ff`) |
| 5h | The fixed tree, rebuilt | **BUILT at `a01d0c0ff`** (`bft-b3-fixed-5`: "** TEST BUILD SUCCEEDED **", exit 0 at 08:56:32, 2026-12-24; no compile fix, no warning in a touched file; six test files recompiled, the app's own code is still `419fdaa84`'s). Signatures verify; the test binary holds the re-shaped pin's words. The off-screen program run again at 08:58 on the re-shaped pins: all nine tests, every case, as they ask, no window on screen. The DEBUG-only sweep: the same report as at `78f81b752` |
| 5i | The old tree, re-made at `a01d0c0ff` | CHECKOUT DONE and checked (product files as the pins commit's but for main's Release fix and the one kept declaration, `ZZOldTreeDropEntry.swift`; test files equal to this tree's). **BUILD NOT STARTED:** a whole tree takes about an hour and a half; the stage holder has not freed it yet |
| 6 | The window: P0 (the batch's own pins alone), F1, O1, F2 | F1's first run RED at `419fdaa84`; P0 run once at `78f81b752`: 14 of 14 passed, the runner's verdict RED for two issues outside every test (THE FIX SESSION, 5). All four legs PENDING the rebuilt trees and the orchestrator's GO |
| 7 | The walk (the checklist below, batches 2 and 3) | PENDING its driver |

**Machinery.** On 2026-12-24 at about 04:21:56 the orchestrator stopped the first build itself (`kill -INT 75393`, the build's own pid), because the stage holder needed the machine quiet at once for another effort's timed tests; it exited at 04:22:01 ("** TEST BUILD INTERRUPTED **", exit 75). The continuation session sent no signal: it found both pids gone and no compiler of this tree left. `DerivedData/vx1361-b3` stands as it was, and the next build went on from it at 04:48 on BUILDS FREE.
The fix session (from 06:40) ran two small compiles and two print-only programs of its own and one build (07:08:44 to 07:21:49), each begun with fewer than three builds running and each ended by itself; nothing of it is running at 07:22. The two programs left 24 empty preference files in the user's Library, one per board they mounted (`bookcase-drop-light-<uuid>.plist`); they were checked by time and content and removed.

**What a fresh session does next:** the first row above that is not DONE: build the old tree by the WINDOW PLAN's command (count the builds first), check its product, and end with READY for O1. Worth its two minutes before the window: the off-screen probe again (`probes/bookcase-pins-offscreen.txt`), linked to the OLD tree's app library, to read the six Bookcase reds O1 predicts with the mended rig.

## THE TRACES

**1. A book over a shelf's chip, and a chip along the strip (VX-1357): the light was drawn, and could not be seen.** Read from the kept stills of VX-1232's leg H (pixels, the dark Study voice):
- *The ink.* The outline is a 1-pt stroke of the hairline token on the chip's own wash. In `H5-held` the held chip's edge reads (33, 50, 43) on a chip of (28, 42, 36): about 1.1 to 1. All's section header lights the same ink under its name (`H4-held`), where it is the row dividers' own line and reads as one of them.
- *The cover.* A book's drag image is its title on opaque paper, centred on the pointer: 104 by 32 pt in `H1-held`, over a Welcome chip of 74 by 22. The outline stood on the chip's edge, so all of it was under the image; a trace of it shows through at one level of colour.
- *The chip's reorder.* It drew the same outline around the whole target, where the drop means "before this one", and it drew it over the chip right after the dragged one, where the drop moves nothing (`H5-held-next`: `shelfNameDropLights` refused only the chip itself).
- So it is a fault in the face, not a walk artifact: the rule answered, and the answer was invisible.
- *Beside it, the same silence across windows.* What is in flight is remembered by the window's own shelf model, so a book dragged from another window's Bookcase acts here with nothing lit, and one held after an older drag in this window is judged by the older book.

**2. A note's row over a book's row (VX-1337's half).** The row's drop hears no hover and no window ever learns which note a drag carries, so nothing can be lit; and `ShelfViewModel.addPost` clears the last error and says nothing when a plain add lands.

**3. A file over a book's row.** Batch 1's walk (row C6b) answered it: the row's own target stands in front of the board's, takes no file, and AppKit does not ask the board behind it. By the same reading All's section headers do the same: each is a target of its own over the board.

**4. Snippets' two drops (VX-1358).** Both are handed `isTargeted: nil`, and the import's outcome goes nowhere: the area draws its own models' words and never the import's. With no group at all the drop answers false and says nothing. (That a text file landed nothing at all was batch 2's trace 3, mended there.)

## WHAT WAS BUILT (one pointer per piece)

- **A shelf's name lights where it can be seen** — `Features/Shelf/BookcaseDropLight.swift`: the app's drop ink (`ring`, 2 pt: what every reorder line already wears), an outline that stands out 7 pt above and below the name, so that the title at the pointer never covers both of its edges; a dragged shelf shows a line in the gap it lands in. The strip's own height and every chip's place are unchanged (the names' scroll view took the strip's padding as its own air). The starred word, the ⋯ panel's rows and All's section headers wear the same ink.
- **One rule for the light and the drop** — `ShelfViewModel.shelfNameDropLights` reads `ReorderDropRule` for a dragged shelf, and `drop(_:onShelfName:)` acts on the same answer: a shelf dropped where it already stands writes nothing.
- **Every window hears what is in flight** — a book's or a shelf's drag, and a note's, say so as they begin (`variorumBookcaseDragBegan`, `variorumNoteDragBegan`), since a target cannot read a payload while it is held.
- **A book's row under a note** — `Features/Shelf/NoteRowDrop.swift`: what the note already is, read once per drag, and the pure rule of which rows light. The landing is a receipt in the words the note's own Add to Book says (`AddToBookCopy.added`, one home now).
- **What stands on the board hands a file to the board's import** — `Features/Shelf/OnBoardDrop.swift`, one delegate for a book's row and a section's header: their own tokens first, else `BookcaseImportDrop` itself, which lights the board's outline and lands the file as beside the rows. No second import road.
- **Snippets** — `BlocksAreaView.importDrop`: batch 2's `PlainImportDrop` on both targets, each lighting itself; the outcome said on the page's own line (`SnippetsAreaModel.say`).
- **Met on the way:** the page's line drew a refusal in the receipt's ink when a card's older receipt stood behind it, and a page's older words hid a card's newer ones; both would have shown at once with the import speaking there, so the line now knows which it is drawing and a card's act clears the page's words.
- **Not touched:** what a note's drop does, which books accept a note, the choice sheet, any order rule, `DocumentImporter.swift`'s import, `Shared/`, `Sources/`, the editor. **No DEBUG oracle, probe or trace was added.**

## THE CONTINUATION'S READ (the product diff read once as its reviewer, before the old tree)

1. **A pin still asked for the old words.** `ImportFacesTests.droppedTextLandsInThePoolAsScraps` wanted "Added to the pool.", which P-1361-B3-5 changed; the fixed tree would have failed there. It asks for "Added to Snippets." now (a group its door did not name takes the page's name). `8fba2177b`.
2. **The board's own target did not share the light it lends.** One outline is set by the board's target and by everything standing on it. A row or a header sets it again as the file moves, so another target's late farewell cannot put it out; the board's own did not, so a file carried off a row onto bare board could go dark there and stay dark, if AppKit tells the row second. The board wears the same target now (`OnBoardDrop` with no drags of its own), and `theOutlineStandsAsAFileCrossesFromARowToTheBareBoard` drives the crossing both ways round. `94c471ac5`. Which of the two AppKit tells first cannot be read off screen; walk row D3 shows it. **This edit was wrong as made:** it spread a fault of the row's delegate to the board (WHAT THE PROBES ANSWERED, 3); `079e817fb` replaced it, and the guard stays.

3. **Every lit face against the rule, read beside the operations.** A book's row lights on the facts `addPostToReading` and `collectPostIntoSmartReading` refuse on (another wing, finished, already in, the note cap); the ownership choice opens a sheet, so it lights; an archived note joins a book and is refused by a gathering, and the rule says the same. A shelf's name and its drop ask one function. No drop's act changed but P-1361-B3-8's (a shelf dropped where it stands writes nothing) and a file on a row or a header. The strip's height and every chip's place come out unchanged by arithmetic: 10 + (chip + 2) + 8 before, 4 + (chip + 14) + 2 now, the same middle.
4. **New words, sentence case, all PROVISIONAL:** "Added to ‹group›.", "There is no group to add it to yet — make one first."; the Bookcase's 'Added to “X”.' is the chip's own. **No DEBUG symbol is added or used** by the batch's product files.
5. **The early check for a DEBUG-only name** (the text sweep over `419fdaa84` and over `origin/main` at `5485357b9`): four entries are new by name and file, all of them the word `_`, an argument without a label (`NoteDragToken.swift`, `BookcaseDropLight.swift`, `NoteRowDrop.swift`, `OnBoardDrop.swift`); three files hold more of the same `_` than on main and one holds fewer. None is a DEBUG name. The compiler stays the authority.

## THE FIX SESSION (the third session, 2026-12-24 from 06:40: the red first leg traced and mended)

**1. The traps, stopped first.** Both strip pins read past an array their own count had just found short; the two counts are `try #require` now, so a short strip fails the pin and the host lives. The same kind of trap stood unmet in the picture's own reading: a region wholly off the picture made an upside-down range, which also kills the host, and two pictures of different sizes answered "no change". Either now records an issue of its own, so a dark guard cannot pass on it (`DropPicture.changes`). Nothing a pin asks has changed. Read and left alone, each fixed by its own dressing or already required: `shelves[0]`, `world.lit[0]`, the two Snippets targets (`#require`d at two), the `Reading!` and `Container!` a pin's dressing fills before its body runs.

**2. The trace, from the leg's own log (06:45).** One cause explains all seven, and it is in the rig: **the pins held the drag one title bar too low.** The board says where it drew a row or the strip in SwiftUI's `.global` space, which runs down from the WINDOW's top, title bar included; the targets, the points and the pictures are read in the hosting view's, which starts under it. `IndexClickCaretTests` measured that fact long ago and five other rigs convert for it; this one compared the two as they stood. The two sessions that wrote the pins probed in a BORDERLESS window, where the two spaces are one, so nothing they saw could show it. The size, read off the leg's own numbers: held "over b holds it", what lit was a box from y 188 to 221, the outline of the NEXT row (that book's own row, by the pin's region, ends at 219 in `.global`, which is 187 in the picture's space): the two stand 32 pt apart, and a row is 34.

| The pin | What it was really held over | So |
|---|---|---|
| `aBookHeldOverAShelfsNameLightsItWhereItCanBeSeen` | the strip's box, 32 pt low, holds All's first header and no name: 1 found | short of 3, then the trap (twice) |
| `aShelfDraggedAlongTheStripShowsTheLineItLandsAt` | the same box over a board with no books: 0 found | short of 4, then the trap |
| `aBookLiftedInAnotherWindowLightsHereToo` | "Ideas" was Work's own header, the book's own shelf | takes the drag, rightly dark |
| `aNoteHeldOverABooksRowLightsWhereItWouldAct` | "a plain" was "b holds it" | rightly dark |
| `aNoteOverARowThatWouldOnlyRefuseIsDark` | "b" was "c owned", "e full" was "f collects" (both rightly lit), "h dead" was the bare board (rightly no) | three issues |
| `aNoteThatJoinsABookIsSaid` | dropped on "b holds it", which has the note | rightly silent |
| `theOutlineStandsAsAFileCrossesFromARowToTheBareBoard` (BOTH cases failed at the premise; the first also at the outline) | "the row" was the bare board, so row and board were one target | the premise fails |

**And one pin was green for nothing:** `aFileOverWhatStandsOnTheBoardIsTheBoardsImport` held its file over the bare board for "a book's row" and over the row for "a section's header"; no header was driven at all. The mended rig asks, for a row, a header and the board, that the target it found IS that thing. AppKit's "Invalid view geometry: width is infinity." is no part of it: the same words stand in batch 1's legs, green, on the board as it was before this batch.

**3. The trace, shown (07:02 and 07:06; `probes/bookcase-pins-offscreen.txt`).** A print-only program mounts the real `ShelfView`, out of the app library built at `419fdaa84`, in a TITLED window made deferred and never ordered in, and runs the pins' own bodies with each expectation printed:
- *as they ran:* the window is 892 tall and its view 860, so the title bar is 32; the strip reads at y 76 while its names stand at 55 to 77; and every failure of F1 comes back, line for line and count for count (1 name, 0 names, 216, 315, 334 twice, 335, 387, 389, 390, the crossing's premise);
- *with the frames put into the hosting view's space, and nothing else changed:* **every pin reads as it asks**, all nine tests, every case. The chip's light stands from y 48 to 84 round a name at 55 to 77; the reorder line in the gap before "Later"; the note's outline round the whole row; the file's outline up over a row, a header and the board, and out after each drop.

**So the PRODUCT IS RIGHT in all seven, as built at `419fdaa84`, and not one line of it changes.** Only the rig was wrong. That is an off-screen reading of the mounted board, not a hosted run: the window plan's first leg is the proof.

**4. The mend, in the rig alone.** `Board.reported` turns a frame the board says of itself into the hosting view's space, for a row, the strip and the board's edge; every row pin now takes its target from `Board.target(of:)`, which requires that the target it found is that row's own; and the file pin requires the same of a row, a header and the board. **No pin asks less than it did, and three ask more.** No provisional call moves.

**5. P0, run by the orchestrator at 07:24 on the tree at `78f81b752`** (evidence `App/Variorum/DerivedData/vx1361-b3-w/P0/`). The run's own line: "✔ Test run with 14 tests in 2 suites passed after 38.777 seconds with 4 warnings." 14 of 14, no restart: **the trace holds in the app's own host.** The runner's verdict was still RED (1), and F1 was not run: two issues (each logged twice over, so four lines) were raised outside every test, "`@Dependency(\.withRandomNumberGenerator)` has no test implementation", from `FractionalIndex.swift:46`.
- *Which test, and why.* One: `aShelfDraggedAlongTheStripShowsTheLineItLandsAt`, and in it one act, the shelf that moves. **Both suites already give their scope the standing override** (`withBoard`, `withPage`: the line every hosted suite uses); that act runs where no scope reaches. A shelf's name is a `dropDestination`, and SwiftUI runs its action after `performDragOperation` has answered (WHAT THE PROBES ANSWERED, 2), outside the test's task, so `FractionalIndex.between`, which reads its caller's context, finds nothing.
- *The other landings keep the scope, and need nothing.* A row, a header, the board and Snippets' two targets are `DropDelegate`s, whose `performDrop` runs inside the call. The first leg shows it for files and snippets: in its last launch three files and a snippet landed, each minting positions, and nothing was raised. For a note joining a book it is by reading, the same delegate shape; P0 cannot show it, because the library keeps the value of the first such read for the whole process and says nothing after it. The next P0 can.
- *Clock and ids* are safe on the same road: `Operations` captures both when the session is made, and P0 names no other key.
- *Why nothing showed it before.* In the first leg that test stopped at its count, before any drop. The off-screen program is no test process, so the library answers with the live value there and is silent. (So it is not that no drop had landed: four had.)
- *The first mend, overruled before it was built* (O-1361-5): a helper that made the pin's random source answer outside the test by resetting the library's process-wide cache (`1f2b12870`). The test host is the app, which installs its store and owner through that same preparation once per process, so the reset could reach every later suite. It is gone, with its import.
- *The mend, as called.* The shelf that MOVES is no longer landed through the drop's action. The pin keeps the line where it will land, the dark own slot, and the REAL drop of a shelf where it already stands (nothing written, no position minted). It lands the moving shelf from its own task through **`ShelfViewModel.drop(_:onShelfName:)`, the one entry the action calls**, on the strip and in the ⋯ panel alike (`BookcaseStrip.swift`, both sites: `model.drop(payload, onShelfName: shelf.id)`).
- *One rule: YES, today.* The light (`shelfNameDropLights`) and the landing (`drop(_:onShelfName:)`) both ask `shelfMoves`, which is `ReorderDropRule.moves(_:before:in:)`, about the same name's id, and both mean "right before this name". The pin shows it by what happens: all nine pairs of three shelves, each asked for its light and then landed; it lights exactly where the order changes, and lands right before the name.
- *What stands in for the action's own evidence:* a REAL drop of a book on that same name, through AppKit's steps, files it on that shelf. It is the same action and the same entry, and it mints nothing (`setReadingShelf` writes the shelf and clears the place), so nothing is read outside the test's scope.
- *Every other pin of the batch, looked at again on the fixed tree.* The only `dropDestination`s are the shelf names' (`bookcaseDropSite`: the chips, the starred word, the panel's rows). The pins hold a book over the starred word and over names, and drop only the two above. The other drops (a note on a row, twice; a file on a row, a header and the board; words, a picture and words with no group on Snippets) go to delegates. **None other mints outside the test's task.**
- **What no hosted pin shows any more:** that a real drop of a moving shelf lands it. The walk's row B1 is its evidence, and B6 the panel's. Compiled and read off screen since (row 5h); that program is no test process, so only P0 can show the silence.

**6. The read for traps, over every test file this run added or changed** (at the stage holder's ask, 08:45; the thirteen files of `git diff --name-only origin/main...HEAD -- App/Variorum/VariorumTests`; what the run added was read whole, the older parts of the files it edited for every subscript, force-unwrap and cast). **What the run itself added has none left**, once item 1 is counted. **Older lines in four files it touched had**, and are mended here; each asks what it asked.

| File | Found | Now |
|---|---|---|
| `BookStructureTests` (one comment changed by the run) | three groups read at `[0]`…`[2]` after an `#expect` on the count; one at `[0]` the same way; three chapter ids read after an `#expect` on the names; the post after a landed one read at `landed + 1` with nothing asked, twice; two `firstIndex(of:)!` | `#require` on each count and on the names; the next post by a read that may find none; both places required |
| `ImportFacesTests` (one line changed) | the imported post read after an `#expect` on the count | `#require` |
| `PoolDragTests` (one type changed) | the copied block, the edge and the landed copy read after an `#expect` on their counts; two slots read with nothing asked | `#require` on each count; the first slot before by an optional read |
| `OpenListDragTests` (batch 2's guard added) | four `firstIndex(of:)!` on the drop rule's answer; two `range(of:)!` in a source read, after an `#expect` that they are there | all six required |
| `BookcaseDropLightTests`, `DropPicture`, `SnippetsDropTests`, `SwiftUIDropDrive` (batches 2 and 3) | nothing beyond item 1. Left as they are: reads of what the pin itself made (`shelves[0]`, `shelves[2]`, `world.lit[0]`), the names behind their required counts, the picture's own pixels inside its own bounds, one system colour space by its constant name | |
| `DragPayloadTests` (batch 1), `SidebarImportDropTests` (batch 2) | none: every index is into the suite's own lists or a pattern's own match; the two targets are walked, not indexed; the pictures' bytes are required | |
| `MembershipChoiceTests`, `DragTypeDeclarationTests`, `BookcasePlacingGripTests` | none: the one index is behind its count in the same condition | |

## WHAT THE PROBES ANSWERED (05:35 to 05:44; print-only, the window made deferred and never ordered in, private pasteboards; macOS 27.0.1)

1. **A picture of a hosting view draws what stands under a mask**, and the light 7 pt past a chip's edge. The three strip pins read what they mean to. A token loads from the drop, and a drag of the wrong type is refused during the hold.
2. **AppKit never hears a `dropDestination` say no.** `performDragOperation` answers true before SwiftUI runs the action; the action runs later and its Bool goes nowhere. So on the fixed tree a shelf dropped where it already stands writes nothing (right), but its image does NOT slide back: it goes as a landed drop's does. This falsifies:
   - the pin `aShelfDraggedAlongTheStripShowsTheLineItLandsAt`, one line of it (the release answers false): **it would be RED on the fixed tree**, so F1's prediction was wrong;
   - the words "slides back" in P-1361-B3-8, in walk row B2 and in the doc of `ShelfViewModel.drop(_:onShelfName:)`.
3. **A PRODUCT FAULT OF THIS BATCH: after a file is dropped on the Bookcase, the board's outline stays lit.** SwiftUI sends the delegate one more `dropUpdated` as AppKit concludes the drop, after `performDrop` has put the light out, and no exit follows. `OnBoardDrop.dropUpdated` sets the shared light again whenever it finds it out, so it lights it for good, until another file is dragged over and away. It came with `2bbd5da37` for a row and a header; the continuation's `94c471ac5` spread it to the bare board, which was right before. No pin of the batch looks at the outline after a drop; walk row D1 would have shown it.

**The mends, on the orchestrator's call (O-1361-4):**
- *For 3* (`079e817fb`): the light remembers WHICH target set it (the board, a row, a header), and each puts out only its own, the rule the shelf names already use (`BookcaseDropLight.after`). Nothing is set from an update. `ShelfView` and `OnBoardDrop` only; `DocumentImporter.swift` is untouched, and the bare board wears its own plain target again. The pin `aFileOverWhatStandsOnTheBoardIsTheBoardsImport` now also asks that the outline is out after the drop, on a row, a header and the bare board, and `theOutlineStandsAsAFileCrossesFromARowToTheBareBoard` still drives the crossing both ways round. **That line of the pin guards this batch's own code. It is not red on the old tree, where no row lit at all; that it fails on the unmended `94c471ac5` is the probe's reading, not a hosted run's:** the second probe ran the two rules side by side, and as written the light stood after a drop on the row and on the board, where the new rule was dark after both.
- *For 2* (`419fdaa84`): kept as built, and said truly. The pin lost its one line about sliding back and keeps "a drop there writes nothing"; P-1361-B3-8, walk row B2 and the code comment are corrected.

## THE PINS

Read as drawn: `VariorumTests/DropPicture.swift` compares two pictures of the mounted face, so a light in the ground's own ink fails (a light counts at 3 to 1). `BookcaseDropLightTests` (9 tests) and `SnippetsDropTests` (5) drive the real targets through AppKit's four steps.

| Test | On the OLD tree | On the fixed tree |
|---|---|---|
| `aBookHeldOverAShelfsNameLightsItWhereItCanBeSeen` (starred, another shelf, its own shelf, a header) | RED: nothing at 3 to 1 | GREEN |
| `aBookLiftedInAnotherWindowLightsHereToo` | RED: the board never heard of the drag | GREEN |
| `aShelfDraggedAlongTheStripShowsTheLineItLandsAt` (the gap, the name right after it, itself; the real drop where it stands, and of a book on a name; the moving shelf's landing through the action's entry, and the one rule) | RED: no line | GREEN |
| `aNoteHeldOverABooksRowLightsWhereItWouldAct` (a plain book, an owned one, a gathering) | RED: nothing lights | GREEN |
| `aNoteThatJoinsABookIsSaid` | RED: nothing said | GREEN |
| `aFileOverWhatStandsOnTheBoardIsTheBoardsImport` (×3: a row, a header, the bare board) | RED for the row and the header: the target refuses it. GREEN for the bare board | GREEN |
| `aNoteOverARowThatWouldOnlyRefuseIsDark` (holds it, finished, full, shows it, a deleted tag's rule), `whatTheRuleReadsOfAHeldNote` | GREEN (guards) | GREEN |
| `theOutlineStandsAsAFileCrossesFromARowToTheBareBoard` (×2: either target told first) | GREEN (a guard of the shared light) | GREEN |
| `theTargetUnderTheDragLights` (×2: words, a file; the listing, the zone) | RED | GREEN |
| `whatLandedIsSaidOnThePagesOwnLine`, `whatDidNotLandIsSaidToo`, `withNoGroupTheDropIsDarkAndSaysWhy` | RED: silence | GREEN |
| `aSnippetsOwnDragLightsNothing` | GREEN (a guard) | GREEN |

Edited, nothing loosened: `DragPayloadTests` names the rows' new call, the one delegate that stands on the board, and holds what it takes to declared tokens (its three source pins re-read headless over this tree by a script of the same walk: no unnamed source or target, every count as named); `ImportFacesTests` asks for the drop's new words; `BookcasePlacingGripTests`' header names the row's drop where it is now.

## PROVISIONALS

- **P-1361-B3-1 — how a shelf's name lights.** Built: a 2-pt outline in the drop ink, reaching 7 pt above and below the name. The strip's sitting (§7) ruled a hairline there; the hairline cannot be seen, and her later rule wants every drag to show where it lands. Alternatives: the outline on the name's own edge (seen only where the book's title is narrower than the name); or the title hangs below the pointer over the strip (it touches her "where your cursor is").
- **P-1361-B3-2 — which books light under a note.** Lit: a plain book, an owned one that will ask copy or move, a gathering that will tag it. Dark: a book that has it, a gathering that shows it, a finished or sealed book, one at its note cap, an archived note over a gathering, a gathering whose rule can take no note. The refusing ones still take the drop and say why, as a finished book's page does. Lit and then refused, because the hold cannot tell: a gathering whose rule this one note cannot meet (a date, a kind, a "not" it wears). Alternative: light every row whose drop says something.
- **P-1361-B3-3 — the landing's words:** 'Added to “X”.', the note's own Add to Book's, as a receipt under her receipt style. There is no ⌥⌘Z for it, as before; the road back is Remove from This Book. A note dropped on a book that has it still says nothing. Alternative: the receipt carries an "Open ›".
- **P-1361-B3-4 — where Snippets says it.** Built: the page's own line above the dashed zone, where its other acts speak; like theirs it stands until the next act that speaks there or until she leaves the page (typing a snippet says nothing, so it leaves the line alone). Alternative: the status seam, whose quiet line this page does not draw, so under the quiet style she would see nothing.
- **P-1361-B3-5 — the words on Snippets:** "Added to ‹group›." (the import's own "Added to the pool." was never shown, and "pool" is not a word this page says). It names the group because with "all snippets" picked the drop lands in the first one. Its refusals keep the import's words ("Skipped: Photo.png (not plain text).", "nothing to import").
- **P-1361-B3-6 — which of the two lights.** Built: the one under the pointer; the listing by the import outline, the dashed zone by its own edge closing into a line and its words darkening. Alternative: either one lights both, since both do the same thing.
- **P-1361-B3-7 — a drop with no group at all.** Built: dark, and "There is no group to add it to yet — make one first." (before: silence). Alternative: make the group, as typing a snippet there does.
- **P-1361-B3-8 — a shelf dropped where it already stands** writes nothing, and its image goes as a landed drop's does. Before, its place was rewritten for the same order. The image cannot slide back by the drop's own answer: AppKit has its answer before SwiftUI runs the drop's action. Alternative: refuse the drag while it is held over such a slot, so that the image should slide back (not tested) and the pointer loses its "+" there; new behaviour. It belongs with the question VX-1232 already left for her, the pointer's "+" where a drop does nothing.

## FOR THE ORCHESTRATOR

**Corrected by the ladder, round 1** (`ladder-round-1.md`, findings 1 and 6): item 2 is mended for the Open list and stands for the AI section; item 5 is mended where the gathering's rule already matches the note.

1. **P-1361-B1-1 changes with this batch:** a file on a book's row now becomes a note in the Pool (a folder a book on the shelf shown), as beside the rows: HER QUESTIONS 3's default (a), as built. Words from another app on a row are still taken by nothing.
2. **The same swallow stands in the sidebar, unfixed:** an Open list row and an AI section row are targets in front of the column's import, so a file dropped on one is, by the same reading, swallowed in silence. That is batch 2's surface; walk row S7 reads it. The mend would be this batch's shape (the row hands the file to the column's door), a small one.
3. **A shelf cannot be dragged to the strip's end:** a drop lands BEFORE a name, and nothing stands after the last one. The road is Move to End. A missing target, not a false light; an order rule, so not built.
4. **For batch 5 (VX-1362):** `ShelfViewModel` and `SnippetsAreaModel` have raw-error arms (`String(describing: error)`), and the import's now reach the Snippets line.
5. **A gathering that hides owned notes** and would otherwise match an owned note lights, and its drop answers "Already showing", as it does today. Rare; not mended.
6. **Canon, for the closeout.** SurfaceContracts, The Bookcase: the drop outline's ink and stand-off, the reorder line, the row's light and receipt, a file over a row or a header; it still says "a drop outline lights only where the drop would act", which now holds for a shelf over the name after it too. The app: Snippets' two drops light and speak on the page's line.

7. **The Bookcase's outline lights for ANY file, a picture included, which the import then refuses by name.** That is the board's own rule from before this run (`BookcaseImportDrop`, in `DocumentImporter.swift`, reserved); it now holds over the rows too. Batch 2 made the sidebar dark for the same picture. If the two should agree, it is one line in that delegate. Walk row D7 shows it.
8. **The copy list** (`notes/copy-pass/all-user-facing-strings.md`) still quotes "Added to the pool."; batch 5 brings its tail level.

9. **"The image slides back" is written elsewhere too, for drops whose action answers no** (comments of `OpenListDragTests` and `LaneReorderTests`, and whatever doc says it beside them). By the probe that answer is never heard, so the writing part of those claims stands and the sliding part does not. Others' ground: not touched, no pin rests on it that this session has seen.

10. **A ticket for the closeout (core code, outside this run):** the operations layer could capture the random source when its session is made, as it captures the clock and the ids (`Operations.swift`; `FractionalIndex.between` reads it from its caller's context instead). Any landing would then keep its scope, whoever's task it runs in, and a pin could drive a moving shelf's drop whole.

## WINDOW PLAN (every leg `test-without-building` on prebuilt trees)

**1. The products.**
- **FIXED, BUILT at `a01d0c0ff`** (every commit after it is `notes/` only: `git diff --stat a01d0c0ff HEAD -- App Sources Package.swift` prints nothing; the app's own code is `419fdaa84`'s, the later commits touch test files alone), in `App/Variorum/DerivedData/vx1361-b3`. The app is `io.lduarte.Variorum.debug`, its signature and the test bundle's verify, and the test binary holds the new pins' words.
- **OLD** — `~/dev/variorum-vx-1361-b3-old`, **CHECKED OUT, NOT YET BUILT:** a throwaway worktree detached at `a01d0c0ff` with the fix commits' PRODUCT files put back to the pins commit's (`git diff adbe72af0 419fdaa84 -- App/Variorum/Variorum ':(exclude)App/Variorum/Variorum/Features/BookView/BookPanelView.swift' | git apply -R`; the file left out is main's Release fix, no part of this batch; keep the seam `62be09aee` and every test file), **plus one file of its own**, `Features/Shelf/ZZOldTreeDropEntry.swift`: the declaration of `ShelfViewModel.drop(_:onShelfName:)`, which the fix added and the shelf pin now names, so that the test target compiles there. Nothing on the old tree calls it, and the pin stops before it, at the line that is not drawn. Checked: against the pins commit its product files differ by main's fix and that one file alone, and its test files equal this tree's. To build it, from its own `App/Variorum`: `taskpolicy -b xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath ~/dev/variorum-vx-1361/App/Variorum/DerivedData/vx1361-b3-old -jobs 4`. Its DerivedData is `App/Variorum/DerivedData/vx1361-b3-old` in THIS worktree. After the window: `git worktree remove --force ~/dev/variorum-vx-1361-b3-old`; not before, since the source pins read their own tree.

**2. The commands** (zsh, from `~/dev/variorum-vx-1361/App/Variorum`):

```zsh
X=DerivedData/vx1361-b3/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
XO=DerivedData/vx1361-b3-old/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
own=(BookcaseDropLightTests SnippetsDropTests)
old=($own BookcaseDragFaceTests)
pins=($old DragPayloadTests DragTypeDeclarationTests MembershipChoiceTests ImportFacesTests SidebarImportDropTests)
own=(${own/#/-only-testing:VariorumTests/}); old=(${old/#/-only-testing:VariorumTests/}); pins=(${pins/#/-only-testing:VariorumTests/})
reg=(
  AddToBookMintTests AlertCancelSweepTests AllWingsLibraryTests AllWingsSwitchedOutTests ArchivedBooksGroupTests ArchivedMarkTests
  ArrivalsDoorPlacementTests AscentDoorTests AscentRoutingTests BindDoorTests BlockHistoryPaneTests
  BlockTagSheetVoiceTests BookAnchorTests BookArchiveDeclarationTests BookArchiveDoorActTests
  BookAscentDeclarationTests BookCarryTests BookChooserOrderTests BookCollectingDoorsTests
  BookDeleteAndDuplicateTests BookDoorsEverywhereTests BookFootDoorsTests BookNamePerWingDoorTests
  BookOrderConversionTests BookPanelActingTests BookPanelBrainTests BookPanelDeclarationTests BookRowMenuTests
  BookSettingsArchiveRowTests BookcaseBoardBrainTests BookcaseCensusMenuTests BookcaseCensusOverlayTests
  BookcaseGatheringCountTests BookcaseHintYieldsTests BookcaseMastheadPopoverTests BookcaseOutsideWriteTests
  BookcasePlacingGripTests BookcaseQuickEntryPlacementTests BookcaseRowFreezeTests BookcaseStarredShelfBrainTests
  BookcaseStarredShelfDropTests BookcaseStripChipTests BookcaseViewModelTests CRLFImportDoorTests
  CalloutEmojiPickerTests CalloutSwatchTests CalmPageHoverTests CapabilityRegistryTests ChromeLineLimitTests
  ComesBackReceiptTests
  CommitVocabularyTests ConfirmationsSettingTests ContextBarTests CopyInFlushFirstTests CopyRegisterPinTests
  DeadVocabularyTests DebugOracleTeardownTests DivergeDoorTests DocumentImportDoorTests DuplicateBookNameDoorTests
  DuplicateDoorsTests GatheringCollectReceiptTests GatheringCollectStarReceiptTests GatheringKindWordTests
  IAAndTrashShapeTests LeftWindowsCoverageTests LeftWindowsLetGoTests LibraryCardsWordTests
  LibraryControlsFlowRuleTests LibraryControlsGeometryTests LibraryControlsStableWidthsTests
  LibraryInfiniteScrollTests LibraryListFaceTests LibraryPanelHostTests LibraryPreviewBrainTests
  LibraryReturnPlaceMountTests LibrarySortMenuTests LibraryTagFaceTests LibraryViewScopeSwitchTests
  MCPGatheringIconTests MCPSharedIconClickTests MCPSharedRowsRulesTests MCPSharedRowsTests MarginHoverCommentTests
  MembershipChipGatheringRowsTests MoveToShelfGateTests MultiBookEditNoteRuleTests MultiBookEditNoteTriggerTests
  NewBookSheetTests NoLiteralColourTests NoteDeleteConfirmEdgeTests NoteDeletionActTests
  NoteDeletionDeclarationTests NoteDeletionNavigateAwayTests NoteTagDeclarationTests OpenListDragFaceTests
  OpenListDragMountTests OpenListDropDoorTests OpenListDropRuleTests PagedAnchorReportTests Phase13pCopySweepTests
  PoolTuckFaceTests PrivateMarkFaceTests PromoteAndPaletteTests QuickEntryWingLabelTests RemoveReleaseDoorTests
  SearchBandQuoteBesideATagTests SearchChapterRowsTests SearchEmptyAnswerSentenceTests ShelfModelTests
  SidebarNoteRowMenuTests SidebarSearchFieldPlaceTests SidebarSearchFieldRuleTests SidebarSearchFieldShellTests
  SnippetFilterTests SnippetOpenTargetTests SnippetTagDoorTests SnippetsGroupDoorsTests SnippetsLandingTests
  SnippetsVocabularyTests SpawnAndBindLimbTests StarActingTests StarDeclarationTests StarTargetingTests
  StatusCenterTests StatusSeamVocabularyTests StatusToastCardsBandTests StatusToastEmptyBandRuleTests
  TakeCardDoorTests TourOfferCardTests TutorialBookShapeTests TutorialBooksLessonTests TutorialBooksRitualTests
  TutorialCurrencyTests TutorialDeletionActsTests TutorialDoorTests TutorialFannedMatrixTests
  TutorialLibraryActsTests TutorialLookingActsTests TutorialMCPChapterTests TutorialPrivacyChapterTests
  TutorialStructureActsTests TutorialTakesActsTests TutorialWherePlacesActsTests TutorialWritingActsTests
  UnfiledWordTests VM61MacStatusSeamPinTests VM62MacRefusalWordsPinTests VX1134TagNameInkTests VX176LibraryTintTests VX349ListHeaderRestTests
  VX350NarrowLibraryTests VX350SearchToggleMountTests VX384LibraryFollowsMintsTests VX385PoolQuietReceiptTests
  VX895SearchFacetHeaderTests VocabularySweepTests WingBookMoveDoorTests WingChordsAndLabelDoorTests
  WingContentsArchivedWordsTests WingDeliberateLandingTests WingSwitcherChordTests WordsBandSurfaceTests
  BookDropTests BookStructureModelTests JournalBooksTests PoolDragTests PoolSelectionTests
)
reg=(${reg/#/-only-testing:VariorumTests/})
# ../../Tools/hosted-run --targeted --evidence DerivedData/vx1361-b3-w/<leg> --expect-at-least <N> \
#   -- xcodebuild test-without-building -xctestrun "$X|$XO" -destination 'platform=macOS' "${sel[@]}"
```

`reg` is every top-level suite of a test file that names a changed type, plus the status seam's and the vocabulary suites, the literal-colour pin, the window-teardown suites and four quick walks of the whole app's sources (alerts, line limits, two word lists), minus `pins`; its last line is the five suites of two older test files this run edited for their traps (32 tests), so that every edited test runs in some leg. **The counts are of tests that execute**, counted twice, by each session's own reader, from the suites' declarations with comments and string literals taken out; the same count gives batch 2's list 812, which is what its window ran. Checked by name: every suite of every test file that names a changed type or a changed source file is in `pins` or `reg`, but for the five below. **Left out, each skipping whole by its own knob:** `DebugOracleSingletonWindowTests` (7), `LibraryListFaceRigTests` (5), `LibraryControlsU3cProbe` (3), `MCPAsksWaitCaptureTests` (1), `MCPShareFacesCaptureTests` (1). No suite in the list holds a test that skips.

**3. The legs, in this order** (normal host; none takes the front; no knobs). **P0 comes first and alone: if it is not green, stop there**, read its log, and run nothing else.

| Leg | Products · selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **P0** — the batch's own pins ALONE, FIXED | `X` · `own` · 14 | "✔ Test run with 14 tests in 2 suites passed", no restart, **no warning, and the runner's verdict green**. All 14 passed here at `78f81b752`; what is new is the silence. An issue outside every test that names `aNoteThatJoinsABookIsSaid`'s moment would mean the row's delegate loses the scope after all: say so, it is the rig's | ≈ 1 |
| **F1** — the pins GREEN ON FIXED | `X` · `pins` · 67 | "✔ Test run with 67 tests in 8 suites passed", no restart | ≈ 2.5 |
| **O1** — the pins RED ON OLD | `XO` · `old` · 23 | 23 tests in 3 suites. **Exactly these 10 fail:** in `BookcaseDropLightTests` `aBookHeldOverAShelfsNameLightsItWhereItCanBeSeen` · `aBookLiftedInAnotherWindowLightsHereToo` · `aShelfDraggedAlongTheStripShowsTheLineItLandsAt` · `aNoteHeldOverABooksRowLightsWhereItWouldAct` · `aNoteThatJoinsABookIsSaid` · `aFileOverWhatStandsOnTheBoardIsTheBoardsImport`; in `SnippetsDropTests` `theTargetUnderTheDragLights` · `whatLandedIsSaidOnThePagesOwnLine` · `whatDidNotLandIsSaidToo` · `withNoGroupTheDropIsDarkAndSaysWhy`. The other 13 pass. **Expected beside them: the same issue outside every test** (`FractionalIndex.swift:46`), from `aNoteThatJoinsABookIsSaid`: on the old tree a book's row is itself a `dropDestination`, so the note joins outside the test's task. It is no eleventh failure. `DragPayloadTests` is not in this leg: it names the new calls. **A pin green here is HOLLOW: recorded, never "fixed"** | ≈ 2 |
| **F2** — every suite that mounts or reads a changed face | `X` · `reg` · 1008 | "✔ Test run with 1008 tests in 168 suites passed", none skipped. Watched in it: `BookcaseRowFreezeTests` (the row's drop left the button's label; that pin rests on the row's geometry observer), `BookcaseCensusOverlayTests` and `BookcaseMastheadPopoverTests` (the strip's padding moved inside its scroll view; nothing may move) | ≈ 8 |

**≈ 13.5 minutes of legs, ≈ 18 with the checks.** After each leg: zero instances by path, new `Variorum-*.ips` (and under `Retired/`), `pgrep -fl "Problem Reporter"`. Two windows must not share the screen with a pin that reads pictures; a load under 30 is better. If a pin fails on BOTH trees in the same place, suspect the picture or the driver first (`DropPicture`, `SwiftUIDropDrive`), and say so. An issue that begins "nothing to compare" is the picture's own: a region that is not on the board.

## THE WALK CHECKLIST — BATCHES 2 AND 3, ONE SESSION (THE LOOK's rules; the app is `App/Variorum/DerivedData/vx1361-b3/Build/Products/Debug/Variorum.app`; captures under `App/Variorum/DerivedData/vx1361-b3-screens/`, named for the row)

**Rows marked B2 are batch 2's own, never walked: its record's checklist, folded in here with its row names kept.** Seeing a light needs a real drag; no pin proves the system offers one. For every row: a still while HELD (the light is the evidence), one 0.3 s after the release, one settled; where a message shows, one more 8 s after. Hold at the target's middle unless the row says otherwise.

**Dressing.** Two windows side by side, as batch 1's walk stood them (window 1 at 0,33 and window 2 at 864,33, each 864 × 1084). Shelves "B3 one" and "B3 two" made with "+ shelf" (they join the strip's end; the rows below read Welcome · B3 one · B3 two as neighbours, so if another shelf stands between them, use the chip right before "B3 one" wherever a row says "Welcome"). Books, through New Book: "B3 plain", "B3 a book with a long title" (put on "B3 one"), "B3 finished" (one note in it, then Finished), "B3 full" (note cap 1, one note in it), "B3 owned" (Own Its Notes), and a gathering "B3 collects" whose rule is one throwaway tag, `b3-walk`. Notes in the Pool: "B3 loose", "B3 loose two", and "B3 elsewhere" in "B3 plain". In Snippets a group "B3 group". In Finder a folder of throwaway files: `b2-import.md`, `b2-import.txt`, `b3-import.md` (one line each), `b2-photo.png`, a folder `b2-folder` holding one `.md`. A TextEdit document holding "words from TextEdit". **Finder's windows are read by their bounds only, never by an accessibility listing of their contents.** Notes titled "CMP …" are never touched.

**Voices.** Rows marked ◐ in BOTH voices (⌘K "use terminal voice", "use study voice"); the rest in the store's own.

**A — a book over a shelf's name** (window 1, All)

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| A1 ◐ | eligible | "B3 a book with a long title" held over "B3 two"'s chip: at its middle, then near its top edge, then near its bottom edge → dropped at the middle | an outline around the name in the drop's ink, some of it showing past the title at each of the three places; "Moved … to B3 two." Put back by the same drag onto "B3 one" (the light again) |
| A2 | eligible | the same book over "starred" → dropped; over the "Welcome" header in All → held, then released over the gutter | "starred" outlined; a ★ on the row (unstar it after). The header: a line in the drop's ink under its name, told apart from the dividers |
| A3 | refused, self | over its OWN shelf's name and its own shelf's header → released over the gutter | nothing lit; nothing moved |
| A4 | cancel | held over "B3 two" (lit), Esc; again, released over the gutter | the light goes; nothing moved; a click and a key work after |
| A5 | undo | does not exist: re-shelving registers no ⌥⌘Z entry. The road back is A1's | — |
| A6 | text from another app | the TextEdit line over a chip → released | nothing lit, nothing done |
| A7 | unrelated | a Pool row from window 2 over a chip → released | nothing lit |
| A8 | the other window | both windows on the Bookcase: the book lifted in window 2, held over "B3 two" in window 1 → dropped | lit, and filed. Put back |

**B — a shelf along the strip** (window 1)

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| B1 ◐ | eligible | the "Welcome" chip over "B3 two" → dropped | HELD: a line in the gap before "B3 two", none around it. 0.3 s after the release, and settled: **Welcome stands where the line stood**, the strip reading B3 one · Welcome · B3 two, the line gone. **No hosted pin drives this landing; these three stills are its evidence, so none may be left out.** Put back: Welcome over "B3 one", the same three stills |
| B2 | self | "Welcome" over the chip right after it, then over itself → dropped on the one after it | nothing lit over either; nothing moved, the strip as it was (the image goes as a landed drop's does: P-1361-B3-8) |
| B3 | refused | "Welcome" over "starred", over "All", over a header | nothing lit, nothing done |
| B4 | cancel | held over "B3 two" (lit), Esc | the line goes; the strip as it was |
| B5 | undo | does not exist, as A5 | — |
| B6 | the ⋯ panel | the window narrowed until ⋯ shows; its panel opened; one row over the row right after it, then over another and dropped there | nothing over the one after it; a line along the target row's top (held), and the row standing where the line stood (released, settled): no hosted pin drives this landing either. Put back, the window's width too. If the panel does not show, say so |
| B7 | text from another app; unrelated | the first is A6 (the same targets). A chip carried onto a Pool row and onto the sidebar's empty area → released on each | nothing lit, nothing made |

**C — a note's row over a book's row** (dragged from window 2: the Library for C1–C5, the Pool for C6)

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| C1 ◐ | eligible | "B3 loose" over "B3 plain" → dropped | the whole row outlined; 'Added to “B3 plain”.' on the bottom bar, gone at 8 s; the note in the book |
| C2 | the book it is in | the same drag again | dark; nothing said; nothing changed |
| C3 | asks | "B3 elsewhere" over "B3 owned" → dropped | outlined; the choice sheet; Cancel; nothing moved and nothing said |
| C4 | refused | "B3 loose two" over "B3 finished", then over "B3 full" → dropped on each | dark over both; each refuses in words |
| C5 | a gathering | "B3 loose two" over "B3 collects" → dropped | outlined; its receipt names the tag. ⌥⌘Z or take the tag off after |
| C6 | from the Pool | "B3 loose two" over "B3 plain" → dropped | as C1; it leaves the Pool |
| C7 | self, cancel | the row over its own list; held over "B3 plain" (lit), Esc; released over the gutter | nothing lit in the list; the light goes; nothing joined |
| C8 | undo | does not exist: the road back is Remove from This Book, used to put C1 and C6 back | — |
| C9 | text from another app | the TextEdit line over "B3 plain" → dropped | nothing lit, nothing said |

**D — a file over the Bookcase** (window 1, a Finder window beside it)

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| D1 ◐ | on a row | `b3-import.md` over "B3 plain"'s row → dropped | the board's outline and the "+", as beside the rows, and the outline OUT once dropped; a note in the Pool, NOT in the book; the import's receipt. ⌥⌘Z |
| D2 | on a header | the same over "Welcome"'s header → dropped | as D1. ⌥⌘Z |
| D3 | across them | the file moved slowly down over a header, three rows and the room beside them, held a moment in each | the outline stands throughout, never blinking out and staying out |
| D4 | a folder | `b2-folder` on a row → dropped | the outline; a book on the shelf shown. ⌥⌘Z |
| D5 | cancel | held over a row (lit), Esc; again, released back over Finder | the outline goes; nothing landed |
| D6 | off the board, unrelated | the file over the strip and over the quick-entry box → released back over Finder | say what shows; the import is the board's alone |
| D7 | refused | `b2-photo.png` on a row → dropped | the board's outline, as it lights beside the rows for any file (FOR THE ORCHESTRATOR 7); a refusal naming the file; no note |
| D8 | text from another app; self | the TextEdit line over "Welcome"'s header and over bare board → released (over a row it is C9). A self drop does not exist: the board is no drag's source | nothing lit, nothing said |
| S11 (B2) | beside the rows | `b2-import.md` over bare board → Esc; again → dropped (⌥⌘Z after) | its outline as before, gone each time |

**E — Snippets** (window 2, "B3 group" picked)

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| E1 ◐, with S10 (B2) | eligible, the zone | `b2-import.md` over the dashed zone → dropped; then the TextEdit line, the same | the zone's edge closes into a line and its words darken, the listing dark; one snippet each; "Added to B3 group." above the zone |
| E2 ◐, with S10 (B2) | eligible, the listing | the same two over the listing → dropped | the listing outlined, the zone as at rest; one snippet each; the same words |
| E3 | refused | `b2-photo.png` over the zone → dropped | nothing lit; "Skipped: b2-photo.png (not plain text)." in the alarm's ink; no snippet |
| E4 | self | a snippet's own card over the listing and over the zone → released | nothing lit, nothing made |
| E5 | cancel | the file over the zone (lit), Esc; released over the groups rail | the light goes; no snippet |
| E6 | undo | after E1's drop, ⌥⌘Z | the snippet goes |
| E7 | unrelated | a Library note's row and a book's row over both → released | nothing lit, nothing made |
| E8 | the line gives way | after E1, a snippet's card right-clicked ▸ Delete Snippet | the line now says the delete's words, not the drop's |
| E9 | all snippets picked | the TextEdit line on the zone | the words name the group it went to (the first) |

**S — the sidebar, batch 2's rows** (one window on the Library, List)

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| S1 (B2) ◐ | eligible: a file | `b2-import.md` over the sidebar's empty area → dropped; then `b2-import.txt` | an accent outline around the whole column; ONE note named for the file, holding its line; "Imported 1 note." on the page's own message line, never in the sidebar's foot; gone at 8 s. **The file is read from Finder under the app's sandbox, which no pin covers** |
| S2 (B2) ◐ | eligible: words | the TextEdit line, the same | as S1; the note's text is the line |
| S3 (B2) | refused | `b2-photo.png`, then `b2-folder` → dropped | nothing lit (the "+" stays); a toast "Skipped: … (not plain text)."; no note |
| S4 (B2) | cancelled | `b2-import.md` held (lit), Esc; again, released over Finder | the outline goes; no note; a click and a key work |
| S5 (B2) | self and unrelated | a Library row, a Pool row, a book's row and an Open row, each over the sidebar's empty area (from this window's own Library, Pool, Bookcase and Open list) → released | nothing lit, no "+", nothing made |
| S6 (B2) | undo | after S1's drop, ⌥⌘Z | the note goes; "Undid…" |
| S7 (B2) | over a row | `b2-import.md` over an Open row, then over the AI section if it shows → dropped on the Open row | predicted since batch 1's C6b: nothing lights and nothing lands (FOR THE ORCHESTRATOR 2). Say what does |
| S8 (B2) | the receipt's place | S2's drop with Snippets showing, then with a note in Read | say whether any line shows (P-1361-B2-1: predicted none, and the note is made) |
| S9 (B2) | the Open list | an Open row dragged down one slot, then up one | DRIVEN or NOT DRIVABLE, never a pass; the hand check is hers |

**Put back:** every note, snippet, book, shelf, group and tag made, through the app's own doors; the voice; the window sizes; TextEdit quit without saving. **Minutes:** setup 8 · A 9 · B 6 · C 11 · D 8 · E 11 · S 16 ≈ **69**, plus 6 for the second voice. **Order of worth if the window is shorter:** A1, C1, D1, B1, E1, S1, S2, S3, C4, C3, D3, B2, E2, E3, S4, S7, S5, A3, C2, A2, E5, E8, D2, C6, A8, then the rest; the report names every row not driven.
