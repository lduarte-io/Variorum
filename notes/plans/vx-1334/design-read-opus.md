# VX-1334 — cold read of the build design (section 3.6)

*A cold reader's findings on `notes/plans/fixes/vx-1334-lost-reply-change.md` §3.6 at `40368c9fa`. Nothing of the design is built; every mechanism below is traced by reading the tree. Nothing was prototyped (the brief allows no file but this one), so no finding here has a red run behind it: each names the pin that would give it one.*

**This diff will touch `Sources/VariorumCore/Sync/`.** Its spec was read in full first.

## What was read

**In full:** `CLAUDE.md`, `notes/CoreDescription.md`, `notes/OverallModel.md`, `notes/AppSpec.md`, `notes/SyncSpec.md`, `notes/sync-postmortem-fragments.md`, `notes/REVIEW_PROMPT.md`; the record file whole. Code: `Sync/SyncEngine.swift`, `Merge.swift`, `Repairs.swift`, `TagFold.swift`, `PullStage.swift`, `PurgeFamily.swift`, `SyncSchema.swift`; `Persistence/SyncPullStageSchema.swift`, `LocalMachineryRecreation.swift`. Tests: `LostReplyChangeTests.swift`, `FaultInjectionSyncTests.swift`, `TagPathFoldSoakTests.swift`, `Support/ProductionRound.swift`, `Support/FaultInjectingTransport.swift`, `Support/WireShapedTransport.swift`.

**In part:** `Sync/PurgeJanitor.swift` (the sweep's family loop, `reconcileLedger`, `collectRoots`' arms, the verdict, `deleteFamilyLocally`, `healPurgeOrphan`, `reonboardFromAccount`, `LocalPurge.sweep`); `SyncScheduler.swift` (the round, `retire`); `SampleLibraryDedupe.swift` (the occasions, `retireSignedOutCopyIfOutranked`); `SyncEncryption.swift`; `SupabaseTransport.swift` (the wire types); `Persistence/Triggers.swift`, `StorePlaintextExport.swift`, `LibraryClassifier.swift`; `Operations+Container.swift` (delete, restore), `Operations+UndoInverses.swift`, `mintBlock`; `Queries/Trash.swift`, `PoolAndTray.swift`; `Server/supabase/13_phase13i_wings.sql` (`sync_push`) and the mirror's non-text column types; `notes/plans/vx-1186/design.md` §5; the colour pins in `TagFoldWriteSideTests.swift`; the orphan pins in `SyncConvergenceTests.swift`; `SupabaseIntegrationTests.swift`; the head of `Tools/WalkKit/first-run-walk.sh`.

