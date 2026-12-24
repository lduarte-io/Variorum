# VX-24 — today's app, as looked at before any screen is designed

Looked at on 2026-12-24 in the Debug build of `b5141062c` on the dev store, under a stage claim, by the orchestrator. Nothing was written to the store. The screenshots stay local. What follows is what the app shows today, then what it means for this run's two screens.

## Where a note leaves today

**The File menu**, its last group: Import… · Export Library… · Export Note… · Export Block as Markdown….

**The `note ▾` menu** in the bottom bar, the same in every mode:

- Save a Version (⌘⇧S) · Versions… · Duplicate with Tags · Duplicate without Tags
- Copy full text · Export Note… (⌥⌘S) · Private — never shared with AI · Allow AI here ▸
- Make every newline a block
- Seal
- Set date…
- Move to Wing ▸ · Copy to Wing ▸
- Delete Note…

**A book row's menu** on the Bookcase: Star · Move to Shelf ▸ · Move to Wing ▸ | Rename… · Book Settings… · Share with AI… · Duplicate Book… · Edit Rule… · Manage Notes… · Length & Extent… | Finish · Seal… · Own Its Notes… | Export Markdown… · Export PDF… | Archive · Delete Book….

**A Library row's menu** has Export ▸ Markdown… · Markdown with Takes… · PDF… (read in the code, `LibraryCatalogView`; not opened in this look).

## Where readings live today

**Lenses mode** lays readings out as columns of the whole note, side by side.

- The first column is headed "Chosen (the note)", with the line "the note — its chosen takes".
- A dashed box beside it reads "+ column — open another reading beside this one". It offers: New lens — arrange existing takes · New lens — write new takes · Open "the other reading" (one line per saved Lens).
- A saved Lens's column is headed by its name, with "saved lens" under it and the doors ✓ Make this the note · Make this a note ▾ · ⋯.
- Where a Lens differs from the note, that cell is shaded and carries a small stepper, "‹ take 2 of 2 ›".

The app's own word for a way through a note is **reading**.

**Takes mode** shows the note in one column with a count badge on each block that has takes. Opened, a block's takes stand as cards in the margin: "takes · 2", a card marked "✓ chosen" and a card marked "choose", each with ◀ ▶ and a menu, and under them "+ new take (branch) · + blank take". The toolbar: show: all takes ▾ · style: margin grid ▾ · 2 high ▾ · auto wide ▾ · wash: on · expand all · close all · note actions ▾.

## What it means for this run's screens (the architect's reading, not built)

1. **The two new doors belong beside Export Note…**, in the `note ▾` menu and in the File menu's last group, each declared once in the capability registry. Today that spot already holds the two ways a note's text leaves (Copy full text, Export Note…).
2. **The publish sheet can be Lenses' own picture.** The author already reads her readings as columns with a shaded cell where one differs. A sheet that shows the same columns, a tick on each reading's header and a tick on each take, asks her to learn nothing new. The preview sits beside it.
3. **"Reading" is the word to use** in the sheet and the reader for a named way through, since the app already says it.
4. **Unticking a take is a new act with no home today.** Takes mode has a menu on each take's card; the sheet is where the untick lives under R-24-1, and that card's menu is where a lasting "keep out of publications" could sit later if she wants an untick remembered across devices.
