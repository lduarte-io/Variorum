# VX-1334 — ladder round 2, the cold review (Opus)

Diff: `git diff $(git merge-base HEAD origin/main) HEAD`, read at `9d2b91914`. Two commits landed while I read (`112829b07`, `b1c44771c`); both change only the record. The diff touches `Sources/VariorumCore/Sync/` and adds a local schema (`v1_41_sync_sent`), so SyncSpec and the Fragments post-mortem were read in full before the code.

**0 BLOCKER · 1 MAJOR · 5 MINOR · 0 NIT.**

Round 1's B1 and M1 are fixed: their pins are green in my run, and the reds were read in the record, not repeated. The MAJOR is a cost of that same amendment.

## Read

In full: `notes/SyncSpec.md`, `notes/sync-postmortem-fragments.md`, the record, `ladder-r1-opus.md`; the production diff; `Merge.swift`, `SyncEngine.swift`, `Repairs.swift`, `SentRows.swift`, `SyncRowDigest.swift`, `EchoCheck.swift`, `SyncSentSchema.swift`, `Operations+Diverge.swift`; `LostReplyChangeTests`, `LostReplyEdgeTests`, `LostReplyStructuralActTests`, `SentRowsTests`, `EchoCheckTests`, `SyncRowDigestTests`, `SyncSentSchemaTests`, `WireShapedTransportTests`; the diffs of the harness, the randomized test and the other touched tests.

In part: `TagFold.swift`, `SyncSchema.swift`, `Triggers.swift` (the cascades), `PurgeFamily.swift`, `SyncScheduler.swift`, `LocalMachineryRecreation.swift`; `Operations+UndoInverses`, `+Deletion`, `+Placement`, `+Container`, `+Tag`; `Queries/Trash.swift`, `PoolAndTray.swift`; `13_phase13i_wings.sql` (`sync_push`), `vx495-pull-keyset.sql`; VX-1407's record on its branch, searched for condition 4 only. `design-read-opus.md` was not read; I used its findings as the record states them.

## Run (by me, `nice -n 10`, `-j 4`, no source line changed)

- 11:47, `--filter 'LostReply|SentRowsTests|EchoCheckTests|SyncRowDigestTests|SyncSentSchemaTests'`: "Test run with 54 tests in 8 suites passed after 2.323 seconds with 50 known issues." (the put-back pin's 48, pin 7c's 2)
- 11:50, the neighbouring engine, repair, fold, purge, export and migration suites plus the randomized test's default seeds: "Test run with 239 tests in 39 suites passed after 7.849 seconds." Its coverage line equals the record's.

No revert was run and no test was written: this file is the only one I may write. **Every script below is traced by reading, not run.** Each names the pin that would show it.

## Findings

### M1 · MAJOR · `Sync/Merge.swift:84-97`, `:109-115`; record D-4 condition 4 · A paragraph put back after an unheard delete now stands, and words another device typed in it can be destroyed. `main` keeps them

**What is wrong.** Condition 4 exists because a put-back that stands can cost another device's words (the design read's M1). Round 1's amendment releases `block` from it. A block's death takes a family too: `cascade_block_tombstone` takes its takes, placement, edges and tags. The amendment is right for a structural act, but the cost for a paragraph deleted on its own is not written down, not pinned, and belongs to no ticket.

**The mechanism.** Paragraph `b`, take `V` "One.", placement `P`, all at version 1 on A and B.

1. A types "One. A's." into `V`, not yet uploaded.
2. B deletes the paragraph (`deleteBlock`). `b`, `V` and `P` land dead at version 2; the reply is lost.
3. A downloads. Its cascade kills `V`; then `V`'s own row merges dead on both sides, and A's text rides the dead row (`Merge.swift:252-258`), queued.
4. A's upload does not land before step 5 (its round dies between its halves, or it loses the race).
5. B presses ⌥⌘Z and syncs. Its three deletes are recognized (`block`, `variant` and `container_block` are not in `deathTakesAFamily`), kept over, and go up live at version 3, `V` reading "One.".
6. A syncs. `b` lands live. `V` is dead here and live on the server, so `merge` starts from the server's row, lays A's tombstone over it, and rescues the SERVER's text into a conflict take (`rescueLosingText`, case `(true, false)`). A's text is in neither place.

**The outcome on both devices:** the paragraph reads "One." from a `conflict` take; `V` is dead and also reads "One."; "One. A's." is nowhere, unless a savepoint had been taken.

**On `main`, the same script keeps the words.** At step 5 B's own delete wins, nothing goes up live, A's row uploads with its words, and the paragraph lies whole in the note's tray, where one Put back returns it with them.

