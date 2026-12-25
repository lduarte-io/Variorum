# VX-1361 handoff — the drags and doors the drag sweep wrote down (2026-12-25)

**State:** built, reviewed and walked, with main merged in; ⟨the gate's verdict, the product read in one sentence, and the merge: its day, PR and commit⟩. The record is `notes/plans/fixes/vx-1361-drags-and-doors.md`, FOR A LATER READER at its top.

**What "fixed" does not cover, first.**
- **One place can still put a code into your writing:** the reorder grips in Lenses and Compare still carry plain text, so a grip dragged into a note's text, onto the sidebar or onto a Snippets group leaves its code there (VX-1354). It was offered as a rider and not added.
- **Raw errors:** this run made the faces the ticket named say a sentence. Elsewhere in the Mac app an error's internal name can still show (VX-1434; a test now lists every such place, so no new one can appear).
- **A drag repeated right after a cancelled one,** in Settings ▸ Wings, the reorder lists of Book Settings, a book's page and the Book Panel, lands where you drop it but shows no landing line (VX-1468; read in the code, not yet seen). The grips in Lenses and Compare were on that list too, and showed their line when walked. On the surfaces this run built, it is mended.
- **VX-1339 is not fixed** (the last line of this page).

## Your checklist

1. **Your own check before the next release** (your answer of 2026-12-24: "I'll do this before release, we shouldn't gate merging on it I don't think."). In the Debug app: drag a row of the sidebar's Open list down one, up one, and under the last row; a thin line should show where it will land, and the row land there. If the sidebar's AI section shows rows: one of them down and up. Since you answered, a walk drove the Open list's rows on the final build: down, up, under the last row, and again after a cancelled drag. The line showed and the row landed each time. The AI section's rows could NOT be walked (the test library shows none); their tests stand for them.
2. **Three questions are still open; each is built to the default I recommended** (your questions page; `notes/QUESTIONS.md` ⟨#NNN⟩): what ⏎ does in the quick entry when only tags are typed (built: it keeps what you typed and says why nothing was filed); what a file dropped on a book's row does (built: what it does anywhere on the Bookcase, a loose note in the Pool); how far "no raw error" goes (built: the named places; the rest is VX-1434).
3. **Provisional calls you may overrule,** the ones you will meet (every one is in the same bundle, each with its other form):
   - On Snippets, "Added to ‹group›." goes by itself after about six seconds, and at once if you undo the drop; a line that also names something skipped goes with it; a refusal alone stays until your next act there; a card's own sentence goes at the page's next act.
   - The sentence under the quick-entry box stays until your next ⏎ there, also after you clear the box by hand.
   - "Imported 1 note." after a drop on the sidebar speaks on the app's ordinary message line and fades; on a page with no such line, the quiet setting shows nothing for a drop that worked.
   - Over the sidebar a picture or a folder shows no light but can still be dropped, and is then refused by name.
4. **Found beside the run, on the app you have, not built here (VX-1472):** with two notes side by side, after you open Find and close it with Esc, typing goes nowhere until you click in the note. The released 1.7 code does the same by the same steps. The split-view run has taken the fix. Until then: in a split, after closing Find, click in the note before typing.
5. **The drag beside a split's divider:** walked on this run's final build and right. The same three steps on the build that holds both this run and the split-view run are owed by name by that run before its own merge; it does not merge in this wave.
6. **Tickets this run filed** are listed at the foot, by priority. None needs your call before a release but the three questions above.

## What the run did

- **Nine members fixed.** A dragged row no longer carries text an app can type (VX-1336). The sidebar lights where a drop will act, says what it did, and its receipt fades (VX-1337, VX-1338). The Bookcase's and Snippets' drops light where they act and say what they did (VX-1357, VX-1358). A block's grip is dark at its own place, and a Canvas card rides its drag (VX-1391, VX-1359). The named faces say a sentence where they said an error's name (VX-1362), and the quick entry keeps a tags-only capture and says why (VX-1348).
- **What the walks found in the run's own work, and what was done.** Walk 1: on Snippets the line stood after an undo: fixed. Walk 2: a book's row lit for a note it already held when the same row was dragged again. Its cause was general (the system may not ask again what a row's drag carries when the same row is dragged a second time), and it also sat under this run's own earlier fix for the sidebar, where a repeated drag would have found no place to land. Mended for every surface this run built, the same night, and seen working in the running app: walk 3a for the sidebar, walk 4 for the Bookcase.
- **Reviews.** Four cold rounds. The first found one major fault (a file dropped on a row of the Open list was swallowed): fixed. The other three found no blocker and no major. The third read the tree at `413b3da61`; only the fourth read the fixes written after it; the last comment changes were read by no reviewer, only by the orchestrator and by the comment-only check ("comment-only: YES — 16 changed Swift file(s), each identical with comments stripped").
- **Evidence, each by the run's own line.** On the final compiled code (`f59e7d79b`, build 17576): "✔ Test run with 69 tests in 7 suites passed after 59.445 seconds.", "✔ Test run with 234 tests in 36 suites passed after 161.541 seconds.", "✔ Test run with 704 tests in 115 suites passed after 210.675 seconds." (702 executed; 2 skip by their own setting). The late fixes on their old code: "✘ Test run with 93 tests in 9 suites failed after 127.185 seconds with 38 issues.", exactly the 13 tests predicted. The merge gate, with main merged in (`533a5e92b`): the whole core package, "━ Test run with 4885 tests in 685 suites passed after 145.466 seconds with 123 known issues." (the MCP tests beside it, "✔ Test run with 1020 tests in 175 suites passed after 30.440 seconds."; `PurgeSweepTeardownTests`, skipped in that run, alone, "✔ Test run with 4 tests in 1 suite passed after 3.700 seconds."; the counts and the 123 known issues are main's own, this run changes no core file); the whole Mac target with the test app in front, in four parts: "IN 4 PARTS, tree 232ce1087 (clean): 7309 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7275 of at least 7275 (1827 + 1810 + 1828 + 1825 - 15), skipped 34, expected failures 6, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0)" (each part "verdict: held the front", none run again: "━ Test run with 1829 tests in 329 suites passed after 640.600 seconds with 9 known issues." · "━ Test run with 1832 tests in 296 suites passed after 815.861 seconds with 6 known issues." · "✔ Test run with 1832 tests in 351 suites passed after 791.916 seconds." · "━ Test run with 1831 tests in 306 suites passed after 713.688 seconds with 1 known issue."; the skipped 34, the 6 expected failures and the 16 known issues are main's own numbers at its last gate, so this run adds no skip and no known-issue mark, and there is no flake to name); the one suite the in-front road skips a test of, `TagColorEscapeTests`, in a normal host on the same tree and products: "✔ Test run with 4 tests in 1 suite passed after 3.805 seconds."; the Release archive step alone, unsigned, by the stage coordinator's script on the same tip (11:40:07 to 11:47:28): "** ARCHIVE SUCCEEDED **", 0 error lines, its output unregistered and deleted.
- **Walks.** Walk 1 (the sidebar, files on the Bookcase, Snippets), walk 2 (the Bookcase's drags), walk 3a (the sidebar's repeated drag, Snippets' line, Write's grips, the Canvas, the quick entry, the divider row), a control of the divider row on the released code, walk 4 (the Bookcase's repeated drags), walk 3b (the rest of the grips, the Canvas and the quick entry). The last three ran on the final build, and every row of this run's work they drove was as built. Not walked: the AI section's two rows.
- **Canon.** `notes/SurfaceContracts.md` changed in place; `notes/TEXTKIT2_NOTES.md` gained one entry (the system's drag behaviours this run leans on, each as far as it was measured; two are tagged macOS 27.0, where they were traced; the walks saw one of them hold on 27.0.1); `notes/AppSpec.md` did not change. `Tools/canon-size`: ⟨its line at the merge⟩. **Mobile parity:** nothing mobile-visible.

## Said plainly: what went wrong on the way

- A builder ran a debugger, which made macOS raise a password prompt on the Pro over another effort's walk (2026-12-24, 00:01). Nobody typed into it; it was cancelled; no session runs a debugger since.
- A test leg of mine crashed the test host three times and left a crash dialog on the shared screen (2026-12-24, 06:32): two new tests read past the end of a list. Mended in the tests.
- A stage claim of mine ran out under a running test leg (2026-12-24, 11:49). Since then my runners renew in time.
- A walk driver ran the pointer tool's version flag outside a claim; it posts no event. And two walks' first and last stills caught Desktop icons and part of a terminal window; they were cropped or deleted unopened, were local only, and stills are now taken only of the app's own windows.
- In one pushed commit I wrote a sentence from a planning file as your words. The next commit says it in the record's own words; the history is left as it is unless you ask for a rewrite.

## Tickets filed

Tickets filed:
- [ ] VX-1434 (Medium, Bug, Backlog): No raw error on a Mac face, the remainder beyond the places this run closed.
- [ ] VX-1453 (Medium, Bug, Backlog): Write: a block's grip can lose its drag when the page is scrolled, and the landing line then stays.
- [ ] VX-1456 (Medium, Bug, Backlog): Snippets: the entry box empties before the snippet is made, so a refusal loses what was typed.
- [ ] VX-1457 (Medium, Bug, Backlog): Exporting a note or a book from its row says nothing, whether it worked or failed.
- [ ] VX-1468 (Medium, Bug, Backlog): A drag repeated after a cancelled one shows no landing line on older surfaces (six named; two of them showed it when walked).
- [ ] VX-1472 (Medium, Bug, Backlog): Two notes side by side: after Find is closed with Esc, typing goes nowhere until you click in the note.
- [ ] VX-1452 (Low, Umbrella, Todo): VX-1361 residuals — what the drags and doors run found and left.
- [ ] VX-1454 (Low, Improvement, Backlog): Esc does not cancel the drag of a block's grip in Write, or of a card on the Canvas.
- [ ] VX-1455 (Low, Bug, Backlog): Lenses and Compare: a sealed note's grip lights a landing line where the drop is refused.
- [ ] VX-1458 (Low, Bug, Backlog): A Snippets group opened in the editor offers note-only acts it refuses.
- [ ] VX-1459 (Low, Improvement, Backlog): The Bookcase: a shelf cannot be dragged to the end of the strip.
- [ ] VX-1460 (Low, Bug, Backlog): The tag sheets: after a refused change the box still shows the old state.
- [ ] VX-1461 (Low, Bug, Backlog): The test runner's checker reads a test's argument as a skipped test.
- [ ] VX-1462 (Low, Debt, Backlog): The operations layer should take its random source when its session is made.
- [ ] VX-1463 (Low, Debt, Backlog): Comments that are no longer true about driving a drop in a hosted test.
- [ ] VX-1464 (Low, Bug, Backlog): Snippets: after ⌥⌘Z the page still says a snippet was moved, deleted or archived.
- [ ] VX-1465 (Low, Bug, Backlog): Snippets: a card's menu says "Delete Scrap" and "Archive Scrap".
- [ ] VX-1466 (Low, Bug, Backlog): Snippets: an empty group made in another window does not show until something else changes.
- [ ] VX-1467 (Low, Bug, Backlog): The Bookcase: a click on the word "Unshelved" folds the group and may not unfold it again.
- [ ] VX-1475 (Low, Bug, Backlog): Three small things the last walks saw: a refusal line across a book page's side column, an old status sentence kept for VoiceOver, the quick note's File It not greyed.

## For a later session

- The record's FOR A LATER READER is the page to read; this handoff adds nothing a later session needs beyond it.
- Not built, on the board, each named above or in the record: VX-1354, VX-1404, VX-1408 and VX-38 (the riders that were not added), VX-1434, VX-1468, the residual umbrella VX-1452.
- The walk kits and their stills were the run's working evidence and are removed after the merge; the record's walk sections are the evidence of record.

**Nine of the ten members are fixed, and VX-1339 is handed over unfixed (VX-1401):** while a drag hovers over another window, that window can redraw its note as an empty Untitled page. The drag is not the cause; the window's note page is taken down and rebuilt when the window stops being, or becomes, the one in front. No patch was built; the trace and the captures went to VX-1401.
