# VX-1334 — ladder round 4, the cold review (Opus)

Diff: `git diff $(git merge-base HEAD origin/main) HEAD`, begun at `f354751b8`; one commit landed while I read (`1a0da278d`, one line of the record). The diff touches `Sources/VariorumCore/Sync/` and adds a local schema (`v1_41_sync_sent`), so SyncSpec and the Fragments post-mortem were read in full before the code.

**0 BLOCKER · 1 MAJOR · 4 MINOR · 0 NIT.**

Round 3's findings are fixed or held as dispositioned. No fault was found in the rule as built. The MAJOR is a loss `main` has too: it makes the reason given for P-1334-1 untrue, and that question is still with her.

## Read

In full: `notes/SyncSpec.md`, `notes/sync-postmortem-fragments.md`, the record, the three earlier ladder files; the production diff; `Merge.swift`, `SyncEngine.swift`, `SentRows.swift`, `SyncRowDigest.swift`, `EchoCheck.swift`, `SyncSentSchema.swift`; the four `LostReply…` files, `SentRowsTests`, `EchoCheckTests`, `SyncSentSchemaTests`, `WireShapedTransport` and its tests; the harness's diff.

In part: `Repairs.swift` (to line 1319), `SyncSchema.swift` (the registry, `SyncValue`, `SyncRow`), `Triggers.swift` (the cascades), `SyncScheduler.swift`, `LocalMachineryRecreation.swift` (its diff); `Operations+Container`, `+Placement`, `+Deletion`, `+Reading`, `+UndoInverses` (the delete and put-back roads); `Queries/PoolAndTray.swift`; `SyncRowDigestTests`; the randomized test's diff (its first half); `13_phase13i_wings.sql` (`sync_push`); VX-1407's record on its branch (the edges table, D-7, §3.8, the siblings).

Not read: `design-read-opus.md` (I used its findings as the record states them), `TagFold.swift`, `PurgeJanitor.swift`, `vx495-pull-keyset.sql`.

## Run (by me, `nice -n 10`, `-j 4`, the count of builds under 3 each time)

- 17:03:05, the lost-reply suites (`LostReply|SentRowsTests|EchoCheckTests|SyncRowDigestTests|SyncSentSchemaTests|WireShapedTransportTests`) with `--skip-build`: **RED**, "Test run with 67 tests in 10 suites failed after 4.294 seconds with 98 issues (including 82 known issues)." **Not the branch's fault: the binary was stale (m4).**
- 17:03:30, the same filter, rebuilt from the committed sources: "Test run with 67 tests in 10 suites passed after 3.857 seconds with 82 known issues." By test: 48 · 8 · 8 · 4 · 4 · 4 · 4 · 2, the record's own split.
- 17:08:53, on that build, the neighbouring engine, repair, fold, purge, scheduler, export and migration suites with the randomized test's default seeds: "Test run with 522 tests in 80 suites passed after 18.065 seconds." Its coverage line equals the record's.

**No revert was run and no test was written** (this is the only file I may write). M1, m1 and m2 are traced by reading; each names the pin that would show it.

## Findings

### M1 · MAJOR · record P-1334-1, E6, D-4 condition 4, the first section's put-back row; `Sync/Merge.swift:116-120` · "One Put back returns all of it" is untrue when the other device typed in a paragraph both hold: its words are overwritten on both devices

**What is wrong.** Condition 4 sends a put-back note back to the Trash "because that outcome is recoverable and the other is not". For words typed on the other device into an EXISTING paragraph it is the other way round. Pin 7c does not show it, because there the other device types a NEW paragraph.

**The mechanism.** Note N, its block, take V ("One.") and placement, all at version 1 on A and B.

1. A types: V reads "One. A's.", not yet uploaded.
2. B deletes N on `d1`. It lands at version 2; the reply is lost.
3. A's whole round. The cascade takes V. V's own dead row meets A's dead one, the text is their only difference, and A's words ride (`Merge.swift:282-288`). A uploads V: version 3, dead on `d1`, "One. A's.".
4. B puts N back. V is live, "One.", and queued.
5. B's next sync, by either half. N takes the merge (condition 4), and its cascade puts V down on `d1`. Then V's row arrives: version 3 is not one step above 1, so it is A's and takes `merge`. Both sides are dead, so `rescueLosingText` mints nothing. The put-back moved only `updated_at`, which `textIsTheOnlyDivergence` leaves out, so the ride fires again, now with B's OLD text: "One." is laid over "One. A's.", stays queued and uploads.

