# Two notes side by side (VX-1397): where it stopped

**The change that keeps both notes in their real view is not accepted.** It is built, and its tests pass, but the walk through the real app found that it can change words in the note you are not in. The run stopped here for this wave on December 25, 2026, at 19:15. Nothing is merged, none of it is in your app, and nobody is working on it now.

**The freeze fix is accepted.** It is in the same unmerged branch. Whether it goes into 1.8 by itself is the question already waiting for you with the wave's coordinator. Until you have it: with two things side by side, do not press "pages" in a note's Read, and do not open a book's Read ▸ Pages with its chapter list dragged wider.

## What held

Going from one note to the other moves nothing. Your place, your selection, Find and each note's own undo stay as you left them, and only the ink of the two headers changes. That held at a laptop size and at full screen, with Write, Takes, Read, Lenses, Compare or Blocks beside a note in Write.

"Pages" beside a second note was pressed once by hand. The app did not freeze.

## Why it is not accepted

After you close Find with Esc, the keyboard is in the other note. If you then press ⌘Z, a step in that other note is undone without a sign. Once this put a letter into the wrong word there.

## What else is open

- **After you drag the window's edge or the divider,** the pages move, by 16 to 66 points, the next time you change notes. Drag the divider far right and then far left, and the right note can stand at its end, nearly empty, until you change notes again. The cause of both is not known yet.
- **Taking hold of the divider** can make the other note the active one, depending on which side of the line you touch.
- **The headers do not show which note is active when the active one has no name:** its day and the other note's name are the same ink. The bottom bar and the Open list still tell you. The Library's header does not go muted at all while it waits.
- **After a click on a note's bar,** its selection stays grey until you type.
- **"Committed …" jumps to the other note's bar** if you change notes while it shows.
- **Clicking a note's name** opens it for renaming, but the keyboard does not go into it. This happens with one note open too, and has its own ticket (VX-1489).

## What was tried, and what was only read in the code

Everything above was seen in the test build. Nobody tried any of it in your released app. From the code, your app should not be able to undo a step in the other note, because that note keeps no undo there. Also from the code, your app should have the divider fault. For the moving pages, nobody knows yet.

## What it needs next

1. Fix the keyboard after Find, together with VX-1472 (typing goes nowhere after Find is closed), and test what ⌘Z does then.
2. Try the same divider drags on today's app, to learn whether the moving pages are new. Then find the cause.
3. Fix the divider's grip, the sign for a note with no name, and the grey selection. You see the sign before it is settled.
4. Walk those steps again.

After that come the parts not started: saying what the other note is showing, keeping a too-wide view inside its half (VX-328), the review and the merge.

## If you want to see it

Ask, and a session opens the test build for you on its own small library. Please do not open it yourself: it would open the shared test library, which is newer than this build.

## Your questions

Four are on your questions page, with the calls I made for you. None of them holds anything up.
