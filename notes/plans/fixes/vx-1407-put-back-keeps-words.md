# VX-1407 — a paragraph typed on one device into a note the other device deletes and then puts back is not lost

**STATUS: OPEN (2026-12-24) — A DESIGN READ ONLY.** `/architect-phase`, one ticket. Branch `vx-1407-put-back-keeps-words`, worktree `~/dev/variorum-vx-1407` (the Pro), made from `vx-1334-lost-reply-change` and not from `main` (section 1 says why). Cast: Fable orchestrates and designs; an `opus-reviewer` reads the design cold. No builder, no change under `Sources/`, no `Sync/` slot and no stage claim until the three conditions of section 5 are met.

## FOR A LATER READER

*Written at the closeout. Until then: section 8 (LIVE STATUS) is the state; sections 2 to 4 are the mechanism, the design and her rulings as they stand.*

## 1. Kickoff, for a fresh session

Read, in this order: `CLAUDE.md` and its loaded canon; `notes/SyncSpec.md` whole; `notes/sync-postmortem-fragments.md`; `notes/SessionResiliencyProtocol.md`; `notes/OperationContracts.md` whole; this file whole (the effort is open). Then, on this branch, VX-1334's record `notes/plans/fixes/vx-1334-lost-reply-change.md` (section 3.6; "THE ARCHITECT'S RULING ON P-1334-B1-1"; the paragraph "A put-back family's children go by case 1, the note itself by case 2"; section 4) and its cold design read `notes/plans/vx-1334/design-read-opus.md`, finding M1. Then `git -C ~/dev/variorum-vx-1407 status` and `git log --oneline -8`, and section 8 here.

**The base is VX-1334's branch.** That fix changes the code this design reads (`SyncEngine.meetServerRow` in `Sync/Merge.swift`, the download's row loop and the refused upload in `Sync/SyncEngine.swift`), and the test that shows this bug lives on it. Its later commits come in by `git merge origin/vx-1334-lost-reply-change`, never by a rebase. Once that branch has merged into `main` and is gone, `origin/main` comes in by merge. If a merge changes `meetServerRow` or `isOwnDeleteMeetingAPutBack`, section 3 is checked against it again and section 8 says so.

**The test that shows the bug:** `Tests/VariorumCoreTests/LostReplyEdgeTests.swift`, suite `LostReplyStandingRuleTests`, `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack(replyHeard:)` with the argument `true`. Its red expectations are held as a known issue naming this ticket. The helper `canBeReached` above it says what "can be reached" means and is not rewritten without saying so.

**A neighbour that is not in scope:** VX-1414 (restoring a version of a note on one device removes words typed on another that had not synced yet). Section 3.7 says what each option here would do to its case. This effort designs no fix for it.

## 2. The mechanism (traced in the code; the test was run by VX-1334's builder, not by this effort)

Two devices hold note N with one paragraph, block K1 (its take V1, its placement P1). A is the device she types on. B is the device she deletes and puts back on.

1. **A types a new paragraph, not yet synced.** `newBlock` mints block K2, take V2 and placement P2. `mintBlock` leaves `block.last_container_id` NULL: that column is written only when a block is deleted or released by an operation. Typing stamps the note's own row, so N is queued on A too.
2. **B deletes N.** `deleteContainer` stamps N with `deleted_at = s`, and the trigger `cascade_container_tombstone` stamps K1, V1 and P1 with the same `s`. B uploads the four rows and hears the reply.
3. **A syncs.** N arrives dead. A's N has a change waiting, so it goes through `meetServerRow` to `merge`, and the delete wins. The row lands, and A's own cascade stamps K2, V2 and P2 with `s`. Direction 1 of the orphan repair (`enqueueSuppressedCascadeVictims`) makes sure they are queued, and A uploads them dead on `s`. Up to here this is the documented rule working: a paragraph typed into a note deleted elsewhere joins the note in the Trash, and one Put back returns all of it (`SyncConvergenceTests.writingIntoAConcurrentlyDeletedPostConvergesAndStaysRestorable`).
4. **B puts N back.** `restoreContainer` clears N's stamp and revives the rows B holds that carry `s`: K1, V1, P1. B has never received K2.
5. **B syncs.** K2, V2 and P2 arrive dead on `s`. B has no such rows, so they are inserted as they are: a tombstoned row lands verbatim (`writeResolvedRow`), an insert fires no trigger, and direction 2 of the orphan repair concerns live children under a dead parent, not dead children under a live one. B uploads N, K1, V1 and P1 live.
6. **A syncs.** N, K1, V1 and P1 arrive live and land. Nothing in the apply revives anything, so K2 stays dead on A.

Both devices end with N live and K2, V2, P2 dead on `s`.

**Why the paragraph is then on no surface.**

- The Trash (`Queries.trash`, the block arm) leaves out a block whose placement died on the block's own stamp while `last_container_id` is NULL. That clause exists for a paragraph a structural undo took back, which must vanish; K2 has the same shape.
- The note's tray (`Queries.trayBlocks`) asks for `last_container_id = the note`.
- `restoreContainer` refuses a note that is not deleted.
- The cleanup sweep (`PurgeJanitor.collect`, the block arm) takes a dead block once the Trash's window has passed unless it is dead together with its note on one stamp. N is live, so K2 is collected and its words are removed for good.

**The root.** The exact-stamp rule knows a delete's victims by the stamp they share with their parent. A put-back clears that stamp from the parent, and nothing on any device then says that `s` was a delete of N that was undone. A row that turns up dead on `s` after the put-back has nothing to be matched against.