**The outcome on both devices:** N is in the Trash on one stamp, and one Put back returns it reading "One.". "One. A's." is in no row, unless A had left the note and a quiet savepoint was taken.

**If the put-back stood instead, the words would be kept.** V would be live on B, so B's "One." would become a conflict take and V would land dead with A's words, listed in the tray and the Trash. That is what `wordsUploadedElsewhereFromAParagraphDeletedAndPutBack` shows, green, for one paragraph.

**It touches P-1334-2 as well.** D-4 says that for a paragraph today's road keeps the other device's words in the tray. By the same trace that holds only when A has not uploaded before B's sync. When A has, today's road loses them and this branch keeps them. The record gives her only the order that counts against the branch.

**`main` does the same for a note, to the byte, so this is not a regression.** It is the corner of QUESTIONS #143(a) (a row with a change waiting whose text is not the change), reached by a put-back. It is a finding because the sentence she is deciding on is false, the code comment repeats it, nothing pins it, and nobody owns it:

- VX-1436, as the first section describes it, is another cell of `merge` (a dead local take against a LIVE server one).
- VX-1407's E10c is the same meeting after a SECOND delete. Its §3.8 says of this case only that the note goes back "to the Trash whole".

**Pin (red here and on `main`, by reading).** Pin 7c's script, the reply lost, with A's `newBlock` replaced by `autosave` on the shared take, both roads. After one Put back A's words can be read on some surface.

**Proposed fix, for the orchestrator to arbitrate.** No code here: `merge`'s body is outside this effort (D-8).

- Hold the pin under a ticket: VX-1436 widened to name both cells, or a new one.
- Correct E6, D-4, the first section's row and the doc comment.
- Tell her before she answers P-1334-1 and P-1334-2. My reading is that it weakens "as today" for a note and strengthens "it stands" for a paragraph.

### m1 · MINOR · record D-4, P-1334-3, round 3's M1 disposition; `Sync/Merge.swift:128-133` · VX-1407 cures a second delete of a NOTE only; a paragraph, a book and a tag have no owner

**What is wrong.** As built, her second delete stands on EVERY table. The cure the record names is VX-1407, whose own record limits it to a note's deletes and calls a single paragraph deleted, put back and deleted again "outside this design". Batch 4 passed that form to VX-1407's lead, and it stopped there. P-1334-3 asks her about a note.

**What each leaves, by reading:**

- **A paragraph** (delete, ⌥⌘Z, ⇧⌥⌘Z), A having typed in it and done a whole round. The block and placement stand on `d2`; the take merges onto `d1`, and by M1's ride it holds B's old text. A's words are gone (`main` loses them too). After a lost reply this part is new here: ⌥⌘Z then revives a live block with no live take, until a later download rescues it.
- **A book.** A note A filed in it in the gap stays out on `d1`, and one Put back of the book returns without it. `main`, after a lost reply, returns it. No words are lost.
- **A tag.** A wearing A added stays on `d1`. ⌥⌘Z names `d2`, so it returns the tag without that wearing.

**Pin.** The paragraph's script: after ⌥⌘Z the block has a live take at once. Red here, green on `main` after a lost reply.

**Proposed fix.** No code. Give the paragraph's form a ticket, or add it to VX-1436; say in D-4 that VX-1407 reaches the note alone; tell her P-1334-3 also covers a paragraph, a book and a tag.

### m2 · MINOR · record's first section ("Its two costs"), P-1334-2, D-4's "third cost"; `Sync/SyncEngine.swift:481-489` · One cost of releasing a paragraph has no pin, and was not in the question put to her

D-4 names a third cost of releasing a paragraph. She deletes a synced paragraph, the reply is lost, she puts it back, the other device deletes the whole NOTE, and this device uploads first. The block and its take end alive on no surface under a note in the Trash. By batch 3's own throwaway run, `main` after a lost reply ends with all of it dead, so for a lost reply this road is new.

