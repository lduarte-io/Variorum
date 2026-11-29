# VX-1101 — Inside a book, second pass: the handoff

Everything you pointed out on your Nov 28 look is built, reviewed and merged, with the three riders you seated. One thing is not fully cured, and it is the first item below.

## Your checklist

- [ ] **The tags switch — one frame is left (VX-1126).** You wanted this fixed before 1.6. What you reported is fixed: from the top of a book, changing which tags show no longer moves the page at all. The same holds when only chapter headings are above the top edge. The case that is not clean: you are partly scrolled with a card cut by the top edge, and you move the switch. The row you were reading stays where it was, but the page is drawn about 20 pt lower for one frame (under about 140 ms) and then returns. Before the review's fix that lasted a quarter second or more. Say whether 1.6 ships with it or waits for VX-1126.
  - **Three neighbours of your report are ticketed, not fixed**, all for when you are already scrolled down: the same switch in the List can shift its rows (VX-1111); resizing the window in the Outline snaps the top row to the edge (VX-1112); changing the voice or the type size moves the reading place (VX-1113). Your words were "clicking on that button shouldn't move my scroll position", so VX-1111 is the one that is still that button.
- [ ] **This run's lines in the 1.6 notes — yours to approve.** They are in "The 1.6 notes" below and already in `ReleaseNotes-1.6.md`. The release itself is VX-1110's session's to run (your word: whichever run merges last releases); nothing is built or published.
- [ ] **VX-1094 — your hover check of the shared mark, by hand.** I tried it three times: clicking the mark lists the other book, but the hover sentence would not rise under an automated pointer. It needs a real hand on a note that sits in two books.
- [ ] **I told you something wrong on Nov 28.** I said garden log and harbour review both collect by a rule. Garden log has no rule (its settings say "Gathers from: nothing by itself"); only harbour review has one. Your re-ruling ("books that colect by a rule should not show tags that are a rule tag") is built as you said it. Say if the correction changes it.
- [ ] **Calls I made that are yours to see** (all in QUESTIONS #285's new addendum, each with its alternatives):
  - **The long title starts moving after 0.4 s of hovering.** 0.25 s and 0.6 s are the alternatives.
  - **The title of the note you are editing restarts its scroll** when your pointer arrives on it and when it leaves.
  - **"Non-rule tags" is offered only where the rule names a tag.** A gathering that collects by stars alone offers hidden · all tags, because its middle position would leave nothing off.
  - **A finished or archived book that has a rule still offers "non-rule tags".** The alternative is only a book that is still collecting.
  - **Inside a Private book's own List, every row wears the Private eye** naming the book you are in. The Library's rows say the same.
  - **In the Index, the lines under the mode row sit closer together** (6 pt apart, not 20). That came with fixing the mode row's height: the Index used to push its whole header down.
  - **In Read ▸ Scroll, when a note sits exactly at the page's top** and you turn titles on, its title appears and its first line moves down by that line. Anywhere else the line you were reading stays put.
- [ ] **The field guide is unchanged.** Its List sentence ("click a row to select its note, double-click to open it") is still true and does not mention the panel. Say if you want it to; a change reaches your library only through Help ▸ Restore Field Guide…
- [ ] **Optional:** a Fable read of the Read ▸ Scroll change (VX-1098's re-land in the reading column). Both Opus reviewers judged it chrome around the read surface, outside Fable's required class. It is offered, not owed.

## What changed

- **"changing what tags are visible scrolls me down to the first chapter, which is jarring. clicking on that button shouldn't move my scroll position"** (VX-1102). From the top of the book the page stays at its top. Partly scrolled, the page stays put when only headings are above the top edge; with a card above it, the row you were reading stays where it was (with the one-frame flash above). The navigator's "you are here" mark no longer moves when the page did not.
- **"Other tags" also doesn't make that much sense** (VX-1103). The switch says "non-rule tags". As you re-ruled, it is offered on a gathering and on a book that collects by a rule, and there it leaves off the tags the rule collects by. A book with no rule offers hidden · all tags.
- **"it's taking like a second of hovering to start - it should start faster"** (VX-1104). A long title starts 0.4 s after the pointer settles on it. A pointer passing over starts nothing.
- **"list: unlike the library, it's not bringing up the contents of the note in a sidebar"** (VX-1105). Click a List row and the note shows in a panel beside the list: the Library's own panel, with its title, facts line, Open and text. Close hides it until the next row click. Open and a double-click both land in Write.
- **"the distance of those 5 options from the top bar is changing when i move between options"** (VX-1106). The mode row sits at one height in all five views, in both voices.
- **"it should show which items in the book have the AI mark"** (VX-1108). List rows wear the shared icon and the Private eye, under the same rules as the Library's rows. The outline's cards wear neither.
- **Riders.** Turning Read's note titles on or off no longer moves the line you were reading (VX-1098, confirmed real by its test before the fix). The shared note row no longer reaches into the Library feature (VX-1096, no behaviour change). A test that passed only by suite order now stands alone (VX-1093).

## The 1.6 notes

My lines, in `App/Variorum/Variorum/Features/WhatsNew/ReleaseNotes-1.6.md`:

- Under **Fixed:** "In a book's Index, the row of views sat lower under the book's name than in the other views. Fixed: it stays at one height."
- Under **New**, the List line now reads: "A book has a new List view: the Library's own rows — titles, days, tags and edited stamps — in the book's order under its chapters. Click a row to read the note in a panel beside the list, as in the Library."
- A new line after it: "A book's List shows which notes are shared with AI and which are Private, with the same marks the Library uses."
- The tags line now reads: "Tags show inside a book. A per-book switch shows them on the outline's cards and the List's rows: hidden or all tags. Where a gathering's or a book's rule collects by tags, the switch also offers non-rule tags, which leaves those tags off."

The tags switch's scroll jump, the slow title hover and the Read titles jump get no line: none of them was in a release. The release is VX-1110's session's to run after its own merge; its sync fix adds its own lines, and the whole file is yours to approve before the release build.

## How it was checked

- Every fix has a test that fails on the old code and passes on the new. I proved each by putting the old code back at the stage.
- Six stage windows of the app's tests, and four hands-on walks on the dev store.
- Two rounds of cold review. The first found one real problem (keeping your row in place also moved the navigator's "you are here" mark) and four smaller ones; all fixed. The second found nothing serious, and the ladder closed there.
- Before merging: the whole Mac suite (6,697 tests) and the whole phone suite (1,335 tests), nothing failing.
- Canon size after the changes: 144,645 of 150,000 (5,355 headroom).

## The dev store

Put back at your word ("dev store put back a this run's clos: yes, fine."), under this run's last stage claim.

- **Gone to the Trash** (nothing purged; it ages out in 30 days, and Put back on the book returns the book and its notes together): "Harbour notebook" with its 5 notes; the three #garden Pool notes (Shore birds, Tide pools at noon, Harbour walk at dawn); one empty Nov 25 note in garden log.
- **Deleted:** the tags "tides" and "weather".
- **Left, because they read as yours from your look:** the Pool note "hi there what's up" with its tag "quick test", and the tag "i like this".
- **Also left:** in garden log, a second empty Nov 25 note and the note "The long and winding chronicle of the garden…" (the earlier handoff named one empty note, so I took one); the restored field guide; the older Trash item from VX-1036's walk.
- **Posture:** signed out, Resume Sync never pressed, the Study voice, the settings as they were.

## Tickets filed

- [ ] VX-1111 (Low, Bug, Backlog): a book's List — moving the tags switch with a row scrolled past the top shifts the rows on the page.
- [ ] VX-1112 (Low, Bug, Backlog): a book's Outline — resizing the window while scrolled snaps the top row to the page's edge instead of keeping it where it stood.
- [ ] VX-1113 (Low, Bug, Backlog): a book's Outline — changing the voice or the type size while scrolled moves the reading place.
- [ ] VX-1116 (Low, Bug, Backlog): in Terminal, a row an AI client can reach stands about a point taller than a row without the shared icon.
- [ ] VX-1125 (Low, Bug, Backlog): at a narrow window, a book's Read ▸ Pages and Book bars give a status message no room, and the Book bar's Write · Takes picker is cut off.
- [ ] VX-1126 (Low, Bug, Backlog): a book's Outline — moving the tags switch with a card across the top edge flashes the page down for a frame before it returns.
- [ ] VX-1114 (Low, Umbrella, Todo): "Search, next pass" — made at your word; it holds VX-1089 (⌘K doesn't find a chapter by its name).
