# VX-1361 BATCH 4 — the grips (VX-1391 · VX-1359)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 4 BRIEF", with its "Added …" paragraph over it, O-1361-5 and O-1361-6. Nothing here is canon; what canon or another batch should take from it is under FOR THE ORCHESTRATOR.*

**Not done (said first):** no hosted run. The fixes and the pins are written and the fixed state is BUILT; the old state is not. Every RED and GREEN of the hosted legs is PREDICTED. Two print-only programs read the built app off screen (THE OFF-SCREEN READING): that is evidence, not a hosted run. Nothing is walked. Three faults met beside the two tickets are not built (FOR THE ORCHESTRATOR 1 to 3).

## THE FIX SESSION (2026-12-24, a fresh session; P0 came back red twice, the same three Canvas pins)

**LIVE STATUS**

| # | Piece | State |
|---|---|---|
| S0 | Reading, the two logs, the two bundles | DONE |
| S1 | The trace | **DONE, before a line was changed: the RIG is at fault, not the product.** Below |
| S2 | The diagnostic leg D1 (the orchestrator's, 11:58:22 to 11:58:37) | READ: 7 of 7 green, as this trace expects |
| S3 | The rig finds the board, not the bank (`CanvasDragTests.swift`) | DONE, COMPILED (`04b932d0b`) |
| S4 | The pins require the card in hand; a failure prints its question, not the picture (`CanvasUnplaceDragTests.swift`) | DONE, COMPILED (`5e404f4d2`) |
| S5 | The off-screen check (`probes/canvas-rig-offscreen.txt`) | DONE: the fault reproduced to the point, the mended rig on the card, the four pins as asked |
| S6 | The fixed state, first build of this session | BUILT from `5e404f4d2`'s files, exit 0 at 12:02:31; replaced by S9's |
| S7 | P0 on it (the orchestrator's, P0c) | **GREEN: 11 of 11, "✔ Test run with 11 tests in 3 suites passed after 9.608 seconds."** The real gesture passes the mended pins |
| S8 | F1 on it (the orchestrator's) | RED by one of 65: `LeftWindowsCoverageTests.everyTestThatCanMakeAWindowSitsInASuiteThatLetsItGo`, for `ReorderDropRuleTests`. Mended (`1593485f2`; "The second red" below) |
| S9 | The fixed state, `App/Variorum/DerivedData/vx1361-b3` | **BUILT at `1593485f2`** (`bft-b4-fix-2`: "** TEST BUILD SUCCEEDED **", exit 0 at 14:59:55, no error; the app's signature verifies) |
| S10 | F1 again, F2 | **NOT RUN: the orchestrator's.** The plan below stands, its counts too |
| S11 | The old state in place, O1, the way back | NOT STARTED: waits for the orchestrator's word |

**Not done (said first):** no hosted run by this session, and nothing on screen. F2 and O1 have not run on any state. The app's code is unchanged since `a94c58ad3`: `git diff --stat a94c58ad3 HEAD -- App Sources Package.swift` names three test files and nothing else.

**The mechanism.** The pins never touched the card: they pressed the mouse 11 points BELOW the window.
- A pin asks the rig where the card's header is with `CanvasDragRig.windowPoint(boardX:boardY:)`, which converts a point of the board through the document of **the first scroll view found under the hosting view**. The rig took the canvas to hold one scroll view.
- With the bank open and a card waiting in it, the canvas holds two: the board, and the bank's row of chips (`CanvasView.bankStrip`, a horizontal `ScrollView` that stands only while `bankCards` is not empty). In this run the first one found was the bank's.
- The run's own words say it. The failed expectation printed the board it was asked of: `placedGrip: (186.0, -11.0)`, the window being 900 by 700 with y up. The header asked for is at (180, 77) of the board. The bank's row stands at (6, 634) of the canvas (the bank at 610, its margin 6, its line of words 14, a gap of 4). Then 6 + 180 = 186, and 700 - (634 + 77) = -11: both numbers, exactly. Through the board (its viewport at 0, 34) the same point is (180, 589).
- A press outside the window meets no view, so no gesture began, `dragOffsets` stayed empty, and the release at the end unplaced nothing. The printed model says the same: `_dragOffsets` empty, `_boardDrag` nil, one card in the bank. The printed pictures, put back together from the log, are the same to the last byte at rest and at the "hold", in the three cases that printed them; the card's header is drawn at (180, 111) of the canvas.
- Why the passing pin passed: `aWaitingCardHeldOverItsOwnBankLightsNothing` finds its chip through `windowPointFromSurface`, which converts through the hosting view itself.
- Why no suite met it before: the three older pins that call `windowPoint` have the bank closed (`CanvasDragTrackingTests`, both) or open and empty (`droppingACardOnTheStripReturnsItToTheBank`), and an empty bank is a line of words, no scroll view. This suite is the first to take hold of a board card while another waits.
- When it bites (read off screen): the bank's row comes FIRST of the two when the bank is already open as the canvas mounts, which is how these pins open it, and LAST when it is opened afterwards. The earlier off-screen program opened it afterwards, and held the card by a model call, so it could not have met this. The mend leans on no order.

**What this does and does not say of the fix.** The two red legs say nothing about the Canvas fix, for it or against it: no pin reached it. That a placed card is still picked up, and unplaced by a release over the bank, is D1's to show, and it does.

**The two candidates against D1** (`CanvasBankHostedTests` 3, `CanvasDragTrackingTests` 2, `CanvasBankDropTests` 2). *Said as it is: this table was worked out from the trace before D1's reading reached this session, but D1 had already run, and no commit stands before it. Read it as a check of the trace, not as a prediction on record.*

| If | Then | D1 |
|---|---|---|
| the rig is at fault (this trace) | all 7 green: none of the seven asks `windowPoint` for a point while a card waits in the bank | **7 green** |
| the fix broke the pick-up | exactly 2 red: `aCardFollowsThePointerOneToOneInsteadOfHalfOfIt` and `droppingACardOnTheStripReturnsItToTheBank`. The other 5 green: a resize, a chip and the pure rule go by code the fix did not change | both green, so this one is out |

**The other differences between the new suite and the old one, read and put aside:** the appearance set after the mount, the picture at rest, the picture inside the start poll, the grip computed once. None of them moves a point: the grip was already below the window when it was computed, before the drag began, in light and in dark alike. The chip's pin goes through every one of them and passes.

**Two readings of the red legs this trace corrects.**
1. *The long durations are not the gesture's poll.* That poll gives up after 3 s, and the guard, which printed no picture, took 5 s in all. The minute in each of the others is one failed expectation, `board.chipStands(at:in:)`, printing its arguments: two pictures of 10,080,000 numbers each, five lines of 37 to 50 MB. Three such failures are the 692 MB of each `console.log`, and each result bundle is 2.9 GB. The pins are mended so that a red costs seconds.
2. *The result bundles* were read for screenshots, attachments, run-time warnings and per-case times (`xcresulttool`): no screenshot, no warning; the five attachments are the issues' own long texts. They hold nothing the console does not.

### What was mended (test target only)

1. **The rig** (`CanvasDragRig`, `CanvasDragTests.swift`). The board's document is that of the scroll view standing in the viewport the canvas reports for its board (`boardViewportRect`), whatever else is under the hosting view and in whatever order. `windowPoint` answers nil for a point the board does not show, so a pin that requires its point stops there by name.
   *What the rig's other users gain or risk:* three pins call it (`CanvasDragTrackingTests`' two, `droppingACardOnTheStripReturnsItToTheBank`). Off screen, over their own canvases, each gets the very point it had. They gain the same named stop. The one new thing they rest on is that the canvas has reported its board's viewport by the end of the mount, which it has in every canvas read; if it ever had not, they would stop at their `#require`, not press in the wrong place. `CanvasBankHostedTests`' other two pins do not call it, and no other file uses the rig. All of them are in F1.
2. **The pins** (`CanvasUnplaceDragTests.swift`). What each asks of the canvas is unchanged. Three things about how it asks:
   - *The card is in hand, or nothing is judged.* `held` requires that the drag took hold, by the state the old code writes too (`dragOffsets`), before it gives a picture over. Without it a missed press read as "no card, no light", which is the very sentence these pins say of the OLD canvas: O1 would have shown the predicted names, red for the wrong reason, with only the line about the release to give it away. That was the worse half of this fault.
   - *The pointer is brought back before it is let go* in the pin that visits the board and releases over the bank. A mouse cannot be let go where it has not been, and which place the gesture's end reports then is no longer a question.
   - *A failure prints its question.* No picture and no board stands in a call an expectation makes.
3. **No pin was loosened.** No expectation was dropped, no threshold moved; "is empty" is asked as "covers no box", which also says where a stray mark is.

**Read off screen** (12:03 to 12:05; the pins' own bodies, the hand making the calls the card's gesture makes):

| The rig | The hand | The four cases of the three pins |
|---|---|---|
| as it was | as now | each stops at "the drag took hold of the card: pressed at (186.0, -11.0) of the window", in about 5 s |
| mended | as now (the fixed state) | all as asked, 1.4 to 1.9 s each |
| mended | only what the old gesture did | the card IS in hand in every one; the three questions of the first pin and the two premises of the last fail, the guard and every other line hold |

`aWaitingCardHeldOverItsOwnBankLightsNothing` is not in that table: a chip's drag lives in the view and cannot be held by a call. It passed in both red legs, and its grip does not go through what was mended.

**Left as it is:** the nit the builder held for this rebuild (`BlockGripDropLineTests` line 46, a requirement the compiler calls redundant). The fix brief keeps Write's pins as they are.

**Machinery.** Two builds (12:01:30 to 12:02:31; 14:58:50 to 14:59:55; none other running at either start), four small compiles of print-only programs after it, at `nice -n 10`, one at a time. The programs' preference files were removed. No debugger, sampler or tracer; no stage claim; no instance of the app started.

### The second red: a standing pin that reads the test sources (F1, one of 65)

**The mechanism.** `LeftWindowsCoverageTests` reads by FILE: every suite in a file that makes a window, itself or through a rig, must carry `.leftWindowsLetGo`. `BlockGripDropLineTests.swift` makes a window, and the rule's own small suite at its foot, `ReorderDropRuleTests`, carried no trait.

**The mend: the trait, on that suite** (`1593485f2`, one line), not a file of its own. It is what this target does: of its 91 files that hold several suites with the trait on any, 89 carry it on every one, the pure rules' suites among them (`BookListModeRulesTests`, `OpenListDropRuleTests`, `ShellLandingRuleTests` and about twenty more). Of the other two, one is this file and one is a pair inside a suite that carries it. A pure rule's suite here goes without the trait only where its file makes no window. No opt-out was added.

**Checked before the build:** the scan's own code (`LeftWindowsCoverage.swift`, which needs only Foundation), compiled into a print-only program and run over this tree. Before the mend: 923 files, 346 make a window, 2 tests uncovered, the red's own words. After: 0 uncovered. All three test files the batch added or changed make a window by its reading, and every suite in them is covered.

### The other standing pins that read sources, against the batch's diff (`ac3f65581..1593485f2`)

The product diff is four files under `App/Variorum/Variorum/` and the rule's old place. It adds 91 lines of code, which hold no string literal, no colour value, no alert, no `fixedSize`, no drag or drop spelling, no window, no defaults store, no key or menu, and no DEBUG guard.

| Pin, in `pins` or `reg` | What it reads | Why the diff cannot trip it |
|---|---|---|
| `NoLiteralColourTests` · `DragPayloadTests` | every Mac source (the second, `Shared/` too) | passed in F1 on this very product code |
| `LeftWindowsCoverageTests` | every test source; the only hosted pin that scans the tests | mended; its scan answers 0 uncovered |
| `ChromeLineLimitTests` | every bare `.fixedSize()` in the Mac sources | none in any of the four files |
| `AlertCancelSweepTests` | every alert in the Mac and shared sources | none added |
| `DuplicateDoorsTests` | a retired label in every source; two row menus | no string added; the two files are unchanged |
| `BlockTagSheetVoiceTests` | `CanvasView.swift` by name: it must not pass a noun | nothing about it added; the two Snippets files are unchanged |
| `BookcaseDragFaceTests` · `CapabilityRegistryTests` · `PaneSurfaceTests` · `PanePublishDoorTests` · `TutorialCurrencyTests` | named files (the Bookcase, the Library, the command menu, the pane, the two bottom bars, `EditorView`, `TakesBoardView`) | none of them is in the diff |

`DebugOracleOwnershipTests` and `CanvasDebugOnlyTests` read no source: they ask the code. The vocabulary sweeps are not in the lists, and the batch adds no words.

**Outside the lists, for the merge gate:** the other hosted walkers were read by what they look for, and none looks for anything the diff adds (`MarkdownPaletteWritersTests` wants `NSAppearance(named` in one file, but reads only the app's folder, not these pins). In the core package `NoteMemorySeamSourcePinTests` names `CanvasViewModel.swift` and scans the tests: the model's store line is untouched, and the Canvas pins write the bank's memory through `NoteMemoryDefaults.store`, as it asks. Read, not run.

### The window plan, corrected (it replaces the numbers and the SHA of WINDOW PLAN parts 1 and 3; the commands and the lists of part 2 stand as written)

**The product:** `DerivedData/vx1361-b3`, built at `1593485f2`. The app's code in it is `a94c58ad3`'s. No test or suite was added, renamed or taken away, so the counts stand. P0 has passed on the build before this one, which differs from it by the one trait.

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **P0** | `own` · 11 | "✔ Test run with 11 tests in 3 suites passed", no restart, no warning; the five Canvas cases 1 to 3 s each. If a Canvas pin is red, its first line says which it is: "the drag took hold of the card" is the rig or the pick-up, anything after it is the canvas | under 1 |
| **F1** | `pins` · 65 | "✔ Test run with 65 tests in 16 suites passed" (every user of the mended rig is in it) | ≈ 2.5 |
| **F2** | `reg` · 825 | "✔ Test run with 825 tests in 129 suites passed", none skipped (no suite in it uses the rig) | ≈ 8 |

**O1, on the old state** (`own` · 11; the three product files and the recipe of part 4 stand; the mended tests name nothing the old canvas lacks). **Exactly these 6 fail:** in `BlockGripDropLineTests` `theBarIsDarkOverTheBlocksOwnSlot` · `aLitBarGoesOutWhenTheBlockIsBroughtHome` · `theBarStandsExactlyWhereTheReleaseMovesTheBlock` · `aSealedNotesGripLightsNothingAndItsReleaseStillSaysWhy`; in `CanvasUnplaceDragTests` `aPlacedCardOverTheOpenBankIsSeenAndTheBankLights` (both cases, 3 issues each: hangs, words, light) · `theLightAndTheImageGoWhenTheCardLeavesTheBankAndAtTheRelease` (2 issues, both premises). The other 5 pass. **Read the Canvas issues, not only the names:** a red that says "the drag took hold of the card" there is NOT red-on-old.

**For the orchestrator:** the two red legs' folders (`vx1361-b4-w/P0`, `P0b`) hold about 3.6 GB each, nearly all of it the printed pictures. What they say is kept above, so they can go once this red is closed.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading | DONE |
| 1 | The traces | DONE, by reading (`26f4079dd`; below) |
| 2 | The seam, kept on the old state: the rule's file moved unchanged (`b70d2a938`); its spelling by place (`30ef4618f`) | DONE, COMPILED |
| 3 | The pins, before the fix (`5601efc94`); two edits since, both in the Canvas pins' file: the first compile's one error (`66e9f975f`) and one line that asked for too much (`a94c58ad3`) | DONE, COMPILED |
| 4 | The fixes: Write's bar, the sealed note included (`880854a0b`) · the Canvas's card and bank (`1753ac8e3`) | DONE, COMPILED: the app's code compiled at the first try, with no new warning |
| 5 | The off-screen reading, two print-only programs (`probes/grips-and-canvas-offscreen.txt`) | RUN 10:46: every Write pin as it asks; the Canvas as it should be, and one of the pins' own lines found wrong and mended |
| 6 | The fixed state, `App/Variorum/DerivedData/vx1361-b3` | **BUILT at `a94c58ad3`** (`bft-b4-fixed-3`: "** TEST BUILD SUCCEEDED **", exit 0 at 10:48:27, 2026-12-24, 0 error lines). The app's and the test bundle's signatures verify; the test binary holds the new pins' words |
| 7 | The DEBUG-only sweep · the counts | DONE (below) |
| 8 | The window: P0, F1, F2 | P0 RED twice by the pins' rig, then GREEN; F1 RED by one standing pin, mended and rebuilt (THE FIX SESSION, above); F1 again and F2 PENDING the orchestrator |
| 9 | The old state in place, O1, the way back | NOT STARTED: waits for the orchestrator's word and for BUILDS FREE |
| 10 | The walk | PENDING its driver |

**What a fresh session does next:** nothing under `App/` before the orchestrator's word. Then row 9, by the WINDOW PLAN's recipe.

**One nit held for the next rebuild, so that the tree stays the one that was built:** `BlockGripDropLineTests` line 46, a `#require` the compiler calls redundant (it binds an optional where the view is not one). The count required right after it catches the same miss.

**Machinery.** Three builds of this batch, each begun with two or fewer running (10:40:27 to 10:43:22, one error in a test file; 10:43:55 to 10:45:11; about 10:47 to 10:48:27), at `nice -n 10`. Two small compiles and two print-only programs between them. A build pause began at 10:48; nothing of this batch has run since the third build ended. The two programs left one small preference file each, named for them; both were removed.

## THE TRACES

**1. Write's grip lights a line at its own slot (VX-1391).** `Features/Editor/BlockDecor.swift`, `BlockDecorOverlayController`.
- The drag is the grip's own mouse tracking: `DragHandleView` hands `dragBegan`, `dragMoved` and `dragEnded` points in its superview's space, the text view's own. It is no system drag.
- `dragMoved` asks one thing, `BlockDecor.dropBoundary`: which boundary between blocks is nearest this height. It then draws the bar there, always. It never compares that boundary with the block being dragged.
- A boundary changes at a block's MIDDLE. So from the middle of the block above to the middle of the block below, the answer is one of the block's own two edges, and a drop at either moves nothing. That is what the walk saw (R18: held on its own line, a line under it; at its upper edge, a line above it; released, nothing moved).
- **The release already does nothing.** `dragEnded` calls `EditorViewModel.moveBlock(fromEntry:toBoundary:)`, which returns when the boundary is the block's own or the one after it, before any operation: no write, no ⌥⌘Z entry. So the act needs no gate, and its pin is a guard, green on both sides. Only the line is false.

**2. Unplacing a Canvas card draws nothing (VX-1359).** `Features/Canvas/CanvasView.swift`, `CanvasViewModel.swift`.
- *Why placing shows the card.* A bank chip's drag keeps the pointer's place in the canvas's own space (`bankDrag`), and an overlay on the WHOLE canvas draws a chip there (`bankGhost`).
- *Why unplacing does not.* A placed card's drag writes only `dragOffsets`, and the card is drawn moved by it INSIDE the board, which is the content of a scroll view. The scroll view cuts its content at its own edge, and the bank is a sibling right under that edge. So the card is cut away exactly as the pointer enters the bank. The kept still `I5-held` shows it: the pointer over the bank, no card anywhere.
- *Why nothing lights.* What a release means (`dropTarget(atSurface:)`) is asked only in the gesture's end. While the card is held nobody asks, and the bank has no lit face to draw.
- The drop itself is right and stays as it is: over the open bank, the card's stored place is removed.

## WHAT WAS BUILT (one pointer per piece)

- **One rule, two spellings** — `Core/Views/ReorderDropRule.swift` (from `Features/Takes/`): by PLACE (the entry dragged, the boundary it would land at, how many there are) and by id, which finds its two places and asks the first. Write counts its entries and holds the ids of the visible ones only; the block under the fold is a real target it cannot name, and building the whole list at every mouse move would cost by the note's length (P1). The spelling by id answers as it did over every order of up to six (168 cases, the two bodies side by side). No caller changed.
- **Write** — `Features/Editor/BlockDecor.swift` alone. One private question, `landing(at:)`, says where a release would land the block, and nothing where it would move nothing. `dragMoved` draws the bar from it and takes the bar down when it is silent; `dragEnded` acts on the same answer. What a release does is unchanged: the model already refused the same two boundaries (`EditorViewModel.moveBlock`, closed to this batch), and a pin holds the two together. No TextKit call, no layout, no write to the storage, nothing new read from the text view.
- **A sealed note's grip** (O-1361-7) — the live controller asks the model whether the note is sealed (`takesMoves`): no bar stands on it, and the drop still runs, so the refusal still speaks.
- **The Canvas** — `CanvasViewModel`: the board's card in flight and the pointer's place in the canvas's own space (`boardDrag`), set by the gesture's moves and cleared at its end and when the canvas goes. `boardDragCutAway`: the card once the pointer is off the board. `bankTakesTheDrag`: a release now would unplace it, by the question the release itself asks. `CanvasView`: the overlay that drew a bank chip's image draws this card's too (`cardInTheAir`), and the bank wears a 2 pt outline in the drop ink. Both are worked out at each draw, so a card deleted elsewhere in mid-drag takes them with it. No size and no chip's place changes.
- **Not touched:** what any drop does, `EditorTextView.swift`, `EditorViewModel.swift`, `Shared/`, `Sources/`, `Features/Takes/` but for the one move. **No DEBUG symbol was added or used.**

## THE OFF-SCREEN READING (10:46; `probes/grips-and-canvas-offscreen.txt`)

- **Write:** the five pins' own bodies, over the real editor in a window never ordered in: 183 things asked, none not as asked.
- **The Canvas:** the real view, the card held by the call the gesture makes (the gesture itself needs a window on screen, so P0 is its proof). Over the bank, the chip at the pointer with the card's words and the outline round the whole bank; back over the board and after the release, neither. The bank stands at the foot of the hosting view, so the pins read the right space.
- **What it caught:** the pin that asks for no second image over the board asked for no change at all above the held card, and the card's own shadow reaches there in light. It would have failed on the fixed state for nothing. It asks for a chip's edge now (`a94c58ad3`).
- **The light sea-glass:** the outline is between 2.5 and 3 to 1 on the bank there, in both voices, and over 3 everywhere else read. In the picture it is plain.

## THE PINS

| Test | What it asks | On the OLD state | Fixed |
|---|---|---|---|
| `BlockGripDropLineTests.theBarIsDarkOverTheBlocksOwnSlot` | Block two held on its own line, at its two edges, and just inside the middles of the blocks above and below; the first block above itself, the last below itself: no bar. One slot further either way: the bar | RED: a bar at every place | GREEN |
| `…aLitBarGoesOutWhenTheBlockIsBroughtHome` | Lit, home, lit, home, in one drag | RED: the bar moves to the block's own edge | GREEN |
| `…theBarStandsExactlyWhereTheReleaseMovesTheBlock` | Every block over every boundary (20 drags): a bar if and only if the store's order changed; the block lands where the bar stood; one ⌥⌘Z entry for a move, none for none | RED where nothing moved | GREEN |
| `…aReleaseAtTheOwnSlotWritesNothing` | The stored places, their stamps, the undo depth, the page's words | GREEN (a guard: the act was right) | GREEN |
| `…aSealedNotesGripLightsNothingAndItsReleaseStillSaysWhy` | Sealed: no bar at any boundary, the seal's own words at the release, nothing moved; unsealed again, the bar again | RED: a bar | GREEN |
| `ReorderDropRuleTests` (2) | The two spellings against what a move does to every order of up to five; what is not in the order moves nothing | GREEN (the seam) | GREEN |
| `CanvasUnplaceDragTests.aPlacedCardOverTheOpenBankIsSeenAndTheBankLights` (light, dark) | The real gesture held over the bank, two pictures compared: the chip's top edge above the pointer where the card never reaches, its words, the outline round the whole bank, each at 3 to 1; the release then unplaces | RED, both cases | GREEN |
| `…theLightAndTheImageGoWhenTheCardLeavesTheBankAndAtTheRelease` | Over the bank lit and seen; carried back over the board, neither; let go over the bank, neither | RED at its premise | GREEN |
| `…overTheBoardTheCardIsItsOwnImageAndTheBankIsDark` | No chip beside the card, no light | GREEN (a guard) | GREEN |
| `…aWaitingCardHeldOverItsOwnBankLightsNothing` | The chip in the air, the bank dark | GREEN (a guard) | GREEN |

**The spaces, checked before a pin points at anything.** *Write:* the decor's frames, the grips' frames and the points the grips report are all in the text view's own space, from its top (`BlockTint.viewRect` adds the container's origin; the grip converts from the window to its superview). The pin turns a point into the window's space with the text view itself, and the grip turns it back. *The Canvas:* the bank and the board report their frames in the canvas's NAMED space, whose origin is the canvas's own top left, not the window's; the rig's canvas fills its hosting view, which is the space `DropPicture` reads. Each Canvas pin first requires that the bank it was told of ends at the hosting view's foot and has its width, so a title bar's shift, batch 3's fault, fails there by name. *A third space was not checked, and it was the one at fault: the placed card is taken hold of through the BOARD's own document, which the rig took from the wrong scroll view (THE FIX SESSION).*

**No pin names a symbol the two fixes add**, so every one compiles on the old state. Whatever a rig finds is required before it is read.

## PROVISIONALS (each hers; built to the first form)

- **P-1361-B4-1 — the image of a card on its way out of the board.** The small chip the bank's own drags already show, at the pointer, from the moment the pointer leaves the board. It is what the card becomes in the bank. Alternatives: the whole card at its own size (it would cover the bank it is dropped on); or the chip from the start of every drag, over the board too.
- **P-1361-B4-2 — how the bank lights.** An outline around the whole bank in the drop ink. On the light sea-glass that is just under 3 to 1. Alternatives: the import's softer outline (1.9 to 1 there, too faint); the palette's accent; or the bank's own sentence changing.
- **P-1361-B4-3 — a sealed note's grip in Write** (allowed by O-1361-7). Dark, and the release still says why, as a finished book's row does under a note. Alternatives: as today, a line and then a refusal; or no grips on a sealed note.

## FOR THE ORCHESTRATOR

**Three tickets for the closeout (O-1361-7: walked or read, not built):**
1. **Lenses and Compare: a sealed note's grip lights a line where the drop is refused.** `reorderDropLights` never asks about the seal, on either board. Read, not seen; the cure is Write's, one question.
2. **Esc does not cancel a grip's drag, in Write or on the Canvas.** By reading: both are mouse tracking, not system drags, so Esc goes to whatever holds the keyboard and the release still lands. The way out is to bring the block home, where the bar now goes out. Rows W6 and N8 look. New behaviour, in Write beside the editor seam.
3. **Write: a held block scrolled off the page can leave the bar standing.** With the seams off, the dragged block's grip is the only one drawn. If the page is scrolled until that block leaves it, the grip is taken down (`renderHandles` finds no frame for it), and a grip with no superview reports neither a move nor the release. The bar then stands on the page and no other grip shows, until that block's own grip is dragged again. A grip's drag never scrolls the page by itself, so scrolling by hand is the only way to carry a block past the fold. Row W13 looks.

**The rest:**
4. **The neighbouring run (VX-1397) has edits in `CanvasView.swift` and `CanvasViewModel.swift`** on its branch: the canvas's command registration and a function beside `blur()`. No hunk of this batch meets them by reading. `BlockDecor.swift`, the rule's file and the Canvas test files are untouched there. **It does edit `Features/Takes/`, so the moved file is worth a look at the trial merge.**
5. **Canon, for the closeout:** SurfaceContracts, The note (the editor language): a grip's line shows only where the block will land, and never on a sealed note. The Canvas's line can say the bank lights while a drop there unplaces the card.
6. **Neither placing nor unplacing a card takes a ⌥⌘Z entry** (`Operations+Canvas.swift` registers none). As before.
7. **A known limit, as before this batch:** if SwiftUI ever cancels a Canvas drag without its end, the card stays displaced until its next drag, and the light and the chip now stay with it. Not seen; no road to it found by reading.

**The early check for a DEBUG-only name** (the text sweep, over `a94c58ad3` and over the batch's start `ac3f65581`; and over `origin/main` at `70c23e84f`): against the batch's start nothing is new but line numbers and the rule's file at its new path, both the word `_`, an argument without a label. Against main, the entries batches 1 to 3 already read. None is a DEBUG name.

## WINDOW PLAN (every leg `test-without-building` through `Tools/hosted-run --targeted`; normal host, no knobs)

**1. The products.** *(The build and the predictions of part 3 are replaced by THE FIX SESSION's corrected plan.)* FIXED, built at `a94c58ad3` in `App/Variorum/DerivedData/vx1361-b3` (every commit after it is `notes/` only: `git diff --stat a94c58ad3 HEAD -- App Sources Package.swift` prints nothing). OLD: the same folder, in place, only at the orchestrator's word (part 4).

**2. The commands** (zsh, from `~/dev/variorum-vx-1361/App/Variorum`):

```zsh
X=DerivedData/vx1361-b3/Build/Products/Variorum_Variorum_macosx27.0-arm64.xctestrun
own=(BlockGripDropLineTests ReorderDropRuleTests CanvasUnplaceDragTests)
pins=($own LensesReorderDropLineTests CompareReorderDropLineTests BlockDecorGeometryTests CommentsAndReorderTests
  CalmPageHoverTests MarginHoverCommentTests CanvasBankMembershipTests CanvasBankDropTests CanvasBankHostedTests
  CanvasDragTrackingTests DragPayloadTests LeftWindowsCoverageTests NoLiteralColourTests)
reg=(
  AlertCancelSweepTests AutosaveRegistryLifecycleTests AutosaveRegistryReleaseGuardTests BlockHighlightTests
  BlockSelectionRegistryTests BlockSelectionRuleTests BlockTagSheetVoiceTests BoardBlockSelectionTests
  BoardCommentGutterRuleTests BookLeavingRegistryTests BookLeavingSavepointTests BookcaseDragFaceTests
  BookcaseDropLightTests CanvasAndPoolTests CanvasArrivalTests CanvasBoardGeometryTests CanvasDebugOnlyTests
  CanvasFocusedBlockFactTests CanvasHostedRealizationTests CanvasOrderAndOverviewTests CanvasRealizationTests
  CanvasSwitcherRebindTests CanvasTakesSwitcherTests CapabilityRegistryTests ChromeLineLimitTests
  CommentCardControllerTests CommentCardLayoutTests CommentCardViewTests CompareAnchorWholeTests
  CompareCommentGutterTests CompareCompositionTests CompareLeavingSavepointTests CompareLensesAlignmentTests
  CompareOnePlacementTests CompareOutlineMintColumnTests CompareOutlineMintOncePerFlightTests
  CompareToggleIdentityTests CompareVersionsTests CompareViewModelTests CopyAllTakesDoorTests
  DebugOracleOwnershipTests DecorRegistrationMappingTests DecorRegistrationWindowTests DuplicateDoorsTests
  EditorDecorTransactionTests EditorTypographyTests FannedDefaultsBoardTests FannedDefaultsTests
  FormattingSurfacesTests IndicatorGutterTests LeftWindowsLetGoTests LensesReorderTests LibraryTagFaceTests
  LongBlockLayoutHostedTests LongBlockLayoutPlannerTests MCPCompareLandingTests NavigationDoorsTests
  NavigationHistoryTests NoteTagDeclarationTests NoteTrayTests OpenNotesTests OutsideWriteLivePaneTests
  OutsideWriteRescueCompositionTests OutsideWriteRingEndTests PaletteReachTests PaneGoLiveAdoptionTests
  PanePublishDoorTests PaneRebindTests PaneSnapshotIfKnownTests PaneSurfaceTests PaneUndoLifecycleTests PoolDragTests
  PoolSelectionTests ProseGutterTests QuitFinalizeSurfacesTests ReadTierTests RestoreLandingTests
  SavepointCommitDoorTests SavepointNameAskTests SavepointNameCopyTests SavepointNameFaceTests
  SavepointRenameDoorTests SavepointSealedDoorTests SavepointTakesDoorTests ScrubAndOutlineTests ShellLandingDoorTests
  ShellLandingMountTests ShellLandingRuleTests ShowTakeDoorTests SnippetOpenTargetTests SnippetTagDoorTests
  SnippetsLandingTests TakeToBlockDoorTests TakesBoardSoakTests TakesBoardTests TakesBufferConvergenceTests
  TakesCalloutGlyphTests TakesCalloutOneLawTests TakesCardHeightTests TakesCollapsedFanRoadsTests
  TakesCollapsedFanWashTests TakesCommentFeedLivenessTests TakesCommentGutterTests TakesEmptyStateTests
  TakesOpenFanRuleTests TakesPresentationTests TakesSlotDragTests TakesStepFollowModelTests TakesStepFollowTests
  TrayPanelMoveTests TutorialBookShapeTests TutorialCurrencyTests TutorialDeletionActsTests TutorialDoorTests
  TutorialFannedMatrixTests TutorialLibraryActsTests TutorialLookingActsTests TutorialPrivacyChapterTests
  TutorialStructureActsTests TutorialTakesActsTests TutorialWherePlacesActsTests TutorialWritingActsTests
  VX347AskedTakeFilingTests VX347LeaveRuleTests VX347LeavingBoxTests VX347OneCommitPerFieldTests WorkspaceModelTests
  WorkspaceNamingTests WriteBlockSelectionTests
)
own=(${own/#/-only-testing:VariorumTests/}); pins=(${pins/#/-only-testing:VariorumTests/}); reg=(${reg/#/-only-testing:VariorumTests/})
# ../../Tools/hosted-run --targeted --evidence DerivedData/vx1361-b4-w/<leg> --expect-at-least <N> \
#   -- xcodebuild test-without-building -xctestrun "$X" -destination 'platform=macOS' "${sel[@]}"
```

`reg` is every suite of every test file that names a changed type (the decor and the comment cards, the Canvas, the rule and the boards and shelf names that ask it), plus the shell-landing, tray, Snippets-door, pool-drag and window-teardown suites and two quick walks of the app's sources, minus `pins`. **Left out:** `DebugOracleSingletonWindowTests` (7), which skips whole by its own knob. The counts are of tests that execute, from the suites' declarations with comments and strings taken out (a parameterized test counts once); no other suite in either list carries a condition; all 129 names of `reg` are declared types.

**3. The legs on the FIXED state, in this order. P0 comes first and alone: if it is not green, stop there.**

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **P0** — the batch's own suites ALONE | `own` · 11 | "✔ Test run with 11 tests in 3 suites passed", no restart, no warning. The Write pins and the rule read green off screen already; the real gesture on the Canvas is what only this leg shows | ≈ 1 |
| **F1** — the pins | `pins` · 65 | "✔ Test run with 65 tests in 16 suites passed" | ≈ 2.5 |
| **F2** — the regression list | `reg` · 825 | "✔ Test run with 825 tests in 129 suites passed", none skipped. Watched in it: `CanvasHostedRealizationTests` (the board still realizes a window only), `BookcaseDropLightTests` and the two boards' suites (they ask the rule by id) | ≈ 8 |

After each leg: zero instances by path, new `Variorum-*.ips` (and under `Retired/`), `pgrep -fl "Problem Reporter"`. The Canvas pins take key in their own floating panel and read pictures: nothing else should be drawing over the screen. A Canvas pin that fails at "the canvas was drawn at each hold" or at a premise is the rig's; say so.

**4. The OLD state, in place, at the orchestrator's word** (with everything committed, named here first). Three product files go back to the pins commit's, and nothing else; the seam and every test stay:

```zsh
for f in Features/Editor/BlockDecor.swift Features/Canvas/CanvasView.swift Features/Canvas/CanvasViewModel.swift; do
  git show 5601efc94:App/Variorum/Variorum/$f > App/Variorum/Variorum/$f      # from the repo root
done
```

Checked: `git diff --stat 5601efc94 a94c58ad3 -- App/Variorum/Variorum` names exactly those three. The way back: `git restore --worktree` of the same three, an empty `git diff`, a clean `git status`, one more incremental build.

| Leg | Selection · `--expect-at-least` | Predicted, before it runs | Min |
|---|---|---|---|
| **O1** — the batch's own suites on the OLD state | `own` · 11 | 11 tests in 3 suites. **Exactly these 6 fail:** in `BlockGripDropLineTests` `theBarIsDarkOverTheBlocksOwnSlot` · `aLitBarGoesOutWhenTheBlockIsBroughtHome` · `theBarStandsExactlyWhereTheReleaseMovesTheBlock` · `aSealedNotesGripLightsNothingAndItsReleaseStillSaysWhy`; in `CanvasUnplaceDragTests` `aPlacedCardOverTheOpenBankIsSeenAndTheBankLights` (both cases) · `theLightAndTheImageGoWhenTheCardLeavesTheBankAndAtTheRelease`. The other 5 pass. A pin green here is HOLLOW: recorded, never "fixed" | ≈ 1 |

**≈ 12.5 minutes of legs in all.**

## THE WALK CHECKLIST (THE LOOK's rules; the app is the copy the orchestrator makes of the fixed build)

**Dressing.** One window. Notes made through New Post: "B4 grips", five one-line blocks ("one." to "five."); "B4 long", about forty short blocks; "B4 sealed", three blocks, then sealed; "B4 canvas", four one-line blocks. Dotted seams ON, so that every grip shows, but where a row says off. A TextEdit document holding "words from TextEdit". Notes titled "CMP …" are never touched. Rows marked ◐ in BOTH voices. For every row: a still while HELD, one 0.3 s after the release, one settled.

**W — Write's grips**

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| W1 ◐ | self | "three."'s grip held on its own line; at its upper edge; at its lower edge; just below the middle of "two."; just above the middle of "four." | no line in any of the five |
| W2 ◐ | eligible | the same grip just above the middle of "two."; then just below the middle of "four.", dropped there | one line between "one." and "two."; one between "four." and "five."; the block landing where the line stood |
| W3 | brought home | "two." held where a line shows, then back on its own line, then released | the line goes out; nothing moves; nothing is said; the next ⌥⌘Z undoes the act BEFORE it |
| W4 | the ends | "three." below the last line, dropped; the last block below itself; the first above itself | a line under the last block, and it lands last; no line; no line |
| W5 | undo | ⌥⌘Z after W2's drop, then ⇧⌥⌘Z | the order back, then again as dropped |
| W6 | cancel, Esc | held where a line shows, Esc, held a second more, brought home and released | SAY what Esc did. Predicted: nothing, and the line stays; perhaps the word-completion list opens |
| W7 | cancel, outside | carried left over the sidebar at its own height, released; again at another block's height, released | nothing lit, nothing moved; then, predicted as today: the line stays and the block moves (only the height counts). ⌥⌘Z |
| W8 | refused | "B4 sealed": a grip held over another slot, released | no line; the seal's words; nothing moved |
| W9 | text from another app | the TextEdit line over "B4 grips"' words, released | the editor's own text drop, none of our bar. ⌘Z |
| W10 | unrelated | a grip carried over the note's header and the bottom bar, released at its own height | nothing lit there, nothing moved |
| W11 | seams off | the pointer on "three.", its grip shows; W1's first hold and W2's second | as W1 and W2 |
| W12 | under the fold | "B4 long": the first block's grip held at the page's foot, dropped | a line under the last block in view, and it lands there though the note goes on |
| W13 | read only | "B4 long", seams off: a grip held, the wheel turned until its block leaves the page, released | SAY whether a line stays on the page and whether other grips still show (FOR THE ORCHESTRATOR 3) |

**N — the Canvas** (⌘7 on "B4 canvas", the bank open, two of the four cards placed)

| Row | Case | The gesture | What the captures must show |
|---|---|---|---|
| N1 ◐ | eligible | a placed card by its top strip: held over the board; held over the bank; dropped there | over the board the card itself, the bank dark, no chip; over the bank a chip with the card's words at the pointer and the bank outlined; then the card in the bank, its count one more, outline and chip gone. In LIGHT too: is the outline plain on the light bank? |
| N2 ◐ | placing, for comparison | a bank chip held over the board, dropped | the chip at the pointer, as before this batch; the card where it was dropped |
| N3 | self | a bank chip held over the bank, released | the chip, the bank dark, nothing changed |
| N4 | brought home | a placed card over the bank, then back over the board, dropped | the outline and the chip go; the card lands where dropped |
| N5 | no target | a bank chip over the top strip, released; a placed card over the top strip, released | nothing placed; the chip shows, the bank dark, and the card moves up by the drag, as today |
| N6 | the empty bank | every card placed; one held over the bank | outlined, its sentence still read under the chip or beside it |
| N7 | the bank closed | a card held at the canvas's foot | nothing lit |
| N8 | cancel, Esc | a placed card over the bank, Esc, brought home and released | SAY what Esc did. Predicted: nothing |
| N9 | unrelated | a placed card carried onto the sidebar, then brought home and released | say what shows; nothing lit |
| N10 | text from another app | the TextEdit line over the bank, released | nothing lit, nothing made |
| N11 | undo | does not exist: a card's place takes no ⌥⌘Z entry. The road back is the bank, or dragging it out again | — |

**Put back:** the four notes (to the Trash), the seams, the voice, the bank's state, TextEdit quit without saving. **Minutes:** setup 6 · W 14 · N 11 · the second voice 6 ≈ **37**. **Order of worth if the window is shorter:** W1, W2, N1, W3, N3, W8, W4, N4, W12, N2, W5, W13, W6, W7, then the rest.