**A second road, with nothing typed on A** (VX-1334's cold read, M1's second script; read, not run). N's family is larger than one upload chunk. The chunk carrying N's own row lands and B goes offline before the rest is sent. A takes the delete, its cascade stamps every child, and direction 1 uploads those children dead. B puts N back and comes online: its children are live locally with a change waiting, the server's rows are dead, a delete wins, and N ends live with its paragraphs dead on `s`.

**A third road, read while tracing, not shown.** A put-back's own child that reaches a device before the note's live row does is stamped dead again by direction 2, because that device still holds the note dead. The upload order (`container` ahead of its children in the registry) keeps this from happening in a plain upload; it needs the note's row to be refused and sent again after its children landed.

**How she would meet it.** Deleting one note asks nothing and shows a toast with Undo, and that Undo is the Trash's own Put back. So: the phone is open with a paragraph typed and not yet sent; on the Mac she deletes that note and a few seconds later presses Undo; the phone synced in between. On the phone the note disappears and comes back without the paragraph she had just typed.

**The evidence.** VX-1334's builder wrote and ran the pin named in section 1. Its line, from that effort's record at `e5be4c3e8`: "7c with the reply heard is red and held for VX-1407 (2 known issues)", inside "Test run with 49 tests in 7 suites passed after 14.534 seconds with 50 known issues." It shows the paragraph is on no surface on either device. That the sweep later removes it is from reading `PurgeJanitor.collect`, not from a run. VX-1334's lead has not yet run the pin itself, so the ticket's evidence label stays Suspected. This effort ran nothing.

**The same gap under other things that are put back** (read, not run; the right column is what a writer is left with today):

| What is put back | What another device may have added in the gap | Where it ends |
|---|---|---|
| A note | A paragraph | On no surface; removed by the sweep. This ticket |
| A snippet group | A snippet | The same |
| A note | Its filing in a book, a tag on it, a reference, a lens | Dead under the live note: the note is not in that book and does not wear that tag. No words are lost. A book's own collecting does not seat it again, because a dead row for the pair reads as decided |
| A paragraph (`restoreBlock`) | A take, a comment | The take lists in the Trash as a take of a live block; the comment shows among the block's deleted comments. Both can be put back by hand inside the window |
| A book (`restoreReading`) | A note filed into it | The filing is dead: the note is not in the book. No words are lost |
| A tag (Undo Delete Tag) | The tag put on a note | The note does not wear the tag |

## 3. The design memo (amended in place after its cold read; the findings and their dispositions are in 3.11)

### 3.1 What she should get

When she puts a note back, every paragraph that was deleted along with it comes back with it, including one typed on another device that the device she is on had not received yet. Each returns where she typed it, with its takes and comments, on every device. If she deletes the note again instead, such a paragraph goes into the Trash with it and comes back with the next Put back. She does nothing more, and she is not asked to look anywhere.

This is about paragraphs, which is where words are lost. A tag, a place in a book, a reference or a lens added to the note on another device in the same gap is not brought back by this design (3.10 says why).

### 3.2 The options

**A. What a note's delete took follows the note (recommended).** The rule in one sentence: **when a delete of a note no longer stands, because the note was put back or because another delete's stamp replaced it, the paragraphs still dead on that delete's stamp are brought to where the note is now: live again if the note is live, onto the note's standing stamp if it is deleted on another.** Each device remembers the stamps of a note's deletes that no longer stand. It acts at two moments: when it learns that a delete no longer stands, for the paragraphs it holds; and when a paragraph arrives dead on such a stamp later.

