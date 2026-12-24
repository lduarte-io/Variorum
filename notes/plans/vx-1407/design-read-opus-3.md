# VX-1407 — the third cold read of the design (Opus, 2026-12-24)

The design read: `notes/plans/fixes/vx-1407-put-back-keeps-words.md`, sections 2 and 3, at `fb5178d87`. It will touch `Sync/`, so its spec was read first and whole.

## What was read

**In full, first:** `notes/SyncSpec.md`. **Then in full:** the record; `notes/REVIEW_PROMPT.md`; `notes/sync-postmortem-fragments.md`; `notes/OperationContracts.md`; CLAUDE.md, OverallModel and AppSpec (this worktree's are byte-identical to the loaded copies). **Code in full:** `Sync/Merge.swift`, `Sync/Repairs.swift`, `Sync/SyncEngine.swift`, `Sync/SyncSchema.swift`, `Sync/SentRows.swift`, `Sync/SyncRowDigest.swift`, `Persistence/Triggers.swift`, `Persistence/SyncSentSchema.swift`, `Operations+Deletion.swift`, `Operations+FoldedWearings.swift`.

**In part:** `Operations+Container.swift` (delete and put back), `Operations+Placement.swift` (`restoreBlock`, `flipBlockCascadeTombstones`), `Operations+UndoInverses.swift`, `Operations+NoteVersions.swift` (`restoreNoteVersion`), `Operations+Import.swift`, `Operations+Variant.swift` (`registerTextChange`), `Queries/Trash.swift` (the listing), `Queries/PoolAndTray.swift` (the tray), `Sync/PurgeJanitor.swift` (`collect`), `Sync/PurgeFamily.swift` (`deleteLocal`), `Sync/PullStage.swift` (its writes and its order), `Sync/TagFold.swift` (filing and settle), `Persistence/Migrations.swift` (every index), the fake server's `pull`, `vx495-pull-keyset.sql` (its order), VX-1334's record (searched), `LostReplyChangeTests`, `LostReplyEdgeTests`, `SyncReconciliationProbeTests` (P1), `SyncConvergenceTests` (the delete races, the random soak and its oracle), `OwnershipSoakTests`. The two earlier cold reads were read through their dispositions (3.11, 3.12), not opened.

Nothing was built or run. Each finding is from tracing the code, none has a red run behind it, and the run that would settle it is named as OWED.

## Counts

**1 BLOCKER · 3 MAJOR · 4 MINOR · 4 NIT.** None speculative.

## Findings

### [BLOCKER] B1 · record section 2 ("A third road"), 3.2 (B and C), 3.10, D-10 · the third road is an everyday one, and on today's tree it empties the whole note on both devices

**What is wrong.** Section 2 says a put-back's child reaching a device before the note's live row "needs the note's row to be refused and sent again after its children landed". It does not. The feed holds each row once, at its newest `server_seq` (`PullStage.rows`, `ORDER BY server_seq`; a later copy replaces the earlier one in `PullStage.stage`). So any later change to the note's OWN row moves it behind its children. Typing anywhere in the note changes that row (`registerTextChange`, `Operations+Variant.swift:800-824`), and so does a rename.

**The mechanism, on today's tree, with nothing typed on the other device:**

1. B deletes note N on stamp `s` and uploads. A syncs: N, K1, V1, P1 are dead on `s` there, nothing waiting.
2. B puts N back and uploads N, K1, V1, P1 live (say seq 100 to 103).
3. B renames N, or types in another paragraph, and uploads. N is now at seq 104.
4. A syncs. K1 lands live (a block has no dead-parent check). P1 arrives live while A still holds N dead, so direction 2 stamps it `s` and queues it (`Repairs.swift:190-195`; `deadParentStamp`, 463-503). Then N lands live. Nothing revives P1.
5. A uploads P1 dead on the version it just took, so the server accepts it. B holds P1 with nothing waiting, so it lands dead there too (`SyncEngine.swift:985-990`).

Both devices end with N live and none of its paragraphs. K1 is a LIVE block with no placement and `last_container_id` NULL: not in the Trash, not in the tray, not among the note's preserved originals. Step 4 also kills the note's filings, tags, references, lenses and canvas rows. The only condition is that A did not sync between steps 2 and 3, which is any phone asleep while she keeps working in the note whose delete she just undid.

No test shows it. The scripted put-back tests settle both devices straight after the put-back. `randomizedSoakConverges` does delete and restore notes, but it settles both devices after each burst, and its oracle (byte equality, I2, I10, defaults, positions) passes on a note emptied on both sides.

**Why it blocks.** What is about to be put to her rests on the smaller picture:

- "How she would meet it" is one unsent paragraph. By this reading it is the whole note.
- Option B is described wrongly for this road. Direction 2 stamps the PLACEMENT and the block stays live, so writing `last_container_id` would list each paragraph as a preserved original, not "as a deleted paragraph of that note", and the note would still be empty.
- Option C understates the loss the same way.
- D-10 has no script for this road, so batch 0 would not show it.
- The other parents share it: a book whose own row changed after its put-back loses every membership, not only one added in the gap.

Under A as written, F-1 does bring the paragraphs back (K1 live, P1 dead on `s`). The rest of what this order does to A's rule is M1.

**Proposed change.** Correct section 2. Run the replay before she is asked. Tell her the wider case. Give the road its own line in 3.3 and D-10. Consider a ticket of its own: this half can be fixed with no record and no table (M1 says how), and it is the more urgent half.

**The pin.** Two devices, replies heard. N holds two paragraphs, is filed in a book and wears a tag. B deletes, uploads; A runs a round; B puts back, uploads; B renames N, uploads; A runs a round; settle. Expect every placement, the filing and the tag live on both devices. By reading: red on today's tree. **OWED:** that one script, filtered.

### [MAJOR] M1 · D-2, D-3 (M-3, M-4), D-7, E22, E3, E5 · the rule assumes the note's row lands before its family; in B1's order the rule for typed words does not fire, and the words are destroyed

**What is wrong.** D-2 says the stamp is "already past for the family rows that follow the note's row in the same batch (`container` leads the upload order)". E22 and M-4 both rest on "the download brings the note's row first". The upload order does not decide the feed's order (B1).

**The mechanism (E22, with one rename added).** A holds V1 dead on `s` with her words riding it, still queued. The feed serves K1 live, V1 live, then N live.

- V1 meets while A's N still carries `s`, so `s` is not past and M-3 does not apply.
- `merge` runs as today with a dead local row and a live server row. The overlay keeps `s`, the server's text takes the row, and `rescueLosingText` mints the card from the SERVER's text, because K1 is already live (`Merge.swift:121-146`, `292-331`).
- A's words are now in no row. N then lands, F-1 revives V1, and both takes hold the old text.

M-4 only postpones the meeting to this same download. This is the loss that 3.12's M3 was accepted to close.

**Two more consequences.**

- The same shape one level down. If K1's own row was uploaded again after V1 (a callout, a name, a changed default take), then even with `s` past, the card is refused, because the rescue reads K1 as dead. The ride needs a dead server row. The words are lost again.
- Direction 2 kills the note's live-arriving filings, tags, references and lenses on A and uploads them dead. The follow never revives those (D-4). They come back only through B's M-1. So E3 is false for them when B never syncs again, and until B does, the note is out of its book on A.

**Proposed change.** In the download's row loop, land first the `container` rows that arrive over a locally DEAD row. Writers 2 and 3 then run before any family row, direction 2 meets a live note, and M-3 sees a past stamp in every order. Only those rows: moving a note's DELETE ahead of its children would make VX-1420's loss more common, because the cascade would take a paragraph whose move out arrives earlier in the feed. And for the card, read a block dead on a past stamp as live. Directions 1 and 2 themselves can then stay unchanged, as D-7 says.

**The pins.** (a) E22 by the download, with B renaming N after its put-back upload: A's words are in a live take on both devices. (b) The same, with B setting a callout on K1 in place of the rename. (c) B1's script, asserting the filing and the tag live on A after A's FIRST round.

### [MAJOR] M2 · D-3 (its place after the own-upload check), 3.8 · under M-1 the echo of her own delete overwrites what she did after the put-back

**What is wrong.** 3.8 says "the children need no lift at all, only the note's own row does", and that what the lift loses "is only this: a tag, a place in a book, a reference or a lens". Both are false once she changes anything after pressing Undo.

**The mechanism.** B deletes N; a child's upload lands and its reply is lost; B puts N back and types into V1. V1 comes back dead on `s`, one version up, identical to what B sent.

- `isOwnDeleteMeetingAPutBack` is true (server dead, local live), so the own-upload rule stands aside (`Merge.swift:69-96`).
- D-3 then applies M-1 and runs `merge` with the stamp left off. Two live rows differ in text, so B's own OLD text takes the row and the words she just typed go to a `conflict` take.
- For every other table the server's row wins whole. A comment she edited after the put-back loses that edit for good (`block_comment.text` is metadata), and a reorder, a chosen take or a label reverts.

This is the lost-reply echo VX-1334 exists to stop, and there is no second device in it.

**When.** With the lift: every child of an ordinary one-chunk note, on the simplest script (delete, lost reply, Undo, type). Without the lift: whenever the note's chunk was heard and a child's was not. Today her words stay on the row in both cases, because the children are dead by the cascade when their own rows arrive and are kept as own uploads (VX-1334's record, "A put-back family's children go by case 1"). In the second case that row is then in this ticket's hole.

**Proposed change.** Ask the past-stamp question first. A tombstone on a stamp that is past for the row is not "her own delete meeting a put-back", so the fourth condition should not hold for it. The own-upload rule then keeps the local row whole, takes the version and uploads. M-1 is left for rows this device did not send. Rewrite 3.8's list; VX-1334's lead is being told to rely on it.

**The pins.** B alone, upload chunk of one row: N's reply heard, V1's and a comment's lost; put back; type into V1 and edit the comment; sync. Expect the typed text in V1's row, no conflict take, the comment's edit standing. And, for the lift, pin 7c (the reply lost) with a change made after the put-back.

### [MAJOR] M3 · D-3 M-1 (a local row dead on its own stamp), E10, E19 · leaving the stamp off switches off the ride, and her latest words are destroyed

**What is wrong.** M-1 also covers a local row "dead on a stamp that is not past for it". With the server's stamp left off, `merge` sees a dead local row and a live server row, so the text rule for two dead rows no longer runs.

**The mechanism.**

1. N's family is split across chunks. B's delete of N lands, V1's does not. A takes the delete and uploads V1 dead on `s` with the OLD text (direction 1).
2. B puts N back, types into V1, then deletes N again on `t` (E10) or deletes that paragraph (E19). V1 is dead on B's own stamp with her new words, still queued.
3. B pulls A's row. Today both rows are dead, the text is the only divergence, and her words ride (`Merge.swift:233-239`).
4. Under M-1 the ride's test `server.isTombstoned` is false, the card is refused because the block is dead, and the server's old text takes the row.

Her newest words are in no row, and the next Put back returns the old text. §6 calls this the one forbidden outcome, and D-10's weave oracle ("the last words typed … on a take dead with the note") would fail on it. Without the split, when both devices typed, one text is lost either way; the design changes which one and does not say so.

**Proposed change.** Where the local row is itself dead, keep its stamp and keep today's rule for two dead rows, so the ride still runs.

One wording of M-1 would close this, M2 and m1 together: *the server's row is not a delete; the local row stands, with its own stamp or none, takes the server's version and stays queued. Only a take's text can still be the other device's words: where it differs, and the row is not one this device sent, S5 runs; where the block is dead, the local text rides as today.* E23 still holds under it.

**The pins.** E10 and E19 on the second road, with words typed between the put-back and the second delete: V1's row holds those words on both devices, and Put back returns them.

### [MINOR] m1 · D-3 M-1, 3.1, E5 · on the second road, what she changed after the put-back goes the server's way, though the other device changed nothing

A's rows there are only its cascade's stamps over the old content. M-1 lets them win "as for two devices changing one row". Each paragraph she typed into after Undo shows its OLD text, with her words in a conflict take. An edited comment loses the edit. A reorder reverts. A paragraph she moved to another note jumps back, since the move and the tombstone are one placement row. Today those rows die, so it is no worse than today, but 3.1 ("as it stood on the device she is on") and E5 ("those rows stay live") say otherwise. **Change:** M3's wording for everything but text, and say the text half in 3.1. **Pin:** the second road, with a comment edited and two paragraphs reordered after the put-back; both stand on both devices.

### [MINOR] m2 · D-3's place before `mustDefer`, 3.8 ("as today … A does nothing") · at base 0 the note waits and its children do not

`LostReplyEdgeTests.aPutBackOfANoteWhoseFirstUploadWasItsDelete(.upload)`: N is refused at base 0 and put off by `refusalMustWait`'s first arm, so B's N stays live and `(N, s)` reads as past. Its children then take M-1, which comes first. They merge, clear what was sent, and upload live while the server still holds N dead. The pin expects `sentRows` to hold the whole family, so by reading it goes red, and 3.8 names only 7c and 7d as moving. It still settles whole in the Trash once N lands. **Change:** keep the base-0 arm ahead of M-1, or let a row wait while its note's row waits. Name the pin in D-10's item 4. **Pin:** that test, unmodified.

### [MINOR] m3 · section 2 ("The root"), D-9, 3.2 · "such a row cannot be told from a paragraph she undid" is false in the ordinary case, and the option it opens is not weighed

The container cascade writes only `deleted_at` on a block (`Triggers.swift:59-79`). Every act on a block itself writes `updated_at` equal to `deleted_at`: `deleteBlockRows` (`Operations+Deletion.swift:303-304`), `revertStructural` (`Operations+UndoInverses.swift:357-358`), `restoreNoteVersion` (`Operations+NoteVersions.swift:234-235`), `revertImportedBlocks` (`Operations+Import.swift:167-168`). So a dead block whose `updated_at` differs from its stamp, whose `last_container_id` is NULL, and whose placement is dead on that stamp in a note not dead on it, says by itself "I died with that note, and that delete no longer stands". Every device reads the same bytes.

That reaches what the record cannot: E4, E15, E16, and rows lost before the fix ships. It would also answer P-805-B1's objection outright. It is not airtight. Where another device changed the same block row, the overlay lands her deliberate delete with the other device's `updated_at` and no remembered note (VX-1421's shape), so this test would bring that paragraph back. That may be reason enough to keep the record. **Change:** correct D-9's sentence, and give this variant a line in 3.2 with the reason, including whether a one-time look for rows already lost inside the Trash's window is worth offering her. **Pin:** a paragraph undone and one taken by a note's delete, told apart by the two columns; and the VX-1421 case showing the false match.

### [MINOR] m4 · D-4 ("with one stated difference") · the new body's guard on an edge changes today's local Put back, and a lineage link is lost for good

`flipBlockCascadeTombstones` revives every edge on the stamp with no guard (`Operations+Placement.swift:285-290`). D-4 revives one only where its other block is live. A paragraph in N is a copy of snippet P; N is deleted on `s`; P is deleted later on `u`; N is put back. Today the edge returns. Under D-4 it stays dead on `s`, and P's own put-back looks for `u`, so nothing ever revives it. **Change:** no other-block guard on the local road, or state it as a second difference with its cost. **Pin:** that script on one device: the lineage edge is live after both put-backs.

### [NIT] n1 · D-3's words ("a row's note")
A lens pick is reached only through its block, and a canvas position only through its container, but each dies by either parent's cascade. On the second road, a pick for a block that has since moved to another note, or a canvas position remembered in the old note, is not recognised and dies. Say "through either parent", as an edge already is.

### [NIT] n2 · 3.5
SyncSpec §5's "locally clean → write it + its `sync_version`" becomes false for a clean row under M-1, and so does the comment on the pull in `SyncEngine.swift:643`. If M1's fix is taken, §5's order of application changes too. None is listed.

### [NIT] n3 · 3.3
No edge says what happens when she has sealed the note, or its book, since the put-back and a paragraph then returns into it. Precedent answers it (a repair is not authoring; `resolveSyncConflict` lands under a seal; an ordinary arriving paragraph does too), so it needs a line, not a question.

### [NIT] n4 · 3.11
Pointers left behind by the renumbering: B1's and M1's "(D-3, …)" now mean D-4, M2's "moment (1)" no longer exists, and M4's "batch 2's pins" is batch 3.

## The review foci, one by one

1. **D-7's claim.** No state found where the rule revives something she deleted on purpose, something a §7 repair retired, or something a live intent names: each carries its own stamp, and a repair stamps with its own clock. It does destroy words she typed (M2 demotes them, M3 loses them).
2. **The record's life.** Sound. One local site clears a container's tombstone (`Operations+Container.swift:746`), and it is the body D-2 names. A reused stamp (the undo of the wire's `restore_note`) is right by the definition of "past". A device that never held the note dead writes nothing: E4.
3. **Where rows meet.** M2, M3, m1, m2, n1; the order, M1. M-4 cannot wait for ever: a refusal proves a server version above the row's base, so that state lies past the cursor.
4. **The follow.** Every road I could build to a paragraph dead on a past stamp reaches F-1 or F-2, B1's and one split by a stall included. The gate and the move hold.
5. **Two devices against each other.** No pair found that alternates without end. A's direction 2 against B's M-1 settles in one more exchange, if B syncs. E18 holds.
6. **The order (D-5).** Right, and the scopes are the ones the later repairs read.
7. **Uploading (D-6).** Nothing found that stands and never uploads. A row M-1 keeps is also in `arrivingDeadIDs`, so direction 1 would skip it if the note then dies in the same batch; M-1's own enqueue covers that.
8. **VX-1334 and the lift.** M2, m2. `sync_sent`'s invariant holds.
9. **Cost.** Holds. Every child table has a full index on `block_id`, edges on both ends, dead placements on `idx_cblock_dead_block`.
10. **VX-1414.** The cause is read correctly, and nothing in A or B closes off a repair there. M-4 does not reach it: the note is live and has no standing stamp.
11. **The purge.** Nothing found beyond E17.
12. **The choice.** A over B still holds, more strongly after B1. Neither meeting place can be dropped, but M1's reordering alone closes B1 with no record. m3 is the variant not weighed.
13. **Canon.** 3.2's answer to P-805-B1 holds: the device without the record does what it does today, and the other's upload decides. n2 for the missing lines.

**The earlier dispositions.** Honoured by the text, except: 3.12's M3 (E22 fails in B1's order: M1 here); 3.12's m1, whose stamp is kept while the words are not (M3 here); and "the one stated difference" (m4 here).

## Clean bill

- Section 2's first road, step by step, and the three listings that miss the row (`Trash.swift:298-311`, `PoolAndTray.swift:181-191`, `PurgeJanitor.collect`'s block arm).
- The second road, and that M-1 keeps the restoring device's own live filings, tags, references and lenses on it.
- E1, E6, E7, E8, E9, E11, E14, E18, E20 and E23 as written.
- The record as a local-only table: no lockstep event, no backfill, kept by `resyncReinitialize`, gone with the note's purge.
- Writing one stamp over another starts no cascade: the triggers fire only from NULL.
- VX-1420 and VX-1421 are separate and rightly outside.

## Runs owed (none was made)

1. B1's script on today's tree. This one first: it decides what she is told.
2. M1's (a) and (b), by reading red on today's tree.
3. M2's and M3's scripts. They bite only once M-1 exists, so they belong in batch 0 beside the pins that must not move, with the text half as the assertion.
4. The weave (D-10, item 5) with an upload chunk of one row and with lost replies. As described it syncs whole rounds only, so it cannot reach the second road, M2 or M3.
