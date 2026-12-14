# VX-1323 — the orchestrator's handoff (a cutover inside the open run)

**Written 2026-12-14 at about 02:30 by the first orchestrator; its queue and state brought current at 06:40.** The run is OPEN. This file hands the ROLE to whoever orchestrates next: the same session after a compaction, or a fresh one. The plan file stays the one record. Everything stated here as state is to be VERIFIED from the repo, never trusted: `git -C ~/dev/variorum-vx-1323 log --oneline -15`, `git status -sb`, the plan's section 7, and the run-state memory (`vx-1323-run-state.md`, which also holds the live agent's handle and the phone simulator's id, neither of which belongs in the repo).

## The paste-ready kickoff (for her, into the `vx-1323` window)

> /architect-phase VX-1323
>
> You are the orchestrator of the tag-delete build, mid-run, after a compaction (or taking over fresh). Read `~/dev/variorum-vx-1323/notes/plans/vx-1323/orchestrator-handoff.md` first, whole, then the run-state memory `vx-1323-run-state.md`, and do what the handoff's "What to read" and "The queue" sections say, in order. The run is open and seated: do NOT make a new branch, worktree, in-flight row or plan. My kickoff, my rulings and every call held for me are in `notes/plans/vx-1323-execution-plan.md` in that worktree. The cast is CLAUDE.md's: you orchestrate on Fable; Opus implements and cold-reviews. The stage coordinator is dec11: tell it you are back, and take every stage act, every QUIET and your merge through it. I am away for the rest of the night: do not wait for me; what needs me is held and bundled while the rest continues; what I should try with my own hands goes onto VX-1286.

## The role, as it stands

Orchestrator of VX-1323 under `/architect-phase`: never implements; one `opus-implementer` at a time, a fresh one per batch; an `opus-reviewer` per ladder round, never beside an implementer. Every spawn pins `model: opus` and `effort: xhigh`. Worktree `~/dev/variorum-vx-1323`, branch `vx-1323-tag-delete`; nothing is ever committed from `~/dev/variorum`. Ticket VX-1323 is In Progress; its sub-issues are the roster (plan section 1), listed again from Linear before the ladder.

**The coordinator** is the session named `dec11` (message it by that name). Its protocol is in the plan's section 2: REQUEST early, READY when able to start, GO only from dec11 with the exact claim line, RELEASE with the run's own result lines. **QUIET:** dec11 calls and lifts it by message; this run's flag file is `~/dev/variorum-vx-1323/App/Variorum/DerivedData/vx1323-QUIET`. The orchestrator writes it at a QUIET call (`date '+QUIET … written %F %T' > <file>`), removes it at the lift, and answers dec11 from `pgrep` with PIDs and each process's cwd. Implementers check the flag before every build; they never touch it.

## What to read (in this order; reading is never delegated)

1. CLAUDE.md and the loaded canon (automatic).
2. `notes/plans/vx-1323-execution-plan.md`: the banner, FOR A LATER READER, sections 1 to 7, the four "the architect's dispositions" sections, and section 9. The batch RECORDS are read only for the batch being closed.
3. `notes/plans/vx-1323/design.md`, whole (D-1 … D-8; section 11 is the one list of every sentence the app says).
4. `notes/plans/vx-1186/design-sitting.md`, its FOR A LATER READER (her rulings).
5. `notes/plans/vx-1323/stage-windows.md` and the briefs beside it (`batch-2-brief.md`, `batch-3-brief.md`, `batch-5-brief.md`, `batch-5-closer-brief.md`).
6. Before the walk: `Tools/WalkKit/README.md` and the walk script in the plan's BATCH 3 RECORD. Before batch 4's brief: SurfaceContracts' Bookcase-and-books section. Before the closeout's canon lines: OperationContracts in full, MCPSpec in full.
7. `notes/SessionResiliencyProtocol.md`, the orchestrator's recovery protocol.

## The queue (brought current 2026-12-14, 06:40; the earlier queue and the "state at the cutover" it stood on are done)

**Where the run stands.** All five batches are built. Batches 1, 2, 3 and 5 are closed on their evidence. Batch 4 is built, its hosted legs and its walk have run, and both ladder rounds are done (round 1 and round 2: no blocker, no major). What is left is the run's last fixes, their proof, and the closeout. The plan's section 7 is current; `notes/plans/vx-1323/stage-windows.md` holds every window as run (1 to 8).

1. **Verify:** `git status -sb` and `git log --oneline -15` in the worktree; the QUIET flag (`App/Variorum/DerivedData/vx1323-QUIET`); `pgrep` for builds out of this worktree; `Tools/stage status`. Tell dec11 you are back if you are a fresh or compacted orchestrator.
2. **The live agent: batch 4's implementer, resumed for the last fixes** (its handle is in the run-state memory; brief `notes/plans/vx-1323/batch-4-fixes-brief.md`): round 2's confirmed findings and the walk's two faults (W-1: the Outline cuts the dead gathering's sentence off; W-2: the page stays as a husk after Delete Gathering… from its own door). While it is live the plan file is its file. When it reports: read every fix line by line against its finding (the plan's "THE LADDER"; no round 3 was earned, so this check is the last review), write the dispositions' closing lines, then ask dec11 for:
   - a short hosted Mac window: the batch's 29 types again on the rebuilt `DerivedData/vx1323-b4-mac`, and the new pins red on `DerivedData/vx1323-b4-mac-fixrevert`;
   - a short re-walk of the two fixed faces on the batch's build (captures are allowed on book pages and sheets; pictures go to the gitignored `notes/plans/vx-1323/walk-shots-b4/`; the dev store still holds the walk's leftovers);
   - the wide Mac leg dec11 asked for: the 289 types of the record's `owed_mac_all`, in the normal host, with a quiet.
   Record each in `stage-windows.md`; then close batch 4 in the plan.
