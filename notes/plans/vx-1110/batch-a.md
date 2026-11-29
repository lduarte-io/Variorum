**Not done yet (kept current; the closing form of this line names what this batch did NOT do):** everything below is
NOT-STARTED unless its row says otherwise. A3 is a proposal only and is never built in this session.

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
| Probe after A2: an ELIGIBLE drain + a 1,400-family ledger reconciliation | IN-PROGRESS — in memory DONE (numbers below); the encrypted on-disk twins running |
| A3 — proposal only (an architect's fork) | NOT-STARTED |
| Whole core suite at the end | NOT-STARTED |

**Revert state: no behavioural revert is in flight.** (A1's and A2's checks ran and were undone with `git checkout --`
on the one file each touched; `git status` read clean afterwards.)

## A1 — the design (settled before building)

In `PurgeJanitor.collectRoots`' four tombstone arms, each row also carries a flag computed in the same SQL: the
root's own `sync_row_seq.server_seq` is present, `> 0` and `> :horizon`, AND no live `purge_intent` names
`(table, id)`. A flagged root is not collected; it is counted as deferred instead. The intent arm is untouched; a
root with no `sync_row_seq` row (or seq 0) is collected as today.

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

After A2 the deferred sweep is unchanged at 127.0 ms (nothing expands any more), and building the probe's own page
(1,389 expansions and verdicts in one read) fell from 13,703.9 ms to 1,358.9 ms — the same statements the
reconciliation and the eligible drain run.

## A3 — proposal

PENDING (proposal only; written after A1, A2 and the measure, then this session stops for a ruling).

## Met and left alone

PENDING.
