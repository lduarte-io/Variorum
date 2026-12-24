# VX-1361 BATCH 4 — the grips (VX-1391 · VX-1359)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 4 BRIEF", with its "Added …" paragraph over it, O-1361-5 and O-1361-6. Nothing here is canon; what canon or another batch should take from it is under FOR THE ORCHESTRATOR.*

**Not done (said first):** nothing under `App/` is written and nothing is compiled: LIFT is not given. The two mechanisms are traced by reading; the fixes, the pins and the walk are DESIGNED below, in words. Every RED and GREEN is PREDICTED. **One question needs an answer with the LIFT: a sealed note's grip (FOR THE ORCHESTRATOR 1).**

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: the run's plan, the resiliency protocol, SurfaceContracts (The app, The note), TEXTKIT2_NOTES whole, the VX-1170 records for VX-1351 and VX-1352, row R18, legs I4 and I5 with their two kept stills | DONE |
| 1 | The traces of VX-1391 and VX-1359 | DONE, by reading (below) |
| 2 | The seam, two commits: `ReorderDropRule.swift` moved unchanged; then the rule's second spelling, by place | NOT STARTED — designed below; waits for LIFT |
| 3 | The pins: `BlockGripDropLineTests`, `ReorderDropRuleTests`, `CanvasUnplaceDragTests` | NOT STARTED — designed below; waits for LIFT |
| 4 | The fixes: Write's bar; the Canvas's card and bank | NOT STARTED — designed below; waits for LIFT |
| 5 | One print-only probe, off screen: does a picture of the mounted Canvas show a card its scroll view cuts off? (it decides how one pin reads) | NOT STARTED; after LIFT |
| 6 | The fixed state built in `DerivedData/vx1361-b3`; the DEBUG-only sweep; the counts taken again | NOT STARTED |
| 7 | The window (P0, F1, F2, then O1), the old state put back in place, the walk | PENDING |

**What a fresh session does next:** the first row that is not DONE, after the orchestrator's LIFT and its answer to question 1.

**Machinery.** While this was read (from 10:09), the worktree held batch 3's product files put back, uncommitted, by the orchestrator (O-1361-6). None is a file of this batch. Where one was wanted it was read from git, not from the working tree. No program was run and no session messaged.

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

## THE DESIGN

**A. The rule's home, and its second spelling (the seam, kept on the old tree).**
1. `Features/Takes/ReorderDropRule.swift` moves to `Core/Views/`, beside `ReorderLineList.swift`, unchanged. Its own commit; the one touch of `Features/Takes/`.
2. A second commit gives the rule a spelling by PLACE: the entry dragged, the boundary it would land at, and how many there are. Write knows a block by its place among all the note's blocks, and it holds the ids of the visible ones only; the block under the fold is a real target it cannot name. Building the whole list of ids at every mouse move would cost by the note's length (P1). The spelling by id turns its two ids into places and asks the one by place, so there is one rule. No caller changes.

**B. Write.** One private question in the controller, "where would a release here land the block", answers nothing where the rule says nothing moves. `dragMoved` draws the bar from it, and takes the bar down when it answers nothing. `dragEnded` acts on the same answer. What a release does is unchanged, since the model already refuses the same two boundaries. `BlockDecor.swift` only: no TextKit call, no layout, no storage write, nothing new read from the text view. The model's own copy of the guard stays (`EditorViewModel.swift` is closed to this batch); a pin holds the two together.

**C. The Canvas.**
1. The model keeps the placed card in flight and the pointer's place in the canvas's space, set by the gesture's moves, cleared by its end and by leaving the canvas.
2. **The image.** Once the pointer leaves the board's viewport, where the board cuts the card away, the overlay that draws a bank chip's image draws this card's in the same form. Over the board the card itself is the image, as now.
3. **The light.** The bank wears an outline in the app's drop ink (`ring`, 2 pt: every drag's line) while the drop there would unplace the card. It asks `dropTarget(atSurface:)`, the question the release asks, and that the card has a stored place to give up. So a bank chip held over the bank it came from lights nothing.
4. Both are worked out from the projection and the pointer at each draw, so a card deleted elsewhere in mid-drag takes them with it. The bank's size and every chip's place are unchanged.
5. The ink on the bank's ground, computed: 3.5 and 5.2 to 1 in Terminal (light, dark), 3.2 and 7.4 in Study; under the sea-glass 4.0 and 5.2 in dark, and **2.9 to 3.0 in light**, a hair under the 3 to 1 a mark asks. The import's outline would stand at 1.9 there. The walk's light rows are to look at it.

