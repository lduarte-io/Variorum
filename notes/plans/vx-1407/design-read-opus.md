# VX-1407 — the cold read of the design (section 3, with section 2)

Reviewer: `opus-reviewer`, zero context. Read against the tree at `1dd5fcb2c`. The design touches `Sources/VariorumCore/Sync/`, so its spec was read first and in full.

**Read in full:** `notes/SyncSpec.md` (first), `CLAUDE.md`, `notes/OverallModel.md`, `notes/AppSpec.md`, `notes/CoreDescription.md`, `notes/REVIEW_PROMPT.md`, `notes/sync-postmortem-fragments.md`, `notes/OperationContracts.md`, the record `notes/plans/fixes/vx-1407-put-back-keeps-words.md`; `Sync/Merge.swift`, `Sync/Repairs.swift`, `Sync/SyncEngine.swift`, `Sync/SentRows.swift`; `Operations+Placement.swift`, `Operations+FoldedWearings.swift`.

**Read in part:** `Operations+Container.swift` (delete and put back), `Operations+Reading.swift` (`restoreReadingRows`), `Operations+Ownership.swift` (the revival pass), `Operations+MCPRestore.swift` (`restore_note`, `restore_book`), `Operations+DocumentImport.swift` (its undo and redo), `Operations+NoteVersions.swift` (`restoreNoteVersion`), `Operations+Seal.swift` (`unsealReading`), `Persistence/Triggers.swift` and the later cascades and indexes in `Migrations.swift`, `Persistence/LocalMachineryRecreation.swift`, `Sync/SyncSchema.swift` (order, local-only set), `Sync/PurgeJanitor.swift` (sweep, collection, verdicts, returner), `Sync/PurgeFamily.swift` (`deleteLocal`), `Sync/BookWingMend.swift`, `Sync/SyncScheduler.swift` (the round), `Queries/Trash.swift` (block arm), `Queries/PoolAndTray.swift` (`trayBlocks`), `Queries/WingQueries.swift`; `LostReplyEdgeTests.swift` (the pin and its helper), one pin of `SyncConvergenceTests.swift`; VX-1334's record (sections 3.6 D-1 to D-5, 4) and its design read's M1; `vm-271-plan-sync-review.md` section 2.2.

**Run:** no build, no test. One throwaway in-memory `sqlite3` session (system SQLite 3.54.0, hand-typed copies of six tables with the shipped indexes) to confirm how the unique index and the query planner treat the put-back's own statements. It is not the app's SQLCipher build; the runs that would settle each finding are named OWED.

**Counts: 1 BLOCKER · 4 MAJOR · 4 MINOR · 2 NIT.** None is SPECULATIVE; every mechanism was traced by reading, none by a run of the package.

The direction is sound: Option A is the right one of the three, and the mechanism of section 2 is read correctly. What does not hold is "by the Put back's own statements": those statements are safe only under a dead note, and the completion runs under a live one.

---

## Findings

### B1 · BLOCKER · §3.6 D-3, D-4 · The put-back's statements break a live-unique index when the note is already live, and the download then fails on every round

**What is wrong.** D-3 has the apply run "the SAME statements" as the local put-back. Those statements have no guard against a live twin, because under a dead parent none can exist. `restoreReading` says so in its own comment (`Operations+Reading.swift`, above `restoreReading`): "Uniqueness is safe by construction: no live membership can exist for a dead reading". The completion runs under a LIVE note, so that ground is gone.

**The mechanism.** Tag T and note N are on both devices.
1. A tags N with T, unsynced: application `a1`.
2. B deletes N (stamp `s`) and syncs. A syncs: N dies, A's cascade stamps `a1` with `s`, A uploads it dead.
3. B puts N back and tags it T there: `a2`, live. (Or B had tagged it before the delete; the put-back revives `a2`.)
4. B downloads `a1`, dead on `s`, under a live N, with (N, `s`) in the record. Occasion (b) runs `UPDATE post_tag SET deleted_at = NULL WHERE post_id = N AND deleted_at = s AND tag_id IN (live tags)` (`Operations+Container.swift:833-839`).
5. `uq_post_tag_live(tag_id, post_id)` refuses. The error leaves the apply transaction and everything rolls back: cursor, rows, the emptied stage.
6. The next round resumes the same stage and fails the same way. `SyncScheduler` pulls before it pushes (`SyncScheduler.swift`, "Pinned: pull → push"), so nothing uploads from that device again either.

