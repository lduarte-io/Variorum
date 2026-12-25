# VX-1407 — a paragraph typed on one device into a note the other device deletes and then puts back is not lost

**STATUS: RESTING (2026-12-24, at her word). The design read is done, nothing is built, and the design in section 3 is not to be built.** She chose the behaviour, questioned the rule, and after a review of row sync leans to a different rule, which is VX-1443 and waits for a conversation she wants to have. Branch `vx-1407-put-back-keeps-words`, worktree `~/dev/variorum-vx-1407` (the Pro), made from `vx-1334-lost-reply-change` and never merged. This effort holds no `Sync/` slot and no stage claim, and nothing of it runs.

## FOR A LATER READER

*Written 2026-12-24 at 23:35, when the effort came to rest. Read this in place of the file; everything below is the day's working record.*

**The bug.** Deleting a note writes a "deleted" mark on the note and on every row under it, on one shared time stamp, and each mark syncs as a row of its own. Put back clears the marks that device holds, row by row; no other device is told "this note was put back". So a row another device marked, or marks late, stays deleted under a live note (section 2; `Sync/Repairs.swift` `writeResolvedRow`, `Operations+Container.swift` `restoreContainerRows`).

**Shown by a test** (two test devices, a test double of the server; never a real device):

- VX-1407, a paragraph typed on the other device ends in neither the note nor the Trash: `LostReplyEdgeTests/aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack` on VX-1334's branch, "Test run with 1 test in 1 suite passed after 0.409 seconds with 2 known issues."
- VX-1431, a note deleted, put back and then edited before the other device syncs ends empty on both, its paragraphs alive on no screen: this effort's throwaway test on the 1.7 commit `a5b970bd1`, "Test run with 1 test in 1 suite failed after 1.917 seconds with 16 issues.", its control whole.

Everything else here is read from code unless a test is named beside it.

**Her rulings, all 2026-12-24.**

- About 15:15: "comes back by itself is the only thing that makes sense from a product perspective" and "I don't think that we should contort ourselves unnecessarily."
- About 22:57, after a review of row sync: "I do think that we should do the one mark per delete if both of them rank it first" and "i feel like I need to talk this through with another session later."
- About 23:31, on building a small repair for the emptied note first: "let's pause on further changes. you can make this a high priority ticket, but since more changes are coming, I don't see the need for this urgently and this wave already has a lot going on."

The earlier ones are in section 4.

**Where it rests. Nothing is built.**

- The behaviour is ruled: what went down with a note comes back with it, by itself.
- The rule is not. She leans to "one mark per delete" (a delete marks only the thing she deleted; what is inside hides and returns with it): **VX-1443**, Needs Lillian, its design not commissioned. Two readers who built none of sync each reached it before reading this effort's side; they differ on how it is stored.
- **Section 3 is the design that was not built** (a per-device record of undone deletes, with special readings where rows meet). Three cold reads each found a blocker or majors in its newest text (3.11 to 3.13). Use it as a map of the cases; do not build from it.
- **VX-1431** is High with no fix. A small repair was written up and not read or built; it does not close the case when the note's row and its contents arrive in two downloads (section 8, the 19:39 entry).
- **VX-1407** is Needs Lillian; one mark per delete would cure it.

**Read first**, with the planning records of the wave of 2026-12-23, outside this repository: the review's one page for her; the two readers' pages and replies; this effort's page on the small repair; the 26 cases (thirteen from this effort, thirteen from VX-1334), each with its steps, what she sees, where her words end and whether it was run.

**If the rule's design is commissioned:** tests first, each of the 26 cases a failing test before any fix; and it settles how the rule is stored, libraries holding deletes whose kind cannot be told, whether the cleanup can erase a put-back another device already had accepted, and what stays uncured after a lost reply. It changes what a delete mark on a row inside something means on the wire: a SyncSpec §12 event.

**Tickets filed here:** VX-1431, VX-1420 (High), VX-1418, VX-1421 (Medium), VX-1419 (Low). Neighbours: VX-1436, VX-1437, VX-1440 (from VX-1334), VX-1414.

**The branch** is never merged. It holds this record and three cold-read files under `notes/plans/vx-1407/`, and no code.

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

**A third road, with nothing typed on A, and an everyday one** (the third cold read's B1; read, and probed by this effort: section 8). The server's feed holds each row once, at its newest sequence number. So when the note's own row is changed again after the put-back, by a rename or by typing anywhere in the note (typing stamps the note's row), that row moves behind its paragraphs in the feed.

1. B deletes N and uploads. A syncs: N and its family are dead on `s` there.
2. B puts N back and uploads.
3. B renames N, or types in it, and uploads.
4. A syncs. Each placement, filing, tag, reference and lens of N arrives live while A still holds N dead, so direction 2 of the orphan repair stamps it dead on `s` and queues it. The blocks and takes land live: a block has no parent the repair checks. Then N lands live.
5. A uploads those rows dead, and B takes them.

Both devices end with N live and empty: its paragraphs are live blocks with no place in any note and no remembered note, which no surface lists; and N is out of its books and without its tags. The only condition is that A did not sync between steps 2 and 3. Those blocks are live, so the sweep never takes them: the words stay in the library, out of reach. The first draft of this section said this road needed a refused upload. That was wrong.

**How she would meet it.** Deleting one note asks nothing and shows a toast with Undo, and that Undo is the Trash's own Put back. The first road: the phone is open with a paragraph typed and not yet sent; on the Mac she deletes that note and a few seconds later presses Undo; the phone synced in between. On the phone the note disappears and comes back without the paragraph she had just typed. The third road needs less: she deletes a note on the Mac, the phone syncs at some point while the note lies in the Trash, and later she puts the note back and goes on writing in it before the phone syncs again. The note then empties on the phone, and at the phone's next upload on the Mac too.

**The evidence.**