- The paragraph returns into the note, in its place, on both devices, without her.
- It covers all three roads of section 2, and the note deleted on both devices or deleted twice (3.3, E9 and E10).
- Nothing is guessed. A paragraph is touched only when it is dead on exactly the stamp of a delete of its own note that this device knows no longer stands. Her own deletes carry their own stamps.
- It needs one small local-only table on each device (the class of `sync_row_seq` and VX-1334's `sync_sent`): a local migration, no column on the server, no lockstep event, the marker stays 16, nothing to deploy.
- It is a new rule in what sync does when rows arrive (a third direction of SyncSpec §7's orphan repair), so it is hers to rule.

**A without the table.** The first moment alone needs no record: when a note lands live, or dead on another stamp, over a local row dead on `s`, the local row is the evidence. That heals the first two roads once the device that holds the paragraph syncs again. What the table adds is the second moment: the paragraph returns on the device she pressed Put back on in that device's own next sync, without waiting for the other device, and it returns at all if the other device never syncs again. On the second road the note would otherwise stand with its paragraphs missing until then. The table is recommended for that; it is the smaller part of the build.

**B. The paragraph is filed where she can see it.** When a device's cascade takes a paragraph the deleting device never saw (directions 1 and 2 of the orphan repair), it also writes the note into that block's `last_container_id`. Nothing else changes. If the note is later put back without that paragraph, the paragraph lists in the note's tray and in the Trash as a deleted paragraph of that note, and Put back returns it to its place.

- A few lines in `Sync/Repairs.swift`. No table, no new occasion.
- She has to notice it and put it back by hand. Nothing in the app says today that something arrived in the Trash by sync, so without a new line of words she would not know to look, and the loss would only be delayed.
- The Trash's clock runs from the note's delete, not from when the paragraph was filed.
- On the second road the note comes back with most of its paragraphs sitting in the Trash, one row each.
- It is also a change to a §7 repair, so it is hers to rule too.

B's one write could also sit beneath A, as a surface for whatever A does not reach. It is not proposed: what A does not reach (3.6, D-9) needs both of her devices to stop syncing, and then nobody is left to read that tray.

**C. Leave it.** Recorded for completeness. The words are lost without a word.

### 3.3 The edges under A, enumerated

"Follows" below means: revived under a live note, moved onto the note's standing stamp under a dead one.

| # | Case | What happens under A |
|---|---|---|
| E1 | Section 2's script | On B the paragraph is revived in the download that brings its dead rows; on A in the download that brings the put-back. Each uploads; both end with the paragraph live in the note |
| E2 | The device she typed on never syncs again after uploading the paragraph dead | B has already revived it and uploaded it live. Nothing waits on that device |
| E3 | The device she put the note back on never syncs again after uploading the put-back | The typing device revives the paragraph when the put-back arrives |
| E4 | A third device that was offline through all of it | It holds the paragraph dead only until either upload above reaches it. It never saw the delete stop standing, so it does nothing itself |
| E5 | The family in several upload chunks (the second road) | Each download or refused upload that lands paragraphs dead on the stamp, under the live note, revives them in that same transaction |
| E6 | A paragraph's own child whose tombstone arrives after the paragraph came back (a block's tag, comment, lens pick and canvas position follow the placement in the upload order) | Revived at its landing, under its guard. The I10 rescue never meets an empty fan here, because this runs first |
| E7 | She deleted that paragraph, or another one, on purpose | Its own stamp. It stays deleted and lists in the tray and the Trash as today |
| E8 | A paragraph she undid (a structural undo of a mint) | Its own stamp. It stays gone |
| E9 | She deletes the note on both devices before they sync (the cold read's M1) | The device whose stamp loses sees its note land dead on the other stamp. The paragraphs only it held move onto that stamp and upload, so the whole family lies in the Trash on one stamp and one Put back, on either device, returns all of it |
| E10 | The note is put back and deleted again before the paragraph arrives | On a device that saw the put-back, the late paragraph moves onto the standing stamp at its landing. On a device that saw only the two deletes, it moves when the second stamp replaces the first. Either way it is in the Trash with the note |
| E11 | An AI client's `restore_note` is undone (that undo deletes the family again on the original stamp) | The note is dead on that stamp again, so the stamp stands and nothing is done; the whole family lies in the Trash on one stamp. If that undo's rows reach a device out of order, it may revive some and take them down again when the note's row lands |
| E12 | Another device deletes the note while this one puts it back | A delete wins, as today. The family is in the Trash |
| E13 | Her own delete whose reply was lost, then her put-back (VX-1334's P-1334-1) | Section 3.8 |
| E14 | A returning paragraph's child would break a live-unique rule (the same tag put on that block again since; the block placed again) | The row whose place is taken stays dead. Of several dead on the stamp for one place, the smallest id returns. Nothing throws (the cold read's B1) |
| E15 | A library copied, or restored from a backup | A copy carries the record, as it carries the upload queue. A backup older than the event does not have it: that device is E4's |
| E16 | A new device, or a first download | No record: E4's |
| E17 | A purge | The record leaves with the note's family. A paragraph purged before any device acted is gone; that needs both devices of E2 and E3 away for the Trash's window and the purge horizon |
| E18 | Two devices revive the same rows | Both upload. One upload is refused and merges to the other's bytes; the texts are equal, so no conflict take. If she typed in the returned paragraph in between, the ordinary rule for two devices' texts applies and nothing is lost |
| E19 | A paragraph she deleted on purpose AFTER the put-back, while an interrupted upload of the note's delete was still out (the cold read's m1) | The other device's older tombstone can replace hers, and the paragraph then returns. ACCEPTED AND NAMED, not built for: it needs an upload cut between chunks and a deliberate delete in that gap, and what she gets is a paragraph back that she can delete again |
| E20 | A paragraph's child arriving dead on the old stamp after its paragraph was moved onto another stamp | It stays on the old stamp. A comment then shows among that paragraph's deleted comments after a put-back; a block's tag is not returned. NAMED, not built for (finding it would need a scan of every placement) |
| E21 | An unrelated delete of a paragraph of the same note in the same millisecond as the note's delete, on another device | It would follow the note with the rest. Stamps are millisecond text |

### 3.4 What stays exactly as today

- A delete wins over edits; a paragraph typed into a note deleted elsewhere joins it in the Trash; directions 1 and 2 of the orphan repair; `merge`; every other §7 repair and its rank.
- What a local Put back returns: the rows that device holds on the note's stamp, by today's guards. In particular a filing a put-back once left out (a sealed book, a book moved to another wing) is not returned by any later put-back (the cold read's M2).
- The Trash's and the tray's listings, the purge, the wire, the server.
- What the app says, unless she asks for a line (section 4, P-1407-2).
- The note's own filings, tags, references and lenses, and the other parents of section 2's table (3.10).

### 3.5 Canon lines that change if she rules A (applied at the closeout, exactly as ruled)

SyncSpec §3 (the new local-only table) and §7 (the orphan repair's "two directions" become three; the repair order's sentence); AppSpec §7's local-only list and §9's one `restoreContainer` line; OperationContracts' `restoreContainer` and `restoreBlock` lines (the record; the twin rule for a paragraph's rows). Comments the change falsifies, corrected in the build's comment pass: the one on `isOwnDeleteMeetingAPutBack` ("what its cascade took does not come back with the parent alone") and the one in `LostReplyEdgeTests.swift` that calls the hole held. The dated narrative goes to `notes/AppSpecRecord.md`. If she rules B instead: SyncSpec §7's two directions gain the `last_container_id` write, and SurfaceContracts gains whatever line she words.

### 3.6 The build design under A (the architect's, to be built only inside her ruling)

A paragraph's rows, below, are: the block, its placement in the note, its takes, and the block's own children (comments, block tags, lens picks, its canvas position, its lineage edges).

**D-1 — the record.** Local-only, by a local migration whose number the stage coordinator grants at the build's kickoff (the next after VX-1334's `v1_41`):

