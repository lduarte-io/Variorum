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

(Written by the implementer: the mechanism as far as the code and outside facts settle it, what stays unproven without the screen, the pins, the fix, and the rows the third walk must drive.)
