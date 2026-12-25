# VX-1334 — a change made right after an upload whose reply was lost is kept

**STATUS: CLOSED 2026-12-25 at the ready line.** Built, reviewed in five rounds, shown on the real server and gated once on `ee18fa4ad`; the closeout is in the commit that carries this line, and the merge is PR #94 (a merge commit, on the stage coordinator's go). Opened 2026-12-23, `/architect-phase`, one ticket, branch `vx-1334-lost-reply-change`. Cast: Fable orchestrated, four leads in sequence at written seams; `opus-implementer` built and `opus-reviewer` cold-reviewed, both at xhigh, one at a time. It held the window's one `Sync/` slot.

## FOR A LATER READER

**The mechanism, as settled.** A device's upload reaches the server and the reply is lost; the same row is changed again on that device; at the next sync the device's own earlier sending came back one version up, was taken for newer truth and replaced the later change (for text it became a conflict take against herself). True of any detail of any row, on the download and on a refused upload (section 2).

**The fix as built, one pointer per piece.** The local-only table `sync_sent` (migration `v1_41_sync_sent`, `Persistence/SyncSentSchema.swift`; its reads and writes, `Sync/SentRows.swift`) · the check value (`Sync/SyncRowDigest.swift`) · the one rule, `meetServerRow` with `isOwnUpload` and `isOwnDeleteMeetingAPutBack`, in `Sync/Merge.swift` · its two callers and a refused upload's wait (`refusalMustWait`) in `Sync/SyncEngine.swift` · the Debug-only comparison line (`App/Variorum/Shared/SyncSession.swift`) · the contract, SyncSpec §3 to §7 and AppSpec §7 · the design, section 3.6 (D-1 to D-10).

**The evidence that matters.** The failing replays first, then green (batches 0 and 1). Five review rounds, closed at the cap (section 8, row 3). One real round on the real server: 33 of the device's own rows read back and equal, 0 differed ("TURN 3 — the result"). THE MERGE GATE, once, on `ee18fa4ad` ("THE FOURTH LEAD" at the end of this file has every run's own line): the whole core package, "Test run with 4885 tests in 685 suites passed after 199.523 seconds with 123 known issues."; the whole phone target, "Test run with 1346 tests in 243 suites passed after 950.124 seconds with 6 known issues." (the tool's verdict as run was ZERO EXECUTED against a least count that was too high; GREEN read again at the executed count); the whole Mac target in front in four parts, "IN 4 PARTS, tree ee18fa4ad (clean): 7227 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7193 of at least 7193 (1806 + 1791 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0) — part 2 was run again: part-2.aside-1 lost the front"; the normal-host pass, "✔ Test run with 4 tests in 1 suite passed after 3.616 seconds."

**Open.** Her three provisional calls (P-1334-1 to P-1334-3, section 4) and what a tag's delete should promise wait for her own sync session: QUESTIONS #305; VX-1440, VX-1436, VX-1443. Objection O-2 stays open (section 5a). The wider comment sweep is VX-1470. The author handoff (`notes/handoffs/vx-1334-handoff.md`) recommends no release before VX-1407's repair and VX-1436's fix.

**Her ruling (R-1334-1, 2026-12-24, by choosing the option "Remember what was sent"):** "Before each upload the device notes a short check value for every row it sends. A row coming back from the server that is identical to one this device sent is its own upload and never replaces your later change. Anything else is handled exactly as today." No riders (R-1334-2). **Her second ruling (R-1334-3, 2026-12-24): a tag's delete undone after a lost reply is NOT made to stand in this fix** ("these are tricky  questions and should probably wait for a more in depth review / the whole sync session ... losing a tag is not the end of the world, it's not as bad as the actual text loss class of bug"); the fix merges as built. Three calls stay open with her and PROVISIONAL as built: P-1334-1 (a note, a book or a tag she deleted and put back), P-1334-2 (a paragraph she deleted and put back) and P-1334-3 (a note she put back and deleted again); section 4 has them. They do not hold the merge. They, and what a tag's delete should promise, wait for her own sync session (the design review's ticket is VX-1443).

**What "fixed" does not cover, to be said in the handoff's first lines too:** a change made on ANOTHER device in the gap still wins the row whole, and her second change is dropped, today and after this fix. That is VX-1279. Pin `LostReplyStandingRuleTests/anotherDevicesChangeInTheGapStillWinsTheRowWhole` holds it.

**What now happens after an upload whose reply was lost, by what she did next.** Every test is in `Tests/VariorumCoreTests/`, on two test devices with the app's own sync engine; "both roads" means the next sync downloading first and uploading first.

| What she did right after the lost reply | At the next sync | The test that shows it |
|---|---|---|
| Changed a detail of the row: a title, a tag's colour, a lock, a setting | Her change stands, uploads, and both devices end on it | `LostReplyChangeTests`: `aSecondTitleOnALongSyncedNoteSurvivesTheNextSync`, `aColourLaidOnATagWhoseUploadReplyWasLostSurvivesTheNextSync`, `aLockPutOnATakeWhoseUploadReplyWasLostSurvivesTheNextSync`, `aTitleSetAfterTypingInALongSyncedNoteSurvivesTheNextSync`; two replies lost in a row: `changesMadeAfterTwoLostRepliesInARowSurviveTheNextRound` |
| Typed on in the same take | Her newer words are the take's text on both devices; no conflict take against herself | `LostReplyChangeTests/wordsTypedOnInALongSyncedTakeSurviveTheNextSync`; after both libraries are closed and reopened: `LostReplyAcrossDevicesTests/herLaterChangeStandsUnlessAnotherDeviceChangedTheRow` |
| Deleted the row | It stays deleted | the tag-taken-off cells of `herLaterChangeStandsUnlessAnotherDeviceChangedTheRow` |
| Put it back and deleted it AGAIN (the lost upload was its delete) | Her second delete stands, on its own stamp (as built; P-1334-3 asks her). What another device's copy of the first delete took can be left behind by a later Put back | plain: `LostReplyStandingRuleTests/aParagraphTypedBetweenThePutBackAndASecondDeleteComesBackWithTheNote` (what it protects, on one device). Held as known issues naming VX-1407: `aParagraphTypedElsewhereWhileTheNoteWasDeletedPutBackAndDeletedAgain`, `aNoteDeletedAgainAfterOnlyItsOwnRowsDeleteWentUp` |
| Undid or redid a divide, an extract or a merge | The act stands or falls whole, as she left it, and its rows go up together | `LostReplyStructuralActTests`: `aCutMadeAgainAfterItsUndoWentUnheardKeepsBothHalves`, `anActTakenBackAfterItsUploadWentUnheardIsTakenBackWhole`, `anActMadeAgainReachesAnotherDeviceWholeInOneUpload` |
| Put back one paragraph she had deleted | It stands in the note (as built; P-1334-2 asks her) | `LostReplyParagraphTests/aParagraphPutBackAfterItsDeleteWentUnheardStands`. Its costs are held as known issues: under VX-1436, `wordsTypedElsewhereInAParagraphDeletedAndPutBack` (the other device's typing NOT yet uploaded; when it had uploaded, the words are kept here and lost on today's road: `wordsUploadedElsewhereFromAParagraphDeletedAndPutBack`, plain) and `aParagraphWhoseDeleteWasCutBetweenTwoUploadCallsAndPutBack`; under VX-1437, `aParagraphPutBackWhileItsNoteWasDeletedElsewhere` (the paragraph left alive under a note the other device deleted meanwhile; one Put back of the note returns both); under VX-1436, `aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce` (a paragraph put back, deleted again and put back) |
| Put back a note, a book or a tag she had deleted, or redid an act that made a note | AS TODAY: the delete wins. A note or a book is whole in the Trash and one Put back returns it; a tag stays deleted, with no way back, and the lanes and tagging-list entries its delete had removed come back without it (as built, and so ruled: R-1334-3; `LostReplyStructuralActTests/aTagsDeleteUndoneAfterItsUploadWentUnheard`, held under VX-1440 with the reply lost, plain and green with it heard) | held as known issues naming VX-1440 and P-1334-1: `LostReplyChangeTests/aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack`, `LostReplyStructuralActTests/aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard`; plain: `aPutBackOfANoteWhoseFirstUploadWasItsDelete`, `aSyncedParagraphNeverReachesTheServerAheadOfItsNewHomesOwnDelete`, `herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag`, and for a book `aBookPutBackAfterItsDeleteWentUnheardIsWholeInTheTrash`. "One Put back returns it" has one exception, on today's road as well: words the other device typed into a paragraph both hold and had already uploaded are overwritten (the ladder's round 4; `LostReplyParagraphTests/wordsUploadedElsewhereFromANoteDeletedAndPutBack`, held under VX-1440 with the reply lost, plain and green with the reply heard) |
| Nothing: the row is still as it was sent | It lands as today and leaves the outbox | `FaultInjectionSyncTests` (the two lost-reply pins); `aFoldWhoseUploadWentUnheardStillSpendsTheRetiredCopysColour` |
| Anything, while ANOTHER device changed the same row in the gap | AS TODAY: the other device's row wins whole (VX-1279); two devices' texts still make a conflict take | `anotherDevicesChangeInTheGapStillWinsTheRowWhole`, `aSettingChangedAndChangedBackElsewhereStillWins`, `aPinPutOnAndTakenOffElsewhereStillWins`, `twoDevicesTextsStillMintAConflictTake`, the other-device cells of `herLaterChangeStandsUnlessAnotherDeviceChangedTheRow` |

**The rule "a conflict in a take's words becomes a second take, never an overwrite" (OverallModel S5), and VX-1436.** The overwrite in VX-1436 IS a breach of that rule, and it predates this fix. Where it is: `merge`'s text rescue, in the cell for a locally deleted take meeting a live server take. There the server's text is rescued into a conflict take and the row keeps the delete; if the local take was carrying words that had not uploaded (they ride a deleted row), nothing keeps them. SyncSpec §6's Tombstones row rules that cell for the server's text only. The released app does it whenever the delete's reply is heard: `LostReplyParagraphTests/wordsTypedElsewhereInAParagraphDeletedAndPutBack` is red in its reply-heard cells on this branch, and stays red there with this fix's own-upload question switched off, which is `main`'s road (batch 3's record, "What `main`'s road does with the held ones"). What this fix changes is one road into it: with the reply LOST, `main` happens to shield the case (the delete wins again and the paragraph lies whole in the tray), and this branch does not. That is the cost P-1334-2 puts to her. `merge`'s body is untouched by this effort.

**Tickets this effort minted for what it found and did not fix:** VX-1407 (a note deleted and put back leaves another device's new paragraph on no surface; the next sync effort, at her word), VX-1436 (above), VX-1437 (a paragraph typed, or put back, in a note whose delete has yet to land ends live on no surface), VX-1440 (what this fix leaves as today for a note, a book or a tag, with her calls P-1334-1 and P-1334-3 and what each answer costs). Minted at the closeout: VX-1470 (the comment rule's sweep of the sync and persistence files this fix touched, with a review of its own).

## 1. Kickoff, for a fresh session

Read, in this order: `CLAUDE.md` and its loaded canon; `notes/SyncSpec.md` whole; `notes/sync-postmortem-fragments.md`; `notes/SessionResiliencyProtocol.md`; this file whole (the effort is open, so whole, not only the first section). Then `git -C ~/dev/variorum-vx-1334 status` and `git log --oneline -8`, and section 8 here. The ticket is VX-1334 on the Linear board; the sibling it must not swallow is VX-1279. Nothing is built before section 4 holds her ruling.

## 2. The mechanism (traced in the code, then confirmed by a probe)

**The state.** A device sends a row to the server. The server accepts it and stores it at the next version. The reply never reaches the device: the connection drops, or the app is suspended or quit while the request is out. The device's copy keeps its old version number and stays in the outbox. She then changes that row again.

**Road 1, the next download.** `SyncEngine.pullRound`'s row loop finds the row in the outbox and the arriving row's version above the local one, so it calls `merge` (`Sync/Merge.swift`). The merge starts from the server's row (`var merged = server`) and lets nothing of the local row ride except a delete mark, the Journal's delete mark, a fold pointer, and the text rescue. The row that lands equals the server's, so the outbox entry is cleared. Her later change is gone from this device and will never upload.

**Road 2, the next upload, when it runs before a download sees the row.** `push` sends the changed row at the stale version. The server refuses it and answers with its current row, which is this device's own earlier upload. The same `merge` runs, with the same result. The scheduler's round downloads before it uploads, but the server hides rows written in the last two seconds from a download (SyncSpec §5, the visibility horizon), so a quick retry takes this road.

**Why the standing guard does not catch it.** The download path already refuses to merge a row that is "not newer than local state" (SyncSpec §5, the echo guard: `item.row.syncVersion > local.syncVersion`). That protects a row whose reply arrived, because the reply raised the local version. With the reply lost the local version is still behind, so the device's own upload comes in looking like the server's newer truth.

**Text.** For `variant.working_text` nothing is deleted: `rescueLosingText` gives the row to the server's text, which is her older text, and moves her newer text into a `conflict` take. She sees her words go back and a conflict take appear, with no second device involved.

**What the ticket says, and what is true.** The ticket describes a new row's first upload (found by the tag fold's randomized test, seed 131; pinned for a tag's colour and a note's title in `LostReplyChangeTests`). The same thing happens to a row that was synced long ago. Typing in a note stamps the note's own row, so the note's row rides nearly every upload: lose one such reply, retitle the note, and the title is dropped.

**The probe** (the orchestrator's throwaway test on `1dd1a0d53`: two clients, the fake server, the fault-injecting transport, the production engine; never committed). Its lines:

```
P1 acked=1 server=2 local=1 pull(applied=0 merged=1) title=first queued=false      final A=first B=first
P2 push(accepted=0 rejected=1) title=first queued=false                             final A=first B=first
P5 typingQueuedTheNoteRow=true titleAfterPull=draft                                 final A=draft B=draft
P3 pull(applied=0 merged=2) text=[One. Two.] conflicts=1     final A=[One. Two.] B=[One. Two.] conflictsA=1 conflictsB=1
P4 push(accepted=1 rejected=2) text=[One. Two.] conflicts=1  final A=[One. Two.] B=[One. Two.] conflictsA=1 conflictsB=1
```

- P1: a note already synced; a retitle to "first" uploads and its reply is lost; a second retitle to "second"; the next download drops "second" and both devices end on "first".
- P2: the same, with the upload running first: the refused upload drops "second".
- P5: she types in a synced note (the note's row is queued by the typing), that upload's reply is lost, she retitles the note "final": both devices end on the old title "draft".
- P3, P4: she types "One. Two.", the reply is lost, she types on to "One. Two. Three.": on both roads the take goes back to "One. Two." and a conflict take holds the longer text, on both devices.

Batch 0 turns each of these into a pin (section 9).

**Where this was already known in part.** `notes/sync-postmortem-fragments.md`, lesson 2 ("lost-ack echo"), covered the retry of an UNCHANGED row: the refused row comes back byte-equal and nothing is minted. `FaultInjectionSyncTests` pins that. A row changed between the lost reply and the retry was never covered.

## 3. The design memo — what the rule should be

### 3.1 What she should get

After an upload whose reply was lost, whatever she changes next on that row stays on the device, uploads at the next sync, and reaches her other devices. Her text is not moved into a conflict take against herself. Nothing is shown, because nothing went wrong from where she sits. Done means both devices end on her later change.

### 3.2 The options

**A. The device remembers what it sent (recommended).** Before each upload call the device writes down, for every row in the call, a short check value of the row as sent (a digest of its synced columns in a canonical form). When a row with a change waiting meets a server row, on the download or on a refused upload, the device first compares the server's row with what it wrote down. If they are identical, the server's row is this device's own upload: the local row stands whole, takes the server's version number, stays in the outbox, and uploads. If they are not identical, everything runs exactly as today.

The rule in one sentence: **a row arriving from the server that is identical to a row this device itself sent is not news.**

- Covers new rows and rows synced long ago, both roads, every table, text included.
- Fires only on identity. A wrong "this is mine" would need the server's row to equal what this device sent, and then the server holds nothing the device did not already have. When the comparison is unsure, the device does what it does today.
- Needs one small local-only table on each device (the class of `sync_row_seq` and `sync_pull_stage`): a local migration, no column on the server, no lockstep event, the marker stays 16, nothing to deploy.
- Cost: one small local write per upload call, and one indexed read per arriving row that has a change waiting. Nothing grows with the library (P1).

**B. The ticket's proposal: judge by version numbers.** A row this device has never had acknowledged (local version 0) meeting the server's first version (1) keeps the local row whole.

- Fixes only a new row's first upload. P1, P2, P5 and the text cases stay broken, and those are the everyday ones.
- Has the corner the ticket named, and a second one. Version 0 against version 1 does not prove the server's row is this device's upload: after the server's tables are emptied and re-filled by another device, and on a left-behind device's reload (`resyncReinitialize` sets every local row to version 0), the server's first version is another device's copy. Under B this device's older copy would then be kept and uploaded over the other device's newer one. She would have to rule what happens there.
- Needs no table.

**C. Leave the rule and say something when a change is dropped.** Recorded for completeness. It keeps the loss.

### 3.3 The edges under A, enumerated

| # | Case | What happens under A |
|---|---|---|
| E1 | A new row; its first upload's reply is lost; she changes it (the ticket's shape; the two pinned tests) | Her change stays, uploads, both devices end on it |
| E2 | A row synced long ago; an upload's reply is lost; she changes it (P1, P2) | The same |
| E3 | She types, that upload's reply is lost, she retitles the note (P5) | The same. The note's row carries a number the wire writes two ways (5.0 and 5), so the comparison reads numbers by value |
| E4 | Text (P3, P4) | The take keeps her newer text. No conflict take is minted |
| E5 | She deletes the row after the lost upload | It stays deleted. If the row was already deleted by the lost upload and she has put it back and deleted it AGAIN, her second delete stands, on its own stamp (the ladder's round 3, M1; PROVISIONAL P-1334-3): what another device's delete of the family took in the gap stays on the first stamp, and one Put back of the note no longer returns it. With the reply heard that already happens today (VX-1407) |
| E6 | She uploaded a delete, its reply was lost, she put the thing back | **A note, a book or a tag (PROVISIONAL, P-1334-1, her call asked):** as today. The delete wins and the family returns to the Trash whole, where one Put back returns it (a tag's delete stands). Letting that put-back stand can leave what another device's cascade took on no surface (D-4 condition 4; VX-1407). **Any other row** (a paragraph put back, a merge or a divide undone or redone, a tag put back on a note): her later act stands, as E1 to E5 |
| E7 | Two uploads' replies lost in a row, then a change | Each returning copy is one she sent: her newest row stands |
| E8 | An upload that only half landed (the randomized test's shape) | Rows that landed are recognized when they return. Rows that did not land upload again as before |
| E9 | Another device changed the same row in the gap | The server's row is not identical to anything this device sent, so today's rule runs: the server's row wins whole (a delete mark and the text rescue aside). This effort does not change it. It is VX-1279 |
| E10 | The server emptied and re-filled; a left-behind device reloading | What was written down is cleared by the reload, and another device's rows match nothing this device sent: today's rule runs. The corner the ticket named does not arise |
| E11 | The app quits, or the phone suspends it, while the upload is out | The check value was written before the call, so it is there at the next launch |
| E12 | A library restored from a backup or opened as a copy on another Mac | The copy carries what was written down, like the outbox it already carries. A match still means the server holds only what that store once sent |
| E13 | A purge | The purged family's check values leave with it |
| E14 | The apply-time repairs (SyncSpec §7) | A recognized own upload is a row that stays queued; its next accepted upload echoes and lands like any row, so every "this row landed" occasion still comes. An own upload the device holds unchanged lands through `merge` as today (D-4 condition 3). Every repair runs as today |
| E15 | A check value that fails to match because of how the server wrote a value back | That row falls back to today's behaviour: the bug remains for it and nothing new breaks. Guarded by comparing numbers by value, by pins that pass rows through the wire's JSON coding, and by one real round at the gate |

### 3.4 What stays exactly as today

- Two devices changing one row (E9): VX-1279. A's record of what was sent is not a record of which fields changed, and this effort makes no rule for two devices.
- Every repair in SyncSpec §7, the tombstone rules, conflict-as-variant between two devices, the round's order, the wire, the server.
- What the app says: no new message, receipt or status.

### 3.5 Canon lines that change if she rules A (applied at the closeout, exactly as ruled)

SyncSpec §3 (the new local-only table), §4 (the check values written before the call; a refused upload whose current row is this device's own; "rejects always carry the newer server state" no longer holds of an own row), §5 (the echo guard's second half), §6 (the metadata row's sentence and the text row's); AppSpec §7's local-only list. §6's Tombstones row changes too, now: her own delete coming back no longer wins over her later put-back, for every table but a note's, a book's and a tag's own row; and §4 gains the refused upload's order (the first deferral, the parent put off and its like, then the own-upload question). §7's B1 sentence ("its own arriving row overwrites it, in the same transaction or after a stall") changes now: after a stall the rival's own arriving row can be this device's own delete met by a put-back, and then the provisional pointer is kept and uploaded (the corner accepted under P-1334-B1-1). It changes again if she rules that a tag's put-back stands (P-1334-4). The dated narrative goes to `notes/AppSpecRecord.md`; For the SyncSpec sentences, two more facts: a row deleted on both sides keeps her later delete's stamp when the server's is her own upload (P-1334-3), and the one exception to "another device's change in the gap wins" (D-4, condition 2: the device's own sending never arrived and another device wrote the same bytes as the next version). P-1334-1, P-1334-2 and P-1334-3 are logged in `notes/QUESTIONS.md` at the merge, by the merging session; what stays open of them after the merge lives on VX-1440 (a note, a book or a tag) and VX-1436 (a paragraph).

### 3.6 The build design (the architect's, inside R-1334-1; amended in place after its cold read)

Section 3.2 says the rule as it was put to her. This section says how it is built, and it is the text batch 1 builds to. The cold read's findings and their dispositions are at the end of the section.

**D-1 — the table.** Local-only, the class of `sync_row_seq` and `sync_pull_stage`, by local migration `v1_41` under a name of its own (`v1_41_sync_sent`; the number granted by the stage coordinator):

```sql
CREATE TABLE sync_sent (
  table_name TEXT NOT NULL,
  row_id     TEXT NOT NULL,
  digest     TEXT NOT NULL,
  PRIMARY KEY (table_name, row_id, digest)
) WITHOUT ROWID;
```

It is a SET per row: every sending of the row whose outcome this device has not learned. Not one value per row: after a lost reply the row's base is stale, so the server can be holding an earlier sending than the last one (batch 0, pin f). It is empty at rest. While a server keeps refusing uploads and downloads still work, it grows by one entry per changed row per failed upload, and the row's entries leave together when its version is learned. It follows `SyncPullStageSchema`'s shape, joins `SyncSchema.localOnlyTables` (which the plaintext export, the library classifier and the completeness walk all read) and `LocalMachineryRecreation`'s DDL map. The schema commit goes in before the code that uses it. If the table ever needed the wire, that would be a lockstep event and is outside this effort.

**D-2 — the digest.** One pure function on `SyncRow` (unit-tested alone): SHA-256, in hex, over a canonical byte form of the table name, the row id and the row's columns.

- Columns in name order; each name and each value length-prefixed, and each value carrying a type mark, so text `5` and the number 5 never share a form and a name is never read as a value.
- A column whose value is NULL is left out, so a missing column and a NULL one are the same row.
- **Numbers by value:** an integer and a whole-valued REAL inside `Int64`'s range are one value, and -0 is 0. The device reads `churn_accumulator` as a REAL and the server answers it as an integer, on EVERY note's row (batch 0, deliverable 1). A whole REAL outside that range, and a fractional REAL, are written as a REAL on both sides, by Swift's shortest round-trip text of the double.
- `sync_version` is not in it (it rides outside `columns`).

The digest is computed on rows as the engine holds them inland: before sealing on the way out, after opening on the way in.

**D-3 — written before the call.** In `push`, for each chunk, after the chunk is cut and before the server is called, one write transaction inserts a digest for every row of the chunk that is still in `sync_outbox` at that write (`INSERT OR IGNORE`). A row a purge removed earlier in the same drain gets none. If the write fails the chunk is not sent. Written before, not after a failure, so a quit or a suspension while the request is out leaves it in place (E11).

**D-4 — the rule has one home.** One function, in `Sync/Merge.swift`, that both seams call where they call `merge` today. Given the dirty local row and the server's row:

**Case 1, this device's own upload, with something to keep.** ALL of:

1. the server row's digest is in `sync_sent` for that row;
2. the server's version is the local version plus one. A sending can land only one step above its base, and entries stand only while the local version has not moved, since every road that moves it clears them. So content that matches at any other step is another device's writing (a change made and unmade on another device leaves the same bytes two steps up). One exception to E9 remains and cannot be told apart by anything the device holds: this device's own sending never arrived, and another device wrote the very same bytes as the very next version. The device then keeps its later change over that row, which was the other device's. Both devices had made the same choice, and only the later change on this one differs;
3. the local row's own digest differs from the server's. An own upload the device still holds unchanged takes case 2: `merge` lands it as today, so every repair whose occasion is "this row landed" still runs (the tag fold's settle spends a retired copy's colour on exactly that occasion), and the outbox entry clears as today;
4. **not** (the row is a note's, a book's or a tag's own row — `container`, `reading`, `tag` — and the server's row is deleted and the local row is live). **PROVISIONAL, P-1334-1, her call asked on 2026-12-24:** her own delete of one of those three, meeting her later put-back, takes case 2, so the delete wins as today and the whole family returns to the Trash on one stamp (a tag has no Trash: its delete stands, as today). **For a tag, today's road has no way back (the ladder's round 5, M1; VX-1440; PROVISIONAL P-1334-4, put to her):** a tag has no Trash and its delete's undo entry is spent, so when her delete of a tag wins over her undo the tag is off every note for good, here and on `main`. And here the act ends in half: `deleteTag` also removes the lanes and the tagging-list entries that named the tag and sends to the Trash a gathering whose rule can never match again; her undo brings all of it back; at the next sync the tag's and the gathering's deletes win (the two parents), while the lane and the list entry, rows that were never deleted, are kept as she restored them. A lane that can never match and a list naming a dead tag are left; `main` leaves the delete whole. No words are in it. Had the tag's put-back stood, only a wearing the other device added in the gap would be lost; that release needs no repair of VX-1407's, it needs D-5 in its narrowed form with its pin, and it is a rule change that reads on the tag fold, so it is not made at the ladder's cap without her word. **What today's road itself costs (the ladder's round 4, M1; VX-1440):** when the other device had typed in a paragraph both hold and uploaded it before this sync, the take is put down by the note's cascade and then meets the other device's deleted take, and `merge`'s ride lays THIS device's older text over the other device's words (dead against dead, the text their only difference); they are then in no row on either device, unless a quiet savepoint holds them. Today's lost-reply road does the same. Had the put-back stood, those words would have been kept. So neither answer to P-1334-1 is the recoverable one in every order: the put-back standing loses a NEW paragraph the other device added (VX-1407), and today's road loses its typing in an EXISTING one. Why those three: each is a row whose own death takes a family that only its own put-back returns, and when the delete's reply is lost another device may already have honoured it, so what that device's cascade took does not come back with the parent (the design read's M1; VX-1407 is that hole as it stands today with the reply heard). **What releasing a paragraph costs (the ladder's round 2, M1; VX-1436):** a block's death takes a family too. When a paragraph is deleted, the reply is lost and she puts it back, words another device typed in that paragraph and had not yet uploaded can be overwritten by the merge, where today's road keeps them in the note's tray; and when the delete was cut between two upload calls, the paragraph can end among the note's preserved originals instead of in the note. With the reply heard, both already happen today. A third difference, measured by batches 3 and 5: a synced paragraph deleted, the reply lost and put back, while the other device deletes the whole NOTE and this device uploads first, ends with the paragraph alive on no surface under a note in the Trash, and one Put back of the note returns both paragraphs. On `main`'s road the paragraph is dead on its OWN delete's stamp, a row of its own in the Trash, and one Put back of the note returns the note without it. So her put-back of the paragraph holds here and is undone there; what is new here is the unseen state while the note stays in the Trash (VX-1437's end state, by a second road). A block stays released all the same, because holding its own delete back lost the second half of a redone divide. **What condition 4 does not see (round 3, M1; PROVISIONAL P-1334-3, put to her):** it is asked only while the local row is live. A note deleted, put back and deleted AGAIN before the next sync is dead here on a second stamp, so her first delete comes back as her own upload and the second stands, as R-1334-1's words have it and as happens today when the reply is heard. What another device's cascade took in the gap stays on the first stamp, so one Put back of the note does not return it; if the first delete was cut after the note's own row, Put back returns an empty note. Today's lost-reply road puts everything on the first stamp, at the cost of a paragraph she typed between the put-back and the second delete. VX-1407's repair, which follows a note's past delete stamps, is the cure for the first, for a NOTE alone; the pins are held under it. Her second delete stands on every table, and the other three forms have no repair planned (the ladder's round 4, m1): a single paragraph deleted, put back and deleted again can be left a live block with no live take until a later download rescues it, where the other device had typed in it (held under VX-1436); a book put back and deleted again returns from a later Put back without a note the other device filed in the gap, and a tag without a wearing added in the gap (no words in either; on VX-1440). **And a note's own row can be one row of an act too (round 2, m2):** an act that made a note, undone and then redone around a lost reply (a book's own copy, a duplicate), ends with the note back in the Trash while the act's other rows stand; one Put back mends it; this is part of what P-1334-1 asks her. **Every other table's own delete goes by conditions 1 to 3 like any row** (the ladder's B1 and M1): a placement a merge released, a block a divide's undo took back, a membership a swap replaced, a tag taken off a note are not deleted families, they are one row of a structural act, and the act must stand or fall whole. Asked of every table, as first built, the condition kept one row of a redone divide and dropped the other.

Then: the local row is left exactly as it is; its `sync_version` becomes the server's (in apply mode, so nothing re-enqueues); the server seq is recorded; the row's `sync_sent` entries are deleted; the outbox entry stays. No row is written, no conflict take is minted, no repair runs.

**Case 2, anything else:** `merge`, byte for byte as today, and then the row's `sync_sent` entries are deleted.

The two call sites:

- **The download's row loop,** after the echo guard, in place of the direct `merge` call.
- **A refused upload,** in this order: the wait (`refusalMustWait`), asked first, for every table, of a server row deleted over a live local row; then case 1; then the straggler deferral; then `merge`. **Who waits for the download:** a parent's own row (a note's, a book's, a tag's) at version 0; this device's OWN delete of any other row (digest held, one step up) only while a parent has been put off earlier in the same `push()` call, and then whatever its version; another device's delete of any other row at version 0, as today. Why a parent put off takes its like with it (P-1334-B2-1): a child of a put-back note whose own delete has yet to land here would otherwise be known for this device's own and go up live ahead of that delete; its version tells nothing, since a paragraph made with the note stands at 0 and one synced before and moved into it stands above. Why her own delete of any other row does not wait when no parent is put off (the ladder's round 2, m1): no death lands here, case 1 keeps the row she put back and the same call sends it up, so the rows of a divide or a merge she turned round go up together, a piece never synced among them. A row put off keeps its `sync_sent` entries: its fate is still unknown and the next download meets it, the parent first (a delete's own row leads the upload that carried it and has not been written since).

Where else `sync_sent` is cleared: `recordAccepted` (always, for the accepted row); a refusal with no current row; the refused-upload branch that finds the local row gone; a purge, with the family (`PurgeFamily.deleteLocal`, the one function every purge road calls); `resyncReinitialize` (the whole table).

**D-5 — withdrawn.** The first draft left a recognized own tombstone out of the download's two "arriving dead" sets. A row kept over its own delete is always still queued, and the only reader that could misjudge an own tombstone is the tag fold's B1, which reads tags, and a tag's own delete still takes today's road under condition 4. So both sets are right as they are. If she rules that the put-back stands, D-5 returns in the cold read's narrowed form (m3: only `arrivingDeadTagVersions`, only where case 1 will really fire) with its pin.

**D-6 — the invariant.** After every engine call, every `sync_sent` row names a row that is in `sync_outbox`. So at quiescence the table is empty. The harness checks it in `SyncClient`'s own `pull` and `push`, after each call, thrown or not, so every suite passes it; the randomized test names it in its judgement as an invariant of its own.

**D-7 — counting.** A recognized own upload counts where it counts today (`PullReport.merged`, `PushReport.rejected`) and in one new additive counter on each report, which the pins read for positive activity. One kind of refused row moved from `deferred` to `rejected` with the ladder's round 2 (m1): this device's own delete of a non-parent row at version 0, with no parent put off, which is now kept and counted in `ownUploadsKept`. Every suite that reads `deferred` is green unmodified; its one reader in the app is the scheduler's `pushDeferredCount`, which no face reads.

**D-8 — what the fix does not touch.** `merge`'s body and its helpers; every repair and both "arriving dead" sets; the echo guard; the drain's order, chunks and holds; the pull stage; the wire; every existing field of both reports; every face.

**D-9 — what recognizing an own upload gives, and why it loses nothing.** It gives exactly the state she would have had if the reply had been heard, and no better. Case 1 fires only when the server's row is, in canonical form, a row this device composed, landed at the one step where its sending could have landed. Everything in the local row that differs from it was written on this device afterwards: her acts, or a repair or a cascade the engine itself made and enqueued. So the server's ROW holds nothing the local row has not already replaced. That argument is about a row, not a family: for a delete, the state "as if the reply had been heard" can be worse than today's (M1), which is why condition 4 keeps a note's, a book's and a tag's own delete out. A digest that fails to match falls to case 2, which is today's behaviour.

**D-10 — the echo check (evidence, no behaviour).** A real round with no lost reply never reaches case 1, so nothing in the gate would show a digest that fails to match on the real server. The engine gains one injected hook, nil by default and then inert (the `applyProfile` pattern): when a CLEAN row arrives at the version the device already holds (the echo of an accepted upload), the engine compares the local row's digest with the arriving row's and hands the hook the table and, on a mismatch, the names of the differing columns, never a value. Nothing is computed when no hook is wired. The harness wires it in every `SyncClient` and fails on a mismatch. The Debug app wires it where the sync session is configured, under `#if DEBUG` at the wiring site only (the hook's type is declared unconditionally in the core), to log one line a round: echoes compared, echoes that differed, and for those the table and column names. The gate's real round then reads "N echoes compared, 0 differed", with N over 0.

#### Review foci (written before any of it was built)

1. **D-9's claim.** Find a state where case 1 fires and something another device wrote, or something this device should have taken from the server's row, is lost, resurrected or left unpushed. In particular: an entry that survives a path where the local row was overwritten by another device's content.
2. **The set's life (D-4).** A path where entries are cleared too early (so a later own upload is taken as news) or are never cleared (D-6 broken): the drain's holds and deferrals, a purge outcome mid-chunk, a stalled download, a round cancelled between the digest write and the call, the fold's pre-pass.
3. **The refused upload's order.** Case 1 running before the two deferrals: is there a refused row for which the deferral's reasoning still needs to hold even though the server's row is this device's own?
4. **D-5.** With an own tombstone left out of the two sets: the orphan repair's two directions, B1 and the Journal keeper's legs. And the reverse: is leaving it IN ever needed?
5. **Skipping the landing.** `writeResolvedRow` runs the inline repairs for an arriving row and feeds `touched` for the post-batch repairs. Case 1 skips both. Name any repair whose occasion is "this row arrived" that a recognized own upload must still trigger.
6. **The digest (D-2).** Any synced column whose value the server can answer in a form the canonical form does not equate (the mirror's column types against the registry), and any two different rows the canonical form equates.
7. **The randomized tag-fold test.** With its set-aside for this class removed, does any weave of its own acts now turn an invariant red under this design, by reading?
8. **Cost.** Anything here that grows with the library and not with one upload call or one download.

#### The cold design read: findings and dispositions (the architect, 2026-12-24)

One Opus reader (xhigh, no framing beyond the foci above) read the first draft of this section at `40368c9fa` against SyncSpec in full and the code. Its file is `notes/plans/vx-1334/design-read-opus.md`, kept verbatim. **0 BLOCKER · 4 MAJOR · 4 MINOR · 3 NIT.** Nothing was built, so no finding has a red run behind it; each names the pin that gives it one, and batch 1 builds those pins. All eight foci were answered. Its clean bill: the set, the write before the call, the echo guard staying first, text, the Journal belts and the drain's holds, the purge roads through one function, the reload, the schema.

| # | Finding | Disposition |
|---|---|---|
| M1 | A put-back that stands can leave another device's words on no surface, and a purge then takes them. The first draft said a put-back after a lost delete "stays put back" with no condition | **ACCEPTED; it changes what the fix does for one case, so it went to her.** Condition 4 (P-1334-1): her own delete against a live local row takes today's road, which is recoverable. The hole as it exists today with the reply heard is VX-1407 (High, minted 2026-12-24). Batch 1 pins the reader's first script twice: the reply heard (expected red today; held as a known issue naming VX-1407) and the reply lost (green under condition 4; it must stay green). E6, D-9 and the notice to her are corrected |
| M2 | An own upload identical to what the device still holds must take today's road; skipping its landing skips the tag fold's "spent" step, and a colour she cleared comes back | **ACCEPTED.** Condition 3. The pin is the reader's script; green today, red under the first draft |
| M3 | Identical content is not proof the row is this device's upload: another device can change a setting or a pin and change it back | **ACCEPTED.** Condition 2. The pin (a setting changed and changed back on another device) joins the standing-rule suite; green today, red under the first draft |
| M4 | No gate runs the comparison against the real server, so the fix could do nothing in production with everything green | **ACCEPTED, as D-10:** an injected hook, not a DEBUG block inside the engine. It adds one wiring line under `App/Variorum/Shared/`, which puts the phone's suites in this effort's gate |
| m1 | D-6 is false for a chunk sent after a purge in the same drain | **ACCEPTED.** D-3 writes only for rows still queued; the "row is gone" branch clears. Pinned |
| m2 | The helper the first draft named does not reach the randomized test or most convergence suites | **ACCEPTED.** D-6: the check lives in the harness's `pull` and `push` |
| m3 | D-5 left out too much; half of it had no use; no pin | **MOOT under P-1334-1** (D-5 withdrawn). The reader's narrowed form and its pin are what returns if she rules the put-back in. Its note on `arrivingDeadIDs` and the sample dedupe stands recorded there |
| m4 | Section 3.5's canon list was short; section 6's STOP rule collided with D-5; four comments become false | **ACCEPTED.** 3.5 extended; the collision is gone with D-5; the comments are named in batch 1's comment pass |
| n1 | D-7's "no existing expectation moves" was untrue of refusals moved ahead of the deferrals | **ACCEPTED.** Under condition 4 none moves; D-7 says so and the builder confirms it |
| n2 | The canonical form needs type marks and a rule for a whole REAL outside `Int64` | **ACCEPTED.** D-2 |
| n3 | The set grows while uploads keep failing | **ACCEPTED.** D-1 names it |
| Focus 7 | The randomized test does not reach text, a clear, or a put-back | **RECORDED.** Its green is not read as covering them; the pins above do |

## 4. Her rulings

Both were put to her by the question tool in this effort's tab on 2026-12-23 at 23:20 MST, each with its context inside the question, and her answers were read by the session on 2026-12-24 at 01:40. She answered by choosing an option; she added no words of her own.

**R-1334-1 — the rule.** Asked: "Sync fix VX-1334: what should a device do when its own earlier upload comes back? (This changes one sync rule for every kind of row. Nothing you see in the app changes.) … Which rule do you want?", with the three probe cases of section 2 in the question. She chose **"Remember what was sent (Recommended)"**. That option read, whole: "Before each upload the device notes a short check value for every row it sends. A row coming back from the server that is identical to one this device sent is its own upload and never replaces your later change. Anything else is handled exactly as today. Fixes new rows, old rows and text (no conflict take against yourself). Needs one small table on each device only: no server change, nothing to deploy. Limit: if ANOTHER device changed the same row in the gap, today's rule still applies. That is VX-1279 and is not fixed here." The options she did not choose: "Go by version numbers" (section 3.2's B, with its corner) and "Talk it through first".

- This rules option A of section 3.2 and the one local-only table it needs.
- It rules nothing for two devices changing one row. That stays VX-1279.

**R-1334-2 — riders.** Offered: VX-969, VX-1121, and "VX-1279, design only". She chose **"None (Recommended)"**. The three tickets stay on the board as they are.

**Shown to her afterwards, as notices that need no answer** (her questions page, 2026-12-24): the competing-edit case of pin i beside the lost-reply case, in an example; and that a put-back after a lost delete stays put back once the fix lands.

**P-1334-1 — asked, not yet ruled (put to her 2026-12-24 at 02:10 MST, in plain chat in this tab and on her questions page).** When she deletes a note, that upload's reply is lost, and she puts the note back before the next sync: does the put-back stand, or does the note go back to the Trash as it does today? Built meanwhile: as today (D-4 condition 4), because that outcome is recoverable and the other is not. Changing it later is one condition and D-5's return. This narrows the notice she was given on 2026-12-24 ("a put-back after a lost delete will stay put back once the fix lands"), and she has been told so.

**P-1334-2 — asked, not yet ruled (put to her 2026-12-24 at 12:00 MST, in plain chat in this tab and on her questions page; the coordinator of the window's efforts asked that it be a question and not a notice, since it trades one loss of her words for another).** She deletes one paragraph, that upload's reply is lost, and she puts it back: should the put-back stand, or should the paragraph go back to the note's tray as today? Put to her with the two losses side by side: held back as today, a redone divide lost its second half (the ladder's round-1 blocker, one device, seen red by the orchestrator); standing, another device's unsent typing in that paragraph can be overwritten (VX-1436; two devices and an exact order; the released app already does it when the reply is heard). Her choices as put: (a) as built, it stands; (b) a paragraph deleted on its own goes back to the tray as today while a piece an undo took back still stands, told apart by the mark a delete leaves on a block (`last_container_id`), by the orchestrator's reading only, not built or reviewed; (c) cure VX-1436's overwrite now, inside `merge`. Recommended to her: (a), with VX-1436 fixed at its root next. Built meanwhile: (a). The merge does not wait on it unless she says so.

**P-1334-3 — put to her, not yet ruled (2026-12-24 at 15:10 MST, on her questions page as one more case under P-1334-1's question, and in this tab).** She deletes a note, the reply is lost, she puts it back and deletes it AGAIN before the next sync: does her second delete stand, or does today's road apply? Built meanwhile: her second delete stands (the ladder's round 3, M1). Put to her with both losses: as built, what another device's copy of the first delete took can be left behind at a later Put back, an empty note in the worst form (VX-1407's hole, which her repair there cures); on today's road, a paragraph she typed between the put-back and the second delete is lost on one device. Recommended to her: as built. Also on her page as a notice: the pattern behind P-1334-1 to P-1334-3 (after a lost reply the app does what it does when the reply is heard; the reply-heard road has three rare two-device holes, VX-1407, VX-1436 and VX-1437, that today's lost-reply road happened to shield) and the recommendation that this fix not go into a release before VX-1407's repair and VX-1436's fix unless she accepts those cases meanwhile. The release is hers.

**R-1334-3 — her ruling on P-1334-4 (2026-12-24 at about 23:31 MST, to the coordinator of the window's efforts, reading this effort's card on her questions page; relayed with her words whole):** "I think that I want to go with the recommendation here too - these are tricky  questions and should probably wait for a more in depth review / the whole sync session. The recommendation looks like it's now b, to wait. I also think that losing a tag is not the end of the world, it's not as bad as the actual text loss class of bug." So: choice (b). The fix merges as built; no rule is added for a tag and no sixth review round runs; the lost tag and the half act stay known failures under VX-1440; what a tag's delete should promise waits for a sync session of her own. Her words of the same evening that bind this effort too: "we won't start any more new work in this wave" (about 22:57), and nothing is built from the sync design review (its ticket is VX-1443). P-1334-1, P-1334-2 and P-1334-3 stay as built and PROVISIONAL, on the recommendations as put.

**P-1334-4 — put to her 2026-12-24 at 17:47 MST, ruled by R-1334-3 above; the entry below is as it stood while open: put in plain chat in this tab and on her questions page, as a question of its own).** She deletes a tag, that upload's reply is lost, and she presses undo: should the undo stand in this fix? As built it does not: the tag's delete wins as today, with no way back for a tag, and her undo's other rows (a lane, a tagging-list entry) are kept, so the act ends in half (the ladder's round 5, M1). Her choices as put: (a) the undo stands, in this fix: `tag` leaves the list, with D-5 in its narrowed form and its pin; the cost is a wearing the other device added in the gap, and one more build and review round beyond the five her standing rule allows, so it needs her word; (b) merge as built, the half act and the lost tag held as known failures under VX-1440, the tag decided later with P-1334-1; (c) make the delete win whole again, as today, for which the orchestrator knows no clean way. Recommended to her at first: (a). **Recommendation changed to (b) on 2026-12-24 at 19:38, and the question reworded on her page:** two facts changed after it was put — she accepted a cold design review of row sync that reads tag deletion and the duplicate-tag fold by name and may say a promise should be revisited, and one side of the delete and put-back argument proposes a larger rule that would cover a tag. A rule added now beside the fold would be added just before that part is judged, and holds the main fix back by a round; under (b) nothing is lost that the released app does not lose today. (a) stays small and is built at her word. Built meanwhile: as it stands (b's state), with the pins held.

**VX-1407 — her word, relayed by the coordinator of the window's efforts (2026-12-24, 02:37).** Of the bug the cold read uncovered: "I agree with this being made high priority and being the next sync slot". So VX-1407 is the next sync effort, on its own, with its own design read; it is not a rider here and R-1334-2 stands. The third choice first put to her under P-1334-1 (build the family-aware repair in this effort) is therefore that effort's: her choice here is whether the put-back stands, or stays as today until that repair exists. Its design reads this branch where it differs from main, and says whether it lifts D-4's condition 4.

**What VX-1407's design says about condition 4 (from that effort's lead after its first cold read, 2026-12-24; its record is `notes/plans/fixes/vx-1407-put-back-keeps-words.md` §3.8 on branch `vx-1407-put-back-keeps-words`).** With its repair built, `isOwnDeleteMeetingAPutBack` can be lifted for a note's own row only, as a table test inside that function and never by removing it: the repair follows a note's deletes, not a book's or a tag's. That lift is built in VX-1407's diff, after its repair, and only at her answer to P-1334-1. Even lifted, a tag, a place in a book or a reference added on the other device in the gap would be lost where today's road returns it; no words would be. **Since the ladder's round 1 this branch asks the condition of a note's, a book's and a tag's own row only** (D-4), so a paragraph's own delete no longer takes today's road; what that costs is VX-1436. Her questions page says so.

**How questions reach her from here on:** in plain chat in this tab and in the effort's file on her questions page, never by the question tool. The dialog held this session for two hours twenty minutes; it read no message and no builder result while it waited.

## 5. Acceptance — one unit, and its evidence

**The unit:** a change made right after an upload whose reply was lost is kept, and both devices end on it.

**The evidence, each of a kind that is not the fix checking itself:**

1. **The failing replays first** (batch 0): the pins of section 9, red on the tree as it stands, each held as a known issue naming this ticket. After the fix the same pins pass as plain expectations, each ending with both devices byte-identical AND on her later change.
2. **The randomized tag-fold test** (`TagPathFoldSoakTests`) with its set-aside for this class removed (the ORACLE's I5 exclusion and its `unacknowledged` ledger), green on the default seeds and on seeds 1 to 1000. That oracle was written before this fix and by another run. *Last run on the final sources by the ladder's fifth reviewer: every invariant green on seeds 1 to 1000, "Test run with 1 test in 1 suite passed after 132.434 seconds."*
3. **The pins that must not move** (section 9, the documenting pins): two devices changing one row; the reload; the server emptied and re-filled. Green before and after.
4. **The whole core package**, then the hosted suites that drive real rounds on the Mac and the phone, at a stage window. *Corrected 2026-12-25 ("THE SECOND LEAD" at the end of this file): the Mac run is the whole Mac target, in front, in four parts, and the phone run is THE WHOLE PHONE TARGET (first written here as ten types; the two phone names below are FILES holding ten types, and the migration reason holds for the phone as for the Mac: "BATCH 9 — the orchestrator's verification"). The reason: the 35 named Mac types fell short of the suites that exercise every changed source file. Sixteen more Mac test files name a changed type or seam (`FirstRoundConfirmTests`, `IAAndTrashShapeTests`, `MCPWillLockRoadRouteTests`, `Phase8ServicesTests`, `Phase9cAuthWiringTests`, `PreDesignLandingsRouteTests`, `SyncLockedRowTests`, `SyncOutOfDateFaceTests`, `SyncProgressRowTests`, `SyncRetryingRowTests`, `SyncStalledRowTests`, `TierAndOnboardingTests`, `TutorialNewRoadChapterTests`, `U2WordsTests`, `WhatsNewWaitsAfterAdoptionTests`, `WordsLedgerCarryRoadTests`), two more on the phone (`MobileProtectionDoorsTests`, `MobileProtectionScreenTests`), and the new local migration runs under every hosted test that opens a library. A gate is widened by its lead; it is never narrowed without a written reason.* **DONE 2026-12-25, once, on `ee18fa4ad`: "THE FOURTH LEAD" at the end of this file has each run's own line.**
5. **One real round on the real server**, on the dev store's test accounts (`Tools/WalkKit/first-run-walk.sh`), reading the Debug app's echo-check line ("N echoes compared, 0 differed", N over 0). Production is at marker 16 since the 1.7 release's server update on 2026-12-24, so it can run; it is turn 3 of this effort's hosted turns (section 6a). **DONE 2026-12-25: "first-run-walk PASSED for 'std' (arm 'both' ...)"; the app's lines total 33 rows compared (setting 3, block 7, container_block 7, variant 7, container 3, commit_point 6), 0 differed on each of the 13 lines ("TURN 3 — the result").**

### 5a. Objections — each with an owner and the retest that settles it; only the one who raised it, or a fresh reader, closes it

| # | Raised by | The objection | Owner | The retest | State |
|---|---|---|---|---|---|
| O-1 | The scope challenge read before the effort started (a reader outside this effort), 2026-12-23 | Two devices that agree can still agree on the older value; and a fix can keep her later change and still overwrite another device's real edit made in the gap | The orchestrator | Lose the reply; change a title and a tag, separately; download-first and upload-first; with and without another device's edit in the gap. Check on BOTH devices: the values, the conflict take or the recovery where text is involved, an empty outbox, and the same after both stores are closed and reopened | CLOSED 2026-12-24 by the ladder's fifth reviewer, a fresh reader who neither raised nor answered it: the retest is `LostReplyAcrossDevicesTests/herLaterChangeStandsUnlessAnotherDeviceChangedTheRow` (16 cells: a title, a tag's colour, a tag put on and taken off, and text; both roads; with and without another device's edit; read at rest and again after both stores are closed and reopened), green in that reader's own run: "I am satisfied it answers the objection as raised." Its first half (two devices agreeing on the older value) is what every lost-reply pin asserts |
| O-2 | The orchestrator, 2026-12-24 | How the real server writes a fractional number back is proven by no in-process test (E15) | The orchestrator | A real-server round that returns such a row. Only canvas positions carry fractions, and Canvas is a Debug-only mode, so no released build writes one | OPEN, and it stays open unless a throwaway server is made: no lost reply can be staged on the real server without one. Shown to her as a notice with the cost |

## 6. Environment traps (binding; every batch brief carries this section verbatim)

- Work ONLY in `~/dev/variorum-vx-1334` on branch `vx-1334-lost-reply-change`. Never switch `~/dev/variorum` off `main`; never commit from it.
- Instance checks use the bracket form so the pattern cannot match itself: `pgrep -fl '[V]ariorum.app/Contents/MacOS'`, and discriminate by PATH (the test host matches mid-run). A real-store instance (`/Applications/Variorum.app`) is never opened, quit or killed. No Release build and no `/Applications` act in this effort.
- Headless `swift build` / `swift test` on the core package never needs the stage; a whole-package run is prefixed `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`. EVERY `xcodebuild test` run, every simulator boot and anything on screen needs a HELD stage claim: the ORCHESTRATOR requests it from the stage coordinator (claim `vx-1334`). An implementer never claims the stage itself; it ends its turn with the hosted runs listed as OWED and the exact `-only-testing` TYPE names. `xcodebuild build-for-testing` compiles without the runner and needs no stage.
- Mac tests from `App/Variorum/`: `xcodebuild -scheme Variorum -destination 'platform=macOS'` with suite-level `-only-testing` (TYPE names, as a zsh ARRAY); confirm the "Test run with N tests" line; "Executed 0" is no verdict; "Restarting after unexpected exit" means a missing verdict. Never add a custom build configuration. zsh `pipestatus`.
- Swift Testing's "Test run with N tests" counts skipped tests: read the `skipped` lines before claiming a gated suite ran.
- **Every build and test starts with `nice -n 10`:** `nice -n 10 swift build -j 4`, `nice -n 10 swift test -j 4 …`. Never `taskpolicy -b`: it confines a build to the slow cores for its whole life and cannot be lifted afterwards (measured on this effort's own app build: `taskpolicy -B -p` exits 0 and the priority stays in the background band). One at a time for this effort, builder and orchestrator together. **Before starting any build or test, count the machine's:** `pgrep -f 'usr/bin/(xcodebuild build|swift-build|swift-test)' | wc -l`; at 3 or more, wait and look again every few minutes. The randomized test's 1,000 seeds run in stretches of at most 30 minutes, with the count read before each. A builder's own checks go by filter wherever a filter is enough; its whole-package core run is allowed at a batch's END only, at `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8` and `nice -n 10` (width 24 pushed the machine's load to 166 beside two other builds). Only the run the merge gate quotes keeps width 24, and the stage coordinator places that one. A pause called by the stage coordinator ends or stops every run by its own pid. An implementer and a reviewer run NO `xcodebuild` of any kind (other sessions and the release hold that road tonight): list `build-for-testing` and every hosted suite as OWED to the orchestrator.
- **Never build the Mac app in Release.** A plain Release build registers a copy under the author's real bundle id. The stage coordinator places the one safe Release compile at the merge request.
- **Nothing that raises a system prompt on the shared screen:** no debugger (`lldb` among them) and no tool that makes macOS ask for a password or a permission. If such a prompt appears, nobody types a password: stop and report it in your final message at once.
- **After every behavioural revert is restored, the next run goes WITHOUT `--skip-build`,** and its line is the one the record quotes for the committed code. A restore changes the sources and not the built test binary: a `--skip-build` run after it tests the reverted code (it happened here at the ladder's round 4).
- A build is stopped only by the PID your own command started. Never `pkill` or `killall` by pattern.
- The resiliency protocol binds (`notes/SessionResiliencyProtocol.md`): commit per coherent piece and push after every commit (the pre-push guard runs; a refusal is fixed in the commits, never bypassed); the batch record's LIVE STATUS written at the START and flipped in the same commit as each piece; unverified claims marked PENDING; synchronous foreground waits only (poll a log with a `grep -q … && break; sleep 5` loop; never end a turn waiting on a background run); never spawn subagents except ONE Sonnet at a time for external facts, read-only; commit before any behavioural revert, announce the revert in the record first, restore with `git restore --staged --worktree <file>` and verify by `git diff`.
- Other sessions share this machine and other worktrees share this repository: stage and commit by explicit path only, never `git add -A` or `git commit -a`.
- Commits: no attribution trailer of any kind. The repo is PUBLIC: every commit message and note is public copy; placeholder vocabulary for identifiers.
- **The server is UNTOUCHED.** No PAT use, no Supabase act, no deploy, no production read. The integration suite (`SupabaseIntegrationTests`) stays env-gated and is not run.
- The dev store (`io.lduarte.Variorum.debug`) is the only store any walk or hosted test touches. The `mcp__variorum__*` tools reach her REAL app and are never called.
- A fix needs a self-traced concrete mechanism; every bug-class fix lands with a red-on-old pin verified by behavioural revert; a pin green on both sides exposes the finding as hollow: record it, do not fix it. Ambiguity that does not gate the core: build the most spec-defensible option, mark it PROVISIONAL (ids `P-1334-B<n>-<k>`) with the alternatives beside it. Ambiguity that gates the core: STOP and report.
- Comments in code follow CLAUDE.md's comment rule (what is true now and why, at most one pointer; no dates, no her-words, no round ids, no tombstones). Test ORACLE explanations are always kept.
- Out of this effort's hands, STOP if reached: custody or keychain code; an editor-seam file; anything under `Server/`; any §7 repair's rule or rank; a merge rule for two devices changing one row (VX-1279); any face or wording the app shows.

### 6a. The hosted turns — the orchestrator's procedure (the stage coordinator's rules for this branch, as corrected 2026-12-24)

This branch carries local migration `v1_41`, and an app without it refuses a library written with it. So this branch's app never opens the shared dev library. What that means for each turn:

- **Turn 1, the Mac suites: the shared slot is NOT moved.** A test runner's host is inert (`AppBootstrap`'s `hostingTests`: no road, no store, no session, no services), so it makes no library, opens none and runs no migration. None of the turn's 35 types names the real store's folder. The stage coordinator makes the md5 list and a copy of the database and key files before its GO and compares after the release; a difference is a finding about this build. An empty slot would not work under a test host in any case: a fresh library's birth writes its key to the keychain, and a test process refuses that for a real scope.
- **Turn 3, the real round: the slot goes aside WHOLE, by ONE rename,** never by moving its files (`Tools/WalkKit/README.md`, the step-0 traps), because the first-run walk launches the app plainly and its guard wants the slot empty. At zero instances before: an md5 of every file, the inode, an export of the Debug prefs. Afterwards, at zero instances: the walk's own library moved OUT to this effort's scratch folder before the rename back, the original renamed back, every md5 and the inode compared, the prefs compared key by key. The release line says "dev slot returned, N files equal". If one differs: stop and tell the stage coordinator before anyone launches. The real container holds a relic of the same name: never touch it. (`cp -Rc` on that folder fails with "Operation not permitted"; nothing here copies it.)
- **Turn 2, the phone suites:** a simulator of this effort's own, addressed by id; the simulator's intelligence daemon disabled, five minutes' settle; no shared library is touched.

Each request names its suites by TYPE and their exact count. A built Mac app of this branch is never started plainly outside turn 3. At the merge, main's Debug app upgrades the shared dev store for everyone: the stage coordinator settles the other open branches first, and is told early when the merge request is near.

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

| # | Item | Status |
|---|---|---|
| 0a | Preflight; the worktree and branch; the in-flight row (on `main` inside `e5661b292`, carried by another effort's kickoff commit made in the same minute); the announce to the stage coordinator; the `Sync/` slot's grant; the ticket In Progress | DONE |
| 0b | The trace and the probe (section 2) | DONE |
| 0c | The design memo (section 3) and this record | DONE (this commit) |
| 0d | The call and the riders put to her | DONE — R-1334-1 (remember what was sent), R-1334-2 (no riders); section 4 |
| 0e | The build design (section 3.6) and its cold read | DONE — 0 BLOCKER · 4 MAJOR · 4 MINOR · 3 NIT, every one dispositioned in 3.6; the design amended in place; VX-1407 minted; P-1334-1 asked of her |
| 1 | Batch 0 — the failing replays (pins only; no production line) | DONE — BATCH 0 RECORD in section 9: 120 new red assertions held, the put-back confirmed, the pins that must not move green |
| 2 | Batch 1 — the fix, to her ruling | DONE (`24dcd3ee4`), verified by the orchestrator under BATCH 1's record. The builder's lines: the whole core "Test run with 4860 tests in 681 suites passed after 289.887 seconds with 57 known issues." (the put-back pin's 48 for P-1334-1, pin 7c's 2 for VX-1407, the Castle pair's 5, VX-1187's 2); the randomized test green on its default seeds with 131 and on 1 to 1000 with its set-aside removed; all eight reverts red where due |
| 3 | The review ladder | CLOSED AT ITS CAP OF FIVE, and it stays closed: R-1334-3 rules that no tag rule is added, so no sixth round runs. Rounds 1 to 5 are fixed or held (batches 2 to 6); batch 7 is one Debug-only log line, read line by line by the orchestrator |
| 4 | The hosted suites at a stage window; the gate | **TURN 3, THE REAL ROUND: DONE, 2026-12-24 23:56 to 2026-12-25 0:02, PASSED** ("TURN 3 — the result" below): the first-run walk passed both arms on this branch's app, and 33 of this device's own rows came back from the real server and compared equal, `container`, `block`, `variant`, `container_block` and `commit_point` among them, 0 differed on every line. **Main merged in at `178c0cd14` (2026-12-25).** **The final comment pass: DONE AS NARROWED (2026-12-25; "BATCH 9 — the orchestrator's verification").** **THE MERGE GATE: DONE 2026-12-25, once, on `ee18fa4ad`** ("THE FOURTH LEAD" at the end of this file): the whole core run, the whole phone target, the whole Mac target in front in four parts with part 2 run again after its app lost the front, and the normal-host pass |
| 5 | The real round on the test accounts | DONE 2026-12-25, PASSED: row 4 and "TURN 3 — the result" |
| 6 | Closeout (canon lines as ruled, the record's first section, the handoff, the PR queued with the stage coordinator) | DONE 2026-12-25 ("CLOSEOUT, piece 1", "CLOSEOUT, piece 2", "THE FOURTH LEAD"): the contract lines, the comment pass as narrowed, the board acts, the shared ledgers, the author handoff, PR #94 opened; the merge follows the product read and the stage coordinator's go |

**Riders offered at kickoff** (open Castle & sync tickets near this code; hers to add): VX-969 (three apply-time repairs still rank by each device's own server sequence; the measure to move them to is already ratified), VX-1121 (a device's own pushed rows come back in its next download and cost a second download call), VX-1279 (two devices changing different details of one row; needs a design of its own). **She added none (R-1334-2).**

**Verified by the orchestrator, not trusted (2026-12-24):** batch 0's eight commits `aee855c32`…`eb3ad8e75` are on the branch and pushed, the tree clean; its record read whole; `Sources/` untouched (`git diff --stat 7b8fe2e50 eb3ad8e75 -- Sources` is empty); the files re-run alone under `taskpolicy -b` — the result line is under BATCH 0's verification below. `main` (the 1.7 notes, no compiled code) merged in at `3538ced94`.

## 9. Batch briefs and records

### BATCH 0 — the failing replays (a fresh `opus-implementer`)

**Why this batch exists.** Her done-means for this effort is "the failing replay first". Section 2's probe showed the loss on five roads; this batch makes each a pin in the repo, red on the tree as it stands, before anything is fixed. **No production line changes in this batch.** It does not depend on her ruling.

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/sync-postmortem-fragments.md` · `notes/SessionResiliencyProtocol.md` · this file's sections 2, 3, 5 and 6. Code: `Sync/SyncEngine.swift` (the push's reject branch, the pull's row loop and its echo guard, `recordAccepted`, `resyncReinitialize`), `Sync/Merge.swift`, `Sync/SyncSchema.swift` (`SyncRow`, `SyncValue` and its Codable), `Sync/PullStage.swift` (how staged rows are coded), `Sync/SupabaseTransport.swift` (how the real wire decodes a pushed outcome and a pulled row). Tests: `LostReplyChangeTests.swift`, `FaultInjectionSyncTests.swift`, `Support/FaultInjectingTransport.swift`, `Support/SyncTestHarness.swift`, `Support/ProductionRound.swift`, and `TagPathFoldSoakTests.swift`'s ORACLE doc (I5's exclusion and the `unacknowledged` ledger).

**Deliverables, each its own commit, pushed; open `#### BATCH 0 RECORD` under this brief FIRST with a LIVE STATUS table.**

1. **A wire-shaped road for the pins (test support only).** In production a refused upload's current row and every downloaded row have passed through JSON: a whole-valued REAL comes back as an integer (`SyncValue`'s decoder tries `Int64` first), and the note's row carries one (`churn_accumulator`). The fake server hands back its in-memory rows on the reject road. First READ and RECORD what the real transport does to a row in each direction (`SupabaseTransport`'s encode and decode; the server answers `to_jsonb(row)`), and what the pull stage does. Then give the pins a transport wrapper under `Tests/VariorumCoreTests/Support/` that passes pushed outcomes' current rows and pulled windows through the same JSON coding the real transport applies, composed with `FaultInjectingTransport`. Show with one small test that a whole-valued REAL reaches the engine as an integer through it on BOTH roads. If the fake already does this on some road, say so and cover only the gap.
2. **The red pins**, in `LostReplyChangeTests.swift` (the two existing tests stay as they are), every one on the wire-shaped road, every one asserting positive activity first (the upload landed: the server's version rose; the device never heard: its local version did not), then the state after the next round half, then `productionQuiescence` + `convergedByteIdentical` + BOTH devices on her later change. Read values outside the `withKnownIssue` closure, as the file does. Each red assertion is held as a known issue naming VX-1334.
   - a. A note synced long ago: a retitle uploads, its reply is lost, a second retitle; the next DOWNLOAD (probe P1).
   - b. The same; the next UPLOAD runs first (probe P2).
   - c. She types in a synced note, that upload's reply is lost, she retitles the note; both roads (probe P5). Arrange the typing so the note's `churn_accumulator` is a whole number at the lost upload, and say in the test why.
   - d. Text: she types, the reply is lost, she types on; both roads. Her newer text is the take's text on both devices and NO conflict take exists on either (probes P3, P4).
   - e. One whole production round (`productionRound`, the scheduler's order) after the lost reply, for one metadata case and the text case.
   - f. Two uploads' replies lost in a row, a change after each; then the round.
   - g. An upload that dies mid-chunk (`armFailNextPush(afterRows:)`): a row that landed keeps her later change; a row that did not land uploads again.
   - h. A lock: she locks a take right after a lost upload that carried that take (a second kind of metadata on a third table).
3. **One CONFIRM pin** (red confirms, green means record-only and the pin is kept as a plain expectation): she deletes a note, that upload lands and its reply is lost, she puts the note back before the next sync. Asked: the note is live on both devices at the end. Record what the tree shows, for the note's row and for its blocks, takes and placements.
4. **The pins that must NOT move** (plain expectations, green now; they hold what the fix may not change). A red one here is a finding: STOP and report it.
   - i. Another device changed the same row in the gap (A pulls B's landed row, changes a different detail, pushes; B changes its own detail; B's next round): today's outcome, whatever it is, written as the expectation, with a comment naming VX-1279 as the ticket that changes it.
   - j. The reload: device B holds older details of rows that device A has since changed and pushed; B runs `resyncReinitialize`; after quiescence both devices hold A's rows.
   - k. The server emptied and re-filled: both devices reinitialized against an emptied fake server (find how the existing wipe-and-repush tests model it), A drains first, B holds an older detail of one row: after quiescence both devices hold A's detail.
   - l. Point at, do not duplicate: `FaultInjectionSyncTests`' lost reply with no later change (empty outbox, no conflict take).
5. **Runs.** The file alone: the result line, and for each test what is red and what is held. Then the whole core package (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 swift test --skip PurgeSweepTeardownTests`, then that suite alone — the earlier closes' shape): counts and every known issue by test name. Expected before this batch, by the last close on `main`: the Castle pair's 5, this ticket's 8, VX-1187's 2.

**Out of scope, STOP if reached:** any production line; any change to `TagPathFoldSoakTests`; the fix; a new migration; anything in section 6's last bullet.

**If a pin you expect red is green,** do not bend the test until it fails: record the script, the values and your trace of why, and report it. That is information about the mechanism.

**The record:** LIVE STATUS first; for each pin its script in one line, what the tree shows and how it is held; deliverable 1's findings about the wire; the CONFIRM pin's verdict; the two result lines; anything found outside. Your final message is a short summary pointing at the record. **The environment traps: this file's section 6, binding verbatim.**

#### BATCH 0 RECORD

**BATCH 0 IS CLOSED (2026-12-23). Not done: no teeth run for the pins that must not move (it would need a changed production line; deliverable 4 says what stands in for it), and nothing on a real server.** No production line changed. No hosted run is owed by this batch: it is core tests and test support only.

##### LIVE STATUS

| # | Piece | Status |
|---|---|---|
| R | Required reading | DONE |
| 1 | The wire-shaped road (what the real transport and the pull stage do to a row, read and recorded; the wrapper; its own small test) | DONE (this commit): `Support/WireShapedTransport.swift`, `WireShapedTransportTests` 2 of 2 green |
| 2a | A note synced long ago, two retitles, the download road | DONE (the red-pins commit): RED, held — `aSecondTitleOnALongSyncedNoteSurvivesTheNextSync`, `.download` |
| 2b | The same, the upload road | DONE (the red-pins commit): RED, held — the same test, `.upload` |
| 2c | Typing, then a retitle; both roads | DONE (the red-pins commit): RED, held — `aTitleSetAfterTypingInALongSyncedNoteSurvivesTheNextSync`, both halves |
| 2d | Text; both roads | DONE (the red-pins commit): RED, held — `wordsTypedOnInALongSyncedTakeSurviveTheNextSync`, both halves |
| 2e | One whole production round; a metadata case and the text case | DONE (the red-pins commit): RED, held — the 2a and 2d tests, `.round` and `.roundInsideTheHiddenWindow` |
| 2f | Two replies lost in a row, a change after each | DONE (the red-pins commit; tightened in this commit so each note's server copy is a different sending): RED, held — `changesMadeAfterTwoLostRepliesInARowSurviveTheNextRound` |
| 2g | An upload that dies mid-chunk | DONE (the red-pins commit): RED, held — `afterAHalfLandedUploadTheLandedRowKeepsHerChangeAndTheOtherUploadsAgain` |
| 2h | A lock after a lost upload | DONE (the red-pins commit): RED, held — `aLockPutOnATakeWhoseUploadReplyWasLostSurvivesTheNextSync`, both halves |
| 3 | CONFIRM: a delete whose reply was lost, then a put-back | DONE (the confirm-pin commit): RED, confirmed and held — `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack`, all four roads |
| 4i | Two devices, one row (must not move) | DONE (the standing-rules commit): green — `LostReplyStandingRuleTests/anotherDevicesChangeInTheGapStillWinsTheRowWhole` |
| 4j | The reload (must not move) | DONE: green — `aReloadingDeviceTakesTheOtherDevicesNewerRows` |
| 4k | The server emptied and re-filled (must not move) | DONE: green — `afterTheServerIsEmptiedTheDeviceThatRefillsItFirstStands` |
| 4l | The pointer to the existing pin | DONE: the suite's doc comment names both `FaultInjectionSyncTests` pins |
| 5 | The runs: the file alone; the whole core package | DONE: both green; the result lines are under Deliverable 5 |

##### Deliverable 1 — what the wire does to a row (read in the code; the last line of each is what the fix's comparison meets)

- **Out.** The engine seals the encrypted columns (`SyncPayloadCrypto.encryptForWire`; a fresh nonce each time, so the same words sealed twice are different bytes on the wire), then `SupabaseTransport.push` writes each row as a `PushItem`: `columns` is bare JSON scalars, `sync_version` rides as `base_version`. Foundation's encoder writes a whole-valued REAL without its fraction: `.real(5)` leaves as `5`, `.real(-0.0)` as `-0`.
- **At the server.** `jsonb_populate_record` types the row, and both answers are `to_jsonb(t)` less `sync_version`, `server_seq`, `server_written_at` (and `owner_id` on the tables whose client row has none): `13_phase13i_wings.sql` for the push, `maintenance/vx495-pull-keyset.sql` for the pull. Three columns in the whole mirror are not text or whole numbers: `container.churn_accumulator`, `canvas_layout.x`, `canvas_layout.y` (`double precision`). A column by column read of the numbered SQL chain against the registry (a throwaway script) found every table's column set equal, so an answered row carries exactly the keys the device sent.
- **Back, both roads.** `PushResult.current` and `[PulledItem]` decode through `SyncValue`, which tries `Int64` first: `5` arrives as `.integer(5)`, `-0` as `.integer(0)`, a fraction as `.real`. The rows are opened after that (`decryptFromWire`).
- **The pull stage** (`PullStage.encode`, `rows`) passes every downloaded row through JSON once more, with the same `SyncValue` coding, before the apply reads it. So on the download road a whole REAL is an integer at the apply whatever the transport did.
- **On the device** the column's REAL affinity turns the integer back into a REAL on write, so the same row reads `.real(5)` locally and `.integer(5)` from the server: `local.columns == server.columns` is false for EVERY note's row, always (`churn_accumulator` is there at 0 too), and for every canvas position that is whole. Churn is a sum of whole character counts, so in practice it is always whole. The comparison by value is needed for the first case, not only for the typing one.
- **The fake server already does this on both roads.** `FakeSyncServer.push` stores `normalized(accepted)`, the row through JSON with the same `SyncValue` coding, and both the refused row and the pulled window are that stored row. The brief's premise (the reject road hands back in-memory rows) holds for the object but not for the numbers. The gap the wrapper covers is therefore narrow: the pins rest on the real transport's own wire types (`PushItem`, `PushResult`, `PulledItem`) and not on that detail of the fake. `WireShapedTransportTests` shows both: the wrapper alone, over a transport that hands rows back untouched; and the fake alone.
- **Not covered by any in-process test:** Postgres' own text for a `double precision` value. It prints the shortest digits that read back to the same number, so the value should hold; the real round of section 5 is the evidence (E15).

##### Deliverables 2 and 3 — the red pins

All in `Tests/VariorumCoreTests/LostReplyChangeTests.swift`, suite `LostReplyChangeTests`, on the wire-shaped road, B being the device that loses the reply. Each lost upload asserts first that the server's version of the row rose, that B's did not, and that the row is still queued (`LostReplyWorld.upload`); each next sync asserts that it met the row by the road it names (`LostReplyWorld.sync`). Then every pin settles (`productionQuiescence`, `convergedByteIdentical`, both green everywhere) and reads both devices. The two devices agree in every case; they agree on the older change.

Four roads (`NextSync`): the download alone, the upload alone, the scheduler's round, and the scheduler's round inside the two seconds in which a download does not serve a new row (the fake server's horizon). The last one is how the upload road happens in production: the round's download brings nothing and its upload is refused.

| Pin | Script | What the tree shows (every road run) | Held |
|---|---|---|---|
| a, b, e | A synced note is retitled "first", the reply is lost, retitled "second"; all four roads | B reads "first" after its next sync, nothing queued, the server not holding "second"; both devices end on "first" | 16 |
| c | Typing (+5 characters) queues the note's row, the reply is lost, the note is retitled "final"; download, upload | Both end on "draft". The typed words stand and no conflict take is minted (plain). `churn_accumulator` reads `.real(5)` on B and `.integer(5)` from the server (plain) | 8 |
| d, e | "One. Two." uploads, the reply is lost, she types on to "One. Two. Three."; all four roads | The take goes back to "One. Two." on both devices, and each holds one conflict take | 28 |
| f | Two uploads in a row go unanswered, a change after each; the round. Note one: the first lands and the second is refused. Note two: the first never reaches it and the second lands | Note one ends on "one, first", note two on "two, second"; both should be on the third title | 8 |
| g | Two retitled notes; the upload dies after one row; the landed one is retitled again; the round | The landed note ends on its first title. The other uploads again and reaches both devices (plain) | 4 |
| h | Typing in a take, the reply is lost, the take is locked; download, upload | Unlocked on both. The words stand, no conflict take (plain) | 8 |
| 3, CONFIRM | A note is deleted, the reply is lost, the note is put back; all four roads | **CONFIRMED, red.** The delete wins: the note's row, its block, its take and its placement are each back on the delete's stamp after B's next sync, and on both devices at the end. The note is in the Trash; its words are intact there and can be put back again | 48 |

**How they are held.** One assertion to one known issue (`held`), the value read before the issue opens. 120 new, with the two older tests' 8 that makes **128 known issues for this ticket, where the last closes counted 8**. When a road is mended, or part of one, the run fails with "Known issue was not recorded" at the exact line.

**The control (thrown away, never committed).** The same scripts with every reply arriving: all 120 held assertions of the new pins reported "Known issue was not recorded", both devices settled byte-identical, and the only plain expectation that failed was pin f's reading of what the server holds after a refusal, which cannot happen when the replies arrive. So each expectation can be met, and each red comes from the lost reply alone.

##### Deliverable 4 — the pins that must not move

Suite `LostReplyStandingRuleTests`, same file, all plain, all green on the tree as it stands. None is red, so there is nothing to stop for.

| Pin | Script | Today's outcome, written as the expectation |
|---|---|---|
| i | B's retitle "first" lands unheard; A downloads it, dates the note, uploads; B retitles "second"; B's round | The server's row wins whole: "first", with A's date, on both; B's "second" is dropped with nothing left queued. The comment names VX-1279 |
| j | B's retitle and take label land unheard; A downloads, changes both, uploads; B runs `resyncReinitialize` | A's title and label on both, no conflict take |
| k | A holds a newer title; the server is wiped and both devices reinitialize (the existing wipe tests' shape); A uploads first, so the row is at the server's version 1 while B's older one is at 0; B's round | A's title on both |
| l | Pointer only, in the suite's doc comment | `FaultInjectionSyncTests`' two pins for a lost reply with no later change |

Their teeth are by reading, not by a run, since a run would need a changed production line: k's versions (0 against 1) are exactly a new row's lost first upload, so option B's rule by version numbers would keep B's older title and turn it red. Batch 1's reverts can show it.

##### What the pins say about the fix (facts for batch 1; no decision taken here)

1. **One check value per row is not enough.** Pin f shows both halves. After a lost reply the row's base is stale, so every later upload of that row is refused until B learns the version; the server then holds an EARLIER sending than B's last. And when the first upload never arrived, it holds the last. The device cannot tell which, so what it wrote down has to survive a second upload of the same row, until the row's version is learned. Section 3.2's text ("for every row in the call, a short check value") does not say this, and E7 depends on it.
2. **Every note's row needs the comparison by value**, not only one she typed in: `churn_accumulator` is a REAL at 0 as well. A comparison of raw `SyncValue`s would pass the text and lock pins and fail every note pin.
3. **A put-back of a row B never heard was accepted meets an earlier guard.** `push` defers a refused row whose current state is a tombstone while the local row is live at version 0, before any merge. By reading, that is safe (the row stays queued and the next download meets it), but the own-row question then has to be answered on the download. Not pinned: the confirm pin's note was synced before, so its version is not 0.
4. **The two standing "only this column differs" checks** (`textIsTheOnlyDivergence`, `colourIsTheOnlyDivergence`) compare raw values across the wire too. Neither `variant` nor `tag` has a REAL column, so neither is affected.
5. **A candidate for batch 1's standing pins,** not built because the brief did not name it: pin i's shape with text (A types over B's landed words, B types on), where today's outcome is a real two-device conflict take that must keep being minted.

##### Deliverable 5 — the runs

- **The files alone** (`swift test --filter "LostReply|WireShaped"`): `Test run with 14 tests in 3 suites passed after 0.484 seconds with 128 known issues.`
- **The whole core package, first run** (at `a27354510`, before pin f was tightened; width 24, `--skip PurgeSweepTeardownTests`): `Test run with 4822 tests in 676 suites passed after 513.703 seconds with 135 known issues.` No issue outside the known ones: this ticket's 128, the Castle pair's 5 (`theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` 4, `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` 1), VX-1187's 2 (`twoDevicesPrinceSeedsMeetingAtSignIn`). The count includes gated suites that were skipped (the measurement probes, and `basicOfflineEditsConvergeOverTheRealServer`, which needs a real server and was not run).
- **`PurgeSweepTeardownTests` alone:** `Test run with 4 tests in 1 suite passed after 3.727 seconds.`
- **The whole core package, final run** (at `41985ee70`, the same command): `Test run with 4822 tests in 676 suites passed after 171.410 seconds with 135 known issues.` The same three sets: 128, 5 and 2; no other issue.

##### Found outside the batch

Nothing that needs a ticket. The one correction is to this file's own text: the brief said the fake server hands back in-memory rows on the reject road; it does, but it stores them already passed through JSON (deliverable 1).

#### BATCH 0 — the orchestrator's verification (2026-12-24)

The record is accepted. Checked, not trusted: the eight commits `aee855c32`…`eb3ad8e75`, the tree clean; no `Sources/` line changed; the record read whole. The files re-run alone by the orchestrator at `3538ced94` (`taskpolicy -b swift test -j 4 --filter "LostReply|WireShaped"`): "Test run with 14 tests in 3 suites passed after 3.316 seconds with 128 known issues." — the builder's own line, to the count.

**Rulings on what the batch reported:**

- Fact 1 (one check value per row is not enough): ACCEPTED. Section 3.6 D-1 is the corrected text: a set per row.
- Fact 2 (every note's row needs numbers by value): ACCEPTED, D-2.
- Fact 3 (the deferral that runs first on a refused upload): RULED in D-4. The own-upload check runs before it; batch 1 pins the shape the confirm pin could not reach (a row whose FIRST upload is its delete).
- Fact 5 (pin i's shape with text): ACCEPTED for batch 1's standing pins. It is also part of objection O-1's retest.
- The brief's wrong premise about the fake server's reject road: noted; the wrapper stays, for the reason the record gives.
- Not done, the teeth of the pins that must not move: batch 1 shows them by a revert (option B's version rule turns pin k red).

### BATCH 1 — the fix (a fresh `opus-implementer`)

**What it builds.** Section 3.6 as it stands (amended after its cold read), to her ruling R-1334-1, with condition 4 as PROVISIONAL P-1334-1. Nothing in 3.6 is the builder's to decide: where 3.6 and the code disagree, or a half cannot be built as written, **end your turn with a proposal before building that half** (the implementer proposes, the architect rules).

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/sync-postmortem-fragments.md` · `notes/SessionResiliencyProtocol.md` · this file's sections 2 to 6 (3.6 above all, with its dispositions table), the BATCH 0 RECORD and its verification · `notes/plans/vx-1334/design-read-opus.md` (whole: each accepted finding names its pin). Code: `Sync/SyncEngine.swift`, `Sync/Merge.swift`, `Sync/Repairs.swift` (`writeResolvedRow`, `noteApplied`), `Sync/TagFold.swift` (`settleClassColour`, `settleBatchTags`), `Sync/PullStage.swift`, `Sync/PurgeFamily.swift` and the janitor paths that call it, `Sync/SyncSchema.swift` (`localOnlyTables`, `SyncRow`, `SyncValue`), `Sync/ApplyProfile.swift` (the injected-hook pattern), `Persistence/Migrations.swift` (v1_32's shape), `Persistence/SyncPullStageSchema.swift`, `Persistence/LocalMachineryRecreation.swift`, `Persistence/StorePlaintextExport.swift`, and where the app configures its sync session under `App/Variorum/Shared/`. Tests: `LostReplyChangeTests.swift`, `FaultInjectionSyncTests.swift`, `TagPathFoldSoakTests.swift` (whole), `TagFoldWriteSideTests.swift` (the colour pins), `SyncConvergenceTests.writingIntoAConcurrentlyDeletedPostConvergesAndStaysRestorable`, `Support/`, the completeness-walk tests and the export tests.

**Deliverables, each its own commit, pushed; open `#### BATCH 1 RECORD` under this brief FIRST with a LIVE STATUS table.**

1. **The schema commit, alone, before any code that uses it (D-1):** the schema type, migration `v1_41_sync_sent`, `SyncSchema.localOnlyTables`, `LocalMachineryRecreation`'s map, and whatever the completeness walk, the plaintext export and their pins need. Tests: the migration lands on a store that holds rows; the walk; the export drops the table.
2. **The digest (D-2),** pure, with its unit tests: a whole REAL equals the integer; -0 equals 0; a fraction does not equal its floor; a whole REAL outside `Int64`; NULL equals missing; column order does not matter; text `5` is not the number 5; names and values that must not run together ("ab" then "c" against "a" then "bc"); and, table-driven over `SyncSchema.tables` so a future column joins by itself, a row of EVERY synced table carrying each column non-NULL digests the same as fetched and after `WireShapedTransport`'s coding.
3. **Written before the call (D-3),** with its pins: an upload that throws leaves the digests in place; an on-disk store closed and reopened still holds them; the cold read's m1 script (a two-chunk upload at a small batch size, a family purged between the pre-pass and the upload, the second chunk's reply lost) ends with the table empty.
4. **The one function with its four conditions, its two call sites, the clears, the invariant in the harness and the counters (D-4, D-6, D-7).** D-5 is withdrawn: neither "arriving dead" set changes and no repair is touched.
5. **The echo check (D-10):** the injected hook on the engine (nil is inert and computes nothing); the harness wires it in every `SyncClient` and fails on a mismatch; the Debug app's one wiring line under `#if DEBUG`, logging counts and, for a mismatch, the table and column names only. **If any existing suite shows a differing echo, STOP and report it** with the table and the columns: either D-2 has a hole or two stores differ at one version.
6. **The pins flip.** Every known issue naming VX-1334 in `LostReplyChangeTests` becomes a plain expectation and the file's comments are corrected in place (they describe the loss as standing) — **except the put-back pin** (`aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack`): under condition 4 it stays as today, so it stays held, and its doc says that P-1334-1 decides it. The three standing pins stay green and untouched.
7. **New pins,** all on the wire-shaped road, each asserting positive activity through the new counter where case 1 is expected to fire:
   - a. **M2's script** (a fold's survivor and retired copy uploaded together, the reply lost, only that device's rounds, then she clears the survivor's colour): the retired copy's colour is spent and her clearing stands.
   - b. **M3's script,** in the standing-rule suite: a setting changed here (the reply lost), changed and changed back on the other device, changed again here: the other device's value stands on both. And the same for a pin put on and taken off a book's note.
   - c. **M1's first script, twice,** in the standing-rule suite: a paragraph typed on A while B deletes the note and then puts it back. Asked each time: the paragraph can still be reached (live in the note, a row of its own in the Trash, or dead together with the note). With the delete's reply HEARD: record what the tree shows; if red, hold it as a known issue naming **VX-1407**. With the reply LOST: green under condition 4, and it must stay green.
   - d. A row whose FIRST upload is its delete (made and deleted before any sync), the reply lost, the thing put back; download-first and upload-first: today's outcome (the delete wins, the family whole in the Trash), as a standing pin.
   - e. **Objection O-1's retest, as one table-driven test:** {a note's title · a tag's colour · a tag put on a note and then taken off} × {download-first · upload-first} × {no other device · another device changes the same row in the gap}. In every cell read BOTH devices after quiescence: the values; an empty outbox and an empty `sync_sent`; then close and reopen both stores (on-disk: `SyncClient(storeURL:)`) and read the values again. Cells without another device end on her later change. Cells with one end on today's outcome, written as the expectation, with VX-1279 named.
   - f. Text with another device's edit in the gap: the real two-device conflict take is still minted, and both texts exist on both devices.
   - g. She changes the row, the reply is lost, the store is closed before the next sync; reopen, change again, a round: her later change stands on both devices (E11).
   - h. A copy of the library taken between the lost reply and the next sync, opened as another device (the restore matrix's harness): record what the original and the copy end on. PROVISIONAL if the outcome is not obvious: say what you found.
8. **The randomized test.** Remove the set-aside for this class from `TagPathFoldSoakTests` (the `unacknowledged` ledger and I5's exclusion; the ORACLE doc rewritten in place to say what I5 asks now), and name D-6's invariant in its judgement. Run the default seeds, then `TAG_FOLD_SOAK_SEEDS=1-1000`: every invariant green. Record both result lines and coverage lines. A red seed is traced; if the design is at fault, STOP and report the seed and its script.
9. **Red-on-old, by behavioural revert,** each announced in the record first, from a committed state, restored with `git restore` and checked by `git diff`: (i) case 1 switched off: the lost-reply pins go red (give the count); (ii) the digest comparing raw values: the note pins red, the text pins green; (iii) one value per row in place of the set: the two-lost-replies pin red; (iv) the ticket's version rule in place of the digest: the emptied-server standing pin red; (v) condition 2 dropped: pin 7b red; (vi) condition 3 dropped: pin 7a red; (vii) condition 4 dropped: pin 7c's lost-reply half red.
10. **Every existing suite stays green UNMODIFIED.** A test outside this batch's own files that has to change is a finding: list it with the reason before changing it.
11. **Runs.** Filtered suites as you go. At the END, one whole core run (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24 taskpolicy -b swift test --skip PurgeSweepTeardownTests`, then that suite alone): counts and every known issue by test name. Expected: the Castle pair's 5, VX-1187's 2, the put-back pin's (naming VX-1334 until P-1334-1 is ruled) and whatever pin 7c holds for VX-1407.
12. **The final comment pass** over every file touched (CLAUDE.md's comment rule), the sentences this fix falsifies corrected in place: `Merge.swift`'s header table; the echo guard's comment in the download loop; in `push`, the doc ("rejected rows merge per SyncSpec §6") and the reject branch's "a lost-ack echo's current is live"; the engine's header.
13. **OWED to the orchestrator; list them, run none:** `xcodebuild build-for-testing` for `Variorum` and `VariorumMobile`; the hosted suites, by TYPE name, on the Mac and the phone that drive real rounds, open a store through its migrations, write the plaintext export, rebuild the local machinery or configure the sync session.

**Not in this batch:** the canon lines in SyncSpec and AppSpec (the closeout's); any change inside `merge`'s body; any §7 repair; either "arriving dead" set; VX-1279; VX-1407's fix; any face or wording.

**The record:** LIVE STATUS first; per deliverable what was built and where, the pins and their evidence, the seven reverts' result lines, the randomized test's two runs, the whole run's line and known issues, every existing test that had to change and why, anything found outside. Your final message is a short summary pointing at the record. **The environment traps: this file's section 6, binding verbatim.**

#### BATCH 1 RECORD

**BATCH 1 IS CLOSED (2026-12-24, 10:48). Not done by it, and owed: every hosted suite on the Mac and the phone, and the real round (below). Still held, by design: the put-back pin's 48 known issues, which P-1334-1 decides, and pin 7c's 2, which are VX-1407's.** No revert is applied and nothing is running.

Builds were paused twice for other efforts' timed tests (about 04:20 to 05:05, and 07:33 to 10:20). Runs before 07:33 started with `taskpolicy -b`; from 10:20 with `nice -n 10`.

##### LIVE STATUS

| # | Piece | Status |
|---|---|---|
| R | Required reading | DONE |
| 1 | The schema commit: `sync_sent`, `v1_41_sync_sent`, the local-only registration, the recreation map | DONE (`a8074a676`, alone): `SyncSentSchema`, `v1_41_sync_sent`, `SyncSchema.localOnlyTables`, `LocalMachineryRecreation.ddl`; `SyncSentSchemaTests` 3 of 3; the walk, the recreation, the export, import and classifier suites green unmodified (102 tests in 13 suites) |
| 2 | The digest (D-2) and its unit tests | DONE (`728a302c6`): `Sync/SyncRowDigest.swift` (`SyncRow.contentDigest`, `differingColumns`); `SyncRowDigestTests` 12 of 12, a row of every synced table through the wire with a whole REAL, a fraction and the negative zero |
| 3 | Written before the call (D-3) and its pins | DONE (`d8b5713d1`): `Sync/SentRows.swift`; the write before the call in `push`; the clears at every site D-4 names; `SentRowsTests` 8 of 8 (a thrown upload, the set, a chunk whose record cannot be written, a reopened store, the purged family's second chunk, a ledger purge, the reload, a refusal with no row) |
| 4 | The one function, its two call sites, the clears, the harness invariant, the counters (D-4, D-6, D-7) | DONE: `meetServerRow` with its two call sites, the counters, the harness invariant; P-1334-B1-1 seen red, then green; the wait-for-a-download conditions named as one function (`refusalMustWait`, conditions unchanged); D-7's check green (the runs, below) |
| 5 | The echo check (D-10): the hook, the harness, the Debug app's wiring | DONE: `EchoCheckTests` 5 of 5; no echo differed on any device of any suite in the whole run; the app's block compiles on both platforms (the orchestrator's builds) |
| 6 | The pins flip (all but the put-back pin) | DONE: green; the put-back pin still holds its 48 |
| 7 | New pins a to h | DONE: green, both roads and every cell; 7c with the reply heard is red and held for VX-1407 (2 known issues) |
| 8 | The randomized test without its set-aside: the default seeds, then 1 to 1000 | DONE: every invariant green on the default seeds (131 added) and on 1 to 1000 |
| 9 | The seven reverts | DONE: the control green, all eight red where they should be, the three files restored and the diff empty |
| 10 | Existing suites green unmodified; every outside file that had to change, listed first | DONE: every existing suite green unmodified; one outside file changed, listed below before the change |
| 11 | The whole core run, then `PurgeSweepTeardownTests` alone | DONE on the final sources: 4860 tests with 57 known issues, all expected; the MCP tests 956; `PurgeSweepTeardownTests` 4 of 4 |
| 12 | The final comment pass | DONE over every file touched: the engine header, `push`'s doc, the refused upload's "a lost-ack echo's current is live" (gone with its sentence), the echo guard, both reports' counters, `Merge.swift`'s header. `merge`'s own table stands: it is still true of `merge`, which is now entered only when the row is news |
| 13 | What is OWED to the orchestrator, listed | DONE: listed below |

##### Tests outside this batch's own files that had to change (each listed before the change)

| File | Change | Reason |
|---|---|---|
| `MigrationTests.swift` (`expectedTables`) | one name added, `sync_sent` | The pin is the exact list of a migrated store's tables; every new table joins it in the commit that creates it (the file's own standing ritual) |

Nothing else outside changed. The brief itself names the other three: `Support/SyncTestHarness.swift` (the invariant, the echo check, two readers), `TagPathFoldSoakTests.swift` (deliverable 8) and `LostReplyChangeTests.swift` (deliverable 6).

##### What was built, and where

- **The table (D-1).** `Persistence/SyncSentSchema.swift`, migration `v1_41_sync_sent`, `SyncSchema.localOnlyTables`, `LocalMachineryRecreation.ddl`. The plaintext export, the library classifier and the completeness walk read the registry and needed no line.
- **The digest (D-2).** `Sync/SyncRowDigest.swift`: `SyncRow.contentDigest` and `differingColumns`, one private canonical form under both. Marks: `T` table, `K` row id, `C` column name, `i` whole number, `r` any other REAL, `t` text; every string length-prefixed.
- **Written before the call (D-3).** `Sync/SentRows.swift` (`remember`, `holds`, `clear`, `clearAll`) and one write in `push` between the chunk's cut and the server call.
- **The rule (D-4).** `SyncEngine.meetServerRow` in `Sync/Merge.swift`, called by the download's row loop and the refused upload. Its case 1 is `isOwnUploadWithAChangeToKeep` (conditions 1 to 3) with condition 4 alone in `isOwnDeleteMeetingAPutBack`, so a later ruling lifts one guard line and one function. The refused upload hands its two standing deferrals in as `deferringWhen`, asked only when case 1 says no; `merge`'s body is untouched.
- **The clears.** `meetServerRow` (either answer), `recordAccepted`, a refusal with no current row, the "row is gone" branch, `PurgeFamily.deleteLocal`, `resyncReinitialize`.
- **The counters (D-7).** `PullReport.ownUploadsKept`, `PushReport.ownUploadsKept`.
- **The harness (D-6).** `SyncClient`'s `pull`, `push` and `pullToHead` check the invariant after every call, thrown or not, and record an issue naming the rows.
- **The echo check (D-10).** `Sync/EchoCheck.swift` (`EchoCheckHook`, `checkEchoes`), nil by default; wired on every `SyncClient`, where a difference is an issue naming the table and the columns; wired in `SyncSession.configure` under `#if DEBUG`, one `notice` line per download saved: `N echoes compared, M differed`, and for a difference the table and the column names (subsystem `io.lduarte.Variorum`, category `sync`).

##### Two things traced while building (read in the code first, then run)

**P-1334-B1-1 — "the local row is live" in condition 4, when the fold has just retired it provisionally.** Condition 4 reads the local row as it stands when its own delete arrives. One road makes that row dead a moment earlier, inside the same download. Script: B makes the tag `ideas` and uploads it; A, which never saw it, makes its own `ideas` and uploads; B deletes its tag, the reply is lost, and she undoes the delete. B's download brings A's tag first and B's own delete after it. The fold sees in the batch that B's tag is dead (`arrivingDeadTagVersions`) and retires it provisionally into A's (B1). B's own delete then meets a row that is already dead, so condition 4 read literally does not hold it back, case 1 fires, and the PROVISIONAL retirement is kept and uploaded, pointer and all. Today the delete's own row overwrites it. `merge` has a standing reading for exactly this ("a rival B1 retired provisionally in this transaction counts as the live row it was", its `localIsLive`).
- Built (SUSTAINED by the architect, below): condition 4 uses that same reading, still inside its one function (`isOwnDeleteMeetingAPutBack`). Pin: `herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag`.
- Seen red on the literal condition first (05:48, `d1d517473`'s sources): "Test run with 49 tests in 7 suites failed after 20.466 seconds with 56 issues (including 50 known issues)" — six issues, all this pin's: B kept its row over its own delete, and on BOTH devices the tag ended with a fold pointer and not on the delete's stamp. Every other new and flipped pin was green in that run. On the changed reading (06:29, `e8ce4161a`): "Test run with 49 tests in 7 suites passed after 14.534 seconds with 50 known issues." The 50 are the put-back pin's 48 and VX-1407's 2.
- The alternatives: (a) the literal reading, whose outcome is that B's tag ends retired into A's instead of deleted (nothing is lost, rules naming it read A's tag, but a state B1 calls provisional is pushed); (b) D-5 in its narrowed form, which comes back with P-1334-1 if she rules that the put-back stands.
- A corner this does not cover, recorded and not built for: a stall between A's tag and B's delete puts the two in different downloads, and the second one no longer knows the retirement was provisional. The outcome is (a)'s.

**A put-back family's children go by case 1, the note itself by case 2.** The note's own dead row lands by `merge` (condition 4), and that landing's local cascade takes the block, the take and the placement down again on the delete's stamp before their own rows arrive. Those rows then meet local rows that are dead on the same stamp and differ from them only in `updated_at` (the put-back moved it) and in anything she changed after the put-back. That is case 1 by the four conditions as written: the local rows stand and upload once more. The outcome is the one condition 4 is there for: the family is whole in the Trash on the one stamp, one Put back returns it, and words she typed after the put-back ride down with it rather than being dropped. It costs one more upload per child. Held by pin 7d on the download road: exactly three rows stand (the block, the take, the placement; never the note), and words typed after the put-back go down with the family and come back with its one Put back.

##### The pins

`LostReplyChangeTests`: every known issue but the put-back pin's is a plain expectation, each after a count of the own uploads B knew (`LostReplyWorld.sync` returns it), so no pin passes without the rule having fired. The put-back pin keeps its 48. The three standing pins are untouched.

`LostReplyEdgeTests.swift` holds the new ones, on the wire-shaped road; 7a to 7d, 7f and P-1334-B1-1's pin extend the standing-rule suite; 7e, 7g and 7h are a suite of their own.

| Pin | Test | What it holds |
|---|---|---|
| 7a | `aFoldWhoseUploadWentUnheardStillSpendsTheRetiredCopysColour` | A fold's two rows go up unheard and come back as B holds them: nothing is kept over them, the retired copy's colour is spent in B's next round, and her clearing of the survivor stands on both devices |
| 7b | `aSettingChangedAndChangedBackElsewhereStillWins` · `aPinPutOnAndTakenOffElsewhereStillWins`, both roads | The server holds the very bytes B sent, by A's hand, two versions further on (asserted by digest). A's row stands |
| 7c | `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack` | The reply HEARD: the note is live and the paragraph is on no surface (not live in the note, no Trash row, not in the note's tray, not dead with the note) on either device: RED, held, 2 known issues naming VX-1407. The reply LOST: green, the note whole in the Trash with the paragraph in it |
| 7d | `aPutBackOfANoteWhoseFirstUploadWasItsDelete`, both roads | The delete wins and the family is whole in the Trash on its one stamp; the upload alone is put off with what was sent still remembered; one Put back returns the family everywhere, the words typed after the first put-back in it |
| P-1334-B1-1 | `herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag` | Above |
| 7e | `herLaterChangeStandsUnlessAnotherDeviceChangedTheRow`, 12 cells | O-1's retest: title, tag colour, a tag put on and taken off, by both roads, with and without another device's edit; both devices read at rest and again after both on-disk stores are closed and reopened: the value, an empty outbox, an empty `sync_sent` |
| 7f | `twoDevicesTextsStillMintAConflictTake`, both roads | A typed over B's landed words: one conflict take on each device, both texts on both |
| 7g | `aChangeMadeAfterTheStoreWasClosedAndReopenedStands`, both roads | E11 |
| 7h | `aLibraryCopiedWhileTheReplyWasOut`, the copy first and the original first | **What E12 ends on:** the copy carries the queue and what was sent, as the original does. Whichever syncs FIRST knows the upload for its own and lands its change on top; the other then meets a row two versions up, which it did not send, and takes it. All three devices end byte-identical on the first one's title. That is two devices changing one row, today's rule, so nothing here is provisional |

`EchoCheckTests` (5): nil on an unwired engine; every row sent echoes as the row held, one report for the save; only a clean row at the version held is compared; a row altered under its version is named by table and columns; a cascade in the same save is no difference. The last is why `checkEchoes` compares before any row of the batch lands: a parent's tombstone arriving ahead of a child's echo takes the local child in the same transaction, unqueued, and comparing inside the row loop would call that a difference.

##### The reverts

**Run and restored (06:53 to 07:04).** One throwaway build held all eight: `Merge.swift`, `SentRows.swift` and `SyncRowDigest.swift` changed so that `VX1334_REVERT=<id>` in the environment picked one reverted behaviour and unset was the committed one. A rebuild takes 14 to 22 minutes under the machine's load, so eight of them did not fit; one behaviour was live per run all the same. The three files were never committed in that state; they were restored with `git restore --staged --worktree`, and `git diff -- Sources Tests` was empty. Each run is `--filter 'LostReply|SentRowsTests|EchoCheckTests'`, 35 tests in 5 suites.

The control, no revert picked: "Test run with 35 tests in 5 suites passed after 12.058 seconds with 50 known issues."

| # | The revert | What had to go red | The run (issues, the 50 known ones included) |
|---|---|---|---|
| i | case 1 switched off | every lost-reply pin | RED, 198 issues: 148 new, in 11 tests — both new-row pins, every pin of rows long held, the half-landed one, 7e's cells without another device, 7g, 7h. The two cells of a tag put on and then taken off are red only in the count of own uploads known: her taking it off already stood, because a local delete mark rides over the server's row today (E5) |
| ii | the digest compares raw values (a whole REAL stays a REAL) | the note pins; the pins on a take stay green | RED, 203 issues: every note pin's expectations. The take's text and lock pins and the tag-colour pin are green in every expectation of their own; in them only the harness's echo check fires, on the note's row beside them. That check reported 71 times and named one thing: `container`, `churn_accumulator` |
| iii | one value per row in place of the set | the two-lost-replies pin | RED, 114 issues: that pin and the set's own test, AND every upload-first road: an upload writes down what it sends before its refusal comes back, so one value per row has already forgotten the sending the refusal answers with. The set is needed on every refused upload, not only after two lost replies |
| iv | the ticket's version rule (0 against 1) in place of the digest | the emptied-server standing pin | RED, 189 issues: that standing pin (3), and every pin of a row synced long ago |
| v | condition 2 dropped | pin 7b, both | RED, 66 issues: the setting (8) and the pin (8), nothing else |
| vi | condition 3 dropped | pin 7a | RED, 56 issues: that pin (5), and one count in the thrown-upload test (rows still as sent upload once more) |
| vii | condition 4 dropped | pin 7c, the reply lost | RED, 79 issues: that half (4), pin 7d (19), P-1334-B1-1's pin (6), and the put-back pin's 48 known issues no longer recorded: with the condition lifted the put-back stands, which is the other answer to P-1334-1 |
| viii | the record written for rows no longer queued (D-3's clause; not in the brief's list) | the purged family's second chunk | RED, 52 issues, both that test's: the entry stands ("remembered as sent, yet no longer queued — variant …", the harness's own check), and the table is not empty |

P-1334-B1-1's pin was seen red on the literal condition before the condition was changed, so it needed no revert of its own.

##### The runs

- **Every suite that drives the engine** (10:21, the committed sources at `34f4a6e2b`, nothing in them changed since; 116 suite types by name): "Test run with 746 tests in 115 suites passed after 27.778 seconds with 52 known issues." The put-back pin's 48, VX-1407's 2, VX-1187's 2 (`twoDevicesPrinceSeedsMeetingAtSignIn`). No echo differed and no entry outlived its place in the outbox, on any device of any suite. The count includes gated suites that were skipped: the apply-profile and purge-cost measurements, and `basicOfflineEditsConvergeOverTheRealServer`.
- **D-7's check** is that run: every suite that reads `deferred` is in it, unmodified and green (`TagFoldSettleTests`, `FurnitureConvergenceRepairTests`' suites, `VX1110SweepSkipTests`, `MultiTenantSyncTests`, `SyncRepairTests`, `SyncSchedulerTests`). No refused row moved from `deferred` to `rejected`.
- **The randomized test, the default seeds** (1 to 20, 131, and the seven kept seeds; 10:22), every invariant green: "Test run with 1 test in 1 suite passed after 9.032 seconds." `coverage: folds 32 · stranding splits 35 · delete-then-remints 22 · rejects 17 · asked I3 50 · I4 42 · I5 11 · I6 29 · I7 28 · I8 28 · colours on unheard rows 2 · own uploads kept 3`
- **The randomized test, seeds 1 to 1000** (one stretch, 10:23 to 10:27), every invariant green: "tag.path fold soak over 1000 seed(s): a step threw green · I1 byte-identical and quiet green · I2 one live tag per path green · I3 no lost tag green · I4 no lost wearing green · I5 the colour green · I6 a retired copy reads as its survivor green · I7 nothing filed under a dead tag green · I8 nothing remembered past its upload green". "Test run with 1 test in 1 suite passed after 198.341 seconds." `coverage: folds 1272 · stranding splits 1286 · delete-then-remints 708 · rejects 384 · asked I3 1742 · I4 1704 · I5 418 · I6 1135 · I7 1000 · I8 1000 · colours on unheard rows 51 · own uploads kept 61`. As the design's focus 7 says, it reaches neither text, nor a clear's undoing, nor a put-back; the pins do.
- **The whole core run, on the final tree** (`805101d00`, 10:41 to 10:46; width 24, `--skip PurgeSweepTeardownTests`): "Test run with 4860 tests in 681 suites passed after 289.887 seconds with 57 known issues." and, the MCP tests, "Test run with 956 tests in 166 suites passed after 35.616 seconds." The same command ran green twice before it with the same counts: at 10:29, and at 10:35 after three comments were touched up (`c459f7a61`); pin 7d was extended after that one. The 57, by test: `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack` 48 (P-1334-1) · `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack` 2 (VX-1407) · `theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` 4 and `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` 1 (the Castle pair) · `twoDevicesPrinceSeedsMeetingAtSignIn` 2 (VX-1187). No other issue, no differing echo, no stray entry. 38 tests and 5 suites more than batch 0's last run, all this batch's. The count includes gated suites that were skipped, the real-server one among them.
- **`PurgeSweepTeardownTests` alone** (10:46, the same build): "Test run with 4 tests in 1 suite passed after 4.206 seconds."

##### OWED to the orchestrator

1. ~~`xcodebuild build-for-testing` for `Variorum` and for `VariorumMobile`~~ DONE by the orchestrator: "** TEST BUILD SUCCEEDED **" for `Variorum` at 10:14:09 and for `VariorumMobile` at 10:19:48, so the echo check's block in `App/Variorum/Shared/SyncSession.swift` compiles on both platforms. Only comments have changed under `Sources` since (`c459f7a61`), and nothing under `App`.
2. The Mac, by TYPE name. Rounds and the session's wiring: `SyncSessionFenceTests` `FirstRoundRoadTests` `FirstRoundAfterTheActTests` `FirstRoundAfterTheReopenTests` `SyncBeforeRoundTests` `SyncReachabilityTriggerTests` `OfflineTypedUnlockRetryRoadTests` `SyncWalkFenceTests` `ProdTestRoadTests` `TouchIDUnlockSyncKeysTests` `TutorialFurnitureFoldTests` `SampleLibraryDedupeFactsTests`. The purge's local half: `QuitPurgeQuiesceTests` `TrashPurgeDoorsTests`. A store opened through its migrations: `AppBootstrapOffMainTests` `LibraryHandOffTests` `ProtectionBackupHookTests` `RoadLockRouteTests`. The export and the picked copy: `PlaintextExportDoorTests` `PlaintextExportBringInRoadTests` `PlaintextExportBringInRouteTests` `PickedCopyRoadTests` `LibraryPortabilityDoorTests`.
3. The phone, by TYPE name: `MobilePhoneStoreEncryptionTests` `MobileLockTeardownTests` `MobileLaunchPathTests` `MobileTypedUnlockSyncKeysTests` `MobileSettingsProtectionDoorTests` `MobileRoundOccasionTests` `MobileProtectionRoadTests`.
4. The real round (section 5, evidence 5): its line in the unified log is `N echoes compared, 0 differed`, N over 0 (subsystem `io.lduarte.Variorum`, category `sync`, level `notice`). A first download on a fresh device compares nothing; the line to read is the one after a round that uploaded.

##### Objection O-1's retest, for the fresh reader who closes it

What batch 1 owed is built and green: the tag, the other device's edit on both roads, both devices read at rest and after both stores were closed and reopened, an empty outbox and an empty `sync_sent` (7e, 12 cells); the other device's edit for text, with the conflict take (7f). This batch does not close it.

##### Found outside the batch (nothing done)

- Three comments still count the local-only tables or name the last migration as it once was: `LibraryClassifier.swift:48` ("the four local-only tables"), `LocalMachineryRecreationTests.swift:7` (the same) and `PlaintextExportImportTests.swift:226` ("today `v1_32_sync_pull_stage`"). They were stale before this batch and the files are not in it.

#### BATCH 1 — THE ARCHITECT'S RULING ON P-1334-B1-1 (2026-12-24, during the pause; binding on the resumed builder)

The record as it stands at `16be93f9a` is read and accepted as a pause, not a close. Checked, not trusted: the tree clean and pushed; the three DONE pieces' commits present; nothing running.

- **P-1334-B1-1 is SUSTAINED as the builder proposes.** Condition 4 reads "the local row is live" the way `merge` reads it: a rival the tag fold retired provisionally in this same transaction counts as the live row it was. Why: condition 4 exists to keep her own delete, meeting her put-back, on today's road; on today's road `merge` is what decides that row, and `merge` already says what "live" means inside this transaction. One reading, one place. It stays inside condition 4's own function, so lifting condition 4 later lifts this with it.
- **The order stands:** the pin is seen red on the literal condition first, its red line recorded, and only then is the reading changed.
- **The corner is ACCEPTED as recorded, not built for:** a stall that puts the other device's tag and her own delete in two downloads leaves her tag retired into the other device's instead of deleted. Nothing is lost by it; its applications end as they do today. The ladder is pointed at it.
- **The second trace (a put-back family's children go by case 1, the note by case 2) needs no ruling.** It is what condition 4 is for; the held put-back pin and pin 7d show it once they run. One more upload per child is accepted.
- **The eighth revert** (D-3's "still queued" clause) is welcome and joins the list.
- **The three stale comments found outside:** left alone, as the builder left them; they go to the closeout's ticket list.

**`main` was merged into the branch by the orchestrator during the pause** (the merge commit after `16be93f9a`): the 1.7 notes and VX-1405's four lines in the book panel. No file of this batch is in it. The resumed builder reads `git log` before its first build.

#### BATCH 1 — the orchestrator's verification (2026-12-24)

The builder's record is accepted as closed, with the runs below still to be repeated by the orchestrator. Checked, not trusted:

- **The tree:** clean and pushed at `24dcd3ee4`; the revert switch (`VX1334_REVERT`) is nowhere in `Sources`, `Tests` or `App`; the change after the randomized runs (`c459f7a61`) alters comment lines only under `Sources` (read as a diff).
- **The diff against the design:** `meetServerRow`, `isOwnUploadWithAChangeToKeep` and `isOwnDeleteMeetingAPutBack` in `Sync/Merge.swift`; `SentRows`; `SyncRow.contentDigest`; the write before the call in `push`; both call sites; every clear D-4 names; `refusalMustWait` holding the two standing deferrals with their conditions as they were. Read line by line against section 3.6: the four conditions, the set, "still queued", the clears and the order at the refused upload are as ruled. `merge`'s body is untouched; no file under `Repairs.swift` or `TagFold.swift` is in the diff.
- **Pin 7c, run by the orchestrator** (the core tests as the builder built them): "Test run with 1 test in 1 suite passed after 0.409 seconds with 2 known issues." Both known issues are the reply-heard case, one per device, naming VX-1407, whose evidence label is Confirmed since.
- **Both app test builds, by the orchestrator, at `nice -n 10`** (on the tree before the builder's last four commits; to be repeated on the tip before the hosted window): `Variorum`, "** TEST BUILD SUCCEEDED **" (10:14:09); `VariorumMobile`, "** TEST BUILD SUCCEEDED **" (10:19:48). So the Debug wiring in `App/Variorum/Shared/SyncSession.swift` compiles on both platforms.
- **To repeat after the machine's pause (PENDING):** the lost-reply suites alone; the randomized test's default run; both app test builds on the tip.

**What the builder's reverts showed beyond what was asked,** kept here because the ladder should know it: one value per row (iii) fails on every upload-first road, since an upload writes down what it sends before its refusal comes back; and the digest over raw values (ii) set the echo check off 71 times on `container.churn_accumulator`, which is the check doing on the harness what it is there to do on a real round.

**Owed, in order:** the review ladder; the three hosted turns asked of the stage coordinator (the Mac suites on a fresh dev slot, the real round on the test accounts, the phone suites); objection O-1's closing by a fresh reader; the closeout.

### LADDER ROUND 1 — findings and dispositions (the orchestrator arbitrating against the spec, 2026-12-24)

One fresh Opus reviewer (xhigh), `notes/REVIEW_PROMPT.md` verbatim, no framing. Its file is `notes/plans/vx-1334/ladder-r1-opus.md`, kept verbatim. **1 BLOCKER · 1 MAJOR · 1 MINOR · 2 NIT.** It built and ran nothing (a machine-wide build pause covered its session), so each bug-class finding names its pin and the fixes batch sees it red first. All eight review foci were answered; its clean bill covers the one entry for both roads, the write before the call, the set, the one-step-up test against the deployed `sync_push`, the two deferrals, the schema, the echo check and the pins' own-upload counts.

| # | Finding | Disposition |
|---|---|---|
| B1 | BLOCKER — a redone divide loses its second half from the note: the source's take is kept by case 1 while the new block's own delete wins by condition 4. On `main` the same script keeps the words. New on this branch | **ACCEPTED.** Condition 4 was asked of every table; R-1334-1 says a returning own row "never replaces your later change", and P-1334-1 asked her only about a deleted note. D-4 is amended in place: condition 4 is asked of `container`, `reading` and `tag` only; every other table goes by conditions 1 to 3. The pin (divide, undo, lost reply, redo, both roads; both halves live on both devices) is seen red first |
| M1 | MAJOR — condition 4 holds back every table's own delete: an undone merge loses both paragraphs from the note (today's outcome on `main` too), and "one Put back returns all of it" is false for such rows | **ACCEPTED, the same amendment.** The reviewer's scope is sustained against the spec: `container` (the case put to her), and `reading` and `tag` as built, because each is a row whose own death takes a family that only its own put-back returns, and because releasing `tag` would bring back D-5 and change what the tag fold reads. The first deferral stays ahead of case 1 on a refused upload (D-4, amended). The pin (merge, lost reply, undo, both roads; both placements live and the merged block dead) is red here and on `main`. E6, D-9 and the code comment are corrected. What this leaves unfixed, said to her under P-1334-1: a note, a book or a tag put back after an unheard delete |
| m1 | MINOR — "E9 holds without exception" is untrue: this device's sending never arrives, another device writes the same bytes as the next version, and this device's later change overwrites it | **ACCEPTED, no code.** Nothing the device holds tells the two apart, and both had made the same choice. D-4 condition 2 says the exception; the SyncSpec sentence written at the closeout carries it |
| n1 | NIT — a fourth stale count of the local-only tables (`LibraryClassifier.swift`, "ALL FOUR") | **ACCEPTED.** The four comments that count the local-only tables or name the last migration are corrected in place in the fixes batch, without a count (this effort added a table to the set they describe) |
| n2 | NIT — objection O-1 asks for the reading after a reopen, text included; the text pins run in memory | **ACCEPTED.** Pin 7e gains a text cell read after both stores are reopened |

**A new BLOCKER and a new MAJOR, so round 1 earns round 2:** a fresh reviewer re-checks the fixes.

### BATCH 2 — the ladder's round-1 fixes (a fresh `opus-implementer`)

**What it builds.** The dispositions above, to section 3.6's D-4 as amended in place. Small and exact; nothing here is the builder's to decide. Where the amended D-4 and the code disagree, **end your turn with a proposal**.

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/SessionResiliencyProtocol.md` · this file's sections 3.6, 4, 5a and 6, the BATCH 1 RECORD and its verification, and LADDER ROUND 1 above · `notes/plans/vx-1334/ladder-r1-opus.md` (whole: each finding gives its script). Code: `Sync/Merge.swift` (`meetServerRow` and its two helpers), `Sync/SyncEngine.swift` (the refused-upload branch, `refusalMustWait`, the download's row loop), `Operations+Structural.swift` (divide, extract, merge), `Operations+UndoInverses.swift`, `Operations+Diverge.swift`. Tests: `LostReplyChangeTests.swift`, `LostReplyEdgeTests.swift`, `Support/`.

**Deliverables, each its own commit, pushed; open `#### BATCH 2 RECORD` under this brief FIRST with a LIVE STATUS table.**

1. **The two pins, RED FIRST on the tree as it stands** (their red lines recorded before any production line changes), on the wire-shaped road, by download and by upload:
   - B1: a single-take block divided, ⌥⌘Z, the upload lands and its reply is lost, ⇧⌥⌘Z, the next sync: both halves are live in the note on both devices, no conflict take, an empty outbox and an empty `sync_sent`. Also the extract shape, if it is the same road.
   - M1: two paragraphs merged, the upload lands and its reply is lost, ⌥⌘Z, the next sync: both placements live and the merged block dead on both devices. And its two siblings the review names: ⌥⌘Z of a fanned divide, and of a book's own copy of a note (`revertDiverge`).
2. **The amendment:** condition 4 asked of `container`, `reading` and `tag` only (the tag's provisional reading unchanged), still alone in its own function; on a refused upload the first standing deferral runs ahead of case 1 for every table, then case 1, then the straggler deferral, then `merge`. The doc comments of `meetServerRow`, `isOwnDeleteMeetingAPutBack` and `refusalMustWait` corrected in place to say what is now true.
3. **The pins that must stand UNCHANGED:** the held put-back pin (48), 7c both halves, 7d both roads, P-1334-B1-1's pin, 7a, 7b, and every other test of batches 0 and 1. A pin that has to change is a finding: say why before changing it.
4. **One more pin for the version-0 order:** a note made and filled, deleted before any sync, the reply lost, put back, the UPLOAD road first: no child of the note reaches the server live ahead of the note's own delete (assert it on the fake server between the refused upload and the download), and the family ends whole in the Trash.
5. **n2:** pin 7e gains a text cell (she types on after a lost reply; with and without another device's typing in the gap), read after both stores are closed and reopened.
6. **n1:** the four comments that count the local-only tables or name the last migration (`LibraryClassifier.swift`, two places; `LocalMachineryRecreationTests.swift`; `PlaintextExportImportTests.swift`) corrected in place, with no count and no migration named.
7. **Red-on-old by behavioural revert** for deliverable 2, announced first, from a committed state: with the table test removed (condition 4 asked of every table again), the B1 and M1 pins are red; with the first deferral moved back behind case 1, pin 4 is red. Restore; `git diff` empty.
8. **Runs:** the lost-reply suites and every suite that drives the engine as you go; the randomized test's default run and seeds 1 to 1000 (they took 9 and 198 seconds at `nice -n 10`); at the END the whole core run and `PurgeSweepTeardownTests` alone: counts and every known issue by test name (expected as batch 1 closed: the put-back pin's 48, pin 7c's 2, the Castle pair's 5, VX-1187's 2).
9. **OWED to the orchestrator; run none:** both app test builds; the hosted suites.

**Not in this batch:** anything else in `merge`, the repairs or the two "arriving dead" sets; `m1`'s wording in SyncSpec (the closeout's); VX-1407; VX-1279.

**The record:** LIVE STATUS first; each pin's red line and then its green one; the reverts; the runs; every existing test that had to change and why; anything found outside. Your final message is a short summary pointing at the record. **The environment traps: this file's section 6, binding verbatim.**

#### BATCH 2 RECORD

**BATCH 2 IS CLOSED (2026-12-24, 11:40). Not done by it, and owed: both app test builds, every hosted suite and the real round (below), and section 3.6's D-4 for P-1334-B2-1, which the architect amends.** B1 and M1 were seen red first and are green; one corner the narrowing introduced was found by a run, ruled (P-1334-B2-1, option 1) and built. Still held, by design: the put-back pin's 48 known issues (P-1334-1) and pin 7c's 2 (VX-1407). No revert is applied, no throwaway file is left and nothing is running.

##### LIVE STATUS

| # | Piece | Status |
|---|---|---|
| R | Required reading | DONE (also `Repairs.swift` whole, for what reads the "arriving dead" set once an own delete can be kept over a live row) |
| 1a | The B1 pin (a cut made again after its undo went unheard), red first | RED on the old tree (11:11, below): `LostReplyStructuralActTests/aCutMadeAgainAfterItsUndoWentUnheardKeepsBothHalves`, 8 cells. GREEN with the amendment (11:13) |
| 1b | The M1 pin (an act taken back after its upload went unheard), red first | RED on the old tree (11:11, below): `LostReplyStructuralActTests/anActTakenBackAfterItsUploadWentUnheardIsTakenBackWhole`, 6 cells. GREEN with the amendment (11:13) |
| 2 | Condition 4 asked of `container`, `reading` and `tag` only; the first deferral ahead of case 1; the three doc comments | DONE (`368507d34`), green: `isOwnDeleteMeetingAPutBack` asks the three tables; `refusalMustWait` is the first deferral alone and `push` asks it before `meetServerRow`, which is handed the straggler's |
| 3 | The pins that must stand unchanged | DONE: green in every run since the amendment, no assertion of any changed (7e gained its text cell, as briefed). Two test files' opening comments say "a delete" more narrowly now |
| 4 | The version-0 order's pin | DONE: green, and red under revert ii (green on the old tree too, as it should be: condition 4 as first built held these rows back): `LostReplyStandingRuleTests/aPutBackNotesChildrenNeverReachTheServerAheadOfItsOwnDelete` |
| 4b | P-1334-B2-1, as ruled: its pin red first, the rule, the revert | DONE: red first (18 issues), the rule (`e246ecea5`), green, revert iii red and restored |
| 5 | n2: pin 7e's text cell, read after both stores are reopened | DONE, green: `Detail.words` in `herLaterChangeStandsUnlessAnotherDeviceChangedTheRow`, 4 more cells |
| 6 | n1: the four comments | DONE, comments only: the two test files, `LibraryClassifier.swift`'s two. A fifth of the same kind in `PlaintextExportImportTests.swift` (the doc of `forgetMigrations` named `v1_32` as the last migration) corrected with them |
| 7 | The two reverts, and a third for P-1334-B2-1 | DONE: each control green, all three red where due, the files restored, `git diff -- Sources Tests` empty |
| 8 | The runs | DONE on the final sources: the whole core 4864 tests with 57 known issues, all expected; the MCP tests 956; `PurgeSweepTeardownTests` 4 of 4; the randomized test on its defaults and on 1 to 1000 |
| 9 | What is OWED to the orchestrator, listed | DONE: listed below |

##### The two pins' mechanisms, traced in the code before any run

**B1.** The tables behind one cut are `variant` (the source's take, its text cut), and the minted half's `block`, `variant`, `container_block` and `edge`. Undo puts the source's text back and tombstones the minted block, whose cascade takes the other three (`revertStructural`); redo revives the four and cuts the text again (`reapplyStructural`). With the undo's upload unheard, the server holds the source whole and the half dead, both as this device sent them. On the tree as it stands `isOwnDeleteMeetingAPutBack` is true of the half's `block` row (dead there, live here), so it takes `merge` and its cascade takes the half; the source's `variant` row is live on both sides, so case 1 keeps the cut. The words that were only in the half leave the note. Extract is the same road: `extract` mints and registers exactly what `divide` does. Two shapes are pinned for each: the half synced before the undo (version 1 and up), and never synced, where its first upload IS the undo's delete.

**M1.** The act releases a row (`container_block`, or the book's `reading_post`) and mints others. With its upload unheard and the act taken back, the server holds the released row dead and the minted ones live. On the tree as it stands the released row's own delete meets a live row and wins by condition 4, while the minted rows' own live copies meet local tombstones and are kept dead by case 1. So neither stands: the note holds neither the paragraphs nor the merged one, and the book holds neither the note nor its copy.

##### What the narrowing changes in what already stands, checked by reading

- **The "arriving dead" set.** Until now no own delete was ever kept over a live row, so a row in `arrivingDeadIDs` was always dead here after the batch. With the narrowing it can be alive. Its readers: the orphan repair's direction 1 reads it only to skip an explicit enqueue, and a row case 1 keeps is in the outbox already; the sample book's retirement reads its `reading` rows alone, which condition 4 still holds. `arrivingDeadTagVersions` is tags, unchanged. So neither set has to change, as D-4 says.
- **The live-unique indexes.** Case 1 writes no row, so it can violate none. A rival another device made after it saw the row dead arrives later in the feed and meets the standing repair as any two live rows do.
- **The pins resting on a note's or a tag's own row** (the put-back pin, 7c, 7d, P-1334-B1-1's) keep their road: the note's row comes first in the feed and in the drain, its landing takes the children down on its stamp, and by then their own rows meet dead ones.

##### The two pins, red first

On `1e06bdf04`, no line under `Sources` changed since batch 1 closed (11:11, `nice -n 10 swift test -j 4 --skip-build --filter 'LostReply|SentRowsTests|EchoCheckTests'`):

> Test run with 38 tests in 6 suites failed after 3.504 seconds with 178 issues (including 50 known issues).

The 50 known are batch 1's (the put-back pin's 48, pin 7c's 2). The other 128 are the two new pins' alone, and every other test in the run is green:

> Test aCutMadeAgainAfterItsUndoWentUnheardKeepsBothHalves(cell:) with 8 test cases failed after 3.400 seconds with 86 issues.
>
> Test anActTakenBackAfterItsUploadWentUnheardIsTakenBackWhole(act:next:) with 6 test cases failed after 3.416 seconds with 42 issues.

- **B1, all 8 cells red** (divide and extract · download and upload first · the half synced before the undo or never): the note does not read "One." then "Two." on either device at rest, and the half's four rows (`block`, `variant`, `container_block`, `edge`) are dead on both. Nothing else in a cell fails: no conflict take, an empty queue, both devices alike. The loss is silent. In the two cells of a half never synced, met by the upload first, B still reads both halves after that sync (the half's rows were put off) and loses them at the next download.
- **M1, all 6 cells red:** after a merge or a fanned divide taken back, the note does not read as before on either device, B included as soon as its next sync ends, and every released placement is dead; after a book's own copy taken back, the book does not hold the note. What the act minted is dead as it should be, so neither state stands.

##### The reverts

**Run and restored (11:12 to 11:14).** One throwaway build over the committed amendment: `Merge.swift` and `SyncEngine.swift` changed so that `VX1334_REVERT=i` or `ii` in the environment picks one reverted behaviour, and unset is the committed one. Never committed in that state; restored with `git restore --staged --worktree` on those two files, and `git diff -- Sources Tests` is empty. Each run is `--filter 'LostReply|SentRowsTests|EchoCheckTests'`, 38 tests in 6 suites.

The control, no revert picked, is the amendment as committed: "Test run with 38 tests in 6 suites passed after 2.959 seconds with 50 known issues." (the put-back pin's 48, pin 7c's 2).

| # | The revert | What had to go red | The run (issues, the 50 known ones included) |
|---|---|---|---|
| i | condition 4 asked of every table again | the B1 pin and the M1 pin | RED, 178 issues: B1's pin 86 and M1's 42, nothing else — the red run's own counts |
| ii | the first deferral moved back behind case 1 | pin 4 (the version-0 order) | RED, 75 issues: pin 4 (19) and pin 7d's upload road (6). The server holds the children live under the note's delete; and at rest the blocks and takes are left alive outside the Trash, on both devices |

**iii, for P-1334-B2-1 (announced 11:21, run and restored 11:22).** One throwaway build over the committed rule: `parentPutOff` never set. RED, 68 issues: that pin's 18 (both cells, nine each, the red run's own counts) and nothing else; "Test run with 39 tests in 6 suites failed after 1.538 seconds with 68 issues (including 50 known issues)." Never committed; `SyncEngine.swift` restored with `git restore --staged --worktree`, `git diff -- Sources Tests App` empty, and the switch is nowhere in the three.

##### P-1334-B2-1 — a corner the version-0 order does not cover (found by a run, proposed, ruled)

**The shape.** D-4 keeps a put-back note's children back on a refused upload by THEIR version 0. A child that was synced before is at version 1 or more, and a synced paragraph can stand under a note that never was: she makes a note (or a snippets group), moves a paragraph into it, and deletes it, all before a sync; the upload lands and its reply is lost; she puts it back; the next sync is an UPLOAD.

**What the amended rule does there.** The note's row is put off (version 0). The paragraph's block, take and placement are refused at version 1, are known for this device's own, are kept, and go up live in the same call, ahead of the note's delete. The next download lands the delete; its cascade takes the three down here, and their own live rows, arriving behind it, bring the block and the take back alive, while the placement joins the note's stamp.

**Run, by a throwaway test** (never committed), on the tree before the amendment and on the amendment, the same script:

| | before the amendment (`1e06bdf04`) | the amendment (`368507d34`) |
|---|---|---|
| download first | the note, block, take, placement: dead on the note's stamp, on both devices | the same |
| upload first, between the two syncs | the server: block, take, placement dead | the server: block, take, placement LIVE at version 3, the note dead |
| upload first, at rest | all four dead on the note's stamp | the note and the placement dead on it; **the block and the take LIVE, on no surface** |
| one Put back of the note | the paragraph is back in it, on both devices | the same |

So nothing is lost while the note is in the Trash, and one Put back mends it. If she never puts it back, the note is purged after its window and the paragraph stays alive in the store where nothing shows it. The download road, which the scheduler's round takes first, is not affected.

**The options:**

1. **(recommended)** On a refused upload, once a note's, a book's or a tag's own row has been put off, every other own delete met by a put-back in the rest of that push is put off with it, whatever its version. The parents come first in the drain, so the flag is always set before a child is asked. A few lines in `push` and in `refusalMustWait`; `Merge.swift` untouched; the cost is that those rows wait for the next download, which is what the first deferral costs already. Its pin is the script above, red first on `368507d34`.
2. Every refused own delete met by a put-back waits for the download, with or without a note put off. Simpler to say; but then the everyday undo of a merge, met by the upload first, also waits a round for its released rows.
3. As built, and the corner recorded.

**RULED: option 1** (the architect, 2026-12-24, 11:16). The text:

> THE RULE. Within one `push()` call: once a note's, a book's or a tag's own row (`container`, `reading`, `tag`) has been PUT OFF by the first standing deferral (its server copy deleted, its local copy live, its local version 0), then for the rest of that call (later rows of the chunk, later chunks, later iterations) every row whose server copy is THIS DEVICE'S OWN delete (the row case 1 would otherwise keep: digest held, one step up) and whose local copy is live is put off too, and keeps its `sync_sent` entries. The download then decides the family in server order, the parent first. Nothing else changes: a row whose server copy is another device's delete is judged as today; with no parent put off, case 1 fires as built, so the rows of an undone or redone divide or merge still go up together in the same call.
>
> WHY NOT OPTION 2. Putting off every refused own delete met by a put-back would be simpler, but it would split every undone or redone structural act across two rounds: the source's take would go up while the revived piece waited for a download, and until that device's next round the other devices would read the note with words missing. Option 1 confines the wait to the one case that needs it. Option 3 is refused: the narrowing introduced the corner, so the narrowing closes it.

Built as told: the throwaway script becomes a standing pin, seen red first; the flag is `push()`'s own state, read where `refusalMustWait` is asked; `Sync/Merge.swift` untouched; a revert of its own. **Green** with the rule (11:21, the control of revert iii, which is the rule as committed at `e246ecea5`): "Test run with 39 tests in 6 suites passed after 1.546 seconds with 50 known issues." The 50 are the put-back pin's 48 and pin 7c's 2; every other pin of the three batches is in that run, unchanged and green.

**The rule as built** (`Sync/SyncEngine.swift` alone). `push()` holds `parentPutOff`, handed into each chunk and back out of it, so it lives across chunks and iterations and ends with the call. `refusalMustWait` reads it: a deleted server row over a live local one waits at version 0, as before; with a parent put off it also waits when it is this device's own delete one step up (`SentRows.holds`) and not itself a `container`, `reading` or `tag` row. Those three, above version 0, are judged as today: case 1 would not keep them, so the ruling's rule does not name them. The three names stand in two places now, here (`deathTakesAFamily`) and in `isOwnDeleteMeetingAPutBack`, since `Merge.swift` was to stay untouched; the doc of the one points at the other.

**Who reads `deferred`.** `PushReport.deferred` has one reader in production, `SyncScheduler` (`status.pushDeferredCount = pushReport.deferred`). `Status.pushDeferredCount` has none: no face, row, state or wording under `App/` or `Tools/` names it (the one mention there is a comment in `SyncStalledRowTests`), and in the core only `SyncSchedulerTests` reads it. The scheduler asks for no follow-up round by it. A row put off by this rule adds one to it, stays in the outbox and so in `pendingPushCount`, and makes no progress in the drain, exactly as a row put off at version 0 does. No face or wording differs.

**The pin, red first.** `LostReplyStandingRuleTests/aSyncedParagraphNeverReachesTheServerAheadOfItsNewHomesOwnDelete`, two cells: a note, and a snippets group (the same road: both are `container` rows, and `moveBlock`, `deleteContainer` and `restoreContainer` are one set of operations). On `368507d34`'s sources (11:19):

> Test run with 39 tests in 6 suites failed after 2.735 seconds with 68 issues (including 50 known issues).
>
> Test aSyncedParagraphNeverReachesTheServerAheadOfItsNewHomesOwnDelete(kind:) with 2 test cases failed after 2.670 seconds with 18 issues.

Nine in each cell: the three rows were kept and are not "all put off"; the block, the take and the placement stand live on the server; what was sent of them is forgotten; and at rest the block and the take are not in the Trash with their home, on either device. The empty queue and the one Put back hold already.

**A second thing the same probe measured, for the record, no change asked.** A cut made again whose second half was never synced, met by the upload first: the source's cut text goes up in that call and the half waits for the next download, as D-4 orders. Between the two, another device reads the note as "One." alone. After this device's next round both read "One." and "Two.".

**The same wait where P-1334-B2-1's rule meets an unrelated act** (a throwaway run, never committed): a cut made again, its half synced before, in the same upload as a tag that is put off at version 0. Without the tag the whole cut goes up in one call and the other device reads both halves at once. With it, the source's text goes up and the half's placement waits one round, so the other device reads "One." alone until this device's next round; at rest both read both halves, and no conflict take is minted. That is the ruling's own scope ("for the rest of that call … every row"), measured; it needs a note, a book or a tag made, deleted and put back before its first sync, in the same unheard upload.

##### The runs

- **The lost-reply suites** (`LostReply|SentRowsTests|EchoCheckTests`): the two reds and the greens are quoted with their pins above. The last is 39 tests in 6 suites, 50 known issues.
- **Suites that drive the engine** (11:25, the sources as committed at `ccca04c50`; 103 suite types by name, a filter written afresh for this batch, narrower than batch 1's 116; the whole run below has the rest): "Test run with 604 tests in 104 suites passed after 30.695 seconds with 52 known issues." The put-back pin's 48, VX-1407's 2, VX-1187's 2 (`twoDevicesPrinceSeedsMeetingAtSignIn`). The count includes gated suites that were skipped: the apply-profile measurements, and `basicOfflineEditsConvergeOverTheRealServer`.
- **The randomized test, the default seeds** (11:25), every invariant green: "Test run with 1 test in 1 suite passed after 6.218 seconds." `coverage: folds 32 · stranding splits 35 · delete-then-remints 22 · rejects 17 · asked I3 50 · I4 42 · I5 11 · I6 29 · I7 28 · I8 28 · colours on unheard rows 2 · own uploads kept 3`
- **The randomized test, seeds 1 to 1000** (11:26 to 11:29), every invariant green: "tag.path fold soak over 1000 seed(s): a step threw green · I1 byte-identical and quiet green · I2 one live tag per path green · I3 no lost tag green · I4 no lost wearing green · I5 the colour green · I6 a retired copy reads as its survivor green · I7 nothing filed under a dead tag green · I8 nothing remembered past its upload green". "Test run with 1 test in 1 suite passed after 187.671 seconds." `coverage: folds 1272 · stranding splits 1286 · delete-then-remints 708 · rejects 384 · asked I3 1742 · I4 1704 · I5 418 · I6 1135 · I7 1000 · I8 1000 · colours on unheard rows 51 · own uploads kept 61`. Batch 1's coverage to the count: this test has no undo, no redo and no put-back, so it says nothing about B1, M1 or P-1334-B2-1; their pins do.
- **The whole core run, on the final sources** (`71c038c1d`, 11:30 to 11:36; comments only since the runs above, and only this record since; width 24, `--skip PurgeSweepTeardownTests`): "Test run with 4864 tests in 682 suites passed after 309.240 seconds with 57 known issues." and, the MCP tests, "Test run with 956 tests in 166 suites passed after 39.536 seconds." The 57, by test: `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack` 48 (P-1334-1) · `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack` 2 (VX-1407) · `theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` 4 and `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` 1 (the Castle pair) · `twoDevicesPrinceSeedsMeetingAtSignIn` 2 (VX-1187). As batch 1 closed, to the count. No other issue, so no differing echo and no stray entry on any device of any suite. 4 tests and 1 suite more than batch 1's last run, all this batch's. The count includes gated suites that were skipped, the real-server one among them.
- **`PurgeSweepTeardownTests` alone** (11:36, the same build): "Test run with 4 tests in 1 suite passed after 3.831 seconds."

##### Tests outside this batch's own that had to change

None. `LostReplyEdgeTests.swift`'s 7e gained a cell, as briefed; `LocalMachineryRecreationTests.swift` and `PlaintextExportImportTests.swift` changed in comments alone (n1).

##### OWED to the orchestrator

1. `xcodebuild build-for-testing` for `Variorum` and for `VariorumMobile`, on the tip. Under `Sources` this batch changed `Sync/Merge.swift`, `Sync/SyncEngine.swift` and comments in `Persistence/LibraryClassifier.swift`; nothing under `App`.
2. The hosted suites, by TYPE name: batch 1's list as it stands (the Mac's, the phone's) and the real round. This batch adds none.
3. Section 3.6's D-4, amended by the architect for P-1334-B2-1.

##### Found outside the batch (nothing done)

- `Status.pushDeferredCount`'s comment in `SyncScheduler.swift` names one of the count's two reasons ("because their referents never arrived"). It was incomplete before this effort (the version-0 deferral counts there too). The count's own doc in `SyncEngine.swift` is corrected; this one is in a file outside the batch.
- By reading: a `lens` row's death takes its picks with it, so D-4's reason for the three tables would fit a fourth. She has no door that puts back a lens she deleted herself; an undo or a redo of an AI client's saved or deleted lens does (`reviveSavedLens`). With its upload unheard, the lens and each of its picks are now kept as she left them, row by row; a pick another device added in the gap would stay dead. That is the state she has today when the reply is heard, and no words are in it.
- A slip of this batch's own, mended: its record script cut the brief above from its deliverables line on (`1e06bdf04` to `4a5019404`). The brief is restored from `2c58f2cab` byte for byte; nothing else of the file was touched.

##### After the verification — one home for the three table names (as ruled below)

- **What moved:** `deathTakesAFamily` from `SyncEngine.swift` to `Merge.swift`, beside `isOwnDeleteMeetingAPutBack`, with the list and the whole reason in its doc; `isOwnDeleteMeetingAPutBack` and `push`'s refused branch both ask it, and the literal stands once under `Sync/`. No behaviour changed. "The rule as built" above says two places: that was so until this.
- **The lost-reply suites** (11:40): "Test run with 39 tests in 6 suites passed after 1.930 seconds with 50 known issues."
- **The engine suites, by the same filter as above** (11:40): "Test run with 604 tests in 104 suites passed after 17.693 seconds with 52 known issues."

#### BATCH 2 — the orchestrator's verification and rulings (2026-12-24)

The builder's record is accepted. Checked, not trusted: the tree clean and pushed at `46b7afa10`; against `2c58f2cab` this file shows insertions only, so the brief the builder's script had cut is whole again; nothing running; the diff under `Sources` read line by line.

- **The amendment is as ruled:** `isOwnDeleteMeetingAPutBack` asks its question of `container`, `reading` and `tag` only, the tag's provisional reading unchanged; on a refused upload the first deferral is asked before `meetServerRow`, for every table.
- **P-1334-B2-1, RULED OPTION 1 and built as ruled** (section 3.6's D-4 now carries the clause): the flag lives in `push()` across its chunks and iterations and is read in `refusalMustWait`; `Sync/Merge.swift` is untouched by it. Option 2 (put off every refused own delete met by a put-back) was refused because it would split every undone or redone structural act across two rounds; option 3 because the narrowing introduced the corner.
- **The builder's lines:** the two round-1 pins red first with no `Sources` line changed ("Test run with 38 tests in 6 suites failed after 3.504 seconds with 178 issues (including 50 known issues)"), then green; P-1334-B2-1's pin red first on `368507d34` ("…failed after 2.735 seconds with 68 issues (including 50 known issues)"), then green; three reverts red where due; the whole core "Test run with 4864 tests in 682 suites passed after 309.240 seconds with 57 known issues." (the put-back pin's 48, pin 7c's 2, the Castle pair's 5, VX-1187's 2).
- **RULED, one more small change before round 2:** the three table names stand in two places (`isOwnDeleteMeetingAPutBack` in `Merge.swift`, `deathTakesAFamily` in `SyncEngine.swift`). One rule, one home: `deathTakesAFamily` becomes the one list and the other asks it.
- **ACCEPTED as a recorded corner, not built for:** a one-round gap in which another device can read a re-cut paragraph's first half alone, when the second half was never synced and the upload runs first, or when a parent is put off in the same push. Both devices end with both halves and no conflict take. It goes to the closeout's tickets.
- **Found outside, to the closeout's tickets:** `pushDeferredCount`'s comment names one of the count's two reasons; a `lens` row's death takes its picks, revived only by an undo or redo of an AI client's lens act, no words involved.
- **Done by the orchestrator since:** each of round 1's two pins seen red by its own run (the section after this one); both app test builds on the tip `9d2b91914`, at `nice -n 10`, one after the other: `Variorum` "** TEST BUILD SUCCEEDED **" (11:43:03 to 11:44:46) and `VariorumMobile` "** TEST BUILD SUCCEEDED **" (11:44:46 to 11:45:23).

#### The orchestrator's own red-on-old check of round 1's two pins (2026-12-24)

**Run and restored.** In `Sources/VariorumCore/Sync/Merge.swift`, the guard line of `isOwnDeleteMeetingAPutBack` (`guard deathTakesAFamily(server.table) else { return false }`) was switched off, uncommitted, so condition 4 was asked of every table again, as before the fixes; nothing else was changed. Built and run by the orchestrator (`nice -n 10 swift test -j 4 --skip-build --filter "LostReplyStructuralActTests"`):

- **Red on the old behaviour:** "Test run with 2 tests in 1 suite failed after 0.512 seconds with 128 issues." B1's pin, `aCutMadeAgainAfterItsUndoWentUnheardKeepsBothHalves`, 8 cases, 86 issues; M1's pin, `anActTakenBackAfterItsUploadWentUnheardIsTakenBackWhole`, 6 cases, 42 issues. The builder's own numbers, to the count.
- **Restored** with `git restore --staged --worktree`; `git diff -- Sources Tests App` empty.
- **Green on the committed code**, the lost-reply suites by the orchestrator (`--filter "LostReply"`): "Test run with 26 tests in 4 suites passed after 1.760 seconds with 50 known issues."

### FROM OUTSIDE THE LADDER — two points from VX-1407's lead, after its design's cold reads met this branch (2026-12-24)

Recorded here before anything is done about them. Neither has been run by this effort.

- **S-1 — SPECULATIVE (traced by reading, by another effort's cold reader; not run).** She deletes ONE paragraph (`deleteBlock`). The upload is cut after the block's own row and its reply is lost, so the take's and the placement's deletes are never sent. The other device takes the block's delete; its cascade takes the take and the placement, and the orphan repair's first direction uploads both dead. She puts the paragraph back (`restoreBlock`). Before the round-1 amendment the block's own delete won, and the paragraph lay whole in the note's tray on one stamp. Now the block's row stands (a block is not one of the three), while its take and placement are the OTHER device's deletes, not hers, so they land dead over her restored rows: the paragraph is out of the note. **Disposition: the pin FIRST, as the confirm** (red confirms and it is then weighed against B1, which is why a block was released; green means record-only). It goes to the next fixes batch with whatever round 2 finds. What the pin must also say: where the paragraph's words can be reached at the end (the note, the tray, an unplaced block, or nowhere).
- **S-2 — a precision for the comments.** "The download brings the note's row first" is true of a note's delete, whose row leads its own upload in the feed; it is not true in general, since the feed serves each row once at its newest seq and a note's row changed again later arrives behind its family (VX-1431, that effort's). The doc of `refusalMustWait` and D-4's sentence say "the parent first": they are to say why that holds here (the delete's own row leads its upload and has not been written since), in the next comment pass.

### LADDER ROUND 2 — findings and dispositions (the orchestrator arbitrating against the spec, 2026-12-24)

One fresh Opus reviewer (xhigh), `notes/REVIEW_PROMPT.md` verbatim. Its file is `notes/plans/vx-1334/ladder-r2-opus.md`, kept verbatim. **0 BLOCKER · 1 MAJOR · 5 MINOR · 0 NIT.** Round 1's B1 and M1 are fixed, their pins green in its own run ("Test run with 54 tests in 8 suites passed after 2.323 seconds with 50 known issues."; the neighbouring suites and the randomized test's default seeds "Test run with 239 tests in 39 suites passed after 7.849 seconds."). Every finding is traced by reading; each names its pin, and batch 3 sees it first. It raises nothing against closing objection O-1.

| # | Finding | Disposition |
|---|---|---|
| M1 | MAJOR — releasing `block` from condition 4 has a cost nobody had written down: a paragraph deleted, the reply lost, put back, while the other device had typed in it and not yet uploaded; `merge` overwrites the other device's words, where `main` keeps them in the note's tray. With the reply heard `main` already loses them in that order | **ACCEPTED as the reviewer proposes: no code.** A block stays released, since holding its own delete back is round 1's B1. The cost is stated in D-4 (amended in place) and in the doc comment; pins (a) and (c) plain, pin (b) held as a known issue naming **VX-1436** (High, minted 2026-12-24, the paragraph-sized sibling of VX-1407). It is shown to her as a cost of a choice made for her |
| S-1 | The outside point recorded before the round: a paragraph's delete cut between two upload calls, put back. The reviewer traced it: real and milder (the paragraph ends among the note's preserved originals, its take rescued; `main` ends the same when the reply is heard) | **ACCEPTED, the pin first as the confirm;** its outcome recorded, and held under VX-1436 if it is as traced |
| m1 | MINOR — the version-0 wait still splits an act she turned round: after a redone merge whose merged block was never synced, the other device's note shows neither paragraph until this device's next round; the parent flag has made that wait unnecessary for her own non-parent rows | **ACCEPTED, built.** `refusalMustWait`, for a deleted server row over a live local one: a parent's own row at version 0 waits (and sets the flag); this device's own delete of any other row waits only while a parent is put off; a row another device deleted waits at version 0, as today. This closes the one-round gap accepted in batch 2's verification. The pin (merge, undo, lost reply, redo, upload only; the other device then reads the merged words) is red first |
| m2 | MINOR — a note's row can be one row of an act: a redone "Diverge for This Book" leaves the book holding neither the note nor its copy (one Put back mends it; `main` the same). The comments read as if the three tables never are | **ACCEPTED.** Both comments corrected; the redone diverge pinned and held under P-1334-1; her question says it covers an act that made a note, undone and redone, as well as a put-back from the Trash |
| m3 | MINOR — a NEW paragraph typed after the put-back ends live on no surface under a note in the Trash (`main` the same); "the download then decides the family" is not true of it | **ACCEPTED: a ticket and a comment clause.** **VX-1437** (Medium, minted 2026-12-24); the pin held as a known issue naming it; the cure is in the download's clean road, which this effort leaves alone (D-8) |
| m4 | MINOR — the record's §3.5, D-5 and §4 were not brought up to the amendment | **ACCEPTED, done in this commit** by the orchestrator, in place |
| m5 | MINOR — `deathTakesAFamily` answers false for a block and a lens, whose deaths do take families | **ACCEPTED.** Renamed for what it decides, with a doc that says a block's and a lens's deaths take families too and why those two are left out on purpose |
| S-2 | "The parent first" holds because a delete's own row leads its upload; the comments should say so | **ACCEPTED,** in batch 3's comment pass |

**A new MAJOR, so round 2 earns round 3.**

### BATCH 3 — the ladder's round-2 fixes (a fresh `opus-implementer`)

**What it builds.** The dispositions above. One small production change (m1), one rename (m5), comments, and pins. Nothing here is the builder's to decide; where the text and the code disagree, **end your turn with a proposal**.

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/SessionResiliencyProtocol.md` · this file's sections 3.6, 4, 5a and 6, LADDER ROUND 1 and its batch's record and verification, "FROM OUTSIDE THE LADDER", and LADDER ROUND 2 above · `notes/plans/vx-1334/ladder-r2-opus.md` (whole: each finding gives its script and its pin). Code: `Sync/Merge.swift`, `Sync/SyncEngine.swift` (`push`, `refusalMustWait`, the download's row loop), `Operations+Deletion.swift`, `Operations+Placement.swift`, `Operations+Diverge.swift`, `Operations+UndoInverses.swift`. Tests: the four `LostReply…` files and `Support/`.

**Deliverables, each its own commit, pushed; open `#### BATCH 3 RECORD` under this brief FIRST with a LIVE STATUS table.**

1. **The pins, each run on the tree as it stands BEFORE any production line changes, its line recorded:**
   - M1 (a): a paragraph deleted (`deleteBlock`), the reply lost, ⌥⌘Z, both roads: it stands on both devices. Plain.
   - M1 (b): the review's script, the other device downloading only before the put-back's sync: the other device's words can be reached. Expected red: held as a known issue naming **VX-1436**. Also run it with the delete's reply HEARD and record what it shows (the review says the words are lost there too, on `main` as well).
   - M1 (c): the same with the other device's whole round at that step. Plain.
   - S-1, the confirm: one paragraph deleted, the upload cut after the block's own row (its take and placement never sent), the other device's round, the put-back, both roads. Asked: the paragraph is in the note. Record exactly where its words can be reached at the end; if it ends out of the note, hold it under **VX-1436**.
   - m1: two synced paragraphs merged, ⌥⌘Z, the upload lands and its reply is lost, ⇧⌥⌘Z, this device uploads only, then the other device downloads: its note reads the merged words. And a divide whose second half was never synced, the same way. Expected red.
   - m2: a book's own copy made and synced, ⌥⌘Z, the reply lost, ⇧⌥⌘Z, both roads. Asked: the book holds the copy. Expected red here and on `main`: held as a known issue naming VX-1334 with "P-1334-1" in its words, as the put-back pin is.
   - m3: the version-0 pin's script with a NEW paragraph typed after the put-back: at rest every row of the family is on the note's stamp. Expected red: held as a known issue naming **VX-1437**.
2. **m1's rule,** in `refusalMustWait` only: for a server row deleted over a live local row, (i) a parent's own row at version 0 waits and sets the flag; (ii) this device's own delete (digest held, one step up) of any other row waits only while a parent is put off; (iii) any other such row waits at version 0, as today. The version-0 pin, pin 7d and P-1334-B2-1's pin must keep their results unchanged.
3. **m5:** the list renamed for what it decides, and its doc: a block's and a lens's deaths take families too; why those are left out (round 1's B1); what leaving a block out costs (VX-1436), with one pointer.
4. **Comments, corrected in place:** m2 (a note's row can be one row of an act, in `isOwnDeleteMeetingAPutBack`'s doc and the structural suite's header); m3 (the clause in `refusalMustWait`'s doc: a paragraph typed after the put-back is not decided by the download; VX-1437); S-2 (why "the parent first" holds: a delete's own row leads its upload); the sentence m1 falsified ("…go up together").
5. **Red-on-old for deliverable 2,** announced first, from a committed state: with (ii) removed, m1's pins are red and nothing else moves; restore, `git diff` empty.
6. **Runs:** the lost-reply suites and the engine suites by filter as you go; the randomized test's default run; at the END one whole core run at `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8` and `PurgeSweepTeardownTests` alone: counts and every known issue by test name.
7. **OWED to the orchestrator; run none:** both app test builds; the hosted suites.

**Not in this batch:** putting `block` back under condition 4; any change in `merge`'s body or the download's clean road (VX-1436 and VX-1437 are tickets, not this batch's fixes); the repairs; VX-1407; VX-1279.

**The record:** LIVE STATUS first; each pin's line before and after; the revert; the runs; every existing test that had to change and why; anything found outside. Your final message is a short summary pointing at the record. **The environment traps: this file's section 6, binding verbatim.**

#### BATCH 3 RECORD

**BATCH 3 IS CLOSED (2026-12-24, 11:57 to 12:15). Not done by it, and owed: both app test builds, every hosted suite and the real round (below). Held by it, by design, 20 known issues: 12 for VX-1436 (M1 (b) and S-1), 4 for VX-1437 (m3), 4 for VX-1334 under P-1334-1 (m2).** Every pin was seen on the tree as it stood before any line under `Sources` changed, and every one came out as the round expected. No revert is applied, no throwaway file is left and nothing is running.

##### LIVE STATUS

| # | Piece | Status |
|---|---|---|
| R | Required reading | DONE |
| 1a | M1 (a): a paragraph deleted, the reply lost, put back, both roads | DONE: GREEN on the old tree, plain: `LostReplyParagraphTests/aParagraphPutBackAfterItsDeleteWentUnheardStands` |
| 1b | M1 (b): the other device's unsent words, the delete's reply lost and heard | DONE: RED in all four cells, the heard ones too; held, 8 known issues naming VX-1436: `LostReplyParagraphTests/wordsTypedElsewhereInAParagraphDeletedAndPutBack` |
| 1c | M1 (c): the same with the other device's whole round | DONE: GREEN on the old tree, plain: `LostReplyParagraphTests/wordsUploadedElsewhereFromAParagraphDeletedAndPutBack` |
| 1d | S-1, the confirm: the delete cut after the block's own row | DONE: CONFIRMED, RED on both roads; held, 4 known issues naming VX-1436: `LostReplyParagraphTests/aParagraphWhoseDeleteWasCutBetweenTwoUploadCallsAndPutBack` |
| 1e | m1: a redone merge and a redone divide, the minted half never synced, B uploads only | DONE: RED on the old tree, GREEN with deliverable 2, plain: `LostReplyStructuralActTests/anActMadeAgainReachesAnotherDeviceWholeInOneUpload` |
| 1f | m2: a redone book's own copy | DONE: RED on both roads; held, 4 known issues naming VX-1334 and P-1334-1: `LostReplyStructuralActTests/aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard` |
| 1g | m3: a new paragraph typed after the put-back | DONE: RED; held, 4 known issues naming VX-1437: `LostReplyStandingRuleTests/aParagraphTypedInAPutBackNoteBeforeItsDeleteHasLanded` |
| 2 | m1's rule in `refusalMustWait` | DONE (`8a41d6e36`), green; its revert is row 5 |
| 3 | m5: the list renamed for what it decides, with its doc | DONE (`ffd4719a6`): `ownDeleteStandsOverAPutBack`, no behaviour change, green |
| 4 | The comment pass: m2, m3, S-2, the sentence m1 falsified | DONE (`a82444fab`), comments only: m2 in `isOwnDeleteMeetingAPutBack`'s doc and the structural suite's header; m3 and S-2 in `refusalMustWait`'s doc. The falsified sentence ("…go up together") left with m1's rule, whose doc was rewritten there; two comments beside earlier pins said a version-0 row is put off by itself, and are corrected |
| 5 | Red-on-old for deliverable 2, by revert | DONE: run and restored (12:07 to 12:08), the tree clean; m1's two cells red and nothing else |
| 6 | The runs | DONE on the final sources: the whole core 4871 tests with 77 known issues, all expected; the MCP tests 956; `PurgeSweepTeardownTests` 4 of 4; the engine suites; the randomized test's default seeds |
| 7 | What is OWED to the orchestrator, listed | DONE: listed below |

##### The pins on the tree as it stands (before any production line changed)

Two runs, `git diff --stat -- Sources` empty at both, `nice -n 10 swift test -j 4 --skip-build --filter 'LostReply|SentRowsTests|EchoCheckTests'`. The first with every new assertion plain (12:01):

> Test run with 46 tests in 7 suites failed after 2.348 seconds with 74 issues (including 50 known issues).

The 50 known are the earlier batches' (the put-back pin's 48, pin 7c's 2) and every pin of batches 0 to 2 is green in it. The 24 new issues are these and no others:

| Pin | Script | What the old tree shows | Issues |
|---|---|---|---|
| M1 (a) | One of two synced paragraphs deleted, the reply lost, ⌥⌘Z, by download and by upload | GREEN: B knows its three deletes, and the paragraph stands in its place on both devices | 0 |
| M1 (b), the reply LOST | A types "One. A's." and has not uploaded; B deletes the paragraph; A downloads only; B's ⌥⌘Z and next sync (its round, and its upload alone); then both settle | RED: "One. A's." is on no surface of either device (the note, its takes, its deleted takes and blocks, its preserved originals, the Trash). The paragraph stands, reading "One." | 4 |
| M1 (b), the reply HEARD | The same, B hearing its delete accepted | **RED, the same reading in every cell.** As the review says: the loss is the merge's, and older than this branch | 4 |
| M1 (c) | As (b), the reply lost, A's WHOLE round before the put-back | GREEN: the paragraph stands on both, and A's words are on the note's deleted takes (the tray) and in the Trash, on both | 0 |
| S-1 | One of two synced paragraphs deleted; the upload cut after the block's own row, the take's and the placement's deletes never sent; A's round; ⌥⌘Z; both roads | **CONFIRMED, RED:** the note reads "Two." alone on both devices. The words "One." are in exactly one place on each device: the note's PRESERVED ORIGINALS. The block is alive, its take brought back (`rescued`), its placement dead by A's hand | 4 |
| m1, a merge | Two synced paragraphs merged and unmerged before any sync, the reply lost, ⇧⌥⌘Z, B uploads only, A downloads | RED: A's note reads NOTHING (both paragraphs gone), and 5 rows still wait on B (the merged block, its take, its two edges, its placement) | 2 |
| m1, a divide | The same with a cut | RED: A reads "One." without its second half, and 4 rows wait on B | 2 |
| m2 | A book's own copy made and synced, ⌥⌘Z, the reply lost, ⇧⌥⌘Z, both roads | RED: the book holds NEITHER note on either device. One Put back of the copy returns it to the book with its words, on both (plain, green) | 4 |
| m3 | A note made, filled and deleted before any sync, the reply lost, put back, a NEW paragraph typed, B uploads only, then both settle | RED: the new block and its take are alive on both devices under a note in the Trash; its placement and the whole old family are on the note's stamp (plain, green). One Put back of the note shows both paragraphs (plain, green) | 4 |

The second (12:02), with M1 (b), S-1, m2 and m3 held, one assertion to a known issue, the values read outside it:

> Test run with 46 tests in 7 suites failed after 2.320 seconds with 74 issues (including 70 known issues).

The 4 that are not known are m1's.

**How S-1's cut is made, because it decides the outcome.** `sync_push` applies one call whole or not at all, so a delete can be cut only between two CALLS; the pin sends one row a call and loses the first call's reply. The rows of a call never made are not remembered as sent. (The fake's other fault, a connection that dies inside a call, leaves all three remembered, and there the paragraph STANDS, whole, on both devices and both roads: A's cascade writes the very bytes B sent, one step up, so B knows them for its own. A throwaway run; no shape of the real server's, so it is not pinned.)

##### m1's rule, as built

`refusalMustWait` alone, in the brief's three clauses: a parent's own row waits at version 0 (and `push` sets the flag, as before); this device's own delete of any other row (one step up, its digest held) waits exactly while a parent is put off; any other deleted row waits at version 0. The one thing that moved is a row at version 0 that is this device's own delete, with no parent put off: it no longer waits, so `meetServerRow` keeps it and the next iteration of the same push sends it up. `Sync/Merge.swift` is untouched by it.

**Green** (12:03, the same filter): "Test run with 46 tests in 7 suites passed after 1.977 seconds with 70 known issues." The 70: the put-back pin's 48, pin 7c's 2, and the 20 this batch holds (M1 (b) 8, S-1 4, m2 4, m3 4). Every pin of batches 0 to 2 keeps its result, the version-0 pin, pin 7d and P-1334-B2-1's pin among them.

##### The reverts

**Announced (12:06), run and restored (12:07 to 12:08).** One throwaway build over the committed tree: `SyncEngine.swift` and `Merge.swift` changed so that `VX1334_REVERT=<id>` in the environment picks one behaviour and unset is the committed one, and one uncommitted test file, `Tests/VariorumCoreTests/ThrowawayTests.swift`, for the two shapes the record still owes a run. None of the three is ever committed; restored with `git restore --staged --worktree` on the two sources and the test file removed; then `git status --short` and `git diff` empty.

- `old`: `refusalMustWait` as it stood before deliverable 2 (any deleted row at version 0 waits). Due red: m1's two cells, and nothing else.
- `ii`: clause (ii) removed literally (this device's own delete judged by clause (iii)). Due red: m1's two cells, and P-1334-B2-1's pin, whose rule is the other half of (ii).
- `case1`: the own-upload question always answered no, which is today's road on `main`. A control for what M1 (b), S-1, m2 and m3 say of `main`.

| Run (48 tests in 8 suites, the two throwaway ones included) | Result line | Red |
|---|---|---|
| the control, nothing picked | "passed after 3.091 seconds with 70 known issues." | nothing |
| `old` | "failed after 3.187 seconds with 74 issues (including 70 known issues)." | m1's two cells, 4 issues, the old tree's own count; **nothing else moves** |
| `ii` | "failed after 3.414 seconds with 92 issues (including 70 known issues)." | m1's two cells, 4, and P-1334-B2-1's pin, 18, its own first red's count |
| `case1` | "failed after 3.007 seconds with 443 issues (including 66 known issues)." | the lost-reply pins, as due; read below for the four held ones |

**What `main`'s road does with the held ones (`case1`):**

- M1 (b), the reply lost: A's words CAN be read ("Known issue was not recorded", 4 times). The reply heard: red there too. So a lost reply is a road this branch opened to a loss `main` has.
- S-1, the reply lost: the paragraph is out of the note there too, but whole: it is among the note's deleted blocks and in the Trash. With the block's reply HEARD and the second call never made (a throwaway run) it ends exactly as S-1 does here, on `main`'s road and on this branch: the block and the take alive, the placement dead, the note without it.
- m2 and m3: the same on `main`'s road, to the count.

##### The runs

All on the final sources and tests (`a82444fab`; only this record since), `nice -n 10`, the machine's count of builds at 0 before each.

- **The lost-reply suites** (`LostReply|SentRowsTests|EchoCheckTests`), the last after the comment pass (12:06): "Test run with 46 tests in 7 suites passed after 2.004 seconds with 70 known issues."
- **The suites that drive the engine** (12:08 to 12:10; every test file that makes a `SyncClient`, a `SyncEngine`, a scheduler, a janitor or the fake server, 112 types by name): "Test run with 617 tests in 105 suites passed after 18.258 seconds with 72 known issues." The 70 above and VX-1187's 2. The count includes gated suites that were skipped: the cost and apply-profile measurements, and `basicOfflineEditsConvergeOverTheRealServer`.
- **The randomized test, the default seeds** (12:10), every invariant green: "Test run with 1 test in 1 suite passed after 3.837 seconds." `coverage: folds 32 · stranding splits 35 · delete-then-remints 22 · rejects 17 · asked I3 50 · I4 42 · I5 11 · I6 29 · I7 28 · I8 28 · colours on unheard rows 2 · own uploads kept 3`. Batch 2's coverage to the count; it has no undo, redo or put-back, so it says nothing about this batch's findings.
- **The whole core run** (12:11 to 12:14; `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8`, `--skip PurgeSweepTeardownTests`): "Test run with 4871 tests in 683 suites passed after 145.035 seconds with 77 known issues." and, the MCP tests, "Test run with 956 tests in 166 suites passed after 28.764 seconds." 7 tests and 1 suite more than batch 2's last run, all this batch's. The 77, by test:
  - as before, 57: `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack` 48 (P-1334-1) · `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack` 2 (VX-1407) · `theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` 4 and `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` 1 (the Castle pair) · `twoDevicesPrinceSeedsMeetingAtSignIn` 2 (VX-1187);
  - this batch's, 20: `wordsTypedElsewhereInAParagraphDeletedAndPutBack` 8 and `aParagraphWhoseDeleteWasCutBetweenTwoUploadCallsAndPutBack` 4 (VX-1436) · `aParagraphTypedInAPutBackNoteBeforeItsDeleteHasLanded` 4 (VX-1437) · `aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard` 4 (P-1334-1).
  No other issue, no differing echo and no stray entry on any device of any suite. The count includes gated suites that were skipped, the real-server one among them.
- **`PurgeSweepTeardownTests` alone** (12:14, the same build): "Test run with 4 tests in 1 suite passed after 3.684 seconds."

##### Tests outside this batch's own that had to change

None, and no assertion of any earlier pin. Three comments beside earlier pins were corrected in place: `LostReplyStructuralActTests`' header (m2) and its `mintedBlockWasSynced` (it said a never-synced row is put off), and the opening of `aSyncedParagraphNeverReachesTheServerAheadOfItsNewHomesOwnDelete` in `LostReplyEdgeTests.swift` (the same).

##### OWED to the orchestrator

1. `xcodebuild build-for-testing` for `Variorum` and for `VariorumMobile`, on the tip. Under `Sources` this batch changed `Sync/SyncEngine.swift` and `Sync/Merge.swift`, nothing else, and nothing under `App`.
2. The hosted suites, by TYPE name: batch 1's list as it stands (the Mac's, the phone's) and the real round. This batch adds none.
3. For the two tickets, from the readings here: VX-1436's loss was measured with the reply heard as well as lost, so its pin has both; VX-1437's end state has a second road (the next section).

##### Found outside the batch (nothing done)

- **A second road to VX-1437's end state, measured by a throwaway run.** A SYNCED paragraph is deleted, the reply lost, and put back, while the other device deletes the whole NOTE; this device UPLOADS first. The block, the take and the placement go up live (a deleted and restored paragraph does not stamp its note's row, so nothing leads them). The next download lands the note's delete, whose cascade takes them, and their own live echoes behind it bring the block and the take back alive under a note in the Trash, on both devices. One Put back of the note shows both paragraphs. By the download first, all of it is dead on the note's stamp, as it should be. On `main`'s road all of it is dead whichever half runs first, and one Put back of the note then shows only the other paragraph. The mechanism and the cure are VX-1437's own (an echo at the version already held brings back a row this same save's cascade took); what is new is that a paragraph she put back reaches it, not only one she typed. m1's rule does not add to it: a paragraph never synced had its making stamp the note's row, which leads the upload, meets the other device's delete and takes the paragraph down before its own rows are asked (the same run, both halves, the old rule and the new).

#### BATCH 3 — the orchestrator's verification (2026-12-24, after the machine-wide stop)

**Every session on this machine stopped at a usage limit from about 12:10 to 14:50.** Nothing of this effort was lost by it: the batch-3 builder had handed back at 12:14 with the tree clean and pushed, no revert was in flight, and nothing was running then or at the restart (checked by working directory at 14:52).

The builder's record is accepted. Checked, not trusted: the tree clean and pushed at `9d0d8adf3`; against `4e311df25` this file shows insertions only; no throwaway file and no revert switch in `Sources`, `Tests` or `App`; the diff under `Sources` read line by line.

- **m1's rule is as ruled,** in `refusalMustWait` alone: a parent's own row waits at version 0; this device's own delete of any other row waits exactly while a parent is put off; any other deleted row waits at version 0.
- **m5:** the list is `ownDeleteStandsOverAPutBack`, and its doc says what it is not.
- **The pins came out as round 2 expected,** each seen before any production line changed: M1 (a) and (c) green and plain; M1 (b) red with the reply lost AND heard, held for VX-1436; S-1 confirmed red, held for VX-1436; m1 red then green; m2 red, held under P-1334-1; m3 red, held for VX-1437.
- **The builder's lines:** the whole core at width 8, "Test run with 4871 tests in 683 suites passed after 145.035 seconds with 77 known issues." (57 as batch 2 closed, and this batch's 20: VX-1436's 12, VX-1437's 4, P-1334-1's 4); the lost-reply suites "Test run with 46 tests in 7 suites passed after 2.004 seconds with 70 known issues."
- **ACCEPTED from "found outside":** the second road to VX-1437's end state. It is in D-4's cost sentence now and goes on the ticket.
- **Done by the orchestrator since, at the stage coordinator's word:** m1's pin seen red by its own run, and the held pins for VX-1436 and VX-1437 seen by it (the section after this one; both tickets are Confirmed on the board); both app test builds on the final sources (`a82444fab`; only notes since), at `nice -n 10`, one after the other: `Variorum` "** TEST BUILD SUCCEEDED **" (14:55:45 to 14:56:34) and `VariorumMobile` "** TEST BUILD SUCCEEDED **" (14:56:34 to 14:57:05).

#### The orchestrator's own red-on-old check of round 2's one code change (2026-12-24)

**Run and restored (14:55).** In `Sources/VariorumCore/Sync/SyncEngine.swift`, the last line of `refusalMustWait` (`return isOwnDelete ? parentPutOff : neverAccepted`) was made to read `return neverAccepted || (isOwnDelete && parentPutOff)`, uncommitted: the rule as it stood before batch 3, where a deleted row at version 0 always waits. Nothing else was changed. Built and run by the orchestrator at `nice -n 10`:

- **Red on the old rule** (`--filter "anActMadeAgainReachesAnotherDeviceWholeInOneUpload"`): "Test run with 1 test in 1 suite failed after 0.200 seconds with 4 issues." Two for the merge and two for the divide: rows still waiting on this device after its upload (`waiting == 0`), and the other device not reading what was made (`between == made`). The builder's count.
- **Restored** with `git restore --staged --worktree`; `git diff -- Sources Tests App` empty.
- **Green on the committed code** (`--filter "LostReply|SentRowsTests|EchoCheckTests"`): "Test run with 46 tests in 7 suites passed after 2.178 seconds with 70 known issues." The 70, counted from the run's own lines by test: `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack` 48 and `aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard` 4 (P-1334-1); `wordsTypedElsewhereInAParagraphDeletedAndPutBack` 8 and `aParagraphWhoseDeleteWasCutBetweenTwoUploadCallsAndPutBack` 4 (VX-1436); `aParagraphTypedInAPutBackNoteBeforeItsDeleteHasLanded` 4 (VX-1437); `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack` 2 (VX-1407). So the held pins for VX-1436 and VX-1437 are seen by the orchestrator too, and those tickets' evidence labels move to Confirmed.

### LADDER ROUND 3 — findings and dispositions (the orchestrator arbitrating against the spec, 2026-12-24)

One fresh Opus reviewer (xhigh), `notes/REVIEW_PROMPT.md` verbatim. Its file is `notes/plans/vx-1334/ladder-r3-opus.md`, kept verbatim. **0 BLOCKER · 1 MAJOR · 3 MINOR · 2 NIT.** Round 2's findings are fixed or held as dispositioned. Its own runs: the lost-reply suites "Test run with 63 tests in 10 suites passed after 2.218 seconds with 70 known issues."; the neighbouring suites with the randomized test's default seeds "Test run with 180 tests in 22 suites passed after 11.780 seconds." M1 and m2 are traced by reading; each names its pin, and batch 4 sees it first. It raises nothing against closing objection O-1.

| # | Finding | Disposition |
|---|---|---|
| M1 | MAJOR — a note deleted, put back and deleted AGAIN after a lost reply lands on two stamps: her second delete stands for the rows this device knew, what another device's cascade took stays on the first, and one Put back no longer returns all of it (an empty note, if the first delete was cut after the note's own row). `main` puts everything on the first stamp and returns it; with the reply heard `main` has the same hole | **ACCEPTED as the reviewer's (b): no code, PROVISIONAL P-1334-3, put to her.** Against the spec: R-1334-1's own words are that a returning own row "never replaces your later change", and her second delete is her later change; as built, a lost reply ends as a heard one does. The reviewer's (a) (a row dead on both sides on different stamps takes `merge`) would bring back, on ONE device, the loss of a paragraph typed between the put-back and the second delete, which is the class this effort exists to end. The hole itself is VX-1407's (its design follows a note's past delete stamps), the next sync effort at her word. The cost is stated in D-4 and E5 (amended in place) and in the doc comment; the pins are held as known issues naming VX-1407; a plain pin holds what (b) protects. VX-1407's lead is told its case is also reached by a lost reply |
| m1 | MINOR — nothing pins the BOOK half of condition 4 | **ACCEPTED.** One pin: a book with a chapter and a member, deleted, the reply lost, put back, both roads, a member filed elsewhere in the gap; its revert is `reading` out of the list |
| m2 | MINOR — batch 3's "m1's rule does not add to it" is untrue when the note's row went up in an earlier call whose reply was heard: a never-synced paragraph then reaches VX-1437's end state | **ACCEPTED, no code.** Batch 3's record stands as written and is corrected HERE: m1's rule does add that one road. It is on VX-1437. The doc of `refusalMustWait` is checked for the same claim in batch 4 |
| m3 | MINOR — the record's D-7, D-4's refused-upload clause, E5 and the two lines that held the real round for the 1.7 server update were out of date | **ACCEPTED, done in this commit** by the orchestrator, in place |
| n1 | NIT — "is this my own upload?" (one step up, the digest held) is asked in two places | **ACCEPTED.** One function beside `meetServerRow`, asked by both; no behaviour change |
| n2 | NIT — a re-wrapped sentence in `LocalMachineryRecreation.swift` names a production caller that does not exist | **ACCEPTED.** Corrected in place: the function has no caller outside the tests |

**A new MAJOR, so round 3 earns round 4.** The cap is five.

### BATCH 4 — the ladder's round-3 fixes (a fresh `opus-implementer`)

**What it builds.** The dispositions above: pins, one refactor with no behaviour change (n1), and comments. No rule changes. Where the text and the code disagree, **end your turn with a proposal**.

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/SessionResiliencyProtocol.md` · this file's sections 3.6, 4, 5a and 6, and LADDER ROUND 3 above · `notes/plans/vx-1334/ladder-r3-opus.md` (whole: each finding gives its script and its pin). Code: `Sync/Merge.swift`, `Sync/SyncEngine.swift` (`push`, `refusalMustWait`), `Operations+Container.swift` (delete, restore), `Operations+Reading.swift` (`deleteReading`, `restoreReading`), `Persistence/LocalMachineryRecreation.swift`. Tests: the five `LostReply…` files and `Support/`.

**Deliverables, each its own commit, pushed; open `#### BATCH 4 RECORD` under this brief FIRST with a LIVE STATUS table (append only: this file must show insertions only against the commit you start from).**

1. **The pins, each run on the tree as it stands BEFORE any production line changes, its line recorded:**
   - M1, first cell: `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack`'s script with the reply lost and a second `deleteContainer` after the `restoreContainer`, both roads. Asked: at rest the other device's paragraph can be reached; after one Put back it reads in the note. Expected red: held as a known issue naming **VX-1407**.
   - M1, second cell: the first delete cut after the note's own row (one row a call, the first call's reply lost, as batch 3's S-1 pin cuts), the other device's round, put back, deleted again, the sync; then one Put back. Asked: the note's own words read in it. Expected red: held under **VX-1407**.
   - What (b) protects, PLAIN: one device; a note deleted, the reply lost, put back, a NEW paragraph typed, the note deleted again, the sync by both roads; then one Put back: the new paragraph reads in the note, on both devices.
   - m1: a book with a chapter and a member note, deleted, the reply lost, put back, both roads, while the other device files one more note into the book in the gap. Asked: the book is whole in the Trash on one stamp (its chapter and memberships with it), and one Put back returns it with the other device's member. Plain.
2. **n1:** one `isOwnUpload` beside `meetServerRow` (one step up, the digest held), asked by `isOwnUploadWithAChangeToKeep` and by `refusalMustWait`. No behaviour change: every pin keeps its result.
3. **Comments, corrected in place:** `isOwnDeleteMeetingAPutBack`'s doc gains what the condition does not see (a row deleted again: her second delete stands; what another device's cascade took stays on the first stamp; VX-1407), one pointer; `refusalMustWait`'s doc, if it says or implies that only a synced paragraph can reach VX-1437's end state; `LocalMachineryRecreation.swift`'s sentence (n2).
4. **Red-on-old by revert,** announced first, from a committed state: `reading` out of the list turns m1's pin red and nothing else; restore, `git diff` empty. And, as a control for what the record says of `main`: the own-upload question switched off, the two M1 cells are green ("Known issue was not recorded") and the plain pin of what (b) protects is red; restore.
5. **Runs:** the lost-reply suites and the engine suites by filter; the randomized test's default run; at the END one whole core run at `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8` and `PurgeSweepTeardownTests` alone: counts and every known issue by test name.
6. **OWED to the orchestrator; run none:** both app test builds; the hosted suites.

**Not in this batch:** the reviewer's road (a); any change in `merge`'s body, the repairs or the download's clean road; VX-1407, VX-1436, VX-1437, VX-1279.

**The record:** LIVE STATUS first; each pin's line before and after; the reverts; the runs; every existing test that had to change and why; anything found outside. Your final message is a short summary pointing at the record. **The environment traps: this file's section 6, binding verbatim.**

#### BATCH 4 RECORD

**BATCH 4 IS CLOSED (2026-12-24, 15:11 to 17:00). Not done by it, and owed: both app test builds, every hosted suite and the real round (below). Held by it, by design, 12 known issues, all for VX-1407 (M1's two cells).** Started from `f9765308b`. A machine-wide quiet stretch ran from 15:15 to 16:38, when the orchestrator said "BUILDS FREE"; nothing was built or run in it, only pins and comments written. The pins were run before the refactor was written, and every one came out as the round expected. No revert is applied, no throwaway file is left and nothing is running. (Against `f9765308b` this file also shows one changed line and one new paragraph in the first and fourth sections: the orchestrator's own commit `952094167`, made between two of this batch's.)

##### LIVE STATUS

| # | Piece | Status |
|---|---|---|
| R | Required reading | DONE |
| 1a | M1, first cell: another device's paragraph, the note deleted, put back and deleted again, the reply lost, both roads | DONE: RED on both roads, as expected; held, 8 known issues naming VX-1407: `LostReplyStandingRuleTests/aParagraphTypedElsewhereWhileTheNoteWasDeletedPutBackAndDeletedAgain` |
| 1b | M1, second cell: the first delete cut after the note's own row, then put back and deleted again, both roads | DONE: RED on both roads, as expected; held, 4 known issues naming VX-1407: `LostReplyStandingRuleTests/aNoteDeletedAgainAfterOnlyItsOwnRowsDeleteWentUp` |
| 1c | What (b) protects: one device, a new paragraph typed between the put-back and the second delete, both roads | DONE: GREEN on the old tree, plain: `LostReplyStandingRuleTests/aParagraphTypedBetweenThePutBackAndASecondDeleteComesBackWithTheNote` |
| 1d | m1: a book with a chapter and a member, deleted, the reply lost, put back, a member filed elsewhere in the gap, both roads | DONE: GREEN on the old tree, plain: `LostReplyStandingRuleTests/aBookPutBackAfterItsDeleteWentUnheardIsWholeInTheTrash` |
| 2 | n1: one `isOwnUpload`, asked by `isOwnUploadWithAChangeToKeep` and by `refusalMustWait` | DONE (`0f1f6730f`), no behaviour change: the same 82 known issues, test by test |
| 3 | The comments: `isOwnDeleteMeetingAPutBack`, `refusalMustWait` (if it claims it), `LocalMachineryRecreation.swift` (n2) | DONE (`4920cb736`), comments only. The half-sentence of `refusalMustWait`'s doc that rested on a trace is measured (16:39) |
| 4 | Red-on-old by revert: `reading` out of the list; the own-upload question switched off | DONE: run and restored (16:45 to 16:47), the tree clean. `reading`: m1's pin red and nothing else; `own`: M1's two cells green in what they ask, the plain pin of what (b) protects red |
| 5 | The runs | DONE on the final sources: the whole core 4875 tests with 89 known issues, all expected; the MCP tests 956; `PurgeSweepTeardownTests` 4 of 4; the engine suites; the randomized test's default seeds |
| 6 | What is OWED to the orchestrator, listed | DONE: listed below |

##### The pins, written before any run (what each asks, and what the code says it will show)

All four are in `Tests/VariorumCoreTests/LostReplyEdgeTests.swift`, beside the first script of the same family and on its helpers; no earlier pin and no helper is touched. The two expected red are written HELD from the start, one asked thing to a known issue and its value read outside it, so a run answers in one line: a red shows as a known issue with its values, a green as "Known issue was not recorded", which fails. Traced by reading:

- **M1, first cell.** B's sync meets its own first delete on all four rows (one step up, the digests held), and `isOwnDeleteMeetingAPutBack` does not apply to a dead local row, so all four stand on the second stamp (the pin asserts 4 kept). A's paragraph arrives dead on the first stamp and lands so. Asked, on both devices: it can be reached at rest; one Put back reads it in the note. Due red: 2 asks, 2 devices, 2 roads, 8.
- **M1, second cell.** Only the note's own row was sent, so only it is known for B's (1 kept). The block, the take and the placement come back by A's hand, one step up, not remembered as sent: `merge` lands them whole on the first stamp. Asked: after one Put back the note's own words read in it. Due red: 1 ask, 2 devices, 2 roads, 4.
- **What (b) protects.** The new paragraph's rows were never on the server and stand on the second stamp; the four known rows are kept there. Due green.
- **m1, the book.** The book's row takes the merge (condition 4) and lands dead, its cascade takes the chapter and the first membership down on the same stamp; the chapter's row, stamped by the put-back, then differs from the one sent and is kept (1 kept), and the membership comes back as it was sent. A's membership arrives dead on the stamp A's cascade gave it, the same one. Due green; with `reading` out of the list the book stands without A's membership.

##### The comments

- **`isOwnDeleteMeetingAPutBack` (`Sync/Merge.swift`):** gains what the condition does not see, a row put back and deleted again: her second delete stands on every table, what she typed in between goes with it, and what another device's cascade took on the first delete stays on the first stamp (VX-1407).
- **`refusalMustWait` (`Sync/SyncEngine.swift`):** checked for the claim in m2. It does not say that only a synced paragraph can reach VX-1437's end state, but its "NOT DECIDED BY IT" named one case, a paragraph typed after the put-back, as if it were the only one. It now names the other too: a paragraph she deleted by itself and put back, ever synced or not, whose note another device deleted while the note's own row is not in this push. The synced half was measured by batch 3 (its "Found outside"); **the never-synced half was the reviewer's trace, and is now measured by a throwaway run** (the next section); the sentence stands as written.
- **`LocalMachineryRecreation.swift` (n2):** the header's "the adoption door's plaintext road runs this" is gone, and the same claim in the function's own doc ("the door runs this"). Read in the code: `ProtectionCopyDoors.landPlaintextExport` makes a new library and mints the export's content into it (`Operations.importPlaintextExport`); no road opens an export as a store. The comment now says what an opener would owe, and that the app does not open one.

##### The order once builds are free

1. One build of the tree as committed (pins and comments only; no line of code under `Sources` changed), with one uncommitted throwaway test file for m2's road (`LostReplyThrowawayTests`, for the comment above). Run `LostReply|SentRowsTests|EchoCheckTests`, `nice -n 10`, `-j 4`. Record each pin's line.
2. The refactor (n1): `isOwnUpload` beside `meetServerRow`, asked by `isOwnUploadWithAChangeToKeep` and `refusalMustWait`. The same filter, every pin's result unchanged; commit.
3. The two reverts, announced here first, by one throwaway build with a switch; restore; `git diff` empty; the throwaway file removed.
4. The suites that drive the engine (112 types by name), the randomized test's default run, the whole core at width 8, `PurgeSweepTeardownTests` alone.

##### The pins on the tree as it stands (before any production line changed)

16:39, `nice -n 10 swift test -j 4 --skip-build --filter 'LostReply|SentRowsTests|EchoCheckTests'`; under `Sources` nothing but comments differs from `f9765308b` (checked: no changed line that is not a comment). The throwaway file's 1 test and 1 suite are in the count:

> Test run with 51 tests in 8 suites passed after 2.983 seconds with 82 known issues.

The 82 are the 70 of batch 3's close, by test and to the count, and these 12:

| Pin | What the tree shows | Issues |
|---|---|---|
| M1, first cell: `aParagraphTypedElsewhereWhileTheNoteWasDeletedPutBackAndDeletedAgain` | RED on both roads and both devices, at both asks. B kept all 4 rows on the second delete. At rest the other device's paragraph is on no surface; one Put back reads "Its words." alone | 8, held (VX-1407) |
| M1, second cell: `aNoteDeletedAgainAfterOnlyItsOwnRowsDeleteWentUp` | RED on both roads and both devices. B kept the note's row alone. One Put back returns the note and it reads nothing | 4, held (VX-1407) |
| What (b) protects: `aParagraphTypedBetweenThePutBackAndASecondDeleteComesBackWithTheNote` | GREEN: the family and the new paragraph on the second delete's stamp, on both devices; one Put back reads both | 0 |
| m1: `aBookPutBackAfterItsDeleteWentUnheardIsWholeInTheTrash` | GREEN: 1 kept, the chapter; the book, the chapter and both memberships on one stamp on both devices; one Put back returns both notes, the first in its chapter | 0 |

M1's trace by the reviewer holds in both forms, and in no value does the tree differ from what was written before the run. One line of the book pin was changed after its first build and before this run: its read moved into a helper (`entries(of:on:)`), because the closure picked the store's async read and did not compile.

**m2's road, by a throwaway test in the same run** (never committed): two uploads, the note's own row heard in the first call, a never-synced paragraph's three deletes landed unheard in the second; the other device deletes the note; ⌥⌘Z.

- This device UPLOADS first: 3 kept, none put off, the three rows go up live. At rest, on both devices, the block and the take are alive and the placement is on the note's stamp: VX-1437's end state. One Put back of the note reads both paragraphs.
- It DOWNLOADS first: all of it is dead on the note's stamp on both devices, and one Put back reads both paragraphs.

So m2 is confirmed as the reviewer traced it, and `refusalMustWait`'s doc says it: the paragraph goes up "ahead of the download that brings" the note's delete. It is VX-1437's; nothing is pinned here.

##### n1, as built

`isOwnUpload(_:local:server:)` in `Sync/Merge.swift`, beside `meetServerRow`: one step up, and the digest held. `isOwnUploadWithAChangeToKeep` asks it with its other two conditions (condition 4, and the local row changed since); `refusalMustWait` asks it for a row that is not a parent's. The two conditions' reasons moved with it, words unchanged; its doc says why there is one answer. Nothing else changed: each asks what it asked, in a pure "and" whose order cannot show. One cost, on a returning own upload only: the server's row is digested once more, when the changed-since question compares it.

**The same filter on the refactor** (16:42, the throwaway test in the count): "Test run with 51 tests in 8 suites passed after 6.458 seconds with 82 known issues." Compared with the run before it, issue by issue and test by test: the same, and the throwaway's readings the same.

##### The reverts

**ANNOUNCED (16:44), from the committed state `0f1f6730f`.** One throwaway build: `Sources/VariorumCore/Sync/Merge.swift` changed so that `VX1334_REVERT=<id>` in the environment picks one behaviour and unset is the committed one. Never committed; restored with `git restore --staged --worktree Sources/VariorumCore/Sync/Merge.swift`, then `git diff` empty. (If a later session finds that file changed and uncommitted, this is what it is.) The throwaway test file of the two runs above is already removed.

- `reading`: `reading` out of `ownDeleteStandsOverAPutBack`'s list. Due red: m1's pin, and nothing else.
- `own`: `isOwnUpload` always answers no, which is today's road on `main`. A control for what the record says of `main`: due, M1's two cells green in what they ask ("Known issue was not recorded"), and the plain pin of what (b) protects red.

**Run and restored (16:45 to 16:47).** `git diff` and `git status --short` empty, no trace of the switch under `Sources`, `Tests` or `App`, and the throwaway test file gone. The lost-reply filter, 50 tests in 7 suites without the throwaway file:

| Run | Result line | Red |
|---|---|---|
| the control, nothing picked | "passed after 3.740 seconds with 82 known issues." | nothing |
| `reading` | "failed after 3.698 seconds with 98 issues (including 82 known issues)." | **m1's pin alone,** 8 on each road: the book is kept over her delete (more than the chapter is kept), the book, its chapter and the first membership are alive on both devices while the membership the other device filed is dead, and there is nothing in the Trash to put back |
| `own` | "failed after 3.249 seconds with 497 issues (including 66 known issues)." | the lost-reply pins, as due; read below |

**`reading`, over every suite that drives the engine too** (112 types): "Test run with 648 tests in 112 suites failed after 30.512 seconds with 100 issues (including 84 known issues)." The 16 that are not known are m1's pin's. So before this batch nothing anywhere in the core noticed the book leaving the list, as the reviewer said.

**What `main`'s road does with this batch's pins (`own`), each value as the record says of `main`:**

- M1, both cells: "Known issue was not recorded", 12 times: at rest the other device's paragraph can be reached, and one Put back returns everything, the other device's paragraph and the note's own words. (The one other red in each cell is its proof of road, "B knew its first delete".)
- What (b) protects: RED, 11 on each road. The family is on the first delete's stamp and the new paragraph on the second's, and one Put back leaves "Typed after the put-back." behind, on both devices. So on one device alone `main` loses from the note the paragraph she typed there last, and this branch does not.
- m1: green in every value; its only red is its proof of road (nothing is known for an own upload, so the chapter is not kept).
- The other 4 of the 16 "Known issue was not recorded" are batch 3's M1 (b) with the reply lost, as its record has them.

##### The runs

All on the final sources and tests (`0f1f6730f`; only this record since), `nice -n 10`, the machine's count of builds under 3 before each (it read 1 or 2).

- **The lost-reply suites** (`LostReply|SentRowsTests|EchoCheckTests`, 16:51): "Test run with 50 tests in 7 suites passed after 4.050 seconds with 82 known issues."
- **The suites that drive the engine** (16:51 to 16:52; 112 types by name, matched whole): "Test run with 648 tests in 112 suites passed after 34.210 seconds with 84 known issues." The 82 above and VX-1187's 2. The count includes gated suites that were skipped: the cost and apply-profile measurements, the Trash's roads measured, and `basicOfflineEditsConvergeOverTheRealServer`.
- **The randomized test, the default seeds** (16:52), every invariant green: "Test run with 1 test in 1 suite passed after 6.218 seconds." `coverage: folds 32 · stranding splits 35 · delete-then-remints 22 · rejects 17 · asked I3 50 · I4 42 · I5 11 · I6 29 · I7 28 · I8 28 · colours on unheard rows 2 · own uploads kept 3`. Batch 3's coverage to the count. It has no put-back and no second delete, so it says nothing about M1 or m1.
- **The whole core run** (16:52 to 16:58; `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8`, `--skip PurgeSweepTeardownTests`): "Test run with 4875 tests in 683 suites passed after 293.270 seconds with 89 known issues." and, the MCP tests, "Test run with 956 tests in 166 suites passed after 40.012 seconds." 4 tests more than batch 3's, this batch's four pins. The 89, by test:
  - as before, 77: `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack` 48 and `aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard` 4 (P-1334-1) · `wordsTypedElsewhereInAParagraphDeletedAndPutBack` 8 and `aParagraphWhoseDeleteWasCutBetweenTwoUploadCallsAndPutBack` 4 (VX-1436) · `aParagraphTypedInAPutBackNoteBeforeItsDeleteHasLanded` 4 (VX-1437) · `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack` 2 (VX-1407) · `theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` 4 and `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` 1 (the Castle pair) · `twoDevicesPrinceSeedsMeetingAtSignIn` 2 (VX-1187);
  - this batch's, 12: `aParagraphTypedElsewhereWhileTheNoteWasDeletedPutBackAndDeletedAgain` 8 and `aNoteDeletedAgainAfterOnlyItsOwnRowsDeleteWentUp` 4 (VX-1407).
  No other issue, no differing echo and no stray entry on any device of any suite. The count includes gated suites that were skipped, the real-server one among them.
- **`PurgeSweepTeardownTests` alone** (16:52, the same build): "Test run with 4 tests in 1 suite passed after 3.827 seconds."

##### Tests outside this batch's own that had to change

None, and no assertion or helper of any earlier pin. In `LostReplyEdgeTests.swift` the standing-rule extension's own comment gained the book and the second delete.

##### OWED to the orchestrator

1. `xcodebuild build-for-testing` for `Variorum` and for `VariorumMobile`, on the tip. Under `Sources` this batch changed `Sync/Merge.swift` and `Sync/SyncEngine.swift` (n1, and comments) and comments in `Persistence/LocalMachineryRecreation.swift`; nothing under `App`.
2. The hosted suites, by TYPE name: batch 1's list as it stands (the Mac's, the phone's) and the real round. This batch adds none.
3. For VX-1407: its two new pins, by the names above; both are green on `main`'s road, so their known issues come off with that ticket's repair and not before. For VX-1437: the never-synced road is measured (above), and its reading when this device downloads first.

##### Found outside the batch (nothing done)

- **The same claim as n2, in a second file.** `Persistence/StorePlaintextExport.swift`'s doc still says "13x's open door can reconcile a re-opened export" and calls recreating the local tables "the open door's reconciliation step". No road opens an export as a store. For the closeout's comment list.
- **M1's third form is not run.** The review names it beside the two pinned here: words typed in a paragraph both devices hold leave, after one Put back, a live block with no live take until a later download rescues it, and a single paragraph deleted, put back and deleted again (⇧⌥⌘Z) the same. It is a trace by reading, the brief did not ask for its pin, and VX-1407's design should have it.
- A compiler warning in an earlier pin, `herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag`: the result of its `deleteTag` is unused. Older than this batch; left as it is.

#### BATCH 4 — the orchestrator's verification (2026-12-24)

The builder's record is accepted. Checked, not trusted: the tree clean and pushed at `620fdf4e1`; no revert switch and no throwaway file in `Sources`, `Tests` or `App`; every non-comment line changed under `Sources` since `f9765308b` read: they are n1's refactor alone (`isOwnUpload`, asked by `isOwnUploadWithAChangeToKeep` and by `refusalMustWait`; the same conditions in the same conjunction).

- **The pins, run by the orchestrator on the final sources** (16:59, `nice -n 10 swift test -j 4 --skip-build --filter "LostReply|SentRowsTests|EchoCheckTests"`): "Test run with 50 tests in 7 suites passed after 6.553 seconds with 82 known issues." The 82 by test, counted from the run's own lines: P-1334-1's 48 and 4; VX-1436's 8 and 4; VX-1437's 4; VX-1407's 2, and this round's two cells, `aParagraphTypedElsewhereWhileTheNoteWasDeletedPutBackAndDeletedAgain` 8 and `aNoteDeletedAgainAfterOnlyItsOwnRowsDeleteWentUp` 4. Plain and green: `aParagraphTypedBetweenThePutBackAndASecondDeleteComesBackWithTheNote` (what the ruling protects) and `aBookPutBackAfterItsDeleteWentUnheardIsWholeInTheTrash` (the book).
- **The builder's lines:** the whole core at width 8, "Test run with 4875 tests in 683 suites passed after 293.270 seconds with 89 known issues." (the 82 above, the Castle pair's 5, VX-1187's 2); on `main`'s road, by its throwaway control, the two M1 cells are met and the plain pin of what the ruling protects is red with 22 issues.
- **From VX-1407's lead, on M1** (its design's edge E10b): with its repair's second part the case is closed whole on the device that did it; with its first part alone the note returns with its paragraphs and out of its books and tags, no words lost. It takes this round's two held pins as plain expectations in its own first batch.
- **To the closeout's lists, from "found outside":** `StorePlaintextExport.swift`'s doc makes n2's untrue claim too (a comment, outside this diff); M1's third form (words typed in a paragraph both devices hold; a single paragraph deleted, put back and deleted again) is the reviewer's trace only and is passed to VX-1407's lead; one older compiler warning in a test.

**The orchestrator's own red check of the book pin, run and restored (17:00).** In `Sources/VariorumCore/Sync/Merge.swift` the list `["container", "reading", "tag"]` was made to read `["container", "tag"]`, uncommitted; nothing else changed. `--filter "aBookPutBackAfterItsDeleteWentUnheardIsWholeInTheTrash"`: "Test run with 1 test in 1 suite failed after 0.259 seconds with 16 issues." (the builder's count; on both roads the book is not in the Trash, so its Put back refuses with `readingNotDeleted`). Restored with `git restore --staged --worktree`; `git diff -- Sources Tests App` empty; the committed code's run is the one above.

**Both app test builds on the final sources (`0f1f6730f`; only notes since), by the orchestrator at `nice -n 10`, one after the other:** `Variorum` "** TEST BUILD SUCCEEDED **" (17:01:17 to 17:01:59) and `VariorumMobile` "** TEST BUILD SUCCEEDED **" (17:01:59 to 17:02:40).

### LADDER ROUND 4 — findings and dispositions (the orchestrator arbitrating against the spec, 2026-12-24)

One fresh Opus reviewer (xhigh), `notes/REVIEW_PROMPT.md` verbatim. Its file is `notes/plans/vx-1334/ladder-r4-opus.md`, kept verbatim. **0 BLOCKER · 1 MAJOR · 4 MINOR · 0 NIT. It found no fault in the rule as built;** round 3's findings are fixed or held as dispositioned. Its own runs, on a binary it rebuilt from the committed sources: the lost-reply suites "Test run with 67 tests in 10 suites passed after 3.857 seconds with 82 known issues."; the neighbouring suites with the randomized test's default seeds "Test run with 522 tests in 80 suites passed after 18.065 seconds." It raises nothing against closing objection O-1.

| # | Finding | Disposition |
|---|---|---|
| M1 | MAJOR — the reason given to her for P-1334-1 ("as today" is the recoverable outcome) is untrue in one order: the other device typed in a paragraph both hold and uploaded it; under condition 4 the note goes back to the Trash and `merge`'s ride lays this device's older text over those words, on both devices. `main` does the same. Had the put-back stood they would be kept. It bears on P-1334-2 too: D-4 gave only the order that counts against a put-back paragraph standing | **ACCEPTED, no code** (`merge`'s body is outside this effort, D-8; condition 4 is her open call). E6, D-4 and the first section are corrected in this commit; the doc comment in batch 5. The pin is held as a known issue naming **VX-1440** (minted 2026-12-24: what this fix leaves as today for a note, a book or a tag, with her calls and what each answer costs), and the pins held for P-1334-1 move to that ticket's name. **She is told before she answers,** on her page and in this tab, with the recommendation changed: the put-back should stand, built in VX-1407's effort once its repair exists, and this fix keeps today's road meanwhile (it changes nothing for a put-back note against today's app) |
| m1 | MINOR — VX-1407 cures a second delete of a NOTE only; a paragraph, a book and a tag deleted again have no owner, and P-1334-3 asked her about a note | **ACCEPTED, no code.** D-4 says so (this commit). The paragraph's form gets a pin held under **VX-1436**; the book's and the tag's forms (no words) are on VX-1440; her page says P-1334-3 covers all four |
| m2 | MINOR — one cost of releasing a paragraph has no pin (she puts a deleted paragraph back, the other device deletes the whole note, this device uploads first; the paragraph ends alive under a note in the Trash), and her question counted two costs | **ACCEPTED.** One pin, held under **VX-1437**. The first section counts it (this commit); her page already names it |
| m3 | MINOR — §3.5 logged one of three provisional calls and left out two SyncSpec facts; the first section's table had no row for a second delete and cited no book test | **ACCEPTED, done in this commit** by the orchestrator, in place |
| m4 | MINOR, the evidence — after the orchestrator's 17:00 red check the worktree's test binary was the REVERTED code: the sources were restored and nothing was rebuilt, and the reviewer was told `--skip-build` would run the committed code. Its first run was red with the revert's own 16 issues | **ACCEPTED: the orchestrator's slip.** The sentence in batch 4's verification that points at the 16:59 run stands (that run was before the revert), but no run of the committed code followed the restore until the reviewer's. Run since by the orchestrator WITHOUT `--skip-build` (17:13, `--filter "LostReply|SentRowsTests|EchoCheckTests"`): "Test run with 50 tests in 7 suites passed after 4.914 seconds with 82 known issues." The two earlier red checks (rounds 1 and 2) were each followed by a rebuild and a run. The trap is in section 6 now. Both app test builds compiled after the restore and are not affected |

**A new MAJOR, so round 4 earns round 5, the last.** What round 5 finds is fixed under the orchestrator's line-by-line check, and anything left after it goes to her.

**From VX-1407's lead, the same evening, by its reading, run by nobody (recorded here, not this effort's to fix):** in the delete, put back and delete-again shape the other device's typing in a paragraph both hold is overwritten by the same ride, with no lost reply needed, on `main` as well; its design holds it as its own edge and brings it to her. It corrects round 3's milder wording of that third form ("a live block with no live take until a later download rescues it").

### BATCH 5 — the ladder's round-4 pins and comments (a fresh `opus-implementer`)

**What it builds.** Pins and comments. No production rule changes; the only lines under `Sources` are doc comments. Where the text and the code disagree, **end your turn with a proposal**.

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/SessionResiliencyProtocol.md` · this file's sections 3.6, 4, 5a and 6, and LADDER ROUND 4 above · `notes/plans/vx-1334/ladder-r4-opus.md` (whole: each finding gives its script and its pin). Code: `Sync/Merge.swift` (whole), `Sync/SyncEngine.swift` (`refusalMustWait`). Tests: the five `LostReply…` files and `Support/`.

**Deliverables, each its own commit, pushed; open `#### BATCH 5 RECORD` under this brief FIRST with a LIVE STATUS table (append only: this file must show insertions only against the commit you start from).**

1. **The pins, each run as written and its line recorded:**
   - M1: pin 7c's script (`aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack`), the reply lost, with the other device TYPING ON in the take both hold (`autosave`) in place of a new paragraph, and its WHOLE round before the put-back; both roads. Asked: after one Put back the other device's words can be read on some surface (the note, its takes, its deleted takes, its preserved originals, the Trash, a savepoint). Expected red: held as a known issue naming **VX-1440**. Also the same script with the delete's reply HEARD: record what it shows (by the review's reading the words are kept there, as a deleted take beside a conflict take); plain if green.
   - m1: one synced paragraph deleted, the reply lost, ⌥⌘Z, ⇧⌥⌘Z (deleted again), the other device having typed in it and done a whole round; then ⌥⌘Z. Asked: the block has a live take at once. Expected red: held under **VX-1436**.
   - m2: a synced paragraph deleted, the reply lost, put back; the other device deletes the whole note; this device uploads first; then both settle. Asked: every row of the paragraph is on the note's stamp. Expected red: held under **VX-1437**. And one Put back of the note shows both paragraphs: plain.
2. **The held pins for P-1334-1 take their ticket's name:** the known-issue strings of `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack` and `aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard` name **VX-1440** (keeping "P-1334-1" in their words), since VX-1334 closes at its merge. No assertion changes; the counts stay 48 and 4.
3. **Comments, corrected in place:** `isOwnDeleteMeetingAPutBack`'s doc ("one Put back returns all of it" has the exception M1 names; one pointer, VX-1440); the doc that says VX-1407 cures a second delete (a note's alone; m1). Nothing else under `Sources`.
4. **Runs,** and after any restore the next run WITHOUT `--skip-build` (section 6): the lost-reply suites and the engine suites by filter; at the END one whole core run at `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8` and `PurgeSweepTeardownTests` alone: counts and every known issue by test name and by ticket.
5. **A control for what the record says of `main`** (a throwaway switch, announced first, never committed, restored, then a rebuild): with the own-upload question switched off, M1's pin is red there too, m1's pin is green and m2's pin is green.
6. **OWED to the orchestrator; run none:** both app test builds (only if a non-comment line under `Sources` or `App` changed; say so); the hosted suites.

**Not in this batch:** any rule change; `merge`'s body; the repairs; VX-1407, VX-1436, VX-1437, VX-1440, VX-1279.

**The record:** LIVE STATUS first; each pin's line; the control; the runs; every existing test that had to change and why; anything found outside. Your final message is a short summary pointing at the record. **The environment traps: this file's section 6, binding verbatim.**

#### BATCH 5 RECORD

**BATCH 5 IS CLOSED (2026-12-24, 17:15 to 17:30). Not done by it, and owed: every hosted suite and the real round (below). Held by it, by design, 10 known issues: 4 for VX-1440 (M1), 2 for VX-1436 (m1), 4 for VX-1437 (m2). One expectation of the brief did not come out: with the own-upload question switched off (`main`'s road) m2's pin is red too, not green ("The control", below); the pin was not bent.** Started from `ec183b74e`. No production line changed: every changed line under `Sources` is a doc comment. No revert is applied, no throwaway line is left and nothing is running.

##### LIVE STATUS

| # | Piece | Status |
|---|---|---|
| R | Required reading | DONE |
| 1a | M1: words the other device typed in a paragraph both hold, uploaded before the put-back, the delete's reply lost (both roads); and the same with the reply heard | DONE: reply lost, RED on both roads and both devices, as expected; held, 4 known issues naming VX-1440. Reply heard: GREEN, plain. `LostReplyParagraphTests/wordsUploadedElsewhereFromANoteDeletedAndPutBack` |
| 1b | m1: one paragraph deleted, put back and deleted again, the other device having typed in it; then ⌥⌘Z | DONE: RED on both roads, as expected; held, 2 known issues naming VX-1436: `LostReplyParagraphTests/aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce` |
| 1c | m2: a paragraph deleted, put back, its note deleted by the other device, this device uploads first; then one Put back of the note | DONE: RED for the block and the take, as expected; held, 4 known issues naming VX-1437; the Put back GREEN, plain: `LostReplyParagraphTests/aParagraphPutBackWhileItsNoteWasDeletedElsewhere` |
| 2 | The held pins for P-1334-1 name VX-1440 (two strings, no assertion; the counts stay 48 and 4) | DONE: the counts are 48 and 4 |
| 3 | The doc comments: `isOwnDeleteMeetingAPutBack`; what says VX-1407 cures a second delete | DONE, comments only, both in `Sync/Merge.swift` |
| 4 | The control for what the record says of `main` (a throwaway switch, announced here first) | DONE: run and restored (17:22), the tree clean, a run on a rebuilt binary after it. M1's pin red there too and m1's ask met, as the brief expects; **m2's pin is NOT green there** (below) |
| 5 | The runs | DONE on the committed sources, rebuilt after the control's restore: the whole core 4878 tests with 99 known issues, all expected; the MCP tests 956; `PurgeSweepTeardownTests` 4 of 4; the engine suites; the randomized test's default seeds |
| 6 | What is OWED to the orchestrator, listed | DONE: listed below |

##### The pins, written before any run (what each asks, and what the code says it will show)

All three are in `Tests/VariorumCoreTests/LostReplyParagraphTests.swift`, in an extension of that suite, on its own helpers (where words can be read, delete, ⌥⌘Z). No earlier pin and no earlier helper is touched; the suite's comment gains one paragraph that names the extension. The asks due red are written HELD from the start, one to a known issue, the values read outside it: a red shows as a known issue with its values, a green as "Known issue was not recorded", which fails.

- **M1, `wordsUploadedElsewhereFromANoteDeletedAndPutBack`.** B's sync keeps two rows of its own, the block and the placement; the note takes the merge (condition 4) and its cascade puts the take down; A's row stands two steps up, so it takes `merge`, dead against dead, and B's older words ride over A's. Asked after one Put back, on each device: A's words can be read somewhere (the note, its takes, its deleted takes and blocks, its preserved originals, the Trash, a savepoint). Due red with the reply lost: 1 ask, 2 devices, 2 roads, **4**. With the reply HEARD, plain, due green: B's take is live when A's row arrives, so B's words become a conflict take and A's stay on the deleted one, in the note's tray and in the Trash.
- **m1, `aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce`.** B's second delete stands on the block and the placement (2 kept); the take, by A's hand, lands on the first delete's stamp. ⌥⌘Z revives what lies on the second. Asked on B at once: the block has a live take. Due red: 1 ask, 1 device, 2 roads, **2**. Plain, due green: after the next downloads the take is back and the note reads both paragraphs, on both devices.
- **m2, `aParagraphPutBackWhileItsNoteWasDeletedElsewhere`.** 3 kept, and the three rows go up live ahead of the note's delete. Asked at rest: the block and the take on the note's stamp. Due red: 2 rows, 2 devices, **4**. Plain, due green: the placement and the note on that stamp, and one Put back shows both paragraphs.

**One expectation of the brief's control that the code does not bear out, said before the run.** Deliverable 5 expects m2's pin green with the own-upload question switched off (`main`'s road). By reading it will not be: there her own delete of the paragraph wins and all of it is dead, as the reviewer says, but on the PARAGRAPH's own delete's stamp and not on the note's, so the asks as briefed stay red, and one Put back of the note shows the other paragraph alone. Batch 3's record has the second half as measured ("one Put back of the note then shows only the other paragraph"). The pin keeps the brief's ask; the control says so ("The control", below).

##### The pins as run

17:19, `nice -n 10 swift test -j 4 --skip-build --filter 'LostReply|SentRowsTests|EchoCheckTests'`, on a build made for it a minute before (`swift build --build-tests`); nothing under `Sources` differs from `ec183b74e`:

> Test run with 53 tests in 7 suites passed after 3.052 seconds with 92 known issues.

The 92 are the 82 of batch 4's close, by test and to the count, and these 10:

| Pin | What the tree shows | Issues |
|---|---|---|
| M1, `wordsUploadedElsewhereFromANoteDeletedAndPutBack`, the reply LOST | RED on both roads and both devices. 2 kept (the block, the placement); the note goes back to the Trash; after one Put back it reads "One." on both, and "One. A's." is on no surface and in no savepoint | 4, held (VX-1440) |
| The same, the reply HEARD | GREEN on both roads: 0 kept, the put-back stands, and A's words are on the note's deleted takes (the tray) and in the Trash, on both devices. Plain | 0 |
| m1, `aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce` | RED on both roads. 2 kept (the block, the placement). After ⌥⌘Z the block is live with 0 live takes and the note reads "(nothing to show)", "Two." on the device she is at. Once the next downloads have run it reads "One.", "Two." on both (plain, green) | 2, held (VX-1436) |
| m2, `aParagraphPutBackWhileItsNoteWasDeletedElsewhere` | RED. 3 kept, the three rows live on the server ahead of the note's delete; at rest the block and the take have no delete stamp at all on either device, and the placement and the note are on the note's (plain, green). One Put back shows both paragraphs on both devices (plain, green) | 4, held (VX-1437) |

No value differs from what was written before the run.

##### The two strings and the comments

- **The strings:** the known issues of `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack` (its file's `held` helper, which that pin alone uses) and `aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard` now open "VX-1440, P-1334-1:". No assertion changed. In the run below, 52 known issues carry that name, 48 and 4 by test, and none names VX-1334 any more.
- **`isOwnDeleteMeetingAPutBack` (`Sync/Merge.swift`), two sentences.** "One Put back returns all of it" is now "returns it", with what it does not return beside it: words another device typed in a paragraph both hold and uploaded before this sync, over which `merge` lets this device's older text ride (VX-1440). And the paragraph about a row deleted AGAIN names what stays behind on the first stamp for each table (a note's paragraph, a paragraph's own take, a book's membership, a tag's wearing) and says VX-1407 is about the note's alone.
- Every changed line under `Sources` is a `///` line (checked by a filter over the diff). `refusalMustWait`'s doc already names m2's road and is untouched.

**The run on both** (17:20, rebuilt, no `--skip-build`, the same filter): "Test run with 53 tests in 7 suites passed after 2.986 seconds with 92 known issues." The same 92 by test.

##### The control

**ANNOUNCED (17:22), from the committed state `e7ef095d5`.** One throwaway build, never committed: in `Sources/VariorumCore/Sync/Merge.swift`, `isOwnUpload` answers no when `VX1334_REVERT=own` is in the environment (today's road on `main`) and is the committed code when it is unset; in `Tests/VariorumCoreTests/LostReplyParagraphTests.swift`, printed readings and nothing else (where A's words are after m1; the stamps, the surfaces and the Put back of m2). Restored with `git restore --staged --worktree` on the two files, then `git diff` empty, then a run WITHOUT `--skip-build`. (If a later session finds either file changed and uncommitted, this is what it is.)

Due under `own`: M1's asks red there too; m1's ask met ("Known issue was not recorded"); m2's asks, green by the brief, red by this batch's reading (above). Every lost-reply pin's proof of road ("B knew its own upload") red, as in batches 3 and 4.

**Run and restored (17:22).** `git diff` and `git status --short` empty, no trace of the switch under `Sources`, `Tests` or `App`. The lost-reply filter, 53 tests in 7 suites:

| Run | Result line | Red |
|---|---|---|
| the throwaway build, nothing picked | "passed after 2.743 seconds with 92 known issues." | nothing |
| `own` | "failed after 3.200 seconds with 519 issues (including 74 known issues)." | the lost-reply pins, as due; this batch's three read below |
| **after the restore, rebuilt, no `--skip-build`** (17:22) | "Test run with 53 tests in 7 suites passed after 2.538 seconds with 92 known issues." | nothing; the same 92 by test. This is the committed code's line |

**What `main`'s road does with this batch's pins (`own`):**

- **M1, the reply lost: RED there too,** its 4 asks held as on this branch: after one Put back the note reads "One." and A's words are nowhere. Its only other red, 2, is its proof of road (nothing is known for an own upload). The reply heard: green, as here. So the loss is not this fix's.
- **m1: its ask is MET** ("Known issue was not recorded", 2): her first delete wins on every row, so all of the paragraph lies on one stamp and ⌥⌘Z brings the take back at once. Its other red, 2, is its proof of road.
- **m2: RED there, in other places, as this batch's reading said and the brief did not expect.** The paragraph is dead on both devices, as the review says, but on its OWN delete's stamp (00:16:43, the note's is 00:00:00), so the block's and the take's asks stay red (4, held) and the placement's with them (2). It lies in the Trash and in the note's tray as a deleted block of its own, and **one Put back of the note reads "Two." alone** (2). (The other 4 are its proofs of road: not known, not gone up live.)

So for m2's shape the two roads compare like this, both measured:

| | At rest, the note in the Trash | After one Put back of the note |
|---|---|---|
| This branch | The block and the take alive, the placement on the note's stamp. The Trash does not list the paragraph (the one list that finds it is the note's own preserved originals, and the note is in the Trash) | "One.", "Two." |
| `main`'s road | All three dead on the paragraph's own stamp; the paragraph is a row of its own in the Trash | "Two."; the paragraph needs a Put back of its own |

The pin asks what the brief asks and is not bent to be green on `main`: the note's stamp is where a cure should put those rows. What the reading changes is only the sentence beside it: `main` does not end where the pin asks.

**m1's other half, read in the same build, on this branch and on `main`'s road alike:** "One. A's." is on no surface and in no savepoint of either device; the take reads "One." everywhere. It is M1's ride once more, on a paragraph deleted twice, as the review says by reading. No pin holds it: m1's asks for the take alone.

##### The runs

All on the committed sources and tests (`e7ef095d5`; only this record since), on a binary rebuilt after the control's restore, `nice -n 10`, the machine's count of builds under 3 before each (it read 0 or 1).

- **The lost-reply suites** (`LostReply|SentRowsTests|EchoCheckTests`, 17:22, no `--skip-build`, the first run after the restore): "Test run with 53 tests in 7 suites passed after 2.538 seconds with 92 known issues."
- **The suites that drive the engine** (17:23 to 17:24; every test type in the 75 files that name `SyncClient`, `FakeSyncServer` or make an engine, a scheduler or a janitor, 110 types matched whole, `PurgeSweepTeardownTests` apart): "Test run with 640 tests in 110 suites passed after 44.015 seconds with 94 known issues." The 92 above and VX-1187's 2. The count includes gated suites that were skipped: the cost and apply-profile measurements and `basicOfflineEditsConvergeOverTheRealServer`.
- **The randomized test, the default seeds** (in the same run), every invariant green: `coverage: folds 32 · stranding splits 35 · delete-then-remints 22 · rejects 17 · asked I3 50 · I4 42 · I5 11 · I6 29 · I7 28 · I8 28 · colours on unheard rows 2 · own uploads kept 3`. Batch 4's coverage to the count. It has no put-back and no text, so it says nothing about this batch's pins.
- **The whole core run** (17:24 to 17:28; `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8`, `--skip PurgeSweepTeardownTests`, no `--skip-build`): "Test run with 4878 tests in 683 suites passed after 218.743 seconds with 99 known issues." and, the MCP tests, "Test run with 956 tests in 166 suites passed after 34.728 seconds." 3 tests more than batch 4's, this batch's three pins. The count includes gated suites that were skipped, the real-server one among them. The 99, by ticket and by test:

| Ticket | Test | Issues |
|---|---|---|
| VX-1440, P-1334-1 | `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack` | 48 |
| VX-1440, P-1334-1 | `aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard` | 4 |
| VX-1440 | `wordsUploadedElsewhereFromANoteDeletedAndPutBack` (this batch's) | 4 |
| VX-1436 | `wordsTypedElsewhereInAParagraphDeletedAndPutBack` | 8 |
| VX-1436 | `aParagraphWhoseDeleteWasCutBetweenTwoUploadCallsAndPutBack` | 4 |
| VX-1436 | `aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce` (this batch's) | 2 |
| VX-1437 | `aParagraphTypedInAPutBackNoteBeforeItsDeleteHasLanded` | 4 |
| VX-1437 | `aParagraphPutBackWhileItsNoteWasDeletedElsewhere` (this batch's) | 4 |
| VX-1407 | `aParagraphTypedElsewhereWhileTheNoteWasDeletedPutBackAndDeletedAgain` | 8 |
| VX-1407 | `aNoteDeletedAgainAfterOnlyItsOwnRowsDeleteWentUp` | 4 |
| VX-1407 | `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack` | 2 |
| VX-1187 | `twoDevicesPrinceSeedsMeetingAtSignIn` | 2 |
| none named (the Castle pair, as in every batch) | `theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` | 4 |
| none named (the Castle pair) | `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` | 1 |

  No other issue, no differing echo and no stray entry on any device of any suite.
- **`PurgeSweepTeardownTests` alone** (17:28, no `--skip-build`): "Test run with 4 tests in 1 suite passed after 3.764 seconds."

##### Tests outside this batch's own that had to change

The two strings of deliverable 2, and nothing else: no assertion and no helper of any earlier pin. The comment of the suite the new pins extend gained one paragraph.

##### OWED to the orchestrator

1. **Neither app test build is owed by this batch:** no non-comment line under `Sources` changed (counted over the diff against `ec183b74e`: 0) and nothing under `App`. The two on `0f1f6730f` stand for the code.
2. The hosted suites, by TYPE name: batch 1's list as it stands (the Mac's, the phone's) and the real round. This batch adds none.
3. The first section's table can name the three pins now: `aParagraphPutBackWhileItsNoteWasDeletedElsewhere` (it says "the ladder's last batch's"), `wordsUploadedElsewhereFromANoteDeletedAndPutBack` (its row for a note says "held under VX-1440", and calls the two older pins held for "VX-1334 and P-1334-1", which is VX-1440 now) and `aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce` (the second-delete row). Not touched here: this batch appends only.

##### Found outside the batch (nothing done)

- **D-4's "third cost" reads better for `main` than `main` is.** It says that on `main` m2's shape "ends with all of it dead". True, but on the paragraph's own stamp: there one Put back of the note returns the note WITHOUT the paragraph she had put back, which waits in the Trash as a row of its own. On this branch the paragraph is on no surface while the note lies in the Trash, and one Put back returns both. Both readings are in "The control". It is a fact for P-1334-2's third cost, which so far is told from one side.
- **A paragraph deleted twice also loses the other device's uploaded words** (m1's script, measured above, here and on `main`'s road). It is M1's ride on a paragraph. No pin holds that half: VX-1440's asks about a note, VX-1436's new one about the take. Whoever mends the ride has the script in `aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce`.

#### BATCH 5 — the orchestrator's verification (2026-12-24)

The builder's record is accepted. Checked, not trusted: the tree clean and pushed at `7fc18b79c`; against `ec183b74e` this file shows insertions only; no revert switch and no throwaway file in `Sources`, `Tests` or `App`; under `Sources` and `App` no line but doc comments changed since `ec183b74e` (read as a diff), so the app test bundles built at 17:01 and 17:02 stand on the same code.

- **Run by the orchestrator from a fresh build** (17:30, no `--skip-build`; `--filter "LostReply|SentRowsTests|EchoCheckTests"`): "Test run with 53 tests in 7 suites passed after 4.889 seconds with 92 known issues." The 92 by test, counted from the run's own lines, are the builder's split: VX-1440's 48, 4 and 4; VX-1436's 8, 4 and 2; VX-1437's 4 and 4; VX-1407's 8, 4 and 2.
- **The builder's lines:** the whole core at width 8, "Test run with 4878 tests in 683 suites passed after 218.743 seconds with 99 known issues." (the 92, the Castle pair's 5, VX-1187's 2).
- **Round 4's pins, as they came out:** M1 (`wordsUploadedElsewhereFromANoteDeletedAndPutBack`) red with the reply lost on both roads and both devices, the words in no savepoint either, held under VX-1440; green and plain with the reply heard. m1 (`aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce`) red, held under VX-1436. m2 (`aParagraphPutBackWhileItsNoteWasDeletedElsewhere`) red, held under VX-1437.
- **One expectation of the brief did not come out, and it corrects this record:** on `main`'s road m2's pin is red too, differently. There the paragraph is dead on its own delete's stamp, a row of its own in the Trash, and one Put back of the note returns the note without it; here the paragraph stays alive under the note in the Trash and one Put back of the note returns both. D-4's sentence is corrected in place (it called this a cost; it is a difference with one new unseen state), and so is her page.
- **From "found outside", to VX-1436:** in m1's script the other device's uploaded words are lost as well, here and on `main`'s road (round 4's overwrite, on a paragraph deleted twice); no pin holds that half.

### LADDER ROUND 5, THE LAST — findings and dispositions (the orchestrator arbitrating against the spec, 2026-12-24)

One fresh Opus reviewer (xhigh), `notes/REVIEW_PROMPT.md` verbatim. Its file is `notes/plans/vx-1334/ladder-r5-opus.md`, kept verbatim. **0 BLOCKER · 1 MAJOR · 1 MINOR · 1 NIT.** Round 4's findings are fixed or held as dispositioned; "the rule for one row is sound". Its own runs, from its own build: the lost-reply, sent-record, echo, digest, schema and wire suites "Test run with 70 tests in 10 suites passed after 2.461 seconds with 92 known issues."; the neighbouring suites "Test run with 616 tests in 135 suites passed after 17.340 seconds."; the randomized test on seeds 1 to 1000 on the final sources, every invariant green, "Test run with 1 test in 1 suite passed after 132.434 seconds." **Objection O-1:** read by it as a fresh reader, its 16-cell retest green in its run: "I am satisfied it answers the objection as raised."

| # | Finding | Disposition |
|---|---|---|
| M1 | MAJOR — for a TAG, "as today" has no way back (no Trash, the undo spent: the tag is off every note for good, on `main` too), and on this branch her undo of a tag's delete ends in half: the tag's and its gathering's deletes win while the lane and the tagging-list entry come back. If the tag's put-back stood, only a wearing the other device added in the gap would be lost; that needs D-5's narrowed form, not VX-1407's repair | **ACCEPTED. No rule change at the cap:** releasing `tag` changes what the tag fold's B1 reads, and no later round would read it. **It is put to her as P-1334-4,** a question of its own, with the release recommended and the sixth round it needs named as hers to grant. Meanwhile: the pin (the tag and its wearings live; the act whole) held as known issues naming VX-1440; D-4, the first section and section 4 corrected in this commit; the two comments in batch 6; VX-1440 says a tag's release does not wait for VX-1407 |
| m1 | MINOR — after a stall a provisional fold pointer IS kept and uploaded (the corner accepted under P-1334-B1-1); the doc comment says "never", SyncSpec §7's B1 sentence says the rival's own row overwrites it "or after a stall", and §3.5 left that sentence standing. The ruling's "its applications end as they do today" is stale since round 1 (a wearing she put back stays live under the other tag) | **ACCEPTED.** §3.5 lists the sentence now (this commit); the comment is corrected in batch 6; the pin (the stall made by a held upload; at rest the tag carries no pointer) is held under VX-1440 as the accepted corner's record. The ruling's stale clause is corrected here: under that corner her tag ends retired into the other device's, and a wearing she had put back stays live under it |
| n1 | NIT — the acceptance names seeds 1 to 1000, last run by a builder before two later code changes | **ACCEPTED.** Section 5 quotes the reviewer's run on the final sources |

**The ladder closes here, at its cap of five.** Every round found a new MAJOR; rounds 2 to 5 found no fault in the rule for a row, each found one more consequence of where "as today" was kept or dropped, and each is pinned under a ticket and put to her. A sixth round runs only at her word (P-1334-4).

### BATCH 6 — the last round's pins and comments (a fresh `opus-implementer`; read line by line by the orchestrator, since no later round reads it)

**What it builds.** Two pins and three comment corrections. No production rule changes; the only lines under `Sources` are doc comments.

**Required reading, in full:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole) · `notes/SessionResiliencyProtocol.md` · this file's sections 3.6, 4 and 6, and LADDER ROUND 5 above · `notes/plans/vx-1334/ladder-r5-opus.md` (whole). Code: `Sync/Merge.swift` (whole), `Operations+Tag.swift` and `Operations+TagDeletionParts.swift` (the delete, its plan, its undo), `Sync/TagFold.swift` (B1). Tests: the five `LostReply…` files, `TagFoldWriteSideTests.swift` (the B1 and stall pins, for how a stall is made), `Support/`.

**Deliverables, each its own commit, pushed; open `#### BATCH 6 RECORD` under this brief FIRST with a LIVE STATUS table (append only).**

1. **M1's pin:** one tag worn on two notes, a gathering with a lane whose rule names that tag alone, a book with the tag in its tagging list (and, if the delete's real plan lists one, a gathering whose own rule names the tag alone); `deleteTag` with its real plan; the upload lands and its reply is lost; the delete's undo; both roads. Asked at rest on both devices: (a) the tag and both wearings are live; (b) the act is whole: the lane and the list entry are back exactly when the tag is. Expected red, both: held as known issues naming **VX-1440** (with "P-1334-4" in their words). Also the reply HEARD: plain if green.
2. **m1's pin:** `herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag`'s script with a stall between the other device's tag and this device's own delete (made the way the standing stall pins make one). Asked: at rest her tag carries no fold pointer. Expected red: held under **VX-1440**. Record where her tag and a wearing she had put back end.
3. **Comments, corrected in place:** `isOwnDeleteMeetingAPutBack`'s doc (a tag's row and a gathering's row can each be one row of an act, as a note's can; for a tag the delete winning has no way back; one pointer, VX-1440) and its sentence "no provisional pointer is ever uploaded" (after a stall one is; the same pointer); `LostReplyStructuralActTests`' header ("One row of an act is the exception: a note's own").
4. **A control for what the record says of `main`** (a throwaway switch, announced first, never committed, restored, then a rebuild): with the own-upload question switched off, M1's ask (a) is red and (b) is met; m1's pin is green.
5. **Runs,** the first after any restore WITHOUT `--skip-build`: the lost-reply suites, the tag fold's suites and the engine suites by filter; at the END one whole core run at `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8` and `PurgeSweepTeardownTests` alone: counts and every known issue by test and by ticket.

**Not in this batch:** releasing `tag` (P-1334-4 is hers); D-5; any rule change; `merge`'s body; the repairs.

**The record:** LIVE STATUS first; each pin's line; the control; the runs; anything found outside. Your final message is a short summary pointing at the record. **The environment traps: this file's section 6, binding verbatim.**

#### BATCH 6 RECORD

**BATCH 6 IS CLOSED (2026-12-24, 17:47 to 18:00). Not done by it, and owed: every hosted suite and the real round (below). Held by it, by design, 24 known issues: 20 for VX-1440 with P-1334-4 (M1), 4 for VX-1440 (m1). Every pin and every arm of the control came out as written before its run. One fact for P-1334-4 came up while writing M1's pin, by reading only: with `tag` alone off the list, that act still ends in half by one row ("Found outside", first line).** Started from `6d74c0a3e`. No production rule changed: every changed line under `Sources` is a doc comment, in one file. No revert is applied, no throwaway line is left and nothing is running.

##### LIVE STATUS

| # | Piece | Status |
|---|---|---|
| R | Required reading | DONE |
| 1 | M1's pin: a tag's delete undone after its upload's reply was lost, asked (a) the tag and both wearings live, (b) the act whole; both roads; and the reply heard | DONE: with the reply lost RED on both roads and both devices, (a) and (b), as expected; held, 20 known issues naming VX-1440 and P-1334-4. With the reply heard GREEN, plain. `LostReplyStructuralActTests/aTagsDeleteUndoneAfterItsUploadWentUnheard` |
| 2 | m1's pin: the provisional fold pointer after a stall | DONE: RED on both roads and both devices, as expected; held, 4 known issues naming VX-1440. Where her tag and the wearing end is below, plain and green. `LostReplyStandingRuleTests/aStallLeavesThePutBackTagRetiredIntoTheOtherDevices` |
| 3 | The three comments | DONE, comments only: two in `Sync/Merge.swift` (`isOwnDeleteMeetingAPutBack`'s doc), one the header of `LostReplyStructuralActTests` |
| 4 | The control for what the record says of `main` (a throwaway switch, announced here first) | DONE: run and restored (17:53), the tree clean, a run on a rebuilt binary after it. M1's (a) red there too and (b) met; m1's ask met; both as the brief expects |
| 5 | The runs | DONE on the committed sources, all before the quiet window: the whole core 4880 tests with 123 known issues, all expected; the MCP tests 956; `PurgeSweepTeardownTests` 4 of 4; the engine and fold suites; the randomized test's default seeds; a last filtered run without `--skip-build` |
| 6 | What is OWED to the orchestrator, listed | DONE: listed below |

##### The pins, written before any run (what each asks, and what the code says it will show)

- **M1, `aTagsDeleteUndoneAfterItsUploadWentUnheard`** (in `LostReplyStructuralActTests`, on the real undo entry). The delete's real plan lists all three beside the tag: a gathering whose own rule names the tag alone, another gathering's one lane, a book's tagging-list entry; the pin asserts that plan. Six rows go up. By reading, with the reply LOST: the tag and the first gathering take `merge` and die, the cascade takes the two wearings, whose own rows then come back as this device holds them (`merge`, nothing to keep); the two readings that never died are kept (2 known for its own). Asks held, one to a known issue: (a) the tag, each wearing live, 3 rows; (b) the lane back exactly when the tag is, the entry likewise, 2. Due red: 5 asks, 2 devices, 2 roads, **20**. Plain, due green in every arm: the gathering in the Trash goes the tag's way. With the reply HEARD every ask is plain and due green.
- **m1, `aStallLeavesThePutBackTagRetiredIntoTheOtherDevices`** (in `LostReplyStandingRuleTests`, beside the standing pin whose script it takes). The stall is the standing one: a held server transaction carries a tag, and a child of it follows. Her tag is worn on a note, so a wearing is put back with it. Then her own delete is met by the refused upload, or by the next download. By reading both keep the retirement (2 known for its own: the tag and the wearing). Ask held: her tag carries no fold pointer. Due red: 2 devices, 2 roads, **4**. Plain, as the accepted corner's record, due green: her tag dead on the retirement's stamp and not her delete's, the wearing live under A's tag.

So the lost-reply filter's known issues are due to go from 92 to 116.

##### The pins as run

17:50, `nice -n 10 swift test -j 4 --skip-build --filter 'LostReply|SentRowsTests|EchoCheckTests'`, on a build made for it (`swift build --build-tests`, 17:50); nothing under `Sources` differs from `6d74c0a3e`:

> Test run with 55 tests in 7 suites passed after 2.570 seconds with 116 known issues.

The 116 are batch 5's 92, by test and to the count, and 24 new. No value differs from what was written before the run.

| Pin | What the tree shows | Issues |
|---|---|---|
| M1, `aTagsDeleteUndoneAfterItsUploadWentUnheard`, the reply LOST | RED on both roads and both devices. 2 kept (the two readings that never died). At rest the tag and both wearings are dead and neither note wears anything; the gathering whose own rule named the tag is back in the Trash; the lane and the tagging-list entry are back, naming the dead tag | 20, held (VX-1440, P-1334-4): the tag and its wearings 12, the lane and the entry 8 |
| The same, the reply HEARD | GREEN on both roads: 0 kept, and all six parts of the act stand on both devices. Plain | 0 |
| m1, `aStallLeavesThePutBackTagRetiredIntoTheOtherDevices` | RED on both roads and both devices. The stalled download retires her tag into A's and keeps nothing; the next upload, or the next download, keeps 2 over B's own deletes (the tag, the wearing), and both go up | 4, held (VX-1440) |

**Where her tag and the wearing she put back end (m1), on both devices and by both roads, plain and green:** her tag is dead on the retirement's stamp, not on her delete's, with its fold pointer at A's tag; the wearing is live under A's tag, so the note still wears "ideas". Nothing is queued and nothing sent is unheard.

##### The comments

- **`isOwnDeleteMeetingAPutBack` (`Sync/Merge.swift`), the first:** a tag has no way back (no Trash, its delete's undo spent); each of these rows can be one row of an act, a note's as before, and a tag's and a gathering's in her undo of a tag's delete, and the act then ends in half. One ticket is named for all of it, VX-1440 (the inline P-1334-1 left with the sentence it stood in; the ticket carries that call).
- **The same doc, "no provisional pointer is ever uploaded":** true within one transaction, which it says now; after a stall the retirement is kept and goes up, pointer and all.
- **`LostReplyStructuralActTests`' header:** the exception is a parent's own row, a note's, a tag's or a gathering's, and the last two pins show it.
- Every changed line under `Sources` is a `///` line (counted over the diff against `6d74c0a3e`: 0 others), and nothing under `App` changed.

**The run on them** (17:52, rebuilt, no `--skip-build`, the same filter): "Test run with 55 tests in 7 suites passed after 3.360 seconds with 116 known issues." The same split.

##### The control

**ANNOUNCED (17:53), from the committed state `613cefe98`.** One throwaway build, never committed: in `Sources/VariorumCore/Sync/Merge.swift`, `isOwnUpload` answers no when `VX1334_REVERT=own` is in the environment (today's road on `main`) and is the committed code when it is unset. No test file changes: the failures print their values. Restored with `git restore --staged --worktree Sources/VariorumCore/Sync/Merge.swift`, then `git diff` empty, then a run WITHOUT `--skip-build`. (If a later session finds that file changed and uncommitted, this is what it is.)

Due under `own`, by reading: M1's ask (a) red there too (12, held as here); ask (b) met ("Known issue was not recorded", 8), since the server's rows win whole and the delete stands whole; its proof of road red (2). m1's ask met (4 "not recorded"): her own delete lands over the retirement. Red beside it: its proof of road (2) and the three readings of the accepted corner (her tag's stamp, the wearing, what the note wears, 4 each), since on that road the wearing she put back is deleted again with her tag.

**Run and restored (17:53).** `git diff` and `git status --short` empty, no trace of the switch under `Sources`, `Tests` or `App`, nor in the rebuilt test binaries. The lost-reply filter, 55 tests in 7 suites:

| Run | Result line | Red |
|---|---|---|
| the throwaway build, nothing picked | "passed after 2.628 seconds with 116 known issues." | nothing |
| `own` | "failed after 2.507 seconds with 559 issues (including 86 known issues)." | the lost-reply pins, as due; this batch's two read below |
| **after the restore, rebuilt, no `--skip-build`** (17:53) | "Test run with 55 tests in 7 suites passed after 2.548 seconds with 116 known issues." | nothing; the same 116 by test. This is the committed code's line |

**What `main`'s road does with this batch's pins (`own`), every count as due:**

- **M1, the reply lost: (a) RED there too** (12, held as here): the tag and both wearings are dead at rest on both devices. **(b) MET** ("Known issue was not recorded", 8): the lane and the entry are gone with the tag, so the delete stands whole. Its only other red, 2, is its proof of road (nothing is known for an own upload). The reply heard: green, as here. So the lost tag is not this fix's; the half act is.
- **m1: its ask is MET** ("Known issue was not recorded", 4): her own delete lands over the retirement and the pointer goes. Red beside it, 14: its proof of road (2), and the three plain readings of the accepted corner (12), since there her tag ends on her delete's own stamp and **the wearing she put back is deleted again, so the note wears nothing**. Here it wears A's tag.

##### The runs

All on the committed sources and tests (`17f697a3e`; only this record since), on a binary rebuilt after the control's restore, `nice -n 10`, the machine's count of builds under 3 before each (it read 0 or 1), none after 17:58.

- **The lost-reply suites** (`LostReply|SentRowsTests|EchoCheckTests`, 17:53, no `--skip-build`, the first run after the restore): "Test run with 55 tests in 7 suites passed after 2.548 seconds with 116 known issues."
- **The suites that drive the engine, the tag fold's among them** (17:53 to 17:54; every type named `…Tests` in the 75 test files that name `SyncClient`, `FakeSyncServer` or make an engine, a scheduler or a janitor, 109 types matched whole, `PurgeSweepTeardownTests` apart): "Test run with 636 tests in 109 suites passed after 20.400 seconds with 118 known issues." The 116 and VX-1187's 2. Batch 5's list held one suite more; the whole run below holds every one. The count includes gated suites that were skipped: the cost and apply-profile measurements and `basicOfflineEditsConvergeOverTheRealServer`.
- **The randomized test, the default seeds** (in the same run, and again in the whole one), every invariant green: `coverage: folds 32 · stranding splits 35 · delete-then-remints 22 · rejects 17 · asked I3 50 · I4 42 · I5 11 · I6 29 · I7 28 · I8 28 · colours on unheard rows 2 · own uploads kept 3`. Batch 5's to the count.
- **The whole core run** (17:54 to 17:57; `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=8`, `--skip PurgeSweepTeardownTests`, no `--skip-build`): "Test run with 4880 tests in 683 suites passed after 147.782 seconds with 123 known issues." and, the MCP tests, "Test run with 956 tests in 166 suites passed after 27.494 seconds." 2 tests more than batch 5's, this batch's two pins. The count includes gated suites that were skipped, the real-server one among them. The 123, by ticket and by test:

| Ticket | Test | Issues |
|---|---|---|
| VX-1440, P-1334-4 | `aTagsDeleteUndoneAfterItsUploadWentUnheard` (this batch's) | 20 |
| VX-1440 | `aStallLeavesThePutBackTagRetiredIntoTheOtherDevices` (this batch's) | 4 |
| VX-1440, P-1334-1 | `aNotePutBackAfterADeleteWhoseReplyWasLostStaysPutBack` | 48 |
| VX-1440, P-1334-1 | `aBooksOwnCopyMadeAgainAfterItsUndoWentUnheard` | 4 |
| VX-1440 | `wordsUploadedElsewhereFromANoteDeletedAndPutBack` | 4 |
| VX-1436 | `wordsTypedElsewhereInAParagraphDeletedAndPutBack` | 8 |
| VX-1436 | `aParagraphWhoseDeleteWasCutBetweenTwoUploadCallsAndPutBack` | 4 |
| VX-1436 | `aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce` | 2 |
| VX-1437 | `aParagraphTypedInAPutBackNoteBeforeItsDeleteHasLanded` | 4 |
| VX-1437 | `aParagraphPutBackWhileItsNoteWasDeletedElsewhere` | 4 |
| VX-1407 | `aParagraphTypedElsewhereWhileTheNoteWasDeletedPutBackAndDeletedAgain` | 8 |
| VX-1407 | `aNoteDeletedAgainAfterOnlyItsOwnRowsDeleteWentUp` | 4 |
| VX-1407 | `aParagraphTypedElsewhereWhileTheNoteWasDeletedAndPutBack` | 2 |
| VX-1187 | `twoDevicesPrinceSeedsMeetingAtSignIn` | 2 |
| none named (the Castle pair, as in every batch) | `theGuardBitesOnALockOffTheVaultsDescriptorAndAStaleCopy` | 4 |
| none named (the Castle pair) | `theResidualCastleAlwaysAskWithOnlyAPassphraseAtTheLobbyHealsAtTheWords` | 1 |

  No other issue, no differing echo and no stray entry on any device of any suite.
- **`PurgeSweepTeardownTests` alone** (17:57, no `--skip-build`): "Test run with 4 tests in 1 suite passed after 4.137 seconds."
- **The last run of the batch, filtered, no `--skip-build`** (17:57, the lost-reply suites): "Test run with 55 tests in 7 suites passed after 6.060 seconds with 116 known issues."

##### Tests outside this batch's own that had to change

None: no assertion, no helper and no string of any earlier pin. The header of `LostReplyStructuralActTests` is deliverable 3's.

##### OWED to the orchestrator

1. **Neither app test build is owed by this batch:** no non-comment line under `Sources` changed (counted over the diff against `6d74c0a3e`: 0) and nothing under `App`.
2. The hosted suites, by TYPE name: batch 1's list as it stands (the Mac's, the phone's) and the real round. This batch adds none.
3. The first section's table can name the two pins now (its row for a note, a book or a tag put back). Not touched here: this batch appends only.

##### Found outside the batch (nothing done)

- **A fact for P-1334-4's choice (a), by reading, run by nobody: releasing `tag` alone does not make M1's act whole.** A gathering whose own rule named the tag is sent to the Trash by the same delete, and its row is a `reading`, which stays on the list. So with `tag` released the tag, its wearings, the lane and the entry stand, and that gathering goes back to the Trash, where one Put back returns it. It loses nothing for good, but she would press undo and get everything except that list. A gathering holds no memberships, so its own delete takes no family; whether it can be released with the tag is the question that belongs beside (a). M1's pin would show it at once: its plain line "the gathering goes the tag's way" turns red under a release of `tag` alone.
- **m1's ask does not survive (a) either, by reading:** in its script A's tag is the earlier-made, so with the put-back standing the ordinary fold retires her tag into A's and the pointer is then the right end, with a stall or without one. Whoever builds (a) re-reads that pin, and the standing one beside it, before taking a red there for a fault.
- **Three more places say the provisional pointer is always overwritten,** true but for this corner, and none was in this batch's three comments: the comment at B1 in `Sync/Repairs.swift` (`repairTagPathCollision`: "in this transaction or after a stall"); a second sentence in SyncSpec §7, the B1 bullet under `tag.path` ("a provisional state its own arriving row overwrites"), beside the one §3.5 already lists; and `notes/plans/vx-1186/design.md`'s B1 paragraph.

#### BATCH 6 — the orchestrator's line-by-line check (2026-12-24; no later round reads this batch)

Read against each of round 5's findings, the whole diff `6d74c0a3e..ed89953c8` under `Sources` and `Tests`:

- **Under `Sources`: doc comments only** (counted: no other line), all in `Sync/Merge.swift`, `isOwnDeleteMeetingAPutBack`'s doc. M1: it now says a tag has no way back, and that a tag's and a gathering's rows, like a note's, can each be one row of an act that then ends in half. m1: "no provisional pointer is ever uploaded" is gone; the doc says the reading holds in this transaction only and what a stall does. Both as dispositioned.
- **M1's pin, `aTagsDeleteUndoneAfterItsUploadWentUnheard`:** the delete goes through the door's own plan (`Queries.tagDeletionPlan`, asserted to list the gathering, the lane and the list entry) and `deleteTag` on an undo stack; the lost upload asserts what landed; the undo is the stack's own; the next sync asserts that exactly two rows were known for this device's own (the two readings that never died). Held, one ask to a known issue and only with the reply lost: the tag and both wearings stand (12); the lane and the entry are back exactly when the tag is (8). With the reply heard every ask is plain and green. It asks what the finding asked.
- **m1's pin, `aStallLeavesThePutBackTagRetiredIntoTheOtherDevices`:** the stall is a child whose parent's upload is held on the fake server; the first download asserts it stalled and retired her tag provisionally; held: her tag carries no pointer (4). Plain: where her tag, the other device's tag and the wearing she put back end. It records the accepted corner as dispositioned.
- **The suite's header** is corrected as dispositioned.
- **Run by the orchestrator from a fresh build** (17:59, no `--skip-build`; `--filter "LostReply|SentRowsTests|EchoCheckTests"`): "Test run with 55 tests in 7 suites passed after 3.158 seconds with 116 known issues." By test, counted from the run's own lines: VX-1440's 20, 48, 4, 4 and 4; VX-1436's 8, 4 and 2; VX-1437's 4 and 4; VX-1407's 8, 4 and 2.
- **The builder's lines:** the whole core at width 8, "Test run with 4880 tests in 683 suites passed after 147.782 seconds with 123 known issues." (the 116, the Castle pair's 5, VX-1187's 2); on `main`'s road, by its control, the tag is lost there too and the act is whole there.
- **Both app test bundles rebuilt on `ed89953c8`** by the orchestrator at `nice -n 10`: `Variorum` "** TEST BUILD SUCCEEDED **" (18:00:10 to 18:00:30), `VariorumMobile` "** TEST BUILD SUCCEEDED **" (18:00:30 to 18:00:51).

**From the builder, for P-1334-4's answer (by its reading, run by nobody):** with `tag` alone released, the gathering the delete had sent to the Trash is deleted again (its row is a `reading`), which her question already says; a gathering holds no memberships, so whether its row is released with the tag belongs to that batch's design. And m1's ask would not hold after a release either: in its script the other device's tag is the earlier-made, so the ordinary fold would rightly retire hers into it.

**To the closeout's comment pass and canon lines:** three more places say a provisional pointer is always overwritten: the comment at B1 in `Sync/Repairs.swift` (falsified by this effort; an implementer's hands), a second sentence in SyncSpec §7's `tag.path` bullet (the closeout's), and the B1 paragraph of `notes/plans/vx-1186/design.md` (another effort's record; left as written, named in the dated narrative).

### TURN 3 — the procedure, written before the turn (the orchestrator, 2026-12-24)

**What the standard walk can show, read before the turn and not assumed.** `Tools/WalkKit/first-run-walk.sh` uploads THREE `setting` rows on its set-up arm and nothing else: a fresh library bound to an account puts off its sample content until after the first clean round, and the dev scope's seed marks outlive a fresh library, so no note ever goes up (the walk's own comment at its server check; this morning's run of the release's first step read "data rows (setting + container): [{"n":3}]"). A round is a download and then an upload, so an upload comes back only in the NEXT round's download, and a next round needs a trigger: a write, the app coming to the front, the network returning. The walk quits its set-up instance seconds after the first round. **So the walk as written can show at most three `setting` rows compared, and may show none.** That would not be the evidence section 5 asks for in substance: the columns whose form could differ on the real server (a REAL, a timestamp, a position, a sealed text) are on `container`, `block`, `variant` and `container_block`.

**So the turn runs the walk with one soft step added,** in a scratch copy of the script that is the orchestrator's throwaway instrument (never committed; the walk's own text unchanged but for three things: its repository root set to the main checkout, where its server-read file lives; step X1 below; the comparison lines printed at the end). Nothing under `Tools/` changes.

- **X1, after the set-up arm's PASS and before the set-up instance quits:** Settings closed; File ▸ New Note through the menu's own item; words typed only when the walk's app is frontmost and a text area or a plain (never a secure) text field holds the keyboard; then the same twice more, each after the app has written the comparison line for the round before. Three notes, so the first note's rows are uploaded, come back clean and are compared, and so are the second's. X1 logs what it did and what it read, and NEVER stops the walk: if the keyboard is held by anything else, nothing is typed and the note's own rows still go up. This step is new and unrehearsed, which is why it is soft: a step of it that does not land makes the reading thinner and is said so; it cannot stop the walk or leave the account in a stopped state.
- **Then the walk goes on as written:** the set-up instance quits by identity, the join arm makes a fresh library and joins it to the account, which now holds three notes, so the join's first download brings real rows through the changed download loop on a fresh device; the end signs out, quits, and resets the test account to rest.

**What is read.** From the set-up arm's app log (the walk launches with the unified log mirrored to it): every line "N echoes compared (‹table n, …›), M differed" (the form after batch 7). **Wanted: `container`, `block`, `variant` and `container_block` each over 0 across the lines, and 0 differed on every line.** A line naming a differing column is the finding the check was built for: it stops the merge and goes to the record with the table and column names. No comparison line at all, or `setting` only: the reading is thin, said so, and another short turn is asked for after the step is mended. Beside it: the walk's own PASS for both arms on this branch's app.

**What the turn cannot show.** A lost reply against the real server (nothing in the turn cuts a reply; that road is the core suites'). A REAL with a fraction (objection O-2 stays open unless the turn happens to produce one).

**The shared dev library** goes aside whole by ONE rename before the walk and returns by the reverse rename after it, at zero instances both times, with the md5 of every file, the folder's inode and the Debug preferences compared (section 6a; the instrument's `before`, `aside` and `after` steps). The walk's own two libraries (the set-up arm's, which the walk itself renames beside the slot, and the join arm's, in the slot) are moved OUT to this effort's evidence folder before the shared one returns. The test account is `std`, by its label; the walk's own guards check it against the allow-list and refuse otherwise. Secrets are typed only by the helpers in `~/.variorum/bin`, never printed; captures are withheld by the walk's words guard; the comparison line carries counts, table names and column names, never a value.

### BATCH 7 — the Debug app's comparison line names its tables (a fresh `opus-implementer`; read line by line by the orchestrator)

**Why.** The line reads "N echoes compared, M differed" and names a table only when a row differs. A reading of 0 differed then cannot say WHICH tables were compared, and the real round's worth is exactly that (TURN 3 above).

**What it builds.** In `App/Variorum/Shared/SyncSession.swift`, inside the existing `#if DEBUG` block that wires `EchoCheckHook` and nowhere else: the one `notice` line gains a tally of the tables compared, in a fixed order (by table name), so it reads e.g. `7 echoes compared (block 2, container 1, container_block 2, variant 2), 0 differed` and, with none compared, `0 echoes compared, 0 differed`. The differing part (" · table: columns") stays as it is. Counts and names only, never a value; `privacy: .public` as today. Nothing under `Sources/` changes; the hook, the engine and every Release build are untouched.

**Required reading:** `CLAUDE.md` (the comments rule, the build rules) · `notes/SessionResiliencyProtocol.md` · this file's section 6 and D-10 in section 3.6 · `App/Variorum/Shared/SyncSession.swift` (the block and its doc comment) · `Sources/VariorumCore/Sync/EchoCheck.swift`.

**Deliverables.** One commit, pushed: the line, and its doc comment corrected in place to say what the line now carries. If the line's text is built by a small pure function, it gets a Swift Testing pin where the app's tests can reach it without a hosted run being needed now (the orchestrator runs no hosted suite for this batch; say which suite would cover it). Then `nice -n 10 xcodebuild build-for-testing` is NOT yours: the orchestrator rebuilds both app test bundles. You run `nice -n 10 swift build` only if you touched the package (you should not have). Open `#### BATCH 7 RECORD` under this brief FIRST (append only), with the diff's line count and the exact new format.

**Not in this batch:** any change to the hook's type, the engine, the walk, or any other log line.

#### BATCH 7 RECORD

**OPENED 2026-12-24. Not done by it, and owed to the orchestrator: both app test bundles rebuilt on the change; the line read from the running Debug app (turn 3). Started from `8321276ed`.** Nothing under `Sources/` is touched, no `xcodebuild` is run and no app is launched.

##### LIVE STATUS

This table is the state at the opening. What came out is appended below it, under "What landed"; nothing here is rewritten.

| # | Piece | Status at the opening |
|---|---|---|
| R | Required reading: `CLAUDE.md`, the resiliency protocol, this file's sections 1 to 8 with D-10 and section 6, TURN 3 and the brief, `SyncSession.swift`'s block and its doc comment, `EchoCheck.swift` | DONE |
| 1 | The line, inside the existing `#if DEBUG` block of `SyncSession.configure`, and the comment over it | NOT STARTED, design settled below |
| 2 | A check of the block's own text outside the app (a throwaway program, never committed) | PENDING |

**The format.** With rows compared: `7 echoes compared (block 2, container 1, container_block 2, variant 2), 0 differed`. With none: `0 echoes compared, 0 differed`. Tables in name order, each with its count of the rows compared (a table's differing rows are in its count too). The differing part is as before: `9 echoes compared (…), 1 differed · container: churn_accumulator, title`.

**No function and no pin, and why.** The text stays inline in the hook's closure: the brief keeps the change inside the one `#if DEBUG` block, and a function the app's tests could reach would have to stand outside it. So no suite covers the format. Its evidence is the throwaway run (piece 2), the app bundles' compile and turn 3's own reading.

##### What landed

**BATCH 7 IS CLOSED (2026-12-24, 18:10), as far as an implementer can close it. Still owed, to the orchestrator: both app test bundles rebuilt on `ad840afed` (no `xcodebuild` was run here, so the app has not compiled this change), and the line read from the running Debug app in turn 3.**

- **The change, `ad840afed`:** one file, `App/Variorum/Shared/SyncSession.swift`, 7 lines in and 3 out. Inside the `#if DEBUG` block, four lines of code in (three that build the tally, and the `notice` line rewritten). Outside it, only the comment directly over the block: three lines out, four in. The `#else` line, the engine's composition below it and everything under `Sources/` are as they were.
- **The format is the one written at the opening.** The tally is one more `privacy: .public` string holding table names and counts. No value can reach it: the hook hands over a table name and column names and nothing else.
- **The throwaway run.** The block was cut from the changed file by a script, beside `EchoCheckHook` cut from `EchoCheck.swift` (only the log's subsystem renamed, so no reader of the app's log meets these lines), compiled alone in Swift 6 mode with and without main-actor default isolation, and run with the unified log mirrored to the terminal, as the walk mirrors it. Its lines:

```
7 echoes compared (block 2, container 1, container_block 2, variant 2), 0 differed
0 echoes compared, 0 differed
4 echoes compared (block 1, container 2, setting 1), 2 differed · container: churn_accumulator, title · block: name
```

- **All 21 synced tables at once,** 12345 rows each: the line came out whole, 449 bytes with its time stamp.
- **Not pinned.** No suite covers this text; nothing would turn red if the format changed.
- **For turn 3's reader:** with rows compared, `echoes compared` is now followed by ` (` and not by a comma. A search for `echoes compared, ` finds only the lines where nothing was compared; search for `echoes compared`.
- **Rows:** the line FIXED (no red-on-old pin, by the brief: a log line's wording, not a bug). Nothing DISMISSED, nothing DEFERRED, no PROVISIONAL, no question. Captures: none, by the brief (no app launched). Nothing was found outside the batch.
- **Correction to the first bullet's count of the comment:** the comment over the block is two lines out and three in (its first line stands). With the code's one out and four in, that is the 3 out and 7 in.

#### BATCH 7 — the orchestrator's line-by-line check (2026-12-24)

The whole diff `8321276ed..8e233aba0` outside this record is one file, `App/Variorum/Shared/SyncSession.swift`, 7 lines in and 3 out: three `let` lines and the changed `notice` line, all inside the `#if DEBUG` block that wires the hook, and the comment over the block corrected in place. Read: the tally groups the echoes by table, orders by table name and joins "table count" pairs; with none compared the line is byte for byte the old one. Nothing under `Sources/`; the `#else` arm (no hook) untouched. The format has no pin (said by the builder: a function the tests could reach would have to stand outside the Debug-only block); it is evidence wiring, read in turn 3 from the running app. **Both app test bundles rebuilt on `8e233aba0`** by the orchestrator at `nice -n 10`: `Variorum` "** TEST BUILD SUCCEEDED **" (18:11:00 to 18:11:49), `VariorumMobile` "** TEST BUILD SUCCEEDED **" (18:11:49 to 18:12:12); the Debug app's binary carries the new line's text.

#### TURN 3 — two additions before the turn (2026-12-24)

- **The stage coordinator took the turn as written and said yes to the added step** ("A thin reading wouldn't be worth the turn"), for about 22:10, 25 minutes, claim `vx-1334`, account `std`. Turn 1 follows her answer on P-1334-4 or the night's last gap; turn 2 behind it.
- **Its one addition, for the scratch copy only (VX-1439: a posted click lost its release twice today, and the app then took no key):** the walk's one pointer click (the field focus before a secret is typed) is posted as a press, 150 ms, and its release, never as one click event; the left button's state is read after it and must read up; a held button gets one release at the press point and is read again, twice at most, and then the walk stops as at any other stop; before every secret is typed the button must read up; the added step types nothing while it does not. A guard before the launch refuses when the state cannot be read. Read-only checks done outside the stage: the reader answers "up"; the keyboard-holder and frontmost queries answer against another app; the copy passes the walk's own fixture self-test ("SELF-TEST: every guard fired as expected"). Nothing was pressed, launched or typed.
- **At a stop:** no reset, no rerun; the walk app signed out through its Account sheet; the shared library folder stays aside until the stage coordinator has spoken.

#### CLOSEOUT, piece 1 — the contract lines for the fix as built (the orchestrator, 2026-12-24; commit `87b01a3c6`)

Applied in place, one pointer each, to what section 3.5 lists: SyncSpec §3 (`sync_sent`), §4 (the check values before the call; a refused upload's order: the wait, the own-upload question, the straggler deferral, the merge; the convergence sentence), §5 (an incoming row that is the device's own earlier sending is not merged), §6 (a first row for the own earlier sending, with its four conditions and the one case that cannot be told apart; the Metadata, text and Tombstones rows point at it), §7 (B1's two sentences: a provisional retirement past a stall); AppSpec §7's local-only block. `Tools/canon-size` after it: "133204  total (harness limit 150000, headroom 16796)". **If she rules that a tag's undo stands (P-1334-4), the §6 first row's list, the Tombstones row and §7's two sentences change again, in that batch.** Still owed at the merge moment, on latest main, by the merging session: the dated entry and narrative in `notes/AppSpecRecord.md`, the `notes/QUESTIONS.md` entries for P-1334-1 to P-1334-4, the master plan's row.

#### From the coordinator of the window's efforts, 2026-12-24 at about 19:15 (recorded the same turn)

- **P-1334-4 waits for her prompt.** She takes a round of questions only when she says she is ready for one; the tag question is first on her short list, because her answer decides what merges and a sixth review round needs her word. Nothing in this effort's run changes meanwhile: the fix as built goes through its three hosted turns.
- **The corner "delete, put back, edits on another device" is being argued by two sides before anything is built for VX-1407's repair** (her choice of 2026-12-24; that effort's record holds her words). It is not a ruling on P-1334-1 to P-1334-4, and it does not touch this fix as built. At the coordinator's asking this effort gave the VX-1407 effort its cases for a neutral cases file: steps, what the released app does, what this branch does, where her words are, and the test that shows each; no rule proposed. They are the cases of this record's first section and of the ladder's rounds 3, 4 and 5, with VX-1436 and VX-1437.
- **Said back to the coordinator:** choices (a) and (b) of P-1334-4 both hold together with that argument running, with one precision: a tag is the case the argument is least likely to settle (no words, no Trash, a cure that does not wait for VX-1407's repair), so under (b) the tag still needs its own decision later, held on VX-1440. The recommendation stays (a).
- **Main moved with code** (`6ad788f43`, VX-1169, six files under `Queries`; the stage coordinator's trial merge into this branch was clean). It is merged into this branch AFTER turn 3, which runs on the app as built from `8e233aba0`; both app test bundles are rebuilt on the merged tip, and turns 1 and 2 and the gate's whole core run are run on it. Turn 3 stands at about 22:40.
- **Narrowed the same evening, and said to the coordinator:** the VX-1407 effort's side of that argument proposes a rule under which a delete of a note, a book, a tag or a paragraph is one row on the wire and what lies under it is each device's own bookkeeping. On paper that would lift this fix's fourth condition for all three parents, a tag among them, at the price of a change of the server's version marker; it is reasoned, not traced in code, and unread. So under (b) a tag is decided either by that larger rule, if she takes it and when it is built, or by the small change of (a); until one exists, a tag's undo after a lost reply is lost as on the released app. The neutral cases file holds this effort's thirteen cases beside that effort's, unchanged and named as this effort's.

#### The sync design review, and three errors of this effort's own (2026-12-24, 20:10)

She accepted a cold design review of row sync on 2026-12-24 (two readers who built none of it; the delete and put-back corner is its first chapter, tag deletion is read by name; the review's files and her words are in the planning record, not here). This effort's part in it is facts only: its cases file, frozen once the readers started, and corrections of fact on the readers' pages.

**Three statements in that cases file were wrong, and each contradicted or fell short of this record; they went to both readers as corrections.** They were written from memory on the evening of 2026-12-24 and not checked against this file first:

- **A book's own copy, undone and redone after a lost reply, on the released road:** the cases file said her redo is dropped whole and the book holds the original. Not so: the book holds neither the note nor its copy until the copy is put back, exactly as on this branch, because `merge` lets a delete mark made on the device ride over the server's live row (`Sync/Merge.swift`, the overlay under `var merged = server`). The ladder's round 2 had said it (m2: "`main` the same"). So that case is the released app's behaviour and does not arise with this fix; nothing in this record changes.
- **An act taken back after a lost reply, on the released road:** the cases file said her undo is dropped and the note shows the server's state. By the same lines, neither her act nor her undo stands (after a merge taken back the note shows neither the merged paragraph nor its two originals). This is what batch 2 measured on this branch's round-1 state ("M1, all 6 cells red"); it has not been run on the released road itself.
- **The second road to VX-1437's end state** was described without its first step (the paragraph's own delete had lost its reply). Batch 3's record has it whole.

**The lesson, kept for the closeout:** a "today" line about the released road is quoted from this record's control runs or marked as read from `merge`'s own lines; "the server's row wins every row" is not a true summary of `merge` (a local delete mark rides, a differing text is rescued, a fold pointer rides).

#### TURN 3 — the stage coordinator's further terms, carried in the scratch copy before the turn (2026-12-24, 23:45)

Turn 3 fell from about 22:40 (the stage's order changed for another effort's allowance) and stands at about 0:12 on 2026-12-25, 25 minutes, claim `vx-1334`, the app as built from `8e233aba0`. Her ruling R-1334-3 arrived meanwhile, so the fix as built is what the turn reads and turn 1 runs once. Four terms were added by the stage coordinator and are in the copy; it passes the walk's own fixture self-test with them, and nothing was pressed or launched:

1. **The one pointer click:** press, 150 ms, release; the button read after it; one release and a second read, twice at most, then a stop (already recorded above).
2. **A banner or a prompt over the click point:** the copy asks the VisualWalk helper `vis-foreign` (compiled beside the copy) whether a window of another process covers the point; hands off, looking once a second for up to 30 seconds; then a stop, never a click through it. Every other act is an accessibility press with no screen point.
3. **"Her app is running" can be a false match** (the guard matches command lines, and another tab's command can carry her app's path): one plain listing of what matched, each pid with its program and never a command line; only when none of them is her app, the same check once more. Someone at the machine is never looked at twice.
4. **The clipboard.** The standing walk's set-up arm presses the app's own Copy on the twelve-words look, and its helper reads the clipboard, writes the words to a mode-600 file and clears it: the walk's design since VX-510, on the test library of an allow-listed test account that the walk's last leg resets. The stage coordinator ruled: run the standing arm as it is (changing its custody steps would be the greater risk). Added in the copy: what stands on the clipboard is saved aside as text right before the Copy's press (mode 600, in the session's scratch folder, outside every repo, never read or printed; saved again if the clipboard moved during the save), put back right after the stash and verified against the side file, which is then removed; if the clipboard moved after the stash's clear, the newer text is hers and stays; at a stop the put-back comes first, which takes the words off the clipboard. Tried once outside the stage on the clipboard as it stood (plain text, 2 bytes): saved, put back, verified, the side file gone, its kinds and sizes unchanged; and the moved-after-the-clear branch left the newer text.

The seat passes to a second lead right after this turn's result is recorded (`notes/plans/vx-1334/orchestrator-handoff.md`); at a stop it does not pass until the shared library folder is back.

### TURN 3 — the result: the real round on the real server (the orchestrator, 2026-12-24 23:56 to 2026-12-25 0:02; claim `vx-1334`, 5 and a half minutes of 25)

**Run:** the scratch copy of `Tools/WalkKit/first-run-walk.sh` (above), account `std`, this branch's Debug app as built from `8e233aba0`, production at marker 16, the shared dev library standing aside. Every guard held in the dry run first.

**The walk's own closing line:** "first-run-walk PASSED for 'std' (arm 'both'; captures and log: …/first-run-walk/run-20261225T065716Z-std)." Both arms: the set-up arm ("the sheet confirmed, the row Synced, the server holds the vault, the proof, a cursor and rows") and the join arm on a fresh library ("the sheet confirmed, the row Synced, one device cursor more, the account's lock unmoved"); then signed out, quit, zero instances, and the test account reset to rest by the walk's last leg ("AT REST — the account exists, confirmed as it was, vaultless and rowless").

**The added step landed whole:** four notes made through File ▸ New Note, two paragraphs typed into each, every time with a text area holding the keyboard. At the walk's cleanup the server held, for the account: "data 37 (container 4, block 8, variant 8, commit_point 6, container_block 8, setting 3)".

**THE READING — the Debug app's comparison lines, set-up instance, in order, from the app's own log:**

`3 echoes compared (setting 3), 0 differed` · `0 echoes compared, 0 differed` · then, three times over, `3 echoes compared (block 1, container_block 1, variant 1), 0 differed` · `4 echoes compared (block 1, container 1, container_block 1, variant 1), 0 differed` · `2 echoes compared (commit_point 2), 0 differed` · and a last `3 echoes compared (block 1, container_block 1, variant 1), 0 differed`.

**Thirteen lines, 33 rows compared, 0 differed on every line:** `setting` 3, `block` 7, `container_block` 7, `variant` 7, `container` 3, `commit_point` 6. So a row this device sent, read back from the real server, has the same check value as the row the device holds, for a note's row (with its whole-valued REAL, its timestamps and its sealed title), a paragraph's, a take's (its sealed text), a placement's (its position key) and a savepoint's. That is what D-10 was built to show and what section 5's evidence 5 asks; the join instance wrote `0 echoes compared, 0 differed`, as a first download on a fresh device should, and its download of the account's rows ran through the changed download loop.

**What it does not show** (unchanged): a lost reply against the real server (nothing in the turn cuts a reply; that road is the core suites'); a number with a fraction (O-2 stays open: no row here carried one); the tables the four notes did not touch (`reading`, `reading_post`, `tag`, `post_tag`, `edge` and the rest).

**The shared dev library:** set aside whole by one rename at 23:56:47 and returned by one rename at 0:01:30 to 0:01:33, at zero instances both times: "dev slot returned, 263 files equal, inode 198725396 as before" (the md5 list of every file identical). The walk's own two libraries were moved out to this effort's evidence folder first.

**What DID notice the swap: the Debug app's preferences,** one domain for whatever library stands in the slot, partly keyed by the slot's NAME. The walk's app, on its own fresh library, emptied `openNotes.remembered.ids` and `openNotes.remembered.recency` (eleven entries each), moved `IdleCommitSweepMark.Variorum-dev`, rewrote `variorum.backup.log` and added eight keys of its own (four `currentBlock.…`, four `variorum.…`). Restored from the export made before the turn, the eight extra keys deleted: 0 lines differ, and the export's md5 equals the one before. **For anyone giving a study a library of its own by a rename in that slot: the library's files come through untouched, the preferences do not unless they are exported before and restored after.**

**The clipboard:** saved aside right before the words' Copy, put back right after the stash, verified against the side file, the side file removed; its kinds and sizes as before; its generation went from 618 to 621 (the app's Copy, the stash's clear, the put-back). No click needed a second release; no window covered the click point; the author check never refused.

**Captures:** every capture was withheld by the walk's words guard ("the pid stopped answering mid-scan"), as at this morning's release step; the evidence is the two logs.

### THE SECOND LEAD — the seat taken, main merged in, the merge gate corrected (the orchestrator, 2026-12-25)

**The seat.** A second lead holds this effort since 2026-12-25 at 00:06, from the handoff `notes/plans/vx-1334/orchestrator-handoff.md`. Verified at the takeover, not trusted: the worktree clean and level with origin at `e6437f5a4`; turn 3's result as recorded above; the shared dev library folder standing in its slot on the recorded inode with no set-aside copy beside it; no revert in flight (`grep -rlE 'VX1334_REVERT|THROWAWAY REVERT' Sources Tests App` finds nothing); nothing of this effort building or running; no stage claim of this effort held. The window's one `Sync/` slot and the claim name `vx-1334` stay with the effort; the stage coordinator has been told.

**Main merged in:** `178c0cd14`, a merge commit, no conflict. Main brought twenty files under `Sources/VariorumCore/Queries`, `Sources/VariorumMCP` and the app's MCP pane and tutorial seeder (VX-1169's reads); nothing under `Sources/VariorumCore/Sync` or `Persistence` moved. `git diff origin/main HEAD -- Sources App Tests` is now exactly this effort's change.

**THE MERGE GATE, CORRECTED (2026-12-25, with the stage coordinator's agreement).** As planned until now it was the Mac suites that drive real rounds (35 types, 214 tests), the phone suites (8 types, 27 tests) and the whole core run. Asked by the stage coordinator which run is the merge gate, the orchestrator checked that list against the closeout's rule (the Mac run covers the suites that exercise every changed SOURCE file, not only those whose test files changed; when in doubt, grep the tests for the changed types). **It was short.** A grep of the Mac tests for the changed types and seams (`SyncSession`, the scheduler's status, the engine, the export, the classifier) finds sixteen more files outside the 35: `FirstRoundConfirmTests`, `IAAndTrashShapeTests`, `MCPWillLockRoadRouteTests`, `Phase8ServicesTests`, `Phase9cAuthWiringTests`, `PreDesignLandingsRouteTests`, `SyncLockedRowTests`, `SyncOutOfDateFaceTests`, `SyncProgressRowTests`, `SyncRetryingRowTests`, `SyncStalledRowTests`, `TierAndOnboardingTests`, `TutorialNewRoadChapterTests`, `U2WordsTests`, `WhatsNewWaitsAfterAdoptionTests`, `WordsLedgerCarryRoadTests`; and the branch's local migration runs under every hosted test that opens a library, which no grep of names lists. On the phone two more name a changed type: `MobileProtectionDoorsTests` and `MobileProtectionScreenTests`. A change to the sync engine and a migration is the case the rule's "when in doubt" names. **So the gate is:**

1. **The whole Mac target, with the test app in front, in four parts** (`Tools/hosted-run-parts run --claim vx-1334 --release`), IN PLACE OF turn 1, which it contains. Read as the skill's "Reading a gate" has it: each part's own line and `graph table:` line, the summary line, "verdict: held the front"; the tests the in-front road skips run in a normal-host pass beside it.
2. **The phone suites, ten types:** the eight of section 6a's turn 2 and the two above, on a simulator of this effort's own.
3. **The whole core run** at `SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`, on the stage coordinator's line, beside no hosted run.

It runs ONCE, on the commit the ready line names. Another effort's run is likely to merge first; main then comes in once more, both bundles are rebuilt on it, and the gate runs after that. Section 6a's rule for the shared dev library stands for all of it: a test runner's host is inert, so no hosted run opens or moves it, and no app built from this branch ever opens it. A red in any of these goes to the stage coordinator as red, with the names.

**The stage coordinator's terms for builds and tests, as confirmed to the second lead (2026-12-25):** Debug; `nice -n 10`; `-jobs 4` (`swift test -j 4`); one of this effort's at a time, builder and lead together; start only when two or fewer are running on the machine (`ps -axo command | grep -cE '^/Applications/Xcode.*/usr/bin/(xcodebuild|swift-build|swift-test)'`); NONE from 2:55 until the quiet part is lifted in writing, and the lead's yes, the builder included, is owed at the 20-minute word before it; existing build folders only.

### BATCH 8 — the closeout's final comment pass (a fresh `opus-implementer`; comments only; read line by line by the orchestrator)

**What it is.** The last pass over the comments of every file this effort touched, plus three comments in files it did not touch and falsified or found stale. NO code line changes: not a statement, not a string literal (a known issue's words and an expectation's message are code), not an attribute. The ladder is closed; a change of behaviour here would reopen it.

**Required reading, in full:** `CLAUDE.md` and its loaded canon, above all "Comments in code (VX-1141)" · `notes/SyncSpec.md` (whole: the pass corrects comments under `Sync/`) · `notes/SessionResiliencyProtocol.md` · this file's FOR A LATER READER, sections 3.6, 4 and 6, "LADDER ROUND 5, THE LAST", BATCH 6's "Found outside the batch" and the orchestrator's check under it, BATCH 2's and BATCH 4's "Found outside the batch", and "CLOSEOUT, piece 1". Code: every file in the list below, whole.

**The files.** `git diff --name-only origin/main HEAD -- Sources App Tests` (27 files: this effort's whole change), and these three besides: `Sources/VariorumCore/Sync/Repairs.swift`, `Sources/VariorumCore/Persistence/StorePlaintextExport.swift`, `Sources/VariorumCore/Sync/SyncScheduler.swift`.

**Deliverables, each its own commit, pushed; open `#### BATCH 8 RECORD` under this brief FIRST with a LIVE STATUS table (append only), and write into it the commit you started from (`git rev-parse HEAD`).**

1. **The three named comments, corrected in place:**
   - `Sync/Repairs.swift`, the comment at B1 in `repairTagPathCollision` ("a provisional state the rival's own arriving row overwrites, in this transaction or after a stall"). Since this effort that is untrue past a stall in one case: when the rival's own arriving row is this device's own earlier delete of a tag it has since put back, the retirement stands as a change made since and is uploaded (SyncSpec §7's paragraph on repairs and echo suppression has the sentence as it now stands; ladder round 5, m1). Say what is true now, with one pointer.
   - `Persistence/StorePlaintextExport.swift`, the type's doc: "so 13x's open door can reconcile a re-opened export" and "the open door's reconciliation step". No road opens an export as a store. Say what is true of why the export keeps `sync_version` and `owner_id` and of what recreating the local tables is for, as `LocalMachineryRecreation`'s own doc now says it (batch 4 corrected that twin: ladder round 3, n2); if the code gives no reason you can trace, say only what the export does.
   - `Sync/SyncScheduler.swift`, `Status.pushDeferredCount`'s comment ("because their referents never arrived"): it names one of the count's reasons. The count's home is `PushReport.deferred`'s doc in `Sync/SyncEngine.swift` (D-7); make this site true and point at that home, without restating the list.
2. **The sweep of the 27 files, by CLAUDE.md's comment rule.** A comment states what is true NOW and why it must stay so, plus at most one pointer. Out of code comments: dates; her verbatim words; ladder, round, batch and finding ids ("round 2", "B1 of the ladder", "batch 3", "M1"); tombstones for deleted code; status words; counts or caller inventories no pin derives; line-number pointers; future tense about plans; an amendment appended under a superseded sentence (merge them into one true sentence). A provisional or ruling id (`P-1334-1`, `R-1334-1`), a ticket number or a `notes/` path is a pointer; one per comment. One home per rule: where two sites state the same rule, the pure rule's doc (or SyncSpec) keeps it and the other points. **Test ORACLE explanations are always necessary and are never stripped or shortened:** a test's account of its script, of what each side holds and of why an expectation is the right one stays whole; only what the rule bans leaves it (a date, a round id, her words).
3. **The repo-wide grep for what this effort falsified,** over `Sources`, `App` and `Tests` (comments only): a provisional retirement said to be always overwritten; a refused upload said always to carry newer server state; an own delete said always to win over a put-back, or a tombstone said always to win, with no exception named; the local-only tables counted or listed by hand; a "latest migration" named by hand. Correct each in place, or record why it stands. `notes/plans/vx-1186/design.md` is another effort's record and is left as written.
4. **The proof that only comments changed:** `Tools/comment-only --base <the commit you started from> Sources App Tests` must say so for every changed file; paste its output into the record. Read `Tools/comment-only --help` first.
5. **Runs, under section 6 and the terms in "THE SECOND LEAD" above** (count the machine's builds before each start; nothing started after 2:45; stop by your own pid at the orchestrator's word): `nice -n 10 swift build --build-tests -j 4`, then `nice -n 10 swift test -j 4 --filter "LostReply|SentRowsTests|EchoCheckTests"` WITHOUT `--skip-build`. Expected, to the count: "55 tests in 7 suites", "116 known issues". No `xcodebuild` of any kind: the app's compile of `App/Variorum/Shared/SyncSession.swift` is the orchestrator's.

**Not in this batch:** any line of code; any test's behaviour, name or known-issue words; anything under `notes/` but this batch's own record; the reviewers' files; `merge`'s body; the repairs' rules.

**The record:** LIVE STATUS first; per file, what was corrected (the claim that was false or banned, in a few words) or "read, nothing to change"; the grep's hits and what was done with each; the tool's output; the two run lines; anything found outside. Your final message is a short summary pointing at the record. **The environment traps: this file's section 6, binding verbatim.**

#### BATCH 8 RECORD

**Not done, and owed to the orchestrator:** the app was not compiled (`App/Variorum/Shared/SyncSession.swift` changed, comments only) and no hosted suite ran. The hosted suites that read source TEXT were checked by comparison only (below, "The runs"). Everything else in the brief is done.

**Started from `ec06570e225be24df73071b67f8f23c1c9a2b269`, 2026-12-25 at 0:12.** Comments only. The table is append-only: a later line on a piece supersedes the earlier one.

##### LIVE STATUS

| When | Piece | State |
|---|---|---|
| 0:12 | The brief, SyncSpec, the resiliency protocol and the named record sections | read, whole |
| 0:12 | 1. The three named comments | NOT STARTED |
| 0:12 | 2. The sweep of the 27 files | NOT STARTED |
| 0:12 | 3. The repo-wide grep | NOT STARTED |
| 0:12 | 4. `Tools/comment-only` | NOT STARTED |
| 0:12 | 5. The build and the filtered run | NOT STARTED (nothing starts after 2:45) |
| 0:13 | 1. The three named comments | DONE (this commit): `Sync/Repairs.swift` at B1, `Persistence/StorePlaintextExport.swift`'s type doc, `Sync/SyncScheduler.swift`'s `pushDeferredCount` |
| 0:20 | 2. The sweep: the production files but `Migrations.swift` | DONE (this commit): `SyncSession`, `LibraryClassifier`, `LocalMachineryRecreation`, `Merge`, `PurgeFamily`, `SyncEngine`, `SyncSchema`; read, nothing to change: `SyncSentSchema`, `EchoCheck`, `SentRows`, `SyncRowDigest` |
| 0:23 | 2. The sweep: `Migrations.swift` | DONE (this commit) |
| 0:25 | 2. The sweep: the fifteen test files | DONE (this commit): `LostReplyChangeTests`, `LostReplyEdgeTests`, `LocalMachineryRecreationTests`, `MigrationTests`, `PlaintextExportImportTests`, `SyncTestHarness`; read, nothing to change: the other nine |
| 0:26 | 3. The repo-wide grep | DONE (this commit): seven comments in seven files, five of them outside the 27; the hits are listed below |
| 0:28 | 5. The build and the filtered run | DONE, and run again at 0:29 on `712e4a52b` after the last comment change: both lines below |
| 0:30 | 4. `Tools/comment-only` | DONE on `712e4a52b`: YES, 22 files (output below) |
| 0:31 | The record | DONE (this commit). BATCH 8 is closed on the builder's side |

##### 1. The three named comments

- **`Sync/Repairs.swift`, B1:** said the rival's arriving row always overwrites the provisional retirement. It now says: in this transaction or after a stall, with the one exception past a stall (the row is this device's own earlier delete of a tag it has since put back: the tag is still queued, so the retirement stands as a change made since and is uploaded). One pointer, SyncSpec §7.
- **`Persistence/StorePlaintextExport.swift`, the type's doc:** the "open door" that would reconcile a re-opened export is gone. What the code shows: every synced table travels with every column, `sync_version` and `owner_id` among them, and the app reads neither back (the import reads content only; the one other reader is `LibraryClassifier`, which asks only that the columns exist). So the doc gives no reason for keeping them; it says what the export does. Recreating the local tables is for whoever opens an export as a store, which the app never does. Two more false or banned things in the same doc: a hand list of the local tables, and "the device identity … never in the library file" (it is in the protection record, a table the export drops). The file's four other comments lost their batch and ladder ids.
- **`Sync/SyncScheduler.swift`, `pushDeferredCount`:** says what the number counts and sends the reader to `PushReport.deferred` for why.

##### 2. The sweep, file by file (the 27)

| File | What was corrected |
|---|---|
| `App/Variorum/Shared/SyncSession.swift` | Phase, batch and ladder ids, her words, what earlier builds did (the paste-in, the bridge's closure, the earlier quit). `roundsHeld`'s doc named two of the three roads that ask it; it names `roundNow()` too |
| `Persistence/LibraryClassifier.swift` | Phase, ladder and corner ids; "§14.13's reconciliation"; the staged read's measurement kept, in the present |
| `Persistence/LocalMachineryRecreation.swift` | The header said the DDL is restated from the migrations; four tables are, the others share their schema file's one value. Phase and corner ids out |
| `Persistence/Migrations.swift` | Every migration's comment rewritten as what it adds, why it is shaped so, its backfill and whether it is a lockstep event with its marker. The reason a local index or a local-only table is not one is said once, at the top. Out: deploy history, her words, dates, measurements of the earlier state (the FK indexes' one is kept). Untrue before: `v1_core` "AppSpec §7 verbatim"; "both mean match-all" of a NULL rule; an arrival's reason "NULL on member rows" (a seat carries it) |
| `Persistence/SyncSentSchema.swift`, `Sync/EchoCheck.swift`, `Sync/SentRows.swift`, `Sync/SyncRowDigest.swift` | read, nothing to change |
| `Sync/Merge.swift` | The ride's comment (four passes laid over one another) is one account. In this effort's own docs the second and third ticket pointers left (VX-1436, VX-1407, a repeated VX-1440); each cost stays said in words |
| `Sync/PurgeFamily.swift` | Phase, batch and ladder ids; "the arm was liveness-conditional" is now why the live arm exists |
| `Sync/SyncEngine.swift` | Phase, review and ladder ids throughout. Untrue before: the pull window's reason (the server no longer re-sorts the whole feed per call), "retry/backoff hardening is Phase 12", "`chunk` … is what the reject path merges from" (it merges the current local row; the chunk is what the record of what was sent is taken over), "one marker read per empty pull" (two). `PushReport.deferred` says that a row an earlier purge took is counted there too. The reload's doc says what it is for. `refusalMustWait` lost its second pointer (P-1334-B2-1); its reason stands |
| `Sync/SyncSchema.swift` | Phase, unit and design ids. Untrue before: the re-auth refusal named `sync_purge_execute`, which asks for none; `SyncEngine.reonboardFromAccount()` is `PurgeJanitor`'s; the trust boundary "Phase 14 has not closed yet"; the local-only set as "exactly the schema minus the synced registry" (with the derived and the grants families it is) |
| `EchoCheckTests`, `LostReplyParagraphTests`, `LostReplyStructuralActTests`, `SentRowsTests`, `SyncSentSchemaTests`, `SyncRowDigestTests`, `TagPathFoldSoakTests`, `WireShapedTransport`, `WireShapedTransportTests` | read, nothing to change |
| `LostReplyChangeTests`, `LostReplyEdgeTests` | Three sentences about what VX-1279 and VX-1407 will do are now their pointers; the provisional retirement is overwritten "later in this same download". Every account of a script stands |
| `LocalMachineryRecreationTests`, `MigrationTests`, `PlaintextExportImportTests`, `Support/SyncTestHarness` | Dates, batch, ladder and phase ids, "A JUSTIFIED EDIT, the ritual", what a pin used to be called. In the harness: a device's identity is the protection record's (it said the Keychain item's) |

##### 3. The repo-wide grep (comments under `Sources`, `App`, `Tests`)

- **A provisional retirement always overwritten:** `Repairs.swift` (above) and `LostReplyEdgeTests`. `Sync/TagFold.swift`, `settleClassColour`: "neither carried nor spent until its own arriving row has landed" now says "in this transaction", which is as far as the code remembers it. Left: `TouchedRows.provisionalTagIDs` and `merge` already say "in this transaction"; `TagFoldWriteSideTests`' five accounts are each true of their own script.
- **A refused upload always carrying newer server state:** `Sync/SyncTransport.swift`, `SyncPushOutcome` ("so the client can merge"): now settled by `meetServerRow`, merged or kept over. `Sync/ApplyProfile.swift`, the row loop ("then merge"): the same. Left: `PurgeJanitor.reonboardFromAccount` ("server-newer rows CAS-reject and merge") is true after a reload, which forgets what was sent; `FaultInjectionSyncTests` and `SyncPushTests` are true of their scripts.
- **An own delete, or a tombstone, always winning:** `merge`'s own table and overlay are true of `merge`, which is entered only for what is news. Left: the test headings in `SyncMergeTests` and `SyncRepairTests`; the editor's two "under tombstone-wins" sentences (an editor-seam folder, and true: another device's delete).
- **The local-only tables counted or listed by hand:** `Operations/OwnerIdentity.swift` (what the reload clears), `StoreRestoreDrillTests`, `SyncTestHarness`, `StorePlaintextExport`, all pointing at the set now. Left: `MCPGrantSchema`'s "Four local-only tables, born in ONE migration" is about that migration.
- **A latest migration named by hand:** none. The three hits (`LineageReadP1Tests`, `PlaintextExportImportTests`, `PlaintextExportBringInRoadTests`) name a migration for what it adds, or say "the last" of whatever the list holds.

##### 4. The proof (on `712e4a52b`)

```
comment-only: base ec06570e225b (ec06570e225be24df73071b67f8f23c1c9a2b269) · tip 712e4a52b104 (HEAD) · paths: Sources App Tests
SAME        App/Variorum/Shared/SyncSession.swift (lines 531 → 507)
SAME        Sources/VariorumCore/Operations/OwnerIdentity.swift (lines 177 → 177)
SAME        Sources/VariorumCore/Persistence/LibraryClassifier.swift (lines 306 → 300)
SAME        Sources/VariorumCore/Persistence/LocalMachineryRecreation.swift (lines 104 → 101)
SAME        Sources/VariorumCore/Persistence/Migrations.swift (lines 1695 → 1382)
SAME        Sources/VariorumCore/Persistence/StorePlaintextExport.swift (lines 93 → 87)
SAME        Sources/VariorumCore/Sync/ApplyProfile.swift (lines 70 → 70)
SAME        Sources/VariorumCore/Sync/Merge.swift (lines 396 → 369)
SAME        Sources/VariorumCore/Sync/PurgeFamily.swift (lines 510 → 505)
SAME        Sources/VariorumCore/Sync/Repairs.swift (lines 1355 → 1359)
SAME        Sources/VariorumCore/Sync/SyncEngine.swift (lines 1355 → 1343)
SAME        Sources/VariorumCore/Sync/SyncScheduler.swift (lines 476 → 476)
SAME        Sources/VariorumCore/Sync/SyncSchema.swift (lines 851 → 820)
SAME        Sources/VariorumCore/Sync/SyncTransport.swift (lines 252 → 253)
SAME        Sources/VariorumCore/Sync/TagFold.swift (lines 372 → 372)
SAME        Tests/VariorumCoreTests/LocalMachineryRecreationTests.swift (lines 128 → 127)
SAME        Tests/VariorumCoreTests/LostReplyChangeTests.swift (lines 608 → 608)
SAME        Tests/VariorumCoreTests/LostReplyEdgeTests.swift (lines 963 → 963)
SAME        Tests/VariorumCoreTests/MigrationTests.swift (lines 598 → 572)
SAME        Tests/VariorumCoreTests/PlaintextExportImportTests.swift (lines 396 → 394)
SAME        Tests/VariorumCoreTests/StoreRestoreDrillTests.swift (lines 129 → 129)
SAME        Tests/VariorumCoreTests/Support/SyncTestHarness.swift (lines 375 → 369)
comment-only: YES — 22 changed Swift file(s), each identical with comments stripped
```

##### 5. The runs (0 builds running on the machine before each)

- `nice -n 10 swift build --build-tests -j 4`: exit 0, "Build complete! (68.49 sec)" at 0:28; again after the last comment change, "Build complete! (4.83 sec)" at 0:29.
- `nice -n 10 swift test -j 4 --filter "LostReply|SentRowsTests|EchoCheckTests"`, no `--skip-build`, on `712e4a52b`: **"Test run with 55 tests in 7 suites passed after 2.652 seconds with 116 known issues."** The first run, at 0:28, gave the same counts; by ticket named, VX-1440 80, VX-1436 14, VX-1407 14, VX-1437 8.
- Beside the brief, since the waiver covers compiled code only: the core suites that read source text (`MCPProviderNeutralityTests`, `MCPWireNeutralityTests`, `MCPTagDeletionHersAloneTests`, `OutflowRetirementTests`, `UndoLabelVocabularyTests`, `NoteMemorySeamSourcePinTests`, `SQLiteMemoryStatisticsSourcePinTests` and four more by name), before the last comment change: "Test run with 9 tests in 3 suites passed after 17.947 seconds." and "Test run with 37 tests in 8 suites passed after 1.811 seconds."
- The hosted ones were not run. Every string literal of the 185 test files that read a file was counted in each changed production file before and after; read through, none that appeared or vanished is one a source scan looks for there. The gate runs them.

##### Found outside the batch (nothing done)

- **Two expectation messages are stale, and a message is code.** `StorePlaintextExportTests`: "the sync columns ride (§14.13's reconciliation for 13x's open door)"; no such door exists. `TagFoldWriteSideTests/anOldFoldsSurvivorBeforeItsTombstone`: "nothing provisional is ever queued", true of its script and no longer true in general.
- **`Sync/Repairs.swift` and `Sync/SyncScheduler.swift` keep ladder ids and dates in other comments** (13 lines and 4), and `SyncTransport.swift`, `TagFold.swift`, `ApplyProfile.swift` and `OwnerIdentity.swift` some phase or batch ids. Only one comment of each was in this batch.
- **`MigrationTests/everySyncedTableCarriesSyncVersionDefaultZero`** checks four local-only tables by a hand list in code; the comment now sends the reader to `SyncSchemaTests`, which walks the whole set.
- No comment was left because its truth could not be settled.

#### BATCH 8 — the orchestrator's verification, and THE ARCHITECT'S RULING: the pass is narrowed (2026-12-25 00:34)

**Verified, not trusted:** the tree clean and pushed at `f6e3b6491`; `Tools/comment-only --base ec06570e2 Sources App Tests`, run by the orchestrator: "comment-only: YES — 22 changed Swift file(s), each identical with comments stripped". The builder's filter run: "Test run with 55 tests in 7 suites passed after 2.652 seconds with 116 known issues."

**Read line by line by the orchestrator, and found true:** the pass's changes in `Sync/Merge.swift`, `Sync/Repairs.swift` (B1), `Sync/SyncScheduler.swift`, `Sync/SyncTransport.swift`, `Sync/TagFold.swift`, `Sync/ApplyProfile.swift` and `Operations/OwnerIdentity.swift`, with the names they rely on checked in the code (`meetServerRow`, `textIsTheOnlyDivergence`, the per-transaction `provisionalTagIDs`). **NOT read by anyone but the builder:** `Sync/SyncEngine.swift`, `Sync/SyncSchema.swift`, `Sync/PurgeFamily.swift`, the four `Persistence` files (`Migrations.swift` alone 1,125 changed lines: every migration's comment rewritten), `App/Variorum/Shared/SyncSession.swift` and the seven test files.

**The ruling.** The pass as built is 4,694 diff lines (1,124 in, 1,581 out). Most of it rewrites comments this effort neither wrote nor made untrue. The ladder is closed, so no review round reads a comment pass: its only check is one line-by-line read, and a read of that size cannot be done with care beside the gate and the closeout. A comment nobody has checked is worse than a comment known to be old, and a migration's comment is where a wrong sentence costs most. **So the pass is NARROWED to this effort's own duty, and BATCH 9 builds the narrowing:**

- **(a) KEPT: a comment change on a line this effort itself added or changed** (the lines `git diff -U0 origin/main ec06570e2` shows as added). Its own comments leave clean by the comment rule.
- **(b) KEPT: a correction of a sentence this effort made untrue,** wherever it stands: the three named in BATCH 8's brief (for `StorePlaintextExport.swift`, the named stale sentences of the type's doc only) and what deliverable 3's grep found (`SyncTransport.swift`, `TagFold.swift`, `ApplyProfile.swift`, `OwnerIdentity.swift`, `StoreRestoreDrillTests.swift`, and any other the BATCH 8 RECORD lists under that grep).
- **RESTORED to `ec06570e2`'s text, byte for byte: every other comment the pass changed,** the rewrite of `merge`'s ride comment among them (read and found faithful, but older than this effort and not made untrue by it).

Nothing is thrown away: the wide pass stays in this branch's history (`5575e7b55`..`712e4a52b`), and the wider sweep of these files' older comments becomes a ticket for the comment rule's own run, with a review of its own, minted at the closeout and named in the handoff. **This narrows the closeout's final comment pass as the phase skill words it** ("the touched files' comments are reduced to what is necessary"): it is said to the author as a decision made for her, in the handoff's checklist.

### BATCH 9 — the comment pass narrowed (a fresh `opus-implementer`; comments only; read WHOLE by the orchestrator)

**What it is.** Mechanical: bring the 22 files BATCH 8 changed to the state the ruling above describes. No new wording is written here, with one exception: where a kept change and a restored one meet inside one comment block and the block would not read as whole sentences, restore the WHOLE block to `ec06570e2` and list it in the record (do not write a third wording).

**Required reading:** `CLAUDE.md` ("Comments in code (VX-1141)") · `notes/SessionResiliencyProtocol.md` · this file's section 6, "THE SECOND LEAD" (the terms for builds and tests), BATCH 8's brief, the BATCH 8 RECORD whole, and the ruling above · `Tools/comment-only --help`. `notes/SyncSpec.md` §3 to §7 for rule (b)'s judgement.

**Deliverables, each its own commit, pushed; open `#### BATCH 9 RECORD` under this brief FIRST with a LIVE STATUS table (append only) and the commit you started from.**

1. **Per file, the narrowed state.** For each of the 22 files of `git diff --name-only ec06570e2 f6e3b6491 -- Sources App Tests`: take the pass's hunks (`git diff -U0 ec06570e2 f6e3b6491 -- <file>`) and this effort's own lines (`git diff -U0 origin/main ec06570e2 -- <file>`, the added side, in `ec06570e2`'s numbering). Keep a hunk under (a) when every line it changes is one of the effort's own; keep it under (b) when it corrects a sentence this effort made untrue; split a hunk by line where it holds both kinds; restore everything else from `git show ec06570e2:<file>`. A file new with this effort is its own throughout.
2. **The proof, twice:** `Tools/comment-only --base ec06570e2 Sources App Tests` says comments only for every changed file (paste it); and a table in the record, one row per kept hunk: file, the line range in `ec06570e2`, (a) or (b), and for (b) the sentence that was untrue in six words. Give the totals: hunks kept, hunks restored, the narrowed diff's line count (`git diff -U0 ec06570e2 HEAD -- Sources App Tests | wc -l`).
3. **Runs,** under section 6 and "THE SECOND LEAD" (count the machine's builds before each start; before your FIRST build also check that the orchestrator's app rebuild is over: `ps -axo command | grep -c '[D]erivedData/vx-1334'` reads 0; nothing started after 2:45; stop by your own pid at the orchestrator's word): `nice -n 10 swift build --build-tests -j 4`; `nice -n 10 swift test -j 4 --filter "LostReply|SentRowsTests|EchoCheckTests"` without `--skip-build` (expected "55 tests in 7 suites", "116 known issues"); and the core suites that read source text, as BATCH 8 ran them. No `xcodebuild`.

**Not in this batch:** any line of code; any new comment wording; anything under `notes/` but this batch's record; a history rewrite (the narrowing is new commits on top; never a reset, a revert of pushed commits by rewriting, or a force-push).

**The record:** LIVE STATUS; the table; the tool's output; the run lines; the blocks restored whole because a split would not read; anything found outside. Your final message is a short summary pointing at the record, with the tip you pushed and the narrowed diff's line count. **The environment traps: this file's section 6, binding verbatim.**


#### BATCH 9 RECORD

**Not done, and owed to the orchestrator:** no hosted suite ran, and the app was not compiled (nothing under `App` differs from `ec06570e2` any more). **One hunk on this effort's own lines was restored against the letter of (a):** `Migrations.swift`, the `v1_41` comment; the reason is under "Restored, and why it needs saying". Everything else in the brief is done.

**Started from `3d62a76a8337b5b47d2caa699114334a3e294fa7`, 2026-12-25 at 0:35.** Comments only, and no new wording: every comment is either the wide pass's text (`f6e3b6491`) or the text before it (`ec06570e2`). The table is append-only: a later line on a piece supersedes the earlier one.

##### LIVE STATUS

| When | Piece | State |
|---|---|---|
| 0:35 | The ruling, the brief, BATCH 8's brief and record, SyncSpec §3 to §7, the resiliency protocol, section 6 and the second lead's terms | read, whole |
| 0:35 | 1. The 22 files brought to the narrowed state | NOT STARTED. Road: per hunk of `git diff -U0 ec06570e2 f6e3b6491`, each old line marked as this effort's own or older; then kept, split or restored |
| 0:35 | 2. The proof: `Tools/comment-only`, the table of kept hunks, the totals | NOT STARTED |
| 0:35 | 3. The build, the filtered run, the suites that read source text | NOT STARTED (nothing starts after 2:45) |
| 0:38 | 1. The Persistence files | DONE (this commit): `Migrations.swift` and `LocalMachineryRecreation.swift` whole at the older text; one hunk kept in `LibraryClassifier.swift`; in `StorePlaintextExport.swift` the named stale sentences of the type's doc only |
| 0:38 | 1. The `Sync` files and `SyncSession.swift` | DONE (this commit): `SyncSchema`, `PurgeFamily` and `SyncSession` whole at the older text; three hunks kept in `Merge`, two in `SyncEngine`; `Repairs`, `SyncScheduler`, `SyncTransport`, `TagFold`, `ApplyProfile` and `Operations/OwnerIdentity` stand as the wide pass left them (their one hunk each is kept) |
| 0:38 | 1. The test files | DONE (this commit): one hunk kept in each of `LocalMachineryRecreationTests`, `MigrationTests`, `PlaintextExportImportTests` and `SyncTestHarness`; `LostReplyChangeTests`, `LostReplyEdgeTests` and `StoreRestoreDrillTests` stand as the wide pass left them |
| 0:41 | 2. The proof | DONE (this commit): comments only, 17 files; the table, the totals and the tool's output below |
| 0:41 | 3. The runs | DONE on `1bf77aa9f`, 0:39 to 0:40: the build, "55 tests in 7 suites" with "116 known issues", the suites that read source text; the lines below |
| 0:41 | The record | DONE (this commit). BATCH 9 is closed on the builder's side |

##### 1. How each hunk was judged

The wide pass is 425 hunks (`git diff -U0 ec06570e2 f6e3b6491`, per file). Each old line was marked as this effort's own when `git diff -U0 origin/main ec06570e2` adds it. 14 hunks change only own lines, 2 hold both kinds, 409 change only older lines; the 409 were read for (b), against the closed list in the ruling and the BATCH 8 RECORD's grep. The files were then rebuilt from `ec06570e2`'s text with the kept hunks laid in, so every line in them is one of the two texts' lines, with one exception: `StorePlaintextExport.swift` line 16, where the stale sentence began with the line's last word ("Every") and the line now ends at the sentence before it.

##### 2. The kept hunks (line ranges in `ec06570e2`)

| File | Lines | Kind | For (b), what was untrue |
|---|---|---|---|
| `Persistence/LibraryClassifier.swift` | 47 to 49 | (a) |  |
| `Sync/Merge.swift` | 106 | (a) |  |
| `Sync/Merge.swift` | 146 | (a) |  |
| `Sync/Merge.swift` | 153 | (a) |  |
| `Sync/SyncEngine.swift` | 216 | (a) |  |
| `Sync/SyncEngine.swift` | 476 | (a) |  |
| `LocalMachineryRecreationTests.swift` | 7 to 14 | (a) |  |
| `LostReplyChangeTests.swift` | 339 | (a) |  |
| `LostReplyEdgeTests.swift` | 220 to 221 | (a) |  |
| `LostReplyEdgeTests.swift` | 640 to 643 | (a) |  |
| `LostReplyEdgeTests.swift` | 791 to 792 | (a) |  |
| `MigrationTests.swift` | 52 to 54 | (a) |  |
| `PlaintextExportImportTests.swift` | 207 to 210 | (a) |  |
| `Operations/OwnerIdentity.swift` | 151 to 156 | (b) | "the reload clears seqs and cursor" (it clears `sync_sent` too) |
| `Persistence/StorePlaintextExport.swift` | 16 to 18 (line 16: its last word) | (b) | "a door reconciles a re-opened export" |
| `Persistence/StorePlaintextExport.swift` | 20 to 22 | (b) | "a door's reconciliation recreates the tables" |
| `Sync/ApplyProfile.swift` | 22 to 23 | (b) | "a queued row is always merged" |
| `Sync/Repairs.swift` | 618 to 630 | (b) | "its arriving row always overwrites it" |
| `Sync/SyncScheduler.swift` | 53 to 55 | (b) | "put off only for missing referents" |
| `Sync/SyncTransport.swift` | 23 to 25 | (b) | "a refused row is always merged" |
| `Sync/TagFold.swift` | 235 to 239 | (b) | "unspent until its own row lands" (past a stall it is remembered no longer) |
| `StoreRestoreDrillTests.swift` | 79 to 81 | (b) | "the bookkeeping is cursor, outbox, seqs" |
| `Support/SyncTestHarness.swift` | 270 to 271 | (b) | "local-only is outbox, cursors, seqs" |

**Totals:** 23 hunks kept, 13 under (a) and 10 under (b); 402 restored; the narrowed diff is **246 lines** (`git diff -U0 ec06570e2 HEAD -- Sources App Tests | wc -l`; 17 files changed, 80 insertions(+), 75 deletions(-)), from 3,218.

**Restored, by file:** `Shared/SyncSession.swift` 40 · `Persistence/LibraryClassifier.swift` 16 · `Persistence/LocalMachineryRecreation.swift` 7 · `Persistence/Migrations.swift` 100 · `Persistence/StorePlaintextExport.swift` 7 · `Sync/Merge.swift` 6 · `Sync/PurgeFamily.swift` 12 · `Sync/SyncEngine.swift` 70 · `Sync/SyncSchema.swift` 65 · `LocalMachineryRecreationTests.swift` 2 · `MigrationTests.swift` 46 · `PlaintextExportImportTests.swift` 11 · `Support/SyncTestHarness.swift` 20. Five files are byte for byte `ec06570e2`'s again: `SyncSession.swift`, `LocalMachineryRecreation.swift`, `Migrations.swift`, `PurgeFamily.swift`, `SyncSchema.swift`.

##### 3. Restored, and why it needs saying

- **`Migrations.swift` 1360 to 1365, the `v1_41` comment: this effort's own lines, restored.** The wide pass made one move in two places: it took "not a lockstep event, never a payload, the export drops it" out of each migration's comment and said it once at the file's top. The top's lines are older and are back as they were, so the short form here would have left the file saying nowhere that `v1_41` is no lockstep event. The older text is true, stood through the ladder's rounds, and holds nothing the comment rule bans. To keep the short form after all: that one hunk of `f6e3b6491`.
- **Two blocks restored whole because a split would not read,** both in `LocalMachineryRecreation.swift`: the file's header, 4 to 14 (own lines 8 to 14), and `recreateIfMissing`'s doc, 74 to 78 (own lines 75 and 76). The pass reflowed each block from its first, older line, so no line of the new text follows one of the old.
- **`StorePlaintextExport.swift` 11 to 16, the hand list of the local tables and the sentence about keys:** in the same hunk as a kept sentence, restored because the ruling keeps the named stale sentences only. Both are still stale.
- **Read for (b) and found untrue, or short, before this effort already, so restored:** `SyncEngine.swift`, `chunk` "is what the reject path merges from" (main already merged the current local row); `SyncSchema.swift`, the local-only set as "exactly the schema minus the synced registry"; `LocalMachineryRecreation.swift`, "the DDL is RESTATED from the migration"; `MigrationTests.swift`, "the local-only tables must NOT carry it" over a list of four (main's set had six).
- **Kept under (b) on the ruling's word, though short before this effort too:** the two hand lists in `StoreRestoreDrillTests.swift` and `SyncTestHarness.swift`; `sync_sent` is one more table each left out.

##### 4. The proof (on `1bf77aa9f`)

```
comment-only: base ec06570e225b (ec06570e2) · tip 1bf77aa9f2bd (HEAD) · paths: Sources App Tests
SAME        Sources/VariorumCore/Operations/OwnerIdentity.swift (lines 177 → 177)
SAME        Sources/VariorumCore/Persistence/LibraryClassifier.swift (lines 306 → 305)
SAME        Sources/VariorumCore/Persistence/StorePlaintextExport.swift (lines 93 → 94)
SAME        Sources/VariorumCore/Sync/ApplyProfile.swift (lines 70 → 70)
SAME        Sources/VariorumCore/Sync/Merge.swift (lines 396 → 396)
SAME        Sources/VariorumCore/Sync/Repairs.swift (lines 1355 → 1359)
SAME        Sources/VariorumCore/Sync/SyncEngine.swift (lines 1355 → 1357)
SAME        Sources/VariorumCore/Sync/SyncScheduler.swift (lines 476 → 476)
SAME        Sources/VariorumCore/Sync/SyncTransport.swift (lines 252 → 253)
SAME        Sources/VariorumCore/Sync/TagFold.swift (lines 372 → 372)
SAME        Tests/VariorumCoreTests/LocalMachineryRecreationTests.swift (lines 128 → 127)
SAME        Tests/VariorumCoreTests/LostReplyChangeTests.swift (lines 608 → 608)
SAME        Tests/VariorumCoreTests/LostReplyEdgeTests.swift (lines 963 → 963)
SAME        Tests/VariorumCoreTests/MigrationTests.swift (lines 598 → 597)
SAME        Tests/VariorumCoreTests/PlaintextExportImportTests.swift (lines 396 → 396)
SAME        Tests/VariorumCoreTests/StoreRestoreDrillTests.swift (lines 129 → 129)
SAME        Tests/VariorumCoreTests/Support/SyncTestHarness.swift (lines 375 → 375)
comment-only: YES — 17 changed Swift file(s), each identical with comments stripped
```

##### 5. The runs (on `1bf77aa9f`; 1 build running on the machine before each, none of this effort's)

- `nice -n 10 swift build --build-tests -j 4`: exit 0, "Build complete! (29.41 sec)".
- `nice -n 10 swift test -j 4 --filter "LostReply|SentRowsTests|EchoCheckTests"`, no `--skip-build`: **"Test run with 55 tests in 7 suites passed after 2.487 seconds with 116 known issues."** No test skipped.
- The core suites that read source text, the eleven BATCH 8 ran: "Test run with 9 tests in 3 suites passed after 17.855 seconds." and "Test run with 37 tests in 8 suites passed after 1.724 seconds."

##### Found outside the batch (nothing done)

- For the wider sweep's ticket: with the older text back, the older comments the BATCH 8 RECORD names as untrue before this effort are untrue in the tree again (its section 2, the rows for `Migrations.swift`, `SyncEngine.swift`, `SyncSchema.swift`, `LocalMachineryRecreation.swift` and the test harness, and the two sentences of `StorePlaintextExport.swift` above).

#### BATCH 9 — the orchestrator's verification: the narrowed pass read WHOLE (2026-12-25 00:43)

- **The tree:** clean and pushed at `9d0bddbbe`; the narrowing is three commits on top of the wide pass (`5d5066b9f`, `b42221edd`, `1bf77aa9f`), no history rewritten.
- **Comments only, run by the orchestrator:** `Tools/comment-only --base ec06570e2 Sources App Tests`: "comment-only: YES — 17 changed Swift file(s), each identical with comments stripped". Nothing under `App` differs from `ec06570e2`.
- **Read whole, line by line** (`git diff -U0 ec06570e2 HEAD -- Sources App Tests`, 246 lines; 80 in, 75 out): every kept change is true and inside the ruling. Checked in the code, not taken from the comment: `PushReport.deferred`'s doc now names a third reason (a refused row whose family an earlier `purged` outcome of its chunk took), and `push`'s branch for a refused row that is gone does count it there; `StorePlaintextExport`'s doc says the app never opens an export as a store and reads neither `sync_version` nor `owner_id` back, and `Operations+PlaintextExportImport.swift` names neither column; the test name a comment now cites exists (`anExportOfTheOldestExportEraStillReadsWhole`). This effort's own added comment lines under `Sources` and `App` carry no date, no round or batch id and none of her words (a scan; its hits were the domain's own "batch", "round" and the fold's B1).
- **The builder's three judgements, accepted:** `v1_41`'s comment stays as it was (it says the migration is not a lockstep event, and the file says so nowhere else once the wide pass's header is restored); `StorePlaintextExport.swift` line 16 ends at the sentence before the stale one (no word added); two blocks of `LocalMachineryRecreation.swift` are restored whole.
- **Run by the orchestrator on `9d0bddbbe`,** no `--skip-build`: "Test run with 55 tests in 7 suites passed after 2.615 seconds with 116 known issues." The builder's: "Build complete! (29.41 sec)" and the same line at 2.487 seconds; the eleven core suites that read source text, green (9 tests in 3 suites; 37 in 8).
- **Both app test bundles compiled on the wide pass's tip `f6e3b6491`** (the orchestrator, `nice -n 10`, `-jobs 4`): `Variorum` "** TEST BUILD SUCCEEDED **" (00:32:41 to 00:37:55), `VariorumMobile` "** TEST BUILD SUCCEEDED **" (to 00:38:36). The narrowed tip differs from it in comments only, so they stand as the compile check; the gate's bundles are rebuilt after main comes in once more.
- **To the closeout's lists:** the wider sweep's ticket (the commits `5575e7b55`..`712e4a52b`, and BATCH 8's table of older comments found untrue, which are back in the tree; `StorePlaintextExport.swift`'s hand list of tables and its sentence about keys; `Repairs.swift`'s and `SyncScheduler.swift`'s older round ids and dates); two expectation messages that are out of date and are code (`StorePlaintextExportTests`: "13x's open door"; `TagFoldWriteSideTests`: "nothing provisional is ever queued"); `MigrationTests` checks four local-only tables from a hand list.

**The final comment pass is DONE as narrowed.** The gate's phone leg, corrected since "THE SECOND LEAD" was written: it is THE WHOLE PHONE TARGET (the two phone names given there are FILES holding ten types, and the migration reason holds for the phone as for the Mac); the stage coordinator's baseline for it is "1346 tests in 243 suites … 6 known issues" on iOS 26.2, 35 minutes of claim, the number taken from this effort's own enumeration.


### THE THIRD LEAD — the seat taken; the terms for the early look and the gate (the orchestrator, 2026-12-25 01:05)

**The seat.** A third lead holds this effort since 2026-12-25 at 01:02, from the handoff's top section ("The second seam"), because the second lead's context was long. Nothing about the effort's scope, cast or rulings changed with the seat. Verified at the takeover, not trusted: the worktree clean and level with origin at `dd3342380`; `Tools/comment-only --base ec06570e2 Sources App Tests`, run by this lead: "comment-only: YES — 17 changed Swift file(s), each identical with comments stripped"; no revert in flight (`grep -rlE 'VX1334_REVERT|THROWAWAY REVERT' Sources Tests App` finds nothing); no process naming the worktree; no stage claim of this effort held. The window's one `Sync/` slot and the claim name `vx-1334` stay with the effort; the stage coordinator has been told and confirmed it.

**Read at the takeover:** the handoff whole; this record by its named sections (the first section, 3.6, 4, 5 and 5a, 6 and 6a, 8, and from the ladder's last round to the end: every verification, ruling and turn record and batch 6's runs, and none of the briefs and builder records of batches 6 to 9); `notes/SyncSpec.md` whole; `notes/sync-postmortem-fragments.md`; `notes/SessionResiliencyProtocol.md`; `notes/plans/workflow-transition-2026-10-06.md`; `notes/KnownFlakes.md`; the master plan's table of running efforts and its latest closeout; the board's rows for this run. Brought level in the same commit as this section: the first section's "Where the effort stands", section 5's evidence 4 (the whole phone target) and section 8's rows 4 and 6 (the comment pass done as narrowed).

**The stage coordinator's terms, as given to the third lead (2026-12-25 01:04), binding:** Debug only; `nice -n 10`; `-jobs 4`; one of this effort's at a time, builder and lead together; a start only with two or fewer builds running on the machine; existing build folders only (under 40 GB free, no new build folder). **The quiet part comes at about 2:50:** its message about 20 minutes ahead is what counts, and from then nothing of this effort starts or runs until it is lifted in writing; the lead's yes, helpers included, is given. A simulator of this effort's own may be made at any time (making boots nothing) and every boot needs the claim: it is made, `vx1334-phone`, iPhone 17 Pro on iOS 26.2, never booted.

**The early look at the whole phone target** (a first look, never the gate): 35 minutes of claim, after the quiet part, at the lead's READY. It runs on the bundles compiled on `f6e3b6491`, which the stage coordinator checked against the tip itself (`Tools/comment-only` from `f6e3b6491` to `dd3342380` over `App`, `Sources` and `Tests`: "comment-only: YES — 13 changed Swift file(s), each identical with comments stripped"), so no rebuild. **One limit, to be said with the look's result:** a suite that reads source text also reads comments, so for those suites the look speaks for `f6e3b6491` and not for the tip; the gate runs on the tree that merges and settles it. The claim is released by hand after the simulator is shut down (the run is not the claim's last act, so no `--claim`).

**The gate** stands as "THE SECOND LEAD" and "BATCH 9 — the orchestrator's verification" have it, once, after the run ahead of this one has merged: `main` merged in once more, both bundles rebuilt on that tip, the lost-reply suites from a fresh build, then the whole phone target, the whole Mac target in front in four parts with the normal-host pass for the tests the in-front road skips, and the whole core run at width 24 on the stage coordinator's line. Between the gate and the merge the stage coordinator gives the studies that walk older builds a test library of their own; its merge GO comes only after that.

### CLOSEOUT, piece 2 — drafted before the gate: what was found outside, the rulings read against what shipped (the orchestrator, 2026-12-25 01:10)

Written while nothing of this effort may run. Slots marked PENDING are filled at the closeout proper; nothing here changes a line under `Sources`, `App` or `Tests`.

**Found outside, each ticketed or dismissed in writing** (every batch's "Found outside the batch" list, read again):

| Where it was found | The item | Disposition |
|---|---|---|
| Batch 1 | Three comments that counted the local-only tables or named the last migration as it once was | DONE: corrected by the narrowed comment pass (this effort's new table made each untrue again); no such sentence is left |
| Batch 2 | The scheduler's `pushDeferredCount` comment named one reason of three | DONE: corrected by the comment pass; it now sends the reader to `PushReport.deferred` |
| Batch 2 | A `lens` row's death takes its picks with it, so the reason for the three excepted tables would fit a fourth; with a lost reply a lens and its picks are kept row by row, as when the reply is heard; no words are in it | TO THE DELETE RULE'S DESIGN: a comment on VX-1443, as one more family for its cases. DONE 2026-12-25: the comment is posted |
| Batch 3 | A second road to VX-1437's end state | HELD: `LostReplyParagraphTests/aParagraphPutBackWhileItsNoteWasDeletedElsewhere`, a known failure under VX-1437 |
| Batch 4 | The third form of round 3's M1, not run then | HELD since round 4: `aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce`, a known failure under VX-1436 |
| Batch 4 | A compiler warning in this effort's pin `herOwnDeleteOverwritesTheProvisionalRetirementOfAPutBackTag` (an unused result) | TO THE SWEEP'S TICKET: a warning, no behaviour; the tree is not reopened for it after the ladder closed |
| Batch 5 | A paragraph deleted twice also loses the other device's uploaded words, and no test asks that half | TO VX-1436: a comment naming the script in `aParagraphDeletedAgainAndPutBackHasItsTakeAtOnce`. DONE 2026-12-25: the comment is posted |
| Batch 6 | `notes/plans/vx-1186/design.md` still says a provisional retirement is always overwritten | LEFT AS WRITTEN: another effort's record; the corner is in SyncSpec §7 and is named in this effort's dated entry |
| Batches 8 and 9 | Two expectation messages that are out of date and are code; `MigrationTests`' hand list of four local-only tables; older round ids and dates in the comments of `Sync/Repairs.swift`, `Sync/SyncScheduler.swift` and four more files; the older comments BATCH 8's record found untrue, back in the tree by the narrowing; `StorePlaintextExport.swift`'s hand list of tables and its sentence about keys | TO THE SWEEP'S TICKET, with the wide pass's commits `5575e7b55`..`712e4a52b`. DONE 2026-12-25: VX-1470 |
| From the lead of the effort for VX-1407, by its reading, run by nobody, and the same on `main` | A note deleted, put back and deleted again, with no lost reply at all: words the other device typed on in a take both hold are overwritten by the ride of a deleted row's text | THAT EFFORT'S: its record holds it as an edge of its own and it brought it to the author; nothing of this effort's. The nearest test here is `LostReplyParagraphTests/wordsUploadedElsewhereFromANoteDeletedAndPutBack` (VX-1440) |

**VX-1436's state, weighed:** it moves to "Needs Lillian" at the closeout. Her call P-1334-2 rides on it (does a put-back paragraph stand), its cure is a change inside `merge`'s text rescue, and she has said nothing is built from the sync design review until her own sync session. DONE 2026-12-25: its state is Needs Lillian and the comment is posted.

**Her rulings, re-read against what shipped:**

- **R-1334-1.** Its words: "A row coming back from the server that is identical to one this device sent is its own upload and never replaces your later change. Anything else is handled exactly as today." Shipped for every synced table through one function (`Sync/Merge.swift`), on the download and on a refused upload. Where what shipped is narrower or stricter than the words, each in SyncSpec §6 and held by a test:
  1. "identical" also asks that the server's version be the local version plus one (the cold design read's M3), and that the local row differ, since a row the device still holds unchanged has no later change to keep and lands as today (M2);
  2. "never replaces your later change" does not hold for her own delete of a note's, a book's or a tag's own row meeting her later put-back: the delete wins as today. PROVISIONAL, P-1334-1 for a note and a book, ruled for a tag by R-1334-3. The remainder is ticketed: VX-1440;
  3. on a refused upload, her own delete of any other row waits for the download while a parent's row has been put off earlier in the same upload (P-1334-B2-1), so the family is decided parent first. It is part of the same remainder (VX-1440);
  4. one case cannot be told apart and is accepted (the sending never arrived and another device wrote the same bytes as the very next version);
  5. after a stalled download, a provisional retirement of a tag she had put back is uploaded and stands (P-1334-B1-1; VX-1440).
  "Anything else is handled exactly as today": `merge`'s body and every repair are untouched; one count moved between two fields of the push report, which no face reads (D-7). Her limit, "if ANOTHER device changed the same row in the gap, today's rule still applies", shipped as said and is pinned (`LostReplyStandingRuleTests/anotherDevicesChangeInTheGapStillWinsTheRowWhole`); VX-1279 stays open.
- **R-1334-2.** No rider was built. The three offered tickets stand as they were.
- **R-1334-3.** No rule for a tag's undo, no sixth review round; the lost tag and the half act are known failures under VX-1440 (`LostReplyStructuralActTests/aTagsDeleteUndoneAfterItsUploadWentUnheard`).
- **Still hers, PROVISIONAL as built:** P-1334-1, P-1334-2, P-1334-3 (section 4). **Objection O-2** stays OPEN (section 5a).

**MOBILE PARITY:** nothing mobile-visible, and nothing owed. The rule lives in the shared core's sync engine, so the phone keeps a later change the same way from its next build and its library takes the same local-only table; the one line under `App/Variorum/Shared/` is Debug-only evidence wiring. No phone face changed.

**The author handoff** is drafted at `notes/handoffs/vx-1334-handoff.md`, its slots filled at the closeout proper ("THE FOURTH LEAD").

### THE FOURTH LEAD — the gate read whole, the closeout made (the orchestrator, 2026-12-25 05:19)

**The seat.** A fourth lead holds this effort since 2026-12-25 at 03:57, between the gate's legs, because the third lead's context was long. Nothing about the effort's scope, cast or rulings changed with the seat. Verified at the takeover, not trusted: the worktree clean and level with origin at `ee18fa4ad`, THE GATE'S COMMIT (notes only since `dd3342380`: `git diff dd3342380 HEAD -- Sources App Tests Tools` is empty); `Tools/comment-only --base ec06570e2 Sources App Tests`: "comment-only: YES — 17 changed Swift file(s), each identical with comments stripped"; no revert in flight; nothing of this effort building or running; no simulator of its own; no stage claim of its own. Nobody committed in the worktree from the rebuild of the bundles until the last hosted leg had ended.

**The order, as the stage coordinator changed it on 2026-12-25:** the gate did not wait for the run ahead of this one, `main` was not merged in again before it (the branch held `main`'s last code merge), and the whole phone target was its first hosted leg. Legs 1 and 2 were run by the third lead and read by the fourth against the files they left; leg 4 was run by the fourth.

**Leg 1, no stage (03:27 to 03:32), GREEN.** Both app test bundles rebuilt on `ee18fa4ad`: `Variorum` "** TEST BUILD SUCCEEDED **" (03:28:06), `VariorumMobile` "** TEST BUILD SUCCEEDED **" (03:28:16). The lost-reply suites from a fresh build: "━ Test run with 55 tests in 7 suites passed after 3.159 seconds with 116 known issues." The whole core package at width 24, `PurgeSweepTeardownTests` skipped in it: "━ Test run with 4885 tests in 685 suites passed after 199.523 seconds with 123 known issues." and, the MCP tests, "✔ Test run with 1020 tests in 175 suites passed after 35.982 seconds."; then that suite alone: "✔ Test run with 4 tests in 1 suite passed after 3.765 seconds." The run's log holds 123 known-issue lines and no issue line that is not known. **The 123 by ticket, counted from that log by test and held against each test's own mark:** VX-1440 80 (48 + 20 + 4 + 4 + 4) · VX-1436 14 (8 + 4 + 2) · VX-1437 8 (4 + 4) · VX-1407 14 (8 + 4 + 2) · VX-1187 2 · the Castle pair 5 (4 + 1). The same sixteen tests and counts as batch 6's table; the 116 are this effort's.

**Leg 2, the whole phone target (claim 03:33:01 to 03:56:05; the run 03:39:26 to 03:55:32): the run's own line is green, and the tool's verdict as run was not.** A simulator of this effort's own, iPhone 17 Pro, iOS 26.2 (23C54), first boot, settled six minutes, deleted after the run. Enumeration: 1346 enabled tests, 0 disabled, `main`'s number. The run's own line: "━ Test run with 1346 tests in 243 suites passed after 950.124 seconds with 6 known issues." The result bundle: "executed 1333 (passed 1330, failed 0, expected failures 3) - skipped 13". `Tools/hosted-run`'s verdict AS RUN: "VERDICT: ZERO EXECUTED (2) - 1333 test(s) executed over 1 run(s)", because the lead's instrument passed the enumeration's 1346 as the least to execute, and that number counts 13 tests the run skips. The same bundle read again at the executed count, no test run again: "VERDICT: GREEN (0) - 1333 test(s) executed over 1 run(s)". **Held against `main`:** the stage coordinator holds the baseline's counts, not its names: `main`'s last whole phone run (`notes/plans/vx-1387/shared-run.md`) reads "Test run with 1346 tests in 243 suites passed after 936.447 seconds with 6 known issues.", executed 1333, passed 1330, expected failures 3, skipped 13: the same in every place. So the leg stands as "the same by count, and no test file differs": this branch changes no file under the phone's tests (`git diff --stat origin/main HEAD -- App` names one file, `App/Variorum/Shared/SyncSession.swift`). Read from this run's own log: the 13 skipped are the whole of `MobileHerPathsPerfTests.swift` (13 tests, the phone's only test file with a conditional mark, each skipped by "reads the process's one timing recorder — set TEST_RUNNER_VM66_PERF=1 and run it alone"); the six known issues sit in three tests, two each: `anEmptyAccessibilityTreeIsDiagnosedRatherThanReadAsAnAbsentDoor`, `noFilterDoorIsShrunkToFitEvenAtDisplayZoom`, `theRealLibrarysRowFitsWithoutShrinkingAtDisplayZoom`. None is this effort's.

**Leg 4, the whole Mac target with the test app in front, in four parts (claim `vx-1334`, 04:12:55; the run 04:13:02 to 05:03:10; `Tools/hosted-run-parts run --claim vx-1334 … --expect-at-least 7193 --sources VariorumTests`, on the bundle built 03:28).** The enumeration, its first act: "4 parts of 7227 tests in 1262 top-level types; types the source search could not place: 0", the number expected.

- **Part 1, GREEN:** "━ Test run with 1808 tests in 326 suites passed after 592.449 seconds with 9 known issues." Executed 1806 (passed 1803, failed 0, expected failures 3), skipped 2. "graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 6.6 MiB in use now, the highest page in use ends at 49.7 MiB …". "verdict: held the front".
- **Part 2, first run, RED BY ONE NAME, never called green:** "✘ Test run with 1813 tests in 294 suites failed after 818.107 seconds with 10 issues (including 6 known issues)." Executed 1791 (passed 1788, failed 1, expected failures 2), skipped 22. The one failing test is the in-front road's own close, `ActiveHostCloseTests/aRunAskedToBeActiveWasActiveFromTheHoldToHere()` (4 issues); no other test failed, and no undo failed. **Its app lost the front,** by the close's own record: "8 event(s): 2 resign(s), 4 other app(s) took the front, 0 posted resign(s) not counted; active now: false; frontmost: pid 655 com.mitchellh.ghostty; key window: none; verdict: 4 failure(s)". At 04:25:49.550 "another app became active: pid 21965 org.mozilla.firefox"; the test app was back at 04:26:33.849; at 04:26:34.439 the terminal took the front, at 04:26:37.816 the browser, at 04:26:45.430 the terminal again, and the app stayed behind to the part's end. That was a sign-in on the machine in that minute, nothing a test did. The stage coordinator read the part's files itself: the run does not count, and it is no flake, since the cause is known. Its folder is kept beside the run as `part-2.aside-1`.
- **Part 3, GREEN:** "✔ Test run with 1805 tests in 353 suites passed after 750.411 seconds." Executed 1801 (passed 1801, failed 0), skipped 4. "graph table: step 256 of 1,024 MiB (that ceiling is an outside reading); 84.8 MiB in use now, the highest page in use ends at 102.3 MiB …". "verdict: held the front", no event at all.
- **Part 4, GREEN:** "━ Test run with 1816 tests in 300 suites passed after 723.754 seconds with 1 known issue." Executed 1810 (passed 1809, failed 0, expected failures 1), skipped 6. "graph table: step 1024 of 1,024 MiB (that ceiling is an outside reading); 183.7 MiB in use now, the highest page in use ends at 314.7 MiB …". "verdict: held the front".
- **The four parts' summary as first written (05:03:10), red by part 2 alone:** "IN 4 PARTS, tree ee18fa4ad (clean): 7227 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7193 of at least 7193 (1806 + 1791 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 1, known issues 16; thin margin: none; VERDICT: RED (1) — part 2 RED".
- **Part 2, run again by hand (05:03:37), the tool's own road for a part whose app lost the front,** under the same claim, renewed once for 25 minutes with the stage coordinator's yes: "━ Test run with 1813 tests in 294 suites passed after 811.557 seconds with 6 known issues." "graph table: step 256 of 1,024 MiB (that ceiling is an outside reading); 96.2 MiB in use now, the highest page in use ends at 118.8 MiB …". "verdict: held the front".
- **The check over the four parts, after it:** "IN 4 PARTS, tree ee18fa4ad (clean): 7227 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7193 of at least 7193 (1806 + 1791 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0) — part 2 was run again: part-2.aside-1 lost the front"

Executed 7193 and 16 known issues are `main`'s last whole-Mac gate's numbers; this branch changes no file under the app's tests.

**The normal-host pass,** the suite holding the one test the in-front road skips, in the same claim, on the same tree and products (`Tools/hosted-run --targeted --gate --claim vx-1334 … -only-testing:VariorumTests/TagColorEscapeTests`): "✔ Test run with 4 tests in 1 suite passed after 3.616 seconds." Executed 4 (passed 4, failed 0), skipped 0; "VERDICT: GREEN (0) - 4 test(s) executed over 1 run(s)"; that test by name, `escapeAddressedToThePopoversOwnWindowAbandonsTheDraft()`: passed. Its end released the claim.

**THE GATE LINE.** The merge gate, once, on `ee18fa4ad`: the whole core package at width 24, "Test run with 4885 tests in 685 suites passed after 199.523 seconds with 123 known issues." (the MCP tests beside it, "Test run with 1020 tests in 175 suites passed after 35.982 seconds."; `PurgeSweepTeardownTests`, skipped in that run, alone, "Test run with 4 tests in 1 suite passed after 3.765 seconds.") · the whole phone target on a simulator of the effort's own (iOS 26.2), "Test run with 1346 tests in 243 suites passed after 950.124 seconds with 6 known issues." (executed 1333, failed 0, skipped 13: the counts of `main`'s last whole phone run in every place, and no phone test file differs from `main`; the tool's verdict as run was "ZERO EXECUTED (2)", because it was asked for 1346 executed, the enumeration's number, which counts the 13 timing tests that skip by their own mark; the same result read again at 1333, no test run again: "VERDICT: GREEN (0) - 1333 test(s) executed over 1 run(s)") · the whole Mac target with the test app in front, in four parts: "IN 4 PARTS, tree ee18fa4ad (clean): 7227 tests enumerated, every one with a result, none twice (the 5 instruments run in every part: 15 repeats taken out); executed 7193 of at least 7193 (1806 + 1791 + 1801 + 1810 - 15), skipped 34, expected failures 6, failed 0, known issues 16; thin margin: none; VERDICT: GREEN (0) — part 2 was run again: part-2.aside-1 lost the front". Part 2's first run read RED by one name and is not called green: a sign-in on the machine brought a browser and then the terminal to the front for the rest of that part, so the in-front road's own close test failed (`ActiveHostCloseTests/aRunAskedToBeActiveWasActiveFromTheHoldToHere()`; no other test failed: "✘ Test run with 1813 tests in 294 suites failed after 818.107 seconds with 10 issues (including 6 known issues)."); part 2 was run again, the tool's own road for a part whose app lost the front: "━ Test run with 1813 tests in 294 suites passed after 811.557 seconds with 6 known issues.", "verdict: held the front" · the suite holding the one test the in-front road skips, `TagColorEscapeTests`, in a normal host on the same tree and products: "✔ Test run with 4 tests in 1 suite passed after 3.616 seconds.". Known issues this effort added: in the core, 116 by ticket (VX-1440 80 · VX-1436 14 · VX-1437 8 · VX-1407 14); on the phone and on the Mac, none. No known-issue mark was added at the gate.

**Crash reports dated inside the gate's claims, counted by time, each named:** `ExcUserFault_nsattributedstringagent-2026-12-25-034138.ips`, a system agent's user-fault report during the phone leg; and `wl2-2026-12-25-041435.ips`, the walk kit's window lister, started from a terminal by another session during part 1, which stopped itself. Neither is the app or a test host. No ticket: the stage coordinator read both the same way.

**The red's log.** Part 2's first run has no ticket (its cause is the sign-in above, not a test), so its lines are kept here and its folder goes with the evidence at the merge.

**The board acts of the closeout (posted 2026-12-25, word for word as the orchestrator's handoff had them):** VX-1470 minted, the comment rule's sweep of the sync and persistence files this fix touched, with a review of its own (Debt · Confirmed · Castle & sync · Low · Backlog, with the Docs label the docs and comment pass's tickets wear; no project, as its siblings); the `lens` case as a comment on VX-1443; the paragraph-deleted-twice half as a comment on VX-1436, whose state is now Needs Lillian. The board as read back: VX-1407 High · Bug · Confirmed · Needs Lillian; VX-1436 High · Bug · Confirmed · Needs Lillian; VX-1440 High · Bug · Confirmed · Needs Lillian; VX-1437 Medium · Bug · Confirmed · Backlog; all Castle & sync. VX-1334 moves to Done with the merge.

**The notes commit that carries this section.** `main` was merged in first (`17c4d9499`; since the gate's commit's base it had moved only in `notes/TICKETS.md`), so the shared ledgers are written on latest `main`: the dated entry in `notes/AppSpecRecord.md`, QUESTIONS #305, the master plan's row retired and its closeout paragraph (the outgoing one appended to `notes/PhaseCloseoutArchive.md`), `notes/plans/run-finals-ledger.md`, the author handoff's slots. Nothing under `Sources`, `App`, `Tests` or `Tools` differs from the gate's commit. No test reads a file this commit changes (a search of the test targets for each file's name finds two comments and no reader). `Tools/canon-size`: "133204  total (harness limit 150000, headroom 16796)". Her rulings were read again against what shipped: "CLOSEOUT, piece 2" stands as written. MOBILE PARITY: nothing mobile-visible.

**The fourth lead's count** (the session's own usage line): 295,569 after the read-in; 315,974 at the takeover; 431,546 with the gate whole; 434,827 at this commit.
