# VX-1334 — ladder round 1, the cold review (Opus)

Diff: `git diff $(git merge-base HEAD origin/main) HEAD` at `6dd4f4ead`. It touches `Sources/VariorumCore/Sync/` and adds a local schema (`v1_41_sync_sent`), so SyncSpec and the Fragments post-mortem were read in full first.

**1 BLOCKER · 1 MAJOR · 1 MINOR · 2 NIT.**

**Nothing was built or run by this review.** The machine's build pause covered the session, and no test file may be written here. Every mechanism below is traced by reading; the builder's result lines were read, not repeated. B1 and M1 each name the pin that would give them a red run.

## Read

In full: `notes/SyncSpec.md`, `notes/sync-postmortem-fragments.md`, `notes/REVIEW_PROMPT.md`, the record, `notes/plans/vx-1334/design-read-opus.md`; the production diff; `SyncEngine.swift`, `Merge.swift`, `Repairs.swift`, `TagFold.swift`, `PurgeFamily.swift`, `SyncSchema.swift`, `SentRows.swift`, `SyncRowDigest.swift`, `EchoCheck.swift`, `SyncSentSchema.swift`, `LocalMachineryRecreation.swift`, `LibraryClassifier.swift`; every test file the diff adds or changes (the randomized test and the harness as diffs).

In part: `13_phase13i_wings.sql` (`sync_push`), `vx495-pull-keyset.sql`, the mirror's non-text column types; `Operations+Structural.swift` (extract, divide, merge, the mints), `Operations+UndoInverses.swift`, `Operations+Placement.swift`, `+Deletion`, `+Diverge`, `+Tag`, `+Comments`; `CrossBlockCompound.swift`; `Queries/Trash.swift`, `PoolAndTray.swift`, `LineageTree.swift`; `Triggers.swift`; `PurgeJanitor.swift`; `SyncSession.swift` (the diff); `PlaintextExportImportTests.swift`.

## Findings

### B1 · BLOCKER · `Sync/Merge.swift:72-74`, `:92-96` (D-4 condition 4) · A redone divide loses its second half from the note: one row of the act goes by case 1 and the other by condition 4. New on this branch

**What is wrong.** Condition 4 is asked row by row, but a structural act spans rows. When the server holds "the piece dead, the source whole" and the device now holds "the piece live, the source cut", the source is kept as she left it (case 1) and the piece's older delete wins (condition 4). Neither state ever existed, and the words that were only in the piece leave the note.

**The mechanism.** A synced single-take block K reads "One. Two.".

1. She divides it. K's take becomes "One."; block C is minted with "Two." (`divideRows`, `Operations+Structural.swift`). `mintBlock` leaves `last_container_id` NULL.
2. ⌥⌘Z. `revertStructural` puts K's text back to "One. Two." and tombstones C. C is an untouched mint, so `last_container_id` stays NULL (`Operations+UndoInverses.swift`, the `diverged` test).
3. The upload lands and its reply is lost. The server holds K's take whole and C, its take and its placement dead on stamp `s`.
4. ⇧⌥⌘Z. `reapplyStructural` revives C with its take and placement, and cuts K's take to "One." again.
5. The next download:
   - C's block row: the server's is dead, the local one live, so `isOwnDeleteMeetingAPutBack` is true and `merge` lands the delete. `cascade_block_tombstone` takes C's take and placement down on `s`.
   - K's take: one version up, digest held, local row differs. Case 1 keeps "One.".
   - The refused-upload road ends the same. If C's first upload was its delete, C is deferred, K's "One." uploads, and a later download lands C's delete.

**The outcome, on both devices:** the note reads "One.". "Two." is in a dead block that the Trash refuses (`last_container_id IS NULL` with a placement on the block's own stamp, `Queries/Trash.swift`) and the note's tray refuses (`last_container_id = :post`). That is pin 7c's own measure of "can be reached". Only K's Lineage face still names it, until the purge takes it.

**On `main` the same script keeps the words.** K's take goes through `merge`: the server's "One. Two." wins the row and "One." becomes a conflict take. So this is a loss the branch introduces. Extract has the same shape (`restoringTexts` plus `minting`).

**Why nothing caught it.** No lost-reply pin runs a structural undo or redo, the randomized test has neither, and the record's trace of condition 4 (P-1334-B1-1's second part) covers a note's family only.

