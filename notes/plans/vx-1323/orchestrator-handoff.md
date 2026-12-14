# VX-1323 — the orchestrator's handoff (a cutover inside the open run)

**Written 2026-12-14 at about 02:30 by the first orchestrator and brought current at 02:30, before a compaction at her word.** The run is OPEN. This file hands the ROLE to whoever orchestrates next: the same session after a compaction, or a fresh one. The plan file stays the one record. Everything stated here as state is to be VERIFIED from the repo, never trusted: `git -C ~/dev/variorum-vx-1323 log --oneline -15`, `git status -sb`, the plan's section 7, and the run-state memory (`vx-1323-run-state.md`, which also holds the live agent's handle and the phone simulator's id, neither of which belongs in the repo).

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

## The queue (in order; each step's detail is under "State" below)

1. **Verify:** `git status -sb` and `git log --oneline -15` in the worktree; whether the QUIET flag file exists; `pgrep` for builds out of this worktree; `Tools/stage status`. Tell dec11 you are back, with that state.
2. **The live agent:** batch 5's CLOSER is the one agent of this run (its handle is in the run-state memory). It waits on the QUIET flag. At dec11's LIFT: remove the flag, message the closer that builds are open (say: poll any backgrounded run in the foreground). At every QUIET call: write the flag, answer dec11 from `pgrep`, and do not message the closer (the flag binds it). When it reports: verify its claims in the repo, then write "BATCH 5 — the architect's dispositions" in the plan (P-1323-B5-1 … B5-6 and findings F-B5-1, F-B5-2 are in its record).
3. **After the lift, in a build stretch:** build the phone's revert product in the throwaway worktree (State, batch 3, item 3).
4. **At dec11's GO, one claim at a time:** batch 3's hosted Mac window, then the walk, then the phone window. Record each in `stage-windows.md`, RELEASE with the result lines, delete each product once read. Then close batch 3 in the plan (section 7 and a closing line under its dispositions).
5. **When dec11 sends VX-1232's merge SHA and VX-1335's remainder:** merge `origin/main` in, write batch 4's brief, spawn batch 4 (one agent at a time: only after the closer has reported).
6. **Then** the ladder, and the closeout.

**The plan's section 7 is stale from row 7 down** (written before batch 5's cutover and while implementers held the file): bring rows 7 to 9 current the first time no agent is live. While an agent is live, the plan file is its file.

## State at the cutover (verify)

