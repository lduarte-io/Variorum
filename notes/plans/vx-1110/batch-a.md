**Not done in this session:** A3 is NOT built (a proposal waiting for the architect's ruling, below); no app-target
test, release-mode figure or pre-A2 encrypted drain was run; the side findings and the out-of-scope scans are listed,
not fixed; the probe's fate is the architect's.

# VX-1110 — Unit A: the sweep costs nothing when nothing can purge (batch record)

Implementer: Opus (one batch, one acceptance unit). Brief: `notes/plans/fixes/vx-1110-mac-always-syncing.md`, "The
brief — UNIT A". Branch `vx-1110-mac-always-syncing`. Headless only (`nice -n 10 swift build` / `swift test --filter`).

## LIVE STATUS

| Piece | State |
|---|---|
| Record + seam proposal | DONE (ee7c43414) |
| Baseline probe (before any change) | DONE — numbers below |
| A1 — skip what cannot purge | DONE (d1ab4ca95) — pins green, red-on-old shown twice (pre-fix run, revert R1), teeth of (b)–(d) shown by mutation |
| A1 parity (purge + sync suites, zero test edits) | DONE — every core suite naming `SyncClient`, `FakeSyncServer`, `PurgeJanitor`, `PurgeFamily` or `LocalPurge` (60 suites by file; the filter list is in the scratchpad log), on d1ab4ca95: `✔ Test run with 571 tests in 85 suites passed after 93.536 seconds.` (gated suites skipped). Zero edits to any existing test file (`git diff origin/main...HEAD -- Tests/` shows only the new pin file and the orchestrator's probe) |
| Probe after A1 | DONE — numbers below |
| A2 — the two table scans | DONE (886422c24) — pins green, red-on-old shown twice (the A1 tree, revert R2), the equivalence pins' teeth by mutation |
| A2 parity | DONE — the same suites plus A2's, on 886422c24: `✔ Test run with 575 tests in 86 suites passed after 99.055 seconds.` Zero edits to existing tests |
| Probe after A2: an ELIGIBLE drain + a 1,400-family ledger reconciliation | DONE — in memory and on the encrypted store, numbers below |
| A3 — proposal only (an architect's fork) | WRITTEN — below; NOT BUILT, waiting for the architect's ruling |
| Whole core suite at the end | DONE — `nice -n 10 swift test` on 9af955855, EXIT 0: `✔ Test run with 747 tests in 140 suites passed after 73.001 seconds.` · `━ Test run with 4259 tests in 589 suites passed after 366.168 seconds with 5 known issues.` (the 5 are the Castle pair suites' declared `withKnownIssue` markers, VX-529 — none of this batch's) · `✔ Test run with 32 tests in 4 suites passed after 30.953 seconds.` (gated suites skipped; XCTest executed 0) |

**Revert state: no behavioural revert is in flight.** (A1's and A2's checks ran and were undone with `git checkout --`
on the one file each touched; `git status` read clean afterwards.)

## A1 — the design (settled before building)

In `PurgeJanitor.collectRoots`' four tombstone arms, each row also carries a flag computed in the same SQL: the
root's own `sync_row_seq.server_seq` is present, `> 0` and `> :horizon`, AND no live `purge_intent` names
`(table, id)`. A flagged root is not collected; it is counted as deferred instead. The intent arm is untouched; a
root with no `sync_row_seq` row (or seq 0) is collected as today.

The new probes' plans, read on the app's own SQLite after the suite (an uncommitted, removed check): each arm keeps
its pre-existing key-order scan of its own table, and the two new correlated subqueries are
`SEARCH s USING INDEX sqlite_autoindex_sync_row_seq_1 (table_name=? AND row_id=?)` and
`SEARCH pi USING INDEX uq_purge_intent_live (table_name=? AND row_id=?)`, evaluated per row the WHERE keeps (the
old tombstones only) — hence +2–4 ms on `collectRoots` at her shape.

Why the report still counts it: `SweepReport.familiesDeferred` is documented as "families collected but SKIPPED this
pass (… its publication had not crossed the horizon)", and four existing assertions read it
(`PurgeConvergenceTests:307`, `:896`; `SyncReconciliationProbeTests:349`, `:414`, each `>= 1` over a held family).
Counting the skipped roots keeps the report identical to today's in every case but one: a skipped root whose family
today reads `.stale` with no intent naming it (counted nowhere today; deferred now). That family writes nothing
either way. No existing assertion reads that case (checked: every `familiesDeferred` and `staleIntentsCompleted`
assertion in the core tests).

The shape: `collectRoots` keeps its signature and return (the probe and `LocalPurge` call it); a new
`collect(_:horizon:now:)` returns the roots plus the count of roots left waiting, and the transported sweep adds that
count to `familiesDeferred` at collection time.

### The test seam for pin (a) — proposed before building it

**No production seam.** The pins count expansions on the store's own connection: the in-memory store is a single
`DatabaseQueue` connection, and GRDB's `Database.trace` (registered once on it) sees every statement the sweep runs.
The pin counts the statements that open each kind's expansion — `SELECT id FROM lens WHERE container_id = ?`
(container), `SELECT id FROM reading_section WHERE reading_id = ?` (reading), `SELECT id FROM variant WHERE block_id
= ?` (block), `SELECT id FROM commit_point WHERE variant_id = ?` (take) — none of which A2 changes, and the verdict's
per-row read `SELECT server_seq FROM sync_row_seq WHERE table_name = ? AND row_id = ?`. Pin (b) is the positive
control that proves the counter sees expansions. As a second signal, the existing internal `afterFamily` seam
(VX-657), which fires once per root that reached the expand-and-judge step, is counted too. The trace pattern is the
one `NoteVersionsTests.explainedPlans` already uses.

### Callers of `collectRoots` and what each passes

| Caller | Horizon it passes | After A1 |
|---|---|---|
| `PurgeJanitor.sweep` (the transported road) | `min(server sync_horizon, own last_server_seq)` | above-horizon tombstone roots with no live intent are skipped, counted deferred; PENDING pins (a)–(d) |
| `LocalPurge.sweep` (the signed-out / never-signed-in road) | `0` | every tombstone root with a seq > 0 and no live intent is skipped. Today each such root costs a WRITE transaction (expand + verdict) and judges `.deferred`, or `.stale` (which writes only when an intent names the root). Unchanged in what it writes; PENDING pins (a), (c), (d) cover this road |
| `VX1110SweepCostProbe` (gated, throwaway) | the probe's fixed 124,789 | prints what it collects |

## A2 — the design (settled before building)

1. `SELECT id FROM container_block WHERE block_id = ?` becomes the two halves the partial indexes serve
   (`… AND deleted_at IS NULL` → `uq_cblock_ownership`; `… AND deleted_at IS NOT NULL` → `idx_cblock_dead_block`),
   `UNION ALL`: the halves are disjoint and together are every row.
2. The stranded-originals ancestor query drives from the ancestor set (`anc CROSS JOIN block`, SQLite's documented
   join-order control), so a family whose blocks have no `derived_from` edge reads no block row at all.
3. The two smaller scans (`canvas_layout WHERE container_id`, `lens_choice WHERE variant_id` / `WHERE lens_id IN`):
   LEFT, as the brief allows. No index serves their dead half: `canvas_layout`'s by-container index is
   `uq_canvas_layout_live (container_id, block_id) WHERE deleted_at IS NULL` and its other index leads with
   `block_id`; `lens_choice` has no index on `variant_id` at all, and its by-lens index is
   `uq_lens_choice_live (lens_id, block_id) WHERE deleted_at IS NULL`. A split would still scan for the dead half,
   and V-3 forbids a new index. Canvas is Debug-only and lenses are rare; the plan pin allows exactly these two
   tables by name, so any other scan fails it.

As built: `PurgeFamily.placementIDs(_:blockID:)` and `PurgeFamily.strandedOriginalCandidates(_:familyBlocks:)` (the
two statements hoisted into named internal functions so the equivalence pins run the production text). The plans
they get, printed by `theTwoRewrittenStatementsSeekTheirIndexes`:

- placements: `COMPOUND QUERY | LEFT-MOST SUBQUERY | SEARCH container_block USING INDEX uq_cblock_ownership (block_id=?)
  | UNION ALL | SEARCH container_block USING INDEX idx_cblock_dead_block (block_id=? AND deleted_at>?)`;
- ancestors: `CO-ROUTINE anc | SETUP | SEARCH e USING INDEX idx_edge_source (source_block_id=? AND type=?) | LIST
  SUBQUERY 1 | SCAN json_each VIRTUAL TABLE INDEX 1: | RECURSIVE STEP | SCAN a | SEARCH e USING INDEX idx_edge_source
  (…) | SCAN anc | SEARCH b USING INDEX sqlite_autoindex_block_1 (id=?) | CORRELATED SCALAR SUBQUERY …` — the block
  table is touched once per ancestor, by key, and never for a family with no lineage.

The descendant query inside the same fixpoint (`fam JOIN block d`) was checked by the plan pin and does NOT scan.

Pins: plan pins over the statements a real expansion runs (traced, then `EXPLAIN QUERY PLAN`), red on today's code;
result-equivalence pins comparing the old SQL (kept in the test as an oracle) with the new over a seeded store with
lineage, stranded originals, live and dead placements.

## Pins and their red-on-old evidence

`Tests/VariorumCoreTests/VX1110SweepSkipTests.swift` (suite "VX-1110 A1 — a tombstone whose own publication is above
the horizon is never expanded"). A fixed-horizon fake transport (horizon 1,000), the in-memory store, the backlog
built through the real delete ops (two deleted notes, two deleted books, two blocks and two takes deleted alone),
every deletion event backdated past the window on its own stamp, `sync_row_seq` laid by SQL.

| Pin | Kind | Today's code (run before the fix) | After the fix |
|---|---|---|---|
| (a) `anAboveHorizonBacklogIsNeverExpanded`, both roads | the bug pin | **RED**, 34 issues: each of the 8 roots `expansions → 1` and `verdictReads → 1` on each road (32), `outcome.judged → 8` on each road (2). Green on old already: `familiesDeferred == 8` (transported), the store dump byte-identical, no `executePurge` — the parity half | green |
| (b) `rootsAtOrBelowTheHorizonAreCollectedAndJudgedAsBefore` | boundary guard, the counter's positive control | green (8 purged, 1 deferred by a late member, every root expanded) | green |
| (c) `anAboveHorizonRootNamedByALiveIntentIsStillJudged`, both roads | intent-exception guard | green | green |
| (d) `localOnlyFamiliesPurgeAsBefore`, both roads | local-only guard | green | green |

**A2** — `Tests/VariorumCoreTests/VX1110FamilyScanTests.swift` (suite "VX-1110 A2 — a family's expansion reads the
family, never a whole table"). A lineage store built through the real ops: a divide, a merge (two stranded
originals), a divide-W whose original is later placed again (a block with a live AND a dead placement), an ARCHIVED
ancestor, a block deleted and put back, a move, a deleted take, a deleted note with lineage inside, a deleted book,
a savepoint; roots of every kind including a LIVE container root (the purge-wins roads).

| Pin | Kind | The A1 tree (no A2 code) | After the fix |
|---|---|---|---|
| `noStatementAnExpansionRunsScansTheBlockOrPlacementTable` | the plan pin (traced from real expansions, then `EXPLAIN QUERY PLAN` on the app's own SQLite) | **RED**, 30 issues: 22 × `scans ["container_block"]` (`SELECT id FROM container_block WHERE block_id = …`) and 8 × `scans ["b"]` (the `WITH RECURSIVE anc` query) — exactly the two statements T1 and M1 named | green |
| `theTwoRewrittenStatementsSeekTheirIndexes` | positive plan pin (added with the fix; references only traced SQL) | — | green, plans above |
| `theSplitPlacementReadAnswersExactlyTheOldOne` | equivalence (old SQL kept as a test oracle), every block + a missing id; non-vacuous: blocks with live+dead and dead-only placements | needs the hoisted function (green by construction on old) | green |
| `theAncestorReadDrivenFromTheAncestorsAnswersExactlyTheOldOne` | equivalence over every family's block set, every block, every pair, the whole store; non-vacuous: families with candidates, an archived and a placed ancestor | as above | green |

A2's checks, each at the committed 886422c24, each undone with `git checkout --` on `PurgeFamily.swift`:

| Check | The edit | Result |
|---|---|---|
| R2 — behavioural revert of A2 | both functions back to today's SQL text | the plan pin RED, 30 issues (22 × `container_block`, 8 × `b` — the pre-fix values); the positive plan pin RED (5); both equivalence pins green, as parity pins must be |
| E-1 — the dead half dropped | the `UNION ALL … IS NOT NULL` half removed | placement equivalence RED (8 blocks' dead placements lost); the positive plan pin RED (3) |
| E-2 — the archived fence dropped | `AND b.archived_at IS NULL` removed | ancestor equivalence RED (16 sets) |
| E-3 — the placed fence dropped | the `NOT EXISTS (… placed …)` removed | ancestor equivalence RED (42 sets) |

(b)–(d) of A1 describe today's behaviour, so they are green on both sides by design; their teeth are shown by mutating the
fix, not by a revert. Each check edited only `waitsAboveHorizon` at the committed d1ab4ca95 and was undone with
`git checkout --` (logs in the session scratchpad):

| Check | The edit | Result |
|---|---|---|
| R1 — behavioural revert of A1 | `waits` always `0` (nothing waits: today's collection) | (a) RED, 34 issues, the same values as the pre-fix run (`expansions → 1`, `verdictReads → 1` ×16 each, `outcome.judged → 8` ×2); (b)(c)(d) green |
| M-b — the boundary moved | `s.server_seq > :horizon` → `>=` | (b) RED, 29 issues (`outcome.purged → 0`, `outcome.deferred → 9`, every root `expansions → 0`); the rest green |
| M-c — the intent exception dropped | the `NOT EXISTS (… purge_intent …)` term removed | (c) RED on both roads, 8 issues (`expansions → 0` for both intent-named roots, `outcome.stale → 0`, the revived family's intent left LIVE — the 13j B1 hazard); the rest green |
| M-d — an absent seq read as above | `COALESCE((seq), :horizon + 1) > :horizon` | (d) RED on both roads, 18 issues (`outcome.purged → 0`, all 8 roots still on disk); the rest green |

## Probe numbers

All in-memory (`VX1110SweepCostProbe/inMemoryAtHerShape`, `VX1110_PROBE=1 nice -n 10`), DEBUG, 1,391 roots
(172 / 8 / 1,192 / 19), the fake horizon 124,789. Machine load (1-min average) 2–9 during the runs.

| When | Sweep (3 runs) | `collectRoots` | Report | Seed |
|---|---|---|---|---|
| Baseline, before any change | 14,087.8 · 14,623.2 · 14,659.4 ms | 11.5 · 11.6 · 12.0 ms | deferred 1,389 (+ 2 `.stale` with no intent, counted nowhere), purged 0 | SQL 28.2 s, ops 3.6 s |
| After A1 (d1ab4ca95) | **129.2 · 124.3 · 122.7 ms** — of which the pruning read (`prunableSavepoints`, out of scope) is 109.8–111.3 ms | 13.9 · 14.1 · 15.6 ms (+2–4 ms: two seeks per old tombstone); 0 roots returned, 1,391 counted waiting | deferred 1,391 (the 2 side-finding `.stale` families now count as deferred — the one report difference, no write either way), purged 0; outbox 0 and every row standing after three sweeps | SQL 20.2 s, ops 3.4 s |

The server calls per sweep are unchanged (schemaVersion 2, challenge 2, horizon 1, ledger 1): A1 changes local work only.

**The drain and the ledger reconciliation** (two probe tests added for this batch, `inMemoryEligibleDrain` and
`inMemoryLedgerReconciliation`, same seed, one timing each — both are destructive). The drain: the fake answers a
horizon at the account head (404,662), so every family is eligible; `executePurge` is a fake (an actor hop), so the
time is LOCAL work only — production adds one `sync_purge_execute` per family plus one `sync_challenge` per eight.
The reconciliation: the page another device's drain of the same families would hand this one (every row of each
eligible family, once, above the scan point), dropped by one `reconcileLedger()`.

| When | Drain: one sweep | Ledger: one `reconcileLedger()` |
|---|---|---|
| A1 tree, before A2 | **33,402.8 ms** — 1,389 families purged (13,747 rows), 24.0 ms a family; calls `sync_purge_execute` 1,389, `sync_challenge` 175; 2 families left (the side finding's `.stale`) | **8,253.5 ms** in ONE write transaction — 13,747 rows dropped, 5.9 ms a family; 2 left |
| After A2 (886422c24), in memory | **7,021.5 ms** — the same 1,389 families, 5.1 ms a family; the same calls | **3,957.3 ms**, still ONE write transaction — 2.8 ms a family |
| After A2, the app's own on-disk ENCRYPTED store (`AppDatabase.onDisk` + SQLCipher, WAL checkpointed after the seed; load 4–9) | **30,709.0 ms** — 22.1 ms a family of LOCAL work (two transactions a family; the commit is most of the difference from memory, INFERRED) | **24,239.7 ms in ONE write transaction** — 17.5 ms a family |

Not measured: the encrypted drain and reconciliation BEFORE A2 (M1's per-root costs put a pre-A2 encrypted drain
near 100 s — INFERRED, not run), and any release-mode figure (the suite's `@testable import` refuses `-c release`).

After A2 the deferred sweep is unchanged at 127.0 ms (nothing expands any more), and building the probe's own page
(1,389 expansions and verdicts in one read) fell from 13,703.9 ms to 1,358.9 ms — the same statements the
reconciliation and the eligible drain run.

## A3 — proposal (an architect's fork: NOT built; this session stops here for the ruling)

**What the numbers say.** After A1 and A2 a sweep with nothing eligible costs ~125 ms at her shape (110 ms of it the
out-of-scope pruning read). What is left is the day the horizon moves: E-8's dated steps (counted there in tombstoned
ROWS — at most 43 notes, 1 book and 264 blocks on 2026-12-06; up to ~170 notes, 8 books and ~1,700 blocks by 12-07),
or, at her word after the fix (R-1110-2), the five cursor rows deleted at once, which releases the whole backlog —
E-4's 1,391 roots and their growth — in one step: the "1,400-family step" below. One eligible family costs, on her
stack, ~22 ms of local work (encrypted, measured) plus
one `sync_purge_execute` round trip and one `sync_challenge` per eight — E-7 and E-9 put a round trip near
0.1–0.3 s — so ~0.12–0.35 s a family. An unbounded sweep at a 1,400-family step is therefore 3–8 minutes of
serial calls in one round on the first device, and on every other device one reconciliation of ~24 s in ONE write
transaction (measured above), inside the pre-round pass.

**1. The bound: at most N families PURGED per transported sweep** (synced or local-only alike — "families purged
≤ N", one deterministic, pinnable number). Deferred and stale verdicts never spend it: they cost no server call,
and after A1 a deferred root is mostly never expanded at all.

| N | Worst sweep on her stack (≈ N × 0.12–0.35 s) | A 1,400-family step drains in |
|---|---|---|
| 8 | ~1–3 s | 175 sweeps |
| **16 (recommended)** | **~2–6 s** | **88 sweeps** |
| 32 | ~4–11 s | 44 sweeps |
| 64 | ~8–22 s | 22 sweeps |

Recommended **N = 16**: a sweep never costs more than a short round does today, and the drain stays invisible.
An option not recommended: a time budget (stop starting families after ~3 s): it adapts to the connection, but it
needs a clock seam to pin and makes the drain's pace machine-dependent.

**2. "The rest waits" — the order, and the report.**
- Order (recommended): the intent arm first (her Delete Now is the impatience door and stays first), then every
  tombstone root by its OWN publication seq ascending, ties by (table, id) — one merged list across the four arms
  (each arm already reads the root's seq for A1; the sort is in Swift). Why it cannot starve: a family is overtaken
  only by a family published before it that becomes eligible later — a finite set that only shrinks, because every
  new deletion publishes with a higher seq. So a family at rank r among the eligible is purged by sweep ⌈(r+1)/N⌉
  plus the finite set that can still overtake it. Today's order (arm, then id) has no such bound: any later
  deletion with a smaller id, or any container, overtakes a waiting block. It also follows the horizon (the seq is
  what the horizon moves in) and uses the sync ordering authority, never a wall clock (SyncSpec §9).
  The alternative is to keep today's order: zero change, starvation only in principle.
- The report: `familiesPurged ≤ N`; a new `rootsLeftForNextSweep: Int` — collected roots the sweep did not reach
  because the budget was spent (0 when it ran to the end). It over-counts safely (some of those will defer). A
  sweep that stops at the budget skips step 5 (pruning): its intents would only queue behind the backlog, and it
  keeps the stopped sweep's work bounded.

**3. How the remainder continues without waiting on Unit B's cadence.** Nothing new is needed in Unit A: today's
scheduler sweeps after every clean round, so the next clean round takes the next N, and an idle device simply waits
(invisible, by the memo's own design). The requirement this puts on Unit B, to be written into its brief: while the
last sweep reported `rootsLeftForNextSweep > 0`, the next sweep runs at the next clean round, not at the hourly tick
(at N = 16 an hourly-only drain of a 1,400-family step would take 88 hours). Unit A does not touch `SyncScheduler`
or the app, and adds no self-chaining round: a chain of rounds is exactly the "Syncing" this ticket removes.

**4. The ledger reconciliation needs the same discipline, as a bound on the TRANSACTION, never on the call.**
Measured after A2: one `reconcileLedger()` of 1,389 families (13,747 rows) is 3,957.3 ms in memory and
**24,239.7 ms on the encrypted store, in ONE write transaction** — a 24-second writer hold on every other device at
each E-8 step, inside the pre-round pass, with her typing's autosaves queued behind it. Not safe as is.
Proposal: sort the page by `purgedSeq`, cut it into chunks of whole seq groups (a peer's family is one
`executePurge`, so one seq — a chunk never splits a family), at most K = 64 families per write transaction, each
chunk advancing the scan point to its own max seq inside its own transaction; ALL chunks in the one call,
cancellation honoured only between chunks (VX-657's rule). Why not bound the call: the pre-pass exists so a
returner's outbox is screened against the WHOLE page before anything pushes (13j ladder B, B2 — a never-pushed child
of a purged family must never land as a mirror orphan); a partial pre-pass would reopen that. Each chunk is
family-complete for its roots, so every intermediate state is a valid purge. K = 64 holds the writer ~1 s at the
measured 17.5 ms a family (likely less: the single huge transaction probably pays page-cache spill, INFERRED, to be
measured at build). The total time stays roughly what it is; only the writer hold shrinks.

**5. LocalPurge (the signed-out road): recommended unchanged (unbounded).** No network term, a transaction per
family already, outside sync, and its receipts promise prompt removal after a purge confirm. The option is the same
N.

**6. The pins, if ruled as recommended (each written first and shown red on the A1+A2 tree):**
- P3-1 (red on old): 2N+3 eligible families → one sweep purges exactly N, `executePurge` N times,
  `rootsLeftForNextSweep > 0`, every other family whole (per-family row counts unchanged).
- P3-2: drain parity — twin stores, one swept unbounded, one by repeated bounded sweeps: identical dumps and
  identical fake-server ledger sets, in ⌈M/N⌉ sweeps, the last reporting 0 left.
- P3-3: deferred-by-member and stale families ahead of N eligible ones in the order → one sweep still purges all N.
- P3-4 (red on old order): purge order is ascending root seq; a family at rank r purges by sweep ⌈(r+1)/N⌉ while
  new eligible families with later seqs (and smaller ids) arrive between sweeps.
- P3-5 (red on old): a page of M families drops in ⌈M/K⌉ write transactions (COMMITs counted on the store's
  connection), each of whole seq groups, the scan point at each chunk's max seq.
- P3-6: a cancel after chunk 1 (an internal `afterChunk` seam, VX-657's shape) leaves the scan point at chunk 1's max
  and the rest standing; the next reconcile completes; the end state equals the unchunked reconcile's on a twin store.
- P3-7: B2 under chunking — `aReturnersUnpushedChildNeverLandsAsAMirrorOrphan` green unedited, plus a multi-chunk
  variant with the unpushed child under a family in the LAST chunk.
- Parity: every purge and sync suite green with zero test edits (the VX-657 cancellation pins included).

P-1110-2 (QUESTIONS, at the merge) records the ruled N, K and the order.

## Met and left alone (none fixed here; each for the closeout's ticketing)

- **The side finding, measured in the probe**: 2 of the 1,391 synthetic families read `.stale` forever (a stranded
  original's live comment, `PurgeJanitor.swift` `isStrandedOriginSubtreeRow`). After A1 they are counted deferred
  in the report (no write either way) and, when eligible, are still expanded every sweep (2 families: cheap). Out of
  scope by the brief.
- **The pruning read** (`prunableSavepoints`): 110–113 ms of the 123–129 ms deferred sweep at her shape — it scans
  every savepoint (E-6, T1 Q4). Out of scope.
- **`Queries.setAsideOriginals`** (`Sources/VariorumCore/Queries/RestoreCost.swift:219-229`) writes the stranded-
  original predicate a second time with the same `FROM anc JOIN block b` shape A2 fixed, so it very likely scans
  `block` once per Restore confirm (INFERRED from the text; its plan was not read). Not `Sync/`, not this unit; its
  drift guard (`RestoreCostTests.theSetAsideReadAgreesWithThePurgeFamilyItMirrors`) still passes, since A2 changed
  no answer. Worth the same one-line `CROSS JOIN` in a ticket.
- **The collection scans** stay table-sized (14 ms at her shape): the four arms scan their tables in key order;
  T1's partial `deleted_at` indexes would make them ∝ tombstones but are a schema change (V-3).
- **The two small scans** left by A2 (`canvas_layout WHERE container_id`, `lens_choice WHERE variant_id` /
  `lens_id IN`) — no partial index serves their dead half (above).
- **The ledger page is unpaginated on the server** (T1, `sync_purge_ledger`): a 13,747-row page is one response.
  Server-side, out of scope.
- **The `afterFamily` seam's count** now skips roots A1 leaves waiting (it fires per root that reaches expand-and-
  judge). The VX-657 pins use eligible or never-synced families only; green unedited.
- **App-target tests were not run** (headless only): `QuitPurgeQuiesceTests`, `TrashPurgeDoorsTests`,
  `TrashMultiSelectTests`, `IAAndTrashShapeTests` drive the local road with never-synced families or intent-arm
  roots, which A1 leaves untouched (read, not run). PENDING the whole-Mac-target gate (ledger row 12).
- **The probe's fate** (gated, 980 lines now): for the architect. Recommended: a trimmed gated form stays (the
  at-shape sweep, the drain and the reconciliation, in memory and on disk; the scaling and page-read diagnostics
  dropped), so Unit B and A3 can re-measure; as written it should not ship.