**How likely.** Rare: it needs the lost reply, the put-back, unsent typing on A in that paragraph, and step 4. In the ordinary order A's row uploads first, and its words end as a dead take in the Trash (the take arm lists a dead take under a live block). With the reply HEARD, `main` already loses the words in this order, so the hole is `merge`'s and older than this branch. What is new is reaching it after a lost reply.

**Nobody owns it.** VX-1407's repair follows a note's deletes, not a paragraph's. This record's section 4 still says those "still need today's road".

**S-1 (the record's late entry; I saw it there, then traced it).** It is real and milder. `V` is resurrected as `rescued`, and `b` is live with no place and its note remembered, so it lists among the tray's preserved originals: out of the note, not lost. `sync_push` is one transaction per call, so it needs `b` and its take in different upload calls. `main` ends the same way when `b`'s reply is heard.

**Pins.** No lost-reply pin uses `deleteBlock` at all.
- (a) Delete a paragraph, lose the reply, ⌥⌘Z, sync by both roads: it stands on both devices. Green by reading.
- (b) The script above, with A downloading only at step 3: A's words can be reached. Red here, green on `main`.
- (c) The same with A's whole round at step 3. Green by reading.

**Proposed fix, for the orchestrator to arbitrate.** Do not put `block` back under condition 4: that brings B1 back. Add (a) and (c) as plain pins and (b) as a held known issue. State the cost in D-4, D-9 and the doc comment. Give the `(true, false)` cell a ticket, or ask VX-1407's lead to cover a paragraph's own delete: there the local side holds unsent words and `merge` overwrites them.

### m1 · MINOR · `Sync/SyncEngine.swift:470-480` · The version-0 deferral still splits an act she turned round; the parent flag has made that half unnecessary

**What happens.** `refusalMustWait` puts off every version-0 row, own delete or not. When the minted half was never synced and the upload runs first, the other rows of the act go up without it. The record accepts this as "another device reads "One." alone". A redone MERGE is worse: both paragraphs' placements go up dead while the merged block waits, so the other device's note shows neither paragraph until this device's next round.

**The comment is untrue here.** "With no parent put off nothing more waits, so the rows of a divide or a merge she turned round go up together" (`:467-469`) does not hold for a half never synced.

**Why it is no longer needed.** D-4 keeps the deferral ahead of case 1 so that a put-back note's children wait for the note. `parentPutOff` now does that for every version.

**Proposed fix.** For a dead server row over a live local one: if it is this device's own delete (digest held, one step up) and not a parent, wait only when a parent is put off; otherwise wait at version 0, as today. By reading, the version-0 pin, pin 7d and P-1334-B2-1's pin keep their results, because the note is asked first and sets the flag.

**Pin.** Merge two synced paragraphs, ⌥⌘Z, lose the reply, ⇧⌥⌘Z, upload only, then A downloads: A's note shows the merged words. Red here. No pin redoes a merge today.

### m2 · MINOR · `Sync/Merge.swift:84-97`; `LostReplyStructuralActTests.swift:6-12` · A note's row can also be one row of an act: a redone "Diverge for This Book" leaves the book without the note

**The mechanism.** A book's own copy of a note is made and synced. ⌥⌘Z: the copy and its membership die, the original's membership revives; the upload lands unheard. ⇧⌥⌘Z: the copy is back and the original's membership is out again. At the next sync the copy's `container` row meets condition 4 and dies with its membership, while the original's membership is kept dead by case 1. The book holds neither, on both devices.

This is the third shape of round 1's M1, by redo instead of undo. `main` ends the same way. One Put back of the copy returns it to its slot, which is why this is MINOR.

**What is untrue.** "No other table is one: there a dead row is one row of an act … kept as she left them" reads as if the three tables never are, and the test suite's header says the rule "keeps every one of them as she left it".

**Proposed fix.** Correct both comments. Add the redone diverge as a held known issue under P-1334-1. Tell her that question also covers an act that made a note, undone and redone (Duplicate, Make Into a Note, an import), not only a note put back from the Trash.

### m3 · MINOR · `Sync/SyncEngine.swift:454-469` · "The download then decides the family" is not true of a paragraph typed after the put-back

**The mechanism.** A note made and deleted before any sync; the reply is lost; she puts it back and types a NEW paragraph; the upload runs first. The note is put off. The new block, take and placement were never on the server, so they are accepted live and leave the queue. The next download lands the note's delete, and the cascade takes the paragraph, unqueued. Then the block's and the take's own live echoes arrive clean and are written verbatim (`SyncEngine.swift:1026-1031`), so both live again. Only the placement joins the note's stamp.

**The outcome:** a live block and take on no surface under a note in the Trash, the state P-1334-B2-1 was built to prevent. One Put back mends it; if the note is purged instead, they stay in the store unseen.

`main` does the same, so this is not a regression. Pin 7d misses it because it types into the existing take.

**Pin.** `aPutBackNotesChildrenNeverReachTheServerAheadOfItsOwnDelete` with a new paragraph typed after the put-back: at rest every row is on the note's stamp. Red here and on `main`.

**Proposed fix.** A ticket, and one clause in the comment. The cure is in the download's clean road (an echo at the version already held should not revive a row this same save's cascade took), which D-8 leaves alone.

