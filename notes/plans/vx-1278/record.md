# VX-1278 — the tag-delete design memo: the run's record

**STATUS: CLOSED 2026-12-06 — the memo is written; the design sitting is the author's to start.** Writing only. The memo is `notes/plans/vx-1278/memo-tag-delete.md`.

## FOR A LATER READER

*(Written at the close, 2026-12-06.)*

**What this was.** One document for the author: `notes/plans/vx-1278/memo-tag-delete.md` — every place a tag is named, what each does today when the tag goes away, the choices, and ten questions for her. No app code, no test and no canon line changed; nothing was built, run or decided. It is meant to be read with the tag fold's memo (`notes/plans/vx-1151/memo-tag-fold.md`); she rules on both at one sitting, which is hers to start (R-1233-39).

**How it was made.** The orchestrator read the code and wrote the memo. One Opus reader built the breadth inventory (`notes/plans/vx-1278/inventory.md`, 363 lines, sections A–H); every inventory item the memo relies on was re-read in the code by the orchestrator, and the trace ledger below names the file for each. What was taken from the reader without re-reading is listed under "What was not traced".

**The findings a later session should carry.**
- A rule term over a deleted tag is FALSE, so `not` over it is TRUE: a gathering "todo and not done" shows every todo note once done is gone; a `not` lane takes every note; a book's next catch-up bells them; and a shared gathering's reach widens with it. In a fold this happens with no act of hers.
- Nothing distinguishes a fold's retired tag from a tag she deleted (the same tombstone). Any behaviour for "deleted on purpose" that runs on sync arrival would misfire after a fold. The fold memo's choice A (a pointer on the retired tag) is that distinction.
- Tags are never purged; a deleted tag's row, name and same-stamp applications stay. A put-back door after the session (VX-238) is possible with the undo's own machinery; it moves no note between books (no applying act).
- Every find-or-make-by-name road mints a NEW tag for a deleted name (`adoptPath`). Quicknotes therefore breaks for good if its tag is deleted.
- A fourth way a tag goes away: the whole-wing move, which re-points rules, lanes, outflow and group-by by path before retiring the wing's tags — the precedent for carrying a rule from one tag to another.
- One per-device store holds a tag id: the Index's "group ▾" choice (`bookIndex.grouping.<readingID>`).

**Her rulings.** None were made here. The memo's ten questions wait for her sitting. Standing rulings it meets: the dead-terms rule (13i sitting record §19, ratified §24), R-1233-17 (VX-1277), R-1236-27, QUESTIONS #217 (VX-238), R-1151-9 (the fold is its own run, VX-1186).

**Tickets filed:** VX-1294 and VX-1295 (both Low, Bug, Suspected, Books; under the lanes and tags polish round VX-1232; both labelled `1.7` at her word after the handoff, 2026-12-06: "seat those tickets in pre 1.7"). The memo's other small findings are settled one way or another by her answers and carry no ticket; they are listed in the memo's §8 and in the handoff.