Every other cost of the release is a held pin. This one, and its never-synced twin (round 3's m2), exist only as two throwaway runs. In no lost-reply pin does the other device delete the note. VX-1437's held pin is the typed-paragraph road, which `main` has too, so a cure judged by that pin alone could leave this one standing. The first section and P-1334-2 both count two costs.

**Proposed fix.** One pin, held under VX-1437: the script above, the upload first, asking that every row be on the note's stamp. Add the third cost to the first section and to P-1334-2's text.

### m3 · MINOR · record §3.5 and the first section · Two of the three provisional calls are missing from the list the closeout works from

- **§3.5** logs only P-1334-1 in `notes/QUESTIONS.md` at the merge. CLAUDE.md's PROVISIONAL rule covers P-1334-2 and P-1334-3 as well. This is the list round 2's m4 already had to repair.
- **§3.5** also leaves out two facts for the SyncSpec sentences: a row dead on both sides keeps her second stamp (P-1334-3), and the exception to E9 that round 1's m1 disposition promised.
- **The first section's table** has no row for "put it back and deleted it again", though the section names P-1334-3 and 12 known issues are held for it.
- **Its put-back row** speaks of a book and cites no book test; `aBookPutBackAfterItsDeleteWentUnheardIsWholeInTheTrash` now exists.

**Proposed fix.** Amend §3.5 and the table in place before the closeout.

### m4 · MINOR · the evidence, not the code · record, batch 4's verification ("the committed code's run is the one above") · After the 17:00 red check the worktree's test binary was the REVERTED code, and I was told it was the committed one

`VariorumCore.o` was linked at 17:00:31 and the test bundle at 17:00:33, with `reading` out of the list. `Merge.swift` was restored at 17:00:38, and nothing was rebuilt. "The core tests stand built from the committed sources, so `--skip-build` works" was therefore untrue, and my first run was red with exactly the revert's 16 issues, all in the book pin. The committed-code run the record points to (16:59) came BEFORE the revert.

**Nothing else I found is affected.** The app builds compiled `Merge.o` at 17:01:44 and 17:02:29, after the restore. My rebuild (17:03:40) is from the committed sources, and both green runs above rest on it. By accident it is also a second sighting that the book pin has teeth.

**Proposed fix.** After every restore, one run WITHOUT `--skip-build`, its line in the record. Add that to section 6's traps.

## The review foci

1. **D-9's claim.** The row argument holds: I found no state where case 1 itself loses another device's content. M1 is case 2, the merge condition 4 sends a note to.
2. **The set's life.** Sound. `sync_version` is written in three places (`setLocalSyncVersion`, the reload, `SyncRow.apply`) and an outbox entry is removed in two functions; each road clears the record in its own transaction or can only meet a row that is not queued. A cancel or a rollback at any point leaves the entries beside their queued rows.
3. **The refused upload's order.** Sound as ruled. m2 is its known limit.
4. **D-5.** Neither "arriving dead" set needs to change; a kept row is always queued already.
5. **Skipping the landing.** No repair found that needs it. I checked the wing mend, OWNED exclusivity, I10, the default repair, the Journal keeper and the live-unique collisions: each is occasioned by the OTHER device's row landing, or by the next accepted upload's echo.
6. **The digest.** No unequal spelling found. The deployed `sync_push` refuses any `owner_id` that is not the caller's own text, NULL included, so that column returns as sent.
7. **The randomized test.** Green on its default seeds in my run. It has no put-back, undo or text, so it says nothing about the findings above.
8. **Cost.** One write per upload call and keyed reads per arriving queued row. Nothing grows with the library.

## Clean bill

- **Round 3's n1:** `isOwnUpload` is the one answer, asked by the meeting and by the wait; the conditions are the same conjunction as before.
- **Round 3's m1:** the book pin is green on the committed code and red with `reading` out of the list.
- **Round 3's M1:** both cells are held under VX-1407, their values read outside the known issue; the plain pin of what the ruling protects is green on both roads.
- **Round 3's n2:** the header and the function's doc in `LocalMachineryRecreation.swift` no longer name a caller that does not exist.
- **`refusalMustWait`:** the code is the three clauses its doc states, and `parentPutOff` crosses chunks and iterations and ends with the call.
- **The one-step test** matches the deployed `sync_push`: a new row at 1, a matching base at `current_version + 1`.
- **Written before the call,** only for rows still queued; a failed write sends nothing. Pinned.
- **`merge`'s body** is unchanged in the diff; `Repairs.swift` and `TagFold.swift` are not in it.
- **The schema:** local-only, no trigger, no marker move; registered where the export, the classifier and the walk read it.
- **The echo check:** nil is inert, rows are compared before any lands, names only; the app wires it under `#if DEBUG`.
- **Leftovers:** no revert switch in the committed sources I read, and the tree was clean but for this file.
- **Objection O-1:** its retest is built and green in my run, text and reopen included. Its script has no put-back, so M1 is outside it, and I raise nothing against closing it.

**FINISHED 2026-12-24.**