**Run:** `taskpolicy -b swift test -j 4 --filter "TagFoldColourTests"` — `Test run with 3 tests in 1 suite passed after 1.184 seconds.` (today's behaviour that M2 says the design loses on one road).

## Counts

**BLOCKER 0 · MAJOR 4 · MINOR 4 · NIT 3.**

The shape of the design is sound: a set per row, one home for the rule, written before the call, nothing on the wire. M2 and M3 are one-line changes to D-4 that also shrink the diff. M1 is a consequence to rule on and record, not a reason to stop. M4 is a hole in the evidence.

---

## MAJOR

### M1 · §3.3 E6, §3.6 D-9 · A put-back that now stands can leave another device's words on no surface, and the purge then takes them (focus 1)

**What is wrong.** D-9 argues row by row: the server's row holds nothing the local row has not replaced. That is true of the ROW and false of the FAMILY. Recognizing her own tombstone of a cascade parent keeps the parent live, but another device has already honoured that tombstone, and what its cascade took does not come back.

**The mechanism.** A and B hold note N with block K1.
1. A types a new paragraph in N, offline: block K2, take V2, placement P2, all unsynced. `mintBlock` leaves `block.last_container_id` NULL (`Operations+Structural.swift:1227`).
2. B deletes N. The upload lands, the reply is lost: N, K1 and their rows go up dead on stamp `s`.
3. A's round: N's tombstone wins, A's cascade kills K2, V2 and P2 on `s` (`Triggers.swift`, `cascade_container_tombstone`, `cascade_block_tombstone`), and A pushes all three dead.
4. B, still offline, puts N back. N and K1 are live again. B has never heard of K2.
5. B's round. N's and K1's tombstones are B's own, so by D-4 case 1 they stay live and upload. K2, V2 and P2 arrive dead on `s` and insert as they are.
6. Both devices end with N live and K2 dead.

K2 is then on no surface. The Trash refuses it: `last_container_id IS NULL` with a placement on the block's own stamp (`Queries/Trash.swift`, the `NOT (b.last_container_id IS NULL AND EXISTS …)` clause). The note's tray refuses it: it asks for `last_container_id = :post` (`PoolAndTray.swift`, `trayBlocks`). `restoreContainer` cannot reach it, because N is not deleted. And `PurgeJanitor.collectRoots`' block arm does take it, since its note is no longer dead on that stamp, so after the Trash window the paragraph is physically purged.

**Today, the same script is recoverable:** N's tombstone wins on B, the whole family lies in the Trash on `s` with K2 in it, and one Put back returns everything (`SyncConvergenceTests.writingIntoAConcurrentlyDeletedPostConvergesAndStaysRestorable` pins that contract).

**A second script, with no unsynced work on A.** N's family is over one push chunk (200 rows, about 67 paragraphs). The chunk with N's own row lands and its reply is lost, so the later chunks are never sent. A pulls N dead and pushes dead every child the batch did not deliver (`enqueueSuppressedCascadeVictims`). B puts N back: N is recognized and stays, but those children's tombstones are A's, not sendings of B's, so case 2 lands them. N ends live with some or all of its words dead or unplaced.

**In fairness.** This is what happens today whenever the delete's reply IS heard and the put-back crosses the other device's round. The design does not invent the hole; it brings the lost-reply case into it, from a place where today's outcome was recoverable. R-1334-1 settles that the put-back stands, and I do not reopen that. But E6 says "It stays put back, and the put-back uploads" with no condition, D-9 is headed "why a wrong 'this is mine' cannot lose anything", and section 4 records that she was told the put-back stays put back, without this.

**Proposed change.**
- E6 and D-9 state the true claim: recognizing an own upload gives exactly the state she would have had if the reply had been heard, no better.
- Two pins in `LostReplyStandingRuleTests` for the first script, the reply heard and the reply lost, each asserting that K2 can still be reached (live in N, a Trash row of its own, or dead together with N), held as known issues naming a new ticket. By reading, the heard one is red today; the lost one is green today and red under the design, so it is the honest record of the cost.
- A ticket for the hole itself. One candidate for it: when a cascade parent's own tombstone on stamp `s` is recognized while the parent is live here, the rows under it that are dead on exactly `s` are revived by the restore's own exact-stamp rule. That is a new §7 repair, so it is outside this effort (section 6) and hers to rule.
- The notice to her gains one sentence: something the other device added to the note in the gap does not come back with it.

### M2 · §3.6 D-4 case 1, §3.3 E14 · An own upload identical to what the device still holds must take today's road; skipping its landing loses the tag fold's "spent" step, and her cleared colour comes back (focus 5)

**What is wrong.** Case 1 covers two different things: the local row has CHANGED since the sending (there is something to protect), and the local row is STILL the row that was sent (there is nothing to protect). For the second, D-4 clears the outbox entry and runs no landing and no repair. E14 says "no repair has anything new to do". One does: a repair whose condition is "this row is no longer in the outbox", and which runs only when a tag row lands.

**The mechanism.** `settleClassColour`'s rule 2 spends a retired copy's colour only once the survivor is not in the outbox (`TagFold.swift:268`), and it runs only for tags in `touched.landedTagIDs` or `foldedTagIDs` (`settleBatchTags`, `TagFold.swift:283`; fed by `noteApplied`, `Repairs.swift:521`).
1. A pushes tag U, coloured. B holds T at the same path, earlier-created, no colour. B pulls: U is retired into T, T takes U's colour (rule 1). T and U are both queued, so U is not spent.
2. B pushes T and U. Both land; the reply is lost.
3. B's next pull brings both back, each identical to what B holds.
   - **Today:** both go through `merge` and `writeResolvedRow`, both entries clear, `landedTagIDs = {T, U}`, the settle finds T out of the outbox and spends U's colour.
   - **Under D-4:** both entries clear and nothing lands. `settleBatchTags` returns at its first guard. The cursor has passed both rows, so no later echo brings them back. U keeps its colour.
4. The other device is asleep. She clears T's colour on B; it uploads and is accepted; at the next pull its echo lands, the settle runs, T has no colour and U still has one, so rule 1 carries U's colour back onto T and pushes it.

Her clearing is undone. `notes/plans/vx-1186/design.md` §5 accepts that risk only "between a carry and the round trip that clears the retired copy"; D-4 stretches it until some other device settles the class. `TagFoldColourTests.aClearingOfTheSurvivorAfterTheCarryStands` pins the contract for the heard reply (green, run above).

The general point: an own accepted row's echo is a real occasion today. It is how every "this row landed" repair (`noteApplied`'s sets, `liveMemberLandingPosts`, the sample dedupe's evidence) sees this device's own rows once they are settled. A row case 1 leaves queued will upload again and echo again, so nothing is lost there. A row case 1 clears will not.

**Proposed change.** Case 1 gains one condition: the server's row is one this device sent AND the local row's own digest differs from it. Then the local row stands and its outbox entry always stays. When the two are equal the row falls to case 2, which is `merge` as today and then the entries cleared. `aLostAckReconvergesWithNoDuplicateApplicationAndNoTextLoss` and `theLostAckEchoMintsNoSpuriousConflictVariant` already pin that road as harmless. "Cleared only when the local row's own digest equals the server's" then disappears from the new code, E14 becomes true, and the diff is smaller.

**Pin.** The script above (`FaultInjectingTransport.armDropAckOnNextPush` on B's push of the fold, then only B's rounds): U's colour is NULL after B's next round, and her clearing of T stands. Green today, red under D-4 as written, green with the condition. The randomized test cannot see it: I5 does not ask at a path with a clear.

### M3 · §3.6 D-4 case 1, D-9; R-1334-1's Limit; E9, E12 · Identical content is not proof the row is this device's upload; the version is, and the design does not read it (focus 1)

**What is wrong.** Case 1 asks only for an equal digest. Another device can change the row and change it back, and the row it leaves is then byte-identical to an old sending. The ruling's own Limit says that when another device changed the same row in the gap, today's rule still applies.

**The mechanism.** Six synced tables carry no `updated_at`: `setting`, `reading_post`, `post_tag`, `block_tag`, `edge`, `commit_point`. A change and its reversal there leave identical bytes. `receipt_style` is `quiet` on both at version 5.
1. B sets `toast`. It lands as version 6; the reply is lost. B writes down the digest of `(receipt_style, toast)`.
2. A pulls, sets `off` (7), then sets `toast` again (8).
3. B has meanwhile set `quiet`, still at local version 5.
4. B pulls version 8. The digest matches, so case 1 keeps B's `quiet` and uploads it over A's choice.

By E9 and the Limit, A's row should win: A changed the row in the gap, twice. The same shape is a pin put on and taken off a membership (`pinned_at` back to NULL). E12 has it too: a restored older copy carries `{toast}` and a pending `quiet`, and later changes on the live library that end on the same bytes would let the old copy's pending change overwrite them.

It is rare and what it costs is one setting or one pin, so I would not call it more than this. But the exact test is one comparison and it makes the rule's sentence true.

**Proposed change.** Case 1 also requires `server.syncVersion == local.syncVersion + 1`. This is exact, not a heuristic: a sending can only have landed at its base plus one (`13_phase13i_wings.sql`: a new row at 1, a matching base at `current_version + 1`), and the local version cannot have moved while entries stand, because every road that moves it (accept, `merge`, a refusal with no row, the reload) also clears them. No local write moves it either: the undo inverses re-read the row before they write it. D-5 uses the same test. E9 then holds with no exception, and a stale entry can only ever match in the one version step where it could have landed. What remains is another device writing the same bytes as the very next version while this device's own sending never arrived; there the content and the step are both the ones B sent, and nothing is lost.

**Pin.** The script above, plain expectations, in `LostReplyStandingRuleTests`: A's `toast` on both devices. Green today, red under D-4 as written.

### M4 · §5 evidence 5, §3.3 E15, §5a O-2 · No gate runs the comparison against the real server, so the fix could be inert in production with everything green (focus 6)

**What is wrong.** E15 says a digest that fails to match because of how the server wrote a value back is "guarded … by one real round at the gate". A real round with no lost reply never runs the comparison. Every row is accepted, `recordAccepted` clears its entries, and its echo lands on the clean road, which reads no digest. The walk named in evidence 5 checks sign-in, the vault row, the cursors and that data rows exist. So a spelling difference on, say, every `container` row would pass every core test (the fake server normalizes through the app's own coding), pass the real round, and leave P1, P2 and P5 broken for her, silently: D-9 makes a failed match look exactly like today.

I found no such difference by reading: every mirror column is `text`, `bigint`, or one of the three `double precision` ones, and `owner_id` is compared as text by the server's own guard. The finding is that nothing would show it if I am wrong.

**Proposed change.** O-2 says no lost reply can be staged on the real server without a throwaway one. The comparison does not need a lost reply: every accepted push already comes back as an echo. Add a check that compares the two on ordinary rounds. In DEBUG builds, when a CLEAN row arrives at the version the device already holds, compare the digest of the local row with the digest of the arriving one, and log the table and the differing column names (never a value) on a mismatch. Then evidence 5's real round is a real test of D-2 across every table it touches, the dev store checks it whenever it syncs, and the fake-server suites check it for free. The gate line reads "N echoes compared, 0 differed", with N over 0 asserted. Rows with fractions stay O-2's open item unless a canvas row is put in the round.

---

## MINOR

### m1 · §3.6 D-3, D-4, D-6 · D-6 is false on one road: a chunk sent after a purge in the same drain (focus 2)

The drain builds its batch once and cuts the chunks from that snapshot (`SyncEngine.swift:248–263`). If chunk 1 meets `.purged`, `PurgeFamily.deleteLocal` removes the whole family, its outbox rows and (by D-4) its entries. Chunk 2 may still hold rows of that family, and D-3 then writes digests for rows that no longer exist. They clear if the outcome is `.accepted` or `.purged`. They do not clear if the reply is lost, or if the row is refused with a current row: that takes the "row is gone" branch (`SyncEngine.swift:345–358`), which D-4's list of clearing sites does not name. Those entries then name no outbox row and no road ever clears them. Nothing is lost by it, but the invariant every suite is meant to assert is false, and suites that run small batches could turn red on it.

**Change.** D-3 inserts only for rows still queued at the write (`INSERT OR IGNORE … SELECT … WHERE EXISTS (SELECT 1 FROM sync_outbox …)`), and the "row is gone" branch clears the row's entries. **Pin:** a two-chunk push at a small batch size, a family purged by another device between the pre-pass and the push, the second chunk's reply lost; the table is empty at the end.

### m2 · §3.6 D-6 · The helper named does not reach the suites it is said to reach, the randomized test among them

`convergedByteIdentical` lives in `TagFoldWriteSideTests.swift:120` and is called from four files (`LostReplyChangeTests`, `TagFoldWriteSideTests`, `PrinceSeedConvergenceTests`, `SampleTagStampConvergenceTests`). `TagPathFoldSoakTests` judges with `syncedDump()` directly, and `syncedDump()` is what some forty files use, `SyncConvergenceTests`, `FaultInjectionSyncTests`, `SyncRepairTests`, `PurgeConvergenceTests` and `ProductionRoundShapeSweepTests` among them. As written, "every convergence suite checks it, the randomized test included" would be false.

**Change.** Put the check where every suite passes: in `SyncClient`'s own `pull` and `push` in the harness (after each call, thrown or not), which is also what D-6 claims, "after every engine transaction". Name it in the randomized test's judgement as an invariant of its own.

### m3 · §3.6 D-5, D-8 · D-5 leaves out too much, half of it has no use, and it has no pin (focus 4)

- **`arrivingDeadTagVersions`: needed.** Left in, B1 (`Repairs.swift:631`) would retire a tag she put back, without ranking it, and case 1 would then leave it retired and upload that. Leaving it out is right.
- **`arrivingDeadIDs`: no use for the purpose given.** Direction 1 reads it only to skip an explicit enqueue (`Repairs.swift:1295`), and a row D-5 leaves out is in the outbox already. Its other reader is `retireSignedOutCopyIfOutranked` (`SampleLibraryDedupe.swift:384`), where leaving out this device's own tombstone of a sample book changes whether a second, never-uploaded copy is retired. Whether any door can reach that shape I did not establish (SPECULATIVE as a road she can take), but D-8 says every repair is untouched, and this one would not be.
- **The condition is too wide.** D-5 leaves out every recognized tombstone, the ones she did not put back included. Under M2 those take today's road and must stay in the sets, as today.

**Change.** Leave a row out only where case 1 will really fire (recognized, one version up, and the local row differs), and only of `arrivingDeadTagVersions`. **Pin:** B deletes a tag, the reply is lost, B undoes the delete; A has made the same path later; one download brings both. The older tag keeps on both devices and the newer one is retired into it. Red if D-5 is dropped.

### m4 · §3.5, §6, and the comments the change falsifies

- **§3.5's canon list is short.** SyncSpec §6's **Tombstones** row ("Tombstone wins over edits — except …") changes with E6: her own tombstone no longer wins over her put-back. §7's `tag.path` text for **B1** ("when the pull's downloaded batch … carries the local rival's tombstone at a version above the rival's local one") changes with D-5. Neither is listed. §4's "rejects always carry the newer server state" needs the same care.
- **§6 tells the implementer to STOP at "any §7 repair's rule or rank", and D-5 edits what B1 reads.** Say in the batch brief that D-5's one line is allowed.
- **Comments that become false:** `Merge.swift:15` (the table's tombstone line), `SyncEngine.swift:381–385` ("a lost-ack echo's current is live": the shape D-4 puts ahead of that guard is an echo whose current is dead), the comment on `push()` ("rejected rows merge per SyncSpec §6"), and `TouchedRows.arrivingDeadTagVersions`' doc.

---

## NIT

- **n1 · D-7.** "Counts where it counts today … so no existing expectation moves" is not true of the refusals D-4 moves ahead of the two deferrals: those count as `deferred` today and would count as `rejected`. That is right (the drain should count as progress), but the sentence should say so, and `Status.pushDeferredCount` reads that number.
- **n2 · D-2.** The canonical form needs a type mark on each value: length-prefixed text `5` and the number `5` must not share a form, and neither must a column's name and its value. State the rule for a whole REAL outside `Int64` (write it as a REAL on both sides, which is what the decoder produces).
- **n3 · D-1 (focus 8).** The set grows by one entry per changed row per failed upload until the version is learned. A server that keeps refusing uploads while downloads work (the write quota, for one) makes that one entry per round for as long as it lasts. Small rows, read by key, cleared together: harmless, but D-1 should name it, since the table is otherwise described as empty at rest.

---

## The review foci, answered

1. **D-9's claim.** Two states found: M1 (another device's words, by way of the family) and M3 (another device's change and change back). Beyond those, no path overwrites a queued row with another device's content without going through `merge`: the clean road needs an outbox entry to be absent, and the fold, the settle, the keeper, the mend and the cascades write single columns onto the local row, which case 1 keeps.
2. **The set's life.** Cleared too early: none found. Every site that clears learns the version in the same transaction, and a sending with an older base can only be refused after that. Never cleared: m1. Held drains, deferrals, a stalled download (the row past the stall is met by the refused upload), a round cancelled between the write and the call, a cancel after the reply but before the accept is saved, and the fold's pre-pass: all sound.
3. **The refused upload's order.** No refused row found for which either deferral must still run first. Both exist to stop a LANDING (a cascade ahead of its context; a reference to a missing row), and case 1 lands nothing. A deleted Journal and a held tag delete still hold the drain, because the hold is decided before the outcome is read (`SyncEngine.swift:299`). With M2's condition, an own row equal to the local one is case 2, lands, and so stays AFTER the two deferrals as today.
4. **D-5.** m3. Leaving it out of the tag set is needed; the other set is not; "in" is needed for a tombstone she did not take back.
5. **Skipping the landing.** M2: the fold's settle (rule 2, by `landedTagIDs`). For a row that stays queued, the echo of its next accepted upload supplies every occasion.
6. **The digest.** No synced column found that the server answers in a form D-2 does not equate; n2 for the form itself; M4 because nothing would show it.
7. **The randomized test.** By reading, no weave of its own acts turns an invariant red. Its lost replies are only of rows ahead of `post_tag`, and it has no undo, so no own tombstone ever meets a live row. It therefore does not reach D-5, E6, text or a clear (M2, m3): those need the pins named above, and its green should not be read as covering them.
8. **Cost.** Nothing grows with the library. The reads are by key and per arriving row; one small write per upload call. n3 is the only growth.

## Clean bill

- **A set and not one value:** right, and needed for the reason batch 0's pin f shows.
- **Written before the call, the chunk not sent if the write fails:** right. A cancelled round, a suspended app and a reply that arrives but cannot be saved all leave the entry in place.
- **The echo guard stays first** (`SyncEngine.swift:946`), and an arriving row that is not newer must not clear entries. D-4's order gives that.
- **Text:** case 1 mints no conflict take, and two devices' texts still do: another device's text is never identical to a sending, so `merge` and the rescue run as today.
- **The deleted-Journal belts, the drain order and the paired hold** are unaffected: a refused delete still ends the iteration, and the row goes up again first.
- **The purge roads:** all six callers of `PurgeFamily.deleteLocal` go through one function, so clearing entries there covers the ledger pre-pass, the sweep, the orphan heal, the local-only purge and the engine's own `.purged` branch (m1 aside).
- **The reload** clears versions, seqs, cursor and stage in one transaction; clearing the entries there is the right place. Pins j and k stand for a simpler reason as well: the rows they meet are A's and match no sending of B's.
- **The schema:** local-only, no lockstep event, the marker stays 16, no `PullStage.format` bump (no coded type changes). `StorePlaintextExport`, `LibraryClassifier` and `LocalMachineryRecreation` all read `SyncSchema.localOnlyTables`, so registering the table there reaches each of them; the recreation map needs its DDL row.
- **R-1334-1** is honoured in its main cases (E1 to E8, E11, E13), and with M3's comparison its Limit is honoured without exception.
