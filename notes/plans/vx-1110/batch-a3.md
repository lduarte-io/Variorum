**Not done in this session:** the encrypted "nothing eligible" probe figure was not run (the brief asks for the
three in-memory figures and the encrypted drain and reconciliation; all five are below). The whole core suite was
not re-run after its one failure, a load-induced P1 timing benchmark (piece 5); that benchmark was re-run alone and
passed. No app-target test was run (headless only), and VX-1115's lineage coupling (E2, E4) is not touched, at the
re-ruling's word.

# VX-1110 — Unit A, second half (A3): the drain bounded (batch record)

Implementer: Opus (a fresh session; one batch). Brief: `notes/plans/fixes/vx-1110-mac-always-syncing.md`, "A3 —
RULED" items 1–8 and "The brief — UNIT A, second half (A3)". Branch `vx-1110-mac-always-syncing`. Headless only
(`nice -n 10 swift build` / `swift test --filter`).

## LIVE STATUS (RE-RULED 2026-11-28 — "A3 — RE-RULED" in the fix file, `294d96f57`; building)

| Piece | State |
|---|---|
| Preflight reading | DONE |
| Premise check (order and grouping change a pass's end state) | DONE — E1–E4 below; the stop; re-ruled |
| 1 — the bound (16 families a transported sweep, TODAY's order, `rootsLeftForNextSweep`, step 5 skipped at the budget) + P3-1 / P3-2 / P3-3 (`Tests/VariorumCoreTests/VX1110DrainBoundTests.swift`) | DONE (this commit) — on the seam-only tree (the knob and the report field present, nothing reading them) P3-1 RED, 8 issues (`first.familiesPurged == Self.bound` … one sweep purged all 35, called the mirror 30 times, minted the pruning intents); P3-2 and P3-3 green. After the fix: the three pins + `VX1110SweepSkipTests` + `PurgeConvergenceTests` + `PurgeSweepTeardownTests` `✔ Test run with 33 tests in 4 suites passed`. P3-2's drains: unbounded [37, 0] · bounded [16, 16, 5, 0], dumps and mirror calls identical. Reverts and mutations: piece 3 |
| 2 — the ledger reconciliation one seq group a write (ascending; the scan point per group; a cancel between groups throws `CancellationError`; `sweep` catches it and returns its report so far) + P3-5 / P3-6 (+ its sweep half) / P3-7 / P3-9 (`Tests/VariorumCoreTests/VX1110LedgerGroupTests.swift`) | DONE (this commit) — on the seam tree (`reconcileLedger(afterGroup:)` and `sweep(afterFamily:afterLedgerGroup:)` present, today's single write calling the seam once): P3-5 RED 2 issues (`deletingWrites == 5` — one write; one scan-point write); P3-6 RED 3 (the cancelled call RETURNED a count; the scan point at the page's max; no note left standing); P3-6's sweep half RED 2 (the sweep THREW: its collection read met the cancelled task); P3-9 RED 3 (O and P dropped; the receiver's rows ≠ the purger's; dropped == today's); P3-7 green. After the fix: those five + piece 1's three + `VX1110SweepSkipTests` + `VX1110FamilyScanTests` + `PurgeConvergenceTests` + `PurgeSweepTeardownTests` + `PurgeOpsTests` + `SyncReconciliationProbeTests` + `ResumableCatchUpTests` `✔ Test run with 107 tests in 9 suites passed`. Reverts and mutations: piece 3 |
| 3 — behavioural reverts and mutations for every pin | DONE (this commit) — the table "Piece 3's checks" below; every check undone with `git checkout --`, `git status` clean afterwards |
| 4 — the probe trimmed into `Tests/VariorumCoreTests/PurgeSweepCostProbe.swift` (gated `VX1110_PROBE=1`; one seq per FAMILY in its ledger page), `VX1110SweepCostProbe.swift` removed | DONE (this commit) — figures in "The probe after A3" below |
| 5 — the whole core suite at the end | DONE (this commit) — `nice -n 10 swift test` on `bd05c9d45`: `✔ Test run with 747 tests in 140 suites passed after 68.805 seconds.` · `✘ Test run with 4264 tests in 591 suites failed after 364.507 seconds with 6 issues (including 5 known issues).` · `✔ Test run with 32 tests in 4 suites passed after 31.611 seconds.` The 5 known issues are VX-529's declared markers. The one real issue: `PerfBenchmarkTests.timelinePageIsFlatOrUnderBudgetInCorpusSize` (`l <= bound`, timelinePage 3.98× against a 3× ratio bound) — a wall-clock benchmark on the timeline query, which A3 does not touch, run while another session's load held the one-minute average at 15–21: every P1 median in that run was 5–10× its quiet value (renderPost 6.5 ms against 0.58 ms). Re-run alone right after (load 12): `✔ Test run with 6 tests in 1 suite passed after 39.377 seconds.` (timelinePage 1.66×). The count check: 4,259 + 8 new pins − 3 probe tests dropped = 4,264, in 589 + 2 suites. Zero edits to existing test files (`git diff --diff-filter=M 632f60ec7..HEAD -- Tests/` is empty; the only other Tests/ change is the ruled rename of the probe) |

**Revert state: no behavioural revert is in flight** (piece 3's checks ran at the committed `10a17bdbd` and were undone).

### Met and left alone

- VX-1115 (the lineage coupling, E2 and E4): untouched, at the re-ruling's word. The drain's two families left after the probe's drain are the stranded-original live-comment side finding (`.stale` forever), as in `batch-a.md`.
- E1's needless push (purging a note re-dirties a block deleted earlier from it): kept exactly, because today's order is kept; P3-2 now pins it as today's behaviour. Worth a line in VX-1115 or its own ticket.
- `LocalPurge` is unchanged (item 6): it calls `collectRoots` and its own loop, no bound and no group change.
- The sweep's `catch is CancellationError` around the reconciliation also catches GRDB's own cancellation of a group's write (a rolled-back write throws `CancellationError` too). Either way the finished groups stand and the sweep returns its report so far; before A3 that case made the sweep throw.
- The probe's ledger page names a row once, under the first family that reaches it. A shared row (an edge between two families' blocks) therefore rides the earlier group, which matches what the purging device's sequential drain sends.

### Where a cold reviewer should look hardest

1. `PurgeJanitor.sweep`'s bound check: its position after B9's `processed` skip, and `rootsLeftForNextSweep`'s distinct-not-processed count. P3-2's twin parity rests on the claim that stopping between families and re-collecting gives today's order; deferred families judged twice and the stale-intent completions are the cases to re-derive.
2. The `inout dropped` path through `reconcileLedger(afterGroup:dropped:)` and the sweep's catch: a cancel before the first group throws before any write, the same as GRDB's own cancellation did before A3.
3. The scan point is now written per group to that group's seq, unconditionally, as today wrote the maximum unconditionally. A page whose entries sit at or below the scan point, which the server's `since` filter never serves, would walk it down and back up within one call, and end where today's code ended.
4. P3-9's `todays` oracle reproduces today's single write as `PurgeFamily.expand` over every present entry. It is exact only while `reconcileLedger`'s present-filter and expansion are the only steps; check that against the pre-A3 body (`632f60ec7`).

### The probe after A3 (DEBUG, `VX1110_PROBE=1 nice -n 10 swift test --filter PurgeSweepCostProbe…`; her shape, E-4's 1,391 roots)

| Measure | In memory (load ~7) | On-disk encrypted (load 8–21) | Before A3 (`batch-a.md`) |
|---|---|---|---|
| Sweep, nothing eligible (3 runs) | 139.4 · 134.0 · 133.9 ms — deferred 1,391, purged 0, left 0 | not run this session | 122.7–129.2 ms in memory |
| Eligible drain, to quiescence | **9,560.7 ms in 88 sweeps, the longest 355.4 ms** — 1,389 families, 13,747 rows, 6.9 ms a family; calls: `sync_purge_execute` 1,389, `sync_horizon` 88, `sync_purge_ledger` 88, `schemaVersion` 176, `sync_challenge` 349 | **60,506.2 ms in 88 sweeps, the longest 3,475.1 ms** — 43.6 ms a family | ONE sweep of 7,021.5 ms in memory; 30,709.0 ms encrypted (load 4–9) |
| Ledger reconciliation, 1,389 families | **6,359.9 ms in 1,389 writes** (one a seq group), 4.6 ms a family, 13,747 rows | **35,632.8 ms in 1,389 writes**, 25.7 ms a family — the writer hold is one family | ONE write of 3,957.3 ms in memory; ONE write of 24,239.7 ms encrypted |

The totals grew (each bounded sweep re-runs its preflight, its reconciliation and its collection; each group its own commit) while the longest single hold shrank from the whole drain to one sweep of 16 families, and from the whole page to one family. The encrypted runs overlapped another session's load (15–21 one-minute), so their totals are inflated by an unknown factor (M1's caveat). The two families left after the drain and the reconciliation are the side finding's `.stale` (a stranded original's live comment; VX-1115's neighbourhood, not A3's).

