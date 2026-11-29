# VX-1110 — Trace T1: the janitor's per-round cost

Tracer T1 (Opus), read-only, 2026-11-28. Brief: `notes/plans/fixes/vx-1110-mac-always-syncing.md`
§ "T1 — the janitor's per-round cost". Every claim carries `file:line` and is marked TRACED (code
path read end to end) or INFERRED (reasoning past what was read). Code is cited at the worktree's
HEAD (`a5d5350bb`).

Earlier work this builds on (per the orchestrator's pointer): `notes/plans/vx-1033/phone-sync-lag-report.md`
§4a (the round's call list) and §4b (the janitor's library-scaled reads). Where this file re-checks
that report, it says what still holds and what moved.

**Status: COMPLETE** — see the end of the file for the prod facts wanted, the open items and the fix options.

---

## Q1 — every server call `reconcileLedger()` and `sweep()` make in one round

### The scheduler's two call sites (TRACED)

- `SyncScheduler.runOneRound` calls `janitor.reconcileLedger()` FIRST, before the pull
  (`Sources/VariorumCore/Sync/SyncScheduler.swift:239-257`), and `janitor.sweep()` after a clean
  pull + push (`SyncScheduler.swift:281-287`). `status.isSyncing` is set true at `:217` and false
  only at `:330`, so both janitor passes sit inside "Syncing". A sweep fault is written to
  `lastError` but never un-succeeds the round (`:284-287`).
- The janitor is built once per `configure` over the SAME `SupabaseTransport` the engine uses
  (`App/Variorum/Shared/SyncSession.swift:211-213`); there is no caching wrapper in between, so
  every protocol call below is one HTTPS POST (`SupabaseTransport.swift:252-281` → `send` `:334-352`).

### The signer: why every pass pays its own challenge fetch (TRACED)

- `preflight()` (`PurgeJanitor.swift:87-104`) reads the keys locally, calls
  `transport.schemaVersion()` (`:97` → `SupabaseTransport.swift:107-129`, one POST to
  `sync_schema_version`), and returns a NEW `SyncChallengeSigner` (`:102-103`).
- A signer's stash starts empty (`KeyProofChallenge.swift:49`); its first `call` fetches a batch of
  8 nonces (`:96-98` → `SupabaseTransport.fetchChallenges` `:236-239`, one POST to
  `sync_challenge`), then spends one nonce per gated RPC (`:105`). So each signer costs one
  `sync_challenge` plus one call per RPC it signs, as long as it signs ≤ 8.
- `sweep()` calls `preflight()` (signer A, `PurgeJanitor.swift:134`) and then `reconcileLedger()`
  (`:145`), which calls `preflight()` AGAIN (signer B, `:310`). Signer A is used afterwards for
  `sync_horizon` (`:156-158`); its stash is still empty, so it fetches its own batch.

### The list, in order, for one round with nothing to purge (TRACED)

| # | Where | Call | Signed? |
|---|---|---|---|
| J1 | pre-pass `reconcileLedger` → `preflight` (`PurgeJanitor.swift:310` → `:97`) | `sync_schema_version` | no |
| J2 | pre-pass `signer.call` first pop (`:315`, `KeyProofChallenge.swift:97`) | `sync_challenge(8)` | no |
| J3 | pre-pass (`:315-317`) | `sync_purge_ledger(since: scanPoint)` | yes |
| — | engine pull + push (T3's) | — | — |
| J4 | `sweep` → `preflight` (`:134` → `:97`) | `sync_schema_version` | no |
| J5 | `sweep` → `reconcileLedger` → `preflight` (`:145` → `:310` → `:97`) | `sync_schema_version` | no |
| J6 | inner reconcile, signer B's first pop (`:315`) | `sync_challenge(8)` | no |
| J7 | inner reconcile (`:315-317`) | `sync_purge_ledger(since: scanPoint)` | yes |
| J8 | `sweep`, signer A's first pop (`:156`) | `sync_challenge(8)` | no |
| J9 | `sweep` (`:156-158`) | `sync_horizon` | yes |
| — | per `.eligibleSynced` family (none while every family defers) | `sync_purge_execute` (+1 `sync_challenge` per 8) | yes |

**Nine sequential HTTPS calls per round from the janitor alone** when nothing can purge: 3×
`sync_schema_version`, 3× `sync_challenge`, 2× `sync_purge_ledger`, 1× `sync_horizon`. With the
pull and push legs (T3: `sync_schema_version` + `sync_challenge` + `sync_pull` for the pull,
`sync_schema_version` for an empty push — the earlier report's rows 4–7), the round's floor is the
**13** the earlier report gives. **That list still holds at today's code** (the line numbers it
cites for `PurgeJanitor.swift` and `KeyProofChallenge.swift` are unchanged).

A 401 on any call adds one token refresh and a retry (`SupabaseTransport.swift:260-274`, `:112-116`);
`currentSession()` itself is a local read unless the token has expired (the earlier report's
`AuthSession.swift:621-656`; not re-read here).

### Which of the nine are needless (TRACED that they are repeats; the "needless" judgement is INFERRED)

- **J5 + J6 + J7 — the whole inner `reconcileLedger()` inside `sweep()`.** The comment at
  `PurgeJanitor.swift:138-144` says it is kept "cheap (since-scanPoint is empty the second time)
  and keeps standalone `sweep()` callers whole". It is cheap in server work, but it is still three
  round trips, every round, right after J1–J3 ran at the start of the same round. The only thing
  it can catch is a ledger entry written by ANOTHER device's purge in the few seconds between J3 and
  J7. The only production caller of `sweep()` is the scheduler (`SyncScheduler.swift:283`), which
  always ran the pre-pass first.
- **J4 and J5 — two lockstep checks inside one sweep**, and J1 a third, with the engine's own pull
  and push each checking again (T3). The marker cannot change inside a round in any way the client
  could act on; the R2-M2 note at `:298-309` asks only that the pre-pass "never run naked", which
  one check per round would satisfy.
- **J6 and J8 — two signers, two nonce batches, for one RPC each.** One signer per round (the
  engine's too) would cover J3, J7, J9 and the pull with one `sync_challenge(8)`.
- The minimum the janitor needs per round, keeping every refusal it has today, is INFERRED to be:
  one lockstep check, one challenge batch, one `sync_purge_ledger`, one `sync_horizon` — 4 calls,
  or 2 if the round's engine preflight and signer were shared.

---

## Q2 — the SQL of one family, statement by statement

### Method for the index claims

Each statement below was read in the code, and its plan was checked with `EXPLAIN QUERY PLAN` in
the system `sqlite3` (3.54.0) on an **in-memory** database (`sqlite3 :memory:`, no file created)
holding the schema's tables and EVERY index the migrations create on them, transcribed from
`Sources/VariorumCore/Persistence/Migrations.swift` (`:31`, `:45-47`, `:152-153`, `:217`,
`:231-232`, `:297`, `:354`, `:466-468`, `:509-511`, `:566`, `:876`, `:1110-1111`, `:1169-1170`,
`:1259-1269`, `:1549-1581`). No `ANALYZE` is run, matching the app (the migrations say so at
`Migrations.swift:495-497`). These are marked **PLAN-CHECKED**: the planner's answer for this
schema, not a timing, and not run on the app's own SQLCipher build of SQLite (its version was not
determined here). M1 can confirm any of them with `EXPLAIN QUERY PLAN` on the real stack.

Every statement goes through GRDB's `fetchAll/fetchOne(db, sql:)`, whose `SQLRequest` defaults to
`cached: false` (`.build/checkouts/GRDB.swift/GRDB/Core/SQLRequest.swift:100`), so each one is
prepared and finalized per call (TRACED in GRDB's source; the cost per prepare is not measured).

### Two statements that scan a whole table once PER BLOCK in the family (PLAN-CHECKED)

These are the findings the earlier report did not have:

1. **`SELECT id FROM container_block WHERE block_id = ?`** (`PurgeFamily.swift:164-165`, inside
   `expandBlock`) → `SCAN container_block`. Both indexes that lead with `block_id` are PARTIAL:
   `uq_cblock_ownership` is `WHERE deleted_at IS NULL` (`Migrations.swift:1563`) and
   `idx_cblock_dead_block` is `WHERE deleted_at IS NOT NULL` (`:1110-1111`). A query with no
   `deleted_at` term can use neither, and `idx_cblock_order` leads with `container_id` (`:1564`).
   So `expandBlock` reads the whole placement table, live and dead rows, **once for every block of
   every family**: a container root pays it once per member block, a block root once, and every
   stranded original once more.
2. **The stranded-originals ancestor query** (`PurgeFamily.swift:205-224`) → `SCAN b USING INDEX
   sqlite_autoindex_block_1`, then a probe of the `anc` CTE through an automatic index. The
   planner, stats-free, chooses to walk EVERY block in id order (to satisfy `DISTINCT b.id`),
   test `deleted_at IS NULL AND archived_at IS NULL` on each, run the `uq_cblock_ownership` probe
   for each live unarchived one, and only then look the id up in `anc`. So this runs a full scan of
   `block` **once per expansion that holds any block** (and once more per fixpoint pass that
   joined an original, `:199-251`), whether or not the family has any lineage at all.

Two more scans, smaller tables (PLAN-CHECKED):

3. `SELECT id FROM canvas_layout WHERE container_id = ?` (`PurgeFamily.swift:99-100`, container
   roots) → `SCAN canvas_layout` (`uq_canvas_layout_live` is partial, `Migrations.swift:152`;
   `idx_canvas_layout_block` leads with `block_id`, `:153`).
4. `SELECT id FROM lens_choice WHERE variant_id = ?` (`PurgeFamily.swift:188-189`, variant roots)
   → `SCAN lens_choice` (no index has `variant_id`, `Migrations.swift:231-232`); and
   `lens_choice WHERE lens_id IN (…)` (`:94-97`, container roots with a lens) → `SCAN
   lens_choice` (`uq_lens_choice_live` is partial). Canvas is a Debug-only mode and lenses are
   rare, so these tables are INFERRED to be small (PROD FACT WANTED below).

### Container root (`PurgeFamily.expandContainer`, `PurgeFamily.swift:87-141`)

| # | Statement | Plan (PLAN-CHECKED) | Scales with |
|---|---|---|---|
| 1 | `lens WHERE container_id` `:90-91` | SEARCH `idx_lens_container` | the note's lenses |
| 2 | `lens_choice WHERE lens_id IN (…)` `:93-97` (only if lenses) | **SCAN lens_choice** | the table |
| 3 | `canvas_layout WHERE container_id` `:99-100` | **SCAN canvas_layout** | the table |
| 4 | `reference WHERE container_id` `:101-102` | SEARCH `idx_reference_container` | the note's references |
| 5 | `post_tag WHERE post_id` `:103-104` | SEARCH `idx_post_tag_post` | the note's tags |
| 6 | `reading_post WHERE post_id` `:105-106` | SEARCH `idx_reading_post_post` | the note's memberships |
| 7 | `container_block WHERE container_id` `:107-108` | SEARCH `idx_cblock_order` | the note's placements |
| 8 | member blocks `:125-136` | SEARCH c (PK), SEARCH cb `idx_cblock_order`, SEARCH b (PK), temp b-tree DISTINCT | the note's placements |
| 9 | `expandBlock` × each member block (below) | — | blocks × (block-root cost) |
| 10 | `joinStrandedOriginals` (below) | **SCAN block** | the `block` table |

### Reading root (`expandReading`, `:143-150`)

| # | Statement | Plan | Scales with |
|---|---|---|---|
| 1 | `reading_section WHERE reading_id` `:146-147` | SEARCH `idx_reading_section_order` | the book's chapters |
| 2 | `reading_post WHERE reading_id` `:148-149` | SEARCH `idx_reading_post_order` | the book's membership rows, every status and liveness |
| 3 | `joinStrandedOriginals` | returns at once: no block in the family (`:200-201`) | — |

### Block root (`expandBlock`, `:152-178`; also run for each member block and each stranded original)

| # | Statement | Plan | Scales with |
|---|---|---|---|
| 1 | `variant WHERE block_id` `:155-156` | SEARCH `idx_variant_block` | the block's takes |
| 2 | `commit_point WHERE variant_id IN (variant WHERE block_id)` `:159-162` (only if takes) | SEARCH `idx_commit_variant` per take | the block's savepoints |
| 3 | `container_block WHERE block_id` `:164-165` | **SCAN container_block** | **the placement table** |
| 4 | `edge WHERE source_block_id = ? OR target_block_id = ?` `:166-169` | MULTI-INDEX OR (`idx_edge_source`, `idx_edge_target`) | the block's edges |
| 5 | `block_tag WHERE block_id` `:170-171` | SEARCH `idx_block_tag_block` | the block's tags |
| 6 | `block_comment WHERE block_id` `:172-173` | SEARCH `idx_block_comment_block` | the block's comments |
| 7 | `canvas_layout WHERE block_id` `:174-175` | SEARCH `idx_canvas_layout_block` | — |
| 8 | `lens_choice WHERE block_id` `:176-177` | SEARCH `idx_lens_choice_block` | — |
| + | `joinStrandedOriginals` once per expansion (as a root, not per member) | **SCAN block** | the `block` table |

### Variant root (`expandVariant`, `:180-190`)

| # | Statement | Plan | Scales with |
|---|---|---|---|
| 1 | `commit_point WHERE variant_id` `:183-184` | SEARCH `idx_commit_variant` | the take's savepoints |
| 2 | `lens_choice WHERE variant_id` `:188-189` | **SCAN lens_choice** | the table |
| 3 | `joinStrandedOriginals` | returns at once (no block) | — |

### Intent root

`PurgeFamily.expand` switches on the intent's `table_name` (`:75-81`), so an intent naming a
container, reading, block or variant costs exactly that kind's expansion; a `commit_point` or
`block_comment` intent is the row alone (the default arm, `:80`) and no stranded-originals pass.

### `joinStrandedOriginals` (`:196-252`) — for any family holding a block

- The ancestor query (`:205-224`): PLAN-CHECKED as a full `block` scan (above). Its CTE seeds and
  recursion use `idx_edge_source (source_block_id, type)`; it reads lineage past edge tombstones.
- For each live, unplaced, unarchived ancestor not already in the family: the descendant query
  (`:228-243`), SEARCH `idx_edge_target` per recursion step, `json_each` list built once with a
  bloom filter — ∝ that ancestor's descendants. If every descendant is in the family the original
  joins and is expanded (`expandBlock`, another placement scan), and the loop runs again.
- A lone block with no lineage still pays the one full `block` scan: the planner walks `block`
  before it ever looks at the (empty) `anc` set. (PLAN-CHECKED; whether SQLite cuts the outer loop
  short on an empty automatic index is the kind of thing M1's timing settles.)

### `familyVerdict` (`PurgeJanitor.swift:476-517`) — per family row, no early exit on a deferral

For EVERY row in `family.rows` (the loop at `:491-511`):

| Statement | Where | Plan |
|---|---|---|
| `SELECT server_seq FROM sync_row_seq WHERE table_name = ? AND row_id = ?` | `:492-495` | SEARCH PK |
| `rowExists`: `SELECT EXISTS (… FROM <table> WHERE <pk> = ?)` | `:497` → `:881-887` | SEARCH PK (covering) |
| `rowIsLive`: `SELECT deleted_at IS NULL FROM <table> WHERE id = ?` (tombstoned kinds only) | `:500-501` → `:519-524` | SEARCH PK |
| `isStrandedOriginSubtreeRow` (only when the row is live and originals joined; one PK read for a take) | `:502` → `:528-543` | SEARCH PK |
| `SELECT EXISTS (… FROM sync_outbox WHERE table_name = ? AND row_id = ?)` | `:505-508` | SEARCH PK (covering) |

So **3 point reads per row** (4 for a container/reading/block/variant/comment row), all indexed.
The loop only ever returns early for `.stale` (`:503`): a row whose seq is above the horizon sets
`allSyncedEligible = false` (`:510`) and the loop **keeps going to the last row**, because a later
row could still make the family stale. (TRACED.)

### The cost of one `.deferred` family, as a formula (INFERRED from the TRACED statements)

Let, for one family: `B` = blocks in it (member blocks + stranded originals), `R` = its rows
(every table), `P` = rows in `container_block`, `N` = rows in `block`, `L`/`C` = rows in
`lens_choice`/`canvas_layout`. Per root, the sweep does one `database.read` (`PurgeJanitor.swift:187-191`)
holding:

- **container root:** ~8 + 7·B indexed statements, **B scans of `container_block` (B·P rows)**,
  **1+ scans of `block` (N rows)**, one scan of `canvas_layout` (C) — then **~3.5·R** point reads.
- **block root:** ~8 indexed statements, **1 scan of `container_block` (P)**, **1+ scans of
  `block` (N)**, then ~3.5·R point reads. (One more placement scan per joined original.)
- **variant root:** 1 indexed statement, **1 scan of `lens_choice` (L)**, then ~3.5·R point reads.
- **reading root:** 2 indexed statements, then ~3.5·R point reads — no scan.

In table-row terms, a deferred family costs about **(B·P + N)** rows scanned when it holds blocks,
plus R-proportional point reads; nothing it learns is kept, and it is all repeated next round.

### The per-round total for E-4's backlog (INFERRED; the row counts are the brief's M1 shape)

Using M1's seeded shape (about 27,000 blocks, so `N` ≈ 27,000 and `P` ≈ 27,000 plus dead
placements) and E-4's roots — 172 containers (≈ 21 blocks each, 27,000 / 1,300), 1,192 blocks,
19 takes, 8 readings:

| Root kind | Roots | Placement-table scans | Block-table scans | Rows scanned (≈) |
|---|---|---|---|---|
| container | 172 | 172 × ~21 = ~3,600 | 172 (+ fixpoint passes) | 3,600·P + 172·N ≈ 97 M + 4.6 M |
| block | 1,192 | 1,192 (+ originals) | 1,192 | 1,192·P + 1,192·N ≈ 32 M + 32 M |
| variant | 19 | — | — | 19·L |
| reading | 8 | — | — | — |
| **all** | **1,391** | **~4,800** | **~1,360** | **≈ 165 million row visits per round** |

**A lower-bound timing of the two per-family scans** (plain `sqlite3 :memory:`, unencrypted, no
file; 30,000 blocks, 30,000 placements, 3,000 lineage edges; the machine was loaded — an
`xcodebuild test-without-building` run and M1's `swift test` were both running, load average ~13
on 12 cores — so these are inflated, but also flattered by being in memory and unencrypted):

| Statement, at 30,000 blocks | Per call |
|---|---|
| `container_block WHERE block_id = ?` (the per-block placement scan) | **≈ 1.1 ms** |
| the stranded-originals ancestor query, for a one-block family with no lineage | **≈ 18 ms** |
| a PK point read (for scale) | ≈ 0.002 ms |

Applied to E-4's backlog: ~1,360 ancestor queries × 18 ms ≈ **25 s**, plus ~4,800 placement scans
× 1.1 ms ≈ **5 s** — **about half a minute per round in plain SQLite, before encryption, page
misses, the per-root read-transaction hops and Swift-side work**. The ancestor query's 18 ms is
the planner's choice to walk all 25,000 live blocks and probe `uq_cblock_ownership` for each,
before it consults the (empty) ancestor set. This is the single largest term found. It is
INFERRED (not measured on the app's stack) that the app's SQLite picks the same plan; M1's
numbers, or `EXPLAIN QUERY PLAN` through GRDB, settle it.

That is on top of the four collection scans and the pruning scan (Q4). The point reads (~3.5 per
family row, perhaps 30,000–60,000 a round) are small beside it. Each row visit is cheap (a B-tree
step in an already-decrypted page), so the wall-clock number is M1's to measure, but the shape is
plain: **the backlog's cost grows as (roots × table size)**, i.e. with the library twice over, not
with what changed. (Container family size "≈ 21 blocks" assumes her deleted notes are average
notes; PROD FACT WANTED below.)

### The collection itself (re-checked against the earlier report's §4b.1 — it still holds)

`collectRoots` (`PurgeJanitor.swift:360-427`), one read transaction (`:165-167`), PLAN-CHECKED:

| Arm | Plan | Scales with |
|---|---|---|
| intents `:366-388` | `SCAN pi` (the PK autoindex), SEARCH `sync_row_seq` PK, SEARCH `sync_outbox` PK | **every `purge_intent` row ever written** — completed intents are tombstoned (`PurgeFamily.swift:396-416`), never removed: `purge_intent` is in no family (`deleteOrder`, `PurgeFamily.swift:33-38`) and no tombstone arm collects it |
| containers `:393-398` | `SCAN container` (PK autoindex, for the `ORDER BY id`) | the `container` table |
| readings `:399-404` | `SCAN reading` | the `reading` table |
| blocks `:405-417` | `SCAN b` (PK autoindex); the NOT EXISTS seeks `idx_cblock_dead_block` + container PK, only for old dead rows | the `block` table |
| takes `:418-425` | `SCAN v` (PK autoindex) + block PK seek | the `variant` table, reading each row past `working_text` to reach `deleted_at` (the earlier report's point; column order at `Migrations.swift:1329-1341`) |

In-memory lower bound at 39,000 takes of 400–1,300 characters: the take arm ≈ 29 ms. Small beside
the per-family work, but paid every round and growing with the library.

---

## Q3 — re-collection, memory, early exit; and can the root's own seq decide?

### Confirmed: no memory, no early exit (TRACED)

- `.deferred` only increments a counter (`PurgeJanitor.swift:206-207`). Nothing is written: the
  janitor's only `sync_state` keys are the ledger scan point and the acknowledged floor
  (`:862`, `:848`), and the `processed` set is per sweep and filled only by PURGED families
  (`:176`, `:219`, `:247`).
- The next sweep's tombstone arms (`:393-425`) have no seq or horizon term at all, so the same
  roots come back; each is expanded whole in its own read (`:187-191`) and judged row by row with
  no exit short of `.stale` (`:491-511`).
- **The asymmetry worth noticing:** the INTENT arm already does the cheap check — it collects a
  published intent only when the intent's own `sync_row_seq` is `<= :horizon` (`:377`). The
  tombstone arms, which carry the whole E-4 backlog, have no such test.

### The equivalence (TRACED from `familyVerdict`, `PurgeJanitor.swift:476-517`)

Let `s` be the root's own `sync_row_seq` and `H` the sweep's horizon (`min(server horizon, own
cursor)`, `:155-158`).

**If the root row exists locally and `s > H`, the verdict can only be `.stale` or `.deferred`.**
`s > 0` sets `anySynced` (`:496`), so the local-only branch (`:512-515`) cannot be reached; the root
exists, so the loop reaches `:510` for it (unless `:503` has already returned `.stale`), and
`s > H` clears `allSyncedEligible`, so `:516` returns `.deferred`. The `localOnlyIntent` override
(`:198`) only ever demotes to `.deferred`.

**And `.stale` differs from `.deferred` only when a live intent names the root.** The `.stale`
branch calls `completeStaleIntents(root)` (`:205` → `:579-596`), which voids live intents whose
`(table_name, row_id)` is the ROOT; with none, it is an empty write and the two outcomes leave the
store identical (only the discarded report's counters differ — the scheduler drops the report,
`SyncScheduler.swift:283`).

So a check placed in `collectRoots`' four tombstone arms — *skip a root whose own `sync_row_seq` is
above the horizon, unless a live `purge_intent` names it* — reaches **exactly the same data
outcome** as today's expand-and-judge for every root it skips. It costs one PK probe of
`sync_row_seq` (and one of `uq_purge_intent_live`) per old tombstone. For E-4's backlog, where every
root is above the horizon, it would replace ~1,390 expansions per round with ~1,390 point reads.

### The cases where the root's own seq is NOT enough

| Case | Why the seq alone cannot decide | What a pre-check must do |
|---|---|---|
| **Intent-arm roots (stale intents)** | The root may be LIVE again (restored since the confirm). The true verdict is `.stale`, which COMPLETES the intent (`:200-205`; memo §6c item 3, the B1 blocker). Deferring it on the root's seq leaves a stale intent standing, which could later claim a re-delete of the same row before its 30-day clock — the exact B1 class. The root may also be ABSENT (an intent honored after the rows went, `PurgeFamily.swift:67-70`): then its `sync_row_seq` is gone too (`PurgeFamily.swift:464-471`). | Exclude intent-arm roots, and tombstone roots named by a live intent, from the pre-check. They are few (E-5: four), and the intent arm already filters on the intent's own seq. |
| **A tombstone root whose family has a live member** | Reachable only if a take or comment of a dead block escaped the cascade (a live child under a dead parent is normally joined to the cascade at apply — SyncSpec §7, the orphan repair); a reading's and a take's families hold no tombstoned kind but the root itself (`PurgeFamily.swift:143-150`, `:180-190`). The verdict is `.stale`; with no intent naming the root it writes nothing. | Nothing — identical outcome (above). |
| **Restored rows** | A tombstone root restored after collection: the tombstone arms require `deleted_at IS NOT NULL`, so it is not collected next round; within one sweep, a restore between the collection read and the expansion read gives `.stale` with no intent — no write. | Nothing — identical. |
| **Local-only families** | `s` is 0 (absent), so `s > H` never holds; the full verdict runs as today (`.eligibleLocalOnly`, or `.deferred` when a seq-absent row is outbox-pending on the transported road, `:513`). If `H` is 0 and `s > 0` the verdict is `.deferred` either way. | Nothing — the pre-check simply does not fire. |
| **An outbox-pending member** | Pending only ever makes a family MORE deferred (`:509-510`). When `s > H` the answer is `.deferred` regardless; when `s ≤ H` the family still needs judging. | Nothing. |
| **The block and take arms when `s ≤ H`** | The pre-check is SUFFICIENT for deferral, never NECESSARY. A family whose root crossed the horizon can still defer on a member with a later seq: a savepoint renamed after its take died, a comment or lens pick edited later, an edge written later to the dead block, a stranded original with later metadata, a member block of a dead note written after the note. These still pay the full expansion — but they are also the families that are about to purge or are waiting on one newer row, not a standing backlog. | Leave them to the full verdict. |
| **The root row absent** | `rowExists` false makes the loop `continue` before `:510` (`:497-499`), so the root's seq does not block eligibility. Tombstone-arm roots exist by construction (read moments earlier in the same sweep), so this matters only for intent roots — excluded above. | Require the root row to exist (free: the arm just read it). |

One INFERRED caveat: E-4's "above the horizon" was measured on the MIRROR's `server_seq`. The
pre-check reads the LOCAL `sync_row_seq`, the seq at which this device last accepted the row; after
the round's own pull (which always runs before the sweep, `SyncScheduler.swift:263-283`) the two
agree for any row the cursor has passed. Equivalence above does not depend on that — the pre-check
and the verdict read the same local value.

### What the pre-check does not cure

The four collection scans stay table-sized (Q2), and the day the horizon finally moves (E-2:
2026-12-06, then 2026-12-21/22) every root whose whole family crossed becomes `.eligibleSynced` at
once. Each costs one `sync_purge_execute` (`:225-228`) plus one `sync_challenge` per eight calls, and
its own local write, **serially inside one round** (`:178-251`) — on the order of 1,400 families
means roughly 1,600 HTTPS round trips and the same two table scans per family again, in a single
"Syncing" round (INFERRED from the TRACED loop; the count depends on PROD FACT 3 below). The other
devices then each receive those ledger entries in one unpaginated `sync_purge_ledger` page
(`Server/supabase/12_phase13y_tenant_seq.sql:1218-1226`) and drop the families in one local write
(`PurgeJanitor.swift:325-339`), each with its own expansion.

---

## Q4 — `prunableSavepoints` and step 5

### Per-round cost (TRACED call path; PLAN-CHECKED statements)

Step 5 (`PurgeJanitor.swift:257-274`) runs every clean round unless the `history_pruning` setting
is `never` (one setting read, `Sources/VariorumCore/Queries/IdleCommit.swift:96-100`; default
`.standard`):

1. **The candidate query** (`:639-653`): PLAN-CHECKED as `SCAN cp` — the WHOLE `commit_point`
   table, every savepoint of every kind — then a PK seek of `variant` per row, then a temp B-tree
   for the `GROUP BY`. The `LIMIT 64` cannot cut the scan short, because the grouping is finished
   before `HAVING`/`ORDER BY`/`LIMIT` apply. The `cp.kind = 'auto'` test reads each record past
   its `text` (column order: `text` before `kind`, `Migrations.swift:1351-1355`), and the
   `v.deleted_at IS NULL` test reads each take past `working_text`. **This corrects the earlier
   report's §4b.3 in direction only** (it drives from `commit_point`, not from `variant`); the
   magnitude it gave holds. In-memory lower bound at 36,000 savepoints / 39,000 takes: ≈ 21 ms.
2. **Per candidate take** (≤ 64): `commit_point WHERE variant_id = ?` with a NOT EXISTS against
   `purge_intent` (`:656-666`) — SEARCH `idx_commit_variant`, SEARCH `idx_purge_intent_row`
   (covering) per savepoint — plus a `DateFormatter` parse per row in Swift (`:667-672`) and the
   pure rule (`Sources/VariorumCore/Domain/SavepointPruning.swift`). ∝ those takes' savepoints.
3. **The mint**, only when something qualifies: `Operations().requestPurge` (`:270-271` →
   `Sources/VariorumCore/Operations/Operations+Purge.swift:49-53`, `:104-139`), one write
   transaction, one `purge_intent` row per savepoint (a SEARCH of `uq_purge_intent_live` each).

### Can step 5 mint round after round? No runaway — but it starves (TRACED logic; INFERRED rates)

- **No re-mint of the same savepoint.** Step 2 excludes any savepoint named by ANY intent, live or
  completed (`:662-664` has no `deleted_at` term). After a mint, the remaining set for that take is
  its newest 10 quiet savepoints plus younger ones; `SavepointPruning.prunable` keeps the newest 10
  and requires `createdAt < now − 90 days` (`SavepointPruning.swift`, `prunable`), so the take yields
  nothing more until another of its savepoints ages past 90 days. Mints therefore arrive at the rate
  savepoints in those 64 takes age into eligibility — bounded, not every round.
- **But the candidate set is frozen while the horizon is.** The candidate query's
  `HAVING COUNT(*) > 10` counts ALL quiet savepoints, including the ones already named by an intent
  (`:641-649`). Those rows stay in `commit_point` until their intents purge — which needs the
  intents' own seqs below the horizon (`:377`). With the horizon frozen since 2026-10-07, the same
  first 64 takes by id are re-selected every round forever, and **no take beyond them is ever
  considered** — the comment's "the backlog drains across passes" (`:33-35`) does not hold.
  (Even with a moving horizon, a take with more than 10 quiet savepoints that are all younger than
  90 days holds a candidate slot permanently while yielding nothing; 64 such takes sorting first by
  id would starve the rest. INFERRED.)
- **Each mint is an ordinary write** (the outbox triggers capture `purge_intent`), so a round that
  mints leaves a non-empty outbox, which the session's outbox observation turns into a settle
  trigger and a following round (`App/Variorum/Shared/SyncSession.swift:230-237`). In the deferred
  steady state this is the ONLY write the sweep makes; T2 owns whether it matters.
- The minted intents themselves cost little afterwards: unpushed, they are collected as
  local-only-intent roots (`:381`) for one round (`commit_point` roots expand to the row alone,
  `PurgeFamily.swift:80`) and defer; once pushed, their seq is above the horizon and the intent arm
  skips them.

---

## Q5 — where a device id comes from, and what retires a `device_cursor` row

### The id the engine presents (TRACED)

- The pull's device id is `keyProvider.deviceIdentity()` (`Sources/VariorumCore/Sync/SyncEngine.swift:590`,
  `:1086-1092`), sent only on a round's FIRST window, whose `since` is the committed cursor
  (`:653-664`).
- The provider returns `session.library.section.deviceID` (`App/Variorum/Shared/Protection/NewRoadSyncKeyProvider.swift:59-62`):
  THIS Mac's section of the library's protection record. It belongs to the LIBRARY on this device,
  not to the account. (Before VX-329 / 0.10 it lived in a per-store sync custody item,
  `SyncCustodyRecord`, keyed by store id — commit `d6ef0c6d6`; that road was deleted with VX-329,
  `483419aeb`, and nothing carries its identity forward.)

### Every place a NEW device id is minted (TRACED; ids are random UUIDs, `App/Variorum/Shared/Protection/SystemIDsLeaf.swift:18`)

| Occasion | Code |
|---|---|
| **Create a library** — a fresh install's first open, and "start fresh" after a pre-design store is set aside (the 0.10 crossing: AppSpec §12, rule 26) | `Sources/VariorumCore/Protection/Executor/Acts/DeviceActs.swift:116-147` (mint `:124`) |
| **Make this my library**, over the current library or into an empty slot | `Sources/VariorumCore/Protection/Executor/Acts/Copies.swift:533-534`, `:622-623` |
| **Opening a library this Mac holds no memory item for** — a library opened from a copy or another Mac, a Keychain reset, a memory item that fails its seal; persisted at once by the open's `.refreshMemory` repair | `Executor.swift:247-260` → `Sources/VariorumCore/Protection/Model/DeviceSection.swift:191-197`; `ExecutorRepairs.swift:169-178` |
| **Returning to a library after another library was open on this Mac** — a consequence of the row above: creating or opening any library DELETES every other library's memory item ("this Mac remembers ONE library") | `ExecutorRepairs.swift:174-177`, `DeviceActs.swift:142-146` |
| After an act resumed from a plan with no memory settles | `Executor.swift:283-288` |

Not occasions (TRACED unless marked): signing out and back in, or re-joining the same library to
the same account (the id is the record's, untouched by the account); Leave or Move account
(`account_data_truncate` has no `device_cursor` statement, `Server/supabase/13_phase13i_wings.sql:567-619`);
a test account (its rows live under its own `owner_id`; the table's key is `(owner_id, device_id)`,
`Server/supabase/10_phase13j_purge.sql` / memo §5b); a Mac reinstall over the same container and
Keychain (INFERRED — the memory item survives). A phone app deleted and reinstalled starts a new
library, hence a new id (INFERRED — the platform removes the app's container).

### The server's writers (TRACED)

- **The only insert/update is `sync_pull`'s upsert** — in the deployed body
  `Server/supabase/maintenance/vx495-pull-keyset.sql:201-211`: insert `(owner, device, since_seq,
  now())`, on conflict `last_seq = greatest(old, new)`, `seen_at = now()`. A row never moves down.
- **The only deletes:** `account_purge` (Delete Account) removes every row of the account
  (`Server/supabase/13_phase13i_wings.sql:890`, the latest definition); and the VX-919 cap trigger
  (`maintenance/vx919-device-cursor-cap.sql`) — **authored, never deployed** (its header,
  `:5-9`), and it trims only past 64 rows per account. Once, at the pre-13x window, a stale row
  was deleted by hand at her word (SyncSpec §12, the pre-13x entry).
- **Nothing retires a cursor row**, at 60 days or ever: `sync_horizon()` merely leaves rows unseen
  for 60 days out of the `min` (`Server/supabase/12_phase13y_tenant_seq.sql:1182-1198`); the rows
  stay. No client code names `device_cursor` (a repo search finds it only in `Server/` and tests),
  and no RPC lets a device say "my old id is gone".

### What this says about E-2's five rows (INFERRED)

- **The three rows last seen 2026-10-22 18:28 → 2026-10-23 00:12 UTC** fit the 0.10 crossing
  (VX-329): each of her three devices set the pre-design store aside and created a new library, so
  each began presenting a new id; the old ids lived in the deleted custody road. A marker-13 build
  stops upserting at the marker-14 deploy (the lockstep check precedes the pull,
  `SyncEngine.swift:591`), so all three last-seens precede the deploy moment.
- **The two rows of 2026-10-07 and 2026-10-08** predate 0.10, when the id rode the per-store custody
  item: a new store or an unreadable custody item (a reinstall, a re-signed build) minted a fresh
  identity (the `d6ef0c6d6` message: "a re-minted identity reconciles as a purge-ledger returner").
  Which device did what on those days cannot be settled from code or from `device_cursor` (it has
  no column that names a device).

---

## Q6 — what the purge memo intended (quoted, `notes/plans/phase-13j-purge-memo.md`)

**For a device that never returns** — accepted up to 60 days of frozen purging, no sooner exit:

> "**A device unseen for 60 days leaves the horizon.** Otherwise one phone in a drawer freezes
> purging for the whole account forever. The dropped device is not forgotten silently — see the
> ledger below." (`:74-76`)

> "| Horizon drop-out | **60 days** — a device unseen that long leaves the horizon; the ledger
> fences a returner (8) |" (`:108`)

The memo has no case for an id that is abandoned because the SAME device took a new one; every
re-mint above looks to the server like "one phone in a drawer".

**For the cadence and the visibility** — "periodic" and "invisible", never "every round":

> "**The clock the USER sees is not the horizon.** 30 days is when things leave every surface.
> The janitor trails behind, invisibly, and takes the bytes when it is safe. She never waits on
> it, and never sees it." (`:77-79`)

> "A small periodic pass, riding the existing sync scheduler:" (`:141`)

> "It is idempotent, resumable, and never blocks anything the author is doing. If the horizon
> cannot be established (no server, no session), it does nothing — the safe answer." (`:150-152`)

> (the local road, §6c) "runs it on never-signed-in installs (launch + hourly + after each purge
> confirm)" (`:475-477`)

The build chose "after EVERY clean round" (`SyncScheduler.swift:276-287`; `SyncSession.swift:192-198`:
"The janitor sweeps after each clean round"), and runs it inside `status.isSyncing`
(`SyncScheduler.swift:217`, `:330`) — so the pass she was promised never to see is what the sidebar
shows as "Syncing".

**The cost was known and parked.** The 13j ladder B finding B6
(`notes/plans/phase-13j-deletion-and-trash.md:3893-3899`, disposition `:4375-4380`) and the
KnownIssues row it landed (`notes/KnownIssuesArchive-2026-10-06.md:20`, owner "12 (Hardening)";
exported as VR-45 in `notes/source/github-issues-export-2026-10-06.json`):

> "Purge janitor sweep is corpus-shaped per clean round … four tombstone-root scans … plus the
> savepoint-pruning candidate aggregation over ALL of `commit_point` … after EVERY clean sync
> round — edit-adjacent cadence … Remedy sketch: partial indexes on `deleted_at` (`WHERE deleted_at
> IS NOT NULL` — tombstones are sparse), a sweep-every-N-rounds/daily throttle, and/or a dirty flag
> set by `requestPurge`/`deleteX` so quiet rounds skip collection. Measure against real corpus
> sizes"

That row named the collection scans; it did not see the per-family scans (Q2's two), nor that a
frozen horizon turns the whole 30-day pool into a standing per-round backlog. Which VX ticket the
row became was not found in the board snapshot (the mobile twin is VM-182).



---

## PROD FACT WANTED

Each is a metadata-only read the orchestrator could run; none is needed to accept the mechanism,
all would turn the formula into her numbers.

1. **Row counts on her mirror** (live and tombstoned separately): `container_block`, `block`,
   `variant`, `commit_point` (by `kind`), `canvas_layout`, `lens_choice`, `purge_intent`. The two
   per-family scans are `container_block` and `block`; `purge_intent` sets the intent arm's scan.
2. **Family sizes of E-4's roots:** for the 172 dead containers, the count of member blocks
   tombstoned at the container's exact stamp (the blocks that ride, `PurgeFamily.swift:125-136`);
   for the 1,192 dead blocks, how many have any `derived_from` edge.
3. **The seq distribution of E-4's roots against the coming horizons:** how many of the 1,391
   roots (and of the whole tombstone pool) carry `server_seq ≤ 131,241` and `≤ 226,662`. That is the
   number of `sync_purge_execute` calls the first round after 2026-12-06 and after 2026-12-21/22
   will make serially (Q3, "what the pre-check does not cure").
4. **Whether any E-4 root is named by a live `purge_intent`** (E-5's four targets): those are the
   roots a seq pre-check must leave to the full verdict.
5. (Not answerable from the server) which device and which act produced the 2026-10-07 and
   2026-10-08 cursor rows — `device_cursor` holds no device description; only her recollection
   of what was reinstalled or rebuilt those days can say.

## What I could not determine

- The wall-clock cost on her stack: SQLCipher page decryption, a cold page cache after a Castle
  unlock, and the app's own SQLite version's plan choices (the plans here are the system
  `sqlite3`'s, stats-free like the app). M1's timing is the measure.
- Whether the app's SQLite makes the same choice for the stranded-originals query (walk `block`
  first). If it drives from the ancestor set instead, that query is cheap and the placement scans
  (~5 s lower bound) lead.
- Which VX ticket the parked VR-45 row ("Purge janitor sweep is corpus-shaped per clean round")
  became; it is not in the current board snapshot by that title.
- T2's question of whether the step-5 mint's follow-up round matters in practice (it is the only
  write the deferred sweep makes).

## Fix options (none written; trade-offs only)

| # | Option | Effect | Trade-off |
|---|---|---|---|
| A | **Root-seq pre-check** in `collectRoots`' tombstone arms: skip a root whose own `sync_row_seq > horizon` unless a live intent names it | Identical data outcomes (Q3); E-4's ~1,390 expansions become ~1,390 PK probes per round | Collection scans stay table-sized; the horizon-jump drain is untouched |
| B | **Fix the two per-family scans**: `container_block WHERE block_id` served by an index (a plain `block_id` index, or the query split into the two partial-index halves); the stranded-originals query made to drive from the ancestor set (or skipped when the family's blocks have no `derived_from` edge — one EXISTS on `idx_edge_source`) | Every purge road gets cheaper: deferrals, Delete Now, the ledger reconcile, the coming drain | A local-only index is not a §12 event (the `v1_34` precedent, `Migrations.swift:1093-1098`) but is a schema change in its own commit; plan pins needed |
| C | **Partial `deleted_at IS NOT NULL` indexes** on the four root tables (VR-45's own sketch) | Collection ∝ tombstones, not the library | Four local indexes; write cost on each tombstone |
| D | **Cadence**: sweep once per N rounds, hourly (the local road's cadence), or on a dirty flag; and/or run it after `isSyncing` drops | The "Syncing" row stops covering the sweep; quiet rounds pay nothing | Purges land later (invisible by the memo's own design); status semantics change (T2/face) |
| E | **Trim the janitor's calls** from 9 to 4 (drop the inner `reconcileLedger` in `sweep`, one preflight and one signer per round) | −5 HTTPS round trips per round, every device | Standalone `sweep()` callers (tests) lose the built-in reconcile; pins move |
| F | **Batch the drain**: when the horizon moves, several eligible families per `sync_purge_execute` | ~1,600 serial calls become a handful | Family atomicity on the server is per call today; needs Fable's read of §4b's "ONE transaction per family" |
| G | **Abandoned cursors**: a deliberate act to forget a known-dead device id (the pre-13x manual precedent), or a shorter drop-out | Unfreezes the horizon now | Author-level: the 60-day drop-out is her ruling; a server act runs only at her word |
| H | **Pruning candidates**: count only savepoints not already named by an intent, so the window advances | Pruning reaches the whole library | Changes which takes are considered first; no cost change |

**Status: COMPLETE** (T1, 2026-11-28).