- **The first road.** VX-1334's builder wrote the pin named in section 1, and VX-1334's lead ran it itself on 2026-12-24 at 08:45 on the committed sources of that branch: "Test run with 1 test in 1 suite passed after 0.409 seconds with 2 known issues." The two known issues are the pin's held expectation, one per device, with the reply heard; the case with the reply lost has none. So the paragraph can be reached on neither device after the put-back, and the ticket's evidence is Confirmed. That the sweep later removes it is from reading `PurgeJanitor.collect`, not from a run.
- **The third road, probed by this effort** on 2026-12-24 (a throwaway test on the two-device harness, never committed; one place among the machine's builds, granted by the stage coordinator). Three cases in one test, each with a note of two paragraphs, filed in a book and tagged: B deletes it and A sees the delete; B puts it back and uploads; then B does nothing (the control), or renames the note, or types in it, and uploads; only then does A sync again. On this branch at `bd4c7bc7a`: "Test run with 1 test in 1 suite failed after 2.969 seconds with 16 issues." On the 1.7 release commit `a5b970bd1`, in the same worktree: "Test run with 1 test in 1 suite failed after 1.917 seconds with 16 issues." On both, the control recorded no issue and ends whole on both devices; the rename and the typing case recorded 8 each: after A's first sync, and at rest on both devices, the note is live, both paragraphs' places in it are deleted, the note's place in its book and its tag are deleted, and both paragraphs' blocks are live. So this is the released code's behaviour. It is VX-1431.
- **Where the emptied note's paragraphs are, probed the same day** (a second throwaway test, the rename case, on this branch; "Test run with 1 test in 1 suite passed after 0.274 seconds."; it prints, it expects nothing). Before anything, a search for a word of the second paragraph finds one passage on each device (the control). Once the note has emptied, on both devices: neither paragraph is in the Trash's listing (`Queries.trash`), in the note's tray (`Queries.trayBlocks`) or among the note's preserved originals (`Queries.preservedOriginals`); the same search finds no passage; and the sweep's collection forty days on (`PurgeJanitor.collect`) holds neither the blocks nor their placements. A second delete of the note and a second Put back change none of that. Not probed: whether deleting the emptied note and leaving it deleted would let a later purge take those blocks with it.
- **The second road and the other forms** (words typed into a shared paragraph, a note deleted on both devices) are from reading, by this effort and its cold readers. None was run.

**The same gap under other things that are put back** (read, not run; the right column is what a writer is left with today):

| What is put back | What another device may have added in the gap | Where it ends |
|---|---|---|
| A note | A paragraph | On no surface; removed by the sweep. This ticket |
| A snippet group | A snippet | The same |
| A note | Its filing in a book, a tag on it, a reference, a lens | Dead under the live note: the note is not in that book and does not wear that tag. No words are lost. A book's own collecting does not seat it again, because a dead row for the pair reads as decided |
| A paragraph (`restoreBlock`) | A take, a comment | The take lists in the Trash as a take of a live block; the comment shows among the block's deleted comments. Both can be put back by hand inside the window |
| A book (`restoreReading`) | A note filed into it | The filing is dead: the note is not in the book. No words are lost |
| A tag (Undo Delete Tag) | The tag put on a note | The note does not wear the tag |

## 3. The design memo (amended in place after each of its two cold reads; the findings and their dispositions are in 3.11 and 3.12)

### 3.1 What she should get

When she puts a note back, it comes back as it stood on the device she is on, and with every paragraph that was deleted along with it on another device: one typed there that this device had not received yet, and words typed there into a paragraph both devices already had. Each paragraph ends where she typed it, with its takes and comments, on every device. If she deletes the note again instead, such a paragraph goes into the Trash with it and comes back with the next Put back. She does nothing more, and she is not asked to look anywhere.

Three things this does not promise, each said in 3.10: a tag, a place in a book, a reference or a lens that only the OTHER device had given the note; a paragraph moved out of the note on one device while the other deleted the note (VX-1420); and words typed into a shared paragraph may come back beside a conflict take.

### 3.2 The options

**A. A delete of a note that no longer stands deletes nothing more (recommended).** Each device remembers the stamps of a note's deletes that no longer stand on it, because the note was put back or because another delete's stamp replaced the first. Such a stamp is called past. The rule acts in two places:

- **Where rows meet.** A past stamp is read as no stamp, on whichever side it sits, and the rows then meet by today's rules. So a row arriving deleted on a past stamp does not delete what is live here, a row she deleted here later keeps her own stamp, and a row this device holds dead on a past stamp meets the server's live row as the live row it was. Words riding on either row are kept by the rule for two texts.
- **After the rows have landed.** A paragraph left dead on a past stamp, because it arrived that way or because this device was holding it when the stamp stopped standing, is brought to where its note is now: live again if the note is live, onto the note's standing stamp if the note is deleted on another.

What it gives:

- The paragraph returns into the note, in its place, on both devices, without her.
- It covers all three roads of section 2. On the second road the note also keeps its own places in books, its tags, references and lenses, which it loses today.
- Nothing is guessed. A row is only ever protected or brought back when it is dead on exactly a past stamp of its own note. Her own deletes carry their own stamps.
- It needs one small local-only table on each device (the class of `sync_row_seq` and VX-1334's `sync_sent`): a local migration, no column on the server, no lockstep event, the marker stays 16, nothing to deploy.

What it costs:

- It is a new rule in what sync does, in two places canon names: how a deleted row meets a live one (SyncSpec §6, "Tombstone wins over edits") and the orphan repair (§7). So it is hers to rule.
- **It is keyed on what one device remembers, and sync has refused that kind of rule before.** SyncSpec §7 says of the daily Journal that "a history-keyed rule would run unevenly", and that effort's record calls such a rule one "applied by some devices and not others". This rule differs in the one way that matters: a device that does not remember does not choose a different answer, it does what it does today, and the device that does remember uploads the result, so every device ends on one outcome. What stays true of the objection is 3.6's D-9: if no device that remembers ever syncs again, the outcome is today's.

**A without the table.** A device that holds a paragraph dead on `s` needs no record at the moment its note lands live, or dead on another stamp: the local row is the evidence. That alone heals the first two roads once that device syncs again. The table adds everything that happens later or elsewhere: the paragraph returning on the device she pressed Put back on in its own next sync, the note keeping its books and tags on the second road, and words typed into a shared paragraph being kept. The table is recommended.

**A with the record on the server.** The stamps could ride the note's own synced row, so that every device knew them alike and the objection above fell away. That is a lockstep event (a mirror column, the marker moved, a deploy at her window, every device updated first) and a new merge rule for that column, since two devices adding stamps would each drop the other's under today's rule. Not proposed: it buys the third device of E4, which the other two devices' uploads already serve.

**B. The paragraph is filed where she can see it.** When a device's cascade takes a paragraph the deleting device never saw (directions 1 and 2 of the orphan repair), it also writes the note into that block's `last_container_id`. Nothing else changes. If the note is later put back without that paragraph, the paragraph lists in the note's tray and in the Trash as a deleted paragraph of that note, and Put back returns it to its place.

- A few lines in `Sync/Repairs.swift`. No table, no new occasion.
- She has to notice it and put it back by hand. Nothing in the app says today that something arrived in the Trash by sync, so without a new line of words she would not know to look, and the loss would only be delayed.
- The Trash's clock runs from the note's delete, not from when the paragraph was filed.
- On the second road the note comes back with most of its paragraphs sitting in the Trash, one row each, and without its books and tags.
- Words typed into a shared paragraph are still destroyed in one order of events (E22).
- It does nothing for the third road: there the placement is what dies and the block stays live, so the paragraph would list as a preserved original of a note that is still empty.
- It is also a change to a §7 repair, so it is hers to rule too.

B's one write could also sit beneath A, as a surface for whatever A does not reach. It is not proposed: what A does not reach (D-9) needs both of her devices to stop syncing, and then nobody is left to read that tray.

**C. Leave it.** Recorded for completeness. Words are lost without a word, and on the third road a note she put back and went on writing in can empty on both devices.

### 3.3 The edges under A, enumerated

| # | Case | What happens under A |
|---|---|---|
| E1 | Section 2's script | On B the paragraph is revived in the download that brings its dead rows; on A in the download that brings the put-back. Each uploads; both end with the paragraph live in the note |
| E2 | The device she typed on never syncs again after uploading the paragraph dead | B has already revived it and uploaded it live. Nothing waits on that device |
| E3 | The device she put the note back on never syncs again after uploading the put-back | The typing device revives what it holds when the put-back arrives, a take or a comment it had added to a shared paragraph included |
| E4 | A third device that was offline through all of it | It holds the paragraph dead only until either upload above reaches it. It never saw the delete stop standing, so it does nothing itself |
| E5 | The family in several upload chunks (the second road) | The other device's tombstones arrive on a past stamp over rows that are live on the restoring device. The stamp is read as none, so those rows stay live: its paragraphs, and its filings, tags, references, lenses and picks. Each uploads again |
| E6 | A paragraph's own child arriving dead on the past stamp after the paragraph came back | A row that is live here stays live. One that is not here yet lands dead and is revived after the batch, under its guard. The I10 rescue never meets an empty fan here, because this runs first |
| E7 | She deleted that paragraph, or another one, on purpose | Its own stamp. It stays deleted and lists in the tray and the Trash as today |
| E8 | A paragraph she undid (a structural undo of a mint) | Its own stamp. It stays gone |
| E9 | She deletes the note on both devices before they sync | The device whose stamp loses sees its note land dead on the other stamp. Every paragraph it holds dead on its own stamp, wholly or in part (a paragraph the other device already had, a take or comment only this device had), moves onto the standing stamp and uploads. One Put back, on either device, then returns every paragraph. If the standing stamp is already older than the Trash's window, the note has left the Trash, as today, and the paragraph leaves with it |
| E10 | The note is put back and deleted again before the paragraph arrives | A late row on the first stamp does not replace a row already on the second; a paragraph not here yet lands and moves onto the standing stamp. A device that saw only the two deletes moves what it holds when the second stamp replaces the first. Either way every paragraph is in the Trash with the note |
| E10b | E10 reached by a lost reply (VX-1334's third review round, by reading; its two pins are held there naming this ticket): she deletes a note, the reply is lost, she puts it back and deletes it again before the next sync | Under VX-1334's rule her first delete comes back as her own upload and the second stamp stands for every row this device knew; what the other device's cascade took is on the first stamp. With the record (her own put-back wrote it): a paragraph this device does not have lands and moves onto the standing stamp (F-2), and where the first delete was cut after the note's own row, the other device's tombstones of rows this device holds on the second stamp are not deletes, so those rows keep the second stamp (M-1), the note's books and tags among them. One Put back returns all of it. With part 1 of D-11 alone there is no record on this device: the other device moves the paragraphs onto the second stamp when the note's row reaches it, so they return after that device has synced; in the cut case the note's own books, tags, references and lenses stay on the first stamp on both devices and one Put back returns the note without them. That is a gap of the time between the two parts, not of words |
| E10c | Words typed on the other device into a paragraph both hold, then the note deleted, put back and deleted AGAIN before the next sync (from VX-1334's third review round; traced further by the architect on 2026-12-24; run by nobody). No lost reply is needed | Today, by reading: the other device's words ride its dead take on the first stamp; this device's take is dead on the second stamp with the old text, and it has a change waiting only because the put-back and the second delete touched it. Two dead rows meet, the text is their only difference, and today's rule keeps the LOCAL text, so the other device's words are overwritten on both devices. This is the ratified corner of QUESTIONS #143(a) (a row with a change waiting whose text is not the change) by a new way in. Under A: the local row keeps the second stamp and its text, and the other device's text is kept beside it as a conflict take dead on that same stamp, so the next Put back returns both (M-1). **OPEN: this arm of M-1 was written after the third cold read and has been read by no one** |
| E11 | An AI client's `restore_note` is undone (that undo deletes the family again on the original stamp) | The note is dead on that stamp again, so the stamp stands and nothing is done; the whole family lies in the Trash on one stamp. If that undo's rows reach a device out of order, it may keep some live and take them down again when the note's row lands |
| E12 | Another device deletes the note while this one puts it back | A delete wins, as today. The family is in the Trash |
| E13 | Her own delete whose reply was lost, then her put-back (VX-1334's P-1334-1) | Section 3.8 |
| E14 | A returning paragraph's child would break a live-unique rule (the same tag put on that block again since; the block placed again) | The row whose place is taken stays dead. Of several dead on the stamp for one place, the smallest id returns. Nothing throws |
| E15 | A library copied, or restored from a backup | A copy carries the record, as it carries the upload queue. A backup older than the event does not have it: that device is E4's |
| E16 | A new device, or a first download | No record: E4's. A device with an empty record pays one read per download and nothing per row |
| E17 | A purge | The record leaves with the note's family. A paragraph purged before any device acted is gone; that needs both devices of E2 and E3 away for the Trash's window and the purge horizon. A block that a live purge intent names is never revived |
| E18 | Two devices revive the same rows | Both upload. One upload is refused and merges to the other's bytes; the texts are equal, so no conflict take. A change of position or label made in between can lose by the ordinary rule for two devices changing one row (VX-1279) |
| E19 | After the put-back she removes a paragraph from the note on purpose (a delete, a merge, a divide, a version restore, Delete Now), and the other device's older tombstone of it arrives | Her row stands as she left it, on her own stamp, and uploads again; the paragraph does not come back. Words she typed in it before removing it ride her row, as today. An earlier wording of M-1 had one residue here: where her act had written the note into the block's `last_container_id`, the server's row won that column. Under M-1 as it now stands the local row keeps the note it remembers, so this residue is gone; VX-1421's own shape, with no put-back in it, stays that ticket's |
| E20 | A paragraph's child arriving dead on the old stamp after its paragraph was moved onto another | It moves too: its block's placement is found by `idx_cblock_dead_block` |
| E21 | An unrelated delete of a row of the same note in the same millisecond as the note's delete, on another device | It would be treated as that delete's. Stamps are millisecond text |
| E22 | Words typed on A into a paragraph both devices hold, not yet sent; B deletes the note; A takes the delete (the words ride the dead take); B's put-back reaches the server before A's upload does (the second cold read's M3; today those words are in no row afterwards) | A's refused upload waits for the download. The download lands the note's put-back first (D-2), so the stamp is past by the time the take meets the server's live row, and A's take is read as the live row it was: the server's text keeps the row and A's words stand beside it in a conflict take. Nothing is destroyed |
| E24 | The third road: the note's own row changed again after the put-back, so it follows its family in the feed | The put-back lands first, whatever its place in the feed (D-2), so nothing arrives under a dead note and nothing is stamped. If the download stalls before the note's row, direction 2 stamps the placements as today, and when the note lands they are revived (F-1); the note's filings and tags, stamped the same way, come back with the restoring device's next upload (M-1) |
| E25 | The note was sealed after the put-back | Rows return as for any note: sync does not enforce a seal, as today |
| E23 | The same as E22, with A's upload landing first | On B the take arrives dead on the past stamp, with A's words, over a live take with the old ones. Read as live, it meets B's take by the rule for two texts: A's words take the row and the old ones stand beside them in a conflict take. So in E22 and E23 both texts are kept; which one ends as the conflict take depends on the order |

### 3.4 What stays exactly as today

- A delete that stands wins over edits; a paragraph typed into a note deleted elsewhere joins it in the Trash; directions 1 and 2 of the orphan repair; every other §7 repair and its rank.
- How the note's own row meets the server: today's rule and VX-1334's. This design never reads a stamp as past for the note's own row.
- What a local Put back returns: the rows that device holds on the note's stamp, by today's guards, plus one thing it does not do today: the takes and children still dead on the stamp under a block that is already live. A filing a put-back once left out (a sealed book, a book moved to another wing) is not returned by any later put-back.
- The Trash's and the tray's listings, the purge, the wire, the server.
- What the app says, unless she asks for a line (section 4, P-1407-2).

### 3.5 Canon lines that change if she rules A (applied at the closeout, exactly as ruled)

- SyncSpec §3 (the new local-only table); §4 (one more refused row that waits for the download); §5 (a put-back lands ahead of its place in the batch; a clean local row can stand over an arriving one), with the row loop's comment on a locally clean row; §6's Tombstones row (a tombstone on a past stamp); §7's opening ("all deterministic except the three seq-ranked arms": this is a fourth exception of another kind, and says why it still ends on one outcome), the orphan repair's "two directions", the repair order's sentence, and the Journal bullet's "a history-keyed rule would run unevenly (P-805-B1)", which gains the distinction of 3.2.
- AppSpec §7's local-only list and §9's one `restoreContainer` line.
- OperationContracts' `restoreContainer` and `restoreBlock` lines (the record; the twin rule for a paragraph's rows; the takes of a live block).
- Comments the change falsifies, corrected in the build's comment pass: the one on `isOwnDeleteMeetingAPutBack` ("what its cascade took does not come back with the parent alone"), the one in `LostReplyEdgeTests.swift` that calls the hole held, and `merge`'s paragraph on a live server row over a dirty local edit under a dead block.

The dated narrative goes to `notes/AppSpecRecord.md`. If she rules B instead: SyncSpec §7's two directions gain the `last_container_id` write, and SurfaceContracts gains whatever line she words.

### 3.6 The build design under A (the architect's, to be built only inside her ruling)

**Words used below.**

- **The note's family:** its placements, their blocks, those blocks' takes and children (comments, block tags, lens picks, canvas positions, lineage edges), and the note's own filings, tags, references and lenses. Never the note's own row.
- **A row's note:** a placement, reference, lens or canvas position names its container; a filing or a tag application names its post; a block's notes are the containers of its placements that are live, dead on the stamp in question, or dead on that container's own standing stamp (`uq_cblock_ownership` and `idx_cblock_dead_block`, one seek each); a take, block tag, comment or lens pick goes through its block, an edge through either of its blocks. A lens pick and a canvas position each have two parents whose cascade can take them (the lens or the container, and the block); either names the note.
- **A past stamp:** `s` is past for a row when its note N has `(N, s)` in the record and N's own row does not carry `s`.
- **A paragraph of N:** a block with a placement in N that is live, dead on `s`, or dead on N's standing stamp.

**D-1 — the record.** Local-only, by a local migration whose number the stage coordinator grants at the build's kickoff (the next after VX-1334's `v1_41`):

```sql
CREATE TABLE sync_past_delete (
  table_name TEXT NOT NULL,   -- 'container' in this effort
  row_id     TEXT NOT NULL,
  stamp      TEXT NOT NULL,   -- a deleted_at this row carried and no longer carries, as stored
  PRIMARY KEY (table_name, row_id, stamp)
) WITHOUT ROWID;
```

A set per note. It follows `SyncSentSchema`'s shape, joins `SyncSchema.localOnlyTables` and `LocalMachineryRecreation`'s map. The schema commit goes in before the code that uses it. A row leaves with its note's purge (`PurgeFamily.deleteLocal`). `resyncReinitialize` keeps the table: it is this library's own history, not the server's state. It grows by one row each time a delete of a note stops standing. It is only ever read for a row that carries that very stamp.

**D-2 — who writes it.**

1. `restoreContainerRows`, the one body every local put-back of a container runs, inside its own transaction, for the note and for each saved version it brings back.
2. The apply, when a `container` row lands live over a local row dead on `s`.
3. The apply, when a `container` row lands dead on another stamp over a local row dead on `s`.

Writers 2 and 3 write at the landing itself (`writeResolvedRow`).

**Put-backs land first.** In a download, the `container` rows of the applied prefix that arrive live over a local row that is dead are landed before every other row of the batch. The feed's order does not promise that a note precedes its family (section 2, the third road), and everything below rests on it: writer 2 has run before any family row meets, direction 2 meets a live note, and M-3 sees a past stamp. Only those rows move: a note's DELETE is never landed ahead of its place in the feed, because its cascade would then take a paragraph whose move out of the note arrives earlier (VX-1420). The cursor is unaffected: the whole prefix is one transaction. A refused upload needs no such step: its rows meet one at a time, the note's first. An operation writing a local-only table that only sync reads is new for `sync_`-named tables; the precedent for an operation recording a local-only fact in its own transaction is `mcp_comment_author`.

**D-3 — where rows meet: a past stamp is not a delete.** One reading, applied wherever a server row meets a local row of the note's family: in `meetServerRow`, and on the download's road for a local row with no change waiting, which does not pass through `meetServerRow` today. Its place: after VX-1334's own-upload check, and on a refused upload after the standing wait conditions, so a family whose note is put off at base 0 is put off with it.

- **M-0. Her own delete of a family row coming back is her own upload. Since VX-1334's amendment this needs no change here.** As first written, VX-1334's fourth condition held for every table, and this design asked for it to stand aside for a family row on a past stamp, or the echo of her own delete would have met M-1 and put her own older text back in the row (the third cold read's M2). VX-1334 now asks that condition only of a note, a book and a tag (`ownDeleteStandsOverAPutBack`; first named `deathTakesAFamily`), so her own delete of any other row, met by a row she has changed since, is already kept whole by its rule. Nothing is left for this design to change there except the lift for the note's own row (3.8).
- **M-1. The server's row is dead on a stamp that is past for it, and a local row exists that is live, or dead on a stamp that is not past for it:** the server's row is not a delete. The local row stands as it is, with its own stamp or none, and for a block the note it remembers; it takes the server's version and is queued (explicitly, where it had no change waiting). No cascade fires. One thing in the server's row can still be the other device's words: a take's text. Where it differs from the local text: if the local take is live, S5 runs (the server's text takes the row, the local text is kept as a conflict take; for that card a block dead on a past stamp counts as live, since its own row may follow its take in the feed); if the local take is dead, the local text keeps the row, as words riding a dead row do today, and the server's text is kept as a conflict take on the same block, dead on the local row's own stamp and enqueued, so that the Put back that returns the paragraph returns both texts. Which of the two is the newer cannot be read from the rows (a take can have a change waiting without its text being the change: QUESTIONS #143(a)'s corner), so neither is dropped. **This arm is unread: it was written after the third cold read (E10c).**
- **M-2. Otherwise on the server's side** (no local row; or a local row dead on that same stamp or on another past one): the row lands by today's rules and is a candidate for D-4.
- **M-3. The local row is dead on a stamp that is past for it, and the server's row is live:** `merge` reads the local row as the live row it was, the way it already reads a tag the fold retired provisionally (`localIsLive`). For a take whose text differs, S5 gives the row to the server's text and keeps the local text as a conflict take, with the same reading of the block as in M-1.
- **M-4. A refused upload whose local row is dead on its note's STANDING stamp while the server's row is live** waits for the download. `refusalMustWait`, which VX-1334 now asks first for every table, gains this as a second arm; it is the opposite shape to the standing one (there the server's row is the dead one). The server's live row means a put-back may be on its way, and the download brings the note's row ahead of it; the row then meets by M-3. If no put-back comes, the download brings that same live row and the meeting is today's. It cannot wait for ever: the refusal proves the row's current state is on the feed past this device's cursor.

Each check is a read of whether the record is empty (once per batch), and for a tombstoned row of a family table, the seeks of "a row's note" and one primary-key read of the record.

**D-4 — after the batch: the follow, for paragraphs.** Post-batch, inside the apply transaction, on the download's pass and on a refused upload's pass alike:

- **F-1. A stamp `s` stopped standing on N in this batch** (D-2's writers 2 and 3): for every paragraph of N, whatever of it is dead on `s` is brought to N's state.
- **F-2. A paragraph's row landed dead on a past stamp `s` in this batch** (M-2): for that paragraph, whatever of it is dead on `s` is brought to N's state.

Brought to N's state, for one block K, under one gate in front of everything: K is live, dead on `s`, or (when N is dead) on N's standing stamp.

- **N is live: revive.** K's placement in N dead on `s` (one row: the smallest id, if several), only if K has no live placement. K itself, if dead on `s`, only together with a live or a revived placement in N, and never when a live purge intent names it. K's takes dead on `s`. Each of K's children dead on `s` under its own guard: its other parent is live (the tag, or the tag's survivor after a fold; the lens; the container; an edge has no such guard, as in today's Put back), and no live row already holds its place (the tag on that block; that lens's pick for that block; that block's canvas position in that container; the edge of that type between those two blocks). Of several dead on the stamp for one place, the smallest id.
- **N is dead on another stamp: move.** K's placement in N dead on `s`, K if dead on `s`, and K's takes and children dead on `s`, all take N's standing stamp. `updated_at` is left alone, as the cascade leaves it.

Every statement is tied to the block or the note by an indexed column. The paragraph half of the local Put back (`restoreContainerRows`' placement and block statements, and `flipBlockCascadeTombstones`, which `restoreBlock` shares) moves onto this same body, so there is one copy of the guards, the local Put back stops reading the whole library (VX-1419), and a paragraph's own twin rows can no longer make it throw. The builder proposes the factoring and the architect rules it before that half is built. The existing Put back pins pass unmodified, with one stated difference: the takes and children still dead on the stamp under an already live block now return. The note-level statements of `restoreContainerRows` (filings, tags, references, lenses, and a departed block's canvas row and pick) are not touched (VX-1418 is theirs).

The follow never revives or moves a filing, a tag, a reference or a lens of the note. Those are only ever kept, by M-1, where they are live or deliberately dead here.

**D-5 — where the follow runs among the post-batch repairs.** After the tag fold's settle and direction 1's sweep, which looks for rows on `s` and must see them before they move; before the I10 rescue, the dangling-pointer repairs and everything after them. `runPostApplyRepairs` computes its candidate blocks before direction 1 today and takes `touched` as a constant, so the follow feeds a variable copy and the candidates are computed after it: the changed rows join `blocksWithVariantChanges`, `blockIDs` and `placementIDs`.

**D-6 — every row it changes or keeps is uploaded.** Apply mode mutes the outbox triggers, so each row the follow changes, and each row M-1 keeps, is enqueued explicitly. The pin is generic: after a pass, every synced row that differs from the server's last known row for it is in `sync_outbox`.

**D-7 — what it never does.** It never acts on a stamp that is not past for the row in hand. It never reads a stamp as past for the note's own row, and never writes that row. It never revives a filing, a tag, a reference or a lens, nor a block a live purge intent names, and it writes no purge intent. It changes nothing in directions 1 and 2, the purge, the Trash's or the tray's listing, the wire or the server, and it adds no face. Where rows meet it changes one reading and nothing else: a past stamp is not a delete, on the server's side (M-0 in VX-1334's fourth condition; M-1 in `meetServerRow` and the download's row loop) and on the local side (M-3, in `merge`); `refusalMustWait` gains one shape (M-4); and the download lands put-backs first (D-2). Its one inexact edge is E21.

**D-8 — cost (P1).** Per batch: one read of whether the record is empty; then, only for tombstoned rows of the family's tables, a few indexed seeks and one primary-key read each. F-1 reads the note's own placements and their children's seeks once per event; F-2 touches the batch's own blocks. A query-plan pin holds that no statement of the body scans a synced table. Nothing grows with the library.

**D-9 — what is not covered, said plainly.**

- A device with no record and no rows to witness (E4, E15, E16) relies on another device's upload. If no device that holds the record ever syncs again, the outcome is today's.
- Rows already in this state when the fix ships: no record exists of earlier events, so the rule does not see them. They are not beyond telling apart: a cascade leaves a block's `updated_at` alone, while every act on a block sets it with `deleted_at`, and on the third road the blocks are live with no place and no remembered note, a shape nothing else leaves. Neither is a contract (VX-1421's shape matches the first falsely), so neither keys the rule; both could drive a one-time recovery, which is its own piece of work (3.10). Dead ones are removed on the Trash's usual clock; the third road's live ones are never removed.
- A filing, a tag, a reference or a lens that only the other device had given the note; and under E9, one only the device whose stamp lost had given it (3.10).
- A paragraph moved out of the note on one device while the other deletes the note (VX-1420).
- A saved version made only on the device whose stamp lost (E9): it lists in the Trash as a row of its own.
- The other parents (3.10). E21.

**D-10 — the evidence, each of a kind that is not the fix checking itself.**

1. **The failing replays first** (batch 0, each red on the tree as it stands and held as a known issue naming this ticket):
   - the restoring device alone, and the typing device alone;
   - the second road with the reply heard, the note filed in a book, tagged, with a reference and a lens that both devices know, the upload split before `reading_post`: the note keeps its paragraphs, its book and its tag on both devices;
   - E6 (the take comes back plain, with no `rescued` label);
   - E9 put back on each device, in three forms: a paragraph only one device had; a paragraph one device had already uploaded; a second take and a comment on a shared paragraph;
   - E10 in the first two of those forms;
   - E10b: VX-1334's two held pins naming this ticket, in `LostReplyEdgeTests.swift`, become plain expectations: `aParagraphTypedElsewhereWhileTheNoteWasDeletedPutBackAndDeletedAgain(next:)` (8 known issues) and `aNoteDeletedAgainAfterOnlyItsOwnRowsDeleteWentUp(next:)` (4). VX-1334's lead ran them on 2026-12-24 at 16:59: "Test run with 50 tests in 7 suites passed after 6.553 seconds with 82 known issues.", 12 of the 82 being these two;
   - E10c: words typed on the other device into a shared paragraph, the note deleted, put back and deleted again, with the reply heard and with it lost: after one Put back both texts are in the paragraph's takes on both devices;
   - E22, by the download alone and by the refused upload: the words typed are in a live take on both devices;
   - E23: both texts stand;
   - the third road (E24): the note with two paragraphs, filed in a book and tagged; B deletes and uploads, A syncs, B puts back and uploads, B renames the note (and, as a second case, types in it) and uploads, A syncs: every placement, the filing and the tag are live on A after its FIRST round and on both at rest. Its control, with nothing done after the put-back, ends whole today;
   - E22 by the download with the note renamed after the put-back, and with a callout set on the paragraph in place of the rename;
   - her own echo (M-0): one device, one-row upload chunks, the note's reply heard, a take's and a comment's lost; put back, type in the take, edit the comment; sync: both edits stand and no conflict take is made;
   - E10 and E19 on the second road with words typed between the put-back and the second delete: Put back returns those words;
   - the record surviving a closed and reopened store.
2. **The twin replays** (E14), one per place: a block's tag, an edge (two types between the same blocks), a lens pick, a canvas position, and two placements of one block dead on one stamp. Each ends with the round succeeding, one live row per place, both devices byte-identical. Their local forms are red on today's tree if they throw as read.
3. **The existing pin** (`aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack`, the reply heard) becomes a plain expectation. A stricter expectation is added beside `canBeReached`, not in it: the paragraph is live in the note, at its position, with its text, on both devices. The helper itself is not rewritten.
4. **The pins that must not move,** green before and after: E7, E8, E11, E12, `writingIntoAConcurrentlyDeletedPostConvergesAndStaysRestorable`; the first cold read's one-device script (a note filed in a book; deleted; the book sealed; put back; the book unsealed; deleted and undone again: the note is not in the book); E19 (after the put-back she deletes a paragraph and presses Delete Now, and the other device's older tombstone arrives: the paragraph is not live); a late take under a block she deleted on purpose after the put-back (no live take under a dead block); VX-1334's `aPutBackOfANoteWhoseFirstUploadWasItsDelete`, both roads, unmodified; a one-device Put back of a note whose lineage edge's other block was deleted after it (the edge returns, as today); VX-1334's `aParagraphTypedBetweenThePutBackAndASecondDeleteComesBackWithTheNote(next:)`, which is green on that branch and must stay green when the two held pins of E10b flip.
5. **A randomized weave over one note,** written in batch 0 before the fix: on two devices, in any order, type a paragraph, type more into a paragraph, add a take, add a comment, delete a paragraph on its own, put one back from the tray, tag a paragraph and untag it, file the note in a book, delete the note, put it back, sync either. Its oracle at rest looks three ways: both devices are byte-identical; if the note is live, every paragraph typed and never deleted on its own is live in it, and if dead, dead with it on its one stamp; a paragraph deleted on its own, with no delete of the note racing it, is dead; and the last words typed on each device stand in a live take, or on a take dead with the note. It also runs with one-row upload chunks and lost replies; as first described it could not reach the second road.
6. **Every pin ends** with both devices byte-identical, an empty upload queue, and VX-1334's invariant on `sync_sent`.
7. **The query-plan pin** of D-8, on the app's own SQLite.
8. **The whole core package,** then the hosted suites that drive real rounds on the Mac and the phone, at a stage window.

**D-11 — the build in stages, when it starts.** This is more than the ticket's sketch, and it is said to her as such. The architect's proposal is to build it in two parts, the first of which needs no table and changes nothing where rows meet:

- **Part 1, the note that empties and the paragraph the typing device holds.** Put-backs land first (D-2), and F-1 keyed on the local row at the landing: when a note lands live, or dead on another stamp, over a local row dead on `s`, the paragraphs this device holds dead on `s` follow. No record, no change to `merge`, `meetServerRow` or `refusalMustWait`. It closes the third road, heals section 2's own script once the typing device syncs, and E9 for what a device holds. Batch 0 for it: the third road's replays, the typing device alone, E9's forms, the twins. Then one implementer batch and the ladder.
- **Part 2, the record and where rows meet.** D-1, D-2's writers, D-3, F-2. It closes the restoring device's wait, the second road, words typed into a shared paragraph, and her own echo. It touches VX-1334's seam. Its text has changed after each of three cold reads and has not been read since the last change: a fourth cold read comes before its batch 0.
- **Part 3, only if section 3.8's lift is ruled:** VX-1334's fourth condition for the note's own row, with its pins. Among them `wordsUploadedElsewhereFromANoteDeletedAndPutBack`, whose reply-lost cells should then read as its reply-heard ones do today.

One implementer session per batch, and the review ladder over each part's whole diff by a reviewer who has read SyncSpec whole.

### 3.7 VX-1414, its cause as read, and what each option does to it

`restoreNoteVersion` (`Operations+NoteVersions.swift`) is one transaction: it saves a version of now from what this device holds; it stamps `last_container_id` on each block placed in the note, tombstones it (the cascade takes its takes and its placement on that stamp) and mints a purge intent for it; then it copies the chosen version's family into the note. Words typed on another device into one of those blocks, not yet synced, meet the block's tombstone there: the take's text rides its dead row (`merge`'s ride), uploads, and both devices end with the row dead and the words in it. The purge intent hides that block from the Trash and the tray at once, and the sweep removes it at the horizon. The saved version of now was copied before those words arrived. (A new paragraph typed on the other device is a new block; it arrives live in the restored note and is not lost.) The phone plan's sync review reached the same reading (`notes/plans/vm-271-plan-sync-review.md` section 2.2, cell 7), and so did both of this design's cold readers. No note is deleted and nothing is put back.

| Option | What it does in VX-1414's case | Does it close off a repair there |
|---|---|---|
| A | Nothing. The note is never dead, so no stamp of it becomes past, nothing is recorded, and no part of the rule acts. Those blocks' stamp is the version restore's own | No. A repair there has to act on the purge intent, on the saved version of now, or on where late words land; A reads and writes none of those (`PurgeJanitor`, purge intents, `restoreNoteVersion`), and it never revives a block a live intent names. If such a repair wanted a device to remember a version restore, that would be its own record; A's table names its rows by table and cannot be mistaken for it. E22's destroyed words are a neighbour of VX-1414 (words lost on a take with no note dead at the end) but not the same cause |
| B | Nothing. Those blocks already carry `last_container_id`, and the purge intent's fence hides them whatever it holds | No |
| C | Nothing | No |

What would close off a repair there is a change to the purge's block arm or to the purge intent's fence. None of the three options makes one.

### 3.8 VX-1334's open question (P-1334-1) under either answer, and whether its fourth condition can be lifted

That question is VX-1334's and is with her; this effort does not ask it again. The fourth condition of `meetServerRow` (`isOwnDeleteMeetingAPutBack`) keeps one case on today's road: her own delete, its reply lost, coming back while she has put the thing back. It has no test of which table the row is in: it covers a note, a paragraph, a book and a tag alike.

- **If she answers "as today":** the condition stays. Her returning delete lands, the note goes back to the Trash on its stamp, and A does nothing, because that stamp stands again and is not past. Her second Put back returns the family's rows, and with A it also returns a paragraph another device's cascade took, whenever its rows arrive. **"Whole" was this section's earlier word, and it is true of the rows and not of all the words** (VX-1334's fourth review round; its pin `LostReplyParagraphTests/wordsUploadedElsewhereFromANoteDeletedAndPutBack`, run by that effort's lead on 2026-12-24 at 17:30: red with the reply lost on both roads and both devices, held as 4 known issues naming VX-1440; green with the reply heard, the words in the note's tray and the Trash; "Test run with 53 tests in 7 suites passed after 4.889 seconds with 92 known issues."): if the other device had typed on in a take both hold and uploaded those words riding the dead take, they arrive after the note's delete has landed again here and its cascade has put this device's take down with the old text and a change waiting. Two dead rows meet on the same standing stamp, the text their only difference, and today's rule keeps the local old text: the other device's words are in no row. A as written does not cure this, because nothing in it acts on a stamp that stands. A cure inside A would be to keep both texts at such a meeting whenever the stamp is in the record at all, standing or not; that is not designed here and is for the fourth cold read to weigh.
- **If she answers "the put-back stands":** for a note, what the condition guards against is what A closes. The note's own row is kept by VX-1334's rule once the condition is lifted for it. Everything under the note is protected by A's record, which her own `restoreContainer` wrote: her own delete coming back on that stamp is kept over as her own upload (M-0), another device's tombstone on it is not a delete (M-1), and a paragraph the device does not have is revived after the batch (F-2). On the second road that includes the note's own filings, tags, references and lenses. The typing device acts at F-1.

With the put-back standing, that same case is cured: this device's take is live when the other device's dead take arrives on the past stamp, so by M-1 the two texts meet by S5 and both are kept. On that ground VX-1334's lead changed its recommendation to her on P-1334-1 on 2026-12-24: the put-back should stand, built in this effort once the repair exists.

**So: under A the fourth condition can be lifted for `container` rows, and only for them.** It stays for a paragraph, a book and a tag put back on their own, because A does not record those: lifted there, a book put back after an unheard delete would lose a filing made elsewhere, a tag a wearing, and a paragraph whose upload was cut between chunks its placement, each of which today's road returns. Under B or C it cannot be lifted at all.

How the lift would be made, read against VX-1334's code at `9d0d8adf3`:

- The fourth condition already has a table test: it asks only of the rows whose own death takes a family (`ownDeleteStandsOverAPutBack`: `container`, `reading`, `tag`). The lift for notes takes `container` out of the question inside `isOwnDeleteMeetingAPutBack` and leaves that list alone, because the refused upload reads the same list: a parent's row waits for the download when the server has never accepted it, and once one is put off its family's own deletes are put off with it (`refusalMustWait`, `parentPutOff`). A note put off at base 0 should still take its family's own deletes with it to the download. The download then keeps the note, and its children after it, as own uploads. VX-1334's pins 7c (the reply lost) and 7d flip; its tag pin does not, and its D-5 need not come back.
- With the condition lifted for a note, what is lost against today's road is: a tag, a place in a book, a reference or a lens that the OTHER device alone had given the note in the gap. Today's road, by sending the note back to the Trash, returns those at the second Put back. It is not a loss of words, and it is the same thing A leaves when the reply was heard.
- An earlier wording of this section asked VX-1334 to change its condition for family rows too (M-0). VX-1334's own amendment did that for every family row, so nothing of it is left here.

The lift belongs after A is built, in this effort's diff, as its last part, and only at her answer to P-1334-1. Until then the condition stays as VX-1334 ships it.

### 3.9 Review foci (written before any of it is built)

1. **D-7's claim.** Find a state where the rule protects, revives or moves something she deleted on purpose, something a §7 repair retired on purpose (the Journal keeper, the dedupes, the furniture fold, the wing mend, OWNED exclusivity, the tag fold), or something a purge intent names.
2. **The record's life (D-1, D-2).** A delete that stops standing and is never recorded; a record that later matches something it should not; a library copied, reloaded, restored from a backup, or exported.
3. **Where rows meet (D-3).** Each of M-1 to M-4 against every table of the family and both roads. A row kept live that should not be; a row that lands dead and should have been kept. What today's `merge` does once a stamp is left off, table by table: anything of the local row it drops that matters. M-3 for every table, not only a take. M-4: a refused row that then waits for ever.
4. **The follow (D-4).** A road on which a paragraph is dead on a past stamp and neither F-1 nor F-2 ever fires. The gate. The move.
5. **Two devices against each other.** A device that keeps a row live by M-1 against a device that kills it again by direction 2 or by its own cascade; any pair that alternately revives, moves and kills. And E18.
6. **The order (D-5),** and the scopes the changed rows must join.
7. **Uploading (D-6).** A row that stands or changes and never reaches the queue; a row queued for ever.
8. **VX-1334's rule and its fourth condition (3.8).** D-3's place in `meetServerRow` beside the own-upload check; `sync_sent`'s invariant when a row stands by M-1. With A built and the condition lifted for notes, is anything left behind?
9. **Cost (D-8).** Anything that grows with the library, or with the note on an ordinary sync.
10. **VX-1414 (3.7).** Whether the cause is read correctly, and whether anything in A or B closes off a repair there.
11. **The purge.** A paragraph purged between the event and the follow; a row kept live by M-1 whose family a sweep is collecting; the local-only purge road; the clock of a paragraph moved onto a standing stamp.
12. **The choice between A and B, and the rule's two places.** Whether one of them could be dropped, and whether a simpler design gives the same outcome.
13. **Canon (3.5).** P-805-B1's objection and whether 3.2's answer to it holds.

### 3.10 Outside this effort

**Left out on purpose, and why.** A tag, a place in a book, a reference or a lens that only the other device had given the note in the gap is not brought back (and under E9, one that only the device whose stamp lost had given it). Reviving such a row from dead is different from reviving a paragraph in two ways the first cold read made plain: a put-back leaves some of them out by rule (a sealed book, a book moved to another wing, a tag deleted since), so bringing one back later can undo a decision; and each sits under a live-unique rule with a row she may have made again. No words are lost with them. What should happen to them is a design of its own. (Where such a row is live on the device, the rule keeps it: E5.)

**The other parents** of section 2's table: a take or a comment added to a paragraph that another device deletes and puts back on its own; a note filed into a book that another device deletes and puts back; a tag put on a note while another device deletes the tag and undoes it. In none of them are words lost from every surface. The record of D-1 names its rows by table so that a later effort could use it for them without a second migration.

Both are ticketed at the closeout.

**The third road has a ticket of its own:** VX-1431 (shown by this effort's probe on the release commit). D-11's part 1 is its fix.

**Found by the cold reads outside the design, ticketed now** (each by reading, none run):

- VX-1418: Put back of a note fails when two devices each gave it the same tag, or filed it in the same book, before it was deleted. A's build fixes that class for a paragraph's own rows; the note's tags and filings stay this ticket's.
- VX-1419: Put back of a note reads every block and every live placement in the library. A's build fixes its paragraph half.
- VX-1420: a paragraph moved out of a note on one device, while the other device deletes that note, ends on no surface. A does not reach it and closes off nothing for it.
- VX-1421 (seen by the architect while tracing E19): a paragraph deleted on one device while another device changes that paragraph's own row loses its remembered note and falls out of the Trash and the tray.

**Two siblings filed by VX-1334's second review round (2026-12-24), on today's code with the reply heard; neither is in this design, and whether either joins this effort is hers:**

- VX-1436: the other device has typed in a paragraph and not uploaded; this device deletes that ONE paragraph and puts it back; the other device takes the delete before its typing uploads, and its words end in neither place. It is E22's meeting under a paragraph put back on its own. This design's reading at the meeting (M-3) acts only on a note's past stamps, so it does not reach it; D-1's record names its rows by table, so a later effort could record a paragraph's put-back and reach it by the same reading.
- VX-1437: a note made and deleted before any sync, the reply lost, put back, a new paragraph typed, the upload first: the paragraph ends live under a note in the Trash. Its fault is on the download's road for a row with no change waiting, which D-3 also touches; the note there is dead on a standing stamp, so nothing in this design acts on it.

**A single paragraph deleted, put back and deleted again** (the same shape one level down; from VX-1334's third reviewer's trace, run by nobody) is outside this design for the reason VX-1436 is: the record holds a note's deletes, not a paragraph's. **Confirmed to VX-1334's lead as this design's scope:** it cures a second delete of a NOTE; the same shape for a paragraph is VX-1436's, and for a book and a tag, where no words are lost, VX-1440's.

**A one-time recovery of what is already lost** is its own piece of work, ticketed at the closeout: notes the third road has already emptied keep their paragraphs as live blocks that nothing removes, and D-9 says how those, and paragraphs dead under a live note, could be found.

**Seen and left as it is:** after a put-back, a paragraph deleted on one device while another device's edited take of it is still dead on the note's old stamp comes back from the tray with that take dead until the I10 rescue returns it labelled `rescued`. It is today's behaviour too.

### 3.11 The first cold read: findings and dispositions (the architect, 2026-12-24)

One Opus reader (xhigh, no framing beyond the foci of the first draft) read sections 2 and 3 at `1dd5fcb2c` against SyncSpec in full and the code. Its file is `notes/plans/vx-1407/design-read-opus.md`, kept verbatim. **1 BLOCKER · 4 MAJOR · 4 MINOR · 2 NIT, none speculative.** It ran no build and no test (the machine's builds were rationed); it checked the live-unique index and the query plans on a plain SQLite session, not the app's. Nothing is built, so no finding has a red run behind it; each names its pin, and batch 0 builds those pins. All twelve foci were answered. Its clean bill: section 2's mechanism step by step and the three listings that miss the row; the second and third roads; that a container landing live over a local dead row is always a put-back; E6's upload order and running before the I10 rescue; that every local road that revives a note passes through `restoreContainerRows`; no lockstep event; VX-1414's cause; and that A is the right one of the three.

The first draft had the apply run the Put back's own statements for the whole note, and had every put-back go back over every remembered stamp. Both are gone. What changed, finding by finding (where a later read moved a disposition further, 3.12 and 3.13 say so and the text above is the later one; this table's pointers to "D-3", "moment (1)" and "batch 2" name the draft of that time):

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

### 3.12 The second cold read: findings and dispositions (the architect, 2026-12-24)

Another fresh Opus reader (xhigh, no framing beyond the foci) read the amended sections 2 and 3 at `df2fc6651` against SyncSpec in full and the code. Its file is `notes/plans/vx-1407/design-read-opus-2.md`, kept verbatim. **0 BLOCKER · 3 MAJOR · 4 MINOR · 2 NIT, none speculative.** It ran nothing. It checked each of the first read's dispositions against the text (honoured, except where its own findings below say the reach or the wording fell short). Its clean bill: section 2 at every step; the base cases of the edges for a paragraph the other device never received; the first read's blocker closed by the twin rule; that writing one stamp over another starts no cascade; the upload rule; the order among the repairs; VX-1414's cause and 3.7 option by option; and that A is the right option, with no simpler design found that covers the same roads.

The architect traced M1's first script, M3's first order and m3 in the code before accepting them. What changed:

| # | Finding | Disposition |
|---|---|---|
| M1 | The follow found a paragraph only by a placement still dead on the old stamp. A block, its take and its placement meet the server separately and can end on different stamps: a paragraph the other device already had, or a take or comment added to a shared paragraph, was missed under E9, E10 and E3. E20's stated reason (a scan) was wrong: `idx_cblock_dead_block` makes it a seek | **ACCEPTED.** "A paragraph of N" is defined once (D-3's words) and both F-1 and F-2 use it; F-2 takes any paragraph row landing dead on a past stamp; the move covers a live block with a dead placement; E20 is built. Its three scripts are in D-10 |
| M2 | On the second road the note loses its OWN places in books, tags, references and lenses, not only ones "added elsewhere", and the design told her the smaller loss; 3.8 understated the lift's cost the same way | **ACCEPTED, and built for, by the reader's (a) in a more general form.** A past stamp is read as no stamp where rows meet (D-3, M-1), so every row of the note's family that is live on a device stays live, the note's own filings, tags, references and lenses included. Nothing of that kind is revived from dead, so the first read's M2 stays closed. 3.1, E5, 3.8 and 3.10 now say what is and is not kept |
| M3 | Words typed into a paragraph both devices already hold: in one order they are destroyed at the meeting, before any follow could run (today's code, reached only through a put-back); in the other they return beside a conflict take | **ACCEPTED; it is inside this ticket's outcome and it changed the rule.** D-3's M-3 and M-4, and E22 and E23. It changes `merge`'s reading and SyncSpec §6, so it is in what is put to her. The architect found, tracing the first version of M-1 ("the local row stands whole"), that it would have dropped the other device's riding words in E23; M-1 was restated as a reading under which today's rule for two texts still runs |
| m1 | E19 was wider than it said (a merge, a divide, a version restore, Delete Now after the put-back), and a live purge intent did not stop a revival | **ACCEPTED.** Under M-1 her later act keeps its stamp, so E19 is no longer an accepted loss of her intent; a block a live purge intent names is never revived (D-4). One residue is named in E19 and is VX-1421's |
| m2 | Three canon lines A contradicts were missing, one of them a recorded position against rules keyed on local history (P-805-B1) | **ACCEPTED.** 3.5 lists them; 3.2 states the objection and the answer to it, and she is told in a clause |
| m3 | A paragraph moved out of the note on one device, while the other deletes the note, is lost the same way, with no put-back | **ACCEPTED as outside this effort:** VX-1420 (High, by reading), D-9, and 3.1's narrower sentence |
| m4 | The body's gate stood in front of one row where all need it; a block could be revived without a place; an edge's place and its other block were unstated | **ACCEPTED.** D-4 |
| n1 | A standing stamp can already be older than the Trash's window | **ACCEPTED.** E9 |
| n2 | "The whole family" in E9 should be "every paragraph" | **ACCEPTED.** E9, D-9 |
| Focus 6 | The local Put back, moved onto the body, would also return the takes of an already live block | **ACCEPTED as the one stated difference** (3.4, D-4) |
| Focus 4 | A position or label change made between two devices' revivals can lose by the ordinary rule | **RECORDED** in E18 |
| Focus 9 | On a large first download each dead row would cost a seek for nothing | **ACCEPTED.** One read of whether the record is empty, once per batch (D-3, E16) |

**Runs the readers named as owed, for batch 0:** the existing pin seen red by this effort; M1's three scripts; M2's second road with filings, a tag, a reference and a lens; M3's first order by the download and by the refused upload (this one matters beyond the design: by reading the words are in no row afterwards); the local twin case; the query plans on the app's own SQLite.

### 3.13 The third cold read: findings and dispositions (the architect, 2026-12-24)

A third fresh Opus reader (xhigh, no framing beyond the foci) read sections 2 and 3 at `fb5178d87` against SyncSpec in full and the code. Its file is `notes/plans/vx-1407/design-read-opus-3.md`, kept verbatim. **1 BLOCKER · 3 MAJOR · 4 MINOR · 4 NIT, none speculative.** It ran nothing. Its clean bill: section 2's first and second roads and the three listings that miss the row; M-1 keeping the restoring device's own live filings, tags, references and lenses; E1, E6 to E9, E11, E14, E18, E20 and E23 as written; the record as a local-only table with no lockstep event; that writing one stamp over another starts no cascade; that every road it could build reaches F-1 or F-2; the upload rule; the order among the repairs; the cost; VX-1414's cause; the answer to P-805-B1; and that A over B holds, "more strongly" after its blocker.

The architect traced its blocker and each major in the code before accepting them. What changed:

| # | Finding | Disposition |
|---|---|---|
| B1 | The third road is an everyday one: the feed serves each row once at its newest sequence number, so any later change to the note's own row puts it behind its family, direction 2 stamps the family dead on the other device, and the note ends empty on both. Section 2 was wrong about it, options B and C were described too mildly, and no script covered it | **ACCEPTED.** Section 2, 3.2 (B and C), E24 and D-10 are corrected. Put-backs land first (D-2). It is probed by this effort before anything is put to her (section 8), and it goes to her as the wider case. It is also proposed as the build's first part, which needs no record (D-11) |
| M1 | The rule assumed the note's row lands before its family. In B1's order the stamp is not yet past when a take meets, so typed words were destroyed again; one level down, a block uploaded again after its take refused the conflict card; and the note's filings and tags died on the other device | **ACCEPTED.** Put-backs land first (D-2), only those and never a delete; for the conflict card a block dead on a past stamp counts as live (M-1, M-3). Its three pins are in D-10 |
| M2 | Under M-1 the echo of her own delete overwrote what she did after the put-back: her own older text took the row and her new words went to a conflict take; an edited comment lost its edit. 3.8 was wrong that the children need no lift | **ACCEPTED.** M-0: her own delete coming back on a past stamp is her own upload, kept whole by VX-1334's rule. 3.8 is rewritten, and VX-1334's lead is told that part 2 changes its fourth condition in one more way |
| M3 | Leaving the server's stamp off switched off the rule by which words ride a dead row, where the local row was itself dead: her latest words were destroyed | **ACCEPTED, with the reader's one wording.** M-1: the server's row is not a delete and the local row stands as it is; only a take's differing text is still weighed, by S5 where the local take is live and by today's rule for two dead rows where it is dead. That also keeps a block's remembered note, which closes E19's residue |
| m1 | On the second road what she changed after the put-back went the server's way though the other device changed nothing | **ACCEPTED** for everything but a take's text: the local row stands. For a take's text the residue is stated: her words typed after the put-back come back beside a conflict take, the older text holding the row. State-based rows cannot tell an edit from the text that was there |
| m2 | At base 0 the note is put off but its children would take M-1 and upload live; VX-1334's own pin would go red | **ACCEPTED.** D-3's place is after the refused upload's wait conditions; that pin joins the ones that must not move, unmodified |
| m3 | "Cannot be told from a paragraph she undid" was false in the ordinary case; a test on the row itself would need no record | **ACCEPTED as a correction, not as the rule's key.** D-9: the tell exists and has a false match (VX-1421's shape), and it is a habit of today's operations. It is named as the way to a one-time recovery (3.10) |
| m4 | The new guard on an edge's other block changed today's local Put back and would lose a lineage link | **ACCEPTED.** The guard is dropped; its pin is in D-10 |
| n1 | A lens pick and a canvas position have two parents | **ACCEPTED.** D-3's words |
| n2 | SyncSpec §5 and the row loop's comment were missing from 3.5 | **ACCEPTED.** 3.5 |
| n3 | No edge for a note sealed since the put-back | **ACCEPTED.** E25 |
| n4 | 3.11's pointers were stale | **ACCEPTED.** 3.11 |
| Runs | The weave as described could not reach the second road, M2 or M3 | **ACCEPTED.** D-10 item 5 |

**Where this leaves the design, said plainly.** Three cold reads each found a blocker or majors, and each time in the newest text. Every reader held that A is the right option and found no simpler design for the same roads. What has been read by more than one reader and held: the mechanism, the record's shape and life, F-1 and F-2 with the paragraph defined by any of its placements, the twin rule, the order among the repairs, the upload rule, the cost, VX-1414. What no reader has seen yet: put-backs landing first (D-2), the final wording of M-1 with its arm for a dead local take (E10c), the card under a block dead on a past stamp, and edges E10b and E10c. Part 1 of D-11 uses the first of those and none of the others. **A fourth cold read is owed before part 2 is built**, and the ladder's cap of five rounds leaves room for it.

## 4. Her rulings

**VX-1407 is the next sync effort (2026-12-24, 02:36).** Her words: "I agree with this being made high priority and being the next sync slot".

**The design read may start (2026-12-24, 06:09).** Her words: "and yes to the design read for 1407".

Nothing else is ruled. The repair itself is hers to rule: the ticket calls it "a new apply-time repair, so hers to rule".

**Asked, not yet ruled (put to her on 2026-12-24 at 10:15 MST, in plain chat in this effort's tab and on her questions page), in this record's words:**

- **P-1407-1 — the repair.** When a deleted note is put back, what should happen to what another device deleted along with it: (a) it comes back by itself, by the rule of 3.2's option A, with its two costs said to her (it changes "a delete wins over edits" for a delete that no longer stands, and its larger part is keyed on what one device remembers); (b) it is kept in the note's tray and the Trash for her to put back; (c) as today. Recommended: (a).
- **P-1407-2 — the order.** Whether A is built in the two parts of D-11, the emptied note (VX-1431) first, or as one build. Recommended: two parts. VX-1431 was filed Urgent as the architect's proposal; the priority is hers.
- **P-1407-3 — what the app says.** Under A, whether a line says so when a paragraph returns this way. Recommended: nothing. If the build starts before she answers, it is built saying nothing and marked PROVISIONAL.

**P-1407-1 — her answer (2026-12-24, about 15:15), her words:** "comes back by itself is the only thing that makes sense from a product perspective, but I am a little bit concerned about what you're saying about the delicate parts. what do yo umean changing "a delete wins over edits"? I think that if we need to look into rules to make this easier (like once deleted on one device, edits on another device won't be saved style of rule - i'm not saying that exactly, but I don't think that we should contort ourselves unnecessarily. do you get what I mean from an architectural perspective? "

- **What is ruled:** the behaviour. What another device deleted along with a note comes back by itself when the note is put back.
- **What is NOT ruled:** the rule underneath. She has not said to build section 3's option A, and asks whether a simpler rule would do. Nothing is built from section 3 until she says so.

**How the rule is being settled (2026-12-24, about 19:14).** In a dialog she chose the option "Two sides argue first (Recommended)"; she typed nothing, and the option's wording was not hers. Its substance: this design read, and a fresh reader who has seen none of it, each write down the simplest rule for delete, put back and edits on another device under which no words are lost, and what it costs a writer; one page then comes to her.

**The architect's answer to her question, as given to that argument on 2026-12-24** (the writing itself is with the wave's planning records, not in this repository): section 3's option A is not the simplest rule. It keeps today's way of deleting, in which one decision is stored and sent as a separate delete mark on every row under the note, and repairs what those copies break; that is why each cold read found another case. The simpler rule put forward for weighing: **a delete is a change to the deleted thing's own row and nothing else on the wire; what is under it is deleted with it only as each device's own bookkeeping, derived from that row, never sent as deletes of its own and never honoured when it arrives.** On paper it gives the behaviour she chose in every case of section 2 and 3.3, needs no per-device record and none of D-3's readings, and also covers a paragraph, a book and a tag put back. Its price is a change in what `deleted_at` means on a child row on the wire, which is a SyncSpec §12 event (the marker moves; no mirror column) and a wider review. It is reasoned, not traced through the code, and unread. Part 1 of D-11 (VX-1431's fix) is what every candidate does at that moment and was recommended to her as buildable first whatever she chooses. P-1407-2 and P-1407-3 are unanswered.

She was also shown, as notices that need no answer: that the fix does not by itself return paragraphs of notes that have already emptied (a recovery is its own work); what A leaves out on purpose (3.10); and the tickets VX-1418 to VX-1421.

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
| 0f | A second cold read, by another fresh `opus-reviewer`, of the amended design | DONE — 0 BLOCKER · 3 MAJOR · 4 MINOR · 2 NIT; its file kept verbatim (`notes/plans/vx-1407/design-read-opus-2.md`); every finding answered in 3.12; VX-1420 filed from it, VX-1421 from the architect's own trace |
| 0g | A third cold read, by a third fresh `opus-reviewer` | DONE — 1 BLOCKER · 3 MAJOR · 4 MINOR · 4 NIT; its file kept verbatim (`notes/plans/vx-1407/design-read-opus-3.md`); every finding answered in 3.13; the design amended in place |
| 0h | A throwaway probe of the third road on the two-device harness, on this branch and on the release commit `a5b970bd1` | DONE — red on both as the reading predicted, the control whole; the lines are in section 2; VX-1431 filed. The probe file is not in the repo |
| 0i | Her questions put to her (P-1407-1 to P-1407-3), in plain chat and on her questions page | DONE (2026-12-24, 10:15) — section 4. NONE IS ANSWERED |
| 0j | A fourth cold read of the text no reader has seen (3.13's last paragraph) | OWED before part 2 of D-11 is built; not owed for the stop. To be run by whoever starts the build, a successor of this session included: this session ran three reads and is near the length at which a lead hands over |
| 0k | The stop: the wave's coordinator told, with this file's path | DONE (2026-12-24) |

**2026-12-24, 19:20 to 19:26 — her answer, and the two-sided argument.** Her answer to P-1407-1 is in section 4: the behaviour is chosen, the rule is in question, nothing is built from section 3 as written. At the wave coordinator's asking this session wrote the neutral list of every case found in this corner (this effort's and VX-1334's) and then its own side of the argument, both in the wave's planning records. Next: each side reads the other's and replies; one page goes to her. Whatever rule she chooses gets its own design and cold reads before any build; section 3 stays as the record of the per-device design and of what three readings found in it.

**2026-12-24, 23:35 — at rest, at her word.** Her words of about 22:57 and 23:31 are in FOR A LATER READER. No new work starts in this round of efforts: the rule's design is not commissioned, and the small repair for VX-1431 is neither read cold nor built. VX-1431 set to High and VX-1407 to Needs Lillian on the board. This effort holds no slot and nothing of it runs.

**2026-12-24, 20:22 — where the effort rests.** The review of row sync is written and with her. Both cold readers, each before reading this effort's side, arrived at the rule this effort put forward in section 4: a delete marks only the thing she deleted, and what is inside hides and returns with it. They differ from this effort, and from each other, on how the rule is stored. This effort corrected their pages for fact only. What waits on her, in the order it is put to her: whether to take that rule and commission its written design; whether part 1 of D-11 (VX-1431's fix, with the correction below) may be read cold and built ahead of that design; and VX-1334's tag question. P-1407-2 and P-1407-3 fall away if she takes the rule and are otherwise still open. **Nothing is built.** If she commissions the design it is this effort's to write, tests first, with four points settled in it that the readers named: how the rule is stored (marks kept privately on each device, or no marks on the rows inside at all); libraries that already hold deletes whose kind cannot be told; whether the cleanup can erase a put-back another device has already had accepted; and what stays uncured after a lost reply. Section 3 below is then the record of the design that was not built, and of what three readings found in it. A session that writes the new design should be a fresh one: this one has run since the kickoff.

**2026-12-24, 19:39 — the argument became the first chapter of a wider review, and a correction to this record's own claim.** (This entry and the next were first dated 20:25 and "19:20 to 20:00"; those times were not read from the clock. The commits' own times are 19:39 and 19:26.)

- At about 19:33 she accepted a design review of the whole of row sync by two cold readers who built none of it; her words on it are with the wave's planning records. Its first chapter is this corner. This effort's page stands as the designer's side; it writes to neither reader and later corrects their pages for fact only. Nothing is built meanwhile, part 1 of D-11 included, unless she says it may be read cold and built ahead; that question is being put to her.
- **A correction to D-11's part 1.** This record says part 1 "closes the third road". It closes it when the note's row and its contents arrive in ONE download, which is what the probe showed. It does not close it when they arrive in two: the server holds back rows written in the last two seconds (SyncSpec §5), and a download can also stall before the note's row. Then "put-backs land first" has nothing to land, direction 2 stamps the contents and they upload dead, as today. At the next download the note's row arrives and F-1 returns the paragraphs; the note's filings, tags, references and lenses, stamped the same way, are not returned by a follow that covers paragraphs only. Read from the spec and the code, not run. Part 2's M-1 does not help there either (the stamp is the note's standing one when the contents arrive). Closing it needs either the wider follow of this design's first amendment (note-level rows at the event, with the Put back's guards and the twin rule, and its named edge), or a rule under which those stamps are never uploaded at all.

**Resumed on 2026-12-24 at 14:52** after every tab stopped at a usage limit at about 12:10. Nothing of this effort was running when it stopped (no builder, no reader, no build, no probe file in the tree), so nothing was lost. Her three questions were still unanswered and VX-1334 still held the `Sync/` slot. The one act on resuming: VX-1334's branch merged in and the design checked against it (the merges line below).

**For a session that picks this up.** The effort is at its design-read stop. Nothing is built. Three things start the build (section 5), and none is met. When they are: read this file whole, then run the fourth cold read on D-2's "put-backs land first", M-0, M-1 and M-3 before part 2; part 1 can be briefed without it. Batch 0 of part 1 starts from the probe's three cases (the stage coordinator's wave folder keeps a copy outside this repo; the script is described in section 2) and from D-10. Take in `origin/vx-1334-lost-reply-change` by merge first, or `origin/main` once that branch has merged, and check `meetServerRow`, `isOwnDeleteMeetingAPutBack` and `refusalMustWait` against 3.6 and 3.8 again.

**Merges taken from `vx-1334-lost-reply-change`:** the branch was made at `bd05f815d`; `e5be4c3e8` taken in on 2026-12-24 (that effort's record only; no source file changed); `d9e4a4329` taken in on 2026-12-24 (notes only, `main`'s among them; `Sync/Merge.swift` unchanged); `9d2b91914` taken in on 2026-12-24: **it changes the fourth condition** (a table test, `deathTakesAFamily`: a note, a book and a tag only) and the refused upload's wait (`refusalMustWait` asked first for every table; a put-off parent puts off its family's own deletes). The design was checked against it the same day: D-3's M-0 is no longer a change this design makes, M-4 is said as a second arm of the function as it now stands, and 3.8's account of the lift is rewritten. Nothing else in section 3 rests on the changed lines. Not re-read by a cold reader. VX-1334's lead has said its seam moves once more in its next batch (the list `deathTakesAFamily` renamed; this device's own delete of a row that is not a parent no longer waiting at version 0 unless a parent is put off; the three tables and the fourth condition unchanged): to be merged and checked again before any build here. `9d0d8adf3` taken in on 2026-12-24 at 14:55 (VX-1334's batch 3, eleven commits): the list is renamed `ownDeleteStandsOverAPutBack`, with its comment saying it is not every row whose death takes a family; in `refusalMustWait` this device's own delete of a row that is not a parent waits only once a parent is put off; the three tables and the fourth condition are unchanged. Checked the same hour: M-4 remains a second arm of the opposite shape (that function's first guard, the server's row dead and the local row live, is false for it); the lift of 3.8 reads the same against the new name; nothing else in section 3 rests on the changed lines. Not re-read by a cold reader. That batch also ran the script this effort passed on (a single paragraph whose delete was cut between two upload calls, then put back): red, the paragraph ends among its note's preserved originals; it is held there under VX-1436 and is not in this design. `46ac62b99` taken in on 2026-12-24 at 15:00 (that effort's record only; no source or test file changed, so the check above stands). VX-1334's third review round was running then: its sources can still move. `f9765308b` taken in on 2026-12-24 (that round's file and record; no source or test file changed). The round found E10 reached by a lost reply and left it to this repair: E10b. `f354751b8` taken in on 2026-12-24 at about 17:05 (ten commits): "is this my own upload" has one home, `isOwnUpload`, beside `meetServerRow`, asked by both callers, which VX-1334's lead says changes no behaviour; the two held pins of E10b and a third, green one. Section 3 names none of the moved lines. VX-1334's fourth review round was running then. `ec183b74e` taken in on 2026-12-24 (that round's file and record). The round found that "as today" for a note put back after a lost delete loses words of its own (3.8, corrected), and VX-1334's lead now recommends to her that the put-back stand. `998f314ee` taken in on 2026-12-24 at about 17:35 (doc comments and tests only; no code line changed). That effort's fifth and last review round was running then.
