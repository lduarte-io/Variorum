# VX-1278 — the tag-delete design memo: the run's record

**STATUS: OPEN (2026-12-06, overnight; the author away).** Writing only. The memo is `notes/plans/vx-1278/memo-tag-delete.md`.

## FOR A LATER READER

*(Written at the close; until then read LIVE STATUS below.)*

## KICKOFF — her words (2026-12-06, pasted into the `vx-1278` window at her word, R-1233-44; verbatim)

> /architect-phase VX-1278
>
> The tag-delete design memo: when a tag goes away, what happens to every lane, rule, gathering, book and note that names it. Read first: the ticket VX-1278 (my words, what is traced so far, and what is still to trace); `notes/plans/vx-1233-dec-5-sitting.md` — its FOR A LATER READER, and in THE LOOK step 10 with R-1233-17 and R-1233-39; the tag fold's memo `notes/plans/vx-1151/memo-tag-fold.md`, because the fold is the same question arriving by sync and I will rule on both at one sitting; `notes/OperationContracts.md` in full and SurfaceContracts' sections for tags, lanes, gatherings and books; SyncSpec in full before the memo says anything about two devices.
>
> This is writing only. Nothing in the app, the tests or canon changes, no stage is needed, and nothing is decided here: the memo is for my understanding first. Trace every case in the code before you state it (what happens today, and the file that does it); mark anything you could not trace as a reading. Then lay it out in plain words: each thing that can name a tag; what happens to it today under each of the three ways a tag goes away (I delete it, the unused sweep takes it, sync folds two same-named tags); and for each, the options, with what each would do to the phone, to sync, to undo and to an AI client. End with the questions I must answer, the most important first, each one answerable by itself. No build plan and no review ladder: those come after I have ruled.
>
> The memo is `notes/plans/vx-1278/memo-tag-delete.md`, on its own branch, in a PR that holds only the memo and its record. You write it yourself; an Opus reader may help with inventory only. This is an overnight run and I am away: do not wait for me. When the memo is written, write the handoff with the memo's path at its top and stop: the design sitting is mine to start. The stage coordinator is dec5, a session on this Mac: you need no stage, so announce yourself, and ask it before your merge.

Her words that the memo answers (2026-12-05, at her look on PR #60's Debug build; from the ticket): "if a tag that a lane depends on is deliberately deleted i feel like that lane should probably be deleted or have the tag rule that was a part of it deleted. and if there was a gathering based on that tag - is that deleted too? i'm having concerns that tag delete hasn't been thought through well enough. are there other things we need to consider with it"

## THE SHAPE OF THIS RUN

- **No batches, no implementer, no review ladder** (her kickoff: "No build plan and no review ladder"). The orchestrator writes the memo; one Opus reader helps with inventory only, read-only, its file `notes/plans/vx-1278/inventory.md` kept beside the memo as the working record.
- **Surfaces:** `notes/plans/vx-1278/` and one handoff under `notes/handoffs/`. No app code, no test, no canon line, no stage, no `Sync/`, no custody.
- **The trace rule (hers):** every statement of what happens today names the file that does it and was read by the orchestrator in this run; anything not traced is marked "a reading".
- **Nothing is decided here.** The memo lays out options and ends with her questions; the design sitting is hers to start, with the tag fold's memo (`notes/plans/vx-1151/memo-tag-fold.md`, VX-1186).

## PREFLIGHT (read by the orchestrator, 2026-12-06)

CLAUDE.md and the loaded canon · the master plan's in-flight table · the ticket VX-1278 (description, relations, no comments) · `notes/plans/vx-1233-dec-5-sitting.md` (FOR A LATER READER; batch 3's step-10 entries with R-1233-17; R-1233-39, -44; THE LOOK's table) · `notes/plans/vx-1151/memo-tag-fold.md` whole · `notes/OperationContracts.md` in full · `notes/SurfaceContracts.md` — The app's sidebar/Settings ▸ Tags line, a tag's colour, the confirmation-consistency principle, capture tags, search, and The Bookcase and books whole (the book settings sheet, Delete, the mode row, Inside a book, Lanes in a gathering, Pinned notes), the MCP door line · `notes/SyncSpec.md` in full.

## LIVE STATUS

| When (MST) | What | State |
|---|---|---|
| 2026-12-06 04:5x | Workspace seated: branch `vx-1278-tag-delete-memo`, worktree `~/dev/variorum-vx-1278`, in-flight row on main (`8ce29ba06`), ticket In Progress, announced to dec5 (acknowledged: merges serialize; bring the tip SHA at the merge ask) | DONE |
| | Preflight reading (list above) | DONE |
| | Opus reader spawned for the breadth inventory (sections A–H; writes `inventory.md`, read-only otherwise) | RUNNING |
| | The orchestrator's own trace of the core (the rule grammar's dead terms and NOT, intake, assembly, outflow, group-by, re-making a tag, undo, the fold repair, the phone, the AI door) | IN PROGRESS |
| | The memo | NOT STARTED |
| | The handoff, the PR, the merge ask to dec5 | NOT STARTED |

## THE TRACE LEDGER — each case, what was read, the verdict

*(Filled as each case is traced; the memo states only what stands here as TRACED.)*
