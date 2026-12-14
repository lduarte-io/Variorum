# VX-1323 — the tag-delete build: handoff

**Status, 2026-12-14: BUILT, WALKED, REVIEWED AND GATED; THE MERGE FOLLOWS (the PR and merge SHA are in the closeout commit and in the plan's banner).** Every batch is built, walked and reviewed (five rounds, the ladder's cap, then one sanity pass). The gate ran whole with one failure, the find-bar test, which main's own code fails alone; your word covers it (item 1). The record is `notes/plans/vx-1323-execution-plan.md` (its section 7 is the ledger); every stage window as run is `notes/plans/vx-1323/stage-windows.md` (fourteen windows).

## Your checklist

1. **The gate, and your word on it.** The whole Mac ran whole and uncrashed with ONE failure: `TakesFindBoardTests.commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus(_:)`, "Known issue was not recorded" (the find bar's known-issue mark, VX-1293). Main's own code failed the same test alone, three launches of three, right after. Your word, as the coordinator relayed it from chat that morning: "tag delete can merge if the find bar test is its only failure." The run is not called green: it passed with that one named failure under your word. The coordinator asked for your word with one condition, that main's own code fails the same test alone the same day, and that condition held. The run got through because the Mac was in its good state that morning (the state in which test pages are freed; read FREED at 10:32, and the mid-run table read was 10.3 MB); VX-1363, the crash fix for the other state, is still open. The gate ran before VX-1232's merge (this branch already held VX-1232's code, and code was kept off main), and VX-1232 then merged first (PR #81), as the coordinator's order had it. If you did not mean your word to reach this far, the merge is one merge commit to revert.
2. **Nineteen calls are held for you**, each built the most defensible way and each cheap to turn. They are the plan's section 9, in order. The ones that change what the app does, not only what it says:
   - **An archived gathering whose rule can never match again goes to the Trash like a live one** (P-1323-D1), and **a lane or gathering that was already dead goes too when it names the tag you delete** (P-1323-D2).
   - **Two of your picks meet on one case** (P-1323-B2-3): a book that stops collecting and also tags its new notes with the deleted tag. R-1186-1 says the tag leaves the book's tagging list; your pick for R-1186-4 says "Nothing on the book is edited". Built: the list entry goes on every book alike, the rule is never touched, and Undo returns both.
   - **The rule editor's Save keeps a deleted tagging-list entry until you remove it yourself** (P-1323-D3); before, any Save dropped it silently. The walk confirmed it on the real app.
   - **A rule made only of exclusions ("not walk") is no longer said to keep collecting** (P-1323-D7).
   - **A stored group-by that no page is drawing still keeps its tag off Delete Unused Tags** (P-1323-L1-1); and where one is drawn, a delete clears it without the confirm saying so (VX-1370).
   - **An open book's or gathering's page now leaves for the Bookcase when its book is deleted, by any road** (P-1323-L3-1, item 18): your own doors, a tag delete in Settings with the page open behind it, an AI client's delete, a deletion that arrives by sync. It never takes your focus. On the phone the page goes back to where it was opened from (the Bookcase, Starred or the Library), and only while it is the top screen. The alternative: the page stays and says its book is in the Trash, with Put back.
   - **Two things were built here at the coordinator's routing, without your word:** VX-1335's remainder (item 12: three small fold fixes in the lines this run rewrote) and VX-1375 (the archived gathering's sentence on the Outline, which could be cut off; another effort's line, fixed here because that effort's code is frozen at its gate). Each has its own pin and commit.
   - **The order of the review changed** (item 13): five rounds ran, the ladder's cap, the first before the last batch was built.
3. **Every sentence the app now says is provisional** and listed with its place in `notes/plans/vx-1323/design.md`, section 11 (36 rows): the sweep's (1–3), the delete's confirm on the Mac and the phone and the line after it (4–16), what an AI client is told (17–23), what a leftover says and the corrected bind, spawn and collect sentences (24–36).
4. **To try with your own hands:** the run's two comments on VX-1286. The second is the one thing no session could check: on the phone, delete a gathering's tag from a note opened over that gathering's page, then go Back (VM-295). The dev store's Home wing holds the walks' own content, all named `vx1323-…`, with a tag deleted the old way on purpose, so every leftover is there to look at in the Debug app. The gathering "vx1323-longest" there shows the longest sentence the app can say; narrow the window to see it wrap.
5. **Tickets filed:** at the end of this file.

## What was built

A deleted tag takes what can never match again with it, and what is left says so.

- **Your delete** (Settings ▸ Tags, the row's trash or its context row; the phone's Manage Tags) reads what it would take beside the tag and lists it in the confirm: the lanes that go, the gatherings that go to the Trash for 30 days, the books whose new notes stop being tagged, and the books that keep their notes and stop collecting. Delete does exactly what the confirm listed and never more. A rule that still works is never edited; nothing is widened; nothing is removed when a deletion arrives by sync. One Undo Delete Tag puts all of it back while the app is open.
- **Delete Unused Tags** never offers a tag that a rule, a lane, a tagging list or a stored group-by still names, the Trash included while it could come back.
- **A leftover reads honestly.** A deleted tag reads by the name it had, "#walk (deleted)". A gathering whose rule can never match says why on its page, with Delete Gathering… beside it. A dead lane says why under its heading and on its settings row, with Remove Lane. A book that stopped says so in its settings and keeps every note. A deleted tagging-list entry stays, marked, with its own remove.
- **The promises were corrected:** binding or spawning a book no longer promises that new matches keep joining where they cannot; the collect door no longer tells you to recreate a tag.
- **No AI road deletes a tag.** An AI client reads a deleted tag's term as its own shape and may send it back only where the rule already holds it.

## What the review and the walks found

- **Review:** round 1 and round 2 found no blocker and no major (four and three minor). Round 3, a narrow round the coordinator asked for over the walk's fixes, found one major: the fix for the empty shell covered one door, and the fault was any road that deletes an open book, this run's own tag delete among them. It is fixed by state, not by door. Round 4 read that fix, the comment pass and the rest: no blocker, no major; its one finding that changed the app is that the phone's page was left standing where the Mac's now leaves, so the phone's page leaves too. Round 5, the last the ladder allows, read round 4's fixes: no blocker, no major; it found that the phone's leaving is unproven on the one road your own tag delete takes there (VM-295, yours to try), and that three other faces may cut the longest sentence (below). Every finding has a written disposition in the plan's "THE LADDER".
- **The walks** (the Debug app on the dev store): batch 3's walk passed. Batch 4's walk found two real faults that no test could see: the Outline cut the dead gathering's sentence off after sixteen characters, and Delete Gathering… from the page's own door left the page open as an empty shell. A re-walk after the fixes, with pictures, saw both sentences (the dead gathering's and the archived gathering's) whole in both voices, and three different roads that delete an open gathering each send the window to the Bookcase.
- **The three pins that measure the Outline's sentence were red on every hosted run on the new layout, and for a while proved nothing.** The page was never at fault: both walks pictured the sentence whole. Their measuring device (test-only code inside the app's debug build) lost its record. A first mend closed one way that happens and the pins stayed red; a diagnostic run then printed the exact order: the line that is leaving the page writes over the record of the line that stays, and clears it. My own first reading of the cause was wrong, and is recorded as wrong (windows 10 and 11). The device now keeps one record per line, with a pin that replays the measured order. On the gate's product the three pins passed for the first time, and on the old code they were red for being cut off.
- **Two line limits were decided by picture, on the real app, with the longest sentence the app can say** (window 12). The Outline's old limit of four lines cut that sentence at an 800-point window (round 4's finding: real; the limit is now a stated eight). List, Read ▸ Pages and Book cut it after two lines at an 880-point window (round 5's finding: real on all three; they now take the same bound). Under about a 760-point window even eight lines are not enough and the sentence is cut: that is the stated bound's edge.
- **What no ladder round read:** the measuring device's repair and the three faces' new limit came after the last round the ladder allows. They were read by one read-only sanity pass of a different agent (`notes/plans/vx-1323/sanity-pass-opus.md`: no blocker, no major, one minor, ten nits; its line: "Nothing here must change before these tests' results are relied on.") and by me line by line. It is a sanity pass, not a round. Its minor and nits are VX-1378.
- **One stale pin pair:** the first hosted Mac run after batch 4 was red on two tests that look for an exact line of code the batch had changed on purpose; both were moved without loosening them and proved by mutation.

## Evidence, in the runs' own lines

The gate ran at the tip `12f5c9e40` (main merged in, notes only). Nothing outside `notes/` changed after it.

- **Core, whole package:** "━ Test run with 4807 tests in 674 suites passed after 126.511 seconds with 15 known issues." The fifteen are the standing set (VX-1334's eight, the Castle pair's five, VX-1187's two).
- **The whole Mac, in front, one host, uncrashed:** "✘ Test run with 7150 tests in 1250 suites failed after 2908.399 seconds with 15 issues (including 14 known issues)." 7116 executed, 7111 passed, 1 failed, 4 expected failures, 34 skipped. The one failure is the find-bar test of item 1.
- **Main's own code, the same test alone, three launches:** "✘ Test run with 8 tests in 1 suite failed after 9.193 seconds with 2 issues (including 1 known issue)." and the same at 9.331 and 9.321 seconds, the same message at the same line.
- **`TagColorEscapeTests`, normal host:** "✔ Test run with 4 tests in 1 suite passed after 3.504 seconds."
- **The phone, whole:** "━ Test run with 1346 tests in 243 suites passed after 939.200 seconds with 6 known issues." 1333 executed, 1330 passed, none failed. The six are the phone suites' standing six.
- **The run's own forty Mac suite types, before the whole run:** "✔ Test run with 362 tests in 40 suites passed after 115.442 seconds."
- **Every pin was seen red on the old behaviour**, by revert or by mutation; each line is in `stage-windows.md`. The last two: the combined revert product "✘ Test run with 20 tests in 2 suites failed after 31.477 seconds with 29 issues." (every announced pin red, the control green) and the old line limit alone "✘ Test run with 11 tests in 1 suite failed after 16.521 seconds with 2 issues."
- **A last look on the gate's own app:** the longest sentence drawn whole on all four faces in both voices at an 880-point window.
- **Earlier in the run:** the Mac leg was red four times on the three sentence pins whose measuring device was at fault (windows 9 to 11); a phone run of 78 types once printed its result line and then sat for ten minutes without exiting, and was stopped by its own process id (window 6).

## Your rulings, read again against what shipped

- **R-1186-1** (a deliberate delete removes what is dead): built on both platforms. Departures, all on your list: an archived or already-dead gathering or lane goes too (D1, D2); the undo puts back a lanes value, a tagging list or a group-by only while it still reads as the delete left it (your newer edit stands).
- **R-1186-4** (a book keeps its rule and says it stopped): built; the confirm names the book only when this delete is what stops it (L1-2). "Nothing on the book is edited" does not hold for its tagging-list entry (B2-3, above). The phone has no place to say a book stopped.
- **R-1186-5** ("all", the Trash included): built, and a stored group-by counts too (L1-1).
- **R-1186-6** (a new tag is new): nothing changed in behaviour; the false "recreate it" sentence is gone.
- **R-1186-7** (the phone does what the Mac does, in shorter words): built through the shared code. The phone's confirm names the Trash's 30 days, as the confirmation rule in canon asks (round 1 overruled a shorter wording).
- **R-1186-8** (no AI road deletes a tag): MCPSpec's line, AppSpec's twin and a pin that watches the door's sources.
- **Later, kept possible:** Put back after the session (VX-238: the gatherings a delete sent to the Trash share the tags' stamp) and the view of everything that references a tag (VX-1322: `Queries.tagReferences` is the read it will use).

## MOBILE PARITY

The phone's delete now does what the Mac's does through the shared code: its confirm lists what goes in one shorter paragraph and hands the act the same plan. It names a gathering's deleted tag on its shelf row and in Book Details, and says why on the page of a gathering that can never show a note; its way out is its existing Delete Gathering. A book's or gathering's page leaves when its book is deleted while the page is the top screen (VM-295 holds the road where it is not). **What the phone still lacks:** it has no rule editor (no tagging list to read or keep, no stopped-book sentence), no lanes settings (no dead lane's sentence or Remove Lane; a laned gathering's headings do read "walk (deleted)"), no bind or spawn doors, and no Arrivals review. Until the phone has this build, a delete made on it leaves leftovers, which the Mac shows honestly. The ledger row in `notes/MobileSoul.md` is written at the merge moment.

## Canon

The contract lines are changed in place (`e42197b38`): OperationContracts (`deleteTag`, `deleteUnusedTags`, the structural-undo sentence, `setReadingOutflow`, the laned bind's chapter name), AppSpec §9 and §12, SurfaceContracts (Settings ▸ Tags, the book settings sheet, the empty states and the page's leaving when its book is deleted, Lanes in a gathering, the Bookcase row, Arrivals), MCPSpec (deleting a tag is hers alone; a deleted tag's term; `collecting`). `Tools/canon-size` at the merge moment: "132310  total (harness limit 150000, headroom 17690)".

## Done at the merge moment

Main merged in after VX-1232 (nothing outside `notes/` came with it); the dated entry in `notes/AppSpecRecord.md`; QUESTIONS #300 (the nineteen held items); the `notes/MobileSoul.md` row PL-90; the run-finals line; the PR "VX-1323: …" as a merge commit; then the closeout commit on main: the in-flight row retired, the master plan's closeout paragraph, the plan's banner CLOSED. The find-bar sighting is on VX-1293 with where its logs are kept. VX-1335, VX-1372 and VX-1375 close with the run. Nothing is planned next by this run: VX-1367 holds its residuals, and Put back after the session (VX-238) and the view of what references a tag (VX-1322) stay yours to schedule.

## Tickets filed

- [ ] VM-295 (Medium, Bug, Todo): a gathering's page on the phone may stay, empty, after a tag delete made from a note opened over it; the phone's Read flow stands over a deleted book until Back. Yours to try (VX-1286).
- [ ] VX-1367 (Low, Umbrella, Todo): VX-1323 residuals: what the tag-delete build found and left.
- [ ] VX-1368 (Low, Bug, Backlog): deleting a tag on one device while sync folds that tag elsewhere removes lanes and a gathering for a tag that lives on.
- [ ] VX-1369 (Low, Improvement, Backlog): over the AI door, a book's tagging list leaves a deleted tag's entry out, and a client that sends the list back drops it.
- [ ] VX-1370 (Low, Improvement, Backlog): deleting a tag clears a stored group-by, and the confirm says nothing about it.
- [ ] VX-1371 (Low, Bug, Backlog): Book Settings reads a book's rule names once: a tag deleted while the sheet is open shows only when it reopens.
- [ ] VX-1372 (Low, Bug, Backlog): a book deleted from its Starred row while open, or open in a second window, leaves its page as an empty shell. Answered by round 3's fix (the page leaves by any road); it closes with the merge.
- [ ] VX-1373 (Low, Debt, Backlog): lane helpers and tag reads left without a caller after the build.
- [ ] VX-1374 (Low, Debt, Backlog, under VX-1300): a comment in the migrations file still says a deleted tag's term displays "(deleted tag)".
- [ ] VX-1378 (Low, Debt, Backlog): the longest-sentence pins should check their own premise; small comment corrections beside them (the sanity pass's findings).
- [ ] VX-1377 (Low, Improvement, Backlog): on Read ▸ Pages and Book, a leftover gathering's sentence runs edge to edge of the pane, with no margin.
- [ ] VX-1375 (Low, Bug, In Progress): on a gathering's Outline, the archived gathering's sentence is cut off after a few words. Fixed on this branch; it closes with the merge.
