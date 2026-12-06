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

Code read on the branch at main `8ce29ba06`. T = traced by the orchestrator in the code named; R = a reading (not traced to the line, or a face not opened).

| # | Case | What the code does | Where | |
|---|---|---|---|---|
| 1 | Her delete | The tag and every live tag under its path in its wing are tombstoned on one stamp; each row's trigger tombstones its live `post_tag` and `block_tag` rows on that stamp. No `reading` column is read or written. One undo entry, "Delete Tag". | `Operations+Tag.swift` `deleteTag` · `tombstoneTagSubtree`; `Persistence/Triggers.swift` `cascade_tag_tombstone` | T |
| 2 | The confirm's words | "Deleting “x” takes it off every note that wears it. You can undo this with Undo Delete Tag." (a sub-tag arm). Nothing about rules, lanes, gatherings, books. Both platforms share it. | `App/Variorum/Shared/TagDeletionCopy.swift` | T |
| 3 | Undo | Revives the tag rows still dead on the delete's exact stamp (paths rebuilt from the live parent) and the applications dead on that stamp, onto live notes only. The ids are the same, so every rule, lane, outflow and group-by that named them works again with no write of its own. A live same-path tag refuses (`duplicateTagPath`) and keeps the entry. No applying act: nothing is seated or belled. Session-only, in memory. | `Operations+Tag.swift` `revertTagDeletion`; pins `TagDeleteUndoTests` | T |
| 4 | The sweep | "Unused" = no live application on a live wearer anywhere in the subtree and none a Trash restore would bring back. Being named by a rule, a lane, an outflow set or a group-by does not count. The sheet's "Also named by the lane…" line reads gatherings' LANES only. The delete itself is #1's row work, one stamp, one entry "Delete Unused Tags". | `Queries/UnusedTagQueries.swift` `unusedTags` · `laneTagUses`; `Operations+Tag.swift` `deleteUnusedTags`; `Features/Settings/TagManagerCopy.swift` `laneLines` | T |
| 5 | The fold | Two live tags of one path in one wing: the lexically smaller id keeps; the other's live applications re-point to it (or tombstone as duplicates); the other is tombstoned. No `reading` column is touched. A later application arriving under the dead duplicate re-points too, whenever a live same-path tag stands — which is also the picture after a delete and a re-make. | `Sync/Repairs.swift` `repairTagPathCollision` · `repointApplicationUnderDeadDuplicateTag`; the pin `TagPathFoldTermsTests` (known issue) | T |
| 6 | A rule term over a dead tag | False for every note (the root join fails). `not` over it is therefore TRUE for every note; `and` with it is false; `or` ignores it. The SQL and the pure evaluator agree. | `Queries/ReadingAssembly.swift` `ruleSQL`; `Domain/NotePlacingTags.swift` `value` · `matching` | T |
| 7 | A gathering | Assembled at read from #6, so it changes the moment the tag dies. Nothing deletes or edits the gathering. | `ReadingAssembly.swift` `gatheringMembership` | T |
| 8 | A living book | Hears an applying act only when the applied tag falls under a LIVE tag its rule names; a dead term hears nothing. Members never leave. A catch-up (restore, un-finish, un-archive, a rule edit) runs #6 over the wing and BELLS what matches. | `Operations+Intake.swift` `intakeAfterTagging` · `appliedTag` · `intakeSweep` | T |
| 9 | Outflow | A dead id in the set is skipped silently when a note is written in or added to the book. "Tag the N current members" with no tag named throws on a dead id (`liveTag`), while its offered count ignores dead ids. The rule editor shows "(deleted tag)" and DROPS a dead outflow id on any save of the sheet. | `Operations+Intake.swift` `applyAutoTag` · `tagAllMembers`; `Queries/CollectingQueries.swift` `membersMissingAnyOutflowTag`; `Features/Readings/RuleEditor.swift` `save` · `OutflowChooser.swift` `written(live:)` | T (the refusal's face: R) |
| 10 | Group-by | A dead `grouping_tag_id` reads as ungrouped: the headings go, the notes stay. | `ReadingAssembly.swift` (the `groupingRootID` read) | T |
| 11 | Lanes | A lane is a rule (#6). First lane wins. An unnamed one-tag lane over a dead tag is headed "(deleted tag)"; an unnamed longer rule takes the first LIVE positive tag's name. A move into a lane needing a dead tag refuses: "‹lane› needs #x, which no longer exists." | `Domain/GatheringLanes.swift` `displayName` · `assignment`; `Domain/GatheringLaneMove.swift` | T |
| 12 | A tag re-made under a deleted name | `createTag` and every find-or-make-by-name road (`adoptPath`: capture tokens, import, the AI door's paths) take a LIVE same-path tag or mint a NEW row with a new id. A dead tag is never revived by name. Old rules hold the old id. | `Operations+Tag.swift` `insertTag` · `ensureNoLiveTagPath`; `Operations+WingMove.swift` `adoptPath` | T |
| 13 | Faces | A dead term reads "(deleted tag)" with no name wherever names come from `Queries.tagPaths` (live rows only): the settings' Collecting sentence, the rule editor, the AI door's `{"tag": null}`. Only the mint and move refusals name it, from the dead row's stored path. | `Queries/TagQueries.swift` `tagPaths`; `Features/BookView/BookSettingsSheet.swift` `ruleRuns`; `Sources/VariorumMCP/MCPBookRules.swift` `encode`; `Domain/GatheringMint.swift` | T |
| 14 | The AI door | No tool deletes a tag and none lists tags. `apply_tag`, `replace_tag`, `set_book_rule`, `create_gathering`, `set_gathering_lanes` name tags by path and make a missing one (#12). `rename_tag`, `remove_tag` exist. A dead term reads `{"tag": null}`, which the door refuses to take back. A dead outflow id is left out of the list it returns. | `Sources/VariorumMCP/MCPToolCatalog.swift`; `MCPBookRules.swift`; `Operations+MCPCarriage.swift` `resolveTagPath` | T |
| 15 | The whole-wing move | A fourth way a tag goes away: every live tag of the wing is tombstoned — AFTER the wing's readings' rule terms, lane rules, outflow ids and group-by re-point by path to the destination wing's same-path tag (adopted or minted). | `Operations+WingBookMove.swift` `moveWingContents` · `adoptReadingTags` | T |
| 16 | The phone | The tag manager deletes with the same op and the same confirm; the same session undo stack. No rule editor, no book-settings rule sentence, no lanes faces beyond section headings the shared assembly hands it. | `VariorumMobile/Features/Shell/MobileTagManager.swift`; `notes/MobileSoul.md` PL-87, PL-88 | T (the phone's faces not opened: R) |
