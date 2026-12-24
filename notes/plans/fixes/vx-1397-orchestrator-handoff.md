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
- **U1a:** code and pins on the branch. Existing suites green and in front (394 types: parts 2 and 3 of the first window). Part 1 (37 types) and the three reverts: PENDING — the turn placed for about 16:20 on 2026-12-24; its results go into the look file as section 11 and into U1a's batch record. Products: `App/Variorum/DerivedData/vx1397-u1a-variants/{clean,v1,v2,v3}` (local; rebuilt 11:38–11:44; `clean`'s app hash `757776d7089a`). U1a's implementer is not to be resumed unless a red needs a repair; a known remainder of U1a (a drop on a waiting Compare board) is U1b's first item.
- **V1435:** PENDING — its implementer started reading at 15:25; it stops at a GATE with the mechanism, the fix and the pin's shape; the architect rules. It may not press the three presses beside a second note outside a turn that EXPECTS A FREEZE.
- **Main** has moved since the branch last merged it (`f36cc3cec`); only notes and the release's small fixes. Merge it in (a merge commit) AFTER U1a's turn has run from the set-aside products, and before the next build that matters.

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