```sql
CREATE TABLE sync_past_delete (
  table_name TEXT NOT NULL,   -- 'container' in this effort
  row_id     TEXT NOT NULL,
  stamp      TEXT NOT NULL,   -- a deleted_at this row carried and no longer carries, as stored
  PRIMARY KEY (table_name, row_id, stamp)
) WITHOUT ROWID;
```

A set per note. It follows `SyncSentSchema`'s shape, joins `SyncSchema.localOnlyTables` (which the plaintext export, the library classifier and the completeness walk read) and `LocalMachineryRecreation`'s map. The schema commit goes in before the code that uses it. A row leaves with its note's purge (`PurgeFamily.deleteLocal`). `resyncReinitialize` keeps the table: it is this library's own history, not the server's state. It grows by one row each time a delete of a note stops standing and by nothing else. It is only ever read for a row that is landing dead on that very stamp, so an old row costs nothing and decides nothing by itself.

**D-2 — who writes it.**

1. `restoreContainerRows`, the one body every local put-back of a container runs (the Trash's Put back, the delete toast's Undo, an AI client's `restore_note`, a book returning its notes, the redo roads that revive a container), inside its own transaction, for the note and for each saved version it brings back.
2. The apply, when a `container` row lands live over a local row dead on `s`.
3. The apply, when a `container` row lands dead on another stamp over a local row dead on `s`.

Writers 2 and 3 read the local row before the landing in `writeResolvedRow`, the mirror of the read direction 1 already makes for a row that was live. An operation writing a local-only table that only sync reads is new for `sync_`-named tables; the precedent for an operation recording a local-only fact in its own transaction is `mcp_comment_author`.

**D-3 — the follow, one body, for one paragraph.** Given a note N, a stamp `s` that no longer stands on N, and a block K:

- **N is live: revive.** K's placement in N that is dead on `s` (one row: the smallest id, if several), only if K is live or dead on `s` and has no live placement; K itself if it is dead on `s`; K's takes dead on `s`; each of K's children dead on `s` under its own guard: its other parent is live (the tag, or the tag's survivor after a fold; the lens; the container), and no live row already holds its place (the tag on that block; the pick of that lens for that block; the canvas position of that block in that container; the edge between those two blocks). Of several dead on the stamp for one place, the smallest id.
- **N is dead on another stamp: move.** K's placement in N dead on `s`, K if dead on `s`, and K's takes and children dead on `s`, all take N's standing stamp. Only where K is dead on `s` or already on the standing stamp. `updated_at` is left alone, as the cascade leaves it.

Every statement is tied to the block or the note by an indexed column: no list of every live placement or every block is built (the cold read's M3). The paragraph half of the local Put back (`restoreContainerRows`' placement and block statements, and `flipBlockCascadeTombstones`, which `restoreBlock` shares) moves onto this same body, so there is one copy of the guards, the local Put back stops reading the whole library (VX-1419), and a paragraph's own twin rows can no longer make it throw. The builder proposes the factoring and the architect rules it before that half is built. The existing Put back pins pass unmodified: that is the parity proof. The note-level statements of `restoreContainerRows` (filings, tags, references, lenses) are not touched (VX-1418 is theirs).

**D-4 — the two moments,** both post-batch, inside the apply transaction, on the download's pass and on a refused upload's pass alike (both run `runPostApplyRepairs`):

