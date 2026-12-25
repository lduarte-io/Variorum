# VX-1397 — the orchestrator's handoff (a role handoff inside a still-open run)

*Final form, 2026-12-24 at 20:45, written by the first orchestrator at a clean seam: nothing of the run is running, the tree is clean and pushed. Line ranges are those of `notes/plans/fixes/vx-1397-split-holds-still.md` ("the record") and `notes/plans/fixes/vx-1397-orchestrator-look.md` ("the look file") at commit `fbf621464`. Everything here is to be VERIFIED from the repo and the Mac, never trusted.*

## What the successor reads, in this order

1. **The record, lines 6–22: FOR A LATER READER.** The run in one page.
2. **This file, whole.**
3. **The record, by section** (what the next two pieces open):
   - lines 34–60: her words, the requirements she approved, what done means;
   - lines 131–156: the cast and required reading, the checkpoint rules, the environment traps (carried into every brief);
   - lines 169–183: the ledger (every row owned);
   - lines 252–264: the merge road; the tickets this run has filed;
   - lines 302–323: batch V1435's brief (what its acceptance needs);
   - lines 325–357: **batch U1b's brief (FINAL) — the next batch to start;**
   - lines 359–367: sitting records (her ruling R-1397-1);
   - lines 786–818: U1a's sweep table and its "Observed and left alone" line; lines 834–897: the table of what can stand over a note's page;
   - lines 899–1100: batch V1435's record (its LIVE STATUS, the leg table, the mechanism, the gate as brought, what the closeout owes);
   - lines 1102–1182: the three rulings of the architect (the build shape and its P3 reading; what stands over a waiting page; V1435's gate);
   - lines 1184–1207: the orchestrator's LIVE STATUS, to its last line.
   Not needed to start: batch 0's record (lines 373–673) and U1a's brief and narrative (lines 266–300, 675–785), except where a question sends you there.
4. **The look file:** section 12 with its addition (lines 199–217: the predictions for the legs still owed), sections 13–15 (lines 219–263: what V1435's turns and the walk showed), section 11 (lines 176–197: U1a's acceptance and its remainders).
5. The rest of the preflight whole, as the phase skill says (CLAUDE.md and its loaded canon, `notes/TEXTKIT2_NOTES.md` in full, `notes/SurfaceContracts.md`'s sections "The app", "The Library" and "The note", `notes/SessionResiliencyProtocol.md`); `notes/QUESTIONS.md` by search.

## The role

Architect and orchestrator of the run VX-1397 (members VX-582, VX-328, VX-1435) in the wave's lineup. Fable orchestrates; Opus implements (`opus-implementer`) and cold-reviews (`opus-reviewer`), one at a time, a fresh one per batch and per ladder round. The orchestrator never implements; it MAY run stage turns from set-aside products itself and write records. The stage holder is the session `dec23-stage` (every `xcodebuild test`, app launch, walk and merge goes through it; claim name `vx-1397`); the wave coordinator is the session "Variorum 2.0 wave coordination". The wave's accepted file (its path is in the memory note `vx-1397-run-state.md`) is the permission; it is never quoted in this repo. Questions for her: plain chat in the tab, and this tab's file in the wave folder's `questions/`; never a dialog.

## The successor's first acts

1. Announce to the stage holder and the coordinator in one line each: you replace L-split, same claim name, same scope. The first orchestrator's stage turn for legs 2b and 3 (about 22:20 on 2026-12-24) passes to you: say READY for it yourself, with the tip.
2. **Batch V1435's two owed legs**, from the repo root, with the batch's own runner (its head holds these lines whole; `V=$PWD/App/Variorum/DerivedData/vx1397-v1435-variants`, and the two halves of `notes/plans/vx-1397/v1435-suites.txt` are the timed types and the rest):
   - leg 2b: `PRODUCTS=$V/new-2 QUIET=180 CEILING=2400 zsh notes/plans/vx-1397/v1435-run.zsh.txt new-rest 930 "the fix, the rest" <the 160 types of the list's second half>` — expected ALL GREEN, the batch's three suites among them (`SideColumnRestsTests`, `PagedReadBesideANoteTests`, `SplitPaneLivenessTests` with its in-split pages case enabled); about 21 minutes; may run beside builds;
   - leg 3: `PRODUCTS=$V/new-2 QUIET=180 CEILING=900 zsh notes/plans/vx-1397/v1435-run.zsh.txt new-overdraw 3 "red for U3" SplitPaneOverdrawTests SplitBookTests` — expected RED as today, to batch 0's numbers; about 8 minutes.
   Evidence lands in `notes/plans/vx-1397-screens/runs/v1435/<label>` (local). Read: the run's own line, the close's "verdict: held the front", types named against suites executed (the runner adds two suites; `CommentPanelHostSuites` runs as three), restarts, crash reports by time; each result against the look file's section 12. `new-2` is the fix with the mended pins (app hash `a2b27c898da4a92c`, built from `5b75c6157`); check the folder still exists before asking for the turn — if it is gone, a fresh implementer rebuilds it from the record.
3. **A short look at what no pin holds** (a stage turn, the fix's Debug app in `new-2`): a column dragged by its line in a note, a note's side panel opened and dragged, the columns sliding in and out. Then ACCEPT batch V1435 in the look file and the ledger, and tell the stage holder which set-aside folders may go (`vx1397-u1a-variants`, `vx1397-v1435-variants`, after every leg is read).
4. Merge `origin/main` into the branch (a merge commit; it moved to `6ad788f43` and has no code file in common) — only after the legs.
5. **Start U1b** with a fresh `opus-implementer`, briefed by the record's section alone (lines 325–357 at `fbf621464`; re-find it by its heading).

## State to verify

- The branch `vx-1397-split-holds-still`, worktree `~/dev/variorum-vx-1397`, clean and equal to origin at the handoff.
- No process of this run running; no Variorum instance of its own; the stage not held by `vx-1397`.
- Products (local, ignored): `App/Variorum/DerivedData/vx1397` (the working build folder), `vx1397-v1435-variants/{old,new,old-2,new-2}`, `vx1397-u1a-variants/{clean,v1,v2,v3}` (no longer owed a turn).
- The first orchestrator's two implementers (U1a's, V1435's) belong to its session and CANNOT be resumed by a successor. A red in leg 2b or 3 goes to a fresh implementer briefed from batch V1435's record and the evidence folder.

## Open with her (all on her page; none holds the run)

- A surface too wide for its pane: going ahead PROVISIONALLY on "cut at the pane's edge and say so; the divider stops at what each pane needs". It shapes U3.
- Windows and the quick note (VX-1401): not in this run, PROVISIONAL; the drags run holds VX-1339's two fixes on her answer.
- A drag from one note into the note beside it: stays refused, PROVISIONAL; a ticket is owed at the closeout.
- Told to her as calls made for her: the P3 reading (the typing-cost measurement on a quiet Mac is owed before U1b closes); the active pane's sign; a click and a right press in the waiting pane; that a side column is now narrower than before where its row is too wide for its room.
- The caution that stands until 1.8: with two things side by side, nobody presses "pages" in a note's Read, nor opens a book's Read ▸ Pages with its navigator widened — on her app and on any build without the fix.

## Machinery lessons of this run (each paid for)

- **The stage is a queue with a holder.** REQUEST early; READY as its own message with the tip, the type counts and the predictions pushed first; the GO is an exact claim line with a deadline; RELEASE at once when the screen is no longer needed, then each part's own result line, types named against suites executed, the front-hold verdict, restarts, crash reports by time, every result against the prediction and everything that went the other way named. A part that does not close "verdict: held the front" is red by name. Timed suites need a quiet Mac: say so.
- **Builds:** `nice -n 10 xcodebuild … -jobs 4` (never `taskpolicy -b`: it kept builds on the slow cores, forty minutes for a two-minute build); count running builds first and start at two or fewer; "the build stands" to the stage holder when the last one is done; a hold is relayed to the implementer at once and a held build is stopped by its PID.
- **Never a Release build of the Mac app.** The Release check before the merge is the release script's archive step, placed by the stage holder. A name that exists only under `#if DEBUG` is never used outside it.
- **A run that may freeze** goes through `Tools/hosted-run` WITH a watcher that sends TERM to the runner it started (the runner never stops a host that prints no verdict), and its READY says EXPECTS A FREEZE, the longest a core may spin, and how the host ends. A pin that can hang a merge gate does not go into main: with the bug present it must turn red by name and let the host reach its close line alone.
- **A pin's own code can kill or hang a host** (an array read after a wait that failed; a clean-up that restarts the loop it just ended): require what is read after a wait; order the clean-up; show it on the old code.
- **`-only-testing` takes file-scope TYPE names:** a file name or a nested type runs nothing, silently. Suite lists are made and checked by a script.
- **Predictions before every run**, by test name, pushed. **A reading of the code is not a measurement:** the first orchestrator told the coordinator a caution might be too narrow on a reading; a three-minute try said no; it had been labelled unverified and was corrected on her page.
- **Walks:** every click as `cliclick dd:x,y w:150 du:x,y`; the left button read after every click and drag (VX-1439); a drag along a divider ends `… w:400 du:<end>`; a button left down on the act's own end point is released there, at most twice, else stop and tell the stage holder. Read the wing's name after launch; her fixtures and other studies' fixtures are never opened; widths dragged are restored from an export of the Debug defaults.
- **The pre-push guard refuses a home path** in any committed file: write `~/…` or a repo-relative path.
- **Every tab can stop at a usage limit at once.** After a wake: the clock, then the state from files, then re-send what was owed.
- **Her answers may arrive through the coordinator**, in her words, with their time: record them as relayed.

## The second orchestrator's read-in (2026-12-24, taken over at 21:10)

*Written by the successor. A later successor reads this section with the rest of the file.*

- **Read, as this file's list has it:** the record's FOR A LATER READER; this file whole; the record and the look file by the line ranges above. Beyond the list: the record's lines 62–71 (her rulings that bind the run, the split never showing one note twice among them) and 185–191 (the riders and the neighbouring run), and the look file's lines 29–38 (the objection on the record with its retest list, and the drag beside the divider owed with the neighbouring run).
- **Read whole,** since her ruling shortened only the run's own record and the questions ledger: CLAUDE.md and its loaded canon; the master plan with the in-flight table; the board snapshot (regenerated on main at this bout's start); `notes/SessionResiliencyProtocol.md`; `notes/TEXTKIT2_NOTES.md`; `notes/SurfaceContracts.md`'s sections "The app", "The Library", "The Bookcase and books" and "The note" (the freeze batch changes a column a book's pages host, so the book section is on the list from now); `notes/plans/workflow-transition-2026-10-06.md`; `notes/KnownFlakes.md`; the two runner tools' own help (`Tools/hosted-run`, `Tools/active-host`).
- **`notes/OperationContracts.md`: read whole.** U1b changes no operation and adds no call to one. It puts a refusal in front of an existing call (Compare's two drop targets, which reach `reorder`) and its measurement types through `autosave`; that was enough to read the file.
- **`notes/QUESTIONS.md`: by search.** Searched for the run's ticket and ruling ids (VX-1397, VX-582, VX-328, VX-1435, VX-1401 to VX-1403, R-1397, P-1397): no entry yet; the run's provisional calls are logged there at the merge. Searched for its surfaces (split, pane, side by side, window, focus, header, masthead, read tier, find bar, side panel, side column, paged Read): read #117 whole (the read pane and the note window run prose at the pane's full width; its other half goes with F-5) and the leaving rule in #88's bundle ((a): moving focus between two panes is not leaving a note, so a change of pane writes no leaving savepoint, as the ruling's condition (f) has it).
- **Left out, as the list allows:** batch 0's record (lines 373–673), U1a's brief and narrative (266–300, 675–785), the record's lines 72–130, 192–251 and 368–372, and the look file's sections 1, 2 and 5 to 10. Each is read when a question sends there.
- **Verified at the take-over** (the record's LIVE STATUS, the entry of 21:10, has the list): everything under "State to verify" held.
- **Two corrections to this file.** (1) The legs' labels: the runner's own head says `new-2-rest` and `new-2-overdraw`; the legs are typed from the runner's head, so their evidence lands in `notes/plans/vx-1397-screens/runs/v1435/new-2-rest` and `…/new-2-overdraw`. (2) The legs' place moved to about 22:05.
- **Counts** (the second orchestrator's context, in tokens; it has no meter, so each is an estimate from what it read and wrote):

| When | About |
|---|---|
| After the read-in, 21:10 | 270,000 |

## Where things are

- The record: `notes/plans/fixes/vx-1397-split-holds-still.md`. The look file: `notes/plans/fixes/vx-1397-orchestrator-look.md`. Evidence (local, ignored): `notes/plans/vx-1397-screens/`. Suite lists, run scripts and probes: `notes/plans/vx-1397/`.
- The orchestrator's memory note: `vx-1397-run-state.md` in the shared memory repo.
- Tickets: VX-1397 (the run), its members VX-582, VX-328, VX-1435; filed by the run: VX-1401 (Needs Lillian), VX-1402, VX-1403.