The in-memory check gave `UNIQUE constraint failed: post_tag.tag_id, post_tag.post_id` for both shapes: one live and one dead on `s`; two dead on `s`.

The same hole is in every sibling statement: `reading_post` (both devices file N in one book, `:824-832`), `lens_choice` and `canvas_layout` (`:859-874` and `flipBlockCascadeTombstones`), `block_tag` and `edge` (`Operations+Placement.swift:285-324`). Only the placement statement checks for a live rival (`:789-790`), and that check does not cover two placements of one block both dead on `s`. The roads that revive one row under a live parent already carry the guard this needs: `Operations+MCPWrites.swift:1146-1148` ("A live twin for the pair (added again since) keeps it"), `Operations+MCPLibraryEdits.swift:481`, `Operations+MCPWingMove.swift:370`, and `reviveApplication` in `Operations+FoldedWearings.swift` for retired tags. The put-back's own body is the one without it.

D-3's "completes every remembered stamp" brings the same failure to a local Put back: it throws, and she cannot put the note back.

**It is in the tree today, too, one step short of sync.** A tags N (`a1`, unsynced); B tags N with the same tag (`a2`) and deletes N; both sync. Each device now holds two applications dead on `s`, and `restoreContainer` throws on whichever device she presses Put back. This is a shipped bug by reading. It needs its own ticket, or to be fixed in the shared body and said so.

**Proposed change.** The shared body gets a live-twin rule for each of the six natural keys, stated in D-3: a row whose pair already has a live row stays dead; of several dead on one stamp, one revives, chosen by the §7 dedupe's own rule (the smallest id; for `reading_post` a member outranks an arrival). Both are converged bytes, so two devices agree.

**The pin.** Two devices, the script above, one case per table: the round succeeds, one live row stands, both devices byte-identical, outbox empty. Not reachable today; red against D-3 as written. Beside it the local one, red on today's tree: two same-pair rows dead on one stamp, `restoreContainer` does not throw. OWED: both, in a filtered core run.

---

### M1 · MAJOR · §3.1, §3.3 E9 and E11, §3.6 D-2 · A delete's stamp can also be replaced by another delete's, and the paragraph is then lost exactly as before

**What is wrong.** The design remembers stamps that were undone by a put-back. A note's stamp also changes when a dead row lands over a dead row: `merge` lets the server's row win whole (`Merge.swift:121-166`, no overlay when both sides are dead). Nothing records the old stamp, and rows dead on it no longer match anything.

