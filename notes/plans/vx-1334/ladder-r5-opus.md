# VX-1334 — ladder round 5 (the last), the cold review (Opus)

Diff: `git diff $(git merge-base HEAD origin/main) HEAD` at `998f314ee`. The diff touches `Sources/VariorumCore/Sync/` and adds a local schema (`v1_41_sync_sent`), so SyncSpec and the Fragments post-mortem were read in full before the code.

**0 BLOCKER · 1 MAJOR · 1 MINOR · 1 NIT.**

Round 4's findings are fixed or held as dispositioned. The rule for one row is sound. The MAJOR is about a TAG, the one parent whose half of condition 4 no round has followed to its end: there "as today" is the outcome with no way back, and on this branch her act also ends in half.

## Read

In full: `notes/REVIEW_PROMPT.md`, `notes/SyncSpec.md`, `notes/sync-postmortem-fragments.md`; the four earlier ladder files and `design-read-opus.md`; the production diff; `Merge.swift`, `SyncEngine.swift`, `SentRows.swift`, `SyncRowDigest.swift`, `EchoCheck.swift`, `SyncSentSchema.swift`, `TagFold.swift`, `Operations+TagDeletionParts.swift`; the four `LostReply…` files, `SentRowsTests`, `EchoCheckTests`, `SyncRowDigestTests`, `SyncSentSchemaTests`, `WireShapedTransportTests`; the diffs of the harness, the randomized test and the other touched tests. Of the record: its first section to section 6a, section 8, every round's dispositions, and the records of batches 1, 3, 4 and 5.

In part: the record's batch 2 and section 7 (the copied constitution); `Repairs.swift` (all but a few lines of its opening), `Operations+Tag.swift` (the delete and its undo), `SyncSchema.swift` (values and rows), `SyncScheduler.swift` (one round), `SyncEncryption.swift` (seal and open), `SeededFurnitureDedupe.swift` (one write), `OwnerIdentity.swift`, `Triggers.swift` (the tag cascade); `13_phase13i_wings.sql` (`sync_push`), `vx495-pull-keyset.sql` (`sync_pull`); `TagFoldWriteSideTests.swift` (the B1 and stall pins); `notes/plans/vx-1323/design.md` (sections 4 to 7).

Not read: the record's batch 0 and the briefs of batches 1, 3 and 4. Not seen: VX-1440's text and her questions page (the ticket is not in the snapshot yet).

## Run (by me, `nice -n 10`, `-j 4`, the count of builds 0 before each)

- 17:35, no `--skip-build`, the lost-reply, sent-record, echo, digest, schema and wire suites: "Test run with 70 tests in 10 suites passed after 2.461 seconds with 92 known issues." By test, the record's own split.
- 17:36, the neighbouring sync, repair, fold, purge, scheduler, export and migration suites with the randomized test's default seeds: "Test run with 616 tests in 135 suites passed after 17.340 seconds."
- 17:38, **the randomized test on seeds 1 to 1000, on the final sources** (n1): every invariant green, "Test run with 1 test in 1 suite passed after 132.434 seconds."; the coverage line equals batch 1's to the count.

**No revert was run and no test was written** (this is the only file I may write). M1 and m1 are traced by reading; each names the pin that would show it.

## Findings

### M1 · MAJOR · `Sync/Merge.swift:92-114`, `:116-132`; record D-4 condition 4, E6, P-1334-1, the first section's put-back row · For a TAG, "as today" has no way back; and on this branch the act ends in half

**What is wrong.** Condition 4 keeps her own delete of a tag on today's road, for the reason written for P-1334-1: "that outcome is recoverable and the other is not". Round 4 showed that untrue of a note in one order. For a tag it is untrue in every order. The record says a tag "has no Trash: its delete stands", but not what that costs, and no pin shows it.

**The mechanism.** Tag T is worn on some notes. Gathering H has a lane whose rule names T alone, gathering G's own rule names T alone, and book X has T in its tagging list. All are at version 1 on both devices.

