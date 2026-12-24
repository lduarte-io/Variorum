# VX-1169 handoff — what an AI client can ask for (2026-12-24)

**State: built and reviewed; NOT merged.** One thing is still to come and is marked PENDING below: the merge gate.

## Your checklist

An AI client you share with can now ask for things it could only guess at before: which notes and books are starred, which takes are locked and which notes are sealed, the links and files you keep beside a note (by name and address, never the file itself), a note's deleted comments, which notes are waiting at a book's Arrivals and why, and which tags the notes you shared with it wear. All of it is reading: nothing here lets an AI change anything new. What is yours to decide:

1. **Four questions, also on your questions page** (`notes/plans/vx-1169-execution-plan.md` §11):
   - **Should an AI also add, remove and reorder a link beside a note?** On Nov 24 you widened the references ticket to cover that. This run was accepted as reads, so only the reading is built and the ticket (VX-146) stays open. Say whether the writing is a fourth batch on this branch or its own ticket. I'd build it here.
   - **Riders.** Wings in your order for AI clients and for the share sheet's wing list (VX-1347 with VX-1356), and four sentences in the AI door's spec and comments that disagree (VX-1301). I'd add only the wing order.
   - **What one AI sees of another AI's proposal.** When an AI lists a book's Arrivals, a proposed note's row says which AI proposed it and the reason it gave, also when a different AI is asking. That reason is the first AI's own words and could mention something the second was never shown, as a comment can. Built to show it, as your own row does; one small change makes a client see only its own.
   - **Gatherings get slow to count in a wing with many tags** (VX-1425). Found while measuring something smaller: to decide which notes a tag rule gathers, the app checks every tag in the wing against every note. Your Bookcase's gathering counts use the same code. A trial of a one-line change gave the same notes for a third to a thirty-seventh of the work. Fix it in its own run (what I'd do), or on this branch.
2. **Calls made for you while building**, each built to the option named, with its alternative in the record's §5. The ones that matter most:
   - **An Arrivals row does not always say why.** It says nothing when the reason is about a book the AI cannot see, when the reason is one this version of the app does not know, and it leaves out a tag's name once the note has lost that tag and the book's rule no longer names it. What that silence can still tell an AI is written in the door's list of known leaks (item 3).
   - **Sharing a book by itself does not show an AI the notes waiting at its Arrivals**, because a waiting note is not in the book yet. The AI sees a waiting note only when that note or its wing is shared with it.
   - **The list of tags** counts a tag on a note only when the tag belongs to the same wing as the note; counts archived notes the AI can read; and counts notes wearing exactly that tag, not the tags under it.
   - **A link whose address is a file on your Mac** is listed by name without its address. An AI gets at most 200 references in one read.
   - **The cheaper counting form one ticket asked for (VX-1137) was measured and not built.** It would have saved 6% or less. What the measure did find inside the AI door is fixed: it asked the same database question once per gathering per grant, and now asks once per call.
   - **Smaller ones:** `list_wings`' description no longer lists the tools that take a wing; listing a book's Arrivals is offered to an AI holding a book or a wing, not one holding a single note; asking a gathering for its Arrivals is answered in words, as a refusal.
3. **One paragraph that is yours to word.** `notes/mcp-invisibility-residuals.md` holds a paste-ready public paragraph saying hiding fails "in only one kind of moment: when something hidden is in the way of what the AI asked to do". Since this run that is one case short: a listing can show a note waiting at a book because of something hidden. The paragraph was left as you had it, with a line under it. (VX-1254, already waiting on you, is about the same public claim.)
4. **A wording pass over the new words:** the two new tools' descriptions and the changed ones, the Activity lines ("listed a book’s Arrivals", "listed the tags on its shared notes", and their refused forms), and the field guide's one new sentence on the Read card: "It can also see what is starred, locked or sealed, read a note's deleted comments and the names and links of its references (never a file itself), and list the tags on your shared notes and which of those notes wait at a book's Arrivals."
5. **Two tickets that need your call:** VX-1422 (undoing an AI's added take sends it to the note's tray even after you have locked it: should that undo refuse?) and a home for VX-1425 (item 1's last question; no umbrella fits it).
6. **One thing seen on the walk that you may want to look at:** a locked take looks like any other take until you open its menu, where it says "Unlock this take". Nothing is ticketed for it; say if a locked take should show a lock.
7. **Your real library's field guide** keeps the old Read card until you re-seed it (Help ▸ Restore Field Guide…), behind the safety copy.
8. **The site's public MCP guide page** does not name these reads. Its update is already ticketed (VX-1201); say if it should cover them.

## What the run did

Reads only: no operation of the app changed, and the only thing an AI's read writes is its own line in Activity. Seven tickets were its members. Five add something an AI can ask for (VX-1064, VX-1065, VX-1066, VX-146's read, VX-148); two do not (VX-1067, a tool description; VX-1137, a cost). The record, with FOR A LATER READER at its top: `notes/plans/vx-1169-execution-plan.md`.

