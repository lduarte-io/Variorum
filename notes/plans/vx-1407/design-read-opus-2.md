# VX-1407 — the second cold read of the design (section 3, with section 2)

Reviewer: `opus-reviewer`, zero context, a different reader from the first. Read against the tree at `df2fc6651`. The design will touch `Sources/VariorumCore/Sync/`, so `notes/SyncSpec.md` was read first and in full, before the record and before any code.

**Read in full:** `notes/SyncSpec.md` (first); the record `notes/plans/fixes/vx-1407-put-back-keeps-words.md`; `notes/REVIEW_PROMPT.md`; `notes/sync-postmortem-fragments.md`; `notes/plans/vx-1407/design-read-opus.md`; `CLAUDE.md`, `notes/OverallModel.md`, `notes/AppSpec.md`, `notes/CoreDescription.md`; `notes/OperationContracts.md`; `Sync/Merge.swift`, `Sync/Repairs.swift`, `Sync/SentRows.swift`; `Persistence/Triggers.swift`, `Persistence/SyncSentSchema.swift`; `Operations+Placement.swift`, `Operations+Deletion.swift`, `Operations+FoldedWearings.swift`.

**Read in part:** `Sync/SyncEngine.swift` (the push, the drain order, the download's row loop, `resyncReinitialize`, the helpers); `Sync/SyncSchema.swift` (the registry and its order, the local-only set, `SyncRow.apply`); `Sync/PurgeJanitor.swift` (`collect`); `Sync/PurgeFamily.swift` (intent completion); `Operations+Container.swift` (delete and put back); `Operations+MCPRestore.swift`; `Operations+UndoInverses.swift` (the two revive loops); `Operations+NoteVersions.swift` (`restoreNoteVersion`); `Operations+Ownership.swift` (the revival pass); `Persistence/Migrations.swift` (canvas, lens, comment cascades; the indexes); `Persistence/LocalMachineryRecreation.swift`, `Persistence/LibraryClassifier.swift`; `Queries/Trash.swift`, `Queries/PoolAndTray.swift`, `Queries/NoteVersions.swift`; `LostReplyEdgeTests.swift`, `SyncConvergenceTests.swift`, `SyncMergeTests.swift`, `SyncReconciliationProbeTests.swift` (the pins on this subject); QUESTIONS #143; VX-1334's record (section 3.6 and its rulings) and its design read's M1; the VX-805 record (P-805-B1).

**Run:** nothing. No build, no test, no SQLite session. Every mechanism below was traced by reading; the runs that would settle them are named OWED.

**Counts: 0 BLOCKER · 3 MAJOR · 4 MINOR · 2 NIT.** None is SPECULATIVE.

The amended shape is right: a body of its own, a paragraph's rows only, the move onto a standing stamp, no going back over earlier stamps. The first reader's blocker is closed by the text. What does not hold yet is the reach. The follow finds a paragraph only by a placement still dead on the old stamp, so E9, E10 and E3 fail as soon as the other device knows the paragraph (M1). Two things the design should say to her before she rules are missing or misdescribed (M2, M3), and one of them destroys words.

---

## Findings

### M1 · MAJOR · §3.6 D-4 (both moments), D-3; §3.3 E3, E9, E10, E20 · A paragraph is found only by a placement still dead on the old stamp, so the follow misses it whenever its placement, or the paragraph itself, was already known to the other device

**What is wrong.** Moment (1) reads "every paragraph of N still dead on `s` ... through N's placements dead on `s`". Moment (2) takes a `block` row only when it lands over a LIVE local row, and a child row only when its block is live. The rows of one paragraph do not always share a stamp: a placement, a block and a take are three rows that meet the server separately. Where the placement has already taken the standing stamp and the block or a take has not, nothing looks.

**Script 1, E9 with the paragraph already uploaded.** E9 and its pin cover a paragraph A had not sent. Take one A had sent and B had not yet received.
1. A types K2 and syncs: K2, V2, P2 are live on the server (version 1).
2. B, not having pulled, deletes N on `sB`. A deletes N on `sA`.
3. B's round. K2 and V2 land LIVE: a block has no cascade parent (`deadParentStamp`, `Repairs.swift:463-503`, `default: return nil`), and V2's block is live. P2 lands dead on `sB` by direction 2 (`:190-195`). B uploads N and P2 dead on `sB`.
4. A's round. N goes from `sA` to `sB`: writer 3 records (N, `sA`). P2 meets the server's row, both sides dead, the server's wins whole (`Merge.swift:121`): P2 is now on `sB`. K2 and V2 are not in the batch and stay on `sA`.
5. Moment (1) on A asks for N's placements dead on `sA`. There are none. K2 and V2 upload dead on `sA`.
6. B: K2 lands dead over a live row, but its placement is dead, so it has no live placement to read and is no candidate; and B holds no record of `sA`.

At rest on both devices: N and P2 on `sB`, K2 and V2 on `sA`. She presses Put back on either one. `restoreContainerRows` asks for blocks dead on `sB` (`Operations+Container.swift:735-743`), and its placement statement wants a block that is live or dead on `sB` (`:783-792`). K2 is not returned. The Trash does list K2, as a paragraph of no note; its own Put back finds `last_container_id` NULL and answers `.unplaced` (`Operations+Placement.swift:151-154`): live, in no note, on no surface. E9 says the opposite: "one Put back, on either device, returns all of it".

**Script 2, E10 the same way.** Steps 1 and 3 as above with B alone deleting (`s1`). A's cascade takes K2 and V2, direction 1 uploads them dead on `s1`. B puts N back (K2 and P2 live there), then deletes it again on `s2` before its next download. The download brings K2 and V2 dead on `s1` over rows dead on `s2`: the server's rows win, so both go BACK to `s1`. K2 landed over a dead row, so the second bullet does not take it; V2's block is dead, so the third does not. P2 is not in the batch. B ends with N and P2 on `s2`, K2 and V2 on `s1`. On A, N lands on `s2` and P2 with it, and moment (1) again finds no placement on `s1`. E10's "Either way it is in the Trash with the note" does not hold.

**Script 3, a new take or a comment on a paragraph both devices hold.** A adds a take V1b to K1, unsynced. Under E9, K1 and P1 take `sB` from the server, V1b stays on `sA`: P1 is not on `sA`, so K1 is not found. After the note's Put back, V1b is not in the fan; it lists in the Trash as a deleted take. A comment shows among the deleted ones. Under E3 the same: N, K1 and P1 land live on A in one download, no placement is dead on `s`, V1b stays dead on A. Only the other device's moment (2) would return it, and E3 is the case where that device never syncs again. §3.1 promises "with its takes and comments". E20 names a late comment and a late tag; it does not name a take, which is words.

**E20's reason is not right.** It says finding such a child's note "would need a scan of every placement". `idx_cblock_dead_block ON container_block(block_id, deleted_at) WHERE deleted_at IS NOT NULL` (`Migrations.swift:1110-1113`, `v1_34`) gives a block's dead placements in one seek, and `uq_cblock_ownership` its live one.

**Proposed change.** Say what a paragraph of N is, once, in D-3, and let both moments use it: a block with a placement in N that is live, dead on `s`, or dead on N's standing stamp.
- Moment (1): for every such block, whatever of it is dead on `s` follows. The cost is the note's placements and their children's seeks, once per event, which D-8 already accepts for the placements.
- Moment (2): any paragraph row landing dead on `s`, whatever the local row was, is a candidate through its block's placements (the two indexes above), and each placement's note is asked of the record. The third bullet's "block live, note live" goes; E20 is then built, not named.
- The gate that keeps her own acts safe is that same definition. A paragraph she deleted on purpose has its placement on its own stamp, so it is not a paragraph of N on `s` and is not touched.
- The move's condition gains "or live": direction 2 leaves a live block with a dead placement, and its placement must move too.

**The pin.** Three scripts beside `aNoteDeletedOnBothDevicesKeepsTheParagraphOnlyOneOfThemHad`: K2 uploaded before either delete; the same with put back and deleted again; a second take and a comment on a shared paragraph. Each puts back on A and on B and wants the paragraph live in N with its takes. By reading, red today and still red under D-4 as written. D-10's weave would reach scripts 1 and 2 (its oracle, "every such paragraph is dead with it on its one stamp", stays red after the fix); it never adds a take or a comment, so not script 3. OWED: all three, filtered.

---

### M2 · MAJOR · §2 (second road), §3.1, §3.2, §3.3 E5, §3.8, §3.10 · On the second road the note loses its OWN places in books, tags, references and lenses, not only what was added elsewhere, and she is told otherwise

**What is wrong.** §3.1 and §3.10 say what is not brought back is a tag, a filing, a reference or a lens "added to the note on another device in the gap". That is true of the first road. On the second road nothing was added anywhere, and the note comes back with its paragraphs and without the ones it had.

**The mechanism.** N is long: a chunk is 200 rows (`SyncEngine.swift:134`), and the drain goes in registry order, so `reading_post`, `post_tag`, `reference` and `lens` are the LAST of the family to be sent and the first to be cut off.
1. B deletes N. The chunk with N lands; B goes offline.
2. A takes the delete. Its cascade stamps N's filings, tags and references (`Triggers.swift:58-76`), its lenses and its lenses' picks (`Migrations.swift:239-256`), and direction 1 uploads all of them dead on `s` (`Repairs.swift:1302-1314`).
3. B puts N back. Its own `restoreContainer` revives them: she sees the note in its book, wearing its tags.
4. B's next download brings them dead on `s` over rows that are live and waiting. A tombstone wins (`Merge.swift:121`, server's row whole). D-7 does not touch them.