## THE PINS (designed)

| Test | What it drives and asks | On the OLD state | Fixed |
|---|---|---|---|
| `BlockGripDropLineTests.theBarIsDarkOverTheBlocksOwnSlot` | A four-block note in Write's real text view, in a window, with the real model and controller, seams on. The grips are driven by mouse events handed straight to them (nothing posted). Block two held at its middle, its upper and lower edges, just inside the middle of the block above and of the one below; block one above itself; block four below itself; and a bar that is lit, then brought home | RED: a bar in every case | GREEN |
| `…theBarStandsExactlyWhereTheReleaseMovesTheBlock` | Every block over every boundary: a bar if and only if the store's order changed, the block landing where the bar stood, one ⌥⌘Z entry when it moved and none when it did not | RED where nothing moved | GREEN |
| `…aReleaseAtTheOwnSlotWritesNothing` | The stored places and the undo depth, before and after | GREEN (a guard: the act was right) | GREEN |
| `…aSealedNotesGripLightsNothing` *(only if question 1 says build)* | The bar is dark at every boundary, the release still refuses in words, nothing moves | RED: a bar | GREEN |
| `ReorderDropRuleTests.theTwoSpellingsAreOneRule` | One to five entries, every pair: the two spellings agree with each other and with what the move really does to the order | GREEN (the seam) | GREEN |
| `CanvasUnplaceDragTests.aPlacedCardOverTheOpenBankIsSeenAndTheBankLights` (light and dark) | The real gesture through `CanvasDragRig`, held over the bank, and two pictures of the canvas compared (`DropPicture`): the chip's top edge stands above the pointer, where the card itself never reaches, and the outline spans the bank, each at 3 to 1 | RED: neither | GREEN |
| `…theBankIsDarkWhereTheReleaseUnplacesNothing` | The placed card held over the board, and a bank chip held over the bank: no outline; and no chip over the board, where the card is its own image | GREEN (a guard) | GREEN |
| `…theLightAndTheImageGoWithTheRelease` | After the drop on the bank: no outline, no chip in the air, the card in the bank | GREEN (a guard) | GREEN |

**The spaces, checked before a pin points at anything.** *Write:* the decor's frames, the grips' frames and the points the grips report are all in the text view's own space, from its top (`BlockTint.viewRect` adds the container's origin; the grip converts from the window to its superview). The pin turns a point into the window's space with the text view itself, and the grip turns it back. *The Canvas:* the bank and the board report their frames in the canvas's NAMED space, whose origin is the canvas's own top left, not the window's; the rig's canvas fills its hosting view, which is the space `DropPicture` reads. The pin first requires that the bank it was told of ends at the hosting view's foot and has its width, so a title bar's shift, batch 3's fault, fails there by name.

**No pin names a symbol the fix adds**, so every one compiles on the old state. The files put back for O1 are three: `Features/Editor/BlockDecor.swift`, `Features/Canvas/CanvasView.swift`, `Features/Canvas/CanvasViewModel.swift`. Whatever a rig finds is required before it is read.

## PROVISIONALS (each hers; built to the first form unless the orchestrator says otherwise)

- **P-1361-B4-1 — the image of a card on its way out of the board.** The small chip the bank's own drags already show, at the pointer, from the moment the pointer leaves the board. It is what the card becomes in the bank. Alternatives: the whole card at its own size (it would cover the bank it is dropped on); or the chip from the start of every drag, over the board too.
- **P-1361-B4-2 — how the bank lights.** An outline around the whole bank in the drop ink. Alternatives: the import's softer outline (1.9 to 1 on the light sea-glass, too faint); or the bank's own sentence changing.
- **P-1361-B4-3 — a sealed note's grip in Write** (question 1). Dark, and the release still says why, as a finished book's row does under a note. Alternatives: as today, a line and then a refusal; or no grips on a sealed note.

## FOR THE ORCHESTRATOR

