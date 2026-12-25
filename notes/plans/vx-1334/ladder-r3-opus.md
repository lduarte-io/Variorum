# VX-1334 — ladder round 3, the cold review (Opus)

Diff: `git diff $(git merge-base HEAD origin/main) HEAD`, read at `3bab63dc3`; one commit landed while I read (`46ac62b99`, one line of the record). The diff touches `Sources/VariorumCore/Sync/` and adds a local schema (`v1_41_sync_sent`), so SyncSpec and the Fragments post-mortem were read first; the tail of SyncSpec §12 (its list of past lockstep events) was read after the code.

**0 BLOCKER · 1 MAJOR · 3 MINOR · 2 NIT.**

Round 2's findings are fixed or held as dispositioned. The MAJOR is another cost of the rule that nobody has written down, of the same kind as round 2's M1.

## Read

In full: `notes/SyncSpec.md`, `notes/sync-postmortem-fragments.md`; the record (section 7, the copied constitution, excepted); `design-read-opus.md`, `ladder-r1-opus.md`, `ladder-r2-opus.md`; the production diff; `Merge.swift`, `SyncEngine.swift`, `SentRows.swift`, `SyncRowDigest.swift`, `EchoCheck.swift`, `SyncSentSchema.swift`; the four `LostReply…` files, `SentRowsTests`, `EchoCheckTests`, `SyncRowDigestTests`, `SyncSentSchemaTests`, `WireShapedTransport` and its tests; the diffs of the other touched tests.

In part: `Repairs.swift` (the write-time repairs, the post-batch pass to the default repair, the orphan repair); `SyncSchema.swift`, `Triggers.swift`, `PurgeFamily.swift`, `PurgeJanitor.swift` (the root arms), `SampleLibraryDedupe.swift`, `SupabaseTransport.swift`, `LocalMachineryRecreation.swift`; `Operations+Container`, `+Placement`, `+Deletion`, `+UndoInverses`, `+Reading`, `+Tag`; `Queries/Trash.swift`, `PoolAndTray.swift`; `13_phase13i_wings.sql` (`sync_push`); VX-1407's record on its branch (section 2, the edges table, §3.8).

## Run (by me, `nice -n 10`, `-j 4`, `--skip-build`, inside the window I was given)

- 14:57, `LostReply|SentRowsTests|EchoCheckTests|SyncRowDigestTests|SyncSentSchemaTests|WireShapedTransportTests`: "Test run with 63 tests in 10 suites passed after 2.218 seconds with 70 known issues." By test: 48 · 8 · 4 · 4 · 4 · 2, the record's own split.
- 15:02, the neighbouring engine, repair, fold, purge, scheduler, export and migration suites with the randomized test's default seeds: "Test run with 180 tests in 22 suites passed after 11.780 seconds." Its coverage line equals the record's.

**No revert was run and no test was written** (this is the only file I may write). M1 and m2 are traced by reading; each names the pin that would show it.

## Findings

### M1 · MAJOR · `Sync/Merge.swift:72-82`, `:124-130`; record D-4 condition 4, E5 · A note deleted, put back and deleted AGAIN after a lost reply lands on two stamps, and one Put back no longer returns all of it. `main` returns it

**What is wrong.** Condition 4 keeps her own delete on today's road only while the local row is LIVE. If she has deleted the note again, the local row is dead on a second stamp `d2`, so the first delete `d1` comes back as an own upload with a change to keep, and `d2` stands. What another device's cascade took on `d1` stays on `d1`. Put back works by exact stamp (`restoreContainerRows`), so those rows stay dead.

