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

## Settled by her on 2026-12-24 (her words are in `../round-2-answers.md`)

- **A reader's own mix lasts until the page closes.** Nothing carries it in the page's address and nothing is stored on the reader's device. Only a named reading can be linked. Carrying a mix in a link is "something we can add later": do not build it, and do not design it out. A file's ids are explicit and stable within that file for that reason.
- **Publish hands the author the data file. A web page with the reader built in is an option at the same press.** So the reader exists as ONE self-contained page (no network, no storage, nothing uploaded) into which a file's bytes can be embedded. The Mac carries that same page for two uses: the publish sheet's preview, and the optional web page. The reader's lead proposes how the bytes are embedded.
- **A published file opens in the reader and also imports into Variorum. A working copy opens only in Variorum:** the reader refuses a file whose `kind` is `working` in a plain sentence and shows nothing from it.
- **The blog page offers "Download this edition":** the same bytes the page reads.

## What the reader's lead should also know

- The text of a take is the app's stored text: its own small Markdown, with a blank line inside one passage meaning two paragraphs of that one passage. What the app itself draws is in `Sources/VariorumCore/Domain/MarkdownRendering.swift`. The poem needs plain text and paragraphs only.
- The Mac's decoder passes over a field it does not know and refuses an unknown `variorum` number or `kind`. Whether the reader should refuse unknown fields instead is the reader's lead's to say, back to this run: it decides one line of the format.
- A blank take can be published on purpose ("leave this passage out"). It arrives as a take whose text is empty.
- The kept prototype switches whole readings and accepts lists of plain passages. This shape replaces that stand-in.

## Not settled yet

What a reader sees about the piece beyond its title (an author line, a date, the name of the note's own reading, take labels), and whether an untick is remembered between publications. Each is with the author; none changes the readings above.