**Pin (red on this tree).** Divide, undo, upload with the reply lost, redo, then the next sync by download and by upload: both halves are live in the note on both devices.

**Proposed fix.** Narrow condition 4 to the case its reason describes; see M1. Case 1 then keeps C, its take and its placement as she left them, beside K's.

### M1 · MAJOR · `Sync/Merge.swift:81-96`; record §3.3 E6, D-4 condition 4, D-9, P-1334-1 · Condition 4 holds back every table's own delete, though its reason and her question are about a note

**What is wrong.** The condition reads `server.isTombstoned && local is live`, on any table. Its stated reason is a family: the delete wins, "the whole family returns to the Trash on one stamp, where one Put back returns all of it". Many tombstones are not a deleted family. They are a placement a merge released, a membership a swap replaced, a tag taken off. For those the claim is false, and ⌥⌘Z is silently half undone.

**The mechanism, on the everyday road.**

1. She merges paragraphs B and C. `merge` tombstones both PLACEMENTS and mints A′; blocks B and C stay live.
2. The upload lands and its reply is lost.
3. ⌥⌘Z. `revertStructural` tombstones A′ and revives the two placements. She sees her two paragraphs back.
4. The next sync. The placements' own deletes meet live rows, so condition 4 sends them to `merge` and they die. A′'s own live row meets her tombstone, so it stays dead.

**The outcome, on both devices:** the note holds neither paragraph and not the merged one. They are not in the Trash as a deleted family. B and C surface only as preserved originals on A′'s 30-day clock, and the purge then takes them with A′ (`joinStrandedOriginals`).