- **(1) A delete stopped standing in this batch** (D-2's writers 2 and 3): every paragraph of N still dead on `s` after the batch follows. The paragraphs are read through N's placements dead on `s` (the container prefix of `idx_cblock_order`). Once per event.
- **(2) A paragraph's row landed dead in this batch on a stamp `s` that is in the record for its note N, and N's own stamp is not `s`:**
  - a `container_block` row names N: its block's paragraph follows;
  - a `block` row landing dead over a live local row is read with its live placement before it lands: that paragraph follows;
  - a `variant`, `edge`, `block_tag`, `block_comment`, `lens_choice` or `canvas_layout` row whose block is live and placed in a live N after the batch: that one row is revived under its guard.

  A block inserted dead brings no candidate of its own: its placement's landing does.

The check in (2) is one primary-key read per distinct `(N, s)` of the batch, so an ordinary delete arriving under a note that was once put back costs that read and nothing more. The local put-back (writer 1) returns what it returns today and no more: it does not go back over earlier stamps.

**D-5 — where it runs among the post-batch repairs.** After the tag fold's settle and direction 1's sweep; before the I10 rescue, the dangling-pointer repairs and everything after them. `runPostApplyRepairs` computes its candidate blocks before direction 1 today and takes `touched` as a constant, so the follow feeds a variable copy and the candidates are computed after it: the revived rows join `blocksWithVariantChanges`, `blockIDs` and `placementIDs`.

**D-6 — every row it changes is uploaded.** Apply mode mutes the outbox triggers, so each changed row is enqueued explicitly. The pin is generic: after a follow, every synced row that differs from before it is in `sync_outbox`.

**D-7 — what it never does.** It never touches a row on a stamp that is not in the record for that row's own note. It never touches a note whose own stamp is `s`. It never writes the note's own row, its filings, tags, references or lenses, nor a purge intent. It changes nothing in `merge`, `meetServerRow`, directions 1 and 2, the purge, the Trash's or the tray's listing, the wire or the server, and it adds no face. Its two inexact edges are named: E19 and E21.

**D-8 — cost (P1).** Per batch: one indexed read per row landing dead in a paragraph's tables, one primary-key read per distinct `(N, s)`. Moment (1) reads the note's own placements once per event; moment (2) touches the batch's own blocks. A query-plan pin holds that no statement of the body scans a synced table. Nothing grows with the library.

**D-9 — what is not covered, said plainly.**

- A device with no record and no rows to witness (E4, E15, E16) relies on another device's upload.
- Rows already in this state when the fix ships: no record exists of earlier events, and such a row cannot be told from a paragraph she undid. They are removed on the Trash's usual clock.
- The note's own filings, tags, references and lenses, and the other parents (3.10).
- E19, E20, E21.

**D-10 — the evidence, each of a kind that is not the fix checking itself.**

1. **The failing replays first** (batch 0, each red on the tree as it stands and held as a known issue naming this ticket): the restoring device alone (the typing device never syncs again; the paragraph is live on the restoring device and on the server); the typing device alone; the second road with the reply heard; E6 (the take comes back plain, with no `rescued` label); E9 put back on each device (`aNoteDeletedOnBothDevicesKeepsTheParagraphOnlyOneOfThemHad`); E10; the record surviving a closed and reopened store.
2. **The twin replays** (E14), one per place: a block's tag, an edge, a lens pick, a canvas position, and two placements of one block dead on one stamp. Each ends with the round succeeding, one live row, both devices byte-identical. Their local forms (two rows for one place dead on a paragraph's stamp, then Put back of the paragraph and of the note) are red on today's tree if they throw as read.
3. **The existing pin** (`aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack`, the reply heard) becomes a plain expectation. A stricter expectation is added beside `canBeReached`, not in it: the paragraph is live in the note, at its position, with its text, on both devices. The helper itself is not rewritten.
4. **The pins that must not move,** green before and after: E7, E8, E11, E12, `writingIntoAConcurrentlyDeletedPostConvergesAndStaysRestorable`, and the cold read's one-device script for M2 (a note filed in a book; deleted; the book sealed; put back; the book unsealed; deleted and undone again: the note is not in the book).
5. **A randomized weave over one note,** written in batch 0 before the fix: on two devices, in any order, type a paragraph, delete a paragraph on its own, put one back from the tray, tag a paragraph and untag it, delete the note, put it back, sync either. Its oracle at rest looks both ways: both devices are byte-identical; if the note is live, every paragraph typed and never deleted on its own is live in it; if the note is dead, every such paragraph is dead with it on its one stamp; and a paragraph deleted on its own, with no delete of the note racing it, is dead. Red today on the seeds that cross a put-back or a second delete.
6. **Every pin ends** with both devices byte-identical, an empty upload queue, and VX-1334's invariant on `sync_sent`.
7. **The query-plan pin** of D-8, on the app's own SQLite.
8. **The whole core package,** then the hosted suites that drive real rounds on the Mac and the phone, at a stage window.

**D-11 — the batches, when the build starts.** Batch 0: the failing replays, the twins and the weave. Batch 1: the schema commit, the record's three writers, the body and the local Put back's move onto it, the two moments, the pins flipped. Batch 2, only if section 3.8's lift is ruled: lifting VX-1334's fourth condition for notes, with its pins. One implementer session each, then the review ladder over the whole diff by a reviewer who has read SyncSpec whole.

### 3.7 VX-1414, its cause as read, and what each option does to it

`restoreNoteVersion` (`Operations+NoteVersions.swift`) is one transaction: it saves a version of now from what this device holds; it stamps `last_container_id` on each block placed in the note, tombstones it (the cascade takes its takes and its placement on that stamp) and mints a purge intent for it; then it copies the chosen version's family into the note. Words typed on another device into one of those blocks, not yet synced, meet the block's tombstone there: the take's text rides its dead row (`merge`'s ride), uploads, and both devices end with the row dead and the words in it. The purge intent hides that block from the Trash and the tray at once, and the sweep removes it at the horizon. The saved version of now was copied before those words arrived. (A new paragraph typed on the other device is a new block; it arrives live in the restored note and is not lost.) The phone plan's sync review reached the same reading (`notes/plans/vm-271-plan-sync-review.md` section 2.2, cell 7), and so did this design's cold reader. No note is deleted and nothing is put back.

| Option | What it does in VX-1414's case | Does it close off a repair there |
|---|---|---|
| A | Nothing. The note is never dead, so no stamp of it stops standing, nothing is recorded, and neither moment fires | No. A repair there has to act on the purge intent, on the saved version of now, or on where late words land; A reads and writes none of those (`PurgeJanitor`, purge intents, `restoreNoteVersion`). If such a repair wanted a device to remember a version restore, that would be its own record; A's table names its rows by table and cannot be mistaken for it |
| B | Nothing. Those blocks already carry `last_container_id`, and the purge intent's fence hides them whatever it holds | No |
| C | Nothing | No |

What would close off a repair there is a change to the purge's block arm or to the purge intent's fence. None of the three options makes one.

### 3.8 VX-1334's open question (P-1334-1) under either answer, and whether its fourth condition can be lifted

That question is VX-1334's and is with her; this effort does not ask it again. The fourth condition of `meetServerRow` (`isOwnDeleteMeetingAPutBack`) keeps one case on today's road: her own delete, its reply lost, coming back while she has put the thing back. It has no test of which table the row is in: it covers a note, a paragraph, a book and a tag alike.