N is now out of every book it was in, on the device she pressed Put back on, and its dead filing reads as decided, so a book's own collecting never seats it again. References and lenses have no door that brings them back. This is today's behaviour, and no words are lost. But the design says A "covers all three roads", and the choice she is given describes a smaller loss than the real one.

**The same understatement is in 3.8.** With the fourth condition lifted for notes, and the unheard delete cut between chunks (VX-1334 M1's second script), what is lost is the note's whole set of filings, tags, references and lenses. Today's road sends the note to the Trash and one more Put back returns every one of them. §3.8 says the lift costs "a tag, a place in a book or a reference added on the other device in the gap". VX-1334's lead and P-1334-1 rest on that sentence.

**Proposed change.** Either:
- **(a) build it, narrowly.** A note-level row that lands dead on a recorded stamp over a row that was LIVE here is put back as it was, under the same twin rule. Neither of 3.10's two reasons applies to it: a filing a put-back left out by rule is not live here, so it is never touched (the first reader's M2 stays closed), and the row held its own place a moment ago. It is one more kind of row in moment (2), on the restoring device only; the other device receives the rows live. The lens must come before its picks.
- **(b) or say it.** §3.1, E5, §3.8 and §3.10 state that when a long note's delete was cut off mid-upload, the note returns with its paragraphs but out of its books and without its tags, references and lenses.

