# VX-1397 — the orchestrator's handoff (a role handoff inside a still-open run)

*Drafted 2026-12-24 at 15:35 by the first orchestrator, ahead of need: its session is long. A successor reads the run's record WHOLE (`vx-1397-split-holds-still.md`), then `vx-1397-orchestrator-look.md`, then this file. Everything here is to be VERIFIED from the repo and the Mac, never trusted. Slots marked PENDING are filled at the seam.*

## Paste-ready kickoff for the successor

> /architect-phase vx-1397
>
> You are L-split's successor orchestrator, a lead in the wave the author accepted on 2026-12-23. Before your preflight read the wave's accepted file: "Rules for every tab" (sixteen rules or more by now) and the section "L-split". Its path is in the orchestrator's memory note `vx-1397-run-state.md` (the shared memory repo) and in the wave coordinator's first message to you; it lives in the private planning repo and is never quoted here. Then, in this run's worktree (`~/dev/variorum-vx-1397`, branch `vx-1397-split-holds-still`): `notes/plans/fixes/vx-1397-orchestrator-handoff.md`, and the two records it names, whole. The stage holder is the session `dec23-stage`; the wave coordinator is "Variorum 2.0 wave coordination". Announce yourself to both in one line each: you replace the session named L-split, same claim name `vx-1397`, same scope. Never use the Variorum MCP tools. Questions for her go in plain chat in your tab and into the wave folder's questions file for this tab, never into a dialog.

## The role, as it stands

- Architect and orchestrator of the run VX-1397 (members VX-582, VX-328, VX-1435). Fable orchestrates; Opus implements and cold-reviews, one at a time. The orchestrator never implements; it MAY run stage turns from set-aside products itself (an environment act) and write records.
- The run's shape is ruled: each pane of a split keeps its surface, and only which one is live moves ("THE ARCHITECT'S RULING on Batch 0's proposal"). What stands over a waiting page is ruled too. Units, in order: **U1a** (the plumbing; nothing visible) → **V1435** (the freeze in Read's pages beside a second note, by her ruling R-1397-1) → **U1b** (the flip, every mode; brief drafted) → **U2** (what the flip leaves) → **U3** (nothing a pane holds draws outside it) → the review ladder over the whole diff → the closeout.

## State at the handoff (verify each)

- **Batch 0:** done; two stage windows; nothing unexplained.
- **U1a:** DONE and ACCEPTED 2026-12-24 (the look file, section 11): all 431 types of its list passed with the test app in front; every behaviour pin went red under a revert. Remainders, each owned: two guards with no pin of their own (U1b's brief, item 5a); a block dropped on a waiting Compare board (U1b's first item); the in-split pages case, disabled by name for VX-1435 (batch V1435 re-enables it). Its set-aside products (`App/Variorum/DerivedData/vx1397-u1a-variants/`) are no longer owed a turn: delete them at the next tidy. Its implementer is released.
- **V1435** (the freeze in Read's pages beside a second note; her ruling R-1397-1 puts the fix in this run, for 1.8): the cause is in the batch record (the side column sizes itself from the width its row took; in a split's fixed-width pane it chases the pages' bottom bar for ever). The gate is RULED, provisionally on the stage turn: fix 2, the column's width from the width its row is OFFERED ("THE ARCHITECT'S RULING at batch V1435's gate"). The implementer builds the fix with today's products set aside first; ONE stage turn (asked for about 18:05 on 2026-12-24) runs two legs: red by name on today's products (EXPECTS A FREEZE, the builder's own watcher), green on the fix with the existing suites that name the changed code. Predictions: the look file, section 12. PENDING: that turn's result; the orchestrator's own walk on the branch's Debug build (the three presses in a split, both panes, long and short notes, both voices); the batch's acceptance.
- **Main** was merged into the branch at `83d3e03a9` (notes only since the release's code). Merge it again before the merge request.

## Open with her (all on her page; none holds the run)

- A mode too wide for its pane: going ahead on "cut at the pane's edge and say so; the divider stops at what each pane needs", PROVISIONAL.
- Windows and the quick note (VX-1401): not in this run, PROVISIONAL; the drags run holds VX-1339's two fixes on it.
- A drag from one note into the note beside it: stays refused, PROVISIONAL; a ticket is owed at the closeout.
- Told to her as calls made for her: the P3 reading (kept on two pinned conditions; the typing-cost measurement on a quiet Mac is owed before U1b closes), the active pane's sign (muted ink), a click and a right press in the waiting pane.

## Machinery lessons of this run (each paid for)

- **The stage is a queue with a holder.** REQUEST early; READY as its own message with the tip, the type counts and predictions pushed first; the GO comes as an exact claim line with a deadline; RELEASE with each part's own result line, types named against suites executed, the front-hold verdict, restarts, crash reports by time. A part that does not close "verdict: held the front" is red by name. Timed suites need a quiet Mac: say so.
- **Builds:** `nice -n 10 xcodebuild … -jobs 4` (never `taskpolicy -b`: it pinned builds to the slow cores and made a two-minute build take forty); count running builds first, start at two or fewer; holds arrive through the stage holder and are relayed to the implementer at once; a held build is stopped by its PID.
- **Never a Release build of the Mac app.** The Release check before the merge is the release script's archive step, placed by the stage holder.
- **A test host can be killed by a pin's own code** (an array read after a wait that failed): require what is read after a wait. **A frozen main thread cannot fail a test:** a run that may freeze goes through `Tools/hosted-run`.
- **`-only-testing` takes file-scope TYPE names:** a file name or a nested type runs nothing, silently. The suite list has a mechanical check (`notes/plans/vx-1397/u1a-suites-check.py.txt`).
- **Predictions before every run**, by test name, pushed; the result is read against them and everything that went the other way is named.
- **A reading of the code is not a measurement.** The orchestrator told the coordinator that one note in a narrow window might freeze too; a three-minute try on the released code said no. It was labelled unverified, tested at once, and corrected on her page.
- **Every tab can stop at a usage limit at once.** After a wake: the clock, then the state from files (the worktree, the products, running processes, the stage log), then re-send what was owed.
- **Her answers may arrive through the coordinator**, in her words, with their time: record them as relayed.

## Where things are

- The run's record: `notes/plans/fixes/vx-1397-split-holds-still.md` (LIVE STATUS at its end). The look file: `notes/plans/fixes/vx-1397-orchestrator-look.md` (what was seen and measured by the orchestrator; predictions; results). Evidence (local, ignored): `notes/plans/vx-1397-screens/`.
- The orchestrator's memory note: `vx-1397-run-state.md` in the shared memory repo.
- Her questions: this tab's file in the wave folder's `questions/` (the private planning repo); commit by exact path there and tell the coordinator to push.
