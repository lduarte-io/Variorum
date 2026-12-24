# VX-1361 BATCH 3 — the Bookcase's and Snippets' drops (VX-1357 · VX-1358 · VX-1337's book-row half)

*The implementer's record. The brief is `notes/plans/fixes/vx-1361-drags-and-doors.md`, "BATCH 3 BRIEF", with the orchestrator's notes for this batch (LIFT given; no app build until BUILDS FREE; one walk serves batches 2 and 3). Nothing here is canon; what canon or another batch should take from it is under FOR THE ORCHESTRATOR.*

**Not done (said first):** NO app build of any kind yet (the 1.7 release is building on this Mac). Nothing below is compiled, run or walked until this line says otherwise.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Reading: the brief's records, SurfaceContracts (The app, The Library, The Bookcase and books, Doors: Import), VX-1232's legs H and I with their kept stills, batch 1's walk stills | DONE |
| 1 | The traces | DONE (below) |
| 2 | The seam, kept on the old tree | NOT STARTED |
| 3 | The pins | NOT STARTED |
| 4 | The fixes: 1 the shelf chips and headers · 2 a note over a book's row · 3 a file over what stands on the board · 4 Snippets | NOT STARTED |
| 5 | Both trees built; the WINDOW PLAN; the walk checklist | WAITING FOR BUILDS FREE |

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