I recommend (a). Either way it belongs in what is put to her, because (b) is a cost of the option she is asked to choose.

**The pin.** The second road's replay with N filed in a book, tagged, with a reference and a lens, all known to both devices, the upload split before `reading_post` (`FaultInjectingTransport` has the split): after the put-back and both rounds, N is in the book and wears the tag on both devices. By reading, red today and red under the design. OWED.

---

### M3 · MAJOR · §3.1, §3.3 (no row for it), §3.6 D-7, D-10 · Words typed into a paragraph BOTH devices already hold are not in the design: in one order they are destroyed before the follow runs, in the other she gets a conflict take

**What is wrong.** Every script types a NEW paragraph. The commonest form of "typed on the other device, not yet received" is more words in a paragraph that has already synced once, a paragraph half sent by autosave included. The design has no edge for it, and D-7 says nothing in `merge` changes.

**Order 1: the words are gone.** N and K1 on both devices, V1 = "old".
1. A types on: V1 = "old, more", unsent. B deletes N on `s` and syncs.
2. A downloads the delete. A's cascade stamps V1; V1's own row then meets the server's, both dead, and the ride keeps "old, more" on the dead row, queued (`Merge.swift:233-239`).
3. A's upload does not land: the phone is suspended after its download, the connection drops, or B's put-back reaches the server first.
4. B puts N back and uploads: V1 is live with "old".
5. A downloads. N and K1 land live, and V1's rows meet: local dead, server live. `merged` starts as the server's row, so its text is "old", and the local tombstone is laid over it (`:121-146`). `rescueLosingText`'s arm for that pair rescues the SERVER's text (`:304-305`), so a card "old" is minted, and the ride asks for a dead server row, so it does not fire.