- **If she answers "as today":** the condition stays. Her returning delete lands, the note goes back to the Trash whole on its stamp, and A does nothing, because that stamp stands again. Her second Put back returns the family, and with A it also returns a paragraph another device's cascade took, whenever its rows arrive.
- **If she answers "the put-back stands":** for a note, what the condition guards against is what A closes, as far as words go. On the first road the other device's paragraph arrives dead on the stamp and moment (2) revives it on the restoring device, whose own `restoreContainer` wrote the record. On the second road the paragraphs land dead by `merge` over the restored rows and moment (2) revives them in the same transaction. The typing device acts at moment (1). The cold reader traced both of VX-1334's M1 scripts under this and found no paragraph left behind.

**So: under A the fourth condition can be lifted for `container` rows, and only for them** (the cold read's M4). It stays for a paragraph, a book and a tag put back, because A does not record or follow those: lifted there, a book put back after an unheard delete would lose a filing made elsewhere, a tag a wearing, and a paragraph whose upload was cut between chunks its placement, each of which today's road returns. Under B or C it cannot be lifted at all.

Two things VX-1334's lead should have before her answer is built on:

- The lift is a table test inside `isOwnDeleteMeetingAPutBack`, not its removal. VX-1334's pins 7c (the reply lost) and 7d flip; its tag pin (`herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag`) does not, and its D-5 need not come back.
- With the condition lifted for a note, a tag, a place in a book or a reference added on the other device in the gap is lost where today's road, by sending the note back to the Trash, returns it. That is the same thing A leaves when the reply was heard (3.10). It is not a loss of words.

The lift belongs after A is built, in this effort's diff, as batch 2, and only at her answer to P-1334-1. Until then the condition stays as VX-1334 ships it.

### 3.9 Review foci (written before any of it is built)

1. **D-7's claim.** Find a state where the follow revives or moves something she deleted on purpose, something a §7 repair retired on purpose (the Journal keeper, the dedupes, the furniture fold, the wing mend, OWNED exclusivity), or something a purge intent names.
2. **The record's life (D-1, D-2).** A delete that stops standing and is never recorded; a record that later matches something it should not; a library copied, reloaded, restored from a backup, or exported.
3. **The moments (D-4).** A road on which a paragraph is dead on a recorded stamp, under a note whose stamp is another or none, and neither moment ever fires: a row the local cascade took under a `merge`, a child arriving batches after its block, a stalled download, a refused upload's pass, a row deferred by VX-1334's rule.
4. **Two devices against each other.** Any pair that alternately revives, moves and kills the same rows, with the orphan repair's two directions in play. And E18's double upload.
5. **The order (D-5).** Each later repair that needs the changed rows in its scope and would not get them; each earlier one that should have run after.
6. **The body (D-3).** Each guard under the partial states only an apply can show. The move onto a standing stamp: anything it should not carry. The local Put back's move onto the body: anything it returned before and would not now, or the reverse.
7. **Uploading (D-6).** A row the follow changes that never reaches the queue.
8. **VX-1334's fourth condition (3.8).** With A built and the condition lifted for notes, does either of M1's scripts still leave a paragraph behind? Does anything in A depend on the condition being there?
9. **Cost (D-8).** Anything that grows with the library, or with the note on an ordinary sync.
10. **VX-1414 (3.7).** Whether the cause is read correctly, and whether anything in A or B closes off a repair there.
11. **The purge.** A paragraph purged between the event and the follow; a follow racing a sweep; the local-only purge road; the clock of a paragraph moved onto a later stamp.
12. **The choice between A and B,** and whether a simpler design than A gives the same outcome.

### 3.10 Outside this effort

**Left out on purpose, and why.** A tag, a place in a book, a reference or a lens added to the note on another device in the gap is not brought back. Those rows are different from a paragraph in two ways the cold read made plain: a put-back leaves some of them out by rule (a sealed book, a book moved to another wing, a tag deleted since), so bringing one back later can undo a decision; and each sits under a live-unique rule with a row she may have made again. No words are lost with them. What should happen to them is a design of its own.

**The other parents** of section 2's table: a take or a comment added to a paragraph that another device deletes and puts back; a note filed into a book that another device deletes and puts back; a tag put on a note while another device deletes the tag and undoes it. In none of them are words lost from every surface. The record of D-1 names its rows by table so that a later effort could use it for them without a second migration.

Both are ticketed at the closeout.

**Found by the cold read outside the design, ticketed now:** VX-1418 (Put back of a note fails when two devices each gave it the same tag, or filed it in the same book, before it was deleted; by reading) and VX-1419 (Put back of a note reads every block and every live placement in the library; by reading). A's build fixes VX-1419's paragraph half and, for a paragraph's own rows, the class of VX-1418; the note's tags and filings stay VX-1418's.

**Seen and left as it is:** after a put-back, a paragraph deleted on one device while another device's edited take of it is still dead on the note's old stamp comes back from the tray with that take dead until the I10 rescue returns it labelled `rescued`. It is today's behaviour too.

### 3.11 The cold design read: findings and dispositions (the architect, 2026-12-24)

One Opus reader (xhigh, no framing beyond the foci of the first draft) read sections 2 and 3 at `1dd5fcb2c` against SyncSpec in full and the code. Its file is `notes/plans/vx-1407/design-read-opus.md`, kept verbatim. **1 BLOCKER · 4 MAJOR · 4 MINOR · 2 NIT, none speculative.** It ran no build and no test (the machine's builds were rationed); it checked the live-unique index and the query plans on a plain SQLite session, not the app's. Nothing is built, so no finding has a red run behind it; each names its pin, and batch 0 builds those pins. All twelve foci were answered. Its clean bill: section 2's mechanism step by step and the three listings that miss the row; the second and third roads; that a container landing live over a local dead row is always a put-back; E6's upload order and running before the I10 rescue; that every local road that revives a note passes through `restoreContainerRows`; no lockstep event; VX-1414's cause; and that A is the right one of the three.

The first draft had the apply run the Put back's own statements for the whole note, and had every put-back go back over every remembered stamp. Both are gone. What changed, finding by finding:

| # | Finding | Disposition |
|---|---|---|
| B1 | The Put back's statements have no guard against a live twin, because under a dead note none can exist. Run under a live note they break a live-unique index, the apply rolls back, and that device's sync fails on every round | **ACCEPTED; the design changed.** The follow has its own body with a twin rule per place (D-3, E14), and covers a paragraph's rows only. The twin replays are D-10's item 2. The same throw as it exists today on a local Put back, for the note's tags and filings, is VX-1418 |
| M1 | A delete's stamp can also be replaced by another delete's (the note deleted on both devices; put back and deleted again), and the paragraph is then lost as before | **ACCEPTED; it is part of the rule.** The record holds every stamp that no longer stands, D-2 gains its third writer, and a paragraph on such a stamp under a dead note moves onto the standing stamp (D-3, E9, E10). It is in what is put to her |
| M2 | A record that never expires, with "complete every remembered stamp", brings back at a later put-back what an earlier one left out by rule | **ACCEPTED.** No put-back goes back over earlier stamps. The record is read only for a row landing dead on that very stamp; moment (1) runs once per event; the local Put back is unchanged. The note's filings and tags are out of the follow altogether (3.10), which also removes the cross-device form. Its one-device script joins the pins that must not move |
| M3 | "Nothing grows with the library" is false of the reused statements: two of them list every block and every live placement, one scans every lens pick, and the widened child flip ran for every live block once per refused chunk | **ACCEPTED.** The body's statements are tied to the block or the note (D-3), children are revived only for the batch's own blocks (D-4), and a query-plan pin holds it (D-8). The local Put back moves onto the same body. What remains of today's cost is VX-1419 |
| M4 | The fourth condition covers a paragraph, a book and a tag as well as a note; lifted whole, it would lose what A does not follow | **ACCEPTED.** 3.8: a lift for `container` rows only, as a table test, with the reader's two scripts as batch 2's pins. VX-1334's lead is told |
| m1 | Something she removed after the put-back can take the old stamp, by a dead row meeting a dead row, and come back | **ACCEPTED AS A NAMED EDGE, not built for** (E19). The reader's fix needs the row's stamp from before the landing restored after `merge`; the half that could be built cheaply does not hold against the other device's own revival. It needs an interrupted upload and a deliberate delete in that gap |
| m2 | The ownership pass and the purge-intent void write rows the first draft's upload rule and pin would not see | **MOOT.** The follow writes no filing and no intent (D-7). The pin is the reader's generic one (D-6) |
| m3 | The evidence would not have seen B1, M2 or m1 | **ACCEPTED.** D-10: the weave tags and deletes on its own and its oracle looks both ways; the twins; M2's script |
| m4 | The options left out A without the table and did not say what the table buys; B's write could sit beneath A | **ACCEPTED.** 3.2 names both, with the reason for each choice |
| n1 | Canon lines and comments missing from 3.5 | **ACCEPTED.** 3.5 |
| n2 | D-5's scopes named loosely; the candidates are computed before direction 1 | **ACCEPTED.** D-5 |
| Focus 3 | A take that comes back labelled `rescued` after a paragraph is put back from the tray | **RECORDED** in 3.10 as today's behaviour |

**Runs the reader named as owed, for batch 0:** the existing pin seen red by this effort; the local twin case on today's tree; the both-devices script on today's tree; the query plans on the app's own SQLite.

## 4. Her rulings

**VX-1407 is the next sync effort (2026-12-24, 02:36).** Her words: "I agree with this being made high priority and being the next sync slot".

**The design read may start (2026-12-24, 06:09).** Her words: "and yes to the design read for 1407".

Nothing else is ruled. The repair itself is hers to rule: the ticket calls it "a new apply-time repair, so hers to rule".

**P-1407-1 and P-1407-2 — to be asked once the amended design has been read cold again.** P-1407-1: which of A (with or without its table), B and C. P-1407-2: under A, whether the app says anything when a paragraph returns this way. Their wording as put to her is recorded here when they are asked.

## 5. What starts the build

All three, and none is met:

1. she has said yes to the repair itself and answered the design's other questions (section 4);
2. VX-1334's lead has said nothing further is owed in the `Sync/` slot;
3. the stage coordinator has handed the slot to this effort.

## 6. Environment traps

The design read builds nothing and runs nothing. If a filtered headless test is ever wanted before the build, the stage coordinator is asked for a place among the builds first, and only `taskpolicy -b swift test --filter …` runs, in this worktree, with any probe kept out of the branch. When the build starts, its briefs carry VX-1334's section 6 as it stands on this branch then, with this effort's worktree, branch and claim name (`vx-1407`) in place of that one's.

## 7. Binding principles — the 13b constitution, P-1…P-9 (copied byte-verbatim from the `/architect-phase` skill; binding in every batch, with the skill's applying notes)

- **P-1 — One capability registry.** Every user-facing act is declared
  exactly once: verb, scope (block/take/post/book), per-mode availability
  rule, its doors (menu / context / bar / shortcut / palette), and its
  refusal copy. Surfaces render their doors FROM the registry; gating is
  data, never per-view if-statements. A registry-walk test asserts every
  declared door exists and every rendered door is declared. This kills the
  D3/D4 class structurally — the capability matrix stays green by
  construction instead of by audit.
- **P-2 — Fire-and-DO (R115).** A rendered door either performs the act —
  including any mode-switch choreography, done visibly for the user — or
  delivers the operations layer's real refusal. A door that can never act in
  its context isn't rendered. Lecture-and-redirect is retired.
- **P-3 — One text surface, one liveness authority.** ONE TK2 surface
  component (live + read modes; one measurement brain — the width-gated
  remeasure; the shared canary) that every pane composes; the live editor
  core's identity machinery (`BlockRangeIndex`, crystallization) becomes its
  live mode, not a sibling implementation. "What text does this pane show,
  and is it live" is answered by ONE pure, unit-tested authority
  (`PaneTextAuthority`); views never re-derive it. Its invariants stated as
  code: exactly one live pane; the live pane is buffer-authoritative; read
  panes are projection-authoritative once caught up.
- **P-4 — Broadcasts carry signals, never decisions.** NotificationCenter
  may announce that something happened (mode changed, post opened); no
  listener derives business state or availability from a broadcast, and no
  flow's correctness depends on broadcast ordering. Cross-feature flows
  route through composition. (Stage 0's survey enumerates today's
  notification bus; Stage 1 disciplines it.)
- **P-5 — The friction doctrine (R116).** Repeated pushback against a rule
  marks an under-architected feature. The response is never another patch:
  write the feature's DESIGN MEMO — intended behavior whole, edge cases
  enumerated on paper, refusal wordings, undo story — get the author's
  rulings on the product-flavored edges, then build to the memo. Happy path
  ships first, but the edges are *decided at design time*, not discovered by
  the author. First two memos owed: **merge** and **the W ceremony**.
- **P-6 — The tutorial is the executable spec (R113).** The guided tutorial
  flow is the contract for every happy path. It stays green — automated
  where the harness allows, screenshot-walked otherwise — and any change
  that breaks a tutorial step is a regression by definition.
- **P-7 — Find bugs before she does.** Every layer keeps a proactive
  harness: the ops-layer soaks (exist), the board/view-model invariant soak
  (Stage 1), the registry walk (P-1), the per-batch scripted screenshot
  walkthrough. Red-on-old stays absolute: no bug-class fix without a pin
  that fails on the pre-fix code.
- **P-8 — Standing law, consolidated.** P1–P3 performance invariants bind
  the rebuilt layer exactly as they bind the substrate (invalidation ∝
  realized rows; one live editor; virtualized long views). Overlays, never
  rendering attributes. Chrome `fixedSize` texts always carry a `lineLimit`
  (the b6dae25 class). `Theme/VoiceControls.swift` is THE chrome vocabulary.
  Complexity lives in the store; restraint lives in the UI.
- **P-9 — No god objects in the frontend either.** A view model mixing
  board layout, text authority, and gesture routing splits by concern
  (`TakesViewModel` at 890 lines is the standing counterexample). Same
  hygiene rule as the substrate, applied where it was being waived.

**This effort adds:** the fix changes no door and adds none, so P-1, P-2, P-3, P-6 and P-9 bind only by exclusion: nothing user-facing is touched. P-4 has no purchase: the engine reads rows, never a broadcast. **P-7 is this effort's spine:** the failing replays come first, the randomized test is the independent oracle, and red-on-old is absolute. **P-5 is why section 3 exists:** the rule was written down whole, with its edges, before any line of it is built, and the build follows her ruling on it. P-8: cost stays with the rows of one upload call and one download, never the library.

## 8. LIVE STATUS and ledger

| # | Piece | Status |
|---|---|---|
| 0a | Workspace: the worktree, the branch pushed, the in-flight row on `main`, the ticket In Progress, announced to the stage coordinator as a design read holding no slot | DONE (2026-12-24) |
| 0b | Preflight reading | DONE — the loaded canon; SyncSpec whole; the sync post-mortem; the resiliency protocol; OperationContracts whole; the Trash's and the tray's lines of SurfaceContracts; QUESTIONS #143; VX-1334's record (the sections of section 1) and its cold read's M1; `Sync/Merge.swift` whole; `Sync/Repairs.swift` (the landing, both orphan directions, the post-batch order, the victims' sweep); the download's row loop; the test; `Queries/Trash.swift`'s listing; the tray's listing; the sweep's collection; `deleteContainer` and `restoreContainer`; `deleteBlock` and `restoreBlock`; the cascade triggers; `restoreNoteVersion` and the phone plan's sync review section 2.2 cell 7 |
| 0c | The mechanism written (section 2) | DONE — it matches the ticket; two further roads read |
| 0d | The design memo (section 3) | DONE — first draft at `1dd5fcb2c`, amended in place after its cold read |
| 0e | The cold read of the first draft by a fresh `opus-reviewer` that had read SyncSpec whole | DONE — 1 BLOCKER · 4 MAJOR · 4 MINOR · 2 NIT; its file kept verbatim (`notes/plans/vx-1407/design-read-opus.md`); every finding answered in 3.11; VX-1418 and VX-1419 filed from it |
| 0f | A second cold read, by another fresh `opus-reviewer`, of the amended design (the first found a blocker and the design changed shape: a body of its own, a paragraph's rows only, and the move onto a standing stamp are things no reader has seen) | NOT STARTED |
| 0g | Her questions put to her (P-1407-1, P-1407-2), in plain chat and on her questions page | NOT STARTED — after 0f, so that nothing has to be taken back |
| 0h | The stop: two lines to the wave's coordinator with this file's path | NOT STARTED |

**Merges taken from `vx-1334-lost-reply-change`:** the branch was made at `bd05f815d`; `e5be4c3e8` taken in on 2026-12-24 (that effort's record only; no source file changed).
