# VX-1186 — BATCH 3: three small units — the seed stamp, the Prince confirm pin, the heal with its loop repair

*The brief for one fresh implementer. Written by the orchestrator ahead of the batch; the plan `notes/plans/vx-1186-execution-plan.md` points here from its section 8, and this batch's record is written THERE, under the heading `#### BATCH 3 RECORD`.*

**The product frame first.** Variorum is a writing app whose sync keeps one author's library the same on her Macs and her phone. Batches 1 and 2 made the fold of two same-named tags safe and made everything she built follow the surviving tag. This batch closes three small things beside it: the sample books' tags stop tying with each other on a new device; one suspected duplicate of a sample book is confirmed or refuted by a test; and folds made before this build are healed once, where that can be done without ever touching a tag she deleted on purpose.

**Required reading, in full, before any code:** `CLAUDE.md` and its loaded canon · `notes/SyncSpec.md` (whole — unit C writes a migration over synced rows and a repair in `Sync/`) · `notes/sync-postmortem-fragments.md` · `notes/SessionResiliencyProtocol.md` · `notes/plans/vx-1186-execution-plan.md` sections 2, 5, 6, the "BATCH 0" dispositions (M2 and m1 are this batch's) and the records of batches 1a, 1b and 2 · `notes/plans/vx-1186/design.md` whole (sections 8 and 9, and edges E27 and E33, are this batch's) · `notes/plans/vx-1186/design-read-opus.md` (its second MAJOR, and its finding on the loop repair) · `notes/plans/vx-1186/design-sitting.md` (R-1186-9 with its amendment in her words, and R-1186-10) · in `notes/plans/vx-1151-execution-plan.md`, the BATCH 1 RECORD's premise 2 (which seeders stamp a fixed date, with lines) and its "Found outside the batch" (the Prince).

## Unit A — the seed stamp (VX-1171, her ruling R-1186-10)

`App/Variorum/Shared/SampleLibrary/SampleLibrarySeeder.swift` mints each sample book's reserved tag (`machiavelli`, `sherlock holmes`, `jekyll and hyde`) inside `underClock(book.clock)`, so two copies carry the same fixed publication stamp and the keeper falls to the id — a coin toss — on the road it exists for.

1. Re-check the premise first and record it: nothing reads a tag's `created_at` but the keeper's rank, the drain's order and (unit C) the heal's test. STOP if anything else does.
2. Mint the reserved tag on the live clock (outside `underClock`); the book, its chapters and its notes keep the book's clock. Correct the seeder's own comment that says the three were stamped together on purpose.
3. Pin: after a seed, each reserved tag's `created_at` is the injected live clock's and the book's is the publication date. A second pin on the two-client fake server, in the core package if the seeder's facts allow it and otherwise beside the seeder's own tests: an account's older copy of a reserved tag meets a fresh install's copy holding the SMALLER id — the account's copy keeps.
4. `xcodebuild build-for-testing` for `Variorum` and `VariorumMobile` (the file compiles into both); the seeder's and the tutorial's hosted suites OWED by exact TYPE name.

## Unit B — the Prince confirm pin (VX-1187)