"old, more" is now in no row on any device: not in the note, not in the Trash, not on the dead take. It does not wait for the sweep. If A's upload is what is refused, the result is the same without the card (the block is still dead on A, `:311-315`). Moment (1) runs after the batch, when there is nothing left to revive.

This is today's code, not the design's doing. But a server row live over a take a cascade killed happens only through a put-back, so it is this ticket's own gap, and it breaks the rule §6 calls the one forbidden outcome ("deleting an edit nobody chose to lose"). QUESTIONS #143(a) records two corners of the ride; this is not one of them.

**Order 2: the words come back, with a conflict take.** A's upload lands first. On B, V1 is live with "old" and waiting (the put-back touched it), and the server's V1 is dead with "old, more". K1 is live, so B's "old" is minted as a `conflict` take (`:301-303`, `:323-329`); V1 lands dead with the new words and moment (2) revives it. The paragraph reads right, with a conflict take beside it holding what it said before, although nobody edited twice. Every shared paragraph she typed in during the gap gets one. (Today the reverse is shown: the old words stand, and the new ones list in the Trash as a deleted take.) On the second road the same mechanism runs the other way: if she types on in the paragraph on B after the put-back, and the late dead row brings the older words without its block in the batch, the revived take shows the OLDER words and her newest are in the conflict take. Today the conflict take, being the only live one, is what is shown. E18 calls this the rule for "two devices' texts"; here only one device typed.

**Proposed change.**
- Order 1 needs its fix at the meeting, not after it. A local take that is dead on a stamp the record says no longer stands was not deleted by her, so `merge` should read it as live; S5 then gives the row to the server's text and keeps hers as a conflict take. On a download the record is there in time: N's row precedes its takes in the drain order. On a refused upload N's put-back is not known yet, so the refusal should wait for the download, as `refusalMustWait` already makes the mirrored shape wait. That changes D-7's sentence and SyncSpec §6, so it goes to her with the rest. If the architect puts it outside this effort, it needs its own ticket at this one's priority, and §3.1 must not say that every paragraph typed elsewhere comes back whole.
- Order 2 needs a row in 3.3 and a sentence in what she is told: a paragraph that comes back this way may carry a conflict take. It bears directly on P-1407-2.
- The weave gains "type more into a shared paragraph", and its oracle a third side: the last words typed on each device stand in some live take, or on a take dead with the note.

**The pin.** Shared K1; A types on, unsent; B deletes and syncs; A runs `pull()` alone; B puts back and syncs; both settle: "old, more" is in a row on both devices. By reading, red today and red under the design. Its refused-upload twin: B's put-back lands between A's download and A's upload. OWED: both.

---

### m1 · MINOR · §3.3 E19, §3.6 D-7, D-3 · E19 is wider than it says: any act that let the paragraph go after the put-back is undone, and a live purge intent does not stop it

E19 names a paragraph she deleted on purpose. The same landing (a late row, dead on `s`, over a row dead on its own later stamp) meets every other act that releases a paragraph in that window. On B, after the put-back, she merges K1 and K3: both placements are tombstoned on the merge's stamp, the blocks stay live as lineage. A's late K1 and P1 arrive dead on `s`: P1 takes `s`, it names N, and K1 follows. K1 and K3 now stand in the note beside the merged paragraph that holds their words. The same after a fanned divide, a version restore, or Delete Now on the paragraph. In the last two a live purge intent names the block; it is revived all the same, and the sweep then completes the intent without honouring it (`FamilyVerdict.stale`).