1. **A question for the LIFT: a sealed note in Write.** Read, not seen in the app: a sealed note's page still shows its grips, a drag lights the bar at any other slot, and the release refuses in words (`reorder` refuses under a seal). That is a line where nothing will land. Your brief's sentence is "lights its bar only where the drop will move the block", and the false-offer rule asks the same; its method speaks only of the own slot. It is one closure in `BlockDecor.swift` (the live controller already holds the model) and one pin. **I would build it, as P-1361-B4-3; say no and it stays a line in this record.** Lenses' and Compare's grips do the same on a sealed note (`reorderDropLights` never asks): `Features/Takes/`, closed here, a ticket either way.
2. **Esc does not cancel a grip's drag, in Write or on the Canvas.** By reading: both are mouse tracking, not system drags, so Esc goes to whatever holds the keyboard and the release still lands. The way out is to bring the block home and let go, which the fix makes plain, since the line goes out. Making Esc cancel is new behaviour, in Write beside the editor seam. Not built; a ticket, if the walk shows it.
3. **A second fault read beside this one, not built: scrolling while a grip is held.** With the seams off, the dragged block's grip is the only one drawn. If the wheel carries that block off the page, the grip is taken down (`renderHandles` finds no frame for it), and a grip with no superview reports neither a move nor the release. The bar would then stand on the page, and no other grip would show, until that block's own grip is dragged again. A grip's drag never scrolls the page by itself, so scrolling by hand is the only way to carry a block past the fold. Walk row W13 looks. If it shows: a ticket, or this batch at your word.
4. **The neighbouring run (VX-1397) has edits in `CanvasView.swift` and `CanvasViewModel.swift`** on its branch: the canvas's command registration and a function beside `blur()`. This batch's edits are in the gesture, the bank and the overlay; no hunk meets. `BlockDecor.swift`, the rule's file and the Canvas test files are untouched there.
5. **Canon, for the closeout:** SurfaceContracts, The note (the editor language): a grip's line shows only where the block will land. The Canvas's line can say the bank lights while a drop there unplaces the card.
6. **Neither placing nor unplacing a card takes a ⌥⌘Z entry** (`Operations+Canvas.swift` registers none). As today.

## WINDOW PLAN (a draft; the SHA, the counts and the predictions are made exact once the fixed state is built)

Products: the fixed state in `App/Variorum/DerivedData/vx1361-b3`, then the old state in the same folder, in place (O-1361-6's road). Every leg `test-without-building` through `Tools/hosted-run --targeted`, normal host, no knobs.

| Leg | Selection | Floor (tests that execute) | Predicted | Min |
|---|---|---|---|---|
| **P0** — the batch's own pins ALONE, fixed | `BlockGripDropLineTests ReorderDropRuleTests CanvasUnplaceDragTests` | 8 with the sealed pin, 7 without | all pass, no warning | ≈ 1 |
| **F1** — the pins, fixed | P0's three and `LensesReorderDropLineTests CompareReorderDropLineTests BlockDecorGeometryTests CommentsAndReorderTests CalmPageHoverTests MarginHoverCommentTests CanvasBankMembershipTests CanvasBankDropTests CanvasBankHostedTests CanvasDragTrackingTests DragPayloadTests LeftWindowsCoverageTests NoLiteralColourTests` | P0's and 54 | all pass | ≈ 3 |
| **F2** — every suite that mounts or reads a changed face | the suites of every test file that names a changed type (the decor, the comment cards, the Canvas, the rule and the boards and shelf names that read it), less F1's; `DebugOracleSingletonWindowTests` left out, it skips whole by its own knob | to be counted from the built tree | all pass | ≈ 8 |
| **O1** — P0's three on the OLD state | as P0 | as P0 | **exactly these fail:** `theBarIsDarkOverTheBlocksOwnSlot` · `theBarStandsExactlyWhereTheReleaseMovesTheBlock` · `aPlacedCardOverTheOpenBankIsSeenAndTheBankLights`, and `aSealedNotesGripLightsNothing` if built; the rest pass | ≈ 1 |

After each leg: zero instances by path, new `Variorum-*.ips` (and under `Retired/`), `pgrep -fl "Problem Reporter"`.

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
| W8 | refused | "B4 sealed": a grip held over another slot, released | the seal's words, nothing moved. The line: as question 1 is answered |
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