Suspected, never run: a fresh Mac or phone seeds *The Prince* at launch; if it then joins an account that already holds its own Prince seed, nothing folds the two (the Prince opts out of the pristine-copy dedupe and is not one of the seeded-furniture fold's grains), so two Prince books may stand.

1. Build ONE test that confirms or refutes it, on the road production takes: two stores, each seeded as a fresh install seeds, then converged through the fake server. `TutorialFurnitureFoldTests` is the model for a real-seed convergence test. Assert the number of live Prince books on both devices.
2. **Whatever it shows, you fix nothing.** Record the result with the trace of why (which predicate declines the pair). If it is RED (two books), leave the test in its honest form — a known issue naming VX-1187 — and report; the orchestrator rules what follows. If GREEN, say which mechanism folds them.

## Unit C — the heal, with the loop repair (VX-1325, her ruling R-1186-9 as amended) — LAST, and droppable

Her amendment, verbatim: "I'm not *that* concerned about healing the re-made tags. if it seems complex, I think we should just leave it as a residual - I don't want to spend too much time chasing that when it's an edge case." Read as: the plain case only; nothing she deleted on purpose is ever touched; **if the plain case proves complex in the build, this unit is dropped whole and becomes the residual ticket.** You decide "complex" honestly: if any of the E33 pins below cannot be made green with the four tests as written, or the loop repair needs a rule the design does not have, STOP — commit nothing of the unit, write what you found, and end your turn. Do not invent a fifth test.

1. **Migration `v1_41_heal_past_tag_folds`** (its own commit; design §8). A DELETED tag T (no pointer) gets `folded_into = S` only when ALL hold: (1) a LIVE tag S stands at T's `(wing_id, path)`; (2) S's `created_at` is earlier than T's `deleted_at`; (3) the server has accepted both rows and S's recorded `server_seq` (`sync_row_seq`) is BELOW T's; (4) no application of T that died on T's own `deleted_at` lacks a live application of S on the same note or block. `updated_at` untouched. Colour rule 1 for the pair (S's colour NULL and T's not ⇒ S takes it; `updated_at` untouched). Ordinary local writes: the outbox triggers enqueue them.
2. **E33 — one pin each for a pair that must NOT heal:** her delete, then a re-make on the same device; a re-make on a device whose clock lags the deleting one; a sample tag restored with its old fixed stamp after her delete; a same-named tag made offline elsewhere and pushed after her delete; a delete that took wearings (test 4). **And one that MUST:** the plain fresh-install fold made by the old smaller-id rule, with a rule, a lane and a tagging list naming the retired copy reading as the survivor afterwards, and the retired copy's colour on an uncoloured survivor. Build the old-rule histories by writing the rows an earlier build would have left (a retired copy with no pointer, its wearings re-pointed), not by reviving old code.
3. **B2 — a loop is broken by rank (design §8).** After a retirement lands, walk the chain from its target; if it returns to the retired row, the member the keeper's rank puts first is made live again — unless a live tag already stands at its `(wing_id, path)`, in which case its pointer is set to that live tag instead. Before the settle. Enqueued explicitly. Pins (E27's second half): the loop on two devices converges with the first-ranked member live; the loop with a third live copy at the path converges with no index refusal and one live tag. Red-on-old by revert.
4. With unit C built, the randomized test again: the default seeds and `TAG_FOLD_SOAK_SEEDS=1-1000`, still with NO known issue. A red seed is traced, never held.
5. The whole core package (`SWT_EXPERIMENTAL_MAXIMUM_PARALLELIZATION_WIDTH=24`, the earlier closes' shape): counts, every known issue by test name. `xcodebuild build-for-testing` for both apps (a new migration reaches both).
6. Canon DRAFTS in the record, never applied by you: SyncSpec §7's sentence for the loop repair; §12's held entry gaining the heal migration; AppSpec §7 nothing (no column). And the text of the residual ticket: every case the heal leaves alone (design §8's last paragraph), in plain words.

## Out of scope, STOP if reached

Any other change under `Sync/` (a defect found there is recorded, and you end your turn) · any read site (batch 2 is done) · `deleteTag`, the unused sweep, their words and undo · a third migration · anything under `Server/` · fixing VX-1187.

**Order:** A, then B, then C. Each unit's pieces are their own commits, pushed; open `#### BATCH 3 RECORD` in the plan file FIRST with a LIVE STATUS table and flip it in the same commit as each piece. Red-on-old by behavioural revert for unit A's stamp and unit C's four tests and loop repair (commit first; announce each revert in the record before it starts; restore with `git restore --staged --worktree`; verify by `git diff`).

**Where the design is silent,** propose in the record, build the most spec-defensible reading, mark it PROVISIONAL (`P-1186-B3-<k>`) with the alternative beside it.

**The coordinator may call a QUIET window.** When the orchestrator messages you QUIET, finish the run in flight, start no `swift build`, `swift test` or `xcodebuild` until it is lifted, and keep reading and typing.

**The record:** LIVE STATUS first; per unit the pins with their evidence; unit B's verdict and trace; unit C built or dropped, with why; every PROVISIONAL; the counts; the hosted suites OWED by exact TYPE name; the canon drafts and the residual ticket's text; anything found outside the batch. Your final message is a short summary pointing at the record.

**The environment traps: the plan's section 5, binding verbatim.**

## Unit D — three granted face hunks (added 2026-12-13 16:05, after units A–C were briefed; the grant is recorded in the plan's section 2 fence notes and batch 2's adjudication)

Batch 2's sweep found five face lines reading a retired tag as dead (its record, "Face lines owed", with the exact fix for each). vx-1232, through dec11, granted THREE to this run; the fourth (F3, `BookSettingsSheet.lanesSection`) is VX-1335 and belongs to whichever effort merges second; F5 lapsed with P-1186-B2-2 sustained. Make each as its own small hunk, its own commit, with its pin in the file's own hosted suite (build with `xcodebuild build-for-testing`; the runs are OWED to the stage window):

1. **F4 — `App/Variorum/Variorum/Features/Readings/RuleEditor.swift`, `liveTagIDs`** (first: a save of the sheet silently DROPS a tagging-list entry whose tag a fold retired — a stored list rewritten). The liveness read goes through the resolver exactly as batch 2's record writes it; a retired entry with a live survivor is KEPT (stored as given), labelled by the survivor's path; a deleted class behaves as today. Its pin proves a save keeps the entry (red-on-old by revert).
2. **F1 — `App/Variorum/Variorum/Core/Views/RemoveFromBook.swift`, `wornRuleTags`**: the match reads through the resolver; pin on the face's model.
3. **F2 — `App/Variorum/Variorum/Features/BookView/BookCardTags.swift`, the rule-row match**: the same, pin beside it.

Touch NOTHING else in those three files (vx-1232's `RuleEditor` edits sit near lines 268 and 469–473 on its branch — stay clear of both ranges). These hunks ride whichever units of A–C are done; they do not wait for unit C and unit C does not wait for them.