### Piece 3's checks (each edited only `PurgeJanitor.swift` at `10a17bdbd`; logs in the session scratchpad)

| Check | The edit | Result |
|---|---|---|
| R3-1 — behavioural revert of the bound | the budget check `if false, …` | P3-1 RED, 8 issues — the seam tree's values again (`first.familiesPurged == Self.bound`, `executed.count == Self.bound`, `rootsLeftForNextSweep`, `pruneIntentsMinted == 0`, …); every other pin green |
| M3-2 — the order changed (P3-2's teeth) | the collected roots taken in reverse | P3-2 RED, 4 issues — both twins: `drained.facts.e1BlockStands`, `drained.facts.e1BlockOwesAPush` (E1's block purges under another order); collateral reds in P3-1 (1), P3-3 (3), P3-9 (2) |
| M3-3 — judged families spend the bound (P3-3's teeth) | `familiesHandled >= familiesPerSweep` | P3-3 RED, 3 issues (`report.familiesPurged == Self.bound` — 12, the stale and deferred four spent it); the rest green |
| R3-5 — behavioural revert of the groups | the page as ONE group at its max seq (today's write) | P3-5 RED 2 (`deletingWrites == 5`), P3-6 RED 3, its sweep half RED 2 (the sweep threw), P3-9 RED 3 (O and P dropped) — the seam tree's values again; P3-7 green |
| M3-6a — the cancel returns instead of throwing (P3-6's teeth) | `if Task.isCancelled { return }` | P3-6 RED (`Issue recorded`: a count returned), its sweep half RED (the sweep went on and threw at its collection read); the rest green |
| M3-6b — the scan point written to the page's max before the groups | an extra write ahead of the loop | P3-5 RED 1 (the extra scan-point write); P3-6 green — each group's own write overwrote it, so this edit could not leave the scan point wrong; hence M3-6c |
| M3-6c — each group writes the page's max (P3-6's scan-point teeth) | `setStateValue(…, top)` in every group | P3-6 RED 2 (`scanPoint(db) == 5_000`; the resumed store ≠ the uncut one — the cut groups were never dropped), its sweep half RED 1, P3-5 RED 1 |
| M3-7 — the call returns after its first group (P3-7's teeth) | `break` after the first group | P3-7 RED 3 — the returner's comment landed on the mirror as an orphan (`server.currentRow(block_comment) == nil` failed), stayed in B's store, and the stores diverged; collateral reds in P3-5, P3-6, P3-9 |

**Notes on piece 1.** The seams: `PurgeJanitor.familiesPerSweep` (internal var, default `familiesPerSweepBound` = 16; the parity twin sets `.max`) and `SweepReport.rootsLeftForNextSweep`. The bound is checked at the family boundary beside VX-657's cancel check, after B9's already-taken skip; it counts `familiesPurged` only (both purge arms), so deferred, stale and the local arm's raced `nil` never spend it. The P3 dumps compare the outbox by MEMBERSHIP: `sync_outbox.queued_at` is the capture trigger's own SQLite clock, which no date dependency holds constant (the first P3-2 run on the seam tree differed in exactly that one value). P3-3's put-back revives the block's exact stamp (block, takes, placement) without voiding the intents (10c's idiom): reviving the block row alone leaves its takes collectable as lone-take roots.

The first ruling's stop record follows (kept as written).

## What the ruling assumed, and what the code does

The ruling's parity rests on families being independent: purge them in any order or grouping and the store ends the
same. V-1 as the brief glosses it for A3 says: "the END STATE of a full drain equals today's unbounded drain (P3-2's
twin stores: equal dumps, equal ledgers), and no family purges that today's code would keep". P3-8 says "a second call
completes to the same end state as an uncut one". The code couples families in two ways, so a pass's end state
depends on the order and the grouping in which it takes them:

1. **Survivor detachment re-dirties a later family.** When note C purges, `PurgeFamily.deleteLocal` nulls
   `last_container_id` on any surviving block that points at C (`PurgeFamily.swift:321-340`). That includes a block B
   deleted earlier from C, under its own stamp, which is its own root. The UPDATE is an ordinary write, so the outbox
   trigger captures it. When B's family is judged later in the same pass, B reads as pending, and `familyVerdict`'s
   pending arm (`PurgeJanitor.swift:564-569`) defers it.
2. **The stranded-original join reads lineage edges that an earlier family's purge deletes.** `expandBlock` takes
   every edge touching a family block (`PurgeFamily.swift:165-168`). `joinStrandedOriginals` finds originals through
   those edges and joins one only when its whole descendant set, walked through edges, is in the family or absent
   (`PurgeFamily.swift:217-282`). Once an intermediate descendant has been purged with its edges, the original can no
   longer see the descendants behind it. Depending on order, it then joins too early (with a live descendant still
   standing), or is never found again (orphaned).
3. **`reconcileLedger` judges the join over the whole page at once.** It expands every present entry as ONE family
   (`PurgeJanitor.swift:333-342`), so where a chain crosses a chunk boundary the join comes out differently from
   chunk-by-chunk expansion. The ruling's own premise holds (one seq group is one `executePurge` is one family, so no
   family splits), but the join couples families across groups.

Today's order is arm-then-id: intents, then containers, readings, blocks and takes, each by id
(`PurgeJanitor.swift:404-466`). The ruled order is publication seq ascending, merged across the arms. For a world
holding either coupling, the two orders end in different states.

## The evidence (on the A1 + A2 tree, no A3 code; `VX1110A3OrderEvidence`: 4 tests, `EXIT 0`)

Each check builds twin worlds that differ only in processing order or grouping, using today's code alone. A horizon
held between two publications makes the earlier-published family go first, because A1 leaves the later root waiting.
That is what the ruled order does within one sweep. Two `reconcileLedger` calls over the two halves of one page are
what a chunk boundary between them does. The output lines, verbatim:

- **E1 (coupling 1).** B is deleted alone from note C, then C is deleted. B is published first.
  `today's order: sweep 1 purged=1 deferred=1 · sweep 2 purged=0 deferred=1 · C present=false · B present=true · B in outbox=true`
  `publication order: sweep 1 purged=1 · sweep 2 purged=1 deferred=0 · C present=false · B present=false · B in outbox=false`
  Under the ruled order B's family purges in a drain where today's code defers it, and today's code owes a push that
  the ruled order does not. This shape is common: delete a block from a note, later delete the note.
- **E2 (coupling 2, orphaning).** O and P are merged into M, M is divided (M2 derived from M), then M2 and M are
  deleted alone. M2 is published first; M has the smaller id.
  `today's order: O present=true P present=true M present=false M2 present=false · edges into O/P left=0`
  `publication order: O present=false P present=false M present=false M2 present=false`
  Today's code keeps O and P forever: they are live, unplaced and edge-less, never a root again. The ruled order
  purges them with M, as the 8b ruling intends.
- **E3 (coupling 3).** The purger runs today's drain on E2's world. Its two `executePurge` calls are the ledger's two
  seq groups. A twin device then reconciles that page.
  `purger: 2 executePurge calls ([6, 3] rows) · keeps O=true P=true`
  `whole page, one write: dropped=15 · keeps O=false P=false`
  `cut between the groups: dropped=9 · keeps O=true P=true`
  A chunk boundary changes what the reconciliation drops, so P3-8 cannot hold for this world. Today's one-write
  reconciliation also makes the second device DIVERGE from the purger and the mirror: it drops O and P, which they
  keep.
- **E4 (coupling 2, an early join, today's code).** O has two takes and is divided-W into B and C. O is released whole,
  with one take left on it as lineage. B is divided again into B and B2, and B2 is LIVE and placed. B and C are then
  deleted alone. One sweep, today's order (B before C by id):
  `before: B2 live=1 placed=1 · one sweep (B before C by id: true): purged=2 · O present=false · B2 live=1 · O's takes left=0`
  **Today's code physically purges an original, and the take left on it, while its grandchild lives.** The 8b
  promise is that the original stays while any descendant lives. B's purge cut B2's chain to O, and C's family then
  saw O as stranded. In this shape the ruled order loses O when B was deleted before C, and today's order loses it
  when B's id sorts before C's. Neither order is safe. This exists today, independent of A3.

To re-run: copy the instrument to `Tests/VariorumCoreTests/VX1110A3OrderEvidence.swift`, run
`nice -n 10 swift test --filter VX1110A3OrderEvidence`, then remove it again. It is not part of the PR.

## The conflict, item by item

- **Item 2 (the order) vs V-1.** E1 and E2 show a full drain in publication order ending differently from today's
  drain, and in each case purging a family or row that today's code keeps: B for now, O and P forever. P3-2's
  twin-store parity can then hold only against the NEW code run unbounded, and only for worlds without the couplings.
  The claim "equals today's" is false for her library's common E1 shape.
- **Item 5 (the chunking) vs P3-8.** E3 shows a chunked reconciliation ending differently from an uncut one wherever a
  lineage chain crosses a chunk boundary.
- **Not in conflict (reasoned, not run; INFERRED):** item 1's bound under TODAY's order preserves the end state. A
  bounded pass takes the same total order and stops between families, and the next pass re-collects the same
  remainder in the same order. P3-2 would then hold against today's drain by construction, given a constant clock (the
  harness clock ticks per read, and stamps written by detachment and intent completion follow the read count). Items 3,
  4, 6 and 7's other pins are unaffected, and so is item 8.
- **Also found while reading, for the probe's trim:** the probe's ledger page gives every ROW its own seq
  (`VX1110SweepCostProbe.swift:946-955`, `seq += 1` per row). Production grants one seq per `executePurge`, so one per
  family. Chunking that page "by whole seq groups" would split families. The trimmed probe must give one seq per
  family.

## For the architect (the re-ruling; nothing here is built)

The order, item 2:
- **(O-a) Keep the publication order and restate V-1 for A3.** The restatement: every family still passes the
  unchanged `familyVerdict` on the store as it then stands, so nothing purges that the verdict would not judge
  eligible. P3-2 compares bounded with unbounded under the NEW order (an internal budget knob, as `pruningTakesPerPass`
  is). E1 and E2 are recorded as accepted differences from today's drain, both in the direction the design intends.
  Cost: the drain's end state is no longer today's, and E4's loss moves to different worlds rather than going away.
- **(O-b) Keep today's order (intents, then arm, then id) and add the bound only.** V-1's equality with today's drain
  holds by construction, and P3-2 is green against it. Cost: the proposal's starvation-in-principle (a later container,
  or a block with a smaller id, overtakes a waiting family). At 16 a clean round against a few tens of new 30-day roots
  a day, no practical starvation (INFERRED).
- **(O-c) Fix the coupling first** (a ticket of its own: the stranded-original rule reading lineage past purges, and
  detachment not re-dirtying a row about to be purged), after which the order is free to choose. This changes what
  purges, so it reopens V-1 and is out of A3's scope.

The chunking, item 5:
- **(K-a) Keep 16 seq groups a write and restate P3-8** as chunked-cancelled-and-resumed equals chunked-uncut. E3 is
  recorded as a difference from today's one write, and in E3 the chunked result is the one that agrees with the purger.
- **(K-b) One seq group a write.** This replays the purger's own family sequence in its own order (seq ascending is
  the order the purger expanded and executed), so the joins agree with the purger's wherever the stores agree. It is
  the convergent grain. Cost: about 1,400 short transactions for E-4's backlog instead of about 88, with a similar
  total time (INFERRED; it would be measured).
- **(K-c) Keep the single write.** No chunking; the 24 s writer hold stays.

The implementer's lean, for what it is worth: **O-b + K-b.** O-b is the only order where A3 provably changes nothing
about WHAT purges (V-1 by construction), and E4 shows the order question cannot be settled by picking an order: it
belongs to the coupling's ticket. K-b is the only grouping that tracks the purger rather than today's divergent
one-write reconciliation. Both would want P-1110-2's wording to say so.

## Side findings (pre-existing, today's code; tickets at closeout, none fixed here)

1. **E4: an original with a live descendant can be purged** (data-loss class, `Sync/`). The stranded-original rule
   reads lineage edges that an earlier family's purge deletes (`PurgeFamily.swift:165-168`, `:247-282`).
2. **E2: stranded originals orphaned forever.** Live, unplaced, edge-less, never a root again: never purged, and never
   shown with their family.
3. **E3: the one-write ledger reconciliation can drop originals the purger kept.** The second device's store then
   diverges from the purger's and the mirror's (invisible rows).
4. **E1: purging a note re-dirties a block deleted earlier from it.** One needless push, and a needless deferral of an
   eligible family.
5. The probe's per-row ledger seqs (above).