It needs the interrupted upload E19 names, hence MINOR. But "what she gets is a paragraph back that she can delete again" is not all of it: she can get the same text twice.

**Proposed change.** E19 says "any act that removed the paragraph from the note after the put-back (a delete, a merge, a divide, a version restore)". And the body does not revive a block that a live purge intent names: one seek on `uq_purge_intent_live`. That makes D-7 true for the case focus 1 asks about.

**The pin.** The second road, cut so that K1's block row was not in the chunk that landed (its tombstone is then A's to send); put back on B; delete K1 there and press Delete Now; sync: K1 is not live. Green today (nothing revives), red under the design. OWED.

### m2 · MINOR · §3.5 · Three canon lines A contradicts are not in the list, and one of them is a recorded ruling against rules of this kind

- **SyncSpec §7, the deleted-Journal bullet, (5):** "a history-keyed rule would run unevenly (P-805-B1)". Its record is stronger: "Any rule keyed on local history would be applied by some devices and not others — non-deterministic, which §7 forbids" (`notes/plans/fixes/vx-805-journal-cluster.md`, line 277). A's table is local history, and E4 and E16 say plainly that some devices act and others do not. I think A is sound where that rule was not: a device with no record does nothing, it never chooses a different result, and the device that acts uploads what it did, so there is one outcome. The record has to say so. Without it the next reader meets a ruling and a repair that contradict each other.
- **SyncSpec §7's opening:** repairs are "all deterministic except the three seq-ranked arms below". A is a fourth exception, of another kind.
- **SyncSpec §6, the Tombstones row:** "Tombstone wins over edits — except ...". Under A a tombstone whose stamp no longer stands gives way to the note. (With M3's fix, the row changes again.)

**Proposed change.** Add the three to 3.5, and the argument above to 3.2 or 3.6. She should also hear in one clause that sync has refused a remembered-history rule before, and why this one differs. No pin: canon alignment.

### m3 · MINOR · §2, §3.1, §3.6 D-9 · A paragraph moved out of the note on one device, while the note is deleted on the other, is lost the same way, and neither the design nor its "not covered" list says so

**The mechanism.** M is Snippets, or any other container: moving a paragraph there is a door of the Mac app (`BlockTOCView.swift:445`), and "keep this one, throw the note away" is an ordinary reason to use it. A moves K from N to M and syncs. B, not having pulled, deletes N on `s`: K, its take and its placement die there. B's download brings the placement live in M; the local tombstone rides over it (`Merge.swift:125-126`): the placement is in M, dead on `s`, and uploads so. K uploads dead. At rest: M is live, K is dead on `s` in M. The Trash leaves it out (`last_container_id` NULL with a placement on the block's own stamp), M's tray too, and putting N back cannot reach it, since the placement names M. No put-back is needed for this loss, and the sweep takes K at the window's end.

K was "deleted along with" N and does not come back with it, so §3.1's sentence and §3.2's rule in one sentence are both broader than D-3 and D-4. Nothing in A closes off a repair for it.

**Proposed change.** One line in D-9, a sentence narrower in §3.1, and a ticket of its own. It loses words with two everyday acts and no interrupted upload.

**The pin.** For that ticket: the script above; K is live in M, or reachable, on both devices. Red today by reading. OWED.

### m4 · MINOR · §3.6 D-3 · The body's gates are stated for one row where they are needed for all

- **The revive** puts "only if K is live or dead on `s`" on the placement alone. K's takes and children "dead on `s`" are then revived under a K that is dead on another stamp. Reached when K1 was deleted on purpose after the put-back, K1's own row went up in the first chunk, and its take and placement arrive late from A: the placement's landing brings K1 as a candidate, and V1 comes back live under a dead block until the other device's direction 2 takes it down. The gate belongs in front of the whole body, as the move already has it.
- **K is never made live without a place.** As D-4 stands a candidate always has a placement on `s`. With M1's wider reach it would not, so the body should say it: K is revived only together with a live or a revived placement.
- **Edges.** The guard "its other parent is live" lists the tag, the lens and the container, not the edge's other block. Today's Put back revives an edge whose other block is dead; the apply on another device then takes it down on that block's stamp (`deadParentStamp`, the `edge` row), so nothing loops, but the parity proof needs to know which is meant. And the place of an edge is `(source, target, type)`: two blocks may hold a `derived_from` and a `version_of` at once.