1. B deletes T from Settings ▸ Tags. One act, one stamp: T and its wearings die, G goes to the Trash, H loses the lane, X loses the entry (`writeTagDeletionParts`). It lands at version 2; the reply is lost.
2. ⌥⌘Z. All of it is back, in one entry (`undoTagDeletion`).
3. B's next sync, by either half:
   - T's row and G's row are dead on the server and live here, in tables on the list, so `merge` lands both deletes. T's cascade takes every wearing down again.
   - H's row and X's row were never dead. They are B's own uploads with a change since, so case 1 KEEPS them, lane and entry restored.

**What she ends with, on both devices:**

- **The tag is off every note, and no door brings it back.** The undo entry is spent; its redo finds no live root and retires (`redoTagDeletion`, `Operations+Tag.swift:353`). There is no Trash row and no restore door (VX-238, parked: "Tag delete is unrecoverable from the UI"). G's Put back returns a gathering whose rule names a dead tag. `main` does all of this too.
- **New here: half the act stands.** H keeps a lane that can never match and X lists a dead tag. On `main` the server's rows win whole, so the delete stands whole. That is the shape round 1's B1 was fixed for: kept for one row and dropped for another. It is mild (VX-1323 lets such leftovers read honestly, and no words are in it), but nobody has written it down.

With the reply HEARD, the put-back stands whole on both trees.

**What the other answer costs.** If the tag's put-back stood, only a wearing the other device added in the gap would be lost. So for a tag the two answers are "every wearing, for good" against "one wearing", the reverse of the reason given.

**It has no planned cure.** Section 4 has VX-1407 lift the condition "for a note's own row only", because its repair follows a note's deletes. A tag does not need that repair. It needs D-5 in the narrowed form the design read gave (m3), so that B1 does not retire a tag that is about to be kept.

**Two comments are untrue by it.** `isOwnDeleteMeetingAPutBack`'s doc names only a note's row as "one row of an act", and `LostReplyStructuralActTests`' header says "One row of an act is the exception: a note's own". A tag's row and a gathering's row are each one row of this act.

**Pin.** One tag on two notes, one lane and one tagging-list entry naming it; `deleteTag` with its real plan; the reply lost; ⌥⌘Z; both roads. Asked at rest on both devices: (a) the tag and both wearings are live; (b) the act is whole, all back or all gone. By reading, (a) is red here and on `main`; (b) is red here and green on `main`.

**Proposed fix, for the orchestrator to arbitrate:**

- **Now, no rule change.** This is the last round, and releasing `tag` changes what the fold's B1 reads, with no later reader. Hold the pin under VX-1440. Correct D-4, E6, P-1334-1's reason, the first section's row and the two comments.
- **Tell her before she answers P-1334-1,** with the tag as a question of its own: a note and a book have a way back, a tag has none.
- **Say on VX-1440** that a tag's release does not wait for VX-1407: `tag` out of the list, with D-5's narrowed form and its pin.

If VX-1440 or her page already says a tag cannot be brought back, what remains is the half act, the pin and the comments.

### m1 · MINOR · `Sync/Merge.swift:143-146`; record §3.5, D-5; SyncSpec §7 (B1) · After a stall a provisional fold pointer IS kept and uploaded; the comment says never, and the closeout's canon list leaves the SyncSpec sentence standing

**The mechanism.** `herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag`'s script, with a stalled row between A's tag K and B's own delete of T:

1. B's download lands K, sees T dead in the batch, retires T provisionally into K (B1), and stops at the stall. T is still queued, because the put-back queued it.
2. The same round's upload sends T. The server refuses it with B's own delete, one step up and remembered.
3. `provisionalTagIDs` belonged to the download's transaction. The local row reads as dead, condition 4 does not apply, and case 1 keeps T as it stands, pointer and all. The next iteration uploads it. A later download alone does the same.

On `main` the delete's row lands whole and the pointer goes.

**The outcome is accepted** (the ruling on P-1334-B1-1, "The corner is ACCEPTED as recorded"), and nothing is lost by it: rules naming T read K. I do not reopen that. But three sentences now say otherwise:

- the doc comment: "so this delete still lands over that state and no provisional pointer is ever uploaded";
- SyncSpec §7: "its own arriving row overwrites it, in the same transaction or after a stall";
- §3.5: "§7's B1 sentence changes only if she rules that a tag's put-back stands". It changes now.