- **Batch 1** (the reads, the sweep's rule): CLOSED on its evidence, hosted window 1 included. Its walk rides batch 3's.
- **Batch 2** (the delete, its undo): BUILT and verified; dispositions recorded; one call held for her (P-1323-B2-3).
- **Batch 3** (the two delete doors): BUILT at `c3ceeabfc` and read; NOT CLOSED. Owed to the orchestrator, all three taken by dec11 for after VX-1232's gate, in this order after VX-1324's short probe:
  1. *The hosted Mac window.* `test-without-building` on `DerivedData/vx1323-b3-mac` with the 22 types of `owed_mac` (BATCH 3 RECORD; the report lists them), then ONE type, `TagDeleteDoorTests`, on `DerivedData/vx1323-b3-mac-revert`: `theConfirmHandsTheActThePlanItShowed` and `thePaneNeverSaysWhatTheConfirmListedButTheActDidNotDo` expected RED, the other seven green. The log prints suites by DISPLAY name: match each started suite to an asked type by hand and count them.
  2. *The walk*, on the Debug app at `DerivedData/vx1323-b3-mac/Build/Products/Debug/Variorum.app`, both voices. dec11's rules: only content the walk makes, under the prefix `vx1323-`; never delete a tag the walk did not make; hover before a press; six seconds before `keys.sh`; `git check-ignore` on `notes/plans/vx-1323/walk-shots-b3/` before the first capture; a capture with Settings on screen is refused, so the confirm's and the pane's words are read from accessibility (`Tools/VisualWalk/helpers/vis-ax.swift` finds and presses a control by its label); name the voice before and after; the dev store stays signed out.
  3. *The phone window*, on the iPhone 17 Pro simulator dec11 names (its id is in the run-state memory and in dec11's message, never in the repo; boot by id, `intelligencetasksd` disabled, five minutes to settle, never erased, shut down before release): the 7 types of `owed_phone` on `DerivedData/vx1323-b3-phone`, then `MobileTagDeleteDoorTests` on a revert product that is NOT BUILT YET: the throwaway worktree `~/dev/variorum-vx-1323-b3-phone-revert` holds the one-line revert, uncommitted (`removing: ask.plan` → `removing: .empty` in `MobileTagsModel.delete(_ ask:)`); build it there after a lift (phone scheme, `build-for-testing`, `generic/platform=iOS Simulator`), expect `theConfirmHandsTheActThePlanItShowed` RED and the other three green, then `git worktree remove --force` it.
  Each result goes into `notes/plans/vx-1323/stage-windows.md` the turn it ends; each product folder is deleted once read (the disk is tight).
- **Batch 5** (the AI door; it runs BEFORE batch 4): written whole under QUIET by its first implementer (tip `e7e2673c2`, its record ends with "HANDOFF TO THE CLOSER"), never compiled. A fresh narrow CLOSER (`notes/plans/vx-1323/batch-5-closer-brief.md`) was spawned at about 02:26 and is the run's one live agent: it compiles, runs, proves the pins red on old (and adds one pin: two deleted tags' terms in one rule, since the take-back carrier is positional), runs the whole package and closes the record, once builds open. Wire shapes as written: a deleted tag's term reads `{"deleted_tag": {"id", "name"}}` and is taken back only where the stored rule or lanes hold that id; `{"tag": "#"}` now refuses at the parse (P-1323-B5-3); `MCPSession.instructions` is unchanged (no room under its bound). If the closer has died, send it a message first (its transcript usually survives); a fresh closer from the same brief only if that fails.
- **Batch 4** (the leftover's honest reading, design D-7): NOT STARTED, its brief NOT WRITTEN. It waits for dec11's message with VX-1232's merge SHA and VX-1335's remainder. Then: merge `origin/main` into the branch (a merge commit), write `notes/plans/vx-1323/batch-4-brief.md`, spawn. The brief must carry: the sweep table of every "(deleted tag)" site and every site that leaves a dead tag out; the name read batch 5 built (`Queries.storedTagNames`); the dead gathering's page and the dead lane saying why with their own way out; the stopped book; the bind, spawn and collect sentences reading `RuleGrammar.collects`; VX-1294's chapter name (P-1323-D4); the rule editor's Save keeping a deleted list entry (P-1323-D3); the noun helpers in `Shared/TagDeletionCopy.swift`; a walk over a dev store holding real leftovers (a leftover is made honestly by deleting a tag from a build without batch 2, or by the act removing less than its confirm listed).
- **Then:** the ladder (`notes/REVIEW_PROMPT.md` verbatim, a fresh `opus-reviewer` per round, findings repo-first, VX-1323 to In Review), and the closeout (the plan's section 4 and CLAUDE.md's ritual, the gate and the merge through dec11).

## Machinery lessons of this run (each cost something once)

- **While an implementer is live, the plan file is its file.** The orchestrator writes its own records in separate files (`stage-windows.md`, the briefs) and edits the plan only between agents. Commit by explicit path, always.
- **A message to a busy implementer moves its running command to the background.** Message one mid-work only for a QUIET lift or call, and say in the message: poll the run's output in the foreground until its result line prints.
- **The context guideline is a guideline, never a trigger (her word, 2026-12-14, after batch 5's implementer was resumed and then cut over two minutes later):** "be careful about always stopping implementers that are above the context guideline … it burns a lot of context to start a new one with a fresh cache read that will also grow quickly. the guideline is meant to just be a guideline." Keep a working implementer by default; cut one over only when what remains clearly outweighs a fresh session's reading, and never resume one only to stop it. Batch 5 was the run's one cut for context.
- **`deleteTag`'s default removes nothing beside the tag** (the carrier ruling): a caller that passes no plan deletes as before. A door that should remove must read `TagDeletion.ask` and pass its plan.
- **Inside `#expect`, a bare `.tag(…)` passed to a `RuleTerm?` parameter silently tests something else.** Spell `RuleTerm.tag(…)`.

## Held for her (the plan's section 9 is the list; nothing stops the run)

P-1323-D1 … D7 (the design's calls), P-1323-B2-3 (two of her picks meet on a stopping book's tagging-list entry), the riders VX-1355 and VX-1344 (offered, not built), and every sentence in the design's section 11. Nothing is on VX-1286 yet.
