# VX-1169 handoff — what an AI client can ask for (2026-12-25)

**State: merged on 2026-12-24 (PR #93). It reaches your Macs with the next release; 1.7 does not have it.** This page is all you need. What is under the line is detail for later.

**What is new.** An AI client you share with can now ask for things it could only guess at before:
- which notes and books are starred, which takes are locked, which notes are sealed;
- the links and files you keep beside a note, by name and address, never the file itself;
- a note's deleted comments;
- which notes wait at a book's Arrivals, since when, and usually why;
- which tags the notes you shared with it wear.

It only reads. Nothing here lets an AI change anything new.

**Where you will see it, after the next release.** New lines in Settings ▸ MCP ▸ Activity ("listed a book’s Arrivals", "listed the tags on its shared notes"), and one new sentence on the Read card in the field guide, once you re-seed it with Help ▸ Restore Field Guide….

**What was tried on the running test app.** Two walks, on December 24 and 25, with test clients through the app's own AI door. Every step answered as it should. When a share was taken back, what the client could see went away with it. In the second walk a real assistant that held only a book, while a note waited there, said: "Nothing that I can see is waiting" and "The list only covers notes shared with me, so there could be others waiting that I can't read."

**What you are asked.** The first two before the next release; the rest whenever you like. All are on your questions pages with examples.
1. **May one AI see that another AI is why a note waits at Arrivals?** Built so that it can: the other AI's name and, for a proposal, the reason it gave. I'd keep it. The catch: a reason is the other AI's own words, and could name something this one was never shown.
2. **A Read share you already gave now also covers a note's deleted comments and its references. Is that what you want, or should it need a fresh yes?** The share sheet does not say it yet. If it stays, the sheet and the release notes should.
3. **Should an AI also add, remove and reorder a link beside a note (VX-146)?** You ruled on November 24 that it should exist. I'd put it in the next AI-door run.
4. **Should AI clients and the share sheet list your wings in your order (VX-1347)?** Today both put Home first. I'd say yes.
5. **Gatherings get slow to count in a wing with many tags (VX-1425).** A small change looks like a large saving. I'd give it a short run of its own.

---

# Detail, for later sessions

*Written at the merge (2026-12-24); what the second walk changed is corrected in place (2026-12-25). The umbrella ticket VX-1169 stays open for VX-146's write half and for VX-1433.*

## The longer list

1. **Four questions, also on your questions page** (`notes/plans/vx-1169-execution-plan.md` §11):
   - **Should an AI also add, remove and reorder a link beside a note?** On Nov 24 you widened the references ticket to cover that. This run was accepted as reads, so only the reading is built and the ticket (VX-146) stays open. The run is merged without it; I'd put it in the next AI-door run.
   - **Riders.** Wings in your order for AI clients and for the share sheet's wing list (VX-1347 with VX-1356), and four sentences in the AI door's spec and comments that disagree (VX-1301). I'd add only the wing order.
   - **What one AI sees of another AI at a book's Arrivals.** When an AI lists a book's Arrivals, a row can name the AI whose act made the note wait, also when a different AI is asking: the AI that proposed the note (with the reason it gave), and also the AI that tagged or starred it, or that changed the book's rule. A proposal's reason is the first AI's own words and could mention something the second was never shown, as a comment can. Built to show all of it, as your own row does; one small change makes a client see only its own. I first asked you this about proposals only; the independent read caught that it is wider.
   - **Gatherings get slow to count in a wing with many tags** (VX-1425). Found while measuring something smaller: to decide which notes a tag rule gathers, the app checks every tag in the wing against every note. Your Bookcase's gathering counts use the same code. A trial of a one-line change gave the same notes for a third to a thirty-seventh of the work. I'd fix it in its own short run.
2. **What an independent read asked for before the next release (VX-1433).** A fresh reader who built none of this checked the run against what you accepted. It found that the outcome holds in part, and that the merge may go ahead once the merge gate is green. Five things are to be settled before the next release; none is settled by me:
   - **The question above about one AI seeing another**, asked as widely as it is built. Yours to answer.
   - **A Read share you already gave now covers more.** An AI holding Read on a note can now ask for that note's deleted comments and the names and links of its references. The share sheet's Read sentence does not say so. Whether that follows from the share or needs a fresh yes was put to you on 2026-12-24 and is yours to answer before the release; if it follows, the sheet and the release notes should say what Read now includes.
   - **The door's list of known leaks** said no answer carries a hidden thing's title. One AI's own words can; the list now says so (its item 8).
   - **An AI holding only a book** gets an empty Arrivals list for it, with a count of 0, and may tell you nothing is waiting when a note is. Tried on December 25: a real assistant holding only the book, while one note waited, said it saw nothing waiting and that notes not shared with it could be. So the answer's fixed sentence did its work that time. It was one run of one model, with only the door's tools; whether that settles the point is the reader's to say.
   - **Only proposals were walked.** Walked on December 25, both kinds: a note waiting because another client tagged it, and one waiting because another book holds it. The reason was given while that other book was shared, was gone when its share was taken back, and came back the same when it was shared again. Once a note had lost its tag, the reason no longer named the tag.
3. **Calls made for you while building**, each built to the option named, with its alternative in the record's §5. The ones that matter most:
   - **An Arrivals row does not always say why.** It says nothing when the reason is about a book the AI cannot see, when the reason is one this version of the app does not know, and it leaves out a tag's name once the note has lost that tag and the book's rule no longer names it. What that silence can still tell an AI is written in the door's list of known leaks (item 3).
   - **Sharing a book by itself does not show an AI the notes waiting at its Arrivals**, because a waiting note is not in the book yet. The AI sees a waiting note only when that note or its wing is shared with it.
   - **The list of tags** counts a tag on a note only when the tag belongs to the same wing as the note; counts archived notes the AI can read; and counts notes wearing exactly that tag, not the tags under it.
   - **A link whose address is a file on your Mac** is listed by name without its address. An AI gets at most 200 references in one read.
   - **The cheaper counting form one ticket asked for (VX-1137) was measured and not built.** It would have saved 6% or less. What the measure did find inside the AI door is fixed: it asked the same database question once per gathering per grant, and now asks once per call.
   - **Smaller ones:** `list_wings`' description no longer lists the tools that take a wing; listing a book's Arrivals is offered to an AI holding a book or a wing, not one holding a single note; asking a gathering for its Arrivals is answered in words, as a refusal.
4. **One paragraph that is yours to word.** `notes/mcp-invisibility-residuals.md` holds a paste-ready public paragraph saying hiding fails "in only one kind of moment: when something hidden is in the way of what the AI asked to do". Since this run that is one case short: a listing can show a note waiting at a book because of something hidden. The paragraph was left as you had it, with a line under it. The same list now also says, as its item 8, that one AI's own words (a proposal's reason, a comment, a take) are shown as written to any AI that can read where they sit. (VX-1254, already waiting on you, is about the same public claim.)
5. **A wording pass over the new words:** the two new tools' descriptions and the changed ones, the Activity lines ("listed a book’s Arrivals", "listed the tags on its shared notes", and their refused forms), and the field guide's one new sentence on the Read card: "It can also see what is starred, locked or sealed, read a note's deleted comments and the names and links of its references (never a file itself), and list the tags on your shared notes and which of those notes wait at a book's Arrivals."
6. **Two tickets that need your call:** VX-1422 (undoing an AI's added take sends it to the note's tray even after you have locked it: should that undo refuse?) and a home for VX-1425 (item 1's last question; no umbrella fits it).
7. **One thing seen on the walk that you may want to look at:** a locked take looks like any other take until you open its menu, where it says "Unlock this take". Nothing is ticketed for it; say if a locked take should show a lock.
8. **Your real library's field guide** keeps the old Read card until you re-seed it (Help ▸ Restore Field Guide…), behind the safety copy.
9. **The site's public MCP guide page** does not name these reads. Its update is already ticketed (VX-1201); say if it should cover them.

## What the run did

Reads only: no operation of the app changed, and the only thing an AI's read writes is its own line in Activity. Seven tickets were its members. Five add something an AI can ask for (VX-1064, VX-1065, VX-1066, VX-146's read, VX-148); two do not (VX-1067, a tool description; VX-1137, a cost). The record, with FOR A LATER READER at its top: `notes/plans/vx-1169-execution-plan.md`.

