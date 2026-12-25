# VX-24 — sharing and publishing a note: where it stops for now

**For Lillian. Nothing here needs reading first.** Both new sheets are built and were tried by hand in the test build on December 25, on empty libraries. **Two faults were found and are not mended** (below), so the working copy's sheet is not accepted yet and the publish sheet is handed to you with its fault said. **Not cold-reviewed, not merged, not ready to merge:** everything is on the branch `vx-24-13m-variorum-edition`.

## What you can try

- **The build.** This branch's Debug build, number 17676: `open ~/dev/variorum-vx-24/App/Variorum/DerivedData/vx-24/Build/Products/Debug/Variorum.app`, with no other Debug Variorum running. It carries `main` as of the morning of December 25 (without the drags run, which merged at midday) and database version `v1_41`. The shared test library stands in its usual place again, untouched by this run, and is still at `v1_40`: no build with `v1_41` has opened it yet. This build is **expected** to open it as usual, and doing so raises that library to `v1_41`; from then on no older build may open it (VX-1474). Expected, not tried: every hands-on turn of this run ran on an empty library the app made, and this build has never opened the test library.
- **Export Working Copy…** and **Publish…** are in the File menu, in ⌘K, and in the `note ▾` menu in Write and in Takes, right after Export Note…. Neither has a shortcut. Neither is on a right-click menu yet.
- **Coming back in:** File ▸ Import… reads both new files. A working copy becomes a new note with its takes, Lenses, comments, commits and saved Versions; a published file becomes an ordinary note.
- **What Publish… gives you:** a file for readers (`‹title›.edition.json`) holding only what you left ticked, and, with one tick, a web page with the reader built in (`‹title›.html`) that opens by double-click with no internet. Nothing is uploaded.

## What was tried by hand

Three turns on the screen, on empty libraries, driven step by step from a written list and judged by what the screen said. **The working copy:** the sheet opened from File, ⌘K and both `note ▾` menus with the drawn words and the right counts; a note was exported, imported again with its takes, Lens, comment, commit and saved Version, the import undone and redone; then the same file was opened in a second library, a take changed, the app quit and reopened, and the change and the Lens were still there. **Publish…:** the sheet opened from the same four doors with the drawn words; the reader's page showed in the preview for the first time in a window, and changing readings and takes inside it worked; unticks, the held ticks and the notices behaved as drawn; an edition was saved, then again with its web page, and outside the app the page's file was checked to hold exactly the edition's bytes inside the reader's page unchanged; the sheet opened again as it was left and pointed out a take added since. **Not shown:** nothing was seen by eye, since the walking tools could take no picture (a known fault of theirs, VX-658; every line was read through accessibility or from the files); light appearance; the saved page opened in a browser; Safari; VoiceOver; a long piece.

## Two faults you will meet, not mended

- **"rename" on the publish sheet does not take the keyboard.** The field appears, but typing goes nowhere, and pressing ⎋ then closes the whole sheet and loses the choices made on it. Click into the field first: then ⏎ keeps the name and ⎋ puts the old one back. (Seen four times of four with the walking tools' presses; not tried with a real mouse click on "rename".)
- **Export Working Copy… can do nothing and say nothing:** with Write's take panel up and the ⌘K palette open over it, the File menu's row can be pressed and nothing happens. Publish… says why in that state; Export Working Copy… does not.

Both are written up with what a fix needs (`notes/plans/vx-24-execution-plan.md`, findings A-1 and C-1).

## Where the built publish sheet differs from the drawing

- Three controls are not there: the author line, "Show the date", "Show take labels to readers". The published file has no place for them yet and the reader's page shows none. The way back is three new fields agreed with the reader's side.
- With the web page ticked, Publish… asks for a folder and writes both files there (the app may only write the one file a save panel names). It asks before replacing either.
- "Night picks a take you have unticked" where the drawing says "an ending".
- A passage with no name is headed "Passage 1", "Passage 2".
- The save panels offer "Platform" and "Platform.edition" without the endings the drawing shows; the files are saved as `Platform.variorum` and `Platform.edition.json`.
- Two things noticed: the long "Imported …" line is cut on the bottom bar even at the default window width (whole on hover); and Cancel at the "already there" question drops you back in the note, the sheet does not return.

## Calls made for you, each yours to reverse

They are on your questions page with the other choice beside each: unticks are remembered on this Mac, at the press that saves; a blank take you later write in stays unticked; a draft you unticked, archived and later brought back is ticked again and pointed out; and eight smaller ones (a note with no words, a web page that fails to save, which reading opens, a lone take's tick, passage numbers, Publish… greyed while a change settles, the preview's right-click menu, the replace alert).

## Not done

- No cold review and no merge. The review rounds run over the whole diff when the effort is taken up again.
- The right-click doors and dropping a Variorum file on the sidebar or Snippets. They waited for the drags run, which merged on December 25; they are built when the effort is taken up again.
- The Mac and the browser reader proven together on the Mac's own files.
- The format's independent re-read. The Mac's fixes are in; the re-read has not been done, and no finding of that read is closed.
- Two tests of the Publish… door have run and passed, and have never been shown to fail on a deliberate break. That is owed with the review rounds.
- A whole book as a working copy is the next run (your ruling R-24-3).

## What you are asked

Six questions are open on your questions page, none stopping work; each is built at its recommended answer: what a reader is told about a piece; whether readers see take labels; whether an untick is remembered; what the two files and their doors are called; how the web page is offered; whether a callout's frame is published. And your word on what comes next for the effort.

Tickets filed in this run, none fixed in it: VX-1409, VX-1410, VX-1412, VX-1413, VX-1451 (all Low).