The ruling's own "its applications end as they do today" is stale too. Since round 1 released `post_tag`, a wearing she put back stays live under K, where `main` drops it.

**Pin, if one is wanted.** The script above with `holdNextPush` making the stall, as `anOldFoldsSurvivorAndTombstoneWithAStallBetween` does: at rest T carries no pointer. By reading, red here and green on `main`. As the outcome is accepted, a plain pin of what does happen would serve as well.

**Proposed fix.** Correct the comment (true within one download; after a stall the retirement stands) and add §7's B1 sentence to §3.5 without the condition.

### n1 · NIT · record §5, evidence 2 · The thousand-seed run the acceptance names was last made before the rule last changed

Section 5 asks for seeds 1 to 1000. The last such run is batch 2's (11:26 to 11:29). `refusalMustWait` changed after it (`8a41d6e36`, 12:03) and `isOwnUpload` was drawn out (`0f1f6730f`, 16:42); batches 3 to 5 ran the default seeds only.

**It is green on the final sources, run by me above.** Quote that line as evidence 2's.

## The review foci

1. **D-9's claim.** It holds for a row: I found no state where case 1 itself loses another device's content. M1 is again the family beside the row.
2. **The set's life.** Sound. Three writers move `sync_version` (a fourth, the furniture fold's setting write, puts it back unchanged) and two functions remove an outbox entry; each clears in its own transaction or can only meet a row that is not queued. A stall, a hold, a deferral and a cancel leave the entries beside queued rows.
3. **The refused upload's order.** Sound as ruled; the wait and the meeting ask one `isOwnUpload`.
4. **D-5.** Right while `tag` is held, apart from the stall (m1). It is what returns if a tag is released (M1).
5. **Skipping the landing.** No repair found that needs it. I followed the settle and its colour rules, the wing mend, OWNED exclusivity, I10, the dangling pointers, the place race and the Journal keeper. Each is occasioned by the OTHER device's row, by the fold itself, or by the next accepted upload's echo.
6. **The digest.** No unequal spelling found. The deployed `sync_push` and `sync_pull` strip the server's own columns and, for the tables whose client holds none, `owner_id`; where the client does hold it, the server refuses any other text. An empty text is sealed and opened like any other.
7. **The randomized test.** Green on 1 to 1000. It has no put-back, no undo and no text, so it says nothing of M1 or m1.
8. **Cost.** One small write per upload call, keyed reads per arriving queued row. Nothing grows with the library.

## Clean bill

- **Round 4's M1, m1, m2:** each has its pin, held under the ticket named, its values read outside the known issue; the plain halves are green in my run.
- **Round 4's m3:** §3.5 logs all three provisional calls and the two SyncSpec facts; the first section has the second-delete row and the book's test.
- **Round 4's m4:** my runs are on a binary the build system found current against the committed sources (no `--skip-build`), and the trap is in section 6.
- **`meetServerRow`** is the one entry for both roads; `merge`'s body, `Repairs.swift` and `TagFold.swift` are not in the diff.
- **The one-step test** matches the deployed `sync_push`: a new row at 1, a matching base at `current_version + 1`.
- **Written before the call,** only for rows still queued; a failed write sends nothing. Pinned.
- **`parentPutOff`** crosses chunks and iterations and ends with the call; in the registry's order each parent precedes its own children.
- **The drain guard** still decides on the outcome before the row is judged, so a deleted Journal or a held tag delete kept over its own earlier upload re-leads the next iteration.
- **The schema:** local-only, no trigger, no marker move; the export, the classifier, the walk and the recreation read the registry.
- **The echo check:** nil is inert, rows are compared before any lands, names only; the app wires it under `#if DEBUG`.
- **Leftovers:** no revert switch or throwaway file, no commit trailer, the tree clean but for this file.
- **Objection O-1:** its retest is `herLaterChangeStandsUnlessAnotherDeviceChangedTheRow`, 16 cells: title, tag colour, a wearing and words; both roads; with and without the other device's edit; both devices at rest and after both stores reopen. I read it and ran it green. As a fresh reader I am satisfied that it answers the objection as raised. M1 is outside its script.

**FINISHED 2026-12-24.**