The evidence, each line the run's own:
- **The AI door's whole test module on the final code** (`e28d93fcc`): "✔ Test run with 1020 tests in 175 suites passed after 41.679 seconds." One test is skipped and counted in that number: the measurement that only runs when asked for. Two earlier whole runs that night failed, 13 and then 32 issues, while the machine was under heavy load from other work; 44 of the 45 were time limits, and every failing test passed in another run. They are in the record as failures.
- **The app's tests, first window** (51 suites, before the review's fixes): "✔ Test run with 441 tests in 51 suites passed after 43.495 seconds."
- **The app's tests, second window** (56 suites, on the final code): "✔ Test run with 497 tests in 56 suites passed after 89.810 seconds." It is the first run of the field guide's new sentence and of every description changed late in the run.
- **The review:** two rounds by a fresh reviewer each. Round 1 found one major problem (an Arrivals reason was left out in a case where the AI could see both books), three minor and two small ones; round 2 found none major, three minor and two small. Every finding was fixed; I checked the last round's fixes line by line. The reviewers read and did not run anything. Records: `notes/plans/fixes/vx-1169-ladder-round1.md`, `notes/plans/fixes/vx-1169-ladder-round2.md`.
- **"A note taken out of an AI's reach stops showing":** a test suite takes a note away three ways (the share revoked, a wing share narrowed to a book the note is not in, the note made Private) and compares every new answer with a library where the note never existed. It passed at once for everything except the two things the review then found.
- **The walk on the Debug app** (a real AI client through the app's own door, starting from one shared note and widening, then narrowing and revoking): every line passed. With one note shared, the AI read its locked take, its link and its file by name, and its deleted comment, and nothing else. With the book added, it saw the book's star and a sealed note, and an EMPTY Arrivals while your review showed two. With a waiting note added, it saw that one row of the two, with who proposed it and why. Each share was then revoked in Settings ▸ MCP and every read asked again: each answer went back to what it was, and a note no longer shared answered exactly like a made-up id. A note marked Private dropped out of Arrivals and out of its tag's count, and came back when unticked. I checked the machine and the app's settings myself afterwards and read the answers in the walk's record. Not walked: the Arrivals reasons about another book, and a tag's name on a tagged row; every waiting note in the walk was a proposal, so the first walk left those to the tests; the second walk (item 2) showed both.
- **The measure for VX-1137**, before and after, by the database's own counters: in the record's §10, session 3a. No timings: the machine was too busy for a time to mean anything.
- **The whole core package on the final code**, once: "━ Test run with 4819 tests in 677 suites passed after 271.759 seconds with 15 known issues." The fifteen are marks those suites carry themselves, in sync tests this branch does not touch. In the same run the AI door's module: "✔ Test run with 1020 tests in 175 suites passed after 40.888 seconds."
- **Compiled for release:** the Swift package, once, on the final code: "Build complete! (1,020.16 sec)". The Mac app, by the archive step alone and unsigned, in a window the stage holder placed: "** ARCHIVE SUCCEEDED **". The phone's test build: "** TEST BUILD SUCCEEDED **".
- **An independent read of the run** by a fresh reader who built none of it: it holds in part, and the merge may go ahead once the merge gate is green. What it asked for is item 2.
- **The merge gate:** the whole Mac suite, 7,227 tests, in four parts with the test app in front. **The first run failed by one test and I do not call it green:** 42 seconds into the last part the Mac's Phone app came in front of the test app for five seconds (the gate's record names the app, not why it came forward), and the test that checks the app stayed in front failed ("✘ Test run with 1816 tests in 300 suites failed after 704.600 seconds with 3 issues (including 1 known issue)."). No other test failed. That part was run again, which is the gate tool's own remedy for a part whose app lost the front: "━ Test run with 1816 tests in 300 suites passed after 706.248 seconds with 1 known issue.", and "verdict: held the front". The tool's reading of all four parts together: "IN 4 PARTS, tree 1b91b720c (clean): 7227 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7193 of at least 7193 (1806 + 1791 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0) — part 4 was run again: part-4.aside-1 lost the front". The other three parts: "━ Test run with 1808 tests in 326 suites passed after 583.724 seconds with 9 known issues.", "━ Test run with 1813 tests in 294 suites passed after 815.450 seconds with 6 known issues." and "✔ Test run with 1805 tests in 353 suites passed after 745.178 seconds." One test cannot run while the app is held in front, so it ran afterwards in an ordinary test app: "✔ Test run with 4 tests in 1 suite passed after 3.627 seconds." (executed 4, passed 4, skipped 0; that test by name: passed). While the Phone app can come forward on the Pro during a gate, this can happen again; the stage holder is raising it with you.