**Proposed change.** The three sentences, in D-3. **The pin:** for the first, the script named there, asserting no live take under a dead block on either device after B's own download; red under D-3 as written. For the edge, one twin replay with two edges of different types between the same blocks.

### n1 · NIT · §3.3 E9 · A standing stamp can be older than the Trash's window

The stamp that wins is the server's, not the later one. If B deleted the note offline more than 30 days ago and A deleted it today, the note takes the old stamp and leaves the Trash at once (today's behaviour), and A's paragraph moves with it out of the window. It is no worse than today, where the paragraph is on no surface. `retrashNote` meets the same hazard and writes its own clock instead (`Operations+MCPRestore.swift`). One clause in E9.

### n2 · NIT · §3.3 E9 · "The whole family ... returns all of it"

It is the paragraphs. A saved version made only on A and deleted with the note stays on A's stamp (`versionHistoryDeletedWith` asks for the exact one) and lists in the Trash as a row of its own; a filing or a tag made only on A stays dead (3.10). Say "every paragraph".

---

## The first read's dispositions, checked against the text

| Finding | Honoured? |
|---|---|
| B1 | Yes. D-3 has a body of its own with a twin rule per place, and filings and tags of the note are out. m4 asks for the edge's type and for the gate in front of the whole body |
| M1 | In the rule, yes; in the reach, no. The base script of E9 holds. The same act with the paragraph already uploaded, or with a take on a shared paragraph, does not: this read's M1 |
| M2 | Yes. D-4's last sentence and D-2's writer 1 say it; the one-device script is in D-10 item 4 |
| M3 | Yes for the statements. But E20 leaves a case out on the ground of a scan that an existing index makes unnecessary (M1) |
| M4 | Yes for the condition's reach (`container` rows only). The cost the lift is given is understated (M2) |
| m1 | Named as E19, narrower than its effect (m1 here) |
| m2, m4, n1, n2 | Yes. n1's list is three lines short (m2 here) |
| m3 | Partly. The weave tags and its oracle looks both ways; it never edits a shared paragraph, adds a take or a comment, or looks at the note's filings (M1, M2, M3) |
| Focus 3 (`rescued`) | Yes, 3.10 |

## The review foci, one by one