**The mechanism** (she deletes the note on both devices).
1. A types K2 in N, then deletes N on A: N, K1, K2 and their rows die on `s2`. A is offline.
2. B deletes N on `s1` and syncs.
3. A syncs. N, K1 and their rows meet the server's and take `s1`. K2, V2 and P2 are A's alone and stay on `s2`. The local row was already dead, so `tombstonedParents` gets no entry (`Repairs.swift:206-212`). A uploads K2 dead on `s2`.
4. N lies in the Trash on `s1`. K2 is already on no surface (the Trash's `NOT (last_container_id IS NULL AND EXISTS …)` clause).
5. She presses Put back, on either device. (N, `s1`) is recorded and completed. K2 is dead on `s2`, which no record names. It stays dead on both devices and the sweep takes it.

So §3.1's sentence ("the note comes back with everything that was deleted along with it") does not hold under A.

**E9 has the same gap.** B deletes on `s1`, puts back, deletes again on `s2`, then syncs; A held K2 dead on `s1`. A's N goes from dead on `s1` to dead on `s2` in one landing and A records nothing. If she puts the note back on A, or on a third device, K2 does not come back there; it returns only if B, the one device holding (N, `s1`), syncs again. Also, E9's "the sweep takes it, as it takes the note" is not right: K2's clock runs from `s1`, so K2 is purged before the note she can still put back.

**Proposed change.** Say what happens when a container lands dead on one stamp over a local row dead on another: the rows under it still dead on the OLD stamp, and not delivered dead by the batch, take the NEW stamp and are enqueued (direction 1's shape). Likewise a row landing dead on a recorded stamp of a note that is now dead on another joins the standing stamp. The whole family then shares the note's stamp again, every existing exact-stamp Put back works on any device with no record, and D-3's "every remembered stamp" is no longer needed (see M2). The lesser form is to record (N, old stamp) at such a landing; it leaves the device that deleted second holding the only record. Either is part of the new §7 rule, so it belongs in what is put to her.

**The pin.** `aNoteDeletedOnBothDevicesKeepsTheParagraphOnlyOneOfThemHad`, put back on A and on B: K2 live in N at its place on both. By reading, red today and still red under D-2 as written. D-10's own weave reaches it, since it lets either device delete: its oracle would stay red after the fix.

---

### M2 · MAJOR · §3.6 D-1, D-3 (E9) · A record that never expires re-decides what an earlier put-back left out on purpose, on one device, with no sync involved

**What is wrong.** A put-back leaves some rows dead on `s` by rule: a filing in a book that is sealed or has moved to another wing, a wearing whose tag is dead. Canon calls these decided ("Rows whose story diverged stay as they are"; the code's "the row stays decided-dead"). They keep stamp `s`. D-1 keeps every stamp for good and D-3 completes all of them at each later put-back, against the guards as they stand THEN.

**The mechanism.** One device:
1. N is filed in book R (row M). She deletes N (`s1`). R is sealed while N lies in the Trash.
2. She puts N back. M stays dead: a sealed book takes back only a sealed note (P-13ic-U2-6, "it comes back OUTSIDE the edition"). (N, `s1`) is recorded.
3. She unseals R. The catch-up leaves M decided.
4. Weeks later she deletes N (`s2`) and presses Undo. D-3 completes `s2`, then `s1`. R is live, unsealed, in the same wing, so M revives.

N is now in a book it was not in when she deleted it. The same happens after a book moves out of the wing and back, and with a tag deleted and undone. Today the second put-back returns N exactly as it was.

B1's fix sharpens this: a twin left dead on `s` is a row a later completion will revive after she takes the live twin off.

A smaller form crosses devices. B puts N back with R sealed, then unseals R, then syncs. A sees both at once, completes against an unsealed R, and reverses what B's put-back decided.

**Proposed change.** A completion touches only rows that are late, never everything on the stamp:
- the local put-back completes its own stamp only (M1's re-stamp carries the E9 case);
- occasion (b) revives the rows the batch landed; for a block, that block's whole family on the stamp (its rows can arrive in different batches), but not the note's other filings and wearings;
- occasion (a) runs once, when the record is first made.
The cross-device form is then left over: either accept it and name it as an edge, or limit occasion (a)'s filings and wearings to the rows this device's own cascade took and direction 1 uploaded.

**The pin.** The one-device script above, asserting N is not in R after the second put-back. Green today, red under D-3 as written; it belongs in D-10's list of pins that must not move.

---

### M3 · MAJOR · §3.6 D-3, D-8 · "Nothing grows with the library" is false of the statements D-3 reuses

**What is wrong.** P1. The placement statement holds two uncorrelated subqueries: `block_id IN (SELECT id FROM block WHERE deleted_at IS NULL OR deleted_at = ?)` and `block_id NOT IN (SELECT block_id FROM container_block WHERE deleted_at IS NULL)` (`Operations+Container.swift:783-792`). SQLite builds each list whole. The planner's answer in the throwaway check: `LIST SUBQUERY 1 / SCAN block` and `LIST SUBQUERY 2 / SCAN container_block USING INDEX uq_cblock_ownership`. The lens-pick statement (`:866-874`) reads `SCAN lens_choice` outright, there being no index it can use; the canvas one scans `block`. So each completion reads every block and every live placement in the library.

For a press of Put back that cost has been there all along. The design moves it into the apply transaction, once per completed (note, stamp).

**And the widened child flip multiplies it.** D-3 runs `flipBlockCascadeTombstones` (seven statements) for every live block of the note at each completion. In a refused upload every chunk is its own pass (`SyncEngine.swift:310-401`), so a long note whose dead rows meet the upload pays its whole size once per 200-row chunk. A download is one transaction, so there it runs once.

**Proposed change.** Write the shared body's guards as correlated `EXISTS` / `NOT EXISTS` on the primary key and `uq_cblock_ownership`; reach lens picks through the note's lenses or its blocks (`idx_lens_choice_block`); flip children only for the blocks in the batch's scope (M2's rule gives that set). Then D-8 is true, and the local Put back gets cheaper too.

**The pin.** An `EXPLAIN QUERY PLAN` pin on the shared body's statements, no `SCAN` of a synced table: red today by reading. OWED on the app's own SQLite build.

---

### M4 · MAJOR · §3.8 · Under A the fourth condition can be lifted for notes, not for everything it covers

**What is wrong.** §3.8 concludes "under A the fourth condition can be lifted". `isOwnDeleteMeetingAPutBack` (`Merge.swift:92-96`) has no table test: it covers a block, a book and a tag put back as well as a note. A records and completes containers only (D-1 "'container' in this effort", §3.10). Lifted whole, the condition's protection goes for three parents A does not complete.

**The mechanism, a book.** A files note X in book R, unsynced (M). B deletes R; the reply is lost. A downloads R dead, its cascade takes M, A uploads M dead on `s`. B puts R back.
- With the condition: R returns to the Trash whole, M in it. One Put back returns R with X filed.
- Lifted: R stands. M arrives dead on `s`. No record names R. X is not in R, and the dead row reads as decided, so R's own collecting never seats it again.

A tag is the same with a wearing. A block is worse when the upload was cut between chunks: K's row lands and its reply is lost, its take and placement are never sent, A's cascade uploads both dead. Lifted, K stands and its placement lands dead: the paragraph leaves the note.

**Proposed change.** §3.8 says: the condition can be lifted for `container` rows. It stays for `block`, `reading` and `tag` until their put-backs are recorded too. The note's own children need no lift: they land dead by `merge` and occasion (b) returns them. Batch 2 becomes a table test: pins 7c (reply lost) and 7d, both notes, flip as §3.8 says; the tag pin `herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag` does not, and VX-1334's D-5 need not come back. VX-1334's lead should have this before P-1334-1's answer is built on.

**The pin.** Two scripts beside pins 7c and 7d: the filed note, and the paragraph cut between chunks (`FaultInjectingTransport` has the split), reply lost, put back. Green today, red with the condition lifted whole.

---

### m1 · MINOR · §3.3 E7, §3.6 D-7 · Something she removed after the put-back can take the old stamp and come back

**The mechanism.** The second road. B's delete of N is cut after its first chunk; A's cascade uploads the rest of the family dead on `s`, wearing `a1` among them. B puts N back, then takes the tag off N on purpose: `a1` dead on `t`, queued. B downloads `a1` dead on `s`. Both sides are dead, so the server's row lands whole and `a1` is now dead on `s`, under a live N, with (N, `s`) recorded. Occasion (b) revives it: the tag she took off is back. The same for a filing she removed, or a paragraph she deleted whose block row was not in the first chunk.

So "its own stamp, it stays deleted" (E7) and "never touches a row that is not a recorded put-back's" (D-7) are not exact, and E19 is not "the one place identity is not proof". It needs an interrupted upload, hence MINOR.

**Proposed change.** At the landing, a row that was already dead here on another stamp is not a candidate: it goes back to the stamp it had (for a block, with its `last_container_id`) and is enqueued. Or name it as an accepted edge beside E19.

**The pin.** The script above with a tag: N does not wear it at rest. Green today, red under the design.

### m2 · MINOR · §3.6 D-6 · The rows the completion changes are not only those whose `deleted_at` it cleared

D-6's heading is right; its method and its pin are narrower. The "family graph read before and after" walks rows on stamp `s`, and the pin reads rows whose `deleted_at` was cleared. Two writes escape both:
- `enforceOwnershipAfterRevival` tombstones or demotes OTHER memberships of the note (`Operations+Ownership.swift`, the loop's `membership.update(db)`). Example: A files N in owned book O, unsynced; B deletes N, puts it back and files it in plain book P. The completion revives O's row, the earlier one, and tombstones P's. Triggers are muted, so P's row is not queued. `repairOwnedExclusivity` then finds nothing wrong and queues nothing. The server keeps both live until another device repairs it.
- `voidPurgeIntents(container)` runs after the container's flip (`Operations+Container.swift:761`), so "the statements it runs after the flip" includes it, and it writes `purge_intent` rows.

**Proposed change.** In the apply, leave ownership to `repairOwnedExclusivity`, which has the same rank and enqueues every write: D-5 already hands it the revived posts. Say that the container's intent void is not part of the shared body. Word the pin as "every synced row that differs from before the completion is in `sync_outbox`".

**The pin.** That generic one, with the ownership script as one of its cases.

### m3 · MINOR · §3.6 D-10 · The evidence would not see B1, M2 or m1

- The weave types, deletes and puts back paragraphs. It never tags, files or picks, so it cannot reach B1.
- Its oracle looks one way: no typed paragraph is missing. Nothing says that a paragraph deleted on its own is still dead, so a completion that revives too much passes.
- E13's replay files, tags and refers from one device only, so no twin exists.

**Proposed change.** Add to the weave "tag the note with one shared tag" and "untag it", and give the oracle its second half: a paragraph deleted on its own, with no other device's delete racing it, is dead at rest, and an untagged note does not wear the tag. Add a twin to E13 (both devices file and tag the same).

### m4 · MINOR · §3.2 · The list of options leaves out A without the table, and does not say what the table buys

Occasion (a) needs no record: when the note lands live over a local row dead on `s`, the local row itself is the evidence. By that alone the first road heals (A completes when the put-back arrives, uploads, B receives), and so does the second (A's cascade took the children; A completes and uploads them). No table, no migration, no write in `Operations`.

What the table adds is occasion (b): the paragraph returns on the device she is looking at in its own next round, without waiting for the phone to sync again (E2), and on the second road the note does not stand emptied until then. I think that is worth the table. But she is asked to choose between A, B and C with "one small local-only table" as A's price, and the smaller form of A is not mentioned.

Also worth one line: B's single write under A. With `last_container_id` set at the cascade, anything A misses (D-9, M1) would list in the note's tray and not vanish.

**Proposed change.** Name both in §3.2 with the reason for the choice. No pin: a clarity finding, its justification is that the choice is hers.

### n1 · NIT · §3.5 · Canon and comments the change would falsify

Missing from the list: AppSpec §9's own one-line `restoreContainer` contract; OperationContracts' `restoreReading` line if the live-twin rule lands in the shared body; the comment above `restoreReading` ("Uniqueness is safe by construction", still true there, false of the shared body); the comment on `isOwnDeleteMeetingAPutBack` ("what its cascade took does not come back with the parent alone"), false for a note once A is built; the comment in `LostReplyEdgeTests.swift` that calls the hole held.

### n2 · NIT · §3.6 D-5 · The scopes the revived rows must join are named loosely

"The blocks whose takes changed, the placements, the posts whose memberships landed" should be the fields: `blocksWithVariantChanges`, `blockIDs`, `placementIDs`, `membershipPostIDs`, `liveMemberLandingPosts` (the wing mend's), `appliedPostTagTagIDs` (the sample dedupe's evidence occasion). `runPostApplyRepairs` takes `touched` as a `let` and computes `candidateBlocks` before direction 1 (`Repairs.swift:749-758`), so the completion must feed a `var` before that line's use.

---

## The review foci, one by one

1. **D-7's claim.** Not exact. Deleted on purpose: m1. Retired by rule at an earlier put-back: M2. Retired by a §7 repair: none found; the keeper, the dedupes, the furniture fold, the mend and OWNED exclusivity all stamp their own `nowStamp()`, never the note's. Named by a purge intent: only through an existing weakness (a version restore's block whose stamp another device's note delete replaced); the completion adds no new road, and the sweep then reads the intent as stale and voids it.
2. **The record's life.** Never recorded: a stamp replaced by another delete (M1). Outlives its use: M2. Copied, reloaded (`resyncReinitialize`), restored, exported: E14, E15 and D-1 hold. Mixed builds on marker 16: each writer stands alone, and an older build has nothing that fights it.
3. **The occasions.** Rows taken by the local cascade under a `merge`, children batches later, a stall, a refused upload's pass and a deferred row are all met (the stalled or deferred row lands later and is a candidate then). The state neither occasion reaches is M1's. One more, which heals itself: B deletes paragraph K1 after the put-back while A's edited take of it is dead on `s`; putting K1 back from the tray leaves the take dead until K1's own echo lands and the I10 rescue returns it, labelled "rescued". It is today's behaviour too.
4. **Two devices against each other.** No lasting alternation found. The note's own row settles by compare-and-set and the family follows it. One passing window in E10: if the undo's note row is refused and its children's are not, a device with the record revives them, then takes them down again when the note's row lands. E18: the usual order has only one device completing, since the other receives the revived rows in the same download as the put-back; where both do, the texts are equal and no take is minted.
5. **The order.** Right: after the settle and direction 1, before the I10 rescue. The scopes: n2. Nothing earlier should have run after it.
6. **The body.** Guards under a live note: B1. Partial state: a filing's book, a wearing's tag and a pick's lens are held by the foreign-key guard until they exist here. The wing carries no foreign key, but `revivalWingScope` compares the raw id for any wing but Home, so a wing row not yet here cannot make a book match wrongly. The widened flip is right in what it reaches and too wide in what it repeats (M3).
7. **Uploading.** m2.
8. **VX-1334's fourth condition.** For a note, neither of M1's two scripts leaves a member behind with A built and the condition lifted: B's own `restoreContainer` holds the record, the children land by `merge` and are completed in that transaction. For a block, a book or a tag it does: M4. Nothing in A depends on the condition. A also closes a case the condition does not: the note's delete heard, its children's chunk unheard, which today leaves the children dead under a live note.
9. **Cost.** M3. Occasion (b)'s own checks are bounded as D-8 says.
10. **VX-1414.** The cause is read correctly: the ride needs the text to be the only difference, which it is there; the intent fences the row; the saved version of now predates the words. Neither A nor B closes off a repair, and M1's re-stamp does not touch it (that note's stamp never changes).
11. **The purge.** A download precedes the sweep in a round, so a victim is completed before it can be collected. The horizon means every counted device has already received the victim's dead row before it is purged. The one early loss is M1's E9 case. The local-only road removes families through the same `deleteLocal`, so the record leaves there too.
12. **A or B.** A. B alone leaves her to find it, and nothing would tell her. The simpler A, and B's write beneath A, are m4.

---

## Clean bill

- **Section 2's mechanism is right,** step by step: `last_container_id` NULL at the mint, the cascade's stamp, direction 1 uploading the victims, dead rows landing as they are, no apply-time revival, and the three listings that miss the row. The sweep's block arm does collect it once the note is live.
- **The second and third roads are real** as traced: direction 2 stamps a live placement under a dead note, while the block and its take land live, and the placement statement handles that state.
- **Occasion (a)'s evidence is sound:** a container landing live over a local dead row is always someone's put-back, since a local delete still waiting wins the merge.
- **E6 holds:** block tags, canvas positions, lens picks and comments do follow the placement in the registry, and a take or an edge precedes it. Running the completion before the I10 rescue does keep the take unlabelled.
- **D-2's first writer covers every local road.** Every clear of a container's `deleted_at` in `Sources/` is the one line in `restoreContainerRows`; the undo, redo, import, duplicate and wire roads all pass through `restoreNoteFamily`.
- **Clearing the outbox entry is safe:** `merge` clears it inline when the dead row lands whole, and the completion enqueues afterwards in the same transaction.
- **No lockstep event:** a local-only table changes no wire byte and no marker, and the shape follows `SyncSentSchema` with the recreation map and the local-only set.
- **D-9's honesty about rows already lost** is right: such a row cannot be told from an undone paragraph.
- **B, C and what each costs** are described fairly, with m4's two additions.

## Runs owed when a build is allowed

1. `swift test --filter LostReplyStandingRuleTests`: the pin red with the reply heard, seen by this effort and not only by VX-1334's builder.
2. B1's local case on today's tree (two same-pair rows dead on one stamp, then Put back): expected to throw.
3. M1's both-devices script on today's tree: expected red.
4. M3's query plans on the app's own SQLite build.
