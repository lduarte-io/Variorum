# VX-1110 — M1: time the sweep at her library's shape (headless)

**STATUS: COMPLETE (2026-11-28 04:10 UTC).** Ran, all DEBUG, all `nice -n 10` beside other
sessions' builds and test runs: run 1 in-memory at 1,391 roots · run 2 on-disk encrypted at 1,391
(with the statement breakdown and the stale diagnosis) · run 3 in-memory scaling 696 / 1,391 /
2,782 · run 4 on-disk encrypted scaling 696 / 1,391 / 2,782 · run 5 page reads per call
(on-disk, fresh). **SKIPPED: the release-mode run**, at the orchestrator's word (the cause was
settled and the worktree was needed for the implementer): `swift build -c release --build-tests`
refuses the suite's `@testable import` (`unable to resolve Swift module dependency to a
compatible module: 'VariorumCore'`); the retry with `-Xswiftc -enable-testing` was stopped at
95/160 steps (no release build exists). No swift process of this probe is left running.

Probe file: `Tests/VariorumCoreTests/VX1110SweepCostProbe.swift` — left in the tree, uncommitted,
compiling (last debug build green), gated on `VX1110_PROBE=1` so a whole-suite run skips it; the
implementer may adopt it as the before/after measure. Its tests and what one run costs here
(debug, on this loaded machine; the seed dominates):

| Filter | Store | What it does | Seed | Whole test |
|---|---|---|---|---|
| `VX1110SweepCostProbe/inMemoryAtHerShape` | in-memory | 1,391 roots, 3 × (sweep, ledger, collect, root replay, pruning, arms) + breakdown | SQL 20.6 s + ops 3.8 s | 137 s |
| `VX1110SweepCostProbe/onDiskEncryptedAtHerShape` | on-disk encrypted | the same | SQL 116–222 s + ops 5 s | 624 s |
| `VX1110SweepCostProbe/inMemoryScaling` | in-memory | one store grown 696 → 1,391 → 2,782, 3 runs each | SQL 53.4 s + ops ~7–10 s a step | 493 s |
| `VX1110SweepCostProbe/onDiskEncryptedScaling` | on-disk encrypted | the same | SQL 137.6 s + ops ~5 s a step | 3,261 s |
| `VX1110SweepCostProbe/onDiskEncryptedPageReads` | on-disk encrypted | fresh 1,391-root store, the breakdown 3 × with cache-miss counts, no sweep | SQL 116.1 s + ops 4.6 s | 136 s |

Command: `VX1110_PROBE=1 nice -n 10 swift test --filter "VX1110SweepCostProbe/<test>"`. The
scratch logs of every run sit in the session's scratchpad, outside the repo.

## Summary (the numbers that answer H1)

**H1 is CONFIRMED.** One `PurgeJanitor.sweep()` over E-4's 1,391 deferred roots, nothing purging:

| Store | Sweep at 1,391 roots (three timings) | 696 | 2,782 |
|---|---|---|---|
| on-disk encrypted (the app's stack), calm runs | 51.2 · 51.5 · 72.7 s (fresh) / 50.5 s (grown) | 25.1–28.1 s | 95.4–110.8 s |
| on-disk encrypted, outlier runs (same store, machine-bound) | 417.4 · 521.2 s | — | 770.0 s |
| in-memory | 15.0 · 30.5 · 16.0 s / 17.1 · 16.1 · 16.3 s | 13.9–17.6 s (machine still loaded) | 32.0–42.8 s |

- `collectRoots` alone: 11–17 ms in-memory, 43–95 ms on disk (calm). `reconcileLedger()` with an
  empty page: 0.2–0.7 ms local. Counts at 1,391: **1,391 collected, 1,389 deferred, 2 stale,
  0 purged** (the 2 stale are a side finding below). Linear in the deferred roots.
- Per root (on disk, calm): block ≈ 26 ms, container ≈ 95–120 ms, reading ≈ 1.4 ms, take ≈
  0.2 ms. Nearly all of it is `PurgeFamily.expand`, and nearly all of THAT is two statements that
  read whole tables: `container_block WHERE block_id = ?` (a SCAN — both by-block indexes are
  partial; 1,590 pages per call) and `joinStrandedOriginals`' ancestor CTE (a SCAN of `block`;
  1,695 page misses + 66,850 hits per call). ≈ 6.4 M page reads (≈ 26 GB decrypted) per sweep.
- The cost grows with BOTH the backlog (linear in roots) and the library (pages of
  `container_block` and `block`).

## How the store is seeded (the same for every run; only the backlog size varies)

- **By the operations layer:** the 64 readings (`createReading`), and EVERY tombstone, each
  through the real delete door on its own stamp (`deleteContainer`, `deleteReading`,
  `deleteBlock`, `deleteVariant`, the `date` dependency set to the stamp), so the cascade
  triggers and the ops' own row work (the `last_container_id` stamp, the cascades to takes,
  placements, edges, comments, memberships, tags) are exactly what the app writes. At scale 1:
  2,490 delete ops.
- **By direct SQL, one write transaction, `defer_foreign_keys` on, FKs enforced, every trigger
  live (outbox capture, search index):** the live library — 1,300 notes (`container`), 27,000
  blocks (26,000 placed + 1,000 released merge sources, live and unplaced, their placements
  tombstoned 2026-09-15), 39,000 takes (5/9 of blocks one take, 4/9 two), 35,580 savepoints (150
  takes carry 30 quiet ones each, all inside the 90-day window so nothing is prunable; the rest
  at most one each, 70 % quiet), 2,453 `derived_from` edges (500 merges × 2 sources + 1,453
  divide edges between neighbours), 2,600 post tags over 30 tags, 1,600 book memberships, 500
  block comments. Text: ~250–330 characters of prose per take and per savepoint.
- **The backlog (scale 1 = E-4 exactly):** 172 notes tombstoned 2026-10-08 … 10-13 (8 blocks
  each), 8 readings (2026-10-10), 1,192 lone blocks from live notes (2026-10-08 … 10-14), 19 lone
  takes on live two-take blocks (2026-10-12) — all older than the 30-day cutoff
  (2026-10-29T12:00Z, the probe's clock being 2026-11-28T12:00Z). The young pool, never
  collected: 192 notes (6 blocks each), 8 readings, 899 lone blocks, all tombstoned 2026-10-31 …
  11-18. Totals at scale 1 fit E-4's tombstone counts: container 364, reading 16, block 4,619
  (E-4: 364 / 16 / 4,619); takes 6,690 tombstoned (E-4: 4,949 — the probe's two-take ratio puts
  more takes under each dead block).
- **Sync bookkeeping, by SQL after the deletes:** every row of every synced table gets a
  `sync_row_seq` entry — a tombstoned row ABOVE the horizon (124,790 … 404,661), any other row
  at or below it (1 … 124,789); `last_server_seq` = 404,662 (the account head, E-2);
  `last_purge_seq` = 383,080 (the ledger's newest, E-5); then `DELETE FROM sync_outbox` — the
  device is quiescent, so no family is deferred for an outbox-pending member. 137,130
  `sync_row_seq` rows (her mirror: 147,451 rows).
- **The fake transport** (in the probe file): answers `schemaVersion` with the lockstep marker,
  `sync_horizon` with 124,789 (E-2's horizon), `sync_purge_ledger` with an empty page (floor 0),
  `sync_challenge` with fresh nonces; counts every call; verifies nothing. The key provider is the
  suite's `FixedSyncKeyProvider`.
- No purge intents are seeded (E-5's four are left out so the root count is exactly E-4's 1,391).

## Results

### Run 1 — in-memory store (`AppDatabase.inMemory()`, a `DatabaseQueue`), DEBUG, 1,391 roots

Machine: `nice -n 10`; another session's `xcodebuild test-without-building` (the vm-260 whole-Mac
test run) live throughout; 1-minute load average 6.77 at start, 11.10 at end. Seed: SQL 20.6 s,
2,490 delete ops 3.8 s.

| Measure | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| Whole `sweep()` | 14,981.8 ms | 30,511.2 ms | 15,965.9 ms |
| `reconcileLedger()` alone (empty page) | 0.2 ms | 0.4 ms | 0.3 ms |
| `collectRoots` alone | 11.7 ms | 16.3 ms | 12.8 ms |
| Step 4 replayed root by root (expand + verdict, one read each) | 15,753.3 ms | 18,227.2 ms | 16,558.3 ms |
| — block roots (1,192): per root | 9.986 ms | 9.493 ms | 10.396 ms |
| — container roots (172): per root | 21.644 ms | 39.448 ms | 23.527 ms |
| — reading roots (8): per root | 1.307 ms | 1.787 ms | 1.376 ms |
| — take roots (19): per root | 0.190 ms | 0.142 ms | 0.148 ms |
| `prunableSavepoints` (step 5's read) | 137.8 ms | 120.5 ms | 119.3 ms |

- Roots collected 1,391 (container 172, reading 8, block 1,192, variant 19), exactly E-4's.
  Verdicts: **1,389 `.deferred`, 2 `.stale`, 0 purged** (see "The two stale families" below).
  The sweep's own report: `familiesDeferred` 1,389, `familiesPurged` 0, `pruneIntentsMinted` 0.
  After three sweeps: outbox 0, every block still present, no purge intent.
- The cost is the EXPANSION, not the verdict: block roots spend 11.4 s of 11.9 s in
  `PurgeFamily.expand` for families averaging 5.1 rows (max 34); container roots 3.3 s of 3.7 s
  (families averaging 44.7 rows, max 82). The verdict's per-row reads cost ~0.08 ms a row.
- Server calls per sweep (the fake's counts): `schemaVersion` 2, `sync_challenge` 2,
  `sync_horizon` 1, `sync_purge_ledger` 1; `sync_purge_execute` 0.
- The collection arms are cheap (block arm 4–5 ms, variant arm 7.5–9.6 ms) — plans: the
  container/reading/block/variant arms SCAN their table in primary-key order (no `deleted_at`
  index), the block arm's correlated subquery seeks `idx_cblock_dead_block`.
- Run 2's sweep (30.5 s) coincided with the load average climbing toward 11 (the other session's
  test run); runs 1 and 3 agree at ~15–16 s.

### Run 2 — on-disk ENCRYPTED store (`AppDatabase.onDisk(url:key: StoreKey.mint())`, the app's own `DatabasePool` + SQLCipher raw-key configuration), DEBUG, 1,391 roots

Machine: `nice -n 10`; the vm-260 `xcodebuild test-without-building` live throughout AND two
`xcodebuild -scheme` builds started during it; 1-minute load average **16.75 at start, 36.4
mid-run, 84.65 at the end** — these numbers are inflated by the machine, and by how much is not
known; the scans' share (below) is the robust part. Store file after the seed and a
`wal_checkpoint(TRUNCATE)`: 152 MB (WAL 0). Seed: SQL 222.5 s, 2,490 delete ops 5.0 s.

| Measure | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| Whole `sweep()` | 51,179.2 ms | 51,521.9 ms | 72,702.1 ms |
| `reconcileLedger()` alone (empty page) | 0.3 ms | 0.6 ms | 0.5 ms |
| `collectRoots` alone | 47.6 ms | 54.7 ms | 64.6 ms |
| Step 4 replayed root by root | 52,864.5 ms | 74,862.1 ms | 86,431.8 ms |
| — block roots (1,192): per root | 26.818 ms | 41.944 ms | 40.804 ms |
| — container roots (172): per root | 120.352 ms | 114.931 ms | 184.526 ms |
| — reading roots (8): per root | 1.371 ms | 1.807 ms | 4.284 ms |
| — take roots (19): per root | 0.179 ms | 0.468 ms | 0.270 ms |
| `prunableSavepoints` | 165.4 ms | 410.6 ms | 406.1 ms |

Roots 1,391 collected (172 / 8 / 1,192 / 19); **1,389 deferred, 2 stale, 0 purged**; after
three sweeps the outbox is empty, every row stands, no intent was minted.

### WHERE THE TIME GOES — two full-table scans per family (measured, plans printed)

Each of `PurgeFamily.expand`'s statements timed alone over the first 200 block roots and all 172
container roots (on-disk encrypted, run 1; SQL copied verbatim from
`Sources/VariorumCore/Sync/PurgeFamily.swift`):

| Statement (`PurgeFamily.swift`) | Per call | Plan |
|---|---|---|
| `SELECT id FROM container_block WHERE block_id = ?` (`expandBlock`, :164) | **9.524 ms** | **`SCAN container_block`** |
| `joinStrandedOriginals`' ancestor CTE (:205–224), one-block family | **16.177 ms** | anc built by index seeks, then **`SCAN b USING INDEX sqlite_autoindex_block_1`** (the whole `block` table) with an automatic covering index on `anc` |
| every other `expandBlock` statement (variant, commit_point, edge either side, block_tag, block_comment, canvas_layout, lens_choice) | 0.015–0.034 ms | index seeks |
| every `expandContainer` statement (lens, canvas_layout, reference, post_tag, reading_post, container_block by container, member blocks) | 0.015–0.074 ms | index seeks (`canvas_layout by container` reads `SCAN canvas_layout`, empty here) |
| the verdict's per-row reads (`sync_row_seq`, outbox) | 0.016–0.021 ms | primary-key seeks |

- **`container_block WHERE block_id = ?` cannot use an index.** Both by-block indexes on
  `container_block` are PARTIAL — `uq_cblock_ownership` (`WHERE deleted_at IS NULL`) and
  `idx_cblock_dead_block` (`WHERE deleted_at IS NOT NULL`, `Persistence/Migrations.swift:1110`)
  — and this statement names neither condition, so SQLite scans the table (27,000 rows here). It
  runs once per block in every family: once per block root, once per member block of a container
  root (8 here), once per stranded original.
- **The ancestor CTE scans `block`.** The planner drives the outer join from `block` (27,000
  rows) and probes `anc` through an automatic index, instead of driving from the handful of
  ancestors. It runs at least once per family (the fixpoint loop re-runs it when an original
  joins).
- Together they account for the measured per-root costs: a block root ≈ 9.5 + 16.2 ≈ 26 ms
  (measured 26.8 ms in run 1); a container root ≈ 8 × 9.5 + 16.2 + the rest ≈ 95 ms plus its
  stranded originals (measured 120 ms). Both scans grow with the LIBRARY (rows in
  `container_block`, rows in `block`), so a sweep costs (deferred roots) × (library size) — a P1
  violation on every round (OverallModel §5).
- `collectRoots` itself is cheap (47–65 ms on disk; the four arms scan their tables in
  primary-key order, the block arm's subquery seeks `idx_cblock_dead_block`).
  `reconcileLedger` with an empty page is under 1 ms (local), plus its two server calls.

### Run 3 — SCALING, in-memory, DEBUG: one store, the old backlog grown 696 → 1,391 → 2,782 roots

One seeded store (SQL 53.4 s, the young pool's 1,099 delete ops), then the old backlog grown in
place by the same delete ops (the candidates are prefix-selected and stamped by index, so each
step holds exactly the tombstones a fresh seed at that scale would), the sync bookkeeping re-laid
after each step. Machine: `nice -n 10`; the vm-260 `xcodebuild test-without-building` still live;
1-minute load 14.10 at start (the 5-minute average 30.0, coming down from the spike in run 2),
8.73 at the end.

| Roots (container / reading / block / take) | Sweep run 1 | run 2 | run 3 | Block root, per root (r1 / r2 / r3) | Container root, per root (r1 / r2 / r3) |
|---|---|---|---|---|---|
| 696 (86 / 4 / 596 / 10) | 17,604.6 ms | 17,003.3 ms | 13,932.2 ms | 22.680 / 18.157 / 12.019 ms | 65.759 / 60.398 / 34.766 ms |
| 1,391 (172 / 8 / 1,192 / 19) | 17,140.2 ms | 16,064.1 ms | 16,329.3 ms | 10.918 / 10.280 / 10.645 ms | 39.179 / 25.747 / 23.931 ms |
| 2,782 (344 / 16 / 2,384 / 38) | 42,756.5 ms | 31,991.5 ms | 33,097.2 ms | 10.677 / 10.504 / 9.648 ms | 45.423 / 26.505 / 24.797 ms |

- Verdicts: 696 → 696 deferred, 0 stale; 1,391 → 1,389 deferred, 2 stale; 2,782 → 2,778
  deferred, 4 stale. 0 purged at every step; outbox 0 after every step; `collectRoots` 11–44 ms;
  `reconcileLedger` 0.2–0.4 ms; `prunableSavepoints` 126–432 ms, 0 prunable.
- **The per-root cost does not move with the backlog** (≈10.5 ms a block root, ≈25 ms a container
  root at 1,391 and 2,782), so the sweep is LINEAR in the deferred roots: 1,391 → ~16 s, 2,782 →
  ~32–33 s. The 696-root step ran on a still-loaded machine (its per-root costs are 1.2–2× the
  others', and its sweep did not halve); its statement breakdown shows the load: the same
  `container_block` scan over the same 27,000 rows cost 3.89 ms a call at the 696 step, 2.07 ms
  at 1,391 and 1.09 ms at 2,782 — the table never changed size, only the machine did.
- The two scans, in-memory, at the quietest step (2,782): `container_block WHERE block_id` 1.09 ms
  a call, the ancestor CTE 6.72 ms a call (at 1,391: 2.07 and 9.45 ms, summing to the measured
  10.9 ms per block root).

### Run 4 — SCALING, on-disk ENCRYPTED, DEBUG: one store, 696 → 1,391 → 2,782 roots

One seeded store (SQL 137.6 s; 151 MB after each step's `wal_checkpoint(TRUNCATE)`), grown in
place as in run 3. 03:05:30 – 04:00:00 UTC, 3,261 s in all. Machine: `nice -n 10`; 1-minute load
12.58 at start, 4.3 – 16 through the run, 6.00 at the end; beside us at various times: the
vm-260 `xcodebuild test-without-building`, two `xcodebuild -scheme` builds, another session's
`xcodebuild test -scheme Variorum` (from ~03:28), another worktree's `swift test --filter
HighCountryTests` using ~10 of the 12 cores (~03:50), and other sessions' niced swift-frontend
compiles. The Pro: 12 cores, 18 GB, swap 2.68 GB of 4 GB in use (encrypted), 20.7 M swap-ins
since boot. (The `pgrep -fl xcodebuild` lines also counted this probe's own launcher shell,
whose command line contains the word; the real ones are named above.)

| Roots | Sweep run 1 | run 2 | run 3 | Block root per root (r1 / r2 / r3) | Container root per root (r1 / r2 / r3) |
|---|---|---|---|---|---|
| 696 | 28,137.2 ms | 26,316.8 ms | 25,053.3 ms | 35.933 / 26.948 / 26.498 ms | 134.115 / 104.001 / 99.008 ms |
| 1,391 | **521,217.3 ms** | **417,435.2 ms** | 50,484.6 ms | **310.589** / 25.376 / 27.728 ms | **474.638** / **243.454** / 98.370 ms |
| 2,782 | **770,022.4 ms** | 110,762.0 ms | 95,447.3 ms | 31.227 / 25.221 / 27.061 ms | 198.456 / 93.215 / 93.361 ms |

- Verdicts as in run 3 (696 / 1,389 + 2 stale / 2,778 + 4 stale deferred; 0 purged; outbox 0
  after each step). `collectRoots` 43–569 ms (54–95 ms when the machine was calm);
  `reconcileLedger` 0.2–7.9 ms; `prunableSavepoints` 155–606 ms, 0 prunable.
- **The calm runs scale linearly**: ~25–28 s at 696, ~50 s at 1,391 (run 3, matching run 2's
  fresh store: 51.2 / 51.5 s), ~95–111 s at 2,782 — ≈ 26 ms a block root and ≈ 95 ms a
  container root, whatever the backlog.
- **The bold cells are 8–15× outliers in the SAME store** — x1 run 2's sweep took 417 s while the
  root replay that followed it ran at the calm 25 ms a block root; run 3 was calm again. In the
  slow pass the ancestor CTE cost 288.8 ms a call while the `container_block` scan beside it held
  at 10.9 ms, so it is not plain CPU starvation of the niced process: something made the CTE's
  page reads expensive for minutes at a time (the working set it walks — the `block` table, its
  primary-key index and `uq_cblock_ownership` — is far larger than the 2 MB SQLCipher page cache,
  so every call re-reads and re-decrypts it from the OS file cache; under the machine's swap
  pressure those reads may have gone to disk). The page-read counts (run 5) measure the first
  half of that; the swap half is INFERRED.

### Run 5 — page reads per call, a FRESH on-disk encrypted store at her shape, DEBUG

`onDiskEncryptedPageReads`: seeded fresh at 1,391 roots (SQL 116.1 s), no sweeps, the statement
breakdown three times with `SQLITE_DBSTATUS_CACHE_MISS` / `_HIT` counted on the reading
connection. 04:02:20 – 04:04:45 UTC; load average 46.71 at launch (other sessions' compiles),
12–13 during the passes. Store: `page_size` 4096, `cache_size` −2000 (2,000 KiB ≈ 500 pages — the
app's configuration sets none, `Persistence/AppDatabase.swift:100–131`), `page_count` 38,943
(152 MB), `freelist_count` 5,080.

| Statement | Pass 1 | Pass 2 | Pass 3 | Cache misses / call | Cache hits / call |
|---|---|---|---|---|---|
| `container_block WHERE block_id = ?` | 8.844 ms | 8.902 ms | 8.886 ms | **1,590** | 1 |
| ancestor CTE (one-block family) | 15.348 ms | 15.418 ms | 15.386 ms | **1,695** | **66,850** |
| `variant WHERE block_id = ?` (for scale) | 0.023 ms | 0.023 ms | 0.023 ms | 1 | 5 |
| verdict's `sync_row_seq` seek (for scale) | 0.019 ms | 0.020 ms | 0.020 ms | 0 | 6 |
| container `member blocks` (for scale) | 0.067 ms | 0.069 ms | 0.069 ms | 1 | 32 |

- **Each `container_block` scan reads the WHOLE table off the page cache: 1,590 pages ≈ 6.2 MB
  decrypted per call.** Each ancestor CTE misses 1,695 pages (the `block` table's walk) and makes
  66,850 page hits (a B-tree descent per block row). Identical across the three passes: this is
  the statements' steady state, not a cold cache.
- So one block-root family re-reads ≈ 3,300 pages (≈ 13 MB) and one container-root family
  (8 member blocks) ≈ 8 × 1,590 + 1,695 ≈ 14,400 pages (≈ 56 MB). One sweep at 1,391 roots ≈
  1,192 × 3,300 + 172 × 14,400 ≈ **6.4 million page reads ≈ 26 GB decrypted from the OS file
  cache, every round** (INFERRED by multiplication from the measured per-call counts). The page
  cache is ~500 pages, so none of it survives from one family to the next.
- This is why the cost rides the whole store's size (pages of `container_block` and `block`),
  why it is sensitive to the OS file cache (a store evicted under memory pressure turns those
  reads into disk reads — the run-4 outliers' INFERRED cause), and why it cannot be seen in a
  small test store.

## The two stale families (a side finding — TRACED through the verdict; the consequence INFERRED)

Both `.stale` families hold a **stranded original carrying a live block comment**. Diagnosis
printed by the probe (ids are the probe's own synthetic ids):

- a container root: family of 59 rows, two stranded originals, live rows of tombstoned kinds =
  the two originals and their three takes (exempt) **plus one `block_comment` on an original**;
- a block root (a merged block deleted alone): family of 16 rows, the same shape.

The mechanism (read in `Sources/VariorumCore/Sync/PurgeJanitor.swift`): `familyVerdict` returns
`.stale` for any LIVE row of a tombstoned kind (:500–503); `block_comment` is in that set
(:480–487, VX-179); the stranded-original exemption `isStrandedOriginSubtreeRow` (:528–543)
exempts only the original's `block` and `variant` rows, so the original's live comment (which
`expandBlock` pulls in, `PurgeFamily.swift:172`) is not exempt. The sweep then calls
`completeStaleIntents` (a write transaction that finds no intent) and counts nothing.
INFERRED consequence: such a family never purges, even after the horizon moves, and is
re-collected and re-expanded by every sweep for as long as the original lives. In her library
this needs a merge (or divide-W) whose source carried a comment, then the merged block (or its
note) deleted: plausible, not measured on her store.

**PROD FACT WANTED (1):** on her mirror (ids and stamps only — `block_comment.text` is sealed,
`block_id`/`deleted_at` are plain), how many LIVE `block_comment` rows sit on a live block that
has no live `container_block` row and that is the `target_block_id` of a `derived_from` edge
whose `source_block_id` is a block tombstoned more than 30 days ago? Non-zero means E-4's backlog
holds families that read `.stale` forever.