The same shape: ⌥⌘Z of a fanned divide (the original's placement), and of a book's own copy of a note (`revertDiverge`: the original's membership dies again and the copy is dead, so the book has neither).

**This is today's outcome on `main` too, so it is not a regression.** It is a finding for three reasons:

- §5's unit, "a change made right after an upload whose reply was lost is kept", is not met for ⌥⌘Z of a merge, which is likelier than a deleted note put back.
- E6 and the comment at `Merge.swift:81-87` say the outcome is recoverable by one Put back. For these rows it is not.
- P-1334-1 asked her about a deleted NOTE. R-1334-1, as she chose it, says a row identical to one this device sent "never replaces your later change". Nothing she ruled, or was asked, covers these rows.

D-9's sentence ("exactly the state she would have had if the reply had been heard") is also untrue wherever condition 4 fires.

**Proposed fix, for the orchestrator to arbitrate.** Ask condition 4 only of a row whose own death takes a family that only its own Put back returns: `container` for certain, with `reading` and `tag` (its provisional clause included) staying as built. Release `block`, `variant`, `container_block` and the other rows to case 1. Two things to check when building it:

- **Version 0.** With the release, a child of a put-back note at version 0 would be recognized on the refused upload before the note's own delete has landed. Keep the first deferral (server dead, local live, version 0) ahead of case 1. At version 1 and up the note's row lands first in the drain, and its cascade has already taken the children.
- **VX-1407's note in section 4** says a block's delete "still needs today's road". By reading, what another device added to that block stays reachable once the block is live: the Trash's take arm lists a dead take under a live block, and a dead comment keeps its restore door.

Pins 7c (reply lost), 7d, P-1334-B1-1 and the held put-back pin should stand unchanged, since each rests on the note's or the tag's own row.

**Pin (red on this tree and on `main`).** Merge, upload with the reply lost, ⌥⌘Z, the next sync by both roads: both placements are live and A′ is dead on both devices.

### m1 · MINOR · record D-4 condition 2, E9; the canon lines of §3.5 · "E9 holds without exception" is not true

**The mechanism.** `setting` carries no `updated_at`, so equal values are equal bytes. `receipt_style` is `quiet` at version 5 on both devices.

1. B sets `toast`; the upload dies before it reaches the server. B remembers `{toast}`.
2. A sets `toast`: version 6.
3. B sets `off`. B's download meets version 6 = 5 + 1 with a digest it holds, so case 1 keeps `off` and uploads it over A's choice.

The server's row was A's, and R-1334-1's Limit says today's rule still applies then; today's rule would end on `toast`. The design read's M3 named this residue; the amended text dropped it and claims there is none.

**Proposed fix.** No code: neither the content nor the version can tell the two apart, and B had made the same choice itself. Say the exception in D-4 and E9, and in the SyncSpec sentence written at the closeout.

### n1 · NIT · `Persistence/LibraryClassifier.swift:186` · A fourth stale count

The record lists three stale comments for the ticket. "the export drops ALL FOUR local-only tables" at `:186` is another, beside the listed `:48`. This diff makes the set seven.

### n2 · NIT · record §5a O-1 · The text cell is never read after a reopen

O-1 asks for the same reading "after both stores are closed and reopened", text included. Pin 7e does that for the title, the colour and the wearing. The text pins (7f, and `wordsTypedOnInALongSyncedTakeSurviveTheNextSync`) run in memory. Add a text cell to 7e, or say so where O-1 is closed.

## The review foci

1. **D-9's claim.** B1 and M1 (condition 4 is the one place the rule leaves the reply-heard state) and m1. No other state found: a queued row meets another device's content only through `meetServerRow`, and the fold, keeper, mend and cascades write single columns onto the local row, which case 1 keeps.
2. **The set's life.** Sound. Every writer of `sync_version` and every remover of an outbox entry was listed: `recordAccepted`, `merge` by way of `meetServerRow`, the refusal with no row, the row-gone branch, `PurgeFamily.deleteLocal` and the reload. Each clears in the same transaction. A hold, a deferral, a stall, and a cancel between the write and the call leave the entries beside their queued rows.
3. **The refused upload's order.** Sound as built. Case 1 excludes a dead server row over a live local one, so it never meets the first deferral's shape, and it lands nothing, so the second has nothing to protect. M1's fix would change this; see its version 0 note.
4. **D-5.** Withdrawn, and rightly while condition 4 covers tags: both "arriving dead" sets are read as before, and the provisional clause covers B1.
5. **Skipping the landing.** No repair found that needs it. A kept row stays queued and its next accepted upload echoes and lands. The rows that create a violation are the other device's and are touched themselves. Condition 3 keeps the fold's "spent" occasion.
6. **The digest.** No unequal spelling and no collision found. The mirror's only non-text, non-integer synced columns are `churn_accumulator`, `x` and `y`; the server refuses a row whose `owner_id` is not the caller's own text, so that column returns as sent.
7. **The randomized test.** By reading, no weave of its acts turns red. It has no undo, no redo, no put-back and no text, so its green says nothing about B1 or M1.
8. **Cost.** One small write per upload call and keyed reads per arriving queued row. Nothing grows with the library.

## Clean bill

- **The four conditions as designed:** `meetServerRow` is the one entry for both roads, and `merge`'s body is unchanged in the diff.
- **Written before the call:** the entry is on disk before `signer.call`, only for rows still queued, and a failed write sends nothing. Pinned by `SentRowsTests`.
- **A set per row:** needed on every refused upload, as the record's revert iii says; the code comment gives the same reason.
- **The one-step-up test:** exact against the deployed `sync_push` (a new row at 1, a matching base at `current_version + 1`).
- **The two deferrals** moved into `refusalMustWait` with their conditions unchanged, and the drain guard still reads the outcome first.
- **The schema:** local-only, no trigger, no marker move. The export, the classifier, the walk and the recreation map all read the registry. `recreateIfMissing` has no production caller, so a pre-`v1_41` export cannot meet the migration's `CREATE TABLE` twice.
- **The echo check:** nil by default and inert, compared before any row lands, names only. The Debug wiring logs no value.
- **The pins:** each lost-reply pin asserts its own-upload count, so none passes without the rule firing. The test counts the record gives for `SentRowsTests` (8), `EchoCheckTests` (5) and `SyncRowDigestTests` (12) match the files. The only pre-existing test files changed are the four the record names.
- **Comments:** apart from the one in M1, no comment the diff falsifies was found under `Sync/`.