**Open items.** Her read of the memo and her design sitting. Nothing else.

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
| | Opus reader spawned for the breadth inventory (sections A–H; writes `inventory.md`, read-only otherwise). One message sent mid-run: a per-device store it had missed (the Index's group choice), and a second sweep of every per-device store | DONE — 363 lines; its ten surprises each re-read in the code by the orchestrator before the memo used them |
| | The orchestrator's own trace of the core (the rule grammar's dead terms and NOT, intake, assembly, outflow, group-by, re-making a tag, undo, the fold repair, the phone, the AI door) | DONE — the ledger below, rows 1–28 |
| | The memo — written in two halves, then read through once against the finished inventory and corrected (`0a77c58e7`, `a45c6f275`, `e36cc171b`) | DONE |
| | Tickets: VX-1294, VX-1295 filed under VX-1232 after a duplicate search (none found) | DONE |
| | The handoff `notes/handoffs/vx-1278-handoff.md`, the PR, the merge ask to dec5 | the handoff and PR written at the close; the merge on dec5's GO; then the ledgers on main (the in-flight row retired, the closeout paragraph, the AppSpecRecord entry, the run-finals line, the board snapshot) |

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
| 9 | Outflow | A dead id in the set is skipped silently when a note is written in or added to the book. "Tag the N current members" with no tag named throws on a dead id (`liveTag`), while its offered count ignores dead ids — but its one door runs after the rule editor's save, which has already dropped dead ids, so the refusal is not reachable from a door of hers. The rule editor shows "(deleted tag)" and DROPS a dead outflow id on any save of the sheet. | `Operations+Intake.swift` `applyAutoTag` · `tagAllMembers`; `Queries/CollectingQueries.swift` `membersMissingAnyOutflowTag`; `Features/Readings/RuleEditor.swift` `save` · `OutflowChooser.swift` `written(live:)` | T |
| 10 | Group-by | A dead `grouping_tag_id` reads as ungrouped: the headings go, the notes stay. | `ReadingAssembly.swift` (the `groupingRootID` read) | T |
| 11 | Lanes | A lane is a rule (#6). First lane wins. An unnamed one-tag lane over a dead tag is headed "(deleted tag)"; an unnamed longer rule takes the first LIVE positive tag's name. A move into a lane needing a dead tag refuses: "‹lane› needs #x, which no longer exists." | `Domain/GatheringLanes.swift` `displayName` · `assignment`; `Domain/GatheringLaneMove.swift` | T |
| 12 | A tag re-made under a deleted name | `createTag` and every find-or-make-by-name road (`adoptPath`: capture tokens, import, the AI door's paths) take a LIVE same-path tag or mint a NEW row with a new id. A dead tag is never revived by name. Old rules hold the old id. | `Operations+Tag.swift` `insertTag` · `ensureNoLiveTagPath`; `Operations+WingMove.swift` `adoptPath` | T |
| 13 | Faces | A dead term reads "(deleted tag)" with no name wherever names come from `Queries.tagPaths` (live rows only): the settings' Collecting sentence, the rule editor, the AI door's `{"tag": null}`. Only the mint and move refusals name it, from the dead row's stored path. | `Queries/TagQueries.swift` `tagPaths`; `Features/BookView/BookSettingsSheet.swift` `ruleRuns`; `Sources/VariorumMCP/MCPBookRules.swift` `encode`; `Domain/GatheringMint.swift` | T |
| 14 | The AI door | No tool deletes a tag and none lists tags. `apply_tag`, `replace_tag`, `set_book_rule`, `create_gathering`, `set_gathering_lanes` name tags by path and make a missing one (#12). `rename_tag`, `remove_tag` exist. A dead term reads `{"tag": null}`, which the door refuses to take back. A dead outflow id is left out of the list it returns. | `Sources/VariorumMCP/MCPToolCatalog.swift`; `MCPBookRules.swift`; `Operations+MCPCarriage.swift` `resolveTagPath` | T |
| 15 | The whole-wing move | A fourth way a tag goes away: every live tag of the wing is tombstoned — AFTER the wing's readings' rule terms, lane rules, outflow ids and group-by re-point by path to the destination wing's same-path tag (adopted or minted). | `Operations+WingBookMove.swift` `moveWingContents` · `adoptReadingTags` | T |
| 16 | The phone | The tag manager deletes with the same op and the same confirm; the same session undo stack. No unused sweep. Its rows list a gathering's live rule tags (`ruleTagPaths`); no rule editor, no lanes faces beyond section headings the shared assembly hands it. | `VariorumMobile/Features/Shell/MobileTagManager.swift`; `Shared/ShelfOrder.swift`; `notes/MobileSoul.md` PL-87, PL-88 | T for the delete door and the row tags; the rest R (the reader's section F) |
| 17 | Quicknotes after its tag is deleted | `ensureQuicknoteTag` finds or MINTS the tag by path; `ensureQuicknotesBook` returns the designated gathering as it stands, its rule still naming the old id. No guard stops the tag's deletion (tag manager, phone, the op). | `Operations+Quicknote.swift` | T |
| 18 | Binding a laned gathering | One chapter per lane, named by the lane's heading — "(deleted tag)" for an unnamed one-tag lane over a dead tag. | `Operations+ReadingConversion.swift` `convertSmartReadingToCurated` | T → VX-1294 |
| 19 | The collect door's refusal | "its filter needs the tag #x, which doesn't exist right now — recreate it (Settings → Tags) first" — advice that cannot work under #12. | `Operations+SmartCollect.swift` | T |
| 20 | "Keeps collecting" | `hearsApplyingActs` is true for any named id, live or dead; the bind and spawn doors read it; the wire's `collecting` fact checks only that the rule is readable. | `Domain/RuleGrammar.swift`; `Features/Readings/BookOrderAndConversion.swift`; `Sources/VariorumMCP/MCPBookRules.swift` | T → VX-1295 |
| 21 | The Index's "group ▾" choice | Stored per book in local `UserDefaults` as `tag:<id>`; a dead root falls back to the shipped look; the key is not rewritten. The ONLY per-device store of a tag reference. | `Features/BookView/BookIndexGrouping.swift` | T (that it is the only one: the reader's sweep, A.7) |
| 22 | A shared gathering's reach | The notes the gathering's ONE membership function assembles now; the per-note fence still filters each. So #6's `not` widens reach. | `Queries/MCPGrantQueries.swift` `mcpGatheringMemberships`; `Domain/MCPGrantRule.swift` | T |
| 23 | `remove_tag`'s unused fact | Always answers `tag_unused_in_reach` so a client can propose the delete; the same notes-only predicate as the sweep. | `Sources/VariorumMCP/MCPWriteTools+RemoveTag.swift` | T |
| 24 | Erasure | `tag` is not a purgeable kind; `post_tag` / `block_tag` rows leave only in a purged note's or block's family. | `Operations+Purge.swift` `purgeableTables`; `Sync/PurgeFamily.swift` | T |
| 25 | An Arrivals row's reason | "Tagged #x" from live tag paths only; a dead tag reads "Tagged". | `Queries/ArrivalQueries.swift` `arrivalTagPathsSQL`; `Features/BookView/ArrivalsReviewCopy.swift` | T |
| 26 | The one rule repair in sync | A seeded gathering's one-tag rule is re-pointed to the live same-path tag — only when two or more seed-own copies fold, keeper only. | `Sync/SeededFurnitureDedupe.swift` `repointKeeperRule` | T (the two-copies gate: the reader's B.12) |
| 27 | The Bookcase row's tags | `ruleTagPaths` lists live tags only; a dead term is left out. | `Queries/ReadingAssembly.swift` | T |
| 28 | Group-by doors | No door of the app writes `grouping_tag_id` today (readers only; the comment calls it "a pre-13i-d book's"). | grep of `App/`; `BookIndexGrouping.swift` | T |

**What the tests pin** (the reader's section H, not re-opened): `not` over a dead tag is pinned only in the pure evaluator (`GatheringLanesTests` `aDeadOrMissingTermMatchesNothingAndItsNotHolds`); there is no pin at the assembly, the intake sweep or the shared-gathering reach. The fold's dead terms are held as a known issue (`TagPathFoldTermsTests`). Undo is pinned by `TagDeleteUndoTests`. Nothing pins: Quicknotes after its tag is re-made, the collect door's "recreate it" clause, the bind's "(deleted tag)" chapter, `hearsApplyingActs` on a tombstoned id, the Index's fallback, or any AI answer for a dead term.

**What was not traced** (stated in the memo as a reading, or left out of it): whether the phone's tag list offers the undo without opening a note; the classics and sample-book tags' behaviour after a delete (the reader's B.9); a folded duplicate's sub-tags, which keep a dead parent (nothing re-points `tag.parent_id` — the reader's G; untested); whether AI activity rows keep a tag's path; `read_note`'s and `duplicate_note`'s exact reads. Nothing was run: no build, no test, no app.