## Your rulings, against what shipped

The full table is the record's §12. Where what shipped is narrower than a ticket's words: "each with why it waits" is not every row (item 3); a tag of another wing worn on a block is left out of the tag list; the counting form VX-1137 asked for was not built; writing link references is not built (item 1).

`Tools/canon-size`: "132649  total (harness limit 150000, headroom 17351)", unchanged by this run, which touches no file it counts.

MOBILE PARITY: nothing mobile-visible. The AI door runs only in the Mac app; the guide's new sentence reaches a phone only as synced note text after your re-seed.

## Tickets filed by this run

Tickets filed:
- [ ] VX-1423 (Medium, Bug, Backlog): in Blocks mode the tag menu offers every wing's tags, so a block can end up wearing another wing's tag (read in the code, not yet reproduced).
- [ ] VX-1425 (Medium, Improvement, Needs Lillian): a gathering's tag rule checks every tag of the wing against every note, so gatherings get slow to count in a wing with many tags.
- [ ] VX-1433 (Medium, Improvement, Todo): what the independent read asked for before the next release: naming another AI at Arrivals, the leak list's line on an AI's own words, what a Read share says it covers, the empty Arrivals answer's words, a second short walk.
- [ ] VX-1422 (Low, Improvement, Needs Lillian): undoing an AI's added take sends it to the note's tray even after you have locked that take.
- [ ] VX-1424 (Low, Bug, Backlog): with the open book on, an AI listing notes for a deleted wing's id gets notes that show as Home's everywhere else (read in the code).
- [ ] VX-1426 (Low, Bug, Backlog): a book's Arrivals row says another book owns a waiting note when the book it waits at is the one that owns its notes.
- [ ] VX-1427 (Low, Bug, Backlog): a sync repair treats a gathering's leftover row as a book's, so a book's row can be sent to waiting while no book holds the note (read in the code).
- [ ] VX-1428 (Low, Debt, Backlog): the AI door's list of known leaks gives a count of its test cases that is out of date, and nothing checks the number.
- [ ] VX-1432 (Low, Bug, Backlog): an AI's ask to read a note stayed on the note after a wider share already let that AI read it (seen once on the walk).
