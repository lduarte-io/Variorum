# VX-24 — sharing and publishing a note: ready for you to try

**For Lillian. Nothing here needs reading first.** Both new sheets are built, tested, and were tried by hand in the test build on December 25. The two faults that turned up were fixed and tried again the same day. **Not cold-reviewed, not merged, not ready to merge:** everything is on the branch `vx-24-13m-variorum-edition`.

## What you can try

- **The build**, on the Pro, number 17699, with no other test Variorum running: `open ~/dev/variorum-vx-24/App/Variorum/DerivedData/vx-24/Build/Products/Debug/Variorum.app`. It carries `main` as of the morning of December 25, without the drags run.
- **The library it opens.** It is expected to open the shared test library as usual. That has not been tried: every hands-on turn used an empty library of its own. Two things to know first:
  - Opening it raises that library from `v1_40` to `v1_41`, unless a build from `main` already has. After that, no test build from before `v1_41` may open it, because an older build writes to it without a word (VX-1474).
  - While the design studies still run, their own copy can stand in its place, and this build must not open that one. The stage's closing note (`notes/handoffs/coordinator-2026-12-23-handoff.md`, on `main`) says which library stands there at the end.
- **Export Working Copy…** and **Publish…** are in the File menu, in ⌘K, and in the `note ▾` menu in Write and in Takes, right after Export Note…. Neither has a shortcut or a right-click door yet.
- **What each gives you.** A working copy (`‹title›.variorum`) is the whole note, for someone else to go on working with in Variorum. Publish… saves a file for readers (`‹title›.edition.json`) holding only what you left ticked and, with one tick, a web page with the reader built in (`‹title›.html`). Nothing is uploaded. File ▸ Import… reads the first two back in.

## What was tried by hand

Four turns on the screen, from a written list of steps, judged by the words on the screen and the files saved.

- **The working copy:** exported; imported with its takes, Lens, comment, commit and saved Version; undone and redone; then opened in a second library, edited, and still right after a restart. Its sheet was opened from every door.
- **Publish…:** opened from every door; readings and takes changed inside the preview; takes unticked; an edition saved, then again with its web page; the sheet opened again as it was left.
- **Not tried:** light appearance, the saved web page in a browser, Safari, VoiceOver, a long piece.
- **Nobody has seen either sheet by eye.** The walking tools read the words on the screen and could take no picture (VX-658), so how the sheets look is yours to judge first.

## The two faults, fixed

- **"rename" on the publish sheet.** Pressed through the accessibility tools, the field came up without the keyboard: typing went nowhere, and ⎋ closed the whole sheet. The cause: the field lost the keyboard only while something was reading the window, as VoiceOver and the walking tools do. Whether you would have met it with the mouse is not known; nobody tried that on the old build. Now the field takes the keyboard either way, tried with the mouse and through accessibility.
- **Export Working Copy… could do nothing and say nothing,** with Write's take panel up and ⌘K open over it. It now says why, as Publish… does.

## Where the publish sheet differs from the drawing

- Three controls are missing: the author line, "Show the date" and "Show take labels to readers". The published file has no place for them yet.
- With the web page ticked, Publish… asks for a folder and saves both files there. It asks before replacing either.
- One notice says "a take you have unticked" where the drawing says "an ending", and a passage with no name is headed "Passage 1".
- The save panels show "Platform" and "Platform.edition" without their endings. The files are named rightly.

Two more things you may notice: the long "Imported …" line is cut on the bottom bar (hover shows it whole), and Cancel at the "already there" question drops you back in the note.

## What you are asked

Six questions are open on your questions page. None stops work, and each is built at its recommended answer: what a reader is told about a piece; whether readers see take labels; whether an untick is remembered; the names of the two files and their doors; how the web page is offered; whether a callout's frame is published. The calls made for you are on the same page, each with its other choice.

And your word on what comes next for this effort.

## Not done

- The review rounds and the merge. Two of the Publish… door's tests have also never been shown to fail on a deliberate break; that is owed with the review.
- The right-click doors, and dropping a Variorum file on the sidebar or Snippets. They waited for the drags run, which has merged.
- The Mac and the browser reader proven together on the Mac's own files.
- The format's independent re-read. The Mac's fixes are in, and no finding of the first read is closed.
- A whole book as a working copy: the next run, as you ruled.

Tickets filed on the way, none fixed here, all Low: VX-1409, VX-1410, VX-1412, VX-1413, VX-1451. The full record is `notes/plans/vx-24-execution-plan.md`; its first section is the short version.
