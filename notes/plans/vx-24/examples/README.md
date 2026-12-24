# VX-24 — the shared examples and the readings expected from them

**PROVISIONAL.** These four files were written by hand to the provisional shape in `../format-memo.md` §6. They are no format. They are replaced by the Mac's own exports as soon as those exist, and the shape may change before anything is frozen. The poem is a made-up sample.

Below, A and B are the two openings, C, D and E the endings, and "middle" is the one passage of two paragraphs. A reading is written opening, middle, ending.

## 1 · `1-second-opening-private.json`

The author left the second opening, a blank take and a set-aside line unticked.

- Opens on **Default**: A, middle, C.
- **Night**: A, middle, D.
- The opening offers no choice: it has one take.
- Nowhere in the file's bytes: `The timetable flutters.`, `ORCHARD-PRIVATE-73`, `SECRET-COMMENT-37`, `EARLY-DRAFT-09`, `Signal`.

## 2 · `2-both-openings-both-endings.json`

Both openings and both endings are published. The note's own reading is named Morning.

| Step | The reader does | It reads |
|---|---|---|
| 1 | opens the piece | Morning: A, middle, C |
| 2 | changes the ending to D | A, middle, D (a mix no reading names) |
| 3 | changes the opening to B | B, middle, D (this now equals Night) |
| 4 | changes the ending to C | B, middle, C (a mix) |
| 5 | goes to Night | B, middle, D |
| 6 | changes the opening to A | A, middle, D (a mix) |
| 7 | goes back to Morning | A, middle, C |
| 8 | goes to Night | B, middle, D |

Changing one passage leaves the reader's other choices as they were. A named reading always restores its own picks, after any number of changes.

## 3 · `3-a-third-ending-no-reading-picks.json`

As 2, with a third ending, E (`The board goes dark.`), that no reading picks.

- E can be chosen with either opening: A, middle, E and B, middle, E.
- A reader that builds its choices from the readings alone would never offer E. The choices come from each passage's takes.
- Everything in 2 still holds.

## 4 · `4-the-same-sentence-twice.json`

The first and third passages hold the same two sentences.

- Opens on **First**: `Hold the door.` / `A slow train passes.` / `Hold the door.`
- Changing the first passage to `Let it close.` changes the first passage only.
- A passage is known by its id, never by its words or its place.

## On every file

- The same results from a file opened from disk with nothing uploaded, and on the blog route.
- Keyboard and touch; a narrow window and a wide one.
- The file is never changed by reading it.
- A file of a kind or a `variorum` number the reader does not know is refused in a plain sentence, and the page shows nothing from it.

## Not settled yet

Whether the page's address carries a reader's mix; whether a published file also comes as one web page with the reader built in; whether the reader refuses a working copy; what a reader sees about the piece beyond its title (an author line, a date, take labels). Each is with the author.