The evidence, each line the run's own:
- **The AI door's whole test module on the final code** (`e28d93fcc`): "✔ Test run with 1020 tests in 175 suites passed after 41.679 seconds." One test is skipped and counted in that number: the measurement that only runs when asked for. Two earlier whole runs that night failed, 13 and then 32 issues, while the machine was under heavy load from other work; 44 of the 45 were time limits, and every failing test passed in another run. They are in the record as failures.
- **The app's tests, first window** (51 suites, before the review's fixes): "✔ Test run with 441 tests in 51 suites passed after 43.495 seconds."
- **The app's tests, second window** (56 suites, on the final code): "✔ Test run with 497 tests in 56 suites passed after 89.810 seconds." It is the first run of the field guide's new sentence and of every description changed late in the run.
- **The review:** two rounds by a fresh reviewer each. Round 1 found one major problem (an Arrivals reason was left out in a case where the AI could see both books), three minor and two small ones; round 2 found none major, three minor and two small. Every finding was fixed; I checked the last round's fixes line by line. The reviewers read and did not run anything. Records: `notes/plans/fixes/vx-1169-ladder-round1.md`, `notes/plans/fixes/vx-1169-ladder-round2.md`.
- **"A note taken out of an AI's reach stops showing":** a test suite takes a note away three ways (the share revoked, a wing share narrowed to a book the note is not in, the note made Private) and compares every new answer with a library where the note never existed. It passed at once for everything except the two things the review then found.
- **The walk on the Debug app** (a real AI client through the app's own door, starting from one shared note and widening, then narrowing and revoking): every line passed. With one note shared, the AI read its locked take, its link and its file by name, and its deleted comment, and nothing else. With the book added, it saw the book's star and a sealed note, and an EMPTY Arrivals while your review showed two. With a waiting note added, it saw that one row of the two, with who proposed it and why. Each share was then revoked in Settings ▸ MCP and every read asked again: each answer went back to what it was, and a note no longer shared answered exactly like a made-up id. A note marked Private dropped out of Arrivals and out of its tag's count, and came back when unticked. I checked the machine and the app's settings myself afterwards and read the answers in the walk's record. Not walked: the Arrivals reasons about another book, and a tag's name on a tagged row; every waiting note in the walk was a proposal, so those rest on tests alone.
- **The measure for VX-1137**, before and after, by the database's own counters: in the record's §10, session 3a. No timings: the machine was too busy for a time to mean anything.
- **Compiled for release:** the Swift package, once, on the final code: "Build complete! (1,020.16 sec)". The Mac app's own release compile is run by the stage holder at the merge, through the release script; no session may build the app for release by itself.
- **The merge gate:** PENDING(gate).

## Your rulings, against what shipped

The full table is the record's §12. Where what shipped is narrower than a ticket's words: "each with why it waits" is not every row (item 2); a tag of another wing worn on a block is left out of the tag list; the counting form VX-1137 asked for was not built; writing link references is not built (item 1).

`Tools/canon-size`: PENDING(canon-size).

MOBILE PARITY: nothing mobile-visible. The AI door runs only in the Mac app; the guide's new sentence reaches a phone only as synced note text after your re-seed.

## Tickets filed by this run

Tickets filed:
- [ ] VX-1423 (Medium, Bug, Backlog): in Blocks mode the tag menu offers every wing's tags, so a block can end up wearing another wing's tag (read in the code, not yet reproduced).
- [ ] VX-1425 (Medium, Improvement, Needs Lillian): a gathering's tag rule checks every tag of the wing against every note, so gatherings get slow to count in a wing with many tags.
- [ ] VX-1422 (Low, Improvement, Needs Lillian): undoing an AI's added take sends it to the note's tray even after you have locked that take.
- [ ] VX-1424 (Low, Bug, Backlog): with the open book on, an AI listing notes for a deleted wing's id gets notes that show as Home's everywhere else (read in the code).
- [ ] VX-1426 (Low, Bug, Backlog): a book's Arrivals row says another book owns a waiting note when the book it waits at is the one that owns its notes.
- [ ] VX-1427 (Low, Bug, Backlog): a sync repair treats a gathering's leftover row as a book's, so a book's row can be sent to waiting while no book holds the note (read in the code).
- [ ] VX-1428 (Low, Debt, Backlog): the AI door's list of known leaks gives a count of its test cases that is out of date, and nothing checks the number.
- [ ] VX-1432 (Low, Bug, Backlog): an AI's ask to read a note stayed on the note after a wider share already let that AI read it (seen once on the walk).