**The mechanism** (pin 7c's script, the reply lost, with one more act):

1. A types a paragraph K2 in note N, not yet uploaded.
2. B deletes N. N and its family go up dead on `d1`; the reply is lost.
3. A's round: the cascade takes K2 on `d1`, and A uploads it dead.
4. B puts N back, then deletes it again, on `d2`.
5. B's round. N is one version up, its digest is held, it differs, and condition 4 does not apply because the local row is dead. N, K1 and their rows keep `d2`. K2 is new here and lands dead on `d1`.
6. Both devices: N on `d2`, K2 on `d1`. One Put back of N revives only `d2`'s rows.

**The outcome.** K2's words are on no surface: the Trash and the tray both refuse it (`last_container_id` NULL, its placement dead on its own stamp), and `PurgeJanitor`'s block arm collects it after the Trash window. This is VX-1407's end state, which condition 4 was added to keep a lost reply out of.

**Two more forms of the same thing:**

- **The whole note.** If the first delete was cut after N's own row (a push over 200 rows), A's cascade uploads every child dead on `d1`. B never sent those, so they merge onto `d1` while N keeps `d2`. Put back returns an EMPTY note.
- **Words typed in a paragraph both devices hold.** A's round moves that take past B's version, so it merges onto `d1` under a block on `d2`. Put back then gives a live block with no live take (I10) until a later download rescues it. The same happens to a single paragraph by ⌥⌘Z then ⇧⌥⌘Z, since the redo stamps afresh (`deleteBlockRows`).

**On `main`** both sides are dead, `merge` takes the server's row whole, everything lands on `d1`, and one Put back returns all of it. With the reply HEARD, `main` has the same hole; VX-1407's design names that form (its row E10).

**How likely.** Rare: a lost reply, a put-back and a second delete before B's next sync, with A syncing in between, then a later Put back.

**Pin (red here, green on `main`, by reading).** `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack(replyHeard: false)` with a second `deleteContainer` after the `restoreContainer`: the paragraph can be reached at rest, and after one Put back it reads in the note. A second cell with the delete cut after the note's own row.

**Proposed fix, for the orchestrator to arbitrate. Each road costs something:**

- **(a) Today's road:** a row dead on BOTH sides, on different stamps, takes `merge`, for every table (a parent alone would split the family the other way). It ends as `main` does. But it brings back a loss this branch cures on ONE device: a new paragraph typed between the put-back and the second delete was never sent, stays on `d2`, and is missed by Put back once N is on `d1`. A tag's ⌥⌘Z, which names its stamp (`TagDeletionPass`), would also find nothing, as on `main`.
- **(b) No code:** say it in D-4 and E5, hold the two pins under VX-1407, and tell that effort its E10 is also reached by a lost reply.

I lean to (b) if VX-1407 lands before or with the release that carries this, and to (a) if it does not.

### m1 · MINOR · `Sync/Merge.swift:104-106`; record's first section, D-4 · Nothing pins the BOOK half of condition 4

The list is `container`, `reading`, `tag`. No lost-reply test calls `deleteReading` or `restoreReading`, so nothing in those suites would notice `reading` leaving the list. The first section says a book put back "is whole in the Trash and one Put back returns it", and the tests it cites cover notes, a snippets group and a tag.

By reading the claim is true: the book's row merges, the cascade takes its chapters and memberships on the same stamp, and `restoreReading` matches that stamp.

**Proposed fix.** One pin: a book with a chapter and a member, deleted, the reply lost, put back, both roads, with a member A filed in the gap. The book is whole in the Trash on one stamp, and one Put back returns it with A's member. Its revert is `reading` out of the list.

### m2 · MINOR · `Sync/SyncEngine.swift:485-495`; record, batch 3's "Found outside" · "m1's rule does not add to it" is untrue when the note's row went up in an earlier call

**The claim.** A never-synced paragraph cannot reach VX-1437's end state by batch 3's rule, because its making stamped the note's row, which leads the upload and meets the other device's delete first.

**Where it fails.** The upload is cut between the note's row and the paragraph's, and only the second call's reply is lost:

1. B types a new paragraph K in N and deletes it. Call 1 (N) is accepted and heard. Call 2 (K, its take, its placement, all dead) lands unheard. N is clean.
2. A downloads and deletes N.
3. B presses ⌥⌘Z, which does not stamp N, and uploads first. K is at base 0 and is B's own delete, so under the new rule it no longer waits; it goes up live.
4. B's download lands N's delete and takes K, then K's own live echo, clean here, brings the block and the take back alive under a note in the Trash.

Under the rule before batch 3, K waited, the download kept it and then took it with N, and all of it ended dead on N's stamp. One Put back of N shows the paragraph, so nothing is lost while N is in the Trash.

**Proposed fix.** No code: the rule is right, and a synced paragraph already has this road. Correct the sentence and add the road to VX-1437. Its pin is that ticket's.

### m3 · MINOR · record §3.6 D-7 and D-4, E5, §5 evidence 5, §8 row 5 · The record was not brought up to batch 3, or to the 1.7 release

- **D-7** says "no refused row moves from `deferred` to `rejected`". Batch 3's rule moves exactly those: this device's own delete at version 0, with no parent put off, was `deferred` and is now `rejected` and counted in `ownUploadsKept`.
- **D-4**, "A refused upload", still opens with the version-0 deferral coming "FIRST, for every table", and later says her own delete of any other row "does not wait at all, whatever its version". The code does the second.
- **E5** ("It stays deleted (as today)") does not cover a second delete (M1).
- **§5 and §8 row 5** hold the real round until the 1.7 release's server update. SyncSpec §12 on this branch records marker 16 as DEPLOYED on 2026-12-24, with 1.7 installed. That wait is over, and the echo check's one real reading can be asked for.

The closeout writes SyncSpec §4 from D-4. **Proposed fix:** amend all four in place first.

### n1 · NIT · `Sync/SyncEngine.swift:491-493` and `Sync/Merge.swift:75-80` · "Is this my own upload?" is asked in two places

One step up and the digest held stand in both `refusalMustWait` and `isOwnUploadWithAChangeToKeep`. If one changes alone, a row can be let past the wait and then merged, which lands the death the wait exists to stop. **Proposed fix:** one `isOwnUpload(db, local:, server:)` beside `meetServerRow`, asked by both. No behaviour change.

### n2 · NIT · `Persistence/LocalMachineryRecreation.swift:11-13` · A retyped sentence names a caller that does not exist

"The adoption door's plaintext road runs this BEFORE any open": `recreateIfMissing` has no caller under `Sources`, `App` or `Tools` outside the tests, and a plaintext export is brought in by minting fresh rows (`Operations+PlaintextExportImport.swift`). It was untrue before this branch; the diff re-wrapped the paragraph. Correct it here or add it to the closeout's comment list.

## The review foci

1. **D-9's claim.** M1: a second delete is the state condition 4 does not see. No case found where an entry survives another device's content overwriting the local row.
2. **The set's life.** Sound. I listed every writer of `sync_version` and every remover of an outbox entry; each clears in the same transaction, and a purge always covers its own root.
3. **The refused upload's order.** Sound for the family. Her own delete lands no death, so not waiting is safe; m2 is the one corner it adds.
4. **D-5.** Neither "arriving dead" set needs to change. The orphan repair and the retirements use it to skip an enqueue, and a kept row is already queued; the sample-book reader asks only for `reading` rows, which condition 4 holds.
5. **Skipping the landing.** No repair found that needs it.
6. **The digest.** No unequal spelling found. `owner_id` is stamped inland by Operations and the server refuses any other value, so it returns as sent.
7. **The randomized test.** Green on the default seeds in my run. It has no undo, redo or put-back, so it says nothing about M1 or m2.
8. **Cost.** One write per upload call and keyed reads per arriving queued row. Nothing grows with the library.

## Clean bill

- **Round 2's m1 (the wait):** the three clauses are as ruled; the merge and divide cells are green, and the version-0 pin, pin 7d and P-1334-B2-1's pin are green beside them.
- **Round 2's M1, S-1, m2, m3:** each is pinned, the held ones as known issues naming their ticket, with the values read outside the known issue.
- **Round 2's m5:** the renamed list's doc says what it is not, and why a block and a lens are left out. `Repairs.swift` agrees with it.
- **`parentPutOff`:** crosses chunks and iterations and ends with the call. In the registry's order each parent precedes its own children.
- **`merge`'s body** is unchanged; `Repairs.swift` and `TagFold.swift` are not in the diff.
- **The one-step test** matches the deployed `sync_push`: a new row at 1, a matching base at `current_version + 1`.
- **Written before the call**, only for rows still queued; a failed write sends nothing. Pinned.
- **The schema:** local-only, no trigger, no marker move. The export, the classifier, the walk and the recreation read the registry.
- **The echo check:** nil is inert, rows are compared before any lands, names only; the app wires it under `#if DEBUG`.
- **The first section:** every test and suite it names exists. The book (m1) is the one claim in it I found no test for.
- **Leftovers:** no revert switch or throwaway file in the tree, no dated comment under `Sources` or `App`, no commit trailer.
- **Objection O-1:** its retest is built and green in my run, text and reopen included. Its script has no put-back or second delete, so M1 is outside it, and I raise nothing against closing it.

**FINISHED 2026-12-24.**