### m4 · MINOR · record §3.5, §3.6 D-5, §4 · The canon list and two design sentences were not brought up to the amendment

- **§3.5** says SyncSpec §6's Tombstones row changes "only if she rules that a put-back stands". It must change now: her own tombstone coming back no longer wins over her later put-back, for every table but three. Closed out from this list, SyncSpec would stay wrong. The refused upload's order and P-1334-B2-1 are not in the list either (§4).
- **D-5** says "no own tombstone is ever recognized against a live row, so both sets are right as they are". The first half is now false. The conclusion still holds for the reason batch 2's record gives.
- **§4** says a paragraph's delete "still need[s] today's road" and "This branch ships the condition as it is". Neither is true now.

**Proposed fix.** Amend the three in place before the closeout uses them.

### m5 · MINOR · `Sync/Merge.swift:84-97` · `deathTakesAFamily` answers false for two tables whose death does take a family

`Repairs.swift:203` lists five cascade parents: `container`, `block`, `reading`, `tag`, `lens`. `Triggers.swift` agrees for `block`. The function's name and "No other table is one" contradict both, and `refusalMustWait` reads it as "which rows are parents". The next reader will either "correct" the list and bring B1 back, or trust it and miss M1 above.

**Proposed fix.** Name it for what it decides, such as `ownDeleteStandsOverAPutBack`. Say in the doc that a block's and a lens's deaths also take families, and why those two are left out on purpose.

## The review foci

1. **D-9's claim.** The row argument holds. The family exception is wider than D-9 says: M1 for a block, m2 for a note as one row of an act. No case found where an entry survives a local overwrite by another device's content.
2. **The set's life.** Sound. Rows put off by the parent flag keep their entries beside queued rows, and a repeat of the same sending adds nothing.
3. **The refused upload's order.** Sound as ruled for the family. m1 is its cost, m3 what it does not reach.
4. **D-5.** Neither "arriving dead" set needs to change: a row kept over its own delete is always still queued, and the sample-library dedupe reads `reading` ids, which condition 4 still holds. The sentence is stale (m4).
5. **Skipping the landing.** No repair found that needs it. The next accepted upload echoes and lands, which gives the wing mend and the owned-book rule their occasion.
6. **The digest.** No unequal spelling and no collision found. `sync_push` refuses a row whose `owner_id` is not the caller's own text, so that column returns as sent.
7. **The randomized test.** Green on the default seeds in my run. It has no undo, redo, put-back or paragraph, so it says nothing about any finding above.
8. **Cost.** One write per upload call, keyed reads per arriving queued row, and one more digest only while a parent is put off. Nothing grows with the library.

## Clean bill

- **Round 1's B1 and M1:** divide, extract, merge, a fanned divide and a book's own copy each end as she left them, on both roads and both devices, with no conflict take, an empty queue and an empty `sync_sent`.
- **Condition 4** stands alone in its function, asks the one list, and keeps the tag's provisional reading.
- **P-1334-B2-1:** the flag crosses chunks and iterations and ends with the call. `container` is first in the registry, and `tag` and `reading` precede their children, so a parent is always asked first.
- **The download beside the narrowing:** no kept-live child under a locally dead parent was found, and a rival made elsewhere in the gap meets its standing repair when it lands.
- **`merge`'s body** is unchanged in the diff. `Repairs.swift` and `TagFold.swift` are not in it.
- **Written before the call:** only for rows still queued; a failed write sends nothing. Pinned.
- **The schema:** local-only, no trigger, no marker move; the registry feeds the export, the classifier, the walk and the recreation.
- **The echo check:** nil is inert, rows are compared before any lands, names only. The app's wiring is under `#if DEBUG`.
- **n1 and n2 of round 1:** the counts are gone from the comments, and pin 7e reads the text cell again after both stores reopen.
- **S-2 (the record's late entry):** agreed. A note's delete leads its own upload; that is the reason "the parent first" holds here, and the comment should say so.
- **Objection O-1:** its retest is built and green, text and reopen included. I raise nothing against closing it.