1. **D-7's claim.** Deleted on purpose: E19, wider than named (m1). Retired by a §7 repair: none found. The Journal keeper, the dedupes, the furniture fold, the mend and OWNED exclusivity write their own `nowStamp()`, and the follow writes no filing. Named by a purge intent: yes, inside E19's window (m1); one seek closes it.
2. **The record's life.** Every road by which a container's stamp stops standing has a writer: the one line that clears it locally (`Operations+Container.swift:746`, reached by the Trash, the toast, the wire's restore, a book's return, the import's and the diverge's redo), a live landing, a dead landing on another stamp. A returning own upload that is KEPT is not a landing and needs none: writer 1 had already recorded it. Copied, reloaded, exported, a fresh device: E15, E16 and D-1 hold. What it can match wrongly: E19 and E21 only.
3. **The moments.** This is where the design falls short: M1's three scripts. The rest is met. A row the cascade took under a `merge` (bullet 2 reads the live placement before the landing, and this also covers a take or placement whose own returning upload is kept after the block's landing killed it); a stall (the rows past it land in a later batch and are candidates then); a refused upload's pass; a deferred row.
4. **Two devices against each other.** No lasting alternation found. The note's row settles by compare-and-set, a device only ever acts on stamps that are not its note's own, and what it writes is the note's present state, so the last landing of the note ends it. Three crossings traced: one device moves while the other revives; direction 2 kills a placement whose note's live row is late (the third road); both revive. E18 is right as to words. It does not say that a change of position or label made in between can lose to the other device's revival, by the ordinary server-wins rule.
5. **The order.** Right. After the settle and direction 1, whose sweep looks for rows on `s` and must see them before they move; before the I10 rescue and the pointer repairs. No later repair needs a scope the design leaves out, since the follow writes no filing or tag of a note.
6. **The body.** m4. The local Put back's move onto it: a placement whose block is LIVE also gets its takes and children back, which today's loop does not do (it walks only blocks dead on the stamp). That is right, and is a change to "returns what it returns today": say so beside the parity claim. The note-level statements that revive a departed block's canvas row and pick are not a paragraph's and must stay where they are.
7. **Uploading.** Sound. The follow runs after every inline `clearOutboxEntry`, and a row it changes while a later chunk of the same drain still carries the old bytes stays queued (`recordAccepted` compares contents). The generic pin is the right one.
8. **VX-1334's fourth condition.** With A built and the lift for notes, neither of M1's scripts leaves a PARAGRAPH behind; the second leaves every filing, tag, reference and lens behind (M2). Nothing in A depends on the condition. One thing the lift does not reach: when the note's and the block's replies came and only the take's was lost, the take's own delete still goes through `merge`, and if she typed on after the put-back she sees her older words with the newest in a conflict take (M3, order 2). A test on the record in place of the table ("the server's delete is on a stamp that no longer stands for this row's note") would keep those rows too and still leave a paragraph, a book and a tag put back on today's road.
9. **Cost.** Bounded as D-8 says, with M1's wider reach included: moment (1) is the note's own placements and their children, once per event. On a large first download each dead row costs a seek or two for nothing; one check that the record is empty skips them all.
10. **VX-1414.** Read correctly, step by step: the block's tombstone, the ride, the live intent that fences the row, the saved version made before the words came. Neither A nor B, nor the changes proposed here, closes off a repair. M3's first order is a neighbour of it (words clobbered on a take, no note dead at the end) but not the same cause.
11. **The purge.** A download comes before the sweep in a round, so a late row is followed before it can be collected; a moved or revived row has a new publication, so its family waits for the horizon again. The local-only road uses the same `deleteLocal`. A moved paragraph takes the note's clock, which can already have run out (n1).
12. **A or B.** A. B leaves her to find it, and nothing would tell her. I looked for a simpler A and found none that covers the same roads: clearing the stamp from each row as it arrives fails for a new paragraph, whose block and take come before the placement that says which note they belong to. A without the table is described fairly.

## Clean bill

- **Section 2's mechanism** is right at every step, and the three listings do miss the row: the Trash's block arm (`Queries/Trash.swift`, the `last_container_id IS NULL` clause), the tray, and the sweep's own-note test, which collects it.
- **The base cases of E1, E2, E3, E5, E7, E8, E9, E10, E11, E12, E16 and E17** hold for a paragraph the other device never received, as the design states them.
- **E11's stamp:** the wire's undo writes the original stamp back while it is in the window and its own clock after; both are safe under the record.
- **No guard is missing against a throw.** With the twin rule per place, every live-unique index a paragraph's rows can meet is covered (`uq_cblock_ownership`, `uq_block_tag_live`, `uq_edge_live`, `uq_lens_choice_live`, `uq_canvas_layout_live`); comments and takes have none.
- **The move is safe for the triggers:** the cascades fire only when `deleted_at` goes from NULL to a value, so writing one stamp over another starts nothing.
- **Moment (1) for a live landing** also works when the placement lands live under a block still dead here: direction 2 stamps it back onto the stamp, and the follow then finds it.
- **No lockstep event,** and the table's shape, its place in `localOnlyTables` and in the recreation map follow `sync_sent`.
- **D-9's word on rows already lost** is right: they cannot be told from an undone paragraph.
- **3.7** is right, option by option.

## Runs owed when a build is allowed

1. `swift test --filter LostReplyStandingRuleTests`: the existing pin red with the reply heard (still owed from the first read).
2. M1's three scripts, on today's tree: expected red.
3. M2's replay of the second road with filings, a tag, a reference and a lens: expected red.
4. M3's first order, by download and by refused upload: expected red. This one matters beyond the design, because by reading the words are in no row afterwards.
5. m3's script: expected red.
6. m1's script: expected green today.