3. **VX-1286:** extend the run's comment there with batch 4's faces for her eyes (the dead gathering's page, the dead lane, the stopped book, the tagging-list entry, the bind's chapter name), and the two for-her-eye notes in the plan's section 9, item 17.
4. **The closeout** (the plan's section 4 and CLAUDE.md's ritual), in this order: the implementer's final comment pass over every file the run touched (one more resume of the same implementer, or a fresh one); the canon lines in the two-file shape (OperationContracts: `deleteTag`, `deleteUnusedTags`, the structural-undo sentence, `setReadingOutflow`, the laned bind's chapter name, the collect refusal; AppSpec §9's one-liners and §12's MCP rule; SurfaceContracts: Settings ▸ Tags, the book settings sheet, Lanes in a gathering, the empty states, the Bookcase row, Arrivals; MCPSpec: deleting a tag is hers alone, a deleted tag's term, `collecting`): the drafts are in BATCH 3, 4 and 5 RECORDs; `Tools/canon-size`; the residual tickets, seated under a residual umbrella (her delete losing to a fold; the tagging list over the AI door; the confirm silent about a drawn group-by; the stale comment in a migration file; the settings sheet's one-time read; two caller-less functions in `BookLanes.swift`); the MOBILE PARITY row; the handoff `notes/handoffs/vx-1323-handoff.md` with her checklist, every sentence with its place (design section 11) and the seventeen held items (plan section 9).
5. **The merge moment, through dec11, third in its order** (VX-1363's crash fix, then VX-1232, then this run; never before VX-1232, whose commits this branch carries): merge `origin/main` in; the shared ledgers on latest main (the dated entry in `notes/AppSpecRecord.md`, the QUESTIONS bundle, the master plan's row retired and its closeout paragraph, the board); the gate (the whole Mac under `Tools/active-host`, the whole phone, the core at width 24), read under the gate rule; the PR "VX-1323: …" as a merge commit; the in-flight row retired, the worktree and branch removed, the plan's banner flipped CLOSED, the memory updated. VX-1232's merge waits for a word from her, so this merge waits behind it: everything up to the gate is prepared and held.

## State, for a fresh reader (verify)

- **The branch** carries VX-1232's frozen tip (`54de0d659`), merged in at `abaef946c` at the coordinator's proposal (its five conditions are in the plan's section 2). If VX-1232's code moves, dec11 says so and this branch merges it in again.
- **Held for her:** the plan's section 9, items 1 to 17. **For her own hands:** a comment on VX-1286 (batch 3's faces; batch 4's to add).
- **The dev store's Home wing** holds the walks' own content, all prefixed `vx1323-`, with real leftovers on purpose (the tag `vx1323-walk` was deleted the old way).

## Machinery lessons of this run (each cost something once)

- **While an implementer is live, the plan file is its file.** The orchestrator writes its own records in separate files (`stage-windows.md`, the briefs) and edits the plan only between agents. Commit by explicit path, always.
- **A message to a busy implementer moves its running command to the background.** Message one mid-work only for a QUIET lift or call, and say in the message: poll the run's output in the foreground until its result line prints.
- **The context guideline is a guideline, never a trigger (her word, 2026-12-14, after batch 5's implementer was resumed and then cut over two minutes later):** "be careful about always stopping implementers that are above the context guideline … it burns a lot of context to start a new one with a fresh cache read that will also grow quickly. the guideline is meant to just be a guideline." Keep a working implementer by default; cut one over only when what remains clearly outweighs a fresh session's reading, and never resume one only to stop it. Batch 5 was the run's one cut for context.
- **`deleteTag` has no default plan any more** (round 1's R1-3): every caller says what it removes; a door that should remove reads `TagDeletion.ask` and passes its plan, and `.empty` means the tags alone.
- **A foreground wait blocks the coordinator's messages.** Settle a simulator, or wait for a build, in the background, so a message from dec11 is read when it arrives.
- **A walk is not optional evidence.** Batch 4's walk found two faults no test could see (a sentence cut off on one face; a page left as a husk), and only because a picture was possible. Try `words-guard` on every page before assuming a capture is refused: it answers ok on book pages and sheets.
- **A press by position must pick the smallest control at the point** (a sheet's small button, never the wide row under it): the scratchpad's `ax-press-at` does since batch 4's walk.
- **Inside `#expect`, a bare `.tag(…)` passed to a `RuleTerm?` parameter silently tests something else.** Spell `RuleTerm.tag(…)`.

## Held for her

The plan's section 9 is the list (items 1 to 17); nothing in it stops the run. Her own-hands rows are on VX-1286.
