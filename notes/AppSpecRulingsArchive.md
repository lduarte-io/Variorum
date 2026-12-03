# AppSpec Rulings Archive — `notes/AppSpec.md` as it stood before the 2026-09-26 split

**Status: CANON, not context-loaded — every ruling, quote, supersession and finding recorded below binds exactly as it did in `AppSpec.md`.** Two editions live here: the pre-2026-09-26-split file (this part) and, appended at its end, the 2026-10-18 edition — §7, §9, §12 and §14 (and, after them, OverallModel.md and CoreDescription.md) as they stood before the VX-419 provenance pass. On 2026-09-26 the author ruled the context trim and the AppSpec split (the standing-fixes entry 17v): `AppSpec.md` keeps the CONTRACT — schema, operations, invariants, the current surface list — and this file keeps the NARRATIVE that had accreted inline (the dated rulings, her verbatim words, ladder findings, supersession histories). Where the live spec says *"ruling R-x — archive §9"*, the full passage is here, under the same section number and operation/table name, in the file's original order. This is the pre-split file, byte-verbatim from commit `ce6d791b`. It is a frozen snapshot: rulings made AFTER 2026-09-26 live in their phase plan files, which the live spec points at (the closeout rule: a delta lands as a contract line plus a pointer, never a paragraph of history).

---

# Variorum — App Spec

**Status:** the single source of design truth for this project. Evolved from `notes/source/SPEC.md` (which it supersedes); deltas from that document are listed in §14 so nothing changed silently.
**Stack (settled):** SQLite (GRDB 7, encrypted at rest via SQLCipher since Phase 13p) as canonical local store, rows-as-truth · Swift · TextKit 2 `NSTextView` editor core · SwiftUI chrome (Observation + swift-dependencies, no TCA) · SPM core package + thin Xcode app target · macOS-first → iOS journal capture early → full iOS → (eventually) web. Sync is a **hand-rolled row-sync protocol over Supabase/Postgres, fully designed now** in `notes/SyncSpec.md` (authoritative for everything sync) and built at its phase — early, not commercial-phase, so the author can journal from her phone.
**How to read this:** the vision is `CoreDescription.md`; the mental model and invariants are `OverallModel.md` (this doc assumes you've internalized both). Sections 1–5 here are the concrete architecture; 6–12 are schema, operations, queries, views, sync; 13 is build order (detail lives in `DetailedPlanForPhases.md`); 14 records resolutions and deltas (the full dated delta record lives in `notes/AppSpecDeltaArchive.md` — canon, moved verbatim 2026-08-01; §14 keeps only the most recent phase's); 15 is the risk register (standing risks + their reasoning); 16 is what's still genuinely open.

---

## 1. Development context (machines, toolchain)

- **One machine (dev = acceptance): the author's M3 Mac on macOS Tahoe 26.x, Xcode 26.** The Intel Air era ended 2026-07-06 — the transition planned for "before Phase 6" was executed early, when the repo moved to the M3. The former dev/acceptance split is gone; the Air is not coming back.
- Editor milestones still re-verify against the **current Tahoe point release** after each macOS update — TextKit 2 behavior is version- and SDK-gated and regresses between point releases (see `notes/TEXTKIT2_NOTES.md`).
- **Toolchain:** Xcode 26 (macOS 26 SDK), `swift-tools-version: 6.2`. Fast inner loop: logic, storage, operations, `swift test` from CLI.
- **Deployment targets: macOS 26 (Tahoe) / iOS 26** — author decision 2026-07-06: no older-OS support. Build SDK and runtime match, so SDK-gated behaviors (e.g. the `.layoutManager` TK2→TK1 downgrade) are always what a shipping build sees, and Tahoe-only APIs need no availability gating.
- **Testing:** Swift Testing (`import Testing`) for all new tests.

## 2. Code architecture

- **`VariorumCore` Swift package** — everything below the UI: `Models` (value types + GRDB records), `Persistence` (database stack, migrations, reader/writer pool), `Domain` (pure rule functions — invariant enforcement, churn math, segmentation, boundary snapping), `Operations` (the transactional operations API, §9), `Queries` (read-side traversals + observations). Built and tested via `swift build` / `swift test`, no Xcode project needed.
- **App target (arrives in the editor phase)** — thin Xcode app wrapping the package: `App/` (entry, root composition), `Features/` (one folder per feature module: Editor, Library, BookView, Timeline, …), `Core/Views` (shared SwiftUI pieces).
- **Pattern:** SwiftUI + `@Observable` view models + [swift-dependencies](https://github.com/pointfreeco/swift-dependencies) for injection (`@Dependency(\.database)`, `\.date`, `\.uuid`). View models hold projections and send operations; they contain no business rules. Domain rules are pure functions. All persistence and side effects live in injected dependencies. The editor core is AppKit (`NSTextView` via `NSViewRepresentable`), owned by the Editor feature.
- **One feature = one module.** Cross-feature interaction routes through parent composition, never feature-to-feature calls.

## 3. Architectural decisions (settled — the "why nots" live in OverallModel §8)

- SQLite rows-as-truth via GRDB 7; code-first migrations, transparent in diffs.
- Operations-as-API: every mutation flows through a defined transactional operation — never ad-hoc row edits.
- History native to the domain (commits, fans, edges — append-only); optional audit log later is derived, never truth.
- Row-based sync engine for the commercial future; designed-for now (§11), built later.
- Web someday via WASM SQLite, same schema/SQL.

## 4. Performance architecture (hard constraint)

> **P1: Cost is proportional to what's on screen and what's being edited — never to the total size of the document or the corpus.**

Three layers enforce it:

- **Storage — tiny writes, indexed reads, never the blob.** An edit writes one small `variant` row; autosave cost is fixed regardless of post length. Reading a post is one indexed query. Rendering a book pages by post. WAL + connection pool; all DB I/O off the main thread (P2).
- **Editing — TextKit 2, viewport layout, one focused unit live.** AppKit `NSTextView` on TextKit 2 (never SwiftUI `TextEditor`), chosen for viewport-based lazy layout. Block IDs ride block ranges as custom text attributes so edits stay scoped. Keystroke cost bounded by the visible region.
- **Rendering — virtualize long views; read cheap, edit only the focused unit (P3).** Long views render only near-viewport posts. Content you're only reading is never a live editor: unfocused blocks render as lightweight read-only text; only the focused block/post upgrades to a real `NSTextView`. This is the same architecture as the "calm default, one block blooms" UX.
- **Escape hatch (door stays open, don't build):** at 100k+ words in one post, virtualize *within* a post — recycled block list, live editor only around the cursor. The block decomposition makes this possible without re-architecting.

**Known risk:** TK2 viewport layout / height estimation / scroll-to-location is the least reliable part of the chosen stack. De-risk with a throwaway 50k-word scroll prototype run **on Tahoe** before committing book-scrub to live TK2 geometry (`notes/TEXTKIT2_NOTES.md` §2). Fallback: drive the scrubber off stored per-block length estimates, not live geometry; last resort is STTextView.

## 5. Invariants

Defined and explained in `OverallModel.md` §4–6: **I1–I9** (data), **P1–P3** (performance), **S1–S5** (sync). Every schema and operation decision below must be traceable to them. One addition formalized here:

- **I10 — A live block has at least one live variant.** Deleting/archiving a block's last active variant is not a variant operation — it is deleting the block. The operations layer enforces this (see `deleteVariant`, `archiveVariant`).

## 6. Conventions

- **PKs are UUID `TEXT`**, random (v4), minted via `@Dependency(\.uuid)`. (The original deterministic-UUIDv5 idea is dropped — it collides with tombstone-then-recreate; convergence is the sync layer's job. SyncSpec §9.)
- **Timestamps are ISO-8601 `TEXT`** (`created_at`, `updated_at`); `updated_at` feeds sync pull cursors.
- **Soft-delete via `deleted_at` tombstones** (S2). Domain "archive" (`variant.status='archived'`, `container.archived_at`, `block.archived_at`) is a separate concept (kept-but-out-of-view), distinct from a sync tombstone.
- **Uniqueness is scoped to live rows.** Every uniqueness rule is a **partial unique index `… WHERE deleted_at IS NULL`**, never a bare `UNIQUE` constraint. (A bare constraint makes tombstones block legitimate re-creation: e.g. a tombstoned `container_block` row would forever pin its block; a deleted tag path could never be re-created. Found while pressure-testing; applies to `container_block.block_id`, `reading_post`, `tag.path`, `edge`, `post_tag`, `block_tag`.)
- **`owner_id TEXT` (nullable) on top-level entities** (block, container, reading, tag) for future RLS (S4).
- **Ordering via fractional-index `TEXT` positions** (base-62 lexicographic keys with per-call jitter; pure Domain function `FractionalIndex.between`). O(1) inserts, unlimited depth, **no rebalance operation exists** — `REAL` midpoints were a sync bomb (identical offline midpoints; mass renumber conflicts). Sort key is always `(position, id)`. See SyncSpec §8.
- **Every synced table carries `sync_version INTEGER NOT NULL DEFAULT 0`** (the server CAS token; SyncSpec §3–4). Not repeated in each DDL block below.
- **Outbox-by-trigger:** AFTER INSERT/UPDATE triggers on every synced table enqueue into `sync_outbox` (dirty-row set, coalescing), suppressed during remote apply via the `_sync_applying` flag. Population by trigger, not by the operations layer, so cascade-produced rows are never missed. See SyncSpec §3.
- **Booleans are `INTEGER` 0/1.** **`PRAGMA foreign_keys = ON;` + WAL.**
- **FK cascades are expressed as triggers, not `ON DELETE CASCADE`** — the row-sync layer applies records out of order and can't honor cascade semantics. Local-only RESTRICT guards (e.g. `chosen_variant_id`) stay as constraints. The exact trigger set is enumerated + tested in the schema phase.
- **The table named `commit_point`** is the domain "commit" (avoids the SQL keyword).
- **Uniqueness violations across devices are repairable, not fatal:** every partial unique index has a deterministic apply-time repair rule (SyncSpec §7).

## 7. Schema (DDL)

> Creation order: `container` and `block` first (mutually circular FKs resolve at write time — SQLite checks FK targets at DML, not DDL), then `variant`, then the rest. Cascades shown as comments are triggers per §6.

### block — identity anchors
```sql
CREATE TABLE block (
  id                 TEXT PRIMARY KEY,
  owner_id           TEXT,
  default_variant_id TEXT,            -- representative variant absent pointer context; lifecycle in §9
  last_container_id  TEXT,            -- powers the per-post "deleted blocks" tray
  name               TEXT,            -- optional handle (v1_6, Phase 11a — §14's 2026-07-07 delta); CAS metadata
  presentation       TEXT,            -- callout frame (v1_9, Phase 13 — R16/R27): canonical JSON kind/color/emoji;
                                      -- color is a THEME-TOKEN NAME, never a literal (R1); takes share the frame;
                                      -- malformed JSON reads as a plain block; CAS metadata, no repair rule
  created_at         TEXT NOT NULL,
  updated_at         TEXT NOT NULL,
  archived_at        TEXT,            -- domain archive (kept, out of view)
  deleted_at         TEXT,            -- sync tombstone (S2)
  FOREIGN KEY (default_variant_id) REFERENCES variant(id) ON DELETE SET NULL,
  FOREIGN KEY (last_container_id)  REFERENCES container(id) ON DELETE SET NULL
);
CREATE INDEX idx_block_last_container ON block(last_container_id);  -- the tray's access path (ratified 2026-07-06)
```

### variant — the fan
```sql
CREATE TABLE variant (
  id                TEXT PRIMARY KEY,
  block_id          TEXT NOT NULL,
  parent_variant_id TEXT,             -- branch/history tree
  working_text      TEXT NOT NULL DEFAULT '',  -- THE mutable buffer; autosaved; conflict-as-variant target (S5)
  status            TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','archived')),
  locked            INTEGER NOT NULL DEFAULT 0,
  label             TEXT,
  fan_position      TEXT NOT NULL,             -- fractional-index key (§6)
  created_at        TEXT NOT NULL,
  updated_at        TEXT NOT NULL,
  deleted_at        TEXT,
  FOREIGN KEY (block_id)          REFERENCES block(id),     -- cascade via trigger
  FOREIGN KEY (parent_variant_id) REFERENCES variant(id) ON DELETE SET NULL
);
CREATE INDEX idx_variant_block  ON variant(block_id, status);
CREATE INDEX idx_variant_parent ON variant(parent_variant_id);
```
> `working_text` is the only mutable text in the system and the only field that can produce a sync conflict (S5).

### commit_point — append-only savepoints inside a variant
```sql
CREATE TABLE commit_point (
  id          TEXT PRIMARY KEY,
  variant_id  TEXT NOT NULL,
  text        TEXT NOT NULL,          -- immutable snapshot
  kind        TEXT NOT NULL DEFAULT 'manual' CHECK (kind IN ('manual','auto')),
  message     TEXT,
  created_at  TEXT NOT NULL,
  FOREIGN KEY (variant_id) REFERENCES variant(id)  -- cascade via trigger
);
CREATE INDEX idx_commit_variant ON commit_point(variant_id, created_at);
CREATE INDEX idx_commit_created ON commit_point(created_at);  -- 18h (2026-09-13): the day search's savepoint arm — the day's own savepoints are the driver (the ladder's BLOCKER); an index is not a §12 lockstep event, the marker stays 8
```
> Order by `created_at` (+ `id` as tiebreak), **not** a per-variant `seq` — a global seq collides when two devices commit offline. Restoring loads `text` into `working_text`; committing again inserts. Text is never overwritten (I5).

### edge — typed block-to-block relationships
```sql
CREATE TABLE edge (
  id              TEXT PRIMARY KEY,
  source_block_id TEXT NOT NULL,      -- derived_from: descendant; version_of: side A
  target_block_id TEXT NOT NULL,      -- derived_from: ancestor;   version_of: side B
  type            TEXT NOT NULL CHECK (type IN ('derived_from','version_of')),
  origin_op       TEXT,               -- 'divide'|'merge'|'extract'|'pool_copy'|'manual'|NULL
  created_at      TEXT NOT NULL,
  deleted_at      TEXT,
  FOREIGN KEY (source_block_id) REFERENCES block(id),
  FOREIGN KEY (target_block_id) REFERENCES block(id)
);
CREATE UNIQUE INDEX uq_edge_live ON edge(source_block_id, target_block_id, type) WHERE deleted_at IS NULL;
CREATE INDEX idx_edge_source ON edge(source_block_id, type);
CREATE INDEX idx_edge_target ON edge(target_block_id, type);
```
> `derived_from (source, target)` reads "source is derived from target" (target = ancestor). `version_of` is undirected — the operations layer stores it **canonically as `(min(id), max(id))`** so two devices creating the same relationship converge to one row (SyncSpec §7 treats a reversed pair as a duplicate). This one coarse table carries split/merge/extract/pool lineage **and** outline→draft mapping **and** "two versions of an article" links.

### container — posts and pools (unified for single-ownership enforcement)
```sql
CREATE TABLE container (
  id                     TEXT PRIMARY KEY,
  owner_id               TEXT,
  kind                   TEXT NOT NULL CHECK (kind IN ('post','pool')),
  title                  TEXT,
  profile                TEXT CHECK (profile IN ('journal','blog','book_chapter','generic','pool') OR profile IS NULL),
  entry_date             TEXT,        -- posts (esp. journals): ordering key
  locked                 INTEGER NOT NULL DEFAULT 0,   -- the post-level seal / "complete"
  locked_at              TEXT,
  floating_notes         TEXT,        -- free-floating per-post notes area
  segmentation_default   TEXT CHECK (segmentation_default IN ('one_block','paragraph','sentence') OR segmentation_default IS NULL),
  last_touched_at        TEXT,        -- any keystroke (sort: noisy)
  last_major_revision_at TEXT,        -- crossed churn threshold (sort: meaningful) — §10
  word_target            INTEGER,     -- per-POST words-based extent TARGET (v1_12, Phase 13b Stage 4 — author
                                      -- ruling S4-28.1; the twin of reading.word_target): display/progress only,
                                      -- NEVER an add- or type-time refusal. Plain metadata CAS, no uniqueness,
                                      -- no repair rule. Its own SyncSpec §12 lockstep event (marker 3 → 4).
  churn_accumulator      REAL NOT NULL DEFAULT 0,
  baseline_length        INTEGER NOT NULL DEFAULT 0,
  created_at             TEXT NOT NULL,
  updated_at             TEXT NOT NULL,
  archived_at            TEXT,
  deleted_at             TEXT
);
CREATE INDEX idx_container_kind       ON container(kind);
-- Stamp indexes are composite live-row (author decision 2026-07-06, Phase 4
-- ratification): the timeline's keyset sort key is (stamp, id) over live
-- rows, and the indexes match it exactly — precise row-value seeks, no
-- residual work on duplicate-stamp runs.
CREATE INDEX idx_container_entry_date ON container(entry_date, id) WHERE deleted_at IS NULL;
CREATE INDEX idx_container_major_rev  ON container(last_major_revision_at, id) WHERE deleted_at IS NULL;
CREATE INDEX idx_container_touched    ON container(last_touched_at, id) WHERE deleted_at IS NULL;
```
> Posts and pools share one table so one live-unique index on `container_block.block_id` enforces single ownership (I2) uniformly, and "scrap" and "finished prose" are one object type. Pool rows leave post-specific columns NULL.

### container_block — ordered pointers (ownership + chosen variant)
```sql
CREATE TABLE container_block (
  id                TEXT PRIMARY KEY,
  container_id      TEXT NOT NULL,
  block_id          TEXT NOT NULL,
  position          TEXT NOT NULL,             -- fractional-index key (§6)
  chosen_variant_id TEXT,             -- which variant renders here (I3); NULL **or tombstoned/archived** ⇒ fall back to block.default_variant_id (read-time rule; sync races can leave it dangling — SyncSpec §7 repairs it)
  created_at        TEXT NOT NULL,
  updated_at        TEXT NOT NULL,
  deleted_at        TEXT,
  FOREIGN KEY (container_id)      REFERENCES container(id),
  FOREIGN KEY (block_id)          REFERENCES block(id),
  FOREIGN KEY (chosen_variant_id) REFERENCES variant(id) ON DELETE RESTRICT
);
CREATE UNIQUE INDEX uq_cblock_ownership ON container_block(block_id) WHERE deleted_at IS NULL;  -- I2
CREATE INDEX idx_cblock_order ON container_block(container_id, position);
```
> Rendering a post = walk by `position`, resolve `chosen_variant_id` (falling back to the block's default), concatenate `working_text`. `RESTRICT` on chosen variant: a shown variant can't be deleted until the slot is re-pointed.

### reading — books / chapters / on-demand collections
```sql
CREATE TABLE reading (
  id              TEXT PRIMARY KEY,
  owner_id        TEXT,
  name            TEXT NOT NULL,
  kind            TEXT NOT NULL CHECK (kind IN ('curated','smart')),
  profile         TEXT,                        -- 'journal'|'book'|'collection'
  sort_field      TEXT NOT NULL DEFAULT 'manual'
                    CHECK (sort_field IN ('manual','entry_date','created_at','last_touched','last_major_revision')),
  sort_dir        TEXT NOT NULL DEFAULT 'asc' CHECK (sort_dir IN ('asc','desc')),
  grouping_tag_id TEXT,                        -- section the book by a hierarchical tag root;
                                               -- may dangle at a tombstoned tag under soft delete
                                               -- (SET NULL never fires) — read-time rule: treat as
                                               -- NULL/ungrouped (same class as the chosen-variant fallback)
  query_spec      TEXT,                        -- JSON predicate for smart readings
  max_posts       INTEGER,                     -- extent constraint (fixed-length journal)
  word_target     INTEGER,                     -- words-based extent TARGET (v1_11, Phase 13 — §14 item 10):
                                               -- display/progress only, NEVER an add-time refusal (word counts
                                               -- change with every edit; the boundary offers extend-or-start-new)
  locked          INTEGER NOT NULL DEFAULT 0,  -- declared "done"
  created_at      TEXT NOT NULL,
  updated_at      TEXT NOT NULL,
  deleted_at      TEXT,
  FOREIGN KEY (grouping_tag_id) REFERENCES tag(id) ON DELETE SET NULL
);
```

### reading_post — curated membership (a post may live in MANY readings)
```sql
CREATE TABLE reading_post (
  id          TEXT PRIMARY KEY,
  reading_id  TEXT NOT NULL,
  post_id     TEXT NOT NULL,                   -- container.id where kind='post'
  position    TEXT NOT NULL,                   -- fractional-index key (§6)
  section_id  TEXT REFERENCES reading_section(id),  -- which CHAPTER within the book (v1_10, Phase 13 — R28/R50);
                                               -- a DANGLING pointer reads as UNSECTIONED (the chosen-variant
                                               -- fallback class; deleting a chapter never rewrites memberships,
                                               -- and NO sync repair rides the pointer)
  created_at  TEXT NOT NULL,
  deleted_at  TEXT,
  FOREIGN KEY (reading_id) REFERENCES reading(id),
  FOREIGN KEY (post_id)    REFERENCES container(id)
);
CREATE UNIQUE INDEX uq_reading_post_live ON reading_post(reading_id, post_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_reading_post_order ON reading_post(reading_id, position);
CREATE INDEX idx_reading_post_post  ON reading_post(post_id);
```
> Deliberate asymmetry with `container_block`: blocks are singly-owned; **posts are non-exclusively pointed at** by readings — this is what makes on-demand books work. *(Ratified bend incoming — author, 2026-08-26 at the launch-strategy sitting, designed and built at Phase 13i: an OPT-IN per-book **Owned** relationship constrains membership for books that want it — her words, "notes will have to lose a little ground to let books be stronger." The non-exclusive DEFAULT and this asymmetry remain the norm; enforcement is operations-layer with an apply-time repair, never a schema containment. Design record: `notes/plans/phase-13i-smart-book-identity-brief.md`.)*

### reading_section — real chapters: ordered, reorderable groupings within a curated book (v1_10, Phase 13)
```sql
CREATE TABLE reading_section (
  id           TEXT PRIMARY KEY,
  reading_id   TEXT NOT NULL,
  name         TEXT NOT NULL,                  -- duplicate names legal (no natural key — no repair class)
  position     TEXT NOT NULL,                  -- fractional-index key (§6): chapters reorder like everything else
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT,
  FOREIGN KEY (reading_id) REFERENCES reading(id)  -- cascade via trigger (reading tombstone → its live sections, exact stamp)
);
CREATE INDEX idx_reading_section_order ON reading_section(reading_id, position);
```
> The Phase 13 books reversal made real (sittings 1/4 — R28/R50; the ratified supersession of "a chapter is effectively a tag section"): a chapter is an ordered metadata row a membership points at (`reading_post.section_id`), never a container of posts and never nested. **Curated readings only** — smart readings refuse sections (their sectioning story stays `grouping_tag_id`). `restoreSection` (§9) is the recovery door; assignments reattach for free because the dangle rule never rewrites pointers.

### tag — hierarchical, path-style
```sql
CREATE TABLE tag (
  id         TEXT PRIMARY KEY,
  owner_id   TEXT,
  parent_id  TEXT,
  name       TEXT NOT NULL,
  path       TEXT NOT NULL,                    -- materialized: 'life/goals/2024' — the ONE deliberate
                                               -- denormalization (parent names copied downward);
                                               -- renameTag rewrites the subtree's paths (§9)
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (parent_id) REFERENCES tag(id)
);
CREATE UNIQUE INDEX uq_tag_path_live ON tag(path) WHERE deleted_at IS NULL;
CREATE INDEX idx_tag_parent ON tag(parent_id);
```

### post_tag / block_tag — tag application (two tables, real FKs)
```sql
CREATE TABLE post_tag (
  id          TEXT PRIMARY KEY,
  tag_id      TEXT NOT NULL,
  post_id     TEXT NOT NULL,                   -- container.id (kind='post' enforced in operations)
  created_at  TEXT NOT NULL,
  deleted_at  TEXT,
  FOREIGN KEY (tag_id)  REFERENCES tag(id),
  FOREIGN KEY (post_id) REFERENCES container(id)
);
CREATE UNIQUE INDEX uq_post_tag_live ON post_tag(tag_id, post_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_post_tag_tag  ON post_tag(tag_id);
CREATE INDEX idx_post_tag_post ON post_tag(post_id);

CREATE TABLE block_tag (
  id          TEXT PRIMARY KEY,
  tag_id      TEXT NOT NULL,
  block_id    TEXT NOT NULL,
  created_at  TEXT NOT NULL,
  deleted_at  TEXT,
  FOREIGN KEY (tag_id)   REFERENCES tag(id),
  FOREIGN KEY (block_id) REFERENCES block(id)
);
CREATE UNIQUE INDEX uq_block_tag_live ON block_tag(tag_id, block_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_block_tag_tag   ON block_tag(tag_id);
CREATE INDEX idx_block_tag_block ON block_tag(block_id);
```
> **Delta from source SPEC** (which had one polymorphic `tagging` table): two tables restore real DB-enforced foreign keys and drop the app-enforced discriminator — DB-enforced integrity was a stated reason for choosing SQLite, so the model should collect on it. Post-level tags drive the main UI; block-level tags primarily serve the pool. "Everything tagged X" queries UNION the two tables — acceptable, and rare outside the pool.

### block_comment — working notes on a block (v1_8, Phase 13; author 2026-07-17: per-BLOCK, deliberately never per-take)
```sql
CREATE TABLE block_comment (
  id           TEXT PRIMARY KEY,
  owner_id     TEXT,
  block_id     TEXT NOT NULL,
  text         TEXT NOT NULL,
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT,
  FOREIGN KEY (block_id) REFERENCES block(id)  -- cascade via trigger (block tombstone → its live comments, exact stamp)
);
CREATE INDEX idx_block_comment_block ON block_comment(block_id);
```
> Multiple comments per block; NO uniqueness (no natural key ⇒ no SyncSpec §7 repair class). Comment `text` is **metadata under sync (server-version-wins CAS), deliberately not S5** — conflict-as-variant stays scoped to `variant.working_text`. Deleted comments are visible and resurrectable (`Queries.deletedBlockComments` + `restoreBlockComment`, §9 — "never skimpy", author 2026-07-17), and cascade victims revive with `restoreBlock`/`restoreContainer` via the exact-stamp rule. Travel across structural ops is the operations layer's (§9), never a trigger's.

### reference — external source material attached to a post (a viewing aid, NOT a knowledge base)
```sql
CREATE TABLE reference (
  id            TEXT PRIMARY KEY,
  owner_id      TEXT,
  container_id  TEXT NOT NULL,
  kind          TEXT NOT NULL CHECK (kind IN ('file','url')),
  name          TEXT,
  url           TEXT,               -- kind='url'
  file_bookmark BLOB,               -- kind='file': security-scoped bookmark — LOCAL-ONLY, excluded from sync payloads
  view_state    TEXT,               -- remembered page/scroll position (JSON)
  position      TEXT NOT NULL,      -- fractional-index key (§6)
  created_at    TEXT NOT NULL,
  updated_at    TEXT NOT NULL,
  deleted_at    TEXT,
  FOREIGN KEY (container_id) REFERENCES container(id)
);
CREATE INDEX idx_reference_container ON reference(container_id, position);
```
> Author-approved 2026-07-04 (resolves the "sources to the side" interpretation): per-post references rendered in a side panel — Quick Look previews generally, PDFKit for PDFs/books (page memory + **text selection dragged into the draft lands as a pool-drag-style copy**), URLs shown via a read-only `WKWebView` pane or opened externally. **Out of scope permanently:** EPUB rendering, annotation/highlight sync, citation management — that way lies the knowledge base this app refuses to be. The row syncs; `file_bookmark` does not (files are per-machine; re-link on another device if wanted).

### setting — global/document key-values
```sql
CREATE TABLE setting (key TEXT PRIMARY KEY, value TEXT NOT NULL);
-- seeds: ('default_segmentation','paragraph'), ('major_revision_threshold','0.8'), ('idle_commit_hours','2')
--   (`idle_commit_hours` seeded 24 until Phase 13j's savepoint-cadence ruling
--    J11 dropped the idle timer to 2 h as the BACKSTOP behind `closeAutoCommit`;
--    `seedV1Settings` seeds '2' and migration `v1_13_savepoint_backstop` moves
--    existing stores still at the old default. This comment said 24 until
--    17f/P46 corrected it — the shipped seed had not been 24 since August.)
--   ('receipt_style' is NOT seeded — like `theme_voice`/`fan_style` its default is
--    applied at READ time (`Queries.ThemeSettings`), and the default is QUIET: her
--    ruling R-Q5, 18i (2026-09-13). Enum-valued (toast · quiet · off), so the
--    column's PLAIN classification and its "enum semantics, no prose" promise are
--    untouched; upsert-only, not a §12 lockstep event — the marker stays 8.)
--   ('theme_palette' / 'theme_tint' / 'theme_accent_tint' are NOT seeded: like theme_voice their
--    defaults are applied at READ time (Queries.ThemeSettings) — no palette, no seeds. The palette is
--    enum-valued; the two tint values are a VALIDATED six-hex-digit token or the empty string (cleared),
--    structured and never prose, so the column's PLAIN classification and its "enum semantics, no prose"
--    promise are untouched. 18g, her R-Q6/R-Q13, 2026-09-14.)
```
> Default segmentation is a document/global setting decoupled from UI/mode; `container.segmentation_default` overrides per-post; `profile='journal'` seeds `one_block`. Settings are **synced** (they're document semantics — segmentation must match on iOS capture): they carry `sync_version` per §6, are upsert-only, and never tombstone. **E2EE constraint (14b closeout, ladder R1-9): `setting.value` is classified PLAIN and the disclosure list promises "enum semantics, no prose" — that promise is COLUMN-fenced, so no future setting key may carry user-authored prose in its value; a prose-valued setting is a design change that must re-open the column's classification, never a quiet addition.**
>
> **Segmentation trigger (author decision 2026-07-04, review item #11):** fresh-text segmentation is **type-time crystallization** — while typing brand-new text at the end of a post, each completed paragraph silently becomes a block as you type past it; the trailing paragraph still being typed is an *open tail*, not yet a block. Bulk entry (paste, import, pool-drop, mobile capture) segments on entry. Once a block exists, Enter inside it is pure content forever — I4 is never violated because crystallization only ever applies to text that has not yet become a block. The boundary-detection logic is a pure Domain function (Phase 2). **SUPERSEDED IN WRITE ON THE MAC (author ruling U-1, 2026-09-06, the use-report round's 18c): with the chip ON (`effectiveSegmentation != one_block`), the Return KEY makes a block wherever the caret is** — an empty block below at a block's end, a divide at the caret inside its text (single-take in place; fanned → the keep-on-top default), an empty block above at its start, and — **since her ruling R-13u4-2 (2026-09-20, the 13u4 sizing-and-rulings sitting; built at 13u4 UNIT E1), which SUPERSEDES U-1's “nothing in an empty block” arm** — **an empty block below in an EMPTY block too, the caret moving into it, so the key CHAINS indefinitely** (her words: *“on an empty block, you can't keep making new lines and spawning more empty blocks. Direct violation of ‘works how you'd expect a text editor to work’… You should be able to go down the list typing whatever you want in a series of empty blocks”*); the abandoned empty block STAYS as an empty paragraph, never auto-removed (U-19 (2)) — nothing vanishes, and now nothing is refused either. The decision is the pure `TypedReturn.act` (`Shared/EditorBrain`), consulted at the key and re-derived at the act; the key intercept sits at `EditorTextView.insertNewline(_:)` after the list door. Type-time crystallization is untouched and is still how a fresh note's paragraphs are born (a note with no blocks is all tail; a tail with text still crystallizes); what the key no longer does is OPEN the tail — the tail opens only from a newline arriving as text (paste, drop). ⇧⏎ (13d A15) is the newline that stays inside the block, so a blank line inside a paragraph is ⇧⏎ (U-19 (3)); the chip OFF returns the whole note to Return-as-content. I4 is untouched: a typed Return is now a structural gesture routed through the one structural door, never a content newline that later becomes structure. The phone's Return model is unchanged (the mobile catch-up's). Three unruled edges are QUESTIONS #92, PROVISIONAL.**

### local-only sync machinery (never synced; SyncSpec §3)
```sql
CREATE TABLE sync_outbox (
  table_name TEXT NOT NULL,
  row_id     TEXT NOT NULL,
  queued_at  TEXT NOT NULL,
  PRIMARY KEY (table_name, row_id)              -- dirty-row SET: coalesces keystroke-rate autosaves
);
CREATE TABLE sync_state (key TEXT PRIMARY KEY, value TEXT NOT NULL);
-- keys: 'last_server_seq', 'rekey_in_progress'
--   ('device_id' LEFT this table at pre-13x, 2026-09-07 — the device
--   identity rides the per-store sync custody record in the device
--   Keychain beside the library key (the pre-13x design §3.3, decision
--   13): a copy of the library file is writing, never a device; the
--   migration's leg 1 carried an existing row into custody and deleted it)
--   ('rekey_in_progress' — Phase 14c ladder R1-1: a persisted
--   rekey-in-progress marker, written before the CF-8 re-key's vault
--   write and cleared only when the whole road completes, so a crash
--   mid-re-key re-speaks the rerun road on relaunch and both engine
--   round halves refuse until it clears; local-only, never synced,
--   survives resyncReinitialize by construction)
CREATE TABLE _sync_applying (applying INTEGER NOT NULL);
-- apply-mode flag; permanent and normally empty (a temp table is invisible to
-- main-schema triggers — Phase 1 finding, SyncSpec §3); row exists only inside
-- an apply transaction
CREATE TABLE sync_row_seq (
  table_name TEXT NOT NULL,
  row_id     TEXT NOT NULL,
  server_seq INTEGER NOT NULL,
  PRIMARY KEY (table_name, row_id)
);
-- per-row server_seq bookkeeping (migration v1_3, ratified 2026-07-06):
-- written on push-accept and pull-apply; read by SyncSpec §7's seq-ranked
-- repairs; a row the server never accepted ranks as seq 0
```

## 8. Cardinality summary
```
reading ──< reading_post >── container(kind=post)      many-to-many, non-owning (on-demand books)
reading ──< reading_section                            chapters: ordered groupings within a curated book (Phase 13)
reading_post ──> reading_section (section_id)          membership points at its chapter; dangling ⇒ unsectioned
container(post|pool) ──< container_block >── block     ONE live container per block (owning)
block ──< variant                                      one block, many variants (the fan)
block ──< block_comment                                working notes on a block, never per-take (Phase 13)
variant ──< commit_point                               append-only savepoints
variant ──> variant (parent_variant_id)                history/branch tree
block ──< edge >── block                               derived_from (directed), version_of (undirected)
tag ──< post_tag >── container(kind=post)              many-to-many
tag ──< block_tag >── block                            many-to-many
tag ──> tag (parent_id)                                hierarchy
```

## 9. Operations as a transactional API (the hard core)

Every mutation is one of these; each is a single transaction through the operations layer — never ad-hoc row writes. Text-changing ops also update `container.last_touched_at` and churn (§10). **All structural ops touch:** divide-W, merge, and poolDragCopy stamp `last_touched_at` too (restructuring is working on the post — author decision 2026-07-06) but never churn — restructuring must not reshuffle the meaningful sort. Exact row-level state transitions (rows read/written, before/after) are specified per-operation in the schema/operations phase plans, with a test per transition.

- **newBlock(container, text, at)** — INSERT block; INSERT variant(working_text=text); set block.default_variant_id; INSERT container_block(chosen=variant, position at insertion point).
- **autosave(variant, text, charDelta)** — UPDATE working_text, updated_at; accumulate churn; threshold-cross ⇒ stamp major revision, reset, rebaseline (§10).
- **commit(variant, kind=manual, message?)** — INSERT commit_point(text=working_text). Counts as a major revision.
- **idleAutoCommit(post)** *(author-approved 2026-07-04)* — when a post with uncommitted buffer changes goes untouched for `idle_commit_hours` (setting, **default 2** — dropped from 24 by Phase 13j's savepoint-cadence ruling J11, where the idle timer became the backstop behind `closeAutoCommit`'s leaving-a-note savepoint; corrected here at 17f/P46): one commit_point per dirty variant, kind='auto', at most one per idle period, only if the text changed since that variant's last commit. Visually quiet, prunable. Insurance for "I rewrote it over weeks and never committed."
- **restoreCommit(variant, commit)** — UPDATE working_text = commit.text (old commits remain; I5). **Known behavior (review #9):** a commit may predate a structural op — after a single-variant divide or extract, A's old commits still hold the full pre-split text, so restoring one resurrects both halves into A's buffer while the successor block still sits next door. Coherent under "coarse, not forensic"; the editor should warn ("this commit predates a split of this block") — documented Phase 3 test, UI warning at the editor phase.
- **renameCommitPoint(commit, message?)** *(13u3, author ruling R-13u3-1 — savepoint names are EDITABLE after the fact)* — set/clear `commit_point.message`; nil clears; a no-op writes nothing (no touch, no churn, no outbox row — the `setBlockName` identity-metadata class); returns whether it WROTE, and the Block History door speaks its receipt from that answer (a silent no-op never earns a receipt — the 13u3 ladder's R1-2). Refuses under a sealed post (the seal's letter; the guard order matches `setTakeLabel`'s — checked BEFORE the no-op short-circuit, so a same-name rename under a seal refuses rather than silently succeeding); ALLOWED on a locked take (the lock guards the buffer; a label is not the buffer — PROVISIONAL, QUESTIONS #121). The snapshot TEXT stays immutable — I5 is untouched by the whole name family; auto savepoints keep their occasion as the default label. Under sync, `message` is plain metadata CAS (SyncSpec §6's 13u3 annotation) — zero engine lines.
- **branchVariant(block, fromVariant)** — INSERT variant(parent=fromVariant, working_text=**copied**, fan_position=next). *The default gesture.*
- **newBlankVariant(block)** — branch with working_text=''. *The "genuinely different take" gesture.*
- **moveSpanToNewTake(variant, span)** *(13u4 UNIT C2 — her 13u3 morning addition item 9, verbatim: "Having a command where you could highlight part of a block and move it into a take on that block (out of the take it's currently in) would be a nice time saver"; the semantics ruled at the 13u4 kickoff sitting as **R-13u4-4**, her words: "move alone should be fine - the fact that there'll be a savepoint/commit of the current take right before moving is enough to cover the case that someone wants it to stay - they can just revert it to that point if they want.")* — **MOVE alone**, ONE transaction: (1) a quiet `commit_point(kind:'auto')` of the current take — **the SEVENTH-occasion insurance doctrine, and here it is LOAD-BEARING rather than plumbing: it IS her ruled cover for the stay case** — deduped against that take's own last savepoint on the standing `isDirty` rule (nil means the last savepoint already holds the pre-move text, never that there is nothing to restore); (2) UPDATE the take's `working_text` = buffer minus the span, **exactly as selected — no snapping (`BoundarySnapping` serves CUTS, and this mints no block boundary) and no whitespace trimming (U-19 (2)); a doubled space left at the removal seam is hers to tidy (PROVISIONAL, QUESTIONS #128)**; (3) INSERT variant(block=the same block, parent=that take, working_text=the span verbatim, `fan_position` at the fan's **END**, label NULL) — **never chosen** (neither `chosen_variant_id` nor `default_variant_id` moves) and never born locked. ONE structural-undo entry with the exact-row redo (inverse: the buffer's pre-image back + the mint tombstoned, in one transaction; the A12 insurance rides the restore). Touch + churn like any buffer edit (§10); fan growth adds no churn. Refuses through the standing conventions, none invented: a sealed post, a locked take (the lock guards the BUFFER and the span leaving it is a buffer edit), an archived or tombstoned take, a dead block, and a `expectedText` that no longer matches (`bufferChangedSinceGesture`). **I10 untouched by construction** — the source take keeps its remainder, and a whole-buffer span leaves it EMPTY, which is legal. Under sync: three ordinary rows through the shipped triggers, zero engine lines, no repair class.
- **extract(blockA, span)** — *source survives.* Span must be a boundary-adjacent prefix/suffix of A's active variant. INSERT block B + variant(text=span); UPDATE A's active variant = remainder (other variants untouched); INSERT container_block(B) adjacent; edge(B derived_from A, 'extract'). Zero ceremony. A middle span cannot extract — that's a divide. **Known behavior (review #10):** extracting from a *fanned* block edits only the chosen variant — the other variants keep their own versions of that span, so switching the slot's chosen variant later shows the extracted content twice. Accepted (the model-level "fix" would be per-variant marking, i.e. turning extract into divide); the editor may hint when extracting from a fanned block.
- **divide(blockA, cut)** — *source consumed into ordered successors.*
  - **single-variant (everyday, in-place):** INSERT block C + variant(text=A[cut:]); UPDATE A's variant = A[:cut] (A keeps identity as first half — lossless, no fan to desync); INSERT container_block(C) after A; edge(C derived_from A, 'divide').
  - **multi-variant (rare; the only ceremony; W resolution):** A is **preserved whole** — its placement is released (container_block tombstoned), unmarked variants stay on A as lineage. For each marked variant Vi: INSERT first-half variant on new block B, second-half on new block C → B's fan = first-halves, C's fan = second-halves. INSERT placements B then C where A stood; edges (B derived_from A), (C derived_from A, 'divide'). Reversible by re-pointing at A. *(18c batch 1, 2026-09-07 — two additive arms, both default-preserving: a PARKED take — a whole-take ride under S4-22 ruling 2 — KEEPS ITS LABEL, the rule `divideDuplicating`'s duplicates and `mergeCeremony`'s carries already stated and divideW alone omitted since 13b Stage 4; and an optional `displayedVariantID` anchors each side's chosen/default on the take the author was working in when the caller can name it — nil keeps A's rendered take, the ceremony passes nil. QUESTIONS #91 carries the second as PROVISIONAL.)* *(18f, 2026-09-07/08 — THE FACE: the ceremony's UI name is **"Divide choosing takes…"** (U-4, her word: "clearer"; the model's term "the W ceremony" and the code's type names stay); its sheet opens on an ARRANGEMENT ROW of four — **Keep takes on the top block** (selected on open — the instant default, byte-identical on confirm), **Keep takes on the bottom block**, **Copy takes to both** (`divideDuplicating`), **Choose per take…** (the hand-placement vocabulary: every take CHECKED, the non-seed ✂ parked at the END — U-3/U-5); real prose side by side (up to three columns), the ✂ an overlay on the inter-word gap, placement by character hit-testing through the one snapping brain; rebuilt to her approved mockup, figure A. Doors: beside Divide in the block ▾ menu and the bulk bars; ⌥⌘⇧D. The bulk bars' merge door offers the two run options at every pick size — QUESTIONS #95, PROVISIONAL.)*
  - **WHERE A CUT MAY FALL (author ruling S4-22, Phase 13b Stage 4 — supersedes the sentence/paragraph-only reading of the ratified snap-and-proceed contract):** a cut may land **between any two words and at newlines**, with a **word-edge floor** (never mid-word; a one-word half is legal) and **gentle settle** magnetism — sentence ends and newlines pull a little, so the common landings stay easy without being the only ones. **ONE rule everywhere:** plain divide, the ceremony's per-take cuts, `CutPropagation`'s seeding, and **extract's span edges** all consult the one Domain function (`BoundarySnapping`) — two behaviors for one gesture is the confusion class 13b exists to kill. Extract's prefix/suffix boundary-adjacency requirement itself is untouched.
  - **PARKING — the ends mean something (same ruling):** in the ceremony, a checked take whose cut sits at its very **END** contributes its whole text to the **first** block and takes no part in the second; at its very **START**, the mirror. Consequence, deliberate: **B's and C's fans are independently sized** (they are no longer per-take mirror images), and the old "this take is a single sentence, so it has no legal placement" dead end is gone in both directions. **I10 at birth:** a confirm in which *every* checked take parks at the same end would leave the other successor takeless and is refused (`divideSideWouldBeEmpty`); an empty take's cut is refused as ambiguous (`invalidCut` — which block gets the blank would be a guess). Plain no-ceremony divide at the block's very start or end still refuses ("nothing to divide") — there is no second take to give the whole text to.
- **divideDuplicating(blockA, displayedVariant, cut)** *(author ruling Q-M2, 2026-08-03 at the mobile gate sitting — "both mobile and mac should change their default divide behavior"; BUILT at the mobile parity round Stage A, 2026-08-09: the shared core op + the phone's fanned-divide door; the MAC door change — default flip + the deliberate ceremony door + keybind — is Phase 13j's, so the op sits dormant Mac-side until then)* — **her duplicate-shape divide for a FANNED block**, ONE transaction: the DISPLAYED take's halves seed B (first half) and C (second half) — each successor's chosen + default, leading its fan; **every OTHER active take is duplicated WHOLE onto BOTH successors** behind them in source fan order (fresh UUIDs; labels ride; parent trees remapped inside each copy set; never born locked; commits never copied). A is released to lineage **PRESERVED WHOLE** — the W resolution unchanged, reversible via `placeBlock`; edges `(B derived_from A)`, `(C derived_from A, 'divide')`; divide-W comment travel (copies to B AND C); presentation inherited; archived takes stay on A; touch-without-churn; ONE structural undo entry with the exact-row redo. The cut consults the one `BoundarySnapping` rule (S4-22); start/end cuts refuse (`invalidCut` — no parking; the ends-mean-something rule stays the ceremony's). Accepted consequence, hers knowingly: a duplicated take chosen on both successors reads twice — the fanned-extract duplication class ("quick to delete"). Single-take divide is untouched; the W ceremony survives as the deliberately-summoned option. **SUPERSEDED AS THE DEFAULT (author ruling U-2, 2026-09-06, the use-report round's 18c — on BOTH platforms): a fanned block now divides KEEP-ON-TOP** — the displayed take is cut into B and C and every OTHER active take rides WHOLE onto B, composed from `divideW`'s parking rule (`KeepOnTopDivide`, `Sources/VariorumCore/Domain/`, zero new operation; the phone flipped in the same batch, her follow-up). `divideDuplicating` stays in core unchanged as 18f's third preset ("Copy takes to both"); U-5's second preset is the composition's `keepBelow` mirror. Her words: *"I know I said that should be the default, but I honestly believe now that if you divide, the takes should automatically stay on the top block that you divided."*
- **merge(B, C)** — *mirrors W.* INSERT block A' + variant(text = chosen(B) + `"\n"` + chosen(C) — **the RENDERING join: exactly one newline, byte-exact, no trimming, no conditionals**, so the page reads byte-identical before and after the merge and a run of blocks merged together keeps every newline inside it. *(Author ruling **R-13u4-3**, 2026-09-20, built at 13u4 UNIT E3 — her words: "Merging should not remove a newlines in the middle of the merge selected area, it should just make all newlines within the selected portion part of a single block." **SUPERSEDES the 2026-07-06 single-space join** — "a single space at the join unless either side's edge already carries whitespace" — for **every merge DOOR**: the block ▾ menu and ⌘⇧M, the context menu, the palette, the N-way chain, the bulk bars' two run options, the ceremony's per-pairing DEFAULT, the phone's Merge with Previous, and Make Block across blocks.* **The ruling's second class, the DELETE keystrokes, keeps the shipped join byte-unchanged** — the seam ⌦/backspace carve (#34's texted-seam merge) and the cross-block compound's mid-paragraph edge-join — because a delete that produced the newline it had just removed would visibly do nothing. *Consequence, restated by the ruling and accepted at the sitting: a **paragraph** cut now round-trips divide-then-merge **byte-exactly** (what the old join could never do), while a **mid-sentence** cut comes back with a newline — the traded cost, with the ceremony's per-pairing `space` as the road back.)* Replace both placements with A'; edges (A' derived_from B), (A' derived_from C, 'merge'). B, C released to lineage (stamping `last_container_id`, so a released block deleted later still trays); fans are **not** cartesian-producted.
- **mergeCeremony(B, C, pairings, carries)** *(the PAIRING extension — **author canon ruling S4-23**, Phase 13b Stage 4: "a merge ceremony to match the divide ceremony… I think is an important option to have")* — **a merge may now mint SEVERAL takes on the merged block**, where plain `merge` mints exactly one. Each hand-placed **＋ pairing** mints one joined take (left half + right half under that pairing's explicit join); each **carried** take rides onto A′ **whole and unjoined**; unpaired, uncarried takes stay with their released source blocks in lineage exactly as before. **Nothing is cartesian-producted — pairing is choosing by hand** (OverallModel §7's rule survives intact, and a take participates in at most one pairing: 1:1 arity, PROVISIONAL — multi-pairing deliberately unbuilt). Everything else composes with `merge` byte-identically: adjacency, the seal refusal, releases stamping `last_container_id`, both `derived_from`/'merge' edges, comment and presentation travel, touch-without-churn, and ONE undo entry restoring the sources whole. **I10 at birth:** a confirm minting no take at all (zero pairings, zero carries) is refused (`mergedBlockWouldHaveNoTake`). The join is explicit per pairing (space · newline · nothing, defaulting to the canon rule above); the **instant no-fan merge is byte-unchanged**, and the ceremony opens only when a fan exists on either side, pre-paired with the chosen takes so confirming immediately reproduces the old outcome. *Why this is canon and not UI: it changes what "merge" MEANS — divide-then-merge now round-trips whole when you pair 1+1 and 2+2, which the one-take rule could never do.* *(18f, 2026-09-07/08: the UI name is **"Merge choosing takes…"** — a BUTTON beside Merge in the block ▾ menu and the bulk bars, not only ⌥⌘⇧M (U-4); its sheet opens on the arrangement row **Bring every take** (selected — the carry-all default) · **Only the two shown** · **Pair by hand…** (the S4-23 pairing surface, restyled to figure B). **Over a run of THREE OR MORE blocks the door offers exactly TWO choices — Bring every take · Only the shown ones — and never the pairing surface** (U-16, her amendment at the mockup approval: "i don't want a super complex ceremony for merging multiple blocks together"); the former pairwise refusal retired.)*
- **poolDragCopy(poolBlock P → post, at, includeFan=false)** — INSERT block B + variant(s): the rendered variant's text by default, the whole *live* fan if `includeFan` (**archived takes ride along with statuses preserved** — author-ratified 2026-07-06; commits are never copied, copies are not born locked, the parent tree is remapped inside the copy); INSERT container_block(B) at drop; edge(B derived_from P, 'pool_copy'). P stays in its pool. Pool→draft is the only copy direction.
- **moveBlock(block → container, at)** — UPDATE container_block.container_id + position. Single ownership preserved by the live-unique index.
- **placeBlock(block, container, at)** *(review #7 — the op W-reversibility depends on)* — INSERT container_block for a live block with **no live placement** (a released-to-lineage block after divide-W/merge, or a tray restoree). This is the primitive that makes "reversible by re-pointing at A" a real operation instead of a promise, and it's what structural undo emits.
- **restoreBlock(block)** — undo a deleteBlock from the tray: clear the block's tombstone and those of children whose `deleted_at` equals the block's (cascade-stamped with the same value, so cascade-victims are identifiable and independently-deleted rows stay dead); then placeBlock into `last_container_id`. A stamp-matched tag application only revives if its tag is still live.
- **restoreContainer(container)** *(author decision 2026-07-05: deleted posts must be recoverable)* — undo a deleteContainer: clear the container's tombstone and every cascade victim carrying its exact stamp — placements, their singly-owned blocks and those blocks' children, reading memberships, post tags, references. Rows whose story diverged in the meantime are left alone: independently-deleted rows keep their different stamps; memberships/applications whose reading or tag has since died stay dead; a block independently revived keeps its current placement (I2) and one re-deleted under a newer stamp stays dead.
- **restoreReading(reading)** *(author ruling S4-28.2, Phase 13b Stage 4 — **this DELIBERATELY REVERSES the standing pre-13 boundary** that readings alone had no restore door; her words: "I feel like readings should have a restore door? at least the curated ones if they're deleted")* — undo a `deleteReading` on the `restoreContainer` pattern: clear the reading's tombstone and every cascade victim carrying its **exact stamp** — its `reading_section` chapters and its `reading_post` memberships. Rows whose story diverged are left dead: an independently-deleted chapter or removed membership carries a different stamp, and a membership whose **post** has since died stays dead (the live-parent guard). Chapter **assignments reattach for free** — the dangle rule never rewrote `section_id`. Smart readings restore by the tombstone flip alone (membership is derived); a finished reading restores finished; refuses when the reading is live (`readingNotDeleted`). **No undo entry** (the recovery-door class — the door *is* the recovery, as with tags/locks and `restoreSection`). `restoreSection`'s "died WITH its reading" refusal now has a two-step road: restore the reading first, then any independently-cut chapter. `Queries.deletedReadings` is the recovery surface. *Documented corner (pinned as behavior): a reading that died and whose member post died AFTER it leaves that membership stamped by the reading, so restoring both leaves it out — the ordinary add-to-book door is the honest road back.*
- **setPostWordTarget(post, words?)** *(author ruling S4-28.1, Phase 13b Stage 4 — the per-POST twin of `reading.word_target`; her words: "I think you should be able to set a word limit on a post if you want - it's still helpful")* — set/clear `container.word_target` (migration v1_12; §7). **Display/progress ONLY, NEVER an add- or type-time refusal** — the ratified `word_target` semantics mirrored exactly: minting and autosave far beyond the target both succeed. Identity-level metadata on the extent-setter conventions: refuses non-positive, nil clears, a no-op writes nothing (no touch, no churn, no outbox row). **PROVISIONAL: refuses under a sealed post** (the reading extent setters' refuse-under-locked parallel — a sealed post is marked complete and its writing goal is part of what "complete" froze; the container-row-metadata-allowed reading argues the other way and is one guard line away — the author's call).
- **renameTag(tag, newName)** *(review D1)* — rewrite `name` + the materialized `path` of the tag and its entire subtree in one transaction. Bounded by subtree size (fine locally); under sync it's plain metadata CAS per row — converges, worst case a lost rename, never corruption.
- **reorder(block, between A and B)** — UPDATE container_block.position = `FractionalIndex.between(A.position, B.position)` (jittered; §6). No rebalance operation exists — fractional-index strings have unlimited depth.
- **lockVariant / unlockVariant** — UPDATE variant.locked. Locked ⇒ to edit, branch or unlock. Locking a dirty buffer first appends one quiet auto commit (kind='auto') — the guard insures exactly what it protects, so unlock-then-edit can never destroy it (author decision 2026-07-05; mirrors lockPost's consequence-not-equivalence). Commit of a locked variant stays refused; lock toggles under a sealed post are refused like everything else under the seal.
- **lockPost / unlockPost** — auto-commit (kind='auto') dirty live buffers under the post, then UPDATE container.locked/locked_at. While locked: no edits, no new commits, pointer order + chosen variants frozen (the seal refuses *everything under* the post — author-ratified 2026-07-05). The seal is content-level: the post itself may still be archived, deleted (recoverable via restoreContainer), retitled, tagged, and added to readings without unsealing. Reversible.
- **archiveVariant / deleteVariant** — archive: status='archived' (out of fan, kept in history); delete: tombstone (must not be any slot's chosen variant — re-point first). **Precision (review #3): the operations-layer check is the *only* live enforcement** — under soft-delete-everywhere, tombstones are UPDATEs, so the FK RESTRICT never fires; RESTRICT guards only the physical-purge/GC path. Tests target the ops layer. Either way, if it was the block's last live *active* variant → refuse (I10; caller should delete the block instead — and note the sync-race variant of this, repaired per SyncSpec §7). If it was `default_variant_id` → reassign to the most recently updated active variant.
- **deleteBlock(block, requiring: precondition = .none)** — tombstone block + its container_block row; set last_container_id (feeds the deleted-blocks tray). Trigger-cascade tombstones variants (and their commit_points) and edges. Soft by default; true purge is a rare, explicit GC. **The optional `precondition` is re-checked INSIDE the tombstone's own transaction** *(Phase 13c Stage 1 ladder, R3-1/R3-3)*: `.none` is the ordinary door (the block goes, whatever it holds — the author's unrestricted-delete call, QUESTIONS #33(a)), while `.emptyWithNothingUnshown(variantID:)` is the A7 seam-backspace carve's authorization — the named variant must still be the block's ONE live variant (no fan, no archived take), active, unlocked, under an unsealed post, with an empty buffer, and the block must carry no live comment; anything else refuses the whole gesture (`blockCarriesUnshownText`, or `bufferChangedSinceGesture` when only the text moved). **Why it is a parameter and not a caller-side check:** a caller whose authorization depends on what the block currently HOLDS was checking a projection — and the editor's projection is deliberately held stale while the buffer is dirty, so a comment or take arriving during a typing burst was invisible to it. A precondition evaluated in the tombstone's transaction cannot be read stale. The same precondition rides the structural-redo re-apply, since a redo lands a tombstone too.
- **applyTag / removeTag (post or block)** — INSERT into post_tag/block_tag or tombstone; operations layer enforces post_tag targets kind='post'.
- **addReference / removeReference / updateReferenceViewState (post)** — INSERT/tombstone/UPDATE `reference` rows (§7).
- **resolveSyncConflict(variant, losingText, label='conflict')** *(sync phase, S5; Phase 9b adds the `label` parameter)* — INSERT variant(working_text=losingText, label) on the same block (same parent, fan's end). The losing edit becomes a card in the fan; nothing clobbered. *(The Fragments bridge landed its rescued bodies through this same door labeled `'fragments'` — the S5 doctrine extended to a second writer — until its retirement, 2026-09-04, tag `archive/fragments-bridge-2026-09-04`; the `label` parameter stays, generic.)* **Lands even under a sealed post** (author-ratified 2026-07-06: S5 outranks the seal — the seal freezes *authoring*, and a sync conflict is not authoring). Refuses a dead block; the engine's in-apply rescue path skips one silently instead.
- ~~**applyBridgeLanding(variant, container, body)**~~ — **RETIRED 2026-09-04** with the Fragments bridge (pre-13x batch 0b; the code archived at tag `archive/fragments-bridge-2026-09-04`, the record `notes/archive/fragments-bridge.md`). It was the bridge's landing overwrite — ONE transaction composing the insurance auto-commits, the overwrite of the variant's `working_text` with the landed body, and the landed body's own `commit_point(kind:'auto')`; the row's full text lives at the tag. The sixth quiet auto-commit occasion (OverallModel §3) retired with it.
- **addBlockComment / editBlockComment / deleteBlockComment / restoreBlockComment** *(Phase 13, A1/A2 — §7 `block_comment`)* — comment CRUD; delete is a tombstone, and deleted comments stay visible and resurrectable (`Queries.deletedBlockComments` — "never skimpy", author 2026-07-17). All comment writes refuse under a sealed post (PROVISIONAL, QUESTIONS #23; reading stays free under seal). **Travel rules (the author's duplicate-where-needed instinct, built A2):** structural successors get COPIES — extract/divide keep A's comments and copy them to the minted half; divide-W copies to B AND C (A, preserved whole, keeps the originals); merge carries BOTH sides' onto A′; poolDragCopy / duplicateAsVersion / promoteLens carry per-block copies. Copies are fresh owner-stamped rows **preserving the source's `created_at`** (a note's date is part of the note — PROVISIONAL #23); DELETED comments never travel; structural undo needs zero new machinery (reverting a mint cascades the copies away; originals untouched).
- **setBlockPresentation / updateBlockPresentation** *(Phase 13, A1/A2 — §7 `block.presentation`, the callout frame R16/R27)* — identity-level like `setBlockName` (no-op guard, no touch/churn); `updateBlockPresentation` is the read-modify-write door in ONE transaction (partial edits — color, emoji — read stored state inside the transaction). Refuses under seal (PROVISIONAL #24). **Travel:** structural successors INHERIT the source's frame (the span was the callout's content); merge keeps the frame only when BOTH sources agree, else mints PLAIN (#24); duplicateAsVersion/promoteLens copy presentation AND `block.name` together; poolDragCopy copies presentation (and comments) but has never copied `name` — the recorded pre-13 asymmetry, #24(e), author call pending. Export maps a callout to a blockquote form (a presentation transform only — `renderedText` and the bridge's join brain never map; pinned).
- **createSection / renameSection / deleteSection / reorderSection / assignPostToSection / restoreSection** *(Phase 13, A1 + review round 1 — §7 `reading_section`, chapters R28/R50)* — CURATED readings only (smart readings refuse; #25). A locked reading freezes chapter STRUCTURE (create/delete/reorder/assign) while rename stays free — the `renameReading` parallel (#25). `deleteSection` tombstones only the section (memberships keep their pointer; the dangle reads as unsectioned); **`restoreSection`** is one tombstone flip — surviving assignments reattach for FREE precisely because the dangle rule never rewrote them; refuses when the section is live, under a locked reading, or when the section died WITH its reading (readings themselves have no restore door — a standing pre-13 boundary). No undo entry (the tags/locks class — the door is the recovery).
- **setReadingWordTarget / setReadingMaxPosts** *(Phase 13, A1 — §7 `reading.word_target`; `max_posts`' FIRST setter)* — both refuse non-positive values and refuse under a locked reading (extending a finished notebook = un-finish first, #25). `word_target` is display/progress only, never an add-time refusal; lowering `max_posts` below current membership is legal (further adds refuse at the standing capacity gate).
- **assertReadingAcceptsPosts(reading)** *(Phase 13, review round 3)* — the `addPostToReading` gate as a standalone core read (missing / wrong-kind / locked / at-capacity), run INSIDE the serialized closure so a UI door can refuse BEFORE minting anything (the locked non-daily book's "+ new entry" path — no stray posts, per-op transactions notwithstanding).
- **shelveInDailyJournalBook(post)** *(Phase 13c, batch 1D — ledger A1; the SECOND HALF of the daily door, made shared)* — put the day's entry into the **designated daily journal book** (`daily_journal_book`) as ordinary membership (R50's letter). `createOrOpenJournalEntry` mints or opens the day's entry and stops; only ⌘J/"Today's Entry" ever carried the membership half, so every other door — the phone's capture, and the Fragments bridge's landing until its 2026-09-04 retirement — minted days into NO book, and "posts in no book" is exactly what the Pool lists (R29). **It NEVER throws:** it returns what happened (`shelved` / `alreadyDecided` / `bookFinished` / `bookAtCapacity` / `wrongKind` / `refused`) and each surface words it, so shelving can never block a mint or a landing — "nothing typed in either app can be permanently lost" outranks tidiness. **Any `reading_post` row for the pair — live OR tombstoned — means the pair is already decided**, so a headless round can never undo a deliberate `removePostFromReading`; the same rule is what makes it a REPAIR for days that landed bookless before it existed. **It CREATES AND PINS the Journal book when none is designated** *(author ruling, the 13d sitting 2026-07-28 — QUESTIONS #37 OVERTURNED to option (iii); her words: "the fragments entries should arrive as part of Journal")*: with no designation — or one dangling at a deleted book, which reads the same way — this door mints the book exactly as ⌘J's first press always did (curated, `profile:'journal'`, `entry_date` ascending, designated, shelf-pinned), and **⌘J delegates its WHOLE ensure here**, so all four doors (three since the bridge's retirement) share one rule with no residue at any of them. *This supersedes the shipped PROVISIONAL "It never creates a book … ⌘J keeps create-and-pin, deliberately, because minting a book on the shelf is an act only a button press takes" (13c batch 1D; the ensure half alone had already been shared at the Stage 1 ladder's R1-4).* What creation does NOT do: it never replaces a book she designated — a FINISHED, FULL or SMART daily book keeps its own status and its own wording, because those are her deliberate states and answering them by minting a second Journal beside hers would be inventing product behavior. The `noDailyBook` case is retired from `DailyBookShelving` with the ruling: it can no longer occur, and a case that can never be returned is the drift class. No undo entry (the `addPostToReading` class). **It is a READ-THEN-ACT composite, not a single transaction** (13c Stage 1 ladder, R2-10 — stated so no reader infers atomicity from this section's header): it reads the designation and the pair's membership, then calls `addPostToReading`. The live-row race is caught by that op's own `alreadyInReading` guard; the tombstoned-row race — a `removePostFromReading` committing in the sub-millisecond window between the read and the insert — is not, and would re-shelve an entry just removed. Headless, sub-ms, and honestly unpinnable without an op-level precondition (the `confirmDivideWCeremony` residual's class); recorded rather than papered over.

- **convertSmartReadingToCurated(reading, order: nil)** *(Phase 13c, batch 2D + the K6 review's K2 fix — N38's shape A, PROVISIONAL in full, QUESTIONS #46)* — ONE transaction: the smart book's current assembly materializes as real `reading_post` rows **in the order given** (`order:` — the caller passes the view-local order the author is browsing, so "the order you're looking at" is literally true; nil = the stored sort), `kind` flips to `curated`, `sort_field` freezes to `manual` so nothing moves on screen; `query_spec` and `grouping_tag_id` stay on the row (tag-derived sections keep rendering until real chapters exist — the standing precedence). Refuses non-smart and locked readings. Structural undo AND redo, exact-row on do-time ids. The fresh-collector offer (a new smart book carrying filter/order/sectioning, never extents or finish state) is a face-level composition beside the op, not part of it.

- **divergePostForReading(post, reading)** *(Phase 13f, W23 — her round-10 ruling: the diverge button "nicely duplicates it as version and deletes the original for you all in one go"; the composite shape ruled at the batch-5 gate — an operations-layer composite of the standing paths, NO new semantics)* — ONE transaction: a `duplicateAsVersion`-shaped copy of the post; the copy's membership minted at the original's EXACT slot (position AND `section_id`); the original's membership tombstoned — **THIS book only**: the original lives on in its other books and the library (R31/R35's letter, which she re-affirmed at round 9). CURATED books only (a smart target refuses, naming the tag road — derived membership has no row to swap; 13i owns that design); refuses under a finished book (#25's letter). Capacity is deliberately un-gated (the swap is net-zero — the extent gate refuses ADDS). Registers ONE undo entry with inverse AND redo from do-time pre-images; **the redo revives the copy through `restoreContainer`'s exact-stamp path** (the 13f review's R1-1 fix — a container-only flip left a live but EMPTY note, its text stranded in cascade-tombstoned rows). Doors: the one-time multi-book first-edit note's button and the membership chip's book rows, both flushing the post's pending buffer first (R1-4 — the copy must carry the keystrokes that summoned the offer).

- **saveNoteVersion(post) / restoreNoteVersion(post, version) / promoteNoteVersion(version)** *(the post-13l polish round, 2026-08-24/25 — her whole-note Versions door, G1 + the ratified V1–V9; the BINDING record is `notes/plans/post-13l-polish-round.md`)* — the note's moments. `saveNoteVersion` (⌘⇧S "Save a Version"): ONE transaction — a `duplicateAsVersion`-shaped FULL family copy born **archived + SEALED from one clock read** (`archived_at == created_at` IS the version classifier — version-ness needs no column; the seal's insurance auto-commits ride per the lockPost doctrine, so a promoted version's takes always carry a savepoint of the moment), no title mutation (the listing shows dates via derived display), and **no `entry_date`** (a moment is not a day — the bridge's duplicate-day pause is pinned untrippable). `restoreNoteVersion`: **identity-preserving** — save the moment of NOW first (flushing the pending buffer), the outgoing blocks take the **Delete Now road** (tombstone + purge intents in the restore's own transaction — never a raw row DELETE), the version's family is copied into the SAME container (same identity, books, memberships), and **every version link is re-anchored via the classifier's own read** (the ladder's LR2-1); fully repeatable. `promoteNoteVersion`: unarchive + unseal — the past becomes a first-class note FOREVER, by derivation (a later archive stamps a fresh `archived_at ≠ created_at`). **Versions RIDE the note's deletion** on its exact `deleted_at` stamp (one honest confirm line — her V2 ratification: no dialog; Put back revives the note WITH its moments); a deleted single version rows in the Trash grouped under its note. A version's ONE home is Note ▸ Versions — never the Library, the Archived surface, or any global search (the scopes are exact complements on `Queries.versionHistoryPredicate`; the search-scope handoff is 13o's).

**Structural undo (author-approved 2026-07-04; resolves the global-undo question):** a **session-scoped, in-memory undo stack for structural operations only** — divide, merge, extract, **newBlock**, deleteBlock, deleteVariant, archiveVariant, moveBlock, reorder, poolDragCopy. *(**`newBlock` JOINED this list 2026-09-14 — author ruling R-13u-3 at the 13u1 kickoff sitting, a canon extension she made herself**, from `KnownIssuesAndTechDebt.md`'s 18c-ladder row (half 2) and QUESTIONS #108's neighbourhood: ⌥⌘Z must remove an empty block just minted by ⏎. It had registered nothing since Phase 2 by OMISSION, not by ruling — harmless while ⌘⇧⏎ was the only door onto it, and newly common the moment U-1 made the Return key mint blocks. Her words for the inverse: **a tombstone flip** — with the exact-row redo beside it, and `revertStructural`'s standing behaviours riding in unchanged (an untouched mint vanishes; one she has typed into TRAYS instead, the insurance doctrine). **The ONE named exception is type-time crystallization**, where a paragraph becomes a block because she typed past it (§7: it "silently becomes a block as you type"): that is not a gesture, and registering it would put an entry on the stack per paragraph and clear the redo future on every one — so the crystallizers alone pass `registeringUndo: false`, at their own call sites, with the reason at the line. Built at 13u1 UNIT 2.)* Each of these registers its inverse when it runs (mostly tombstone-flips + placeBlock — cheap precisely because the model destroys nothing). **Undo emits ordinary operations**, so sync never knows undo exists and the merge rules already cover it. Explicitly excluded: text editing (command-Z remains NSTextView's ordinary per-buffer undo, never interleaved with structural undo), commits (append-only; restore *is* the feature), locks and tags (trivially re-toggled). No persistence across sessions — the deliberate cheap/nightmare line. Inverses are specified per-op in Phases 2–3 (they double as the reversibility tests); UI wiring at the editor phases.

**Structural REDO (Phase 13c, batch 1B — author item A10, verbatim: "i desperately need a 'redo' command to be able to undo my structural undos for when that was an accident"; structural undo had been one-directional by omission, never by ruling).** A second stack beside the undo one, LIFO the same way. **Every registration carries BOTH halves** — its `inverse` and a `redo` re-apply built from the SAME do-time pre-images — so an entry MOVES between the two stacks and undo↔redo ping-pongs indefinitely without re-deriving anything. `register`'s `redo:` parameter is **required, never defaulted**: a new registration site must decide rather than silently ship a hole (passing `nil` is legal and deliberate — such an entry is not redoable, and undoing past it ends the redo future, because redo is strictly LIFO and never skips over an entry). The re-applies are **exact-row like the inverses** (tombstone flips, pre-image restores — never a re-run of the forward operation, which would mint fresh UUIDs and strand the inverse's captured ids), so do → undo → redo returns the store to the post-do rows with every ID intact. **Any new structural act clears the redo future** — including a compound whose body throws and rolls back (its legs cleared the future as they registered; recorded behavior, 13c Stage 1 ladder R1-10). A compound is redoable only when EVERY leg is. Session-scoped and in-memory like undo, never persisted; and **redo emits ordinary operations**, so sync never learns redo exists either. Doors: **⇧⌥⌘Z**, the ⌥⌘Z mirror — deliberately never ⌘⇧Z, which stays NSTextView's ordinary text redo, since the two stacks never interleave and so their doors never share a key.

**`default_variant_id` lifecycle (resolves source-SPEC open question #9):** set at `newBlock`; on delete/archive of the variant it names, reassign to the most recently updated active variant; never NULL while the block is live (guaranteed jointly by I10 + reassignment). It is the pointer-free representative (pool display, lineage views); `container_block.chosen_variant_id` always wins where a pointer exists.

## 10. The "80%-edited" sort (anti-typo-reshuffle)

Two stamps per post: `last_touched_at` (every keystroke) and `last_major_revision_at` (meaningful edits only). The editor reports a char-delta per edit; the app accumulates `churn_accumulator` (chars inserted + chars deleted, equal weight) against `baseline_length`. When `churn / max(baseline,1) ≥ threshold` (setting, default 0.8): stamp, reset accumulator, rebaseline. A manual commit also stamps. A reading's `sort_field` picks which stamp orders the book; journals sort by `entry_date`. Churn math is a pure Domain function with its own tests.

## 11. Sync architecture (designed NOW, built at its phase)

**Authoritative document: `notes/SyncSpec.md`.** Summary: hand-rolled state-based row sync over Supabase/Postgres — rich local SQLite kept intact (the PowerSync-class engines were rejected: their JSON-view client storage deletes the FKs/triggers/partial-unique indexes this schema's invariants ride on). Dumb server (compare-and-set + `server_seq` changefeed); all merge intelligence client-side: conflict-as-variant for `working_text` (S5), server-version-wins for metadata, deterministic apply-time repairs for every live-unique index, deferred-FK batch application, trigger-fed coalescing outbox with apply-mode echo suppression. Ordering authority is `server_seq`, never wall clocks. Sync arrives **early** (see DetailedPlanForPhases) so iOS journal capture works while the app is young; multi-tenant (owner_id + RLS) reuses the same protocol at the accounts phase.

## 12. Views and the UI stance

**The desire for many views is firm and central** — each view is a different traversal that stress-tests a different edge of the model (folder → tags/membership; book-scrub → ordering + post-as-page; timeline → timestamps; outline → derived_from). A view that's tortured to build reveals a weak spot in the model before everything is built on it.

The views (all over one store): continuous/book view (each note scrolls internally; not paginated), book-scrub (page = a post; 50 entries = 50 pages), infinite scroll, timeline, side-by-side (`text | v1 | v2 | text`; also two posts in columns), swap-and-reread, outline-left/draft-right (independent or tracked scroll; outline items map via `derived_from` to the blocks they became), diff (whitespace normalization optional), expand-all-fans (fans stay open once expanded; close-all-fans button), folder, canvas/sticky-notes, the **reference panel** (per-post sources beside the draft: Quick Look / PDFKit with drag-selection-into-draft, read-only WKWebView for URLs — §7 `reference`), and the badge behavior (boundaries invisible at rest; on focus/hover a block reveals bounds; a corner badge appears **only** on blocks with a fan). A low-priority **unplaced-blocks utility view** (live blocks with no placement — divide-W/merge lineage leftovers) is a cheap query worth having as a safety net; owned by the remaining-views phase. *(Ratified supersession — Phase 13j sitting round 2, 2026-08-19: the GLOBAL listing is REMOVED as a user surface ("that cursed table of lost hopes and dreams" — her J6 report); released originals surface per-note in This Note's Tray and behind their successors' lineage doors, and `Queries.unplacedBlocks` survives as the debug safety net only. The sitting's utility enumeration is the record, in the 13j plan.)* The **collapsible block-TOC view** (author-adopted 2026-07-07): one row per block — the block's explicit name where set, else its first sentence **derived at read time** (never stored); a row expands into the ordinary read-cheap tier, and exactly one expanded block upgrades to the live editor (P3's split, reused); collapse state is session UI state, and collapsing lives in the view — **never as in-place text folding inside the live TK2 editor** (TEXTKIT2_NOTES §3). Owned by the remaining-views phase; §14's 2026-07-07 delta records the decision and the `block.name` column that rides with it.

**Phase 13 surfaces (shipped 2026-07-18; the BINDING design record is `notes/plans/phase-13-ui-design.md`'s sittings 1–8, rulings R1–R59):** the **two-voice theme system** — Terminal (leads) and Study, each carrying tokens AND idioms (the `›` selection marker, `~/` path grammar, blinking cursor; the Study voice's sepia/paper/serif from the mockups canon), hold at exactly two (R1/R12); light designed first, **dark = a fully black background in both voices** (R51); all fonts macOS-shipped (R49). The **reading-flow view mode** (direction C — a calm continuous page column, voice-independent; a finished book opens into it; virtualized per P3 — the round-3 fix). **Canvas is a VIEW opened on a post or the scraps area** (R40 — supersedes this section's earlier sidebar-level canvas listing): spatial arrangement plus at most the MINIMAL takes switcher ("see takes" → one take at a time — deliberately the mobile-inheritable pattern, R58's seed). The **takes presentations as shipped**: the four fan-out styles restyled on the v2 canon (tinted take cards, "✓ chosen", ONE live-editor ring — R12/R22), the changing-block wash behind a default-on toggle (R13), *(17p batch a, 2026-09-12 — her R-Q2: an EMPTY block in Takes is an empty LINE, exactly as in Write — the caret and the ⑂+ badge, no placeholder words; this supersedes the FACE of Phase 13 batch 9's R103 — its faint "empty take — line kept" note — whose substance stands: the kept line, its pane and its badge)* *(17p batch a → 17q, 2026-09-12/13 — her R-Q1, R-Q20 and R-Q21: the Takes article REMEMBERS where she left it per note for the session (the row at the top of the page and where its top sat — sub-row, above the fold too when it straddled it; a row taller than the page stays at the fold), restored on entry by one absolute idempotent aim that HOLDS until her hand; an ENTRY LANDING — the block she came from — OUTRANKS that memory when the note's current block CHANGED while she was away (R-Q21: "the same block" is the current block unchanged, so a plain round trip restores exactly and a deliberate move elsewhere reveals the block minimally at the nearer page edge, never to the top, one move); the fan-panel bloom door is never weighed against the memory — it restores, then reveals; the memory follows the rows as they arrive AND as they leave; a page left at rest comes back at rest in every mount order; the typewriter room stays. The record is `notes/plans/use-report-round-2026-09-12.md` R-8 and its three-round ladder — which found the restore had never run in the app before 17q (a construction-time flag), so the family's acceptance evidence is USE.)*, the short-block one-card-high horizontal strip (R24), *(the two ceremony sheets — **Divide choosing takes** · **Merge choosing takes** — rebuilt at 18f, 2026-09-07/08, to her approved mockups: one row of presets first, real prose side by side, the ✂ overlaid, explainers folded — the record `notes/plans/use-report-round-2026-09-06.md` §5.2 + R-4/R-5)*, **follow-the-scroll as a takes-viewing option in all modes** (R25), expand-all offered only where meaningful. The IA: sidebar final **Shelf · Library · Pool · Blocks** (R44) *(+ **Archived** — the post-13l polish round, 2026-08-24/25, her ruling: "archived should be a different item on the left… separating archive and trash more makes sense"; archived NOTES only; the Trash door is the Library masthead's trash icon and the ⋯ menu dissolved)* — the shelf (terminal list + tags column, pinning, finish/extent faces, bottom quick-entry bar R3), Library = everything (R32; timeline a view mode) *(18h, 2026-09-12/13 — her rulings R-Q7 · R-Q8: the Library's rows — List and the Notes cards — carry a muted TIME STAMP, the sort's own, worded by the ONE pure brain `TimeStampFace` in core `Domain` (today with its time · yesterday · the day · the day with its year); the header carries a `sort ▾` door — edited · created · date · title — with a direction remembered LOCALLY, never a synced `setting`; the note's masthead wears the same stamp at the trailing end of its second row, flipping edited ↔ created on a click; and a **day filter** (`on day…`) answers "notes edited on this day" as the UNION of the note's own last-edit stamp and any savepoint written that day on a take it holds — the honest reading under §10's one-stamp-per-note design, the caveat worded on the surface where the answer is empty, the day→UTC conversion core's `DayBounds` on an explicit Gregorian calendar in her time zone, ONE query arm — the savepoint half an UNCORRELATED `IN` over `idx_commit_created` (the 18h ladder's BLOCKER: the correlated form cost Σ(blocks × takes) over the corpus on any past day, P1); the day's answer is uncapped and the capped listing under every sort says when it is truncated; a day names NOTES — books and blocks stand down while one is armed. The Notes cards carry BOTH the day she stated and the sort's own stamp where the row has room, collapsing to ONE click-flipping stamp where it does not (17q, her R-Q17 on QUESTIONS #103; under the `date` sort the second fact is the edit stamp, never one day twice), and the List row's beside-the-title day speaks the same brain and stands down under the `date` sort where the trailing stamp already says it. #103 RULED and BUILT (three PROVISIONAL calls on it: the pair beside the title; the edit stamp as the second under `date`; a no-day note showing its edit stamp) · #104 RATIFIED (a) · #105 RULED (a) — the title yields, both stamps always show on the Mac. Zero schema, zero `setting`, the marker stays 8.)*, Pool = bookless posts (R29), ⌘K palette (R15), ⌘N = New Post (R41), Settings = tag management's home (R52; hierarchy stays surfaced, R45). *(18i, 2026-09-13 — her R-Q5: every message the app speaks now carries a KIND on the one status seam — **refusal · offer · receipt** — decided at the DOOR that produced it (a receipt reports an act that LANDED; a door that did NOTHING speaks a refusal under every setting — the ladder's BLOCKER, the note-delete and import doors); a synced setting `receipt_style` (**toast · quiet · off**, **quiet by default**, applied at read, never seeded) governs RECEIPTS ONLY, rendering them as a muted line at the bottom bar's trailing end (`QuietReceiptLine`, composed by Write's bar, the takes/lenses bar and the book's sidebar note-box footer — always mounted so nothing moves for it); **refusals and offers always toast under every value** (P-2), and not one string changed. QUESTIONS #106 RULED (a) by her R-Q23 — "quiet means quiet": a receipt spoken on a surface with no bottom bar (Blocks · Canvas · Compare) is not shown under `quiet`; the five doors that cost is recorded in the record's J35 for her. The record is `notes/plans/use-report-round-2026-09-12.md` R-5 and its ladder.)* *(18g, 2026-09-13/14 — her R-Q6 · R-Q11 · R-Q13: a **COLOUR PALETTE** now layers UNDER the voice — sixteen choices plus her own hex (four pastels · six two-tone builds · five bold builds · custom), stored as the synced settings `theme_palette` + `theme_tint` + `theme_accent_tint`. **The voices still hold at exactly two (R1/R12):** a palette replaces only the room, the wash, the accent, the take tints and the hairline (and, in dark, the paper's whisper of hue) — derived from one or two seed hues by ONE pure rule (`PaletteDerivation`, two intensity tables fitted to her approved mockup) whose accent is stepped deep enough to clear WCAG AA on its own room and wash, so any hex she types reads (six of the mockup's accents therefore ship deeper — her call to reverse, one constant each). Type, idioms, "✓ chosen", the editing ring, the star, the alarm, the comment register, the code chip and the block seam stay the VOICE's; **`default` is each voice's shipped colours byte-identical**; ONE settings→tokens road serves the SwiftUI chrome AND the AppKit text surfaces (the caret, the selection wash, the indicator, the dark paper, the markdown link — the ladder's MAJOR); a palette click writes nothing to a note's storage; and dark keeps a fully black room under every palette (R51). The phone does NOT yet inherit it (a MOBILE PARITY row — its voice is local). PROVISIONAL: QUESTIONS #107 — the calm reading page's own voice-independent tokens (R2) are untouched by a palette. The record is `notes/plans/use-report-round-2026-09-12.md` R-6 and its two-round Fable ladder.)* *(18j, 2026-09-14 — her R-Q12, 13u4's item 6 pulled forward: the Mac gains an **APPEARANCE CHOICE** — follow system · light · dark — a LOCAL preference of this machine (the voice and the palette stay synced; how bright the screen should be is about where she is sitting), applied ONCE as the app's own appearance (`NSApp.appearance`, one owner on the app delegate) so every window, sheet, menu and the Settings scene follows and not one surface needed touching; the one exception, measured, is a status item's MENU, which follows the SYSTEM by AppKit's own rule. **Dark is a fully black room in both voices and under every preset (R51), pinned at the resolver**, and a palette's dark paper stays a whisper of that room. The prose ink is now ONE dynamic colour per voice carried by the editor's base attributes — so a light/dark change costs no storage write at all, and the full-document editor's prose is the voice's ink rather than AppKit's default, which in dark had been black on black (the walk's first find, pre-existing since the editor's birth); a faced run follows the CURRENT ink (the 18g ladder's R2-1, shared core, the phone's dynamic-colour pattern adopted). Every surface walked dark in BOTH voices across the batch and its ladder (the R-7 sweep + the fix pass's 20 rows; the ONE deferral is the Account sheet, hers on the real store — the dev store has no sync doors); a grep pin bans literal colours outside the token layer, by named form. The record is `notes/plans/use-report-round-2026-09-12.md` R-7 and its two-round Fable ladder.)* The editor language: boundaries invisible at rest with **dotted seams on a global toggle** (R6/R42 — the 9d tint look retired), the editing indicator a setting (off/outline/background — R14/R22), **margin-default comments with the inline-tinted setting** (R7), callout blocks with the white-gap rule (R16/R17/R27), sacred margins (R9), everything visible in an editing surface editable (R8/R23). *(13u3, 2026-09-18/19 — her R-13u-9 gutter reversal BUILT: comments and callouts render in the whitespace GUTTER outside the text area on EVERY surface, stacked vertically at every width (R-13u3-3), and the prose column's measure and left edge NEVER move for a decoration — the one law, pinned per surface; the 17p-b lane (`reservesDecorLane`) retired whole, and margin comment cards reach the book/read surfaces for the first time; a callout's leading glyph is ONE GRAPHEME (R-13u3-4); the inline-tinted comment strips survive as her explicit opt-in (R-13u3-5); the margin card stays a read face — comment EDITING lives in the panel, itself rebuilt as ONE writing surface (R-13u3-6). The design record is `notes/plans/phase-13u3-memo-gutter.md`.)* *Taste-checkpoint fix round (2026-07-18/19, Sitting 9 — R60–R94, binding record in the plan file): the mode row is now **Write · Takes · Lenses · Compare · Outline · Blocks · Canvas** — the **LENSES tab** (the editable multi-column editor; ALL lens machinery's one home; column slots with prominent auto-named unnamed lenses; adopt-SWAPS preserving the outgoing chosen as a lens) split out of Takes, which is single-column fan work only and the FIRST-OPEN DEFAULT with per-post mode memory; the Phase 7 FanPanel is retired for the one v2 card grammar everywhere; the canvas switcher is VIEW-LOCAL (#28e answered — chosen moves only through the explicit ✓) and canvas movement is free; version links are unmarkable; the membership chip adds-to-book; books mint posts inside themselves; the keyboard family + the Shortcuts & Dictionary helper carry the legibility mandate.* *Ratified supersession (the pre-13u round, 2026-08-31 — her eighth-wave rulings W8-1/W8-5 on the Blocks/Snippets mockups, the binding record `notes/plans/pre-13u-round.md`): the NOTE mode row is now **Write · Takes · Index · Read · Lenses · Compare · Blocks · Canvas** (⌘1–⌘8, derived from the one order) — **Index** (the block-TOC grown up: headings become sections, blocks nest under, a scroll-synced read-cheap pane; names/first sentences derived at read time, never stored) and **Read** (a read-only projection-tier page with a MINIMAL companion outline; clicking a sentence lands in Index at that block — the ONE scrolled-open door 13u's read-view jump and 13i's Book Panel reuse) join; **Blocks stays, earned as the poweruser workbench** (per-row facts, multi-select with a bulk bar, a context panel). The BOOK's mode control is the word-tab row **Outline · Index · Book · Read** — an index-like book view sharing Outline's grouping brain; Outline's open right earns its keep as a DETAILS GUTTER (note metadata to the side, never below the opening paragraphs); the minimal navigator stays beside every mode but Index, where the index IS that pane grown up. The 13-era mockups the author ruled "an actual guide" are committed at `notes/plans/pre-13u-mockups/blocks-and-snippets.html` — the app restyles toward that grammar (Act 10 the surfaces it touched; 13u2 the continuation), and the sidebar's liquid-glass floating pane retires for solid geometric lines. The scrap-area vocabulary is **Snippets** in every UI string (`container.kind='pool'` stays the model term — the K5 precedent) with **groups** as the container noun; the bookless-notes Pool keeps its name.* *Ratified supersession (the Act 10 correction round, 2026-09-01 — her rulings R-cor-5/7, the binding record `notes/plans/act10-correction-round.md`): the NOTE mode row is **Write · Takes · Read · Lenses · Compare · Blocks · Canvas** (⌘1–⌘7, derived from the one order). The Index mode RETIRES INTO Read: READ carries an in-place `edit · read` switch, opening on `edit` — the editable index surface (the `▸ 01` outline column, toggleable, beside a text pane in which a clicked block goes live; P3's one live editor through the one authority) — and `read` is the calm page, never editable (continuous or horizontal pages), a click on a sentence flipping to `edit` at that block through the ONE scrolled-open door (`LandingTarget`) the book's Read → Index click-through shares. The BOOK's Index word-tab is EDITABLE in place; the book's Read stays read-only. The 13k K12 masthead tag-fold is superseded: the masthead's `#` glyph is the ONE tag door (an inline field with the cursor active), the fold retired there.* *Ratified supersession (the 2026-09-06 use-report round's 18d, 2026-09-08 — her rulings U-9 · U-10 · U-12 · U-13 · U-17; the binding record `notes/plans/use-report-round-2026-09-06.md` §5.4 + R-10…R-13; the mockup figures C/D): **the book's DETAILS GUTTER RETIRES ENTIRELY** — in every book EDITING mode (Outline · Index · Book, never Read) the focused note's controls live in **the sidebar's note box**, standing exactly where a note's "this note" rail stands, at the rail's height, in three states (no note selected · selected-not-live with the note's identity and facts and one "edit here" door · live with the identity line, an "editing" mark, the bar as a two-column grid and the word footer); the unfocused rows' facts line and the paged mode's floating card go with the gutter. **This Note's Tray** is chosen by two top-level views — Leaving · Archived — with one shared blocks/takes filter under them; the "deleted takes" fold is retired. **The outline's room:** the book navigator, Index's chapter panel and the note Read contents column are draggable LEADING columns (one shared `SideColumn` brain) whose widths are remembered. **Remembered note lengths:** a note's settled surface size in the book Outline and the Read ▸ Scroll flow is remembered per note in a LOCAL-ONLY store (never synced; refused at another width), so the surface is right from the first frame. PROVISIONALs: QUESTIONS #99 · #100 · #101.)*

**The visual UI opened as a deliberately open concept and was designed at Phase 13** (the paragraph above; iteration continues with the author). The original stance stands as history: in the technical phases the view list was *capabilities the model must support*, built functional and unstyled; the one load-bearing UI-shaped thing throughout was the read-cheap/edit-focused split (P3) — a performance constraint, not an aesthetic.

## 13. Build order

The master plan with phases, status, and closeouts is **`DetailedPlanForPhases.md`** — that document governs. Summary shape: substrate (schema → operations → queries) → editor core (with the Tahoe viewport spike first) → structural ops in the editor → readings + first views → remaining views → hardening → UI design passes (with the author) → sync → accounts → iOS → web. Defer aggressively: outline connector polish, fancy scrubber visuals, whitespace-diff niceties, within-post virtualization, all visual design.

## 14. Resolutions & deltas from the source SPEC

Resolved (source SPEC §14 open questions), with the calls made:

1. **Single-variant divide: in-place** (A keeps identity as first half) — avoids orphan proliferation on the everyday split; the asymmetry with multi-variant W is deliberate and documented in §9. ✔ confirmed
2. **Unified `container`** (posts + pools): confirmed — one live-unique ownership index beats NULL-column aesthetics. ✔
3. **Tagging: two tables** (`post_tag`, `block_tag`) replacing polymorphic `tagging` — real FKs, no discriminator. **Deliberate schema delta.** ✔
4. **Cascades-as-triggers**: confirmed; the trigger set is enumerated and individually tested in the schema phase (block→variants/container_block/edges/block_tags; container→container_blocks→blocks — a deleted post soft-deletes its singly-owned blocks; reading→reading_posts; tag→its applications). There is deliberately **no variant→commit_point cascade**: `commit_point` has no `deleted_at` column — commits are unreachable once their variant is tombstoned, and physical cleanup is the Phase 12 GC.
5. **Sync engine decided now** (author's direction: sync is early, not commercial-phase): hand-rolled row sync over Supabase/Postgres, fully specified in `notes/SyncSpec.md`. PowerSync-class engines rejected after research — their JSON-view client storage forbids the FKs/triggers/partial-unique indexes the invariants ride on. This *reverses* the earlier "defer the engine choice" call, exactly as the source SPEC warned it should be decided pre-schema — and it did change the schema (see below).
6. **Pool-copy scope**: active variant by default; `includeFan` option on the operation from day one. ✔
7. **Churn metric**: characters; inserts + deletes equal weight; threshold tunable. ✔
8. **Headings**: a block whose text is a Markdown heading — no schema column. ✔
9. **`default_variant_id` lifecycle**: defined in §9. ✔
10. **Edge directionality**: `source = descendant, target = ancestor`; reads "source derived_from target". ✔
11. **Fractional positions**: resolved by the sync sweep — fractional-index `TEXT` keys with jitter; **no rebalance operation** (REAL midpoints + mass renumber were a sync bomb; SyncSpec §8). Supersedes the earlier REAL-with-rebalance answer. ✔

Additional deltas: live-row partial unique indexes everywhere (§6 — correctness fix); I10 added (§5); `chosen_variant_id` NULL-fallback semantics defined (§7); stack concretized (§1–2: Observation + swift-dependencies, SPM core + thin app, Xcode 26 both machines, deployment target macOS 15, Swift Testing).

**The dated delta record (2026-07-04 → 2026-08-24, Phase 0 through Phase 13l) lives in `notes/AppSpecDeltaArchive.md`** — moved verbatim 2026-08-01 (author housekeeping, the Fragments precedent; the file had outgrown the context-load limit). §14 keeps the source-SPEC resolutions above and ONLY the most recent phase's delta below; the closeout ritual moves the outgoing delta to the archive in the same commit that records the next one. The archive is canon — rulings recorded there bind exactly as they did here.

**Author-decision + shipped-semantics delta (2026-09-20 → 09-21, PHASE 13u4 — THE RESTYLE CONTINUATION + HER ELEVEN ADDITIONS; the BINDING record is `notes/plans/phase-13u4-restyle.md`: the SIZING-AND-RULINGS SITTING RECORD R-13u4-1…8, eleven UNIT RECORDs, the pre-ladder acceptance walk, the two-round ladder (`notes/plans/13u4-ladder-round1.md`/`-round2.md`) and the PHASE CLOSEOUT; the handoff `notes/handoffs/phase-13u4-handoff.md`):** **(1) CANON DELTAS, hers, each landed WITH its build.** **§7's segmentation-trigger paragraph:** U-1's "nothing in an empty block" arm SUPERSEDED by **R-13u4-2** — ⏎ in an empty block mints another below and CHAINS indefinitely (her words in the paragraph; U-19 (2)'s abandoned-empties-stay kept beside it). **§9's merge bullet + OverallModel §7's merge line:** the 2026-07-06 single-space join SUPERSEDED by **R-13u4-3** — the join is the RENDERING join (top + newline + bottom, byte-exact) on EVERY merge DOOR, the ceremony's per-pairing default flipping with space · nothing still choosable, while the DELETE-keystroke roads (the seam carves, the cross-block compound's edge-join) keep the shipped join verbatim (`Domain/MergeJoin.swift`'s `MergeJoinRule` makes the classification structural); the stated trade accepted — a mid-sentence divide-then-merge returns a newline, and a PARAGRAPH cut now round-trips byte-exactly. **§9 gains `moveSpanToNewTake`** (**R-13u4-4** — MOVE alone; the quiet insurance savepoint of the current take is LOAD-BEARING, her stated cover for the stay case; ONE transaction, the mint at the fan's end branched-not-chosen, ONE compound undo entry). **(2) HER OTHER RULINGS:** **R-13u4-1** the capture microsyntax — `{#tag/path}` applies the tag and STANDING smart-book rules do the rest (no routing machinery, no journal special case), `{t:"…"}` titles, only braced forms parse, tokens disappear (`Shared/CaptureMicrosyntax`, both Mac doors; the phone's face PL-32); **R-13u4-5** the 27-site sweep over P-8's narrowing (34 swept — the class had grown; a grep pin closes it); **R-13u4-6** one phase, nine units; **R-13u4-7/8** two pulled-in units mid-run at her word. **(3) A RECORDED REPORT DISMISSED AS HOLLOW + A RECORDED HYPOTHESIS CORRECTED:** her item 11's ⌘⌫ is structurally incapable of the reported deletion (paragraph-scoped selector; the separator IS a newline) — the real observable is **⌥⌫'s** system word-delete, the product call hers at QUESTIONS #126, ZERO product code changed; and row 53's strand was NEVER the 17o high-water ratchet — measured: a PIXEL SCROLL OFFSET kept across a reflow (the Phase 6 hazard's re-font axis), fixed by `keepingReadingPosition` parking through the settle hop, the caret untouched. **(4) SHIPPED FACES, one line each:** the Index chapter click lands (LandingAuthority's third adopter + length-derived cold-column heights; cold 6/6 stalls → 13/13; her Read-mode question answered by measurement — Read never stalled); Settings is nine panes with a three-index search ("callout" finds the word AND ⌥⌘C) and the appearance control on screen at open; ⌘[ outdents / ⌘] indents with back-forward at ⌥⌘[/⌥⌘] (PROVISIONAL #130) and the merge chord finally SAID on every face from the registry; the masthead stamp and the word counter cycle by CLICK (edited → created → clock; full → note → block → icon, the target offer preserved), one remembered local choice each; the tag sheet voiced, the one AppKit modal retired for the alert grammar, Block History's rename field seal-gated, the "pools" lesson swept, the Trash on calm cards, 34 chrome `fixedSize` sites limit-swept with the class grep-pinned. **Schema: ZERO. Migrations: ZERO. `Sync/`: ZERO lines. `Server/`: ZERO. The marker stays 8.** Finals: core **1631/175 green** · the FULL Mac suite ****3045 tests in 504 suites — ALL GREEN, ZERO issues** (the family's FIRST fully-clean full run: row 58's environment red did not recur — F3's heights; the closing run's five issues were adjudicated at their mechanisms and fixed — four stale 13f-era ⌘[/⌘] pins rewritten to #130's ruling, one walk-residue defaults key, row 42's class)** · iOS **BUILD SUCCEEDED** · mobile ****626/106 PASSED with exactly the 4 known issues** (one walk pin outside E3's mobile sweep asserted the superseded space join — rewritten to the ruling, its suite 8/8 green)**. A two-round `fable-reviewer` ladder with the full cross-model flow (R1: **0 BLOCKER · 0 MAJOR · 1 MINOR · 3 NIT** — a records misfiling moved byte-verbatim, two one-liners, a closeout duty; both flagged judgment calls adjudicated in agreement; R2: **0/0/0/0**, no round 3 owed) — the 13u family's cleanest; nothing dismissed as hollow except the one report PROVEN hollow at its own pin, every defect-shaped fix red-on-old. **(5) HANDED FORWARD:** RUN A (custody & the text-loss doors — 13u4 handed 17b the quick-note pad's close-while-refused loss, row 65; 17e the canvas router-fact, row 66; 17r minted for the midnight tick); the mobile catch-up's PL-31…PL-36; her ratify bundle QUESTIONS **#126–#135**; S3's 8-row priced conformance remainder.

## 15. Risk register (why these are risks, so future sessions don't rediscover them)

Ordered by severity. Deferred *work* lives in `KnownIssuesAndTechDebt.md`; this section is standing *risks and their reasoning*.

1. **Live block-identity maintenance over `NSTextStorage` — the single riskiest thing in the project, and it is independent of the storage model.** The whole design rests on identity being maintained *during* editing (block IDs riding ranges as text attributes, edits reported as exact changed ranges) rather than recovered by diffing (OverallModel §8). Getting split/merge/attribute-drift edge cases right in a live editor is real engineering, historically underestimated. This is why the operations layer is proven headless first (Phases 2–3), why the editor gets its own phases (7, 9), and why boundary-snapping is a pure Domain function testable without AppKit. If an editor bug ever corrupts identity, the store is still safe — operations validate against the DB, not the text view.
2. **TextKit 2 viewport/height/scroll-to-location is the least reliable subsystem of the chosen editor stack** — simultaneously the reason TK2 was chosen (viewport lazy layout is P1's mechanism) and its weakest part; behavior is OS-version- and SDK-gated and regresses between releases. Full detail + defensive practices: `notes/TEXTKIT2_NOTES.md`. Mitigations: the Phase 6 throwaway spike on Tahoe *before* the editor is built; scrubber fallback = stored per-block length estimates, not live geometry; last-resort fallback = STTextView. **Corollary (re-baselined 2026-07-06 — dev is now the M3/Tahoe machine):** the version-gating risk didn't vanish with the Air, it moved to *point releases* — re-verify editor milestones after each macOS update, and never trust a pre-update result as the current baseline. **Resolution (2026-07-06, Phase 6 spike — memo accepted by the author):** on macOS 26.4.1 / Xcode 26.3 the spike measured zero silent fallbacks under the exercised inventory, flat typing to 200k words, convergent height estimates (content never regressed), and a pixel-exact ~7 ms hybrid jump flat in document size — **live TK2 geometry is adopted** per the accepted memo (`notes/plans/phase-06-tk2-spike.md`); the stored-estimate scrubber and STTextView stand down to documented, unbuilt fallbacks. What survives of this risk is exactly the corollary: point-release drift, guarded by re-running the spike (the §5 matrix's executable form) after every macOS update.
3. **Hand-rolled sync is a risk we chose with eyes open.** The default industry advice is "never roll your own sync." We overrode it because the engines fail this schema harder (SyncSpec §1: PowerSync's JSON views delete the DB-enforced invariants) and because this domain minimizes the danger by construction: one mutable field, insert/tombstone everything else, narrow mobile surface, dumb CAS server, deterministic client merges. The protection is the Phase 5 test harness (two in-memory clients vs in-process fake server, race suites) — treat any sync change that isn't covered by a convergence test as unreviewed. **Independent evidence (2026-07-07):** the author's Fragments app hand-rolled and long-hardened its own row sync; a one-time study of its scars both validated this design's core choices and transferred concrete fixes — the full comparison lives in `notes/sync-postmortem-fragments.md` (read it before changing anything in `Sources/VariorumCore/Sync/`).
4. **Formerly-open interpretations — both resolved by the author 2026-07-04:**
   - **Global undo → structural undo** (§9): session-scoped, in-memory, structural-ops-only; command-Z stays pure text undo. Chosen because the pointer religion makes structural inverses cheap (tombstone-flips + placeBlock) while full persistent/interleaved undo is the nightmare corner. The audit-log tech-debt item is superseded by this decision.
   - **"Sources to the side" → the reference panel** (§7 `reference`, §12): files + URLs beside the draft, native rendering only (Quick Look/PDFKit/WKWebView), EPUB and annotation/citation machinery permanently out of scope, file bookmarks local-only under sync.
5. **Deterministic-looking decisions that must not silently regress:** positions must remain jittered fractional-index strings (reverting to REAL midpoints reintroduces the offline-collision + mass-renumber sync bomb, SyncSpec §8); uniqueness must remain live-row partial indexes (bare UNIQUE + tombstones permanently pins re-creation, §6); outbox capture must remain trigger-fed (app-level capture silently misses cascade writes, SyncSpec §3); sync ordering authority must remain `server_seq`, never wall clocks (§SyncSpec 9).
6. **Toolchain skew — resolved 2026-07-06:** the M3 transition collapsed development onto one machine running Xcode 26 (Swift 6.2); `swift-tools-version` bumped to 6.2 and deployment targets to macOS 26 / iOS 26. Kept as a record: any future second machine (or CI) must match the primary's Xcode major version before its results count.

## 16. Still genuinely open (tracked, not blocking)

- ~~Export shape~~ — **resolved 2026-07-06 (forward-planning session):** granularity (posts/readings/blocks), the fan `.md` shape, and the two-tier sharing model are all designed — see §14's forward-planning delta and the Phase 11 brief. What remains open is Phase 13's typographic PDF only.
- **Audit/operation log** — optional derived artifact; revisit after the operations layer is real.
- **Visual/interaction design** — deliberately open until the substrate is proven, then iterative with the author.


---

# The 2026-10-18 edition — AppSpec §7, §9, §12 and §14 as they stood before the VX-419 provenance pass

**Status: CANON, not context-loaded — every ruling, quote, supersession and finding recorded below binds exactly as it did in `AppSpec.md`.** On 2026-10-18 the author ruled the provenance pass (VX-419): the four auto-loaded files had reached 164k chars against the 150k limit, and the contract lines had become the history — each carrying its ruling number, date, her verbatim words, the ladder tallies and the PROVISIONAL numbers inline. The pass keeps every rule in `AppSpec.md` as what is true today plus one pointer, and moves the provenance here, exactly as it stood. Below are the four sections byte-verbatim from commit `78afd9d9c`, in their original order. Where the live spec says *(archive §N, the 2026-10-18 edition)*, the full passage is here under the same section number and operation/table/surface name. Rulings made after 2026-10-18 live in their phase plan files, which the live spec points at.

---

## 7. Schema (DDL)

> Creation order: `container` and `block` first (circular FKs resolve at DML time), then `variant`, then the rest. Cascades shown as comments are triggers. The current migration set is `Sources/VariorumCore/Persistence/`; the design notes behind each column are archive §7.

### block — identity anchors
```sql
CREATE TABLE block (
  id                 TEXT PRIMARY KEY,
  owner_id           TEXT,
  default_variant_id TEXT,            -- representative variant absent pointer context (§9 lifecycle)
  last_container_id  TEXT,            -- powers the per-post "deleted blocks" tray
  name               TEXT,            -- optional handle (v1_6); CAS metadata
  presentation       TEXT,            -- callout frame (v1_9): canonical JSON kind/color/emoji; color is a
                                      -- THEME-TOKEN NAME, never a literal; takes share the frame;
                                      -- malformed JSON reads as plain; CAS metadata, no repair rule
  created_at         TEXT NOT NULL,
  updated_at         TEXT NOT NULL,
  archived_at        TEXT,            -- domain archive
  deleted_at         TEXT,            -- sync tombstone
  FOREIGN KEY (default_variant_id) REFERENCES variant(id) ON DELETE SET NULL,
  FOREIGN KEY (last_container_id)  REFERENCES container(id) ON DELETE SET NULL
);
CREATE INDEX idx_block_last_container ON block(last_container_id);
```

### variant — the fan
```sql
CREATE TABLE variant (
  id                TEXT PRIMARY KEY,
  block_id          TEXT NOT NULL,
  parent_variant_id TEXT,             -- branch/history tree
  working_text      TEXT NOT NULL DEFAULT '',  -- THE mutable buffer; autosaved; conflict-as-variant target (S5)
  status            TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','archived')),
  locked            INTEGER NOT NULL DEFAULT 0,
  label             TEXT,
  fan_position      TEXT NOT NULL,
  created_at        TEXT NOT NULL,
  updated_at        TEXT NOT NULL,
  deleted_at        TEXT,
  FOREIGN KEY (block_id)          REFERENCES block(id),     -- cascade via trigger
  FOREIGN KEY (parent_variant_id) REFERENCES variant(id) ON DELETE SET NULL
);
CREATE INDEX idx_variant_block  ON variant(block_id, status);
CREATE INDEX idx_variant_parent ON variant(parent_variant_id);
```
> `working_text` is the only mutable text in the system and the only field that can produce a sync conflict (S5).

### commit_point — append-only savepoints inside a variant
```sql
CREATE TABLE commit_point (
  id          TEXT PRIMARY KEY,
  variant_id  TEXT NOT NULL,
  text        TEXT NOT NULL,          -- immutable snapshot
  kind        TEXT NOT NULL DEFAULT 'manual' CHECK (kind IN ('manual','auto')),
  message     TEXT,                   -- EDITABLE after the fact (renameCommitPoint, §9); the text never is
  created_at  TEXT NOT NULL,
  FOREIGN KEY (variant_id) REFERENCES variant(id)  -- cascade via trigger
);
CREATE INDEX idx_commit_variant ON commit_point(variant_id, created_at);
CREATE INDEX idx_commit_created ON commit_point(created_at);  -- the Library day search's savepoint arm (18h)
```
> Order by `(created_at, id)`, never a per-variant `seq` (a global seq collides across offline devices). Restoring loads `text` into `working_text`; committing again inserts. No `deleted_at`: commits are unreachable once their variant is tombstoned; physical cleanup is the purge design.

### edge — typed block-to-block relationships
```sql
CREATE TABLE edge (
  id              TEXT PRIMARY KEY,
  source_block_id TEXT NOT NULL,      -- derived_from: descendant; version_of: side A
  target_block_id TEXT NOT NULL,      -- derived_from: ancestor;   version_of: side B
  type            TEXT NOT NULL CHECK (type IN ('derived_from','version_of')),
  origin_op       TEXT,               -- 'divide'|'merge'|'extract'|'pool_copy'|'manual'|NULL
  created_at      TEXT NOT NULL,
  deleted_at      TEXT,
  FOREIGN KEY (source_block_id) REFERENCES block(id),
  FOREIGN KEY (target_block_id) REFERENCES block(id)
);
CREATE UNIQUE INDEX uq_edge_live ON edge(source_block_id, target_block_id, type) WHERE deleted_at IS NULL;
CREATE INDEX idx_edge_source ON edge(source_block_id, type);
CREATE INDEX idx_edge_target ON edge(target_block_id, type);
```
> `derived_from (source, target)` reads "source is derived from target". `version_of` is undirected and stored canonically as `(min(id), max(id))` so two devices converge to one row.

### container — posts and pools (unified so single ownership is enforced uniformly)
```sql
CREATE TABLE container (
  id                     TEXT PRIMARY KEY,
  owner_id               TEXT,
  kind                   TEXT NOT NULL CHECK (kind IN ('post','pool')),
  title                  TEXT,
  profile                TEXT CHECK (profile IN ('journal','blog','book_chapter','generic','pool') OR profile IS NULL),
  entry_date             TEXT,        -- posts (esp. journals): ordering key
  locked                 INTEGER NOT NULL DEFAULT 0,   -- the post-level seal / "complete"
  locked_at              TEXT,
  floating_notes         TEXT,
  segmentation_default   TEXT CHECK (segmentation_default IN ('one_block','paragraph','sentence') OR segmentation_default IS NULL),
  last_touched_at        TEXT,        -- any keystroke (sort: noisy)
  last_major_revision_at TEXT,        -- crossed churn threshold (sort: meaningful) — §10
  word_target            INTEGER,     -- per-POST words TARGET (v1_12): display/progress only, NEVER a refusal
  churn_accumulator      REAL NOT NULL DEFAULT 0,
  baseline_length        INTEGER NOT NULL DEFAULT 0,
  wing_id                TEXT NOT NULL DEFAULT '',  -- 13i-a: '' = the virtual Home wing (R-13ia-2)
  created_at             TEXT NOT NULL,
  updated_at             TEXT NOT NULL,
  archived_at            TEXT,
  deleted_at             TEXT
);
CREATE INDEX idx_container_kind       ON container(kind);
-- the timeline's keyset sort key is (stamp, id) over live rows; the indexes match it exactly
CREATE INDEX idx_container_entry_date ON container(entry_date, id) WHERE deleted_at IS NULL;
CREATE INDEX idx_container_major_rev  ON container(last_major_revision_at, id) WHERE deleted_at IS NULL;
CREATE INDEX idx_container_touched    ON container(last_touched_at, id) WHERE deleted_at IS NULL;
```
> Pool rows leave post-specific columns NULL. The UI calls the scraps area **Snippets** (`kind='pool'` stays the model term) and the bookless-notes surface **Pool**.

### container_block — ordered pointers (ownership + chosen variant)
```sql
CREATE TABLE container_block (
  id                TEXT PRIMARY KEY,
  container_id      TEXT NOT NULL,
  block_id          TEXT NOT NULL,
  position          TEXT NOT NULL,
  chosen_variant_id TEXT,             -- which variant renders here (I3); NULL, tombstoned or archived ⇒
                                      -- fall back to block.default_variant_id at read time (SyncSpec §7 repairs it)
  created_at        TEXT NOT NULL,
  updated_at        TEXT NOT NULL,
  deleted_at        TEXT,
  FOREIGN KEY (container_id)      REFERENCES container(id),
  FOREIGN KEY (block_id)          REFERENCES block(id),
  FOREIGN KEY (chosen_variant_id) REFERENCES variant(id) ON DELETE RESTRICT
);
CREATE UNIQUE INDEX uq_cblock_ownership ON container_block(block_id) WHERE deleted_at IS NULL;  -- I2
CREATE INDEX idx_cblock_order ON container_block(container_id, position);
```
> Rendering a post = walk by `position`, resolve the chosen variant (falling back to the block's default), concatenate `working_text`.

### wing — in-store libraries (13i-a, v1_18; the sitting record §9: TOTAL isolation)
```sql
CREATE TABLE wing (
  id           TEXT PRIMARY KEY,
  owner_id     TEXT,
  name         TEXT NOT NULL,            -- duplicate names legal (no natural key — no repair class)
  position     TEXT NOT NULL,            -- switcher order
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT
);
```
> **THE HOME WING IS VIRTUAL (R-13ia-2, the 13i-a kickoff):** rows here are ADDITIONAL wings only; every `wing_id` pointer (`container`/`tag`/`reading`/`shelf`, each `TEXT NOT NULL DEFAULT ''`) means Home when `''` — undeletable and convergence-proof by construction, no seeded row to race. Gatherings assemble, and search/tag listings/Arrivals scope, within ONE wing; the only crossings are the explicit move/copy doors (13i-b/c). The ruling's record: the sitting record §9 + the 13i-a plan §1.

### shelf — the Bookcase's groupings (13i-a, v1_18; `reading_section` one level up — the sitting record §7)
```sql
CREATE TABLE shelf (
  id           TEXT PRIMARY KEY,
  owner_id     TEXT,
  wing_id      TEXT NOT NULL DEFAULT '',  -- '' = Home; shelves are per-wing
  name         TEXT NOT NULL,             -- duplicate names legal
  glyph        TEXT,                      -- ONE grapheme, monochrome (the callout frame's precedent)
  role         TEXT,                      -- NULL | 'welcome' — the seed marker (the §7-SyncSpec Welcome keeper's key)
  position     TEXT NOT NULL,             -- strip order = All's stacking order (§24's ruling)
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT
);
CREATE INDEX idx_shelf_wing ON shelf(wing_id, position);
```
> An ordered named metadata row a pointer names (`reading.shelf_id`) — never a container, never nested. A nil or DANGLING pointer means UNSHELVED (§19's ruling: unshelved shows at the top of All, in no shelf's solo). Deleting a shelf returns its books to unshelved and never touches a book.

### reading — books and gatherings (recast at 13i-a)
```sql
CREATE TABLE reading (
  id              TEXT PRIMARY KEY,
  owner_id        TEXT,
  name            TEXT NOT NULL,
  kind            TEXT NOT NULL CHECK (kind IN ('book','gathering')),  -- 13i-a (v1_18): the RECAST —
                                               -- a BOOK holds membership rows as truth; a GATHERING is a
                                               -- saved rule assembled at read (the sitting record §1; stored
                                               -- values migrated curated→book, smart→gathering)
  profile         TEXT,                        -- 'journal' (the TRAIT) | 'book' | 'collection' | 'daily' (THE
                                               -- daily Journal's marker — BUILT at 13i-a; the memo's design)
  sort_field      TEXT NOT NULL DEFAULT 'manual'
                    CHECK (sort_field IN ('manual','entry_date','created_at','last_touched','last_major_revision')),
  sort_dir        TEXT NOT NULL DEFAULT 'asc' CHECK (sort_dir IN ('asc','desc')),
  grouping_tag_id TEXT,                        -- section a SMART book by a tag root; a dangling id reads as ungrouped
  query_spec      TEXT,                        -- the v2 RULE (13i-a): gatherings' assembly + living books' intake
  max_posts       INTEGER,                     -- extent constraint (fixed-length journal)
  word_target     INTEGER,                     -- words TARGET (v1_11): display/progress only, NEVER a refusal
  locked          INTEGER NOT NULL DEFAULT 0,  -- FINISHED (13i §5: assembly frozen, intake paused, text editable)
  -- ——— the 13i-a bundle (v1_18; the sitting record §11 — the b–e column set landed whole) ———
  wing_id         TEXT NOT NULL DEFAULT '',    -- '' = Home; books never span wings
  shelf_id        TEXT REFERENCES shelf(id),   -- nil/dangling = UNSHELVED (§19's ruling)
  shelf_position  TEXT,                        -- "my order" (§24); nil = never placed, appends last
  starred         INTEGER NOT NULL DEFAULT 0,  -- the one star (absorbs the retired pin list, §7)
  owned           INTEGER NOT NULL DEFAULT 0,  -- 13i-c's flag; ops enforce; SyncSpec §7's exclusivity repair converges
  sealed_at       TEXT,                        -- SEALED = Finished + text immutability (§5); the exact-stamp unseal key
  hide_owned      INTEGER,                     -- a gathering's toggle; NULL = the global default (SHOW, badged)
  intake_seating  TEXT CHECK (intake_seating IN ('auto','arrivals') OR intake_seating IS NULL),  -- the join dial (§4)
  auto_tag_id     TEXT REFERENCES tag(id) ON DELETE SET NULL,  -- RETIRED-AS-READ since 13i-c (v1_20 carried it;
                                               -- stays a synced column — SQLite cannot drop an FK column)
  auto_tag_ids    TEXT,                        -- THE OUTFLOW (13i-c, v1_20, marker 10→11 — R-13ic-1): a CHOSEN,
                                               -- OPTIONAL SET of tag ids as a JSON array, independent of the
                                               -- intake rule; NULL = none; PLAIN under E2EE (ids only)
  archived_at     TEXT,                        -- BOOK ARCHIVE (13i-e, v1_21, marker 11→12 — R-13ie-1): domain
                                               -- archive, kept-but-out-of-view forever (never a step toward
                                               -- deletion); books AND gatherings; auto-ingestion pauses while
                                               -- set, explicit adds stay open (R-13ie-4); PLAIN (a timestamp)
  created_at      TEXT NOT NULL,
  updated_at      TEXT NOT NULL,
  deleted_at      TEXT,
  FOREIGN KEY (grouping_tag_id) REFERENCES tag(id) ON DELETE SET NULL
);
```
> **A GATHERING REQUIRES A RULE (13i-c, R-13ic-4):** the mint and the rule write refuse a NULL `query_spec` on a gathering (`gatheringRequiresRule`); a gathering with NO rule — reachable only as a Trash restoree — assembles EMPTY everywhere (the malformed rule's closed reading; the match-all tolerance letter is retired; v1_20 moved every live rule-less gathering to the Trash). A BOOK's NULL rule stays "collects nothing by itself".
> `query_spec` holds the **v2 rule grammar** since v1_18 (`Domain/RuleGrammar.swift` — a boolean tree of tag-by-ID and star terms, §19's rulings: subtree matching, renameTag-proof, dead terms match nothing; v1 specs migrated with legacy profile/date terms grandfathered; a NULL is no rule, malformed fails closed per consumer). `profile` gains `'daily'` — THE daily Journal's marker (the identity memo §3; the mint stamps it, `setDailyJournalBook` moves it, the §7-SyncSpec keeper keys on it) — beside `'journal'`, the TRAIT every deliberate notebook door mints.

### reading_post — curated membership (a post may live in MANY readings)
```sql
CREATE TABLE reading_post (
  id          TEXT PRIMARY KEY,
  reading_id  TEXT NOT NULL,
  post_id     TEXT NOT NULL,                   -- container.id where kind='post'
  position    TEXT NOT NULL,
  section_id  TEXT REFERENCES reading_section(id),  -- which CHAPTER (v1_10); a DANGLING pointer reads as UNSECTIONED
                                               -- (deleting a chapter never rewrites memberships; no sync repair)
  status      TEXT NOT NULL DEFAULT 'member'
                CHECK (status IN ('member','arrival')),  -- 13i-a: an ARRIVAL is intake's bell (sitting §4) —
                                               -- synced, visible, NEVER counted/listed/worded as membership
                                               -- (every member-reader filters status='member'). The
                                               -- DISMISSAL-RECORD class = tombstoned 'arrival' rows, written
                                               -- by a judged dismissal, finishing's sweep, and an un-bind's
                                               -- residue alike; sweeps honor ANY row, while a FRESH applying
                                               -- act re-poses a DISMISSED pair at the door (never seated) and
                                               -- a removed MEMBER stays decided (her ratification 2026-10-01
                                               -- — the 13i-b plan §2.1/U1 RECORD)
  created_at  TEXT NOT NULL,
  deleted_at  TEXT,
  FOREIGN KEY (reading_id) REFERENCES reading(id),
  FOREIGN KEY (post_id)    REFERENCES container(id)
);
CREATE UNIQUE INDEX uq_reading_post_live ON reading_post(reading_id, post_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_reading_post_order ON reading_post(reading_id, position);
CREATE INDEX idx_reading_post_post  ON reading_post(post_id);
```
> Deliberate asymmetry with `container_block`: blocks are singly owned; posts are non-exclusively pointed at — that is what makes on-demand books work. The opt-in per-book **Owned** relationship (13i) bends this for books that want it, enforced operations-side with an apply-time repair, never a schema containment (`notes/plans/phase-13i-smart-book-identity-brief.md`).

### reading_section — real chapters: ordered, reorderable groupings within a CURATED book (v1_10)
```sql
CREATE TABLE reading_section (
  id           TEXT PRIMARY KEY,
  reading_id   TEXT NOT NULL,
  name         TEXT NOT NULL,                  -- duplicate names legal (no natural key — no repair class)
  position     TEXT NOT NULL,
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT,
  FOREIGN KEY (reading_id) REFERENCES reading(id)  -- cascade via trigger (exact stamp)
);
CREATE INDEX idx_reading_section_order ON reading_section(reading_id, position);
```
> A chapter is an ordered metadata row a membership points at — never a container of posts, never nested. Smart readings refuse sections (their sectioning is `grouping_tag_id`).

### tag — hierarchical, path-style
```sql
CREATE TABLE tag (
  id         TEXT PRIMARY KEY,
  owner_id   TEXT,
  parent_id  TEXT,
  name       TEXT NOT NULL,
  path       TEXT NOT NULL,                    -- materialized 'life/goals/2024' — the ONE deliberate denormalization;
                                               -- renameTag rewrites the subtree's paths
  wing_id    TEXT NOT NULL DEFAULT '',         -- 13i-a (R-13ia-1): '' = Home; cross-wing move/copy ADOPTS the
                                               -- destination's same-path tag's id (her rider, the 13i-a plan §1)
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (parent_id) REFERENCES tag(id)
);
CREATE UNIQUE INDEX uq_tag_path_live ON tag(wing_id, path) WHERE deleted_at IS NULL;  -- 13i-a (R-13ia-1):
                                               -- the vocabulary is PER-WING; same path in two wings = legal twins
CREATE INDEX idx_tag_parent ON tag(parent_id);
```

### post_tag / block_tag — tag application (two tables, real FKs)
```sql
CREATE TABLE post_tag (
  id          TEXT PRIMARY KEY,
  tag_id      TEXT NOT NULL,
  post_id     TEXT NOT NULL,                   -- container.id (kind='post' enforced in operations)
  created_at  TEXT NOT NULL,
  deleted_at  TEXT,
  FOREIGN KEY (tag_id)  REFERENCES tag(id),
  FOREIGN KEY (post_id) REFERENCES container(id)
);
CREATE UNIQUE INDEX uq_post_tag_live ON post_tag(tag_id, post_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_post_tag_tag  ON post_tag(tag_id);
CREATE INDEX idx_post_tag_post ON post_tag(post_id);

CREATE TABLE block_tag (
  id          TEXT PRIMARY KEY,
  tag_id      TEXT NOT NULL,
  block_id    TEXT NOT NULL,
  created_at  TEXT NOT NULL,
  deleted_at  TEXT,
  FOREIGN KEY (tag_id)   REFERENCES tag(id),
  FOREIGN KEY (block_id) REFERENCES block(id)
);
CREATE UNIQUE INDEX uq_block_tag_live ON block_tag(tag_id, block_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_block_tag_tag   ON block_tag(tag_id);
CREATE INDEX idx_block_tag_block ON block_tag(block_id);
```
> Post-level tags drive the main UI; block-level tags primarily serve the scraps area. "Everything tagged X" UNIONs the two.

### block_comment — working notes on a block (v1_8; per-BLOCK, never per-take)
```sql
CREATE TABLE block_comment (
  id           TEXT PRIMARY KEY,
  owner_id     TEXT,
  block_id     TEXT NOT NULL,
  text         TEXT NOT NULL,
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT,
  FOREIGN KEY (block_id) REFERENCES block(id)  -- cascade via trigger (exact stamp)
);
CREATE INDEX idx_block_comment_block ON block_comment(block_id);
```
> No uniqueness (no repair class). Comment `text` is metadata under sync (server-wins CAS), deliberately not S5. Deleted comments stay visible and resurrectable — until deleted forever: `block_comment` is the SIXTH purgeable kind on the 13j purge road (VX-179; tombstoned rows only, a dead block's comment refuses as a cascade victim, a sealed post refuses — P-VX179-U1-1). Travel across structural ops is the operations layer's (§9), never a trigger's.

### reference — external source material attached to a post (a viewing aid, NOT a knowledge base)
```sql
CREATE TABLE reference (
  id            TEXT PRIMARY KEY,
  owner_id      TEXT,
  container_id  TEXT NOT NULL,
  kind          TEXT NOT NULL CHECK (kind IN ('file','url')),
  name          TEXT,
  url           TEXT,               -- kind='url'
  file_bookmark BLOB,               -- kind='file': security-scoped bookmark — LOCAL-ONLY, excluded from sync payloads
  view_state    TEXT,               -- remembered page/scroll position (JSON)
  position      TEXT NOT NULL,
  created_at    TEXT NOT NULL,
  updated_at    TEXT NOT NULL,
  deleted_at    TEXT,
  FOREIGN KEY (container_id) REFERENCES container(id)
);
CREATE INDEX idx_reference_container ON reference(container_id, position);
```
> Quick Look / PDFKit (page memory; a dragged selection lands as a pool-drag-style copy) / read-only `WKWebView`. Permanently out of scope: EPUB rendering, annotation sync, citation management.

### setting — global/document key-values
```sql
CREATE TABLE setting (key TEXT PRIMARY KEY, value TEXT NOT NULL);
-- seeds: ('default_segmentation','paragraph'), ('major_revision_threshold','0.8'), ('idle_commit_hours','2')
-- NOT seeded (defaults applied at READ time in Queries.ThemeSettings): theme_voice, fan_style, receipt_style
--   (toast · quiet · off, default QUIET), theme_palette, theme_tint, theme_accent_tint (validated hex or ''),
--   savepoint_cadence, daily_journal_book (RETIRED-AS-READ at 13i-e — the designation derives from the
--   'daily' marker; the writers keep the key fresh as a cache), arrival_flash ("1"/"0", default ON — the mode-switch arrival
--   flash, 18l-c U8; read in Queries.AppearanceQueries), hide_owned_default ("0" = SHOW badged — the
--   gatherings/listings/search hide-owned default, Library EXEMPT; 13i-c) and ownership_badges ("1" =
--   on — the badge family toggles as a set; 13i-c).
```
> Settings are synced document semantics (segmentation must match on iOS capture): `sync_version` per §6, upsert-only, never tombstoned. **E2EE constraint (14b): `setting.value` is classified PLAIN under the promise "enum semantics, no prose" — no future setting key may carry user-authored prose; a prose-valued setting must re-open the column's classification.** `container.segmentation_default` overrides per post; `profile='journal'` seeds `one_block`.
>
> **Segmentation / the Return key (the current contract):** fresh-text segmentation is type-time crystallization — while typing new text at the end of a post, each completed paragraph silently becomes a block; the trailing paragraph is an open tail. Bulk entry (paste, import, drop, mobile capture) segments on entry. Once a block exists, a NEWLINE inside it is content (I4). **On the Mac, with the segmentation chip ON, the Return KEY is a structural gesture routed through the one structural door** (`TypedReturn.act`, `Shared/EditorBrain`; the intercept at `EditorTextView.insertNewline(_:)` after the list door): an empty block below at a block's end, a divide at the caret inside its text (single-take in place; fanned → keep-on-top), an empty block above at its start, and in an EMPTY block another empty block below, chaining indefinitely (R-13u4-2); an abandoned empty block stays. ⇧⏎ is the newline that stays inside the block. The chip OFF returns the note to Return-as-content. Crystallization is untouched; the tail opens only from a newline arriving as text. The phone's Return model is its own. Rulings U-1, U-19, R-13u4-2 — archive §7; unruled edges QUESTIONS #92.

### local-only sync machinery (never synced; SyncSpec §3)
```sql
CREATE TABLE sync_outbox (table_name TEXT NOT NULL, row_id TEXT NOT NULL, queued_at TEXT NOT NULL,
  PRIMARY KEY (table_name, row_id));           -- dirty-row SET: coalesces keystroke-rate autosaves
CREATE TABLE sync_state (key TEXT PRIMARY KEY, value TEXT NOT NULL);
  -- keys: 'last_server_seq', 'rekey_in_progress' (device identity lives in the per-store custody record)
CREATE TABLE _sync_applying (applying INTEGER NOT NULL);   -- apply-mode flag; permanent table, normally empty
CREATE TABLE sync_row_seq (table_name TEXT NOT NULL, row_id TEXT NOT NULL, server_seq INTEGER NOT NULL,
  PRIMARY KEY (table_name, row_id));           -- per-row server_seq bookkeeping for seq-ranked repairs
```
Later synced additions: `canvas_layout`, `lens`/`lens_choice` (11a), `purge_intent` (13j), and the 13n-b PRIVATE MARK (v1_25 — THE marker-12→13 lockstep event, `Server/supabase/16_phase13nb_private.sql`): `container.ai_private_at` + `reading.ai_private_at`, nullable PLAIN timestamps (structure only on the wire — that something is marked, never which words), the AI-private fence's store truth (R-13nb-4, re-keyed PER-ASK at 13n-c by VX-163; privacy wins ties, Private ⊥ Owned, gatherings refuse the mark) — see the migrations and SyncSpec §12's lockstep record. **Local-only DERIVED (13o, v1_22–v1_23 — never synced, no mirror, marker untouched): the search-index family** (`search_doc` + the `search_fts` external-content FTS5 table over the `search_text` view + shadows), maintained by the third trigger duty, rebuildable from truth (`Operations.rebuildSearchIndex`/`verifySearchIndex`), registered as `SyncSchema.derivedTables` — subtracted by the completeness walk, KEPT by the plaintext export so the no-lock-in file searches by itself (the 13o §FORK RULINGS); since v1_23 (VX-83) savepoints (`commit_point.text`) are the NINTH kind, listed only under the explicit commits facet (R-13o-6), `search_doc.variant_id` the savepoint doc's own-row parent fact and liveness resolving at QUERY time through variant → block → placement (`notes/plans/fixes/vx-83-search-followup.md`). **Local-only, never synced (13n-b, v1_24 → v1_29 — marker 13 untouched, zero lockstep throughout): the MCP GRANTS family** — per-client × per-scope grant rows (the four rungs), the open-book switch and the activity log, the door's LOCAL truth, decided per call by the pure `Domain/MCPGrantRule` (`notes/plans/phase-13n-b-mcp-door.md`); grown by VX-168 (v1_26: the PER-SETUP KEY pair — `mcp_setup_key`, a copied setup's key by hash until a name presents it, + `mcp_client.setup_key_hash`, the key bound to the name), VX-184 (v1_27: `mcp_comment_author` — a comment's writing client, by comment id, written in the comment's own transaction, so a SUGGEST client may delete only its OWN comments, R-VX188-1; no FK, purge-safe, the export strips it) and VX-246 (v1_28: `mcp_rebind_request` — a setup key waiting for her OK under an approved name, one row per client, the newer replacing the older, the key's hash never the key plus the declared version, dropped by her Allow — which binds it — her Don't allow, a Deny or an adopted library; v1_29: `mcp_comment_author.text_digest` — a comment stays the client's own only while its words are unchanged; NULL, every pre-v1_29 record, reads as unproven); and VX-348 (v1_30: ONE STANDING GRANT ROW PER CLIENT × PLACE — R-VX348-6, upgrade-in-place: a new grant replaces the pair's row on every road, existing duplicates merged to the strongest rung by the local migration, a partial unique index making the store refuse a second standing row; once grants outside the rule); the records are the vx-168 · vx-184 · vx-246 · vx-348 fix files under `notes/plans/fixes/`.


## 9. Operations as a transactional API (the hard core)

Every mutation is one of these, one transaction each, through the operations layer. Text-changing ops update `container.last_touched_at` and churn (§10). Structural ops (divide-W, merge, poolDragCopy, …) stamp `last_touched_at` but never churn. Exact row-level transitions are pinned by the operations test suites. **Standing conventions** (each op inherits them unless it says otherwise): a sealed post refuses every authoring write under it; a locked take guards its BUFFER (edits refuse; branch or unlock); identity-level metadata setters are no-op-guarded (no touch, churn or outbox row when nothing changes); comments and the callout frame TRAVEL to structural successors (below); a `expectedText` precondition that no longer matches refuses as `bufferChangedSinceGesture`. The narrative behind each op — her words, the ladder findings, the PROVISIONAL numbers — is archive §9 under the same name.

**Blocks, variants, savepoints**
- **newBlock(container, text, at)** — INSERT block + variant(working_text=text); set `default_variant_id`; INSERT container_block(chosen=variant, position). Registers structural undo (a tombstone flip; R-13u-3) **except type-time crystallization**, which passes `registeringUndo: false` (not a gesture).
- **autosave(variant, text, charDelta)** — UPDATE `working_text`, `updated_at`; accumulate churn; threshold-cross ⇒ stamp major revision, reset, rebaseline (§10).
- **commit(variant, kind=manual, message?)** — INSERT commit_point(text=working_text). Counts as a major revision. Refused on a locked take and under a seal.
- **Quiet auto-commit occasions** (`kind='auto'`, deduped against the take's last savepoint when the text is unchanged): sealing a post; locking a dirty take; the idle backstop (`idle_commit_hours`, default 2 — `idleAutoCommit(post)`, at most one per idle period); a structural undo about to overwrite a buffer edited since the operation; `closeAutoCommit` when a note with unsaved changes stops being shown (the everyday cadence, 13j); a cross-block compound about to overwrite the takes it edits (`insureTakes`, 13u1); `moveSpanToNewTake`'s pre-move insurance; and the MCP door's `edit_take` bracket — the EIGHTH occasion ("before/after ‹client›'s edit", deduped, +1 ms after-stamp; `notes/MCPSpec.md`). `savepoint_cadence` governs the two CADENCE occasions (close, idle) only; the insurance occasions are always on. (The Fragments-bridge landing occasion retired 2026-09-04.)
- **restoreCommit(variant, commit)** — UPDATE `working_text = commit.text` (old commits remain, I5). A commit may predate a structural op — restoring resurrects the pre-split text into this block while the successor still stands; the editor warns.
- **renameCommitPoint(commit, message?)** — set/clear `message`; nil clears; a no-op writes nothing and earns no receipt; refuses under a seal (checked before the no-op short-circuit); ALLOWED on a locked take (PROVISIONAL, QUESTIONS #121). The snapshot text is immutable; `message` is plain metadata CAS under sync (R-13u3-1).
- **branchVariant(block, fromVariant)** — INSERT variant(parent=fromVariant, working_text COPIED, fan_position=next). *The default gesture.* **newBlankVariant(block)** — the same with `''`.
- **moveSpanToNewTake(variant, span, expectedText)** (R-13u4-4 — MOVE alone) — ONE transaction: (1) a quiet auto savepoint of the current take (LOAD-BEARING: her ruled cover for the stay case); (2) UPDATE the take's `working_text` = buffer minus the span, exactly as selected, no snapping, no trimming (a doubled space at the seam is hers — PROVISIONAL #128); (3) INSERT variant(same block, parent=that take, text=the span, fan END, label NULL) — never chosen, never born locked. ONE structural-undo entry with exact-row redo. Touch + churn as a buffer edit. Refuses: sealed post, locked take, archived/tombstoned take, dead block, stale `expectedText`. I10 untouched (the source keeps its remainder; empty is legal).
- **lockVariant / unlockVariant** — UPDATE `locked`. Locking a dirty buffer first appends one quiet auto commit. Refused under a seal.
- **archiveVariant / deleteVariant** — archive: `status='archived'`; delete: tombstone (must not be any slot's chosen variant — re-point first; the operations-layer check is the ONLY live enforcement, since tombstones are UPDATEs and RESTRICT never fires). Either: if it was the block's last live active variant → refuse (I10; delete the block instead). If it was `default_variant_id` → reassign to the most recently updated active variant.
- **`default_variant_id` lifecycle:** set at `newBlock`; reassigned on delete/archive of the variant it names; never NULL while the block is live (I10 + reassignment). It is the pointer-free representative; `container_block.chosen_variant_id` always wins where a pointer exists.

**The split taxonomy** (OverallModel §7; **one snapping rule everywhere** — plain divide, the ceremony's per-take cuts, `CutPropagation`'s seeding and extract's span edges all consult the Domain `BoundarySnapping`: a cut may fall between any two words and at newlines, word-edge floor, gentle settle onto sentence ends and newlines — S4-22)
- **extract(blockA, span)** — *source survives.* Span must be a boundary-adjacent prefix/suffix of A's active variant. INSERT block B + variant(span); UPDATE A's active variant = remainder (other variants untouched); INSERT container_block(B) adjacent; edge(B derived_from A, 'extract'). A middle span is a divide. Extracting from a FANNED block edits only the chosen take (the other takes keep their span — accepted; the editor may hint).
- **divide(blockA, cut)** — *source consumed.* **Single-variant (in place):** INSERT block C + variant(A[cut:]); UPDATE A's variant = A[:cut]; INSERT container_block(C) after A; edge(C derived_from A, 'divide'). Start/end cuts refuse (`invalidCut`). **Fanned block, the DEFAULT — keep-on-top (U-2, both platforms):** the displayed take is cut into B and C and every OTHER active take rides WHOLE onto B (`KeepOnTopDivide`, composed from divide-W's parking rule; zero new operation); the keep-below mirror is the second preset.
- **divideW(blockA, marked takes + cuts, displayedVariantID?)** — *the ceremony ("Divide choosing takes…").* A is PRESERVED WHOLE (placement released, unmarked takes stay on A as lineage); for each marked take Vi, a first-half variant on new block B and a second-half on new block C; placements B then C where A stood; edges (B derived_from A), (C derived_from A, 'divide'). **Parking:** a take whose cut sits at its very END rides whole into B, at its very START into C — so B's and C's fans are independently sized. Refusals: every take parked at the same end (`divideSideWouldBeEmpty`, I10 at birth); an empty take's cut (`invalidCut`). A parked take keeps its label; `displayedVariantID` anchors each side's chosen/default (nil keeps A's rendered take — PROVISIONAL #91). Reversible by re-pointing at A (`placeBlock`). The sheet's presets: Keep takes on the top block (default) · on the bottom block · Copy takes to both (`divideDuplicating`) · Choose per take… (18f; `notes/plans/use-report-round-2026-09-06.md`).
- **divideDuplicating(blockA, displayedVariant, cut)** — the displayed take's halves seed B and C (each side's chosen + default); every OTHER active take is duplicated WHOLE onto BOTH successors (fresh UUIDs, labels ride, parent trees remapped per copy set, never born locked, commits never copied); A released whole; edges as divide-W; comments copied to both; presentation inherited; archived takes stay on A; touch without churn; ONE undo entry. Start/end cuts refuse. Accepted consequence: a duplicated take chosen on both successors reads twice. Superseded as the default by keep-on-top; survives as the third preset.
- **merge(B, C)** — *mirrors W.* INSERT block A′ + variant(text = chosen(B) + `"\n"` + chosen(C) — **the RENDERING join: exactly one newline, byte-exact, no trimming, R-13u4-3**, on EVERY merge DOOR: the block ▾ menu / ⌘⇧M, the context menu, the palette, the N-way chain, the bulk bars, the ceremony's per-pairing default, the phone's Merge with Previous, Make Block across blocks). **The DELETE keystrokes keep the shipped join** (the seam ⌦/backspace carve and the cross-block compound's mid-paragraph edge-join — `Domain/MergeJoin.swift`'s `MergeJoinRule`). Replace both placements with A′; edges (A′ derived_from B), (A′ derived_from C, 'merge'); B, C released to lineage (stamping `last_container_id`); fans never cartesian-producted; comments from both sides carried; presentation kept only when both agree, else plain. Refuses under a seal; adjacency required.
- **mergeCeremony(B, C, pairings, carries)** — *"Merge choosing takes…"* (S4-23). Each hand-placed pairing mints one joined take (explicit join: newline by default · space · nothing); each carried take rides onto A′ whole; the rest stay with the released sources. A take participates in at most one pairing (1:1, PROVISIONAL). Zero pairings and zero carries refuse (`mergedBlockWouldHaveNoTake`). Everything else as `merge`. Presets: Bring every take (default) · Only the two shown · Pair by hand…; **over three or more blocks the door offers only the first two** (U-16). The no-fan merge stays byte-unchanged.
- **poolDragCopy(P → post, at, includeFan=false)** — INSERT block B + the rendered take (or the whole live fan with archived takes riding, statuses preserved; commits never copied; not born locked; parent tree remapped); INSERT placement at the drop; edge(B derived_from P, 'pool_copy'); comments and presentation copied, `name` never. P stays. Pool→draft is the only copy direction.
- **importDocument(file) / importBook(folder, shelfId?)** (13n-a, 2026-10-09 — the Variorum document format's in-doors; the record `notes/plans/phase-13n-a-document-format.md`, the sitting `phase-13n-sitting-record-2026-10-09.md` R-13n-8/11): the format IS the fan export plus the capture-token header, parsed as `joinRenderedTexts`'s EXACT INVERSE (rows round-trip in the stated domain; any export re-imports whole; refusals are fail-honest with line numbers). A file mints a bookless note in the Pool; a folder mints an unshelved book (subfolders = chapters, digit-aware order; `shelfId` = the drop's context mint). ONE transaction and ONE compound undo entry each — the inverse tombstones exactly what was minted on one stamp, the stamp-keyed redo revives those exact rows (an inverse that tombstones nothing never overwrites the stamp). The in-place text is each block's chosen take AND default; labeled takes join the fan's end unchosen; tags adopt-or-mint by path through the one application road (living books hear them); touch without churn; the E13 name guard preflights. The EXPORT pin stands untouched: no export path writes a row; a file is bulk entry, never reconciled truth.
- **moveBlock(block → container, at)** — UPDATE `container_block.container_id` + position (I2 by the live-unique index). **reorder(block, between A and B)** — `position = FractionalIndex.between(...)`. **placeBlock(block, container, at)** — INSERT a placement for a live block with NO live placement (a released-to-lineage block, a tray restoree); the primitive structural undo emits.

**Deletion, restoration, the tray**
- **deleteBlock(block, requiring: precondition = .none)** — tombstone block + placement; set `last_container_id`; trigger-cascade tombstones variants, comments, edges. `.none` is the ordinary door; **`.emptyWithNothingUnshown(variantID:)`** is the seam-backspace carve's authorization, RE-CHECKED INSIDE the tombstone's transaction (the named variant must be the block's ONE live variant, active, unlocked, empty, under an unsealed post, with no live comment; else `blockCarriesUnshownText` / `bufferChangedSinceGesture`) — a caller-side check would read the editor's deliberately-stale projection. The same precondition rides the structural redo. **The carve's caret lands where the deleted line break was** — at the end of the block before it when the carved block sat after the separator, else at the start of the block after it (VX-290; her report is the ruling, QUESTIONS #33(d) still decides WHICH block goes); Delete Block and archive keep their own landing (the start of the block below, else the end of the block above).
- **restoreBlock(block)** — clear the block's tombstone and those of children carrying the SAME `deleted_at` stamp (cascade victims; independently-deleted rows stay dead); then `placeBlock` into `last_container_id`. A tag application revives only if its tag is live.
- **restoreContainer(container)** — the same exact-stamp rule over placements, their blocks and children, memberships, post tags, references. Rows whose story diverged stay as they are (a block independently revived keeps its current placement; a membership whose reading died stays dead).
- **restoreReading(reading)** (S4-28.2 — readings DO have a restore door) — exact-stamp revival of its chapters and memberships; a membership whose post has since died stays dead; assignments reattach for free; smart readings restore by the flip alone; refuses when live. No undo entry (the door is the recovery). Documented corner: a member post that died AFTER its reading is left out — add it back by hand.
- **Structural undo / redo** — session-scoped, in-memory, structural ops only: divide (all forms), merge (both forms), extract, newBlock, deleteBlock, deleteVariant, archiveVariant, moveBlock, reorder, poolDragCopy, moveSpanToNewTake, **deleteTag** (VX-381: ONE "Delete Tag" entry — the inverse revives the subtree's tag rows with paths REBUILT from the live parent, plus their applications dead on the delete's exact stamp; a live same-path twin refuses `duplicateTagPath` and KEEPS the entry; the redo re-deletes by the delete's own subtree rule on a fresh stamp), the conversions and composites below. Each registration carries its inverse AND an exact-row `redo` built from do-time pre-images (never a re-run — IDs must survive undo↔redo); `register`'s `redo:` is required (nil = deliberately not redoable, and undoing past it ends the redo future). Any new structural act clears the redo future, a rolled-back compound included. Undo and redo EMIT ORDINARY OPERATIONS, so sync never learns they exist. Excluded: text editing (⌘Z stays NSTextView's), commits, locks, tag APPLICATIONS (apply/remove; the tag DELETE registers since VX-381). Doors ⌥⌘Z / ⇧⌥⌘Z (never ⌘⇧Z). A buffer edited since the operation is insured by a quiet auto commit before the inverse overwrites it. Two presses inside one flight refuse the second. **A half runs only after its partner changed something** (VX-246 U2 — VX-276 · VX-277 · VX-119; her own doors and the MCP door's entries alike): an undo that finds its act's result already gone (her undo-less door — Put back, a restore, a rename, her ✓, a lock, the rule editor's Save — or a sync apply) changes nothing and RETIRES it, leaving the other stack as it was (the Mac's door says so as a refusal naming the entry, §12's status seam); a redo re-applies exactly what its undo un-did, parts and stamps included (an entry with several parts moves only the parts its partner moved; a revive revives only rows dead on its own undo's stamp), so it never writes over a change of hers (PROVISIONAL #226: P-VX276-1…4, P-VX277-1; the record `notes/plans/fixes/vx-246-mcp-door-fixes-ai-docs.md`, whose SWEEP TABLE dispositions every registration).

**Posts, seals, extents**
- **lockPost / unlockPost** — auto-commit dirty live buffers, then UPDATE `locked`/`locked_at`. The seal refuses every authoring write under the post (edits, commits, order, chosen variants, comments, presentation, take labels, savepoint names); the post itself may still be archived, deleted, retitled, tagged and added to readings. **`resolveSyncConflict` lands even under a seal** (S5 outranks it).
- **setPostWordTarget(post, words?)** — display/progress only, NEVER a refusal; refuses non-positive; nil clears; no-op guarded; refuses under a seal (PROVISIONAL).
- **saveNoteVersion / restoreNoteVersion / promoteNoteVersion** — whole-note Versions (`notes/plans/post-13l-polish-round.md`): `saveNoteVersion` is a full family copy born archived + sealed from ONE clock read (`archived_at == created_at` IS the version classifier), no title mutation, no `entry_date`; `restoreNoteVersion` is identity-preserving — save the moment of now first, the outgoing blocks take the Delete Now road (tombstone + purge intents, never a raw DELETE), the version's family copied into the SAME container, every version link re-anchored via the classifier; `promoteNoteVersion` unarchives + unseals **and, since VX-372 (VX-383), applies the original note's CURRENT live tags through the one application road — Save Version → Promote ends as Duplicate with Tags does; still no undo entry; mobile-visible through the shared op (P-C-2, QUESTIONS #229)**. Versions ride the note's deletion on its exact stamp; a version's ONE home is Note ▸ Versions (excluded from Library, Archived and every global search by `Queries.versionHistoryPredicate`).
- **divergePostForReading(post, reading)** (13f, W23) — ONE transaction: a `duplicateAsVersion`-shaped copy; its membership at the original's exact slot (position AND `section_id`); the original's membership in THIS book tombstoned (it lives on elsewhere). Curated books only; refuses under a finished book; capacity un-gated (net zero). ONE undo entry; the redo revives the copy through `restoreContainer`'s exact-stamp path. Doors flush the pending buffer first.
- **duplicateAsVersion / promoteLens** — per-block copies carrying comments, presentation AND `block.name`; a `version_of` edge for the former. **Her duplicate is TWO doors since VX-372 (VX-383, 2026-10-17 — `notes/plans/fixes/vx-383-duplicate-note.md`): `duplicateAsVersion(_:tags:)` — Duplicate with Tags APPLIES every live tag the source wears through the one application road (`insertPostTag`), so living books hear the copy exactly as when she tags (seat · bell · capacity · ownership; P-17y-B3-c1's row copy superseded for this door), Duplicate without Tags applies none; ONE undo entry covers the copy and its seats (the container tombstone takes memberships and applications on one stamp, the redo revives them); both declared ONCE in the capability registry (⌘K, File, both `note ▾` menus, the note rows; the shipped inline doors route to with-tags) and every door speaks ONE receipt naming where the copy landed, with "Open ›"; the label "Duplicate as Version" is retired (P-C-1; the bundle QUESTIONS #229). The wire's `duplicate_note` shares the body (`notes/MCPSpec.md`).**

**Readings, chapters, tags, comments, presentation, references**
- **addPostToReading / removePostFromReading / assertReadingAcceptsPosts(reading)** — the gate (missing / wrong kind / locked / at capacity) is a standalone core read run INSIDE the serialized closure so a door can refuse BEFORE minting.
- **Event-driven INTAKE + the judgment ops (13i-b — the sitting record §4/§19/§24; the plan `notes/plans/phase-13i-b-gatherings.md`):** a LIVING book (live · `kind='book'` · readable rule · not finished) hears the APPLYING act only — `applyTag`/`setStarred` through the ONE application road — and seats (`status='member'`, END, unsectioned) or bells (`status='arrival'`) per the pure `Domain/IntakeDecision` table (capacity waits at the door; the `intake_seating` dial, NULL = join quietly; un-tag/un-star are NON-events; insert-only, tombstone-means-decided). CREATION-time backfill seats; RESUME catch-up (restore, un-finish, rule edit) bells. `lockReading` dismisses pending arrivals in its transaction. Judgment: `seatArrival` / `dismissArrival`. AUTO-TAG: `auto_tag_id`'s tag applies on mint-inside AND hand-add; `tagAllMembers` is the bulk door; removing a rule never untags. `saveFilterAsGathering(reading, filter)` mints a gathering (association ∧ filter). *(The outflow's CHOSEN multi-tag redesign is RULED and 13i-c's — an authorized §12 event.)*
- **OWNED, FINISHED, SEALED — the 13i-c op family (the sitting record §2/§5/§6/§18/§20; the plan `notes/plans/phase-13i-c-owned-finished-sealed.md` §3/§5/§6 + its U2 RECORD):** ONE pure consult, `Domain/OwnershipDecision` (an OWNED target + a note membered in another BOOK → the copy-or-move choice; a PLAIN target + a note owned elsewhere → copy only; bookless → a plain add), read by `addPostToReading` and `seatArrival` AFTER the capacity gate (`noteMemberedElsewhere` / `noteOwnedElsewhere` — the refusals that OPEN the ceremony sheet); `shelveInDailyJournalBook` BELLS on a conflict (`.waitingAtDoor`, never a throw). **`setReadingOwned(reading, true)`** — the convert door: every member also membered elsewhere FORKS IN PLACE (a full family copy takes this book's exact slot, tags RIDE the copy, the original's row here tombstoned; LISTED in the confirm); sole members own in place; refuses a gathering and a finished/sealed book; no undo entry. **`false`** lifts exclusivity, members stay. **`copyPostIntoReading`** (COPY IN: the family copy's membership first, then the outflow; one undo entry) · **`movePostIntoReading`** (MOVE IN: every other live row of the note severed — listed; refuses while a severed member sits in a finished book) — each with an `answering:` form for an arrival (the row decided member-class). **The REVIVAL PASS** (`restoreContainer`, `restoreReading`, the bind's redo, `revertDiverge`/`reapplyDiverge`): R2's shape locally — the earliest-created membership stands, a later owned-side row demotes to an arrival, a later plain-side row beside a standing claim is tombstoned; a membership revives into a SEALED book only when its note is sealed. **`sealReading`** — SEALED = Finished + text immutability (EDITION ZERO): shared members forked in place first (fork-free on an owned book), the finish (pending arrivals dismissed — the confirm's N IS the act's set, one shared predicate), `sealed_at = now`, every member sealed on that EXACT stamp (dirty buffers insured); **`unsealReading`** unseals the stamp-matched members AND REOPENS the book with the catch-up (R-13ic-3); `unlockReading` on a sealed book refuses `readingSealed`; a note's own `unlockPost` refuses `noteInSealedBook` while a live sealed book holds it. **`deleteReadingWithNotes`** — the owned book's second delete choice: the book and its member notes on ONE stamp (versions ride); **`restoreReading` returns WHOLE** (stamp-matched member notes revive first, then memberships, then the revival pass, then the catch-up). **`duplicateReading(name, deep)`** — configuration not state (rule, outflow, dial, extents, trait, chapters; born unshelved, open, non-owned); shallow = the same notes, deep = family copies; an owned source duplicates DEEP only; a gathering never duplicates. **`removePostFromReading`** returns whether the note is now bookless ("Release" on an owned book). **`setReadingOutflow(reading, tagIDs)`** — the CHOSEN set (ordered, deduped, every tag live in the book's wing; `[]` = none); `applyAutoTag` applies EVERY outflow tag on mint-inside and hand-add; `tagAllMembers(nil)` = every outflow tag. **`setReadingHideOwned(gathering, Bool?)`** — nil follows `hide_owned_default`. The membership readers (`membershipElsewhere`, the Pool's exclusion, `readingsContaining`) count BOOK rows only, live books only.
- **shelveInDailyJournalBook(post)** — puts the day's entry into THE daily Journal (since 13i-e, DERIVED from the `'daily'` marker — never the setting, which survives only as a written cache) as ordinary membership; an ARCHIVED daily Journal comes back ON EVERY PRESS — before the filing on a fresh pair, and on the decided road too (her post-close ruling 2026-10-03, the 13i-e plan's addendum: "it's fine for it to unarchive when you command J"; open-today kept; §10's "it returns when a day arrives"). NEVER throws: returns `shelved` / `alreadyDecided` / `bookFinished` / `bookAtCapacity` / `wrongKind` / `refused`. Any `reading_post` row for the pair — live OR tombstoned — means the pair is already decided (a headless round never undoes a deliberate removal). **Creates and pins the Journal when none is designated** (or the designation dangles) — curated, `profile:'journal'`, `entry_date` ascending — and ⌘J delegates its whole ensure here; it never replaces a book she designated (a finished, full or smart daily book keeps its own status). A READ-THEN-ACT composite, not one transaction (the tombstoned-row race is recorded, unpinnable without an op-level precondition). Its convergence under sync: SyncSpec §7's daily-Journal keeper repair.
- **createSection / renameSection / deleteSection / reorderSection / assignPostToSection / restoreSection** — CURATED readings only (smart refuse). A locked reading freezes chapter STRUCTURE while rename stays free. `deleteSection` tombstones only the section (memberships keep the pointer; dangle = unsectioned); `restoreSection` is one flip — refuses when live, under a locked reading, or when the section died WITH its reading (restore the reading first). No undo entry.
- **setReadingWordTarget / setReadingMaxPosts** — refuse non-positive and under a locked reading; `word_target` display only; lowering `max_posts` below membership is legal (further adds refuse).
- **convertSmartReadingToCurated(reading, order: nil)** (13c, N38 shape A — PROVISIONAL #46) — ONE transaction: the current assembly materializes as `reading_post` rows in the GIVEN order (nil = stored sort); `kind` → curated; `sort_field` → manual; `query_spec`/`grouping_tag_id` stay on the row — and the rule stays LIVE: **the bound book KEEPS COLLECTING** (the sitting record §14.6; N38-A's stop and the "(collecting)" sibling offer are retired — 13i-b). Refuses non-smart and locked. Undo AND redo; the un-bind leaves NO live row on the reverted gathering (every taken row flips to the dismissal class as it tombstones; hand-removals keep their member-class tombstones) and the redo restores each row AS WHAT IT WAS — ids AND statuses (the 13i-b plan's ladder record).
- **renameTag(tag, newName)** — rewrite `name` + the subtree's materialized `path` in one transaction (under sync, plain CAS per row — worst case a lost rename). **applyTag / removeTag** (post or block) — INSERT/tombstone; `post_tag` targets must be posts.
- **addBlockComment / editBlockComment / deleteBlockComment / restoreBlockComment** — delete is a tombstone; deleted comments visible and resurrectable (`Queries.deletedBlockComments`) — and **purgeBlockComment** is the true-delete road (VX-179): the Delete Now shape (purge intent, the 13j horizon), offered as “Delete forever…” beside Restore in the deleted fold, confirm-each-time; tombstoned comments only; `restoreBlockComment` and the MCP add_comment redo road void pending intents; the purge fence and `restoreCost`'s deleted-comment count are stamp-aware. All writes refuse under a seal (PROVISIONAL #23). **Travel:** extract/divide keep A's and COPY to the minted half; divide-W and divideDuplicating copy to B AND C; merge carries both sides'; poolDragCopy / duplicateAsVersion / promoteLens carry per-block copies. Copies are fresh owner-stamped rows preserving the source's `created_at`; DELETED comments never travel; structural undo needs no extra machinery (reverting a mint cascades the copies).
- **setBlockPresentation / updateBlockPresentation** — identity-level (no-op guard, no touch/churn); the update is a read-modify-write in ONE transaction; refuses under a seal (PROVISIONAL #24). Successors INHERIT the frame; merge keeps it only when both sources agree; duplicateAsVersion/promoteLens copy it with `name`; poolDragCopy copies it (and comments) but never `name` (#24(e), pending). Export maps a callout to a blockquote (a presentation transform only).
- **setBlockName / setTakeLabel** — identity-level metadata; a seal refuses `setTakeLabel`.
- **addReference / removeReference / updateReferenceViewState** — INSERT/tombstone/UPDATE `reference` rows.
- **setJournalTrait(reading, on)** (13i-a — the sitting record §10's per-book settings row; the Collecting-pane face is 13i-e's) — on ⇒ `profile='journal'`, off ⇒ `'book'`; the `'daily'` book refuses (its marker is constitutive — PROVISIONAL, the 13i-a plan §9); a finished book refuses; no-op-guarded. **setDailyJournalBook** MOVES the `'daily'` marker with the designation in one transaction (13i-a ladder M-3 — every other live `'daily'` row demotes to the trait; the stale-bearer merge class closed). **setShelfPinned / Queries.shelfPins** read and write `reading.starred` since 13i-a (starred absorbs pins, the sitting record §7; the `shelf_pins` setting is retired-as-read).
- **The 13i-e op family — BOOK ARCHIVE + the daily Journal as ruled (2026-10-03, `notes/plans/phase-13i-e-daily-journal.md` — the rulings R-13ie-1…4 with her two riders; PROVISIONALs #179):** **`archiveReading`** (a book OR a gathering, the daily Journal included — its one road; ONE row write, a plain book archives alone) · **`archiveReadingWithNotes`** (the OWNED door's second choice: the book's not-yet-archived member notes' `container.archived_at` on ONE stamp; never tombstones, never versions; the op refuses only a gathering — the DOOR offers it on owned books) · **`unarchiveReading`** (the book's flag clears; EXACT-STAMP members return whole; a living book's resume CATCH-UP bells, never quiet seats). Archived semantics: out of the Bookcase/census/counts/catalog, listed under ARCHIVED; AUTO-INGESTION paused in the ONE intake table (`intakeRuns`), VISIBLY (the Collecting pane says so); EXPLICIT adds land (her amendment — no `readingArchived` refusal exists; the pickers mark "(archived)"); an archived gathering assembles EMPTY everywhere (the Pool tuck re-classes); membership stays a FACT (an archived book still homes — and still owns — its notes); the E13 name guard skips archived names; pending arrivals keep waiting; Finished/Sealed/locked orthogonal; duplicate born unarchived; restore-from-Trash returns archived; double archive/unarchive refuse; no undo entry (the door is the recovery). **THE DAILY JOURNAL (§10 built):** the designation DERIVES from the `'daily'` marker (`Queries.dailyJournalBookID` = the keeper's smallest-id pick; the `daily_journal_book` setting RETIRED-AS-READ, kept as a written cache); `deleteReading` AND `deleteReadingWithNotes` refuse it (`dailyJournalCannotBeDeleted`, on the marker, inside the write) — every door shows ARCHIVE in Delete's place on both platforms; `shelveInDailyJournalBook` UN-ARCHIVES an archived Journal on EVERY press (fresh pair: before the savepointed filing — a refused filing still brings it back; decided pair: the un-archive alone, nothing re-filed — her post-close ruling, the addendum), and the ⌘J road speaks a quiet receipt when it returned; `setDailyJournalBook` refuses a non-book and a dead/missing designee (the ladder's two-step guard). Lesson 9's second sentence teaches it (F-U7-2's pin flipped).
- **The 13i-d op family (2026-10-02, `notes/plans/phase-13i-d-bookcase.md` — the rulings R-13id-1…6 + her #169(a)/(b); PROVISIONALs #170–#178):** **shelf ops** (create/rename/glyph/delete/move; `setReadingShelf`; `placeReading`'s one my-order sequence; deleting a shelf returns books to UNSHELVED) · **`ensureWelcomeShelf`** (adopt-by-role, the R5 keeper's key; the seeder mints and shelves the seeded content — since 13s-b the R-13s-37 set: the field guide, sherlock OWNED, the empty starred notes, the disclaimer snippet; the classics gathering and the quicknote now arrive by their restore doors, not the seed) · **the UNION STAR** (one star, one transaction over both stores; `setShelfPinned` routes through it; the Mac's Pin door retired into Star/Unstar; the daily Journal and Quicknotes stay born-starred, R-13id-5) · **wing ops** (mint/rename; DELETE refuses unless empty, naming contents and the bulk road — R-13id-2) · **`moveReadingToWing` / `moveWingContents`** (R-13id-6: members move whole with tags adopting by path, stay-behind memberships severed and LISTED, finished/sealed ride whole, archived ride archived, pending arrivals dismissed-and-said, unshelved landing, source tags without applications tombstoned — the wing ends empty; the daily Journal refuses both doors; NO undo) · **cross-wing undo revivals are OBSOLETE** (`revivalWingScope` — a replay that would cross wings does nothing) · **`lockReading` and non-nil extents REFUSE a gathering** (`wrongReadingKind`; clearing stays legal) · **`seatArrival` seats an ARCHIVED note as an archived member** (her #169(a); intake's automatic seats still never seat one; finishing dismisses every waiter).
- **resolveSyncConflict(variant, losingText, label='conflict')** — INSERT variant(losingText, label) on the same block, same parent, fan's end (S5). Lands under a seal; refuses a dead block (the engine's in-apply rescue skips one silently). ~~applyBridgeLanding~~ retired 2026-09-04 (tag `archive/fragments-bridge-2026-09-04`).


## 12. Views and the UI stance

**Many views over one store is the point** — each is a different traversal that stress-tests a different edge of the model; a view that is tortured to build reveals a weak spot in the model. The load-bearing UI-shaped constraint throughout is P3's read-cheap/edit-focused split. **The binding design records are the plan files** — Phase 13 (`notes/plans/phase-13-ui-design.md`, rulings R1–R94), the pre-13u round, the Act 10 correction round, the use-report rounds (`use-report-round-2026-09-06.md`, `-2026-09-12.md`), 13u3's `phase-13u3-memo-gutter.md`, and the 13u4 restyle. Archive §12 holds the full narrative of every ruling below.

**The current surface (contract):**
- **Two voices, exactly two** — Terminal (leads) and Study — each with tokens AND idioms; light designed first; **dark is a fully black room in both voices under every palette** (R51); all fonts macOS-shipped; **Study is the fresh-store default since 13s-b** (a voiceless store adopts Study; an existing store keeps its voice). A **colour palette** layers UNDER the voice (18g): sixteen presets plus custom hex, the synced `theme_palette` + `theme_tint` + `theme_accent_tint`, replacing only room/wash/accent/take tints/hairline via ONE pure rule (`PaletteDerivation`, WCAG-AA-stepped accent); `default` is each voice's shipped colours. **Appearance** (18j): follow system · light · dark, a LOCAL preference applied once as `NSApp.appearance`. No literal colour outside the token layer (pinned).
- **The sidebar:** Bookcase · Library · Pool · Snippets · Archived (the Bookcase name since 13i-d); the Trash door on the Library masthead. **BOOK ARCHIVE's faces (13i-e, the plan's U2 RECORD + the walk):** the ARCHIVED surface gains its BOOKS group above the notes ("kept, with no countdown" — keep-forever, never a countdown), rows Open · Unarchive · Delete Book… (NEVER Delete on the daily Journal); the archive doors render from ONE table beside Delete on every book/gathering surface — the daily Journal shows Archive IN Delete's place, its State caption §10's own sentence; the OWNED book's door asks with the delete confirm's twin (N = the not-yet-archived member set); the Collecting pane leads with the visible pause while archived; the pickers/chips/Book Panel mark "(archived)"; the receipts say what came back and what waits at Arrivals; ⌘J's comes-back speaks "The Journal is back on the Bookcase." Library = everything, with List and Notes cards carrying a muted time stamp (`TimeStampFace`), a `sort ▾` (edited · created · date · title, direction local) and the day filter (18h). **EVERY stamp speaker hovers the WHOLE fact (VX-351, her R-VX348-1/3 — glances stay calm, the exact time on hover everywhere): one wording brain (`TimeStampFace`) and one hover (`.stampHelp`) across the Library, the info panel and note box (the two former gaps — the panel's fact is the LAST TOUCH now), the Timeline, the search sheet, Arrivals/Archived, the pickers and the MCP pane; the raw-day-key drift copy is dead; the stamp-form setting is VX-389, deferred at her word.** Pool = bookless posts. Snippets = the scraps area (groups as the container noun). ⌘K palette; ⌘N = New Post; Settings (nine panes, searchable) is tag management's home.
- **THE OPEN LIST AND STARRED (VX-283, 2026-10-14/16, `notes/plans/fixes/vx-283-sidebar-library-polish.md` — her VX-285/286/287/288/289 words and her rulings on the ✕, ⇧⌘W, the follow and the fade):**
  - **Room.** The Open list grows down the sidebar to just above the sync footer, floored at 3½ rows (the sidebar's outer scroll carries the rest on a short window). Starred keeps its ~7½ rows. Both scroll bars sit in the list's own margin, clear of every ✕ and ★.
  - **Closing.** View ▸ Close Note **⇧⌘W** closes the shown note's row and lands the pane on the NEXT note in the list, else the previous, else the Library; ⌘W still closes the window. In a window merged into macOS tabs, ⇧⌘W is macOS's Close Window (her "Keep ⇧⌘W, live with it"). View ▸ Close All Notes (and the list's right-click) empties the list and lands on the Library. A row's ✕ or right-click ▸ Close on the note being shown behaves like ⇧⌘W (her "Yes, same as ⇧⌘W"); on any other row it removes only that row. Closing is view-only.
  - **Following.** Each list follows its current row ONLY on her next act (an open, ⇧⌘W, a ✕, Close All, back/forward — her "Only on your next act"). A hand scroll stops it until the next act; a resize never pulls it back; re-selecting the shown note is not an act; each section follows on its own.
  - **Edges.** An edge with more content beyond it fades. The fade is always half a row deep, its strength easing in over the row's own text padding, capped at 0.8 and never fully solid (her "The fade, reshaped").
  - **Reordering (VX-288, the light version).** An Open row drags with its title chip at the cursor. Each row is its own drop (main's per-row road): a 2-pt ring line at the targeted row's top; the drop lands before that row with a short settle; an end zone under the last row reaches the last slot; the dragged row's own place offers nothing. The chip lives only on the Open list's rows. Verified by pins and parity with main's road (synthetic drags cannot reach sidebar drops); her hand check is VX-376.
- **THE LIBRARY'S CONTROLS ROW (VX-175 — her ruling (C), P-U3-5, P-U3c-1):** search · scope / mode · sort · when compose as ONE Layout (never `ViewThatFits`), the field first. It wraps onto a second line only by STABLE widths: the field at its prompt (never its typed text), the sort slot at its widest form, each segmented picker at its natural width. So typing, a sort pick or a search never changes the line count. At the 1240-pt default the row is one line with the panel closed and two with it open, and the info panel is never pushed off. **NARROW WIDTHS (VX-350, built on this row's invariant):** below the two-line widths the field COLLAPSES to a 🔍 button — a width-class decision INSIDE the one Layout, decided at WHOLE points in both passes so placement re-decides nothing — and the open field lives on its own line (open is HER state, never the text, so typing never changes the line count); hidden controls sit off-row; the info panel's floor drops to 200 pt and the LIST gives way, never the panel; no window floor (her call, #233); the record `notes/plans/fixes/vx-348-prelaunch-sweep.md`.
- **Toasts clear the quick-entry band (VX-121):** a toast over the Bookcase or the Library sits above the band the shared `QuickEntryBar` marks, never on it. **The Pool hosts the shared `QuietReceiptLine` at its foot (VX-385, closing VX-355): a receipt-only act from its rows — a duplicate, ⌥⌘Z, ⇧⌥⌘Z, an AI's receipt with its Open › — speaks there under receipt_style quiet; composed only while a receipt shows.**
- **The List's pinned headings in dark (VX-20, her #188(m) "the bands match"):** drawn on the List's surface with a hairline, never a warm grey band across the black room.
- **THE BOOKCASE (13i-d, `notes/plans/phase-13i-d-bookcase.md`; the sitting record §7/§19–§24 is the ruling):** shelves as a mode-row STRIP (one line, edge fade, ⋯ type-to-filter overflow; the names on quiet near-square light-wash chips, the solo'd one filled — librarywalkpolish R-LWP-2, the committed reference `notes/plans/librarywalkpolish-ui-reference.html`; **the strip LEADS with the VIRTUAL "starred" shelf: books-only, the union star, shown always, drop-to-star — R-17y-9, item (s)**); solo on the default shelf · All stacks shelves in strip order; UNSHELVED at the TOP of All under its own collapsible header; Welcome holds the SEEDED content only; new books land unshelved, a context mint lands on the solo'd shelf; drop targets + drag reorder + Move to Start/End; Rename · Set Glyph (one grapheme, monochrome) · Make Default · Delete→unshelved; **the № census** (a quiet POPOVER under its mark — the order menu's twin on ONE masthead-popover idiom, the selected row washed, census solos COMPOSING within a solo'd shelf: 17y (r) + librarywalkpolish R-LWP-1; collapsed by default; each row a SOLO filter: books · gatherings · finished · owned · living · with arrivals); **order ▾** = a–z (default, digit-aware) · last edited (DERIVED locally, never synced) — **my order and hand placing (grips, row drops, Send to Top/Bottom) STEPPED BACK for 0.9.2 at her word (librarywalkpolish R-LWP-4; a stored my-order preference reads a–z, never rewritten; the proper return is VR-120)**; starred floats first under any order; **details** hides row meta AND arrival counts; honest counts ("N notes · M archived"); NO search box, NO time filter (the place/finder boundary). **THE BOOK PANEL:** the collapsible right-side book TOC on every membered note (the switcher atop for shared notes; "appears in N gatherings" with names; Remove/Release; drags over the existing ops with menu twins). **THE WING SWITCHER** (a masthead dropdown; "Wings — each a separate library"): mint · rename · delete-unless-empty · Move Everything to Another Wing (additional wings only); the whole surface re-scopes per wing; the per-item Move/Copy to Wing doors carry R-13ia-1's tag adoption; the lineage door under a cross-wing copy names the wing and at most offers go-to (ruled #166(e)). **ARCHIVED MEMBERS (her #169(a)):** the per-book archived line on the Arrivals idiom (invisible when empty; Unarchive + Remove/Release), archived waiters visible and seatable at the door, the Index never shows them. **The tutorial's books chapter** carries §25's eleven lessons + five rituals (lesson 9's delete-guard sentence withheld until 13i-e ships the guard — P-6).
- **The 17y + librarywalkpolish contract lines (2026-10-05/06 — `notes/plans/17y-sitting-rulings-2026-10-05.md`, the 17y RUN RECORD in `notes/plans/phase-17-standing-fixes.md`, `notes/plans/librarywalkpolish.md`):** a book's ARRIVALS live on the masthead ICON beside its settings gear — calm when nothing waits, present when something does; the ONE word is "Arrivals" everywhere it speaks (R-17y-1/2 — the content-top door line's idiom is retired); a waiting row OPENS the note read-normal, and opening never seats. The Library's card view is named **"Cards"** (item (d)) and **always shows notes**: picking Cards moves the scope to Notes, and a non-Notes scope picked inside Cards returns the view to List (R-LWP-6, generalized at her word). The chapterless group reads **"unfiled"** everywhere (R-17y-4). The app's ONE WING FOLLOWS the focused pane's note on open and on focus, with the quiet "Now in …" receipt (her (f) ruling); cross-wing Open rows wear the wing indicator. A book-row drag presents a TITLE CHIP riding under the cursor (R-LWP-3), and a drop outline lights only where the drop would act (§12's own false-offer rule applied across the headers, the strip names and the starred word).
- **The NOTE mode row: Write · Takes · Read · Lenses · Compare · Blocks · Canvas** (⌘1–⌘7, derived from the one order; **in RELEASE the row is SIX modes ⌘1–⌘6 — Canvas is Debug-only: 17y (p), her "debug-only ratified"; the 17y B2 RECORD, P-17y-B2-7/#184(g)**). **A note FIRST OPENS in WRITE, with per-post MODE memory (local, persistent, per note — S4-20's contract, `notes/plans/phase-13b-make-it-work.md`)** (the earlier Takes-first-open wording was a doc error — VR-122's J-17). Takes = single-column fan work (its article REMEMBERS the row at the top per note for the session; an entry landing outranks the memory when the note's current block changed — 17q). **LENS-AWARE since VX-168 (VX-170, 2026-10-12): the masthead `show ▾` popover filters the board by four lens forms — in X · in A, not in B · X disagrees with Y · X disagrees with the chosen takes (R-VX170-1) — non-matches collapse to one-line rows, a match expands the filter-named + chosen takes, a quiet chip names the active filter, and the pick is SESSION-ONLY per note (R-VX170-2…5; a blank take is an ordinary take in every form, P-VX170-1; the record `notes/plans/fixes/vx-168-mcp-client-secret.md`).** **NOTE-OPEN (R-18l-1, 2026-09-26, 18l U0c — her ruling + #150's provisional refinements): the session's FIRST open of a note shows the START in every mode (superseding the open-at-remembered-caret rule for the note-OPEN act only); an in-session RE-open restores the page she left, never revealing an off-page caret; deep links keep their targets. The binding record is `notes/plans/phase-18l-navigation-feel.md`.** Read carries an in-place `edit · read` switch opening on `edit` (the editable index surface with the `▸ 01` outline column; P3's one live editor through `PaneTextAuthority`) and `read` (the calm page, continuous or paged; a sentence click flips to `edit` at that block through `LandingTarget`). Lenses = the editable multi-column editor, ALL lens machinery's one home. Compare holds Outline. Blocks = the power-user workbench (multi-select, bulk bar, context panel). Canvas = a VIEW on a post or the scraps area (spatial arrangement + the minimal one-take switcher; movement free; the switcher view-local) — **Debug-only since 17y (p): off in Release, the Snippets area's Canvas face and its other doors included.**
- **The BOOK's mode row: Outline · Index · Book · Read** — Index editable in place; Read read-only; **THE BOOK'S DOORS AND PLACE (VX-382, 2026-10-18 — the record `notes/plans/fixes/vx-382-book-view-doors.md`):** every book open door (the headers' and cards' open ↗, Index's "Open in the full editor", the spread's) lands in WRITE at her block with her caret's offset through the ONE landing road (`BookOpenDoor.Landing` → `ShellRouter.adopt(landing:offset:)` + `ModeLanding` → `jump`), forcing Write even with nothing live — never the note's remembered mode (her ruling); the left note box offers "open ↗" in every book mode and "Takes" on Index's live block; Index blocks with takes wear the ⑂N badge opening the in-place Takes sheet over the book (her pending typing written first, the live pane released); Outline → Index carries the live block at her caret (the departing surface never eats the arriving one's reveal); a book surface's caret — and a CLICK into a book note — feeds the note's ONE place memory, so "edit here" and an in-session re-open return to her book place (PROVISIONAL, the bundle #232); the focused note's controls live in the SIDEBAR'S NOTE BOX (three states: none · selected · live), the details gutter retired (18d); the navigator, Index's chapter panel and Read's contents column are draggable leading columns (`SideColumn`) with remembered widths; note lengths remembered per note in a LOCAL-ONLY store.
- **The editor language:** boundaries invisible at rest, dotted seams on a global toggle; the editing indicator a setting (off · outline · background); **comments and callouts render in the whitespace GUTTER outside the text area on every surface, stacked vertically, and the prose column's measure and left edge NEVER move for a decoration** (R-13u3-3, pinned per surface); the inline-tinted comment strips are an opt-in; comment EDITING lives in the panel; a callout's leading glyph is one grapheme; sacred margins; everything visible in an editing surface is editable. Takes presentations: tinted cards, "✓ chosen", ONE live-editor ring, the changing-block wash (default on), the short-block strip, follow-the-scroll in all modes; an empty block in Takes is an empty line. **The live editor's markdown face honours a closer at the caret** (VX-296, her fix (a)): while the caret sits right after the whitespace that would disqualify a closing marker, the span still reads styled, and leaving a trailing space behind un-styles it honestly; only an editor she can type in honours a caret; every non-live reader (the read pages, export, search, ⌘I/⌘B's acts) keeps the flanking rule byte-for-byte — the open edges (the opener, which markers, the acts, a span re-shaped while the caret sits before an inner marker) are QUESTIONS #220. **Write's take panel answers every routed command about a block or a take on ITS block** — or greys it (the nine verbs that cut, join or add blocks) — never Write's caret block beneath the sheet; ⌘⇧T closes it (VX-154; #221). **A comment left unsubmitted in the comments panel by any close but ⎋ is kept for its block and comes back on reopen; keeping never files** (VX-257, her ruling on P-VX179-R2-1; #223 — the Mac; the phone's sheet is VM-18).
- **The two ceremony sheets** — Divide choosing takes · Merge choosing takes — open on a preset row (§9), real prose side by side, the ✂ overlaid on the inter-word gap (18f).
- **Messages carry a KIND on the one status seam — refusal · offer · receipt** — decided at the door; the synced `receipt_style` (toast · quiet · off, quiet by default) governs RECEIPTS ONLY, rendered as a muted line at the bottom bar's trailing end; refusals and offers always toast (18i). **An AI write's line is a RECEIPT that CARRIES a one-press door — "Open ›" — with the session-scoped keyboard road "Show the AI's Last Change" (⌥⌘O) alive past the fade and under receipt_style off (R-13nb-27, her ratification 2026-10-10 — the door does not reclassify the line into an offer).** A door that did nothing speaks a refusal.
- **No popup greets a first open; the app's own asks (updates, the backup folder) wait for days of use and calm moments, and are always answerable in Settings** (R-13r-11/12; the cadence and the rulings are the 13r plan's — `notes/plans/phase-13r-distribution.md`; ruled canon at the 2026-10-04 post-close sitting).
- **FIRST OPEN, THE OFFER AND THE TOUR (13s-b, 2026-10-08, `notes/plans/phase-13s-voice-onboarding.md` — the rulings R-13s-1…42; VX-7):** a fresh store opens with NO popup (the calm-asks line above untouched): the Bookcase, quick entry at its foot (R-13s-3), and the ONE quiet offer line in her approved words with its retire-forever local flag (R-13s-6/13) — press it or ignore it forever. **Study is the fresh-store voice default** (a voiceless store adopts Study; existing stores keep their voice). The sea-glass cards fan (#C2DDD3) is the app's face — ONE icon in every appearance (the dark appearance and the user-chosen tinted style fed the same art), About, the offer mark (VX-177 · VX-192 — the striped V and the jadeite face superseded; the ruled placements stand; no user-switchable colourways at her word). **THE TOUR:** a pure-rule engine with ring + cards and NO dimming ever; the 22 approved frames verbatim (three build-verified adaptations, recorded); an off-target act re-anchors with the road-back line; Help ▸ Take the Tour re-enters any time; the end card's readme aside asks the store whether the readme still exists before speaking. The tour is Mac-only. **A window that OPENS on the Bookcase (launch, unlock, a new window) puts the caret in its quick entry when nothing else in that window holds the keyboard** — decided once, never stealing from a field, a sheet or the tour; arriving back at the Bookcase later is unchanged (VX-326; #224; the back-navigation is VX-332). The capture box keeps its own undo, and a filing ends it (VX-193; #222).
- **THE COMMIT VOCABULARY (13s-b U4 — R-13s-31/32; VX-103):** the app says **commit** everywhere a savepoint was named (Block History “Commits”, Settings ▸ Writing, ⌘/, receipts, the phone — 46 strings, both platforms, the label-fence verified); the sentences that DEFINE commit say “saved moment” (P-U4-1 — her open taste call, QUESTIONS #206); two ruled survivals stand (the tour's and the guide's one exemplar “savepoint” each). **⌘S ALWAYS COMMITS (VX-347, her ruling superseding QUESTIONS #121(b)):** the name field stays, and every way of leaving it but ⎋ FILES the commit (unnamed if nothing was typed) — ⏎, clicking away, typing on (the click that returns is the leave), closing the window, ⌘S again (which files and opens no second field); ⎋ alone is don't-save; the filing commits the take the ask NAMED, never the caret's at leave time; ONE filing per press (the presentation ledger); the rename door stays ⏎-only. One shared seam (`SavepointNameField` + the leave rule + the settle-once box), every host — the record `notes/plans/fixes/vx-348-prelaunch-sweep.md` (P-VX347-1…5, #233).
- **THE SEED SET (13s-b U1b — R-13s-36/37/38/39):** launch = the field guide + sherlock (OWNED) + the empty starred notes + the disclaimer snippet; “journal” and “quicknotes” mint ON DEMAND, lowercase — mint-time defaults only, existing stores never renamed; Encryption Explained is GONE and UNRESTORABLE (door removed); the classics gain a restore door; jekyll's door fully lowercase; the readme placeholder carries her Start Here text with REAL fans (the finished text = VX-105, hers).
- **The BOOK SETTINGS sheet (13i-c U3; the same pane for a book and a gathering)** carries the COLLECTING section as sentences ("Gathers from: …" · "New matches: …" · "Notes written here are tagged: …") with ONE Edit… door into the rule editor (whose auto-tag row is the OUTFLOW CHOOSER — several tags, any, none), a gathering's three-state hide-owned row, and the STATE doors — Finished (the confirm carries §24's "N waiting at the door will be dismissed" only when N > 0), Seal… (the confirm LISTS the notes that fork; "nothing needs copying" on an owned book; sealing finishes too) / Unseal (reopens), Own Its Notes… (the confirm LISTS the copies) / Stop Owning. The mint door requires a rule (the editor inline); a gathering's empty save refuses and offers Delete. **The MEMBERSHIP CHOICE sheet (13i-c U4)** opens from every add road an ownership refusal reaches (the chip, the drops, Manage Notes, the Arrivals arms — Copy in · Move in · Dismiss, with "owned by"/"also in" lines): Copy in / Move in (the severed books listed) or Copy in only, the edit law said at the door. **Delete** asks on every book; an OWNED book offers two choices (book only → the Pool · book and its N notes → the Trash, returning whole). **Duplicate Book…** shallow or with copies (owned: copies only). **Remove from this book** reads **Release** on an owned book; a gathering offers "remove #tag". **The BADGE family** (one switch, `ownership_badges`): the shared mark inside a book (hover names the books), "owned by “X”" outside it (click-through opens the book at the note); the navigator chip reads sealed. The Trash row says "and N notes"; Put back's receipt says it came back whole.
- **This Note's Tray:** Leaving · Archived views with a shared blocks/takes filter; released originals surface per note and behind their successors' lineage doors (the global unplaced-blocks listing is retired as a user surface; `Queries.unplacedBlocks` is the debug net).
- **IMPORT & COPY FULL TEXT (13n-a, 2026-10-09 — the MCP door's Level 0; the plan file is the record):** File ▸ Import… and the Bookcase drop read the Variorum document format (a file → a Pool note; a folder → a book; the drop is a CONTEXT MINT onto the solo'd shelf and lights its outline only where the drop would act); refusals name folder, file and line; receipts carry the counts and ⌥⌘Z, rendered at the main column's page foot on book surfaces (`BookNoteBox.quietReceiptHome` — PROVISIONAL placement rule, the walk's WA-1). **Copy full text** (note ▾ menus + ⌘K; renamed from "Copy for AI" at her review — "I'd rather not have 'for AI' on a button") puts the note on the clipboard in the same format, receipt "Copied full text."; the format's one home is `Domain/VariorumDocument` (the export is its client). Commits and book settings deliberately do not ride the text form — the full-fidelity tier stays 13m's edition (R-13n-8).
- **THE MCP DOOR (Level 2) — authoritative: `notes/MCPSpec.md`, read before touching anything it names (the door, its tools, grants, Settings ▸ MCP, the shared icon, the AI docs — and any operation the wire calls, or Private, Seal, Own).** An AI client reaches the store ONLY through the in-app MCP server, alive only while the app runs with the pane's switch ON; her governing intent: at the EDIT rung the door is broadly AS CAPABLE AS HER AT THE KEYBOARD (R-VX184-1). The rules any session can break WITHOUT knowingly touching MCP stay loaded here: **every AI write is one of §9's operations** with the grant check inside the op's own transaction and ONE ⌥⌘Z entry naming the client (an MCP undo writes back only while the row still reads the act's value, else it quiet-retires its entry — §9); **her pending typing lands first** — before a wire act that meets a take she may be typing in, the door flushes every open note's pending typing ahead of the act, and a wire note delete rides her Delete door's ONE road (`.variorumNotesDeleted`), every pane leaving a dead note for the Library IN PLACE, focus kept (VX-275 · VX-246); **Private, Seal and Own are hers alone** — no MCP road writes `ai_private_at`, `sealed_at` or `owned` (R-VX184-2); **the fence** — the daily Journal's entries, ⌘J entries and anything Private answer only a PER-ASK note grant, and everything unreachable answers ONE byte-identical not-shared shape, so a client can never tell hidden from missing (VX-163); **grants are LOCAL-ONLY, never synced** (§7's family, v1_24→v1_30); **a book rule an AI writes BELLS, never backfill-seats** (a rule write must not expand the writer's own reach — P-13nb-U4-16); **the shared icon reads reach only for the rows DRAWN, never the corpus — and reads NOTHING while no client is approved** (P1; VX-271); **`show_in_app` moves things only while Variorum is frontmost and never queues or raises windows** (R-13nb-23/26g); the VX-258 key narrowing — the pre-public-release gate — shipped at VX-246 and the gate lifted. **THE DOOR'S 2026-10-18 GROWTH (VX-348's urgent trio — the contract lines live in MCPSpec):** `list_wings` lists the wings the client holds a standing wing grant on (a granted EMPTY wing is discoverable — her R-VX348-5), one standing grant row per client × place (R-VX348-6, v1_30), every connection's END says why in Activity (the stop roads included — VX-394's fix), and a write carrying U+0000 is stored stripped with the answer naming how many were removed (VX-357; the digest stays the stored text's). Level 0 is 13n-a's format (the IMPORT & COPY line above); Level 3 (chat) stays deferred.
- **The reference panel** (§7 `reference`), the badge behavior (a corner badge only on fanned blocks), export (a callout → blockquote), the Shortcuts & Dictionary helper, the keyboard family (⌘[/⌘] indent, ⌥⌘[/⌥⌘] back-forward — PROVISIONAL #130; ⌥⌘Z / ⇧⌥⌘Z structural undo/redo; ⇧⏎ in-block newline; the merge chord said on every face from the capability registry).
- **SEARCH — the one finder (13o, 2026-10-07; the rulings R-13o-1…15 + §FORK RULINGS + §U3 RULINGS in `notes/plans/phase-13o-search.md`):** full body-text search over the LIVING corpus (all live active takes, titles + worn display dates by query-time date parse, scraps, comments, names/labels; versions fenced; archived behind one facet; savepoints IN behind the one explicit **`+ commits`** facet — VX-83/VX-72, R-VX83-5/9/10: the chip's word is "commits", lines read "commit · <day>", counts "N commits", and a savepoint NEVER lists without the facet; the Trash deliberately out, VX-93's someday as search INSIDE the Trash), on a local-only derived FTS5 index, accent- and case-folding (the deliberate third sameness rule — the Write/Takes bars keep their pinned pair). The Library field is THE finder wearing direction C's ANSWER SHEET (the band's honest counts + quiet chips, passages grouped under their notes, every "all N ›" a real road — no capped listing anywhere); ⌘K carries passages under its title hits; the **when ▾** door is ONE calendar popover (direction 1, R-VX83-2: the mode row on a day · between days, a voiced month grid, the armed SENTENCE at the foot as the confirmation; NOTHING arms until a day is pressed — P-13o-U2-9 superseded for this door; between days is two presses with the run washing in; `any day` clears); a book's masthead rests as a bare 🔍 expanding to the same engine scoped in place (gatherings searchable through the ONE membership function); `#tag` surfaces the books it flows into, top-ranked with the reason said — and a `#tag` ALONE narrows the Library to the tagged notes as its OWN listing rows (sort ▾ and scope live, the Blocks scope by block-level tags, the archived facet's rows marked; R-VX83-1 superseding P-13o-U2-6), while a plain word NAMING a tag offers it as a one-press chip (`tag: #name ›` — the explicit-tag doctrine, her words on the record); the mode facets (gathering · living · owned · finished · sealed) are facts, never tags; the Library incl. its search is hide-owned-EXEMPT, owned notes badged; wings isolate totally with scraps the one ratified shared room; clicking any passage lands in Write at the block with the match selected and the find bar armed (⌘G steps on) — the needle is the snippet's first CONTIGUOUS matched span (whitespace and ≤2-character non-newline gaps coalesce, kept as written — VX-86 + P-VX83-W2) and the landing rests in the comfort band below the shown bar (VX-85). Search scales ∝ matches, never corpus (P1 pinned). The follow-up run's record: `notes/plans/fixes/vx-83-search-followup.md` (her first-use report; rulings R-VX83-1…10).
- **LIBRARY PORTABILITY (13x; the rulings in `notes/plans/phase-13x-library-portability.md`):** **File ▸ Send Library to Another Mac…** (and its Data Safety twin) writes a FOLDER PAIR — a sealed snapshot + its key file — to a chosen folder, to AirDrop whole; **File ▸ Open Library…** (and the welcome/absent-store/waiting faces) classifies what was picked (a pair · a backup pair · a plaintext export · a keyless file ⇒ the honest refusal), unlocks by the lobby's roads, CONFIRMS, then adopts: the current library and its key files step aside whole into `Previous Libraries/<stamp>/` beside it after an A1-shaped safety copy, the copy lands (its WAL tail included; the picked file is never written — every read runs on a private staged copy), and custody adopts the key that opens the landed file (the collision rule). Settings ▸ Data Safety's **Restore from Backup** lists the backup folder's pairs, each saying which credential opens it (decision 11). **THE RESTORE HOLD (her round-3 ruling):** an adopted library lands HELD — no sync round, flush or rotation ceremony runs until the ONE **Resume Sync** press in the standing banner, which then catches up to the account (the gates read the marker beside the store); a copy never carries the sync key or device identity, so a Mac new to a library enrolls. The live library is never placed in iCloud Drive (the picker's guard). A key file still Apple-wrapped under a Castle account surfaces the follow notice (`castleKeyFileAppleOpenable`). **THE PROTECTION REBUILD (VX-305 → VX-378, 2026-10-14/18; the contract `notes/CastleRules.md`, the walk `notes/plans/vx-266/castle-lifecycle.html`):** the headless core under `Sources/VariorumCore/Protection/` is built and gated to the rules — every library encrypted under its own random key with a key file kept redundant (beside it, in every backup, a sealed copy in the Mac's keychain), twelve words from birth and a passphrase asked, Standard a convenience posture with quiet roads and Castle one promise (no Apple road, ever), one posture at a time (entering takes everything in, leaving hands everything out), the floor "a backup always opens with the passphrase and words you had when you made it", a copy is a copy (Look inside / Make this my library — the latter IS Restore from Backup, a new library with no previous keys), detect-and-say (the notice, never a repair), no migration of pre-design stores (rule 26). **THE OPEN ROAD (VX-306, 2026-10-18 — `notes/plans/vx-306-castle-open-road.md`; a PHASE under the architect shape, her overnight mandate):** the core is LIVE in DEBUG BUILDS ONLY, behind ONE compile-time switch (`ProtectionRoad.newRoadIsLive` — a Debug build on the Mac and the phone, reaching the dev store; Release runs 13x's road byte-unchanged until VX-329): the thirteen production leaves (`App/Variorum/Shared/Protection/` — the data-protection keychain for custody, sync keys and the memory item, iCloud Keychain for the Apple keys, SQLCipher for the library and its copies, the files beside the slot, the catalogue over the folders this design writes), the LOCAL-ONLY `protection_record` table (`v1_31_protection_record` — never synced, the plaintext export drops it, marker 13 untouched), VX-390's library-ID stamp on every custody item and Apple key (Castle entry sweeps this library's silent items and Apple keys by the stamp; the catalogue sweep stays the belt), and the faces: the lobby on `assess`'s roads (the quiet roads at once, the typed roads with rule 1's mirror and the catalogued key files, VX-310's Touch ID button and line), the once-shown words card at creation, rule 3's reminder and the Set a passphrase sheet, rule 21's notice and key-file offer, rule 27's lobby and banner, rule 1's restore receipt, the rule-8 re-makes at every open, and the two copy doors — **Look inside** (a read-only facts sheet over a private byte copy; nothing written, closing forgets) and **Make this my library** (one confirmed door: a new library in the posture of now under the current pair, the previous one whole in Previous Libraries, the restore HOLD kept as the sync gate it is — Settings ▸ Data Safety's Restore list and File ▸ Open Library… (a picked pair is FILED first) are these doors; 13x's adoption flow retires behind them on the new road). The phone opens on the same road (its words card, lobby and rule-27 faces; no Look inside on the phone yet). The words are §7c of the plan, hers at QUESTIONS #234. The server's `key_vault` shape stays VX-307's SyncSpec §12 lockstep (`notes/plans/vx-307-castle-crossings.md`). The 13x landing wording above describes the RELEASE road until VX-329.
- **Capture microsyntax** (R-13u4-1): `{#tag/path}` applies the tag (smart-book rules do the rest), `{t:"…"}` titles; only braced forms parse; tokens disappear (`Shared/CaptureMicrosyntax`, both Mac doors; the phone's face is the mobile catch-up's).

The views the model must support beyond today's surface (side-by-side, swap-and-reread, diff with optional whitespace normalization, infinite scroll, timeline as a Library view mode, the collapsible block index) are capabilities, built functional first; the UI is iterated with the author.


## 14. Resolutions & deltas from the source SPEC

Resolved (source SPEC §14 open questions): 1. single-variant divide in place ✔ · 2. unified `container` ✔ · 3. tagging as two tables with real FKs (deliberate schema delta) ✔ · 4. cascades as triggers; no variant→commit_point cascade ✔ · 5. the sync engine decided up front — hand-rolled row sync; PowerSync-class engines rejected (SyncSpec §1) ✔ · 6. pool-copy scope: active variant by default, `includeFan` from day one ✔ · 7. churn metric: characters, inserts + deletes equal weight ✔ · 8. headings are Markdown text, no column ✔ · 9. `default_variant_id` lifecycle (§9) ✔ · 10. edge directionality: source = descendant ✔ · 11. fractional-index positions, no rebalance ✔. Additional deltas: live-row partial unique indexes everywhere; I10 added; `chosen_variant_id` fallback semantics; the concretized stack.

**The dated delta record (Phase 0 → 13u4) lives in `notes/AppSpecDeltaArchive.md` and, for the pre-split narrative, `notes/AppSpecRulingsArchive.md` §14.** The closeout rule since 2026-09-26: a phase's canon delta lands in this document as a CONTRACT line (what is now true) plus a pointer to the plan file that carries the ruling — never a paragraph of history. Her word 2026-10-14 (VX-341): this section keeps the most recent ~FIVE efforts' entries — always including the most recent MCP effort's — slimmed to contract and provenance; every entry's finals and ladder tallies live in `notes/plans/run-finals-ledger.md`; older entries roll verbatim to the delta archive at each closeout. **Most recent canon deltas — VX-306 (a PHASE under the architect shape, 2026-10-18 — `notes/plans/vx-306-castle-open-road.md`; her kickoff rulings §7 — the standing cast, a five-round ladder cap while MAJORs, the overnight mandate, the three-unit shape, the words drafted from the rules, VX-386 first and VX-390 in U1, the dev store's conversion approved, the Sync/-or-custody slot, her hands for the real store, no `/Applications` refresh; the orchestrator's provisional rulings K1–K7 §7b and the words §7c; units U1a (the production leaves — none existed) · U1b (the lobby on roads, the dev store recreated on rule 26's own road) · U2 (the honest faces) · U3 (the two doors + the phone), each proven by red-on-old pins, a Mac batch under the stage and the orchestrator's walk on the dev store; the ladder CLOSED at round 2 (0B/0M/4m/4N · 0B/0M/3m/3N — every finding fixed red-on-old or ticketed, the round-2 fixes line-by-line checked); the Release check green on every tree):** §12's THE PROTECTION REBUILD line gains THE OPEN ROAD paragraph; CLAUDE.md unchanged. ONE `Sync/` line (the `protection_record` local-only registration, P-VX306-K6); zero `Server/` lines; marker 13 untouched; zero lockstep. The bundle QUESTIONS #234; born VX-406 · VX-409 (Low) · VX-411 (Medium); PR #174. Before it — **VX-348 (a RUN, 2026-10-18 overnight-into-day, `notes/plans/fixes/vx-348-prelaunch-sweep.md` — the PRE-LAUNCH BUG SWEEP, her running list + the today's-road pair + riders + the urgent MCP trio she added mid-run; FOURTEEN members, all Done: VX-347 · VX-351 · VX-350 · VX-357 · VX-349 · VX-338 · VX-339 · VX-384 · VX-385 + riders VX-176 · VX-355 + the trio VX-392 · VX-393 · VX-394 (its code half; the Castle-lock product call hers, Needs Lillian); her kickoff sitting ruled VX-351 live (R-VX348-1…4: hover everywhere, the setting deferred to VX-389, all speakers, the phone's VM-22) and the trio's two shapes mid-run (R-VX348-5 `list_wings`, R-VX348-6 upgrade-in-place); her overnight mandate (rule provisionally; merge in finish order; the LAST merger of 381/382/348 mints the ONE 0.9.8 — THIS run merged LAST and mints) and her own force-push re-writing the kickoff commit's trailer; Fable orchestrated and cold-reviewed, `opus-implementer` at xhigh; FIVE units each red-on-old pinned, batch-verified under coordinator windows and walked (the combined walk rode a REVERSIBLE dev-store swap — the predesign store in, the fresh new-road library back byte-identical, cmp-verified both ways); the done-whens proven by a REAL client live (an empty granted wing found in ONE `list_wings` call, a book created unaided; the U+0000 strip answered `null_characters_removed: 1` with the stored text's digest); the verification verified itself twice (seven hollow mount cells caught by the premise check and re-shaped; the one fixed-leg red live-confirmed REAL — the stop roads wrote no end line — and fixed host-independently); the ladder CLOSED AT ROUND 1 (0B/0M/3m/3n, all dispositioned; VX-338's deletion-safety argument independently re-derived and found sound)):** §7's grants family gains v1_30 (one standing grant row per client × place); §12's MCP DOOR line gains THE DOOR'S 2026-10-18 GROWTH (the contract lines in MCPSpec); §12's commit vocabulary gains ⌘S ALWAYS COMMITS; §12's CONTROLS ROW gains NARROW WIDTHS; §12's Library line gains the EVERY-SPEAKER HOVER; §12's toast line gains the Pool's `QuietReceiptLine`. Zero `Sync/`, custody, `Protection/` or editor-seam lines; marker 13 untouched; zero lockstep (v1_30 is local-only). The ratify bundle QUESTIONS #233; born VX-389 · VM-22 · VX-395 · VX-396 · VX-397 · VX-400 · VX-401 · VX-407 · VX-408 · VX-410 (every one triaged at mint; VX-167 annotated with the night's discriminator evidence); PR #173 (merge commit 8611a7e17). Before it — **VX-382 (a RUN, 2026-10-18 overnight, `notes/plans/fixes/vx-382-book-view-doors.md` — Book view doors & reds, part B of VX-284's split at her 2026-10-17 sitting; members VX-303 · VX-304 · VX-291 · VX-21 · VX-69 · VX-77 · VX-115, all Done; her overnight mandate (rule provisionally; merge in finish order — this run merged SECOND, no release: the ONE 0.9.8 is the LAST merger's) and the night's merge protocol (the fold of main before the ladder; the coordinator's windows); Fable orchestrated at her launch (the plan's Opus-orchestrates line noted, not re-litigated), `opus-implementer`/`opus-reviewer` at xhigh; units U1a (the landing road; rulings R-U1a-1 — the book's caret feeds the note's ONE memory, option A with two guards — and R-U1a-2 — every book door forces Write, her sentence over the brief's sketch) · U1b (the box door + Index takes; finding D-2 — the departing Outline ate the mode-switch's block landing — traced, fixed, class-swept) · U2 (the small fixes; the walk's W-1 — the fold target's overhang took hover but dropped clicks — found and fixed by the button-frame overlay; VX-77 DISMISSED AS HOLLOW, the dark test host, the `.aqua`-pinned luminance scans ending the class; VX-21's premise corrected at R-U2-A's stop clause, the ticket's letter standing as R-U2-A2), each proven by red-on-old pins, Mac batches and both-voices walks; the fold batch green on the combined tree; the ladder CLOSED at round 1 (0B/0M/3m/5n — R1-1 hollow by measurement, R1-2 the click-is-her-place fix, R1-7 the Takes cell's dead zone fixed, both fixes orchestrator-line-checked)):** §12's book mode row gains THE BOOK'S DOORS AND PLACE sentence. Zero `Sync/`, custody or schema lines; the editor-adjacent hunks (the mount bracket, the other-note memory arm, the seed's hers bit) carry Fable line-checks and the stop trio is untouched; marker 13 untouched; zero lockstep. The ratify bundle QUESTIONS #232; born VX-402 · VX-403 · VX-404 · VX-405 (triaged; VX-353 and VX-300 annotated); PR #172. Before it — **VX-378 (a PHASE under the architect shape, 2026-10-16/18 — `notes/plans/vx-378-castle-simplified.md`; the corrector of VX-305 whose NO-GO and simplification sitting it answers; her kickoff cast word, her ladder cap (five while MAJORs), her overnight mandate; her rulings during the phase verbatim in §8 — both secrets at a crossing, the FACTS DIFF, the FLOOR, no key carry at Make this my library, the notice instead of the refusal, and her morning sitting of 2026-10-18 (rules 5, 11, 25 amended; O1-1, O2-1, O2-2, U4-7 ruled); units U1 (the cut) · U2 (the additions) · U3 (the lifecycle proof, fixture-first) · U4 (the world and the soak; stopped at a design find, ruled, resumed, finished by the orchestrator under the budget-death road); the ladder CLOSED at four rounds (0B/0M/2m/3N · 0B/0M/0m/2N · 0B/0M/0m/2N · 0B/0M/1m/1N); the gate GO on the final tree `66f7561e1` — discovery seeds 21–40 and gate seeds 1–20 green in Debug and release, three attempts, two real faults and one checker fault found and fixed red-first):** CLAUDE.md's read-explicitly list gains `notes/CastleRules.md`; §12 gains THE PROTECTION REBUILD line. Zero `Sync/`, `App/`, `Server/` or schema lines; marker 13 untouched; zero lockstep. The bundle QUESTIONS #231; born VX-380 (Low, Parked), VX-386 (Medium, VX-306's first commit), VX-390 (Medium, Pre-launch, VX-306 U1); PR #171 (merge commit aeabdd75b). Before it — **VX-381 (a RUN, 2026-10-18 overnight, `notes/plans/fixes/vx-381-gatherings-tags.md` — Gatherings & tags, part A of VX-284's split at her 2026-10-17 sitting; members VX-250 · VX-240 · VX-241 · VX-249 · VX-247 · VX-111 · VX-194; her #217 words landed byte-for-byte under her overnight mandate (rule provisionally; ONE 0.9.8 by the LAST merger of 381/382/348 — this run merged without a release); units U1 (the doors' words and faces) and U2 (the operations), each proven by red-on-old pins, Mac batches (135/18 · 132/17 · the fix leg's 143/18 + the phone's 23/3) and the orchestrator's both-voices walk; the ladder CLOSED at round 2 (r1 2B/1M/2m/6n — the revived-tag stale-path BLOCKER, the P1 revival-scan BLOCKER, the raw `duplicateTagPath` MAJOR, all fixed and re-verified; r2 0B/0M/1m/2n with the sweep's tag-path predicate + witness seed built by the orchestrator, both legs verified); the orchestrator's rulings P-VX381-1 + R-VX381-A1…A5):** §9's structural-undo list gains `deleteTag` (exact-stamp subtree revival with paths REBUILT from the live parent; "Excluded" now reads tag APPLICATIONS); the shared refusal table gains `duplicateTagPath`'s sentence (both platforms); the gathering mint planner ALLOWS NOT terms (P-VX217-d loosened as she ruled); R98's collect door sets the star through the union-star road (cap-exempt, ONE planner authority with the mint) and speaks the mint family's receipts with the honest archived tail; the shared-note notice counts BOOKS only; `CalmButtonStyle` wears a token-derived disabled face app-wide; the Settings `.opening` arm says "Opening your library…". Zero `Sync/`, custody, schema or editor-seam lines; marker 13 untouched; zero lockstep. The ratify bundle QUESTIONS #230; born VM-21 · VX-387 · VX-388 · VX-391 · VX-398 (pre-existing classes, triaged); PR #170. *(Entries before VX-381 live verbatim in `notes/AppSpecDeltaArchive.md`, each under the heading naming its roll.)*



---

# The 2026-10-18 edition — OverallModel.md and CoreDescription.md as they stood before the VX-419 provenance pass

**Status: CANON, not context-loaded — every ruling, quote and supersession recorded below binds exactly as it did.** The same pass (VX-419) moved the dated asides out of the two other auto-loaded files; their rules are unchanged. Both files byte-verbatim from commit `78afd9d9c`:

---

# Variorum — Overall Model (System Mental Model)

Internalize this before touching tables or code. This is the **how it hangs together** — the conceptual objects, the invariants, and the reasoning that keeps them honest. Concrete DDL, operations, and build detail live in `AppSpec.md`.

---

## 1. The one-sentence model

**The store is a directed graph of text blocks with typed edges.** Blocks are nodes holding alternative texts (variants). Posts and pools are *ordered pointer collections* over blocks; readings are *ordered pointer collections* over posts. Every view is a traversal of this graph — never a bespoke subsystem.

Three framing principles carry the whole design:

- **Rich substrate, lean surface.** The data model is always fully capable; any UI exposes only a chosen subset and lets the rest stay latent. Complexity lives in the store (cheap — rows and edges); restraint lives in the UI. This is how "crisp and usable" and "maximally flexible" coexist without choosing.
- **Pointer religion / non-destructive.** Nothing owns blocks; everything points at them. Mutation never reaches anything the author has decided to keep — including structural operations (split/merge are reversible pointer moves, not destructive rewrites).
- **Coarse, not forensic.** The system preserves *choices and lineage*, never a word-by-word reconstruction of edits. Edges are `(fromBlock, toBlock, type)` — two IDs and a label. If a design ever needs to track *which words moved*, it is out of scope by definition.

## 2. The stored objects (concepts)

- **Block** — permanent identity; holds identity + its variants, nothing else.
- **Variant** — one alternative text for a block's slot. The "fan" is the set of a block's active variants. Variants are **opt-in and rare, not ambient** — most blocks live their whole life with exactly one. Each variant has a single mutable **working buffer** (`working_text`) — the only mutable text in the entire system.
- **Commit** — an append-only savepoint *inside* one variant (variant A can have commits 1, 2, 3). The block's version history.
- **Edge** — a typed block-to-block link: `derived_from` (lineage: divide/merge/extract/pool-copy, outline→draft mapping) and `version_of` (compare relationships, usable between posts).
- **Post** — the entry / blog post / chapter. Does **not contain** blocks — it is an *ordered list of pointers* to them; has entry date, lock, free-floating notes.
- **Pool** — the inspiration holding area; the same container type as a post, so single ownership is enforced uniformly and "scrap" and "finished prose" are one object type.
- **Reading** — a BOOK (membership rows as truth: orderable, chapterable, finishable, sealable, ownable, archivable — 13i-e: kept-but-out-of-view forever, auto-ingestion paused, explicit adds open) or a GATHERING (a saved rule — tags/stars, boolean — assembled at read, holding nothing; evicts when the tag goes, by definition). *The 13i recast (the sitting record §1, stored at 13i-a): "curated/smart" is the superseded spelling; a gathering BINDS into a book in place — same row, intake keeps running.* Intake is EVENT-DRIVEN: it fires on the applying act, never on state; tombstone-means-decided, with a fresh act re-posing a dismissed pair at the door (built 13i-b; AppSpec §9). **Chapters are first-class, reorderable `reading_section` rows within a curated reading; a membership row points at its chapter** (`reading_post.section_id`; dangling ⇒ unsectioned at read time). *Ratified supersession (Phase 13 sittings 1/4, 2026-07-17/18 — the books reversal + R28): the original "sections come from grouping rules, not container objects" line is superseded for curated books — the author wants chapters she can reorder as real things. Sections are still ordered metadata rows a pointer names, never containers of posts; smart readings keep rule-derived sectioning (`grouping_tag_id`).* Supports extent constraints (fixed-length journals — `max_posts`, joined at Phase 13 by the words-based `word_target`) and locking. A post may appear in many readings at once — this asymmetry with blocks is deliberate and is what makes on-demand books work. *(Bend ratified 2026-08-26, built at Phase 13i: an opt-in per-book **Owned** relationship — the author's call, "notes will have to lose a little ground to let books be stronger" — plus required book-level text immutability; the many-readings default is untouched. The same phase adds **wings** — in-store libraries, a level above books; default wing "Home". Design record: the 13i brief.)*
- **Tag** — hierarchical (path-style, e.g. `life/goals/2024`), applied to posts and (cheaply) to blocks. Block tags primarily serve the pool.
- **Reference** — external source material (a file or URL) attached to a post as a *viewing aid* beside the draft. Deliberately not a knowledge object: no transclusion, no annotation sync, no citations — it renders next to your writing, and selected text dragged out of it lands as an ordinary lineage copy.

## 3. The mutability rule (one rule under everything)

**Mutation is local and ephemeral; permanence is explicit and append-only.**

- Each variant's working buffer is mutable, continuously autosaved, with ordinary undo. Nothing else in the system is mutable text.
- **Commit** appends an immutable savepoint. Restoring a commit loads its text into the buffer; committing again appends — never truncates. Commits are deliberate, with six quiet automatic exceptions (kind='auto', visually muted): sealing a post, locking a variant with uncommitted changes (the guard insures what it protects — author decision 2026-07-05), a long-idle dirty buffer (`idle_commit_hours`), a structural undo about to overwrite a buffer edited since the operation (author decision 2026-07-06 — same doctrine: insure what's about to become unreachable) *(a sixth — the Fragments-bridge landing's insurance — RETIRED with the bridge, 2026-09-04)*, and **leaving a note that carries unsaved changes** (Phase 13j, the author's savepoint-cadence ruling — `closeAutoCommit`: one quiet savepoint per edited take when the note stops being shown anywhere, deduped against that take's last commit. This is the everyday cadence her J11 question asked for; the idle timer's default dropped 24 h → 2 h as its backstop, and the ONE `savepoint_cadence` setting governs these two CADENCE occasions only — the other four are insurance and stay on in every mode), **and — THE SEVENTH OCCASION, kept at its ordinal (the retired sixth still counts) — a CROSS-BLOCK EDIT about to overwrite the takes it edits** (her own insurance idea, the 13u item 5 sketch; built as `Operations.insureTakes` at 13u1). *(An EIGHTH joined at the MCP door — the AI's `edit_take` brackets with before/after savepoints; AppSpec §9, `notes/MCPSpec.md`.)* Her reason is the doctrine's own: the gesture MIXES the text-undo and structural-undo worlds, which never interleave by design — the structural rewrite that lands the compound clears the text stack, so the buffer it is about to overwrite has no ⌘Z road afterwards, and one compound entry PLUS these savepoints is what makes the mixing safe. It insures the takes the compound EDITS and deliberately not the blocks it deletes whole (`deleteBlock` preserves them and Put back is real) or releases to lineage (the standing merge preserves both sources whole).
- **Structural undo — and, since Phase 13c, structural REDO** (both session-scoped and in-memory) cover structural operations only — inverses are cheap pointer restores because nothing destroys, and each registration carries its re-apply beside its inverse, so an entry moves between the two stacks and undo↔redo round-trips to the same rows (any new structural act clears the redo future). Command-Z inside a buffer is ordinary text undo; the two stacks never interleave. Redo emits ordinary operations exactly as undo does, so sync knows about neither. (AppSpec §9.)
- **Lock is fully orthogonal to commit** — a reversible guard, not a snapshot. Lock a variant (freeze its buffer; edit by branching or unlocking) or a post (freeze pointer order + chosen variants + forbid new commits). Locking a post auto-commits its live buffers — a consequence, not an equivalence.
- Rejected variants are **hard-deleted** (tombstoned) or **archived** into the block's history view. Deleting whole blocks is cheap; a per-post "deleted blocks" tray is the soft net.
- Branching a variant **inherits** the current buffer's text; a blank/new take is a *different gesture*.

## 4. Data invariants (never break; enforce in Domain/Operations, DB-backed where possible)

- **I1 — Variants never span blocks.** A variant is exactly one block's text. This is *the* invariant rendering rests on: render = concatenate each slot's chosen variant in order. All cross-block relationships are edges, never variants.
- **I2 — Single ownership.** A block is referenced by at most one container (one post or one pool). DB-enforced (unique live `container_block.block_id`).
- **I3 — The chosen variant lives on the pointer, not the block** (`container_block.chosen_variant_id`). The same block can show version A in one reading and version B in another.
- **I4 — Internal newlines are content, not structure.** Pressing return edits a block's text; it is not a split. Block boundaries change only via the explicit structural operations. Different variants of one block may have different internal paragraph structure.
- **I5 — Commits are append-only per variant.**
- **I6 — Lock is orthogonal to commit** — a reversible guard, zero commits.
- **I7 — No nesting.** A multi-paragraph block's variants are whole-span alternatives for the entire block; no sub-fans inside a block.
- **I8 — Posts are edges-only across versions.** No post-level variant resolution, ever. Two article versions = two posts + a `version_of` edge; comparison is a view.
- **I9 — Cross-block relationships are edges, never variants.**

## 5. Performance invariants (as load-bearing as the data ones)

> **P1 — No operation's cost may scale with total document or corpus size — only with viewport + edit size.** (The Apple Notes failure mode, banned.)

- **P2** — All DB I/O is off the main thread; reads never block writes (WAL + reader pool).
- **P3** — Long views are virtualized; only on-screen units render; **only the focused unit is a live editor** (everything else is lightweight read-only text).

P3 and the UX principle "calm default, one block blooms at a time" are the *same architecture* — build "only the focused thing is heavy" once and get both snappiness and calm.

## 6. Sync invariants (architecture settled in `SyncSpec.md`; sync arrives early so mobile journaling works)

- **S1** — All mutations are tiny, append-friendly writes through the operations API — never large-blob overwrites.
- **S2** — Deletes are tombstones (`deleted_at`), not row removal. *(Bent ONLY by the Phase 13j purge design — the author's J1 ruling, the binding text `notes/plans/phase-13j-purge-memo.md` §4f: a tombstone may be physically removed only after every live device on the account has seen the deletion — the horizon — with a content-free purged-ids ledger entry standing in its place for as long as any device could still push the row. Everywhere else, tombstones remain the only delete.)*
- **S3** — IDs are stable random UUIDs; convergence is the sync protocol's job, never the ID scheme's (SyncSpec §9).
- **S4** — Top-level entities carry nullable `owner_id` for future multi-tenant RLS.
- **S5** — The one mutable field (`variant.working_text`) resolves sync conflicts as a **new variant** (conflict-as-variant), never by clobbering.

## 7. The split taxonomy (the hard core, conceptually)

Two distinct operations, not one overloaded "split" — plus the inverse:

- **EXTRACT — source survives.** A boundary-adjacent prefix/suffix leaves the *active variant* to become a new adjacent block with a `derived_from` edge. The source keeps its identity and its entire fan untouched (the other variants never contained that span — nothing to mark). Zero ceremony. This is how a sub-paragraph fan is born (extract the conclusion sentence, fan *that*). A middle span cannot Extract — that's a Divide.
- **DIVIDE — source consumed into ordered successors.**
  - *Single-variant (~95% case):* trivial in-place cut — the source keeps identity as the first half; only the second half is minted. No ceremony.
  - *Multi-variant (rare; the only ceremony in the system):* the cut is placed into each variant to carry through; B's fan = first-halves, C's fan = second-halves (enabling first-half-of-attempt-1 with second-half-of-attempt-3). Unmarked variants aren't cut. **W resolution:** the original block A is preserved whole and referenceable; unmarked variants stay on A as lineage; B and C are minted fresh. Reversible by re-pointing at A. Nobody's five editors disappear.
- **MERGE — mirrors Divide-W.** Combining adjacent blocks mints a fresh block whose active variant is "active-of-B + a newline + active-of-C" *(author ruling **R-13u4-3**, 2026-09-20 — the RENDERING join: the page reads byte-identical before and after the merge, so a merged run keeps every newline inside it; it supersedes the 2026-07-06 single-space join for every merge DOOR, while the two DELETE roads — the seam carve and the cross-block compound's edge-join — keep the shipped join. AppSpec §9's bullet carries the full rule)*, with `derived_from` edges back to both. B and C remain as lineage; fans are **not** cartesian-producted. *(Extended by author ruling S4-23, Phase 13b Stage 4 — **the merge ceremony**: when either side carries a fan, merging opens the W's mirror, and a merge may mint **several** takes on the fresh block — one per hand-placed **＋ pairing** (left half + right half), plus any take **carried whole**; the rest stay with the released sources in lineage as before. This is what makes divide-then-merge round-trip whole: pair 1+1 and 2+2 and the divided block comes back. **The no-cartesian rule above is untouched and is exactly why the ceremony exists — pairing is choosing by hand, never multiplying.** A fanless merge still mints exactly one take, unchanged.)*

Block size: floor is the sentence (or a single word), default is the paragraph, ceiling-less upward; **a cut may fall between any two words and at newlines, snapping to word edges with a gentle settle onto sentence ends and newlines** *(author ruling S4-22, Phase 13b Stage 4 — superseding the earlier sentence/paragraph-only snapping; one rule serves plain divide, the ceremony's per-take cuts, and extract's span edges alike. In the ceremony, a take whose cut parks at its very end rides whole into the first block — the mirror at its start — so B's and C's fans may differ in size and no take is ever left without a legal placement)*. Default segmentation of fresh text is a **document/global setting** (never bound to a UI profile), with journal posts defaulting to one-block-per-entry. **When segmentation fires (author decision):** *type-time crystallization* — brand-new text at the end of a post crystallizes into blocks paragraph-by-paragraph as you type past them (the paragraph still being typed is an open tail, not yet a block); bulk entry (paste, pool-drop, capture) segments on entry. Once a block exists, Enter inside it is pure content forever — crystallization never touches existing blocks, so I4 holds unconditionally.

## 8. Why the stack is what it is (settled; do not reopen)

- **SQLite, rows-as-truth**, via GRDB: full SQL (recursive lineage CTEs, tag subtrees, the 80%-sort), real constraints (single ownership in the DB), local-first speed, a plain exportable file.
- **Operations-as-API:** every mutation is a defined transactional operation — never ad-hoc row edits.
- **History is native to the domain, not bolted on** — commits, fans, and edges are append-only by design; event-sourcing's benefits without its tax. An optional audit log may exist later but is a derived artifact, never truth.
- **Why not documents-as-text-blobs (+ diff-recovered structure):** the foundational rejection, from the original design chat. A blob store must *recover* block identity by diffing, and positional/content diffs guess — reflow a paragraph heavily, merge two, insert a sentence mid-block, and the differ decides a block was deleted-and-recreated rather than edited. One wrong guess severs that block's version history, and persistent per-block identity is the entire foundation (timeline, fans, lineage). The fix is the app's spine: **identity is maintained live during editing** (block IDs as text attributes; the editor reports exact changed ranges), never inferred afterward. Diffing demotes to a view-time feature between two already-identified variants.
- **Why not character-level CRDTs (Automerge/Yjs-class):** character merges of prose produce word-salad; the fan/chosen-variant machinery would still be bespoke on top; history-proportional storage/compute fights P1. Conflict-as-variant is semantically better for prose — a lost race becomes a card in the fan, not interleaved sentences (SyncSpec §1).
- **Why not op-log-as-truth:** full event-sourcing tax to buy back history the domain already owns; fights P1 and row-sync engines.
- **Why not CloudKit / Core Data / SwiftData+CloudKit:** wrong shape for multi-tenant commercial; the integration forbids unique constraints, ordered relationships, restrict-deletes, recursive queries — exactly what this model needs.
- **Why not Rust:** snappiness lives on the client; SQLite is already optimal; SQLite-as-shared-substrate delivers cross-platform reuse without an FFI seam. Only real-time collaboration would justify it — and that's out of scope.
- **TextKit 2 `NSTextView`** editor core (viewport lazy layout = P1's mechanism), SwiftUI chrome. TextKit 2 is also the project's largest external risk — see `notes/TEXTKIT2_NOTES.md`, which is a first-class build companion.

## 9. How to smell a wrong design

- A feature that needs a bespoke subsystem instead of a traversal → the model has a weak spot; fix the model.
- An operation that feels tortured to express → the schema is wrong, not the operation.
- Anything tracking word-level change → out of scope by definition.
- Any UI that must be heavy while unfocused → violates P3; restructure so only the focused unit is live.
- A view that's painful to query is *information*: it's stress-testing an edge of the schema — surface it, don't work around it.
- A trigger that wants domain knowledge (dirtiness, default-variant choice, lock rules, churn) → semantics are leaking into the database. Triggers own exactly three things — tombstone propagation, outbox capture (both since Phase 1), and DERIVED-INDEX capture (13o, author ruling R-13o-4: mechanical text mirroring into the local search-index family — zero domain knowledge in a body, ever; the re-assessment record is the 13o plan's §R-13o-4 RECORD) — and anything more means an operation or the schema is mis-shaped, never that the trigger should grow. Stop and run the re-assessment protocol in the Phase 2 plan (Risks) before writing a line of it.


---

# Variorum — Core Description (Vision)

*A variorum is an edition of a text that preserves its variant readings. That is this app.*

This document is the **why** — the product vision and the author's requirements, in her terms. It should change rarely. The technical shape lives in `OverallModel.md`; the buildable detail lives in `AppSpec.md`.

---

## What it is

A native, premium Apple writing tool. The primary user is the author ("and whoever else has a brain just like mine"). It must serve three modes over **one** model:

- **Daily journaling** — simple; typically one entry = one block; ordering usually by the day written.
- **Blog posts** — many ideas; pull sources and notes to the side; try out alternate paragraphs.
- **Books** — chapter/scale ordering matters most; same paragraph/word/sentence-level editing as blog posts.

The design identity: **find the atomic unit, then build around it.** The unit is the **block**. Nothing owns blocks; everything points at them; every view is a different traversal of the same store. Same non-destructive, pointer-based religion as ClipFarm (video), applied to prose.

## The core feeling

- **Free and dynamic to work with — ideas are never stifled.** Not forensic reconstruction; just keeping choices open as long as wanted.
- **Snappy, always.** Apple Notes lags for seconds past ~10k words in a note; this app must never have that failure mode. Performance is a hard constraint, not a nice-to-have (see AppSpec §4).
- If it's beautiful, bug-free, fast, interesting, and flexible, complexity is acceptable. **This is NOT Pages.**
- Calm default, depth on demand: at rest a document is seamless minimalist prose; the variant machinery is summoned per-block, on request. Complexity lives in the store; restraint lives in the UI.

## What it is not

- **Not a knowledge base.** No transclusion, no shared blocks across posts — that brings management problems the author explicitly rejects. Reuse is copy + lineage edge.
- **Not Pages / not Apple Notes.** Not a generic word processor, not a thousand-notes-click-each-one app.
- **Not collaborative.** No real-time collaborative editing, ever envisioned.
- **Not forensic.** No word-level change tracking anywhere. The system preserves choices and lineage — a family tree, not a court record.

## The pillars (requirements essence)

1. **Blocks with variants ("the fan").** A block is a stored node with permanent identity. It's cheap to fan out many parallel candidate texts for a block — ten versions of a paragraph if wanted — held open side by side, not auto-closed. Each variant has its own little commit history. The floor is a sentence (or a single word), the default a paragraph, the ceiling unbounded (multi-paragraph blocks are important) — **and a block is always its own paragraph on the surface** (block boundaries render as paragraph breaks; no sub-paragraph seams exist; making a block of a sentence promotes it to its own paragraph — clarifier ratified at the Phase 13 sittings, R26/R33, describing shipped behavior, not changing it).

2. **Autosave + deliberate commits, lock orthogonal to both.** Always autosaving; a deliberate "save this version" shortcut appends an immutable savepoint. Lock is a reversible guard, never a snapshot. Posts can be marked complete (and un-marked).

3. **Structure via pointers and tags, never containment.** Posts are ordered pointer lists over blocks. Books are "readings" — **curated ordered books AND smart (tag/query) books, both saved to the shelf** — and **chapters are real, reorderable groupings within a book** (`reading_section` rows a membership points at — still pointers, never containment). *Superseded wording (the Phase 13 sittings' books reversal, R28): the original "a chapter is effectively a tag section" line is reversed; smart readings keep tag-derived sectioning.* Hierarchical tags, applied to posts and (cheaply) to blocks. *(Ratified additions — author, 2026-08-25/26 launch-strategy sitting, designed and built at Phase 13i: **wings** — multiple in-store libraries, a level above books, "a different room in the same house"; the default wing **Home** is undeletable and holds quick notes, the daily Journal book, and the tutorial. And the **opt-in Owned book**, which deliberately bends the notes-in-many-books default for books that want real ownership — her words: "right now the 'Book' concept is just a bit too weak for it to feel useable, so notes will have to lose a little ground to let books be stronger." Both remain pointers underneath; the design record is `notes/plans/phase-13i-smart-book-identity-brief.md`.)*

4. **The split taxonomy.** Extract (source survives; chop a boundary span off painlessly), Divide (source consumed; single-variant is the trivial everyday case; multi-variant is the one deliberate ceremony, with W resolution: the original is preserved whole), Merge (mints fresh, mirrors Divide-W). All reversible pointer moves, never destructive rewrites.

5. **Many views over one store.** Continuous book view, book-scrub (page = a post; 50 entries = 50 pages even if one is 10k words), infinite scroll, timeline, side-by-side (`text | v1 | v2 | text`), swap-and-reread, outline-left/draft-right with derived-from mapping, diff (whitespace optional), folder, canvas/sticky-notes, expand-all-fans. Multiple views is *the point* — each stress-tests a different edge of the model.

6. **The inspiration pool.** A holding area of scattered notes and loose sentences; drag pieces into a draft (copy + lineage, never shared ownership).

7. **Sane sorting.** Sort by when 80%+ of something was edited. Fixing one typo must never reshuffle the library.

8. **Mobile as a smaller surface — but a real one.** Add journal entries and edit existing blocks' active text from iOS. Journal restrictions are a UI profile, never a separate data model — an entry can graduate to a full post with zero migration. *Ratified supersessions (author, 2026-07-25 and 2026-08-03 — the binding record is the gate-sitting section of `notes/plans/mobile-app-plan.md`): the original "no variant/fan gestures there" line is superseded — **takes ARE included on mobile** (R58) — and the interim "smaller than the Mac" framing is superseded in its turn: **mobile is a complete, comprehensive app** ("it should feel basically just as capable as the mac app"), her daily-driver complementary app ("like apple notes on the phone v. computer") that "can't be a very lobotomized version without me missing functionality." Named exceptions, hers: Compare, snippets, and the sticky-note style of editing are not replicated; the ceremonies need no mobile replication — a simpler workaround default stands in (her divide precedent, which then became the Mac's own default), and lens-style surfaces may compromise in shape while keeping the capability. Mobile is its own separately-planned project rather than a numbered phase.*

9. **Commercial someday.** Architecture must stay fast as complexity scales, and the schema is shaped now for a future row-based sync engine and multi-tenant accounts — designed-for now, built later.

## Source material

The full authoritative history lives in `notes/source/`: `REQUIREMENTS.md` (the author's wishes verbatim), `TECHNICAL_DECISIONS.md` (settled commitments with the why-nots), `SPEC.md` (the original holistic spec this project's AppSpec evolved from), `HANDOFF(1).md` (design rationale), the original chat transcript PDF, and **`author-intake-2026-07-25.md`** — her first intake written *from real daily use*, preserved verbatim at her instruction and notable for being an **export from Variorum itself** (the fan-export "Alternates" sections are the app's own format). Its Variorum items are dispositioned row-by-row in `notes/plans/phase-13c-book-forms-and-conversions.md`'s intake ledger.

---

# THE PRE-VX-1161 EDITION OF AppSpec.md (archived verbatim 2026-12-02, before the §9→OperationContracts move; the edition as VX-1141 left it, main merge 1fde016ec)

# Variorum — App Spec

**What this is.** The contract: what is true about the product, its schema, its operations and its surfaces, stated once and plainly. The vision is `CoreDescription.md`; the mental model and invariants are `OverallModel.md`. The reasoning behind every rule here — who ruled it, when, in what words, what it superseded — lives in `notes/AppSpecRecord.md` (the living record, same section numbers, appended at every closeout) and in the plan and fix files this document names. A pointer here reads *(record §N)*, a ruling id (R-…, P-…, U-…, S4-…), a QUESTIONS number, or a file. If code conflicts with this document, align the code or propose a deliberate change; where this document is silent, propose options and never invent behavior.

**Stack.** SQLite via GRDB 7, encrypted at rest with SQLCipher, rows as truth · Swift · a TextKit 2 `NSTextView` editor core · SwiftUI chrome with Observation and swift-dependencies, no TCA · an SPM core package and a thin Xcode app target · macOS first, iOS as a complete companion app (its own project), web someday. Sync is a hand-rolled row-sync protocol over Supabase/Postgres, authoritative in `notes/SyncSpec.md`.

**Sections.** §1–5 architecture · §6–12 conventions, schema, operations, sort, sync, views · §13 build order · §14 how changes land · §15 standing risks · §16 open items.

---

## 1. Development context

One machine is dev and acceptance: the author's M3 Mac on current macOS 27 and Xcode 27. Deployment targets are macOS 26 and iOS 26, with no older-OS support and no availability gating. `swift-tools-version: 6.2`; Swift Testing for all tests. The fast inner loop is `swift test` on the core package. Editor milestones re-verify after each macOS point release because TextKit 2 behavior is version-gated (`notes/TEXTKIT2_NOTES.md`).

## 2. Code architecture

- **`VariorumCore`** (the Swift package) holds everything below the UI: `Models`, `Persistence` (the database stack, migrations, the reader/writer pool), `Domain` (pure rule functions), `Operations` (the transactional API, §9), `Queries` (read-side traversals and observations), `Sync`, `Protection`.
- **The app target** is a thin wrapper: `App/Variorum/Variorum/` (the Mac entry, root composition, `Features/` with one folder per module, `Core/Views` for shared Mac chrome), `App/Variorum/Shared/` (cross-platform brains and faces), `VariorumMobile/`.
- **Pattern.** SwiftUI with `@Observable` view models and swift-dependencies (`@Dependency(\.database)`, `\.date`, `\.uuid`). View models hold projections and IDs, never copies of persisted text, and call operations; domain rules are pure functions; persistence and side effects live in injected dependencies. The editor core is AppKit (`NSTextView` via `NSViewRepresentable`). One feature is one module; cross-feature interaction routes through parent composition (CLAUDE.md states the exact rule).

## 3. Architectural decisions

Settled, with the why-nots in OverallModel §8: SQLite rows as truth via GRDB 7 with code-first migrations; operations as the only API (never ad-hoc row edits); history native to the domain (commits, fans and edges are append-only; an audit log would be derived, never truth); row-based sync designed up front (§11); web someday via WASM SQLite on the same schema.

## 4. Performance architecture

**P1: cost is proportional to what is on screen and what is being edited, never to the size of the document or the corpus.**

- Storage: tiny writes (an edit writes one `variant` row), indexed reads, never the blob. WAL and a connection pool; all database I/O off the main thread (P2).
- Editing: TextKit 2 viewport layout; block IDs ride block ranges as text attributes so edits stay scoped; keystroke cost is bounded by the visible region.
- Rendering: long views virtualize; unfocused units render as lightweight read-only text and only the focused unit is a live `NSTextView` (P3, the same architecture as "calm default, one block blooms").
- An escape hatch exists but is unbuilt: within-post virtualization at 100k+ words.
- Live TextKit 2 geometry is adopted; the stored-estimate scrubber and STTextView are documented fallbacks. Measured per-release deltas live in `notes/TEXTKIT2_NOTES.md` §3.

## 5. Invariants

I1–I9 (data), P1–P3 (performance) and S1–S5 (sync) are defined in OverallModel §4–6. One more is formalized here:

- **I10 — a live block has at least one live variant.** Deleting or archiving a block's last active variant is not a variant operation; it is deleting the block. The operations layer enforces it (`deleteVariant`, `archiveVariant`, the ceremonies' birth checks).

## 6. Conventions

- Primary keys are random UUIDv4 `TEXT`, minted via `@Dependency(\.uuid)`. Timestamps are ISO-8601 `TEXT`. Booleans are `INTEGER` 0/1. `PRAGMA foreign_keys = ON` and WAL.
- Soft delete is a `deleted_at` tombstone (S2). Domain "archive" (`variant.status='archived'`, `container.archived_at`, `block.archived_at`, `reading.archived_at`) is a separate kept-but-out-of-view concept.
- **Uniqueness is scoped to live rows.** Every uniqueness rule is a partial unique index `… WHERE deleted_at IS NULL`, never a bare `UNIQUE`, and every such index has a deterministic apply-time repair rule (SyncSpec §7).
- Top-level entities carry a nullable `owner_id TEXT` for row-level security (S4).
- **Ordering is a fractional-index `TEXT`** (base-62 keys with per-call jitter, the pure `FractionalIndex.between`). Inserts are O(1), depth is unlimited, and no rebalance operation exists. The sort key is always `(position, id)` (SyncSpec §8).
- Every synced table carries `sync_version INTEGER NOT NULL DEFAULT 0`, the server's compare-and-set token. Outbox population is an AFTER INSERT/UPDATE trigger on every synced table, suppressed during remote apply via `_sync_applying` (SyncSpec §3).
- **Cascades are triggers, not `ON DELETE CASCADE`**, because row sync applies records out of order. Local-only RESTRICT guards (`chosen_variant_id`) stay as constraints. Triggers own exactly three things: tombstone propagation, outbox capture, and the mechanical derived-search-index capture (OverallModel §9).
- The table for the domain "commit" is `commit_point`. There is no variant→commit_point cascade: commits become unreachable when their variant is tombstoned and are cleaned up only by the purge design.
- Headings are Markdown text inside a block; there is no heading column.

## 7. Schema (DDL)

> Creation order: `container` and `block` first (circular FKs resolve at DML time), then `variant`, then the rest. Cascades shown as comments are triggers. The current migration set is `Sources/VariorumCore/Persistence/`; the design notes behind each column are record §7.

### block — identity anchors
```sql
CREATE TABLE block (
  id                 TEXT PRIMARY KEY,
  owner_id           TEXT,
  default_variant_id TEXT,            -- representative variant absent pointer context (§9 lifecycle)
  last_container_id  TEXT,            -- powers the per-post "deleted blocks" tray
  name               TEXT,            -- optional handle (v1_6); CAS metadata
  presentation       TEXT,            -- callout frame (v1_9): canonical JSON kind/color/emoji; color is a
                                      -- THEME-TOKEN NAME, never a literal; takes share the frame;
                                      -- malformed JSON reads as plain; CAS metadata, no repair rule
  created_at         TEXT NOT NULL,
  updated_at         TEXT NOT NULL,
  archived_at        TEXT,            -- domain archive
  deleted_at         TEXT,            -- sync tombstone
  FOREIGN KEY (default_variant_id) REFERENCES variant(id) ON DELETE SET NULL,
  FOREIGN KEY (last_container_id)  REFERENCES container(id) ON DELETE SET NULL
);
CREATE INDEX idx_block_last_container ON block(last_container_id);
```

### variant — the fan
```sql
CREATE TABLE variant (
  id                TEXT PRIMARY KEY,
  block_id          TEXT NOT NULL,
  parent_variant_id TEXT,             -- branch/history tree
  working_text      TEXT NOT NULL DEFAULT '',  -- THE mutable buffer; autosaved; conflict-as-variant target (S5)
  status            TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','archived')),
  locked            INTEGER NOT NULL DEFAULT 0,
  label             TEXT,
  fan_position      TEXT NOT NULL,
  created_at        TEXT NOT NULL,
  updated_at        TEXT NOT NULL,
  deleted_at        TEXT,
  FOREIGN KEY (block_id)          REFERENCES block(id),     -- cascade via trigger
  FOREIGN KEY (parent_variant_id) REFERENCES variant(id) ON DELETE SET NULL
);
CREATE INDEX idx_variant_block  ON variant(block_id, status);
CREATE INDEX idx_variant_parent ON variant(parent_variant_id);
```
> `working_text` is the only mutable text in the system and the only field that can produce a sync conflict (S5).

### commit_point — append-only savepoints inside a variant
```sql
CREATE TABLE commit_point (
  id          TEXT PRIMARY KEY,
  variant_id  TEXT NOT NULL,
  text        TEXT NOT NULL,          -- immutable snapshot
  kind        TEXT NOT NULL DEFAULT 'manual' CHECK (kind IN ('manual','auto')),
  message     TEXT,                   -- EDITABLE after the fact (renameCommitPoint, §9); the text never is
  created_at  TEXT NOT NULL,
  FOREIGN KEY (variant_id) REFERENCES variant(id)  -- no cascade: unreachable once the variant is tombstoned (§6)
);
CREATE INDEX idx_commit_variant ON commit_point(variant_id, created_at);
CREATE INDEX idx_commit_created ON commit_point(created_at);  -- the Library day search's savepoint arm
```
> Order by `(created_at, id)`, never a per-variant `seq` (a global seq collides across offline devices). Restoring loads `text` into `working_text`; committing again inserts. No `deleted_at`: commits are unreachable once their variant is tombstoned; physical cleanup is the purge design.

### edge — typed block-to-block relationships
```sql
CREATE TABLE edge (
  id              TEXT PRIMARY KEY,
  source_block_id TEXT NOT NULL,      -- derived_from: descendant; version_of: side A
  target_block_id TEXT NOT NULL,      -- derived_from: ancestor;   version_of: side B
  type            TEXT NOT NULL CHECK (type IN ('derived_from','version_of')),
  origin_op       TEXT,               -- 'divide'|'merge'|'extract'|'pool_copy'|'manual'|NULL
  created_at      TEXT NOT NULL,
  deleted_at      TEXT,
  FOREIGN KEY (source_block_id) REFERENCES block(id),
  FOREIGN KEY (target_block_id) REFERENCES block(id)
);
CREATE UNIQUE INDEX uq_edge_live ON edge(source_block_id, target_block_id, type) WHERE deleted_at IS NULL;
CREATE INDEX idx_edge_source ON edge(source_block_id, type);
CREATE INDEX idx_edge_target ON edge(target_block_id, type);
```
> `derived_from (source, target)` reads "source is derived from target". `version_of` is undirected and stored canonically as `(min(id), max(id))` so two devices converge to one row.

### container — posts and pools (unified so single ownership is enforced uniformly)
```sql
CREATE TABLE container (
  id                     TEXT PRIMARY KEY,
  owner_id               TEXT,
  kind                   TEXT NOT NULL CHECK (kind IN ('post','pool')),
  title                  TEXT,
  profile                TEXT CHECK (profile IN ('journal','blog','book_chapter','generic','pool') OR profile IS NULL),
  entry_date             TEXT,        -- posts (esp. journals): ordering key
  locked                 INTEGER NOT NULL DEFAULT 0,   -- the post-level seal / "complete"
  locked_at              TEXT,
  floating_notes         TEXT,
  segmentation_default   TEXT CHECK (segmentation_default IN ('one_block','paragraph','sentence') OR segmentation_default IS NULL),
  last_touched_at        TEXT,        -- any keystroke (sort: noisy)
  last_major_revision_at TEXT,        -- crossed churn threshold (sort: meaningful) — §10
  word_target            INTEGER,     -- per-POST words TARGET (v1_12): display/progress only, NEVER a refusal
  churn_accumulator      REAL NOT NULL DEFAULT 0,
  baseline_length        INTEGER NOT NULL DEFAULT 0,
  wing_id                TEXT NOT NULL DEFAULT '',  -- '' = the virtual Home wing (R-13ia-2)
  created_at             TEXT NOT NULL,
  updated_at             TEXT NOT NULL,
  archived_at            TEXT,
  deleted_at             TEXT
);
CREATE INDEX idx_container_kind       ON container(kind);
-- the timeline's keyset sort key is (stamp, id) over live rows; the indexes match it exactly
CREATE INDEX idx_container_entry_date ON container(entry_date, id) WHERE deleted_at IS NULL;
CREATE INDEX idx_container_major_rev  ON container(last_major_revision_at, id) WHERE deleted_at IS NULL;
CREATE INDEX idx_container_touched    ON container(last_touched_at, id) WHERE deleted_at IS NULL;
```
> Pool rows leave post-specific columns NULL. The UI calls the scraps area **Snippets** (`kind='pool'` stays the model term) and the bookless-notes surface **Pool**.

### container_block — ordered pointers (ownership + chosen variant)
```sql
CREATE TABLE container_block (
  id                TEXT PRIMARY KEY,
  container_id      TEXT NOT NULL,
  block_id          TEXT NOT NULL,
  position          TEXT NOT NULL,
  chosen_variant_id TEXT,             -- which variant renders here (I3); NULL, tombstoned or archived ⇒
                                      -- fall back to block.default_variant_id at read time (SyncSpec §7 repairs it)
  created_at        TEXT NOT NULL,
  updated_at        TEXT NOT NULL,
  deleted_at        TEXT,
  FOREIGN KEY (container_id)      REFERENCES container(id),
  FOREIGN KEY (block_id)          REFERENCES block(id),
  FOREIGN KEY (chosen_variant_id) REFERENCES variant(id) ON DELETE RESTRICT
);
CREATE UNIQUE INDEX uq_cblock_ownership ON container_block(block_id) WHERE deleted_at IS NULL;  -- I2
CREATE INDEX idx_cblock_order ON container_block(container_id, position);
```
> Rendering a post = walk by `position`, resolve the chosen variant (falling back to the block's default), concatenate `working_text`.

### wing — in-store libraries (v1_18)
```sql
CREATE TABLE wing (
  id           TEXT PRIMARY KEY,
  owner_id     TEXT,
  name         TEXT NOT NULL,            -- duplicate names legal (no natural key — no repair class)
  position     TEXT NOT NULL,            -- switcher order
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT
);
```
> **The Home wing is VIRTUAL (R-13ia-2):** rows here are ADDITIONAL wings only; every `wing_id` pointer (`container`/`tag`/`reading`/`shelf`, each `TEXT NOT NULL DEFAULT ''`) means Home when `''` — undeletable and convergence-proof by construction, no seeded row to race. Wings isolate totally: gatherings assemble, and search/tag listings/Arrivals scope, within ONE wing; the only crossings are the explicit move/copy doors. (record §7)

### shelf — the Bookcase's groupings (v1_18; `reading_section` one level up)
```sql
CREATE TABLE shelf (
  id           TEXT PRIMARY KEY,
  owner_id     TEXT,
  wing_id      TEXT NOT NULL DEFAULT '',  -- '' = Home; shelves are per-wing
  name         TEXT NOT NULL,             -- duplicate names legal
  glyph        TEXT,                      -- ONE grapheme, monochrome (the callout frame's precedent)
  role         TEXT,                      -- NULL | 'welcome' — the seed marker (SyncSpec §7's Welcome keeper's key)
  position     TEXT NOT NULL,             -- strip order = All's stacking order
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT
);
CREATE INDEX idx_shelf_wing ON shelf(wing_id, position);
```
> An ordered named metadata row a pointer names (`reading.shelf_id`) — never a container, never nested. A nil or DANGLING pointer means UNSHELVED (unshelved shows at the top of All, in no shelf's solo). Deleting a shelf returns its books to unshelved and never touches a book.

### reading — books and gatherings
```sql
CREATE TABLE reading (
  id              TEXT PRIMARY KEY,
  owner_id        TEXT,
  name            TEXT NOT NULL,
  kind            TEXT NOT NULL CHECK (kind IN ('book','gathering')),  -- a BOOK holds membership rows as
                                               -- truth; a GATHERING is a saved rule assembled at read
                                               -- (v1_18 migrated curated→book, smart→gathering — the code's
                                               -- older spelling)
  profile         TEXT,                        -- 'journal' (the TRAIT) | 'book' | 'collection' | 'daily' (THE
                                               -- daily Journal's marker) | 'daily_deleted' (DEAD ROWS ONLY —
                                               -- her delete's mark, SyncSpec §7's discriminator; restore
                                               -- normalizes it, a live row never keeps it)
  sort_field      TEXT NOT NULL DEFAULT 'manual'
                    CHECK (sort_field IN ('manual','entry_date','created_at','last_touched','last_major_revision')),
  sort_dir        TEXT NOT NULL DEFAULT 'asc' CHECK (sort_dir IN ('asc','desc')),
  grouping_tag_id TEXT,                        -- section a SMART book by a tag root; a dangling id reads as ungrouped
  query_spec      TEXT,                        -- the v2 RULE: gatherings' assembly + living books' intake
  max_posts       INTEGER,                     -- extent constraint (fixed-length journal)
  word_target     INTEGER,                     -- words TARGET (v1_11): display/progress only, NEVER a refusal
  locked          INTEGER NOT NULL DEFAULT 0,  -- FINISHED: assembly frozen, intake paused, text editable
  wing_id         TEXT NOT NULL DEFAULT '',    -- '' = Home; books never span wings
  shelf_id        TEXT REFERENCES shelf(id),   -- nil/dangling = UNSHELVED
  shelf_position  TEXT,                        -- "my order"; nil = never placed, appends last
  starred         INTEGER NOT NULL DEFAULT 0,  -- the one star (absorbs the retired pin list)
  owned           INTEGER NOT NULL DEFAULT 0,  -- ops enforce; SyncSpec §7's exclusivity repair converges
  sealed_at       TEXT,                        -- SEALED = Finished + text immutability; the exact-stamp unseal key
  hide_owned      INTEGER,                     -- a gathering's toggle; NULL = the global default (SHOW, badged)
  intake_seating  TEXT CHECK (intake_seating IN ('auto','arrivals') OR intake_seating IS NULL),  -- the join dial
  auto_tag_id     TEXT REFERENCES tag(id) ON DELETE SET NULL,  -- RETIRED-AS-READ since v1_20 (stays a synced
                                               -- column — SQLite cannot drop an FK column)
  auto_tag_ids    TEXT,                        -- THE OUTFLOW (v1_20): a CHOSEN, OPTIONAL SET of tag ids as a JSON
                                               -- array, independent of the intake rule; NULL = none; PLAIN under
                                               -- E2EE (ids only)
  archived_at     TEXT,                        -- BOOK ARCHIVE (v1_21): domain archive, kept-but-out-of-view forever
                                               -- (never a step toward deletion); books AND gatherings; auto-ingestion
                                               -- pauses while set, explicit adds stay open; PLAIN (a timestamp)
  lanes           TEXT,                        -- LANES (v1_39): a gathering's ordered rule-made groups as canonical
                                               -- JSON [{name?, rule}] in the v2 grammar; NULL = none, malformed reads
                                               -- as none; gatherings only (ops enforce); ENCRYPTED under E2EE (a
                                               -- lane's name is her words); CAS metadata — the later edit wins whole
                                               -- (notes/plans/vx-1085-execution-plan.md)
  created_at      TEXT NOT NULL,
  updated_at      TEXT NOT NULL,
  deleted_at      TEXT,
  FOREIGN KEY (grouping_tag_id) REFERENCES tag(id) ON DELETE SET NULL
);
```
> **A GATHERING REQUIRES A RULE (R-13ic-4):** the mint and the rule write refuse a NULL `query_spec` on a gathering (`gatheringRequiresRule`); a gathering with NO rule — reachable only as a Trash restoree — assembles EMPTY everywhere (the malformed rule's closed reading). A BOOK's NULL rule stays "collects nothing by itself".
> `query_spec` holds the **v2 rule grammar** (`Domain/RuleGrammar.swift` — a boolean tree of tag-by-ID and star terms: subtree matching, renameTag-proof, dead terms match nothing; v1 specs migrated with legacy profile/date terms GRANDFATHERED — still parsed and evaluated, never malformed; a NULL is no rule, malformed fails closed per consumer). `profile='daily'` is THE daily Journal's marker (the mint stamps it, `setDailyJournalBook` moves it, SyncSpec §7's keeper keys on it); `'journal'` is the TRAIT every deliberate notebook door mints. (record §7)

### reading_post — curated membership (a post may live in MANY readings)
```sql
CREATE TABLE reading_post (
  id          TEXT PRIMARY KEY,
  reading_id  TEXT NOT NULL,
  post_id     TEXT NOT NULL,                   -- container.id where kind='post'
  position    TEXT NOT NULL,
  section_id  TEXT REFERENCES reading_section(id),  -- which CHAPTER (v1_10); a DANGLING pointer reads as UNSECTIONED
                                               -- (deleting a chapter never rewrites memberships; no sync repair)
  status      TEXT NOT NULL DEFAULT 'member'
                CHECK (status IN ('member','arrival')),  -- an ARRIVAL is intake's bell — synced, visible, NEVER
                                               -- counted/listed/worded as membership (every member-reader
                                               -- filters status='member'). Tombstoned 'arrival' rows are the
                                               -- DISMISSAL-RECORD class (a judged dismissal, finishing's sweep,
                                               -- an un-bind's residue, the wing mend's frozen loser); sweeps
                                               -- honor ANY row, while a FRESH applying act re-poses a
                                               -- DISMISSED pair at the door (never seated) and a removed
                                               -- MEMBER stays decided
  arrival_provenance TEXT,                     -- why-it-waits (v1_37): canonical sorted-key JSON
                                               -- {kind, client?, reason?, tag?, after?, at?} stamped by EVERY
                                               -- road that mints, re-poses or demotes-to an arrival (nine open
                                               -- kinds); carried on seat; NULL/malformed = pre-dates the stamp
                                               -- (the face shows since-when only); ENCRYPTED under E2EE (an
                                               -- AI-authored reason is prose; kind and client ride inside the
                                               -- sealed value)
  pinned_at   TEXT,                            -- PINNED (v1_37): member rows only in practice; floats the note
                                               -- above the book's sort everywhere the order renders; PLAIN
                                               -- (a timestamp)
  created_at  TEXT NOT NULL,
  deleted_at  TEXT,
  FOREIGN KEY (reading_id) REFERENCES reading(id),
  FOREIGN KEY (post_id)    REFERENCES container(id)
);
CREATE UNIQUE INDEX uq_reading_post_live ON reading_post(reading_id, post_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_reading_post_order ON reading_post(reading_id, position);
CREATE INDEX idx_reading_post_post  ON reading_post(post_id);
```
> Deliberate asymmetry with `container_block`: blocks are singly owned; posts are non-exclusively pointed at — that is what makes on-demand books work. The opt-in per-book **Owned** relationship bends this for books that want it, enforced operations-side with an apply-time repair, never a schema containment (`notes/plans/phase-13i-smart-book-identity-brief.md`).

### reading_section — real chapters: ordered, reorderable groupings within a CURATED book (v1_10)
```sql
CREATE TABLE reading_section (
  id           TEXT PRIMARY KEY,
  reading_id   TEXT NOT NULL,
  name         TEXT NOT NULL,                  -- duplicate names legal (no natural key — no repair class)
  position     TEXT NOT NULL,
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT,
  FOREIGN KEY (reading_id) REFERENCES reading(id)  -- cascade via trigger (exact stamp)
);
CREATE INDEX idx_reading_section_order ON reading_section(reading_id, position);
```
> A chapter is an ordered metadata row a membership points at — never a container of posts, never nested. Smart readings refuse sections (their sectioning is `grouping_tag_id`).

### tag — hierarchical, path-style
```sql
CREATE TABLE tag (
  id         TEXT PRIMARY KEY,
  owner_id   TEXT,
  parent_id  TEXT,
  name       TEXT NOT NULL,
  path       TEXT NOT NULL,                    -- materialized 'life/goals/2024' — the ONE deliberate denormalization;
                                               -- renameTag rewrites the subtree's paths
  wing_id    TEXT NOT NULL DEFAULT '',         -- '' = Home; a cross-wing move/copy ADOPTS the destination's
                                               -- same-path tag's id (R-13ia-1)
  color      TEXT,                             -- a THEME-TOKEN name (v1_39): sea·clay·ochre·plum·slate·rose;
                                               -- NULL/unknown reads as no colour; PLAIN (a token, never words);
                                               -- CAS metadata (R-1085-4)
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (parent_id) REFERENCES tag(id)
);
CREATE UNIQUE INDEX uq_tag_path_live ON tag(wing_id, path) WHERE deleted_at IS NULL;  -- the vocabulary is
                                               -- PER-WING; the same path in two wings = legal twins
CREATE INDEX idx_tag_parent ON tag(parent_id);
```

### post_tag / block_tag — tag application (two tables, real FKs)
```sql
CREATE TABLE post_tag (
  id          TEXT PRIMARY KEY,
  tag_id      TEXT NOT NULL,
  post_id     TEXT NOT NULL,                   -- container.id (kind='post' enforced in operations)
  created_at  TEXT NOT NULL,
  deleted_at  TEXT,
  FOREIGN KEY (tag_id)  REFERENCES tag(id),
  FOREIGN KEY (post_id) REFERENCES container(id)
);
CREATE UNIQUE INDEX uq_post_tag_live ON post_tag(tag_id, post_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_post_tag_tag  ON post_tag(tag_id);
CREATE INDEX idx_post_tag_post ON post_tag(post_id);

CREATE TABLE block_tag (
  id          TEXT PRIMARY KEY,
  tag_id      TEXT NOT NULL,
  block_id    TEXT NOT NULL,
  created_at  TEXT NOT NULL,
  deleted_at  TEXT,
  FOREIGN KEY (tag_id)   REFERENCES tag(id),
  FOREIGN KEY (block_id) REFERENCES block(id)
);
CREATE UNIQUE INDEX uq_block_tag_live ON block_tag(tag_id, block_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_block_tag_tag   ON block_tag(tag_id);
CREATE INDEX idx_block_tag_block ON block_tag(block_id);
```
> Post-level tags drive the main UI; block-level tags primarily serve the scraps area. "Everything tagged X" UNIONs the two.

### block_comment — working notes on a block (v1_8; per-BLOCK, never per-take)
```sql
CREATE TABLE block_comment (
  id           TEXT PRIMARY KEY,
  owner_id     TEXT,
  block_id     TEXT NOT NULL,
  text         TEXT NOT NULL,
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL,
  deleted_at   TEXT,
  FOREIGN KEY (block_id) REFERENCES block(id)  -- cascade via trigger (exact stamp)
);
CREATE INDEX idx_block_comment_block ON block_comment(block_id);
```
> No uniqueness (no repair class). Comment `text` is metadata under sync (server-wins CAS), deliberately not S5. Deleted comments stay visible and resurrectable — until deleted forever: `block_comment` is the SIXTH purgeable kind on the purge road (tombstoned rows only; a dead block's comment refuses as a cascade victim; a sealed post refuses). Travel across structural ops is the operations layer's (§9), never a trigger's.

### reference — external source material attached to a post (a viewing aid, NOT a knowledge base)
```sql
CREATE TABLE reference (
  id            TEXT PRIMARY KEY,
  owner_id      TEXT,
  container_id  TEXT NOT NULL,
  kind          TEXT NOT NULL CHECK (kind IN ('file','url')),
  name          TEXT,
  url           TEXT,               -- kind='url'
  file_bookmark BLOB,               -- kind='file': security-scoped bookmark — LOCAL-ONLY, excluded from sync payloads
  view_state    TEXT,               -- remembered page/scroll position (JSON)
  position      TEXT NOT NULL,
  created_at    TEXT NOT NULL,
  updated_at    TEXT NOT NULL,
  deleted_at    TEXT,
  FOREIGN KEY (container_id) REFERENCES container(id)
);
CREATE INDEX idx_reference_container ON reference(container_id, position);
```
> Quick Look / PDFKit (page memory; a dragged selection lands as a pool-drag-style copy) / read-only `WKWebView`. Permanently out of scope: EPUB rendering, annotation sync, citation management.

### setting — global/document key-values
```sql
CREATE TABLE setting (key TEXT PRIMARY KEY, value TEXT NOT NULL);
-- seeds: ('default_segmentation','paragraph'), ('major_revision_threshold','0.8'), ('idle_commit_hours','2')
-- NOT seeded (defaults applied at READ time in Queries.ThemeSettings / Queries.AppearanceQueries): theme_voice,
--   fan_style, receipt_style (toast · quiet · off, default QUIET), theme_palette, theme_tint, theme_accent_tint
--   (validated hex or ''), savepoint_cadence, daily_journal_book (RETIRED-AS-READ — the designation derives
--   from the 'daily' marker; the writers keep the key fresh as a cache), arrival_flash ("1"/"0", default ON — the mode-switch arrival flash),
--   hide_owned_default ("0" = SHOW badged — gatherings/listings/search, Library EXEMPT), ownership_badges
--   ("1" = on — the BOOK marks: the in-book shared mark and the owned-by chip; VX-934) and ai_marks
--   ("1" = on — the shared-with-AI icon and the Private eye; VX-934).
```
> Settings are synced document semantics (segmentation must match on iOS capture): `sync_version` per §6, upsert-only, never tombstoned. **E2EE constraint: `setting.value` is classified PLAIN under the promise "enum semantics, no prose" — no future setting key may carry user-authored prose; a prose-valued setting must re-open the column's classification.** `container.segmentation_default` overrides per post; the journal one-block seed is RETIRED — a journal note inherits the global default, and a one-time launch pass cleared the seeded overrides (VX-799, `notes/plans/fixes/vx-805-journal-cluster.md`).
>
> **Segmentation / the Return key:** fresh-text segmentation is type-time crystallization — while typing new text at the end of a post, each completed paragraph silently becomes a block; the trailing paragraph is an open tail. Bulk entry (paste, import, drop, mobile capture) segments on entry. Once a block exists, a NEWLINE inside it is content (I4). **On the Mac, with the segmentation chip ON, the Return KEY is a structural gesture routed through the one structural door** (`TypedReturn.act`, `Shared/EditorBrain`; the intercept at `EditorTextView.insertNewline(_:)` after the list door): an empty block below at a block's end, a divide at the caret inside its text — a caret INSIDE a word divides at that word's start so the whole word rides down, and where that word starts the block the block is pushed down with an empty block above (VX-806); single-take in place, fanned → keep-on-top —, an empty block above at its start, and in an EMPTY block another empty block below, chaining indefinitely; an abandoned empty block stays. ⇧⏎ is the newline that stays inside the block. The chip OFF returns the note to Return-as-content. Crystallization is untouched; the tail opens only from a newline arriving as text. The phone's Return model is its own. (U-1, U-19, R-13u4-2, VX-806; unruled edges QUESTIONS #92.)

### local-only sync machinery (never synced; SyncSpec §3)
```sql
CREATE TABLE sync_outbox (table_name TEXT NOT NULL, row_id TEXT NOT NULL, queued_at TEXT NOT NULL,
  PRIMARY KEY (table_name, row_id));           -- dirty-row SET: coalesces keystroke-rate autosaves
CREATE TABLE sync_state (key TEXT PRIMARY KEY, value TEXT NOT NULL);
  -- keys: 'last_server_seq', 'pull_stage' (the pull stage's header) (device identity is this device's section
  --   in the protection record, chosen by DeviceMemory; VX-329 retired 'rekey_in_progress' with the rotation era)
CREATE TABLE _sync_applying (applying INTEGER NOT NULL);   -- apply-mode flag; permanent table, normally empty
CREATE TABLE sync_row_seq (table_name TEXT NOT NULL, row_id TEXT NOT NULL, server_seq INTEGER NOT NULL,
  PRIMARY KEY (table_name, row_id));           -- per-row server_seq bookkeeping for seq-ranked repairs
CREATE TABLE sync_pull_stage (table_name TEXT NOT NULL, row_id TEXT NOT NULL, server_seq INTEGER NOT NULL,
  payload TEXT NOT NULL, PRIMARY KEY (table_name, row_id));  -- v1_32: a pull's downloaded, not-yet-applied rows; an
                                               -- interrupted round resumes from it, the apply that moves the cursor
                                               -- empties it; the export drops it
                                               -- (notes/plans/fixes/vx-494-catchup-hang.md)
```
**Later SYNCED additions** (each a SyncSpec §12 lockstep event; the migrations are the DDL): `canvas_layout`, `lens`/`lens_choice`, `purge_intent`, the PRIVATE MARK (v1_25, marker 13 — `Server/supabase/16_phase13nb_private.sql`): `container.ai_private_at` + `reading.ai_private_at`, nullable PLAIN timestamps (structure only on the wire — that something is marked, never which words), the AI-private fence's store truth (privacy wins ties, Private ⊥ Owned, gatherings refuse the mark), and LANES + TAG COLOUR (v1_39, marker 16 — `Server/supabase/19_vx1085_lanes.sql`, the deploy HELD for the author's window): `reading.lanes` (ENCRYPTED) + `tag.color` (PLAIN).
**LOCAL-ONLY DERIVED, never synced** (no mirror, marker untouched; rebuildable from truth): **the search-index family** (v1_22–v1_23: `search_doc` + the `search_fts` external-content FTS5 table over the `search_text` view + shadows), maintained by the third trigger duty, rebuildable from truth (`Operations.rebuildSearchIndex`/`verifySearchIndex`), registered as `SyncSchema.derivedTables` — subtracted by the completeness walk, KEPT by the plaintext export so the no-lock-in file searches by itself; savepoints (`commit_point.text`) are the NINTH kind, listed only under the explicit commits facet, `search_doc.variant_id` the savepoint doc's own-row parent fact and its liveness resolving at QUERY time through variant → block → placement. **LOCAL-ONLY, never synced and NOT derived — the MCP GRANTS family, the door's only local truth** (v1_24 → v1_33): per-client × per-scope grant rows (the four rungs; note · book · gathering · wing — VX-549), the open-book switch and the status dials (`show_dial` — VX-676; `trail_dial` — VX-874), the activity log, the per-setup key pair (`mcp_setup_key` — a copied setup's key BY HASH until a name presents it — + `mcp_client.setup_key_hash`, the key bound to the name), `mcp_comment_author` (a comment's writing client by comment id, written in the comment's own transaction; no FK, purge-safe, the export STRIPS it; + `text_digest` — a comment stays the client's own only while its words are unchanged; NULL reads as unproven), `mcp_rebind_request` (a setup key waiting for her OK under an approved name, one row per client, the newer replacing the older; the key's HASH never the key, plus the declared version), and ONE standing grant row per client × place (a partial unique index; a new grant replaces the pair's row) — the door's LOCAL truth, decided per call by the pure `Domain/MCPGrantRule` (`notes/MCPSpec.md`; the records are the vx-168 · vx-184 · vx-246 · vx-348 fix files under `notes/plans/fixes/`). **The `protection_record` table** (v1_31) is local-only too (the plaintext export drops it). (record §7)


## 8. Cardinality summary
```
reading ──< reading_post >── container(kind=post)      many-to-many, non-owning (on-demand books)
reading ──< reading_section                            chapters: ordered groupings within a book
reading_post ──> reading_section (section_id)          a membership points at its chapter; dangling ⇒ unsectioned
container(post|pool) ──< container_block >── block     ONE live container per block (owning)
block ──< variant                                      one block, many variants (the fan)
block ──< block_comment                                working notes on a block, never per take
variant ──< commit_point                               append-only savepoints
variant ──> variant (parent_variant_id)                history/branch tree
block ──< edge >── block                               derived_from (directed), version_of (undirected)
tag ──< post_tag >── container(kind=post)              many-to-many
tag ──< block_tag >── block                            many-to-many
tag ──> tag (parent_id)                                hierarchy
wing ──< container · tag · reading · shelf (wing_id)   '' = Home; total isolation between wings
shelf ──< reading (shelf_id)                           nil/dangling = unshelved
```

## 9. Operations as a transactional API

Every mutation is one of these operations, one transaction each, through the operations layer. Row-level transitions are pinned by the operations test suites; the reasoning behind each operation is record §9 under the same name.

**Conventions every operation inherits unless it says otherwise.**
- Text-changing operations update `container.last_touched_at` and churn (§10). Structural operations stamp per operation: those that rewrite a buffer or mint fresh text — plain divide, extract, `newBlock`, `moveSpanToNewTake` — churn as text edits; those that leave every existing buffer as it was and write onto fresh blocks — divide-W and the fanned divides composed from it, `divideDuplicating`, both merges, `poolDragCopy`, `takeToBlockBelow`, `takesToBlocks` — stamp `last_touched_at` without churn; the pure re-orderings (`reorder`, `moveBlock`, `reorderTake`) and the removals (`deleteBlock`, `deleteVariant`, `archiveVariant`) neither churn nor touch, so rearranging never reshuffles the library's meaningful sort (VX-991). Identity-level metadata setters are no-op guarded: nothing changes, so no touch, no churn, no outbox row.
- A sealed post refuses every authoring write under it: edits, commits, order, chosen variants, comments, presentation, take labels, savepoint names. The post itself may still be archived, deleted, retitled, tagged and added to readings.
- A locked take guards its buffer: edits refuse; branch or unlock instead.
- An `expectedText` precondition that no longer matches refuses as `bufferChangedSinceGesture` — except `autosave`'s, which RESCUES instead of refusing (its own entry below; VX-849).
- Comments and the callout frame travel to structural successors (see "Travel" below).
- Structural operations register structural undo with an exact-row redo (see "Structural undo and redo").

### Blocks, variants, savepoints
- **newBlock(container, text, at)** inserts a block and a variant with `working_text = text`, sets `default_variant_id`, and inserts a `container_block` pointing at the variant at the given position. It registers undo (the inverse is a tombstone flip) except for type-time crystallization, which passes `registeringUndo: false` because crystallization is not a gesture.
- **autosave(variant, text, charDelta, expectedText?)** updates `working_text` and `updated_at` and accrues churn; crossing the threshold stamps the major revision, resets and rebaselines (§10). When `expectedText` is given and the row no longer holds it, the write RESCUES instead of refusing: her text keeps the row and the displaced text becomes a `'conflict'` take on the same block (same parent, fan's end, never chosen), so both texts survive and both push. A nil snapshot means NO snapshot — the blind write — never a fabricated empty one (VX-683, VX-849).
- **commit(variant, kind = manual, message?)** inserts a `commit_point` with the variant's current text. It counts as a major revision. Refused on a locked take and under a seal.
- **Quiet auto-commits** are commits with `kind = 'auto'`, deduped against the take's last savepoint when the text is unchanged. Two are cadence occasions governed by the `savepoint_cadence` setting: the idle backstop (`idleAutoCommit(post)`, at most one per idle period, `idle_commit_hours` default 2) and `closeAutoCommit` when a note with unsaved changes stops being shown anywhere (the phone asks a read first — `Queries.leavingSavepointCandidates`, the op's own rule — then writes exactly the takes it lists through `closeAutoCommit(_:takes:)`, each re-checked in the one transaction: the same occasion and rows, a take dirtied by another writer after the read being the next leaving's; VM-71, `notes/plans/fixes/vm-64-timing-and-lags.md`). The rest are insurance and always on: sealing a post; locking a dirty take; a structural undo about to overwrite a buffer edited since the operation; a cross-block compound about to overwrite the takes it edits (`insureTakes`); `moveSpanToNewTake`'s pre-move savepoint; a restore about to replace a buffer's words (`restoreCommit(…, insuringBuffer:)`, passed true by the flush-first restore doors on both platforms — QUESTIONS #274); and the MCP door's `edit_take` bracket ("before/after ‹client›'s edit", deduped, the after-stamp +1 ms; `notes/MCPSpec.md`).
- **restoreCommit(variant, commit, insuringBuffer: false)** sets `working_text = commit.text`; old commits remain (I5). With `insuringBuffer` the operation first keeps one quiet `auto` savepoint of the words the restore replaces, inside the one transaction, deduped against the take's last savepoint; the restore doors on both platforms flush pending typing first and pass it true (QUESTIONS #274; VX-849). A commit may predate a structural operation, so restoring can resurrect pre-split text into this block while the successor still stands; the editor warns.
- **renameCommitPoint(commit, message?)** sets or clears `message` (nil clears). A no-op writes nothing and earns no receipt. It refuses under a seal, checked before the no-op short-circuit, and is allowed on a locked take (PROVISIONAL #121). The snapshot text is immutable; `message` is plain metadata under sync.
- **branchVariant(block, fromVariant)** inserts a variant with `parent = fromVariant`, the text copied, at the next fan position. This is the default gesture. **newBlankVariant(block)** is the same with empty text.
- **bringBackCommitAsTake(commit)** mints a new take on the commit's block — the commit's text, parent = the commit's take, at the fan's end, never chosen, never born locked, label = the commit's message when it has one; refuses under a seal; branchVariant's posture (no touch, no churn, no undo entry) (VX-431, `notes/plans/fixes/vx-440-sheets-history-clarity.md`).
- **bringBackFromLineage(source, onto)** mints a take on the target block from a lineage relative's take or commit (`LineageTakeSource`): the text as stored, label = the source's name when it has one, fan's end, never chosen, never born locked, NULL parent (the existing edge carries the lineage); no touch, no churn, no undo entry (branchVariant's posture — deleting the take is the road back); refuses a dead or sealed target, a dead source, and a source outside the target's lineage neighbourhood (`notInLineage` — the fence lives in the operation; scraps stays the shared room; ∝ the lineage, P1) (VX-801, `notes/plans/fixes/vx-827-lineage.md` U3b-P RULED).
- **moveSpanToNewTake(variant, span, expectedText)** moves a span out of a take in one transaction: a quiet auto savepoint of the current take; the take's `working_text` becomes the buffer minus the span, exactly as selected with no snapping or trimming (a doubled space at the seam is the author's, PROVISIONAL #128); a new variant on the same block with `parent = that take`, the span as text, at the fan's end, label NULL, never chosen and never born locked. One undo entry with exact-row redo; touch and churn as a buffer edit. Refuses a sealed post, a locked take, an archived or tombstoned take, a dead block, and a stale `expectedText`. The source keeps its remainder, and empty is legal (I10 untouched).
- **lockVariant / unlockVariant** set `locked`. Locking a dirty buffer first appends one quiet auto commit. Refused under a seal.
- **archiveVariant** sets `status = 'archived'`; **deleteVariant** tombstones. A deleted variant must not be any slot's chosen variant (re-point first); the operations-layer check is the only live enforcement, since tombstones are updates and RESTRICT never fires. Either refuses when the variant is the block's last live active one (I10: delete the block instead). When the variant was `default_variant_id`, the default moves to the most recently updated active variant.
- **`default_variant_id`** is set at `newBlock`, reassigned on delete or archive of the variant it names, and never NULL while the block is live. It is the pointer-free representative; `container_block.chosen_variant_id` wins wherever a pointer exists.

### The split taxonomy
One snapping rule serves every cut: plain divide, the ceremony's per-take cuts, `CutPropagation`'s seeding and extract's span edges all consult the Domain `BoundarySnapping`. A cut may fall between any two words and at newlines, with a word-edge floor and a gentle settle onto sentence ends and newlines (S4-22). The typed Return's mid-word cut is drawn from the same legal set but takes the word's START — the floor, never the settle — so the whole word rides down; the menu's divide keeps the settle (VX-806).

- **extract(blockA, span)** — the source survives. The span must be a boundary-adjacent prefix or suffix of A's active variant. Inserts block B with a variant holding the span, sets A's active variant to the remainder (other variants untouched), places B adjacent, and adds the edge B derived_from A with origin `extract`. A middle span is a divide. Extracting from a fanned block edits only the chosen take; the other takes keep their span, and the editor may hint.
- **divide(blockA, cut)** — the source is consumed. Single-variant: inserts block C with A's text after the cut, sets A's variant to the text before it, places C after A, edge C derived_from A with origin `divide`. Start and end cuts refuse (`invalidCut`). Fanned block, the default on both platforms: keep-on-top — the displayed take is cut into B and C and every other active take rides whole onto B (`KeepOnTopDivide`, composed from divide-W's parking rule, no new operation); keep-below is the mirror and the second preset.
- **divideW(blockA, marked takes with cuts, displayedVariantID?)** — the ceremony, "Divide choosing takes…". A is preserved whole: its placement is released and unmarked takes stay on A as lineage. For each marked take, a first-half variant goes on new block B and a second-half on new block C; B then C are placed where A stood; edges B derived_from A and C derived_from A with origin `divide`. Parking: a take whose cut sits at its very end rides whole into B, at its very start into C, so B's and C's fans are independently sized. Refuses when every take parks at the same end (`divideSideWouldBeEmpty`, I10 at birth) and on an empty take's cut (`invalidCut`). A parked take keeps its label. `displayedVariantID` anchors each side's chosen and default variant; nil keeps A's rendered take (PROVISIONAL #91). Reversible by re-pointing at A through `placeBlock`. The sheet's presets: keep takes on the top block (default), on the bottom block, copy takes to both (`divideDuplicating`), choose per take.
- **divideDuplicating(blockA, displayedVariant, cut)** — the displayed take's halves seed B and C as each side's chosen and default; every other active take is duplicated whole onto both successors with fresh UUIDs, labels riding, parent trees remapped per copy set, never born locked, commits never copied. A is released whole; edges as divide-W; comments copied to both; presentation inherited; archived takes stay on A; touch without churn; one undo entry. Start and end cuts refuse. Accepted consequence: a duplicated take chosen on both successors reads twice.
- **merge(B, C)** — mirrors divide-W. Inserts block A′ with one variant whose text is chosen(B) + one newline + chosen(C): the rendering join, byte-exact, no trimming, used on every merge door (the block menu and ⌘⇧M, the context menu, the palette, the N-way chain, the bulk bars, the ceremony's per-pairing default, the phone's Merge with Previous, Make Block across blocks). The delete keystrokes keep their own join (the seam ⌦/backspace carve and the cross-block compound's mid-paragraph edge-join, `Domain/MergeJoin.swift`'s `MergeJoinRule`). Both placements are replaced by A′; edges A′ derived_from B and A′ derived_from C with origin `merge`; B and C are released to lineage with `last_container_id` stamped; fans are never cartesian-producted; comments from both sides are carried; presentation is kept only when both sources agree, else plain. Refuses under a seal; adjacency required.
- **mergeCeremony(B, C, pairings, carries)** — "Merge choosing takes…" (S4-23). Each hand-placed pairing mints one joined take with an explicit join (newline by default, space, or nothing); each carried take rides onto A′ whole; the rest stay with the released sources. A take participates in at most one pairing (PROVISIONAL). Zero pairings and zero carries refuse (`mergedBlockWouldHaveNoTake`). Everything else as `merge`. Presets: bring every take (default), only the two shown, pair by hand. Over three or more blocks the door offers only the first two. A merge with no fan is byte-identical to `merge`.
- **poolDragCopy(P → post, at, includeFan = false)** inserts block B with the rendered take, or with the whole live fan when `includeFan` (archived takes ride with statuses preserved; commits never copied; not born locked; parent tree remapped), places it at the drop, adds the edge B derived_from P with origin `pool_copy`, and copies comments and presentation but never `name`. P stays. Pool to draft is the only copy direction.
- **importDocument(file) / importBook(folder, shelfId?)** read the Variorum document format (`notes/plans/phase-13n-a-document-format.md`), which is the fan export plus the capture-token header, parsed as the exact inverse of `joinRenderedTexts`: rows round-trip, any export re-imports whole, refusals name the line. A file mints a bookless note in the Pool; a folder mints an unshelved book with subfolders as chapters in digit-aware order, or on the given shelf. One transaction and one compound undo entry each: the inverse tombstones exactly what was minted on one stamp, the redo revives those exact rows, and an inverse that tombstones nothing never overwrites the stamp. Each block's in-place text is its chosen take and default; labeled takes join the fan's end unchosen; tags adopt or mint by path through the one application road, so living books hear them; touch without churn; the name guard preflights. No export path ever writes a row: a file is bulk entry, never reconciled truth.
- **moveBlock(block → container, at)** updates `container_block.container_id` and position (I2 by the live-unique index). **reorder(block, between A and B)** sets `position = FractionalIndex.between(...)`. **placeBlock(block, container, at)** inserts a placement for a live block that has none (a released block, a tray restoree); the primitive undo emits.

### Deletion, restoration, the tray
- **deleteBlock(block, requiring: precondition = .none)** tombstones the block and its placement, sets `last_container_id`, and the trigger cascade tombstones variants, comments and edges. `.none` is the ordinary door. `.emptyWithNothingUnshown(variantID:)` is the seam-backspace carve's authorization, re-checked inside the transaction: the named variant must be the block's one live variant, active, unlocked and empty, under an unsealed post, with no live comment; otherwise `blockCarriesUnshownText` or `bufferChangedSinceGesture`. The check is inside the transaction because a caller-side check would read the editor's deliberately stale projection; the same precondition rides the redo. The carve's caret lands where the deleted line break was: at the end of the block before it when the carved block sat after the separator, else at the start of the block after it (QUESTIONS #33(d) decides which block goes). Delete Block and archive land at the start of the block below, else the end of the block above.
- **restoreBlock(block)** clears the block's tombstone and those of children carrying the same `deleted_at` stamp (cascade victims; independently deleted rows stay dead), then places the block into `last_container_id`. A tag application revives only if its tag is live.
- **restoreContainer(container)** applies the same exact-stamp rule over placements, their blocks and children, memberships, post tags and references. Rows whose story diverged stay as they are: a block independently revived keeps its current placement; a membership whose reading died stays dead.
- **restoreReading(reading)** revives its chapters and memberships on the exact stamp; a membership whose post has since died stays dead; assignments reattach; a gathering restores by the flip alone; refuses when live. No undo entry. A member post that died after its reading is left out and is added back by hand.
- **sweepEmptyTrashBlocks(blockIDs)** — the Trash's empty-block sweep: in one transaction it re-reads R-828-1's predicate over the Trash's own block rows (never a cascade victim; the window and the intent fence) and mints one purge intent per given block that still qualifies — never more than the confirm named; nothing left writes nothing; no undo entry (VX-800).
- **Structural undo and redo** are session-scoped and in-memory and cover structural operations only: divide in all forms, merge in both forms, extract, newBlock, deleteBlock, deleteVariant, archiveVariant, moveBlock, reorder, poolDragCopy, moveSpanToNewTake, deleteTag and deleteUnusedTags, the conversions and the composites below. Each registration carries its inverse and an exact-row `redo` built from do-time pre-images, never a re-run, so IDs survive undo and redo; `register`'s `redo:` is required (nil means deliberately not redoable, and undoing past it ends the redo future). Any new structural act clears the redo future, a rolled-back compound included. Undo and redo emit ordinary operations, so sync never learns they exist. Excluded: text editing (⌘Z stays NSTextView's), commits, locks, tag applications. Doors ⌥⌘Z and ⇧⌥⌘Z, never ⌘⇧Z. A buffer edited since the operation is insured by a quiet auto commit before the inverse overwrites it. Two presses inside one flight refuse the second. A half runs only after its partner changed something: an undo that finds its act's result already gone (an undo-less door such as Put back, a restore, a rename, the author's ✓, a lock, the rule editor's Save, or a sync apply) changes nothing and retires its entry, leaving the other stack as it was, and the Mac's door says so as a refusal naming the entry; a redo re-applies exactly what its undo un-did, parts and stamps included, so it never writes over a change of the author's (PROVISIONAL #226; the sweep table in `notes/plans/fixes/vx-246-mcp-door-fixes-ai-docs.md` dispositions every registration). **deleteTag** is one "Delete Tag" entry: the inverse revives the subtree's tag rows with paths rebuilt from the live parent plus their applications dead on the delete's exact stamp; a live same-path twin refuses `duplicateTagPath` (the same sentence on both platforms) and keeps the entry; the redo re-deletes by the delete's own subtree rule on a fresh stamp.

### Posts, seals, extents, versions
- **lockPost / unlockPost** auto-commit dirty live buffers, then set `locked` and `locked_at`. The seal's reach is the convention above. `resolveSyncConflict` lands even under a seal (S5 outranks it). `unlockPost` refuses `noteInSealedBook` while a live sealed book holds the note.
- **setPostWordTarget(post, words?)** is display and progress only, never a refusal elsewhere; refuses non-positive; nil clears; no-op guarded; refuses under a seal (PROVISIONAL).
- **saveNoteVersion / restoreNoteVersion / promoteNoteVersion** are whole-note versions (`notes/plans/post-13l-polish-round.md`). `saveNoteVersion` makes a full family copy born archived and sealed from one clock read; `archived_at == created_at` is the version classifier; no title mutation, no `entry_date`. `restoreNoteVersion` preserves identity: it saves the moment of now first, the outgoing blocks take the Delete Now road (tombstone plus purge intents, never a raw DELETE), the version's family is copied into the same container, and every version link is re-anchored through the classifier. `promoteNoteVersion` unarchives, unseals and applies the original note's current live tags through the one application road, so it ends as Duplicate with Tags does. No undo entry; mobile-visible through the shared operation (PROVISIONAL #229). Versions ride the note's deletion on its exact stamp. A version's one home is Note ▸ Versions; `Queries.versionHistoryPredicate` excludes them from the Library, Archived and every global search.
- **divergePostForReading(post, reading)** in one transaction makes a `duplicateAsVersion`-shaped copy, gives it the original's exact slot (position and `section_id`) in this book, and tombstones the original's membership here (it lives on elsewhere). Curated books only; refuses under a finished book; capacity un-gated (net zero). One undo entry; the redo revives the copy through `restoreContainer`'s exact-stamp path. Doors flush the pending buffer first.
- **duplicateAsVersion(_:tags:) / promoteLens** make per-block copies carrying comments, presentation and `block.name`, with a `version_of` edge for the former. The duplicate is two doors (`notes/plans/fixes/vx-383-duplicate-note.md`): Duplicate with Tags applies every live tag the source wears through the one application road (`insertPostTag`), so living books hear the copy exactly as when the author tags (seat, bell, capacity, ownership); Duplicate without Tags applies none; the label "Duplicate as Version" is retired. An undated, untitled source's copy — the journal profile included (VX-826) — takes the source's creation day as its `entry_date`: the duplicate doors, the wire's `duplicate_note` and Copy to Wing alike, one shared rule (`Domain/DuplicateDay`); `created_at` is never forged (PROVISIONAL P-771-1, QUESTIONS #258; `notes/plans/fixes/vx-771-mcp-agent-ergonomics.md`). Since VX-845 the other copy roads ride the same rule with the NAMED day kept — `promoteLens`, `promotePicks`, `divergePostForReading` and the ceremonies' copies (`ceremonyCopy`); the saved-version copy alone stays date-cleared. One undo entry covers the copy and its seats; both doors are declared once in the capability registry (⌘K, File, both note menus, the note rows; inline doors route to with-tags) and speak one receipt naming where the copy landed, with "Open ›". The wire's `duplicate_note` shares the body (`notes/MCPSpec.md`).

### Readings, intake, ownership
- **addPostToReading / removePostFromReading / assertReadingAcceptsPosts(reading)**: the gate (missing, wrong kind, locked, at capacity) is a standalone core read run inside the serialized closure so a door can refuse before minting. `removePostFromReading` returns whether the note is now bookless ("Release" on an owned book).
- **newPostInReading(reading, at: InsertPosition = .end)** mints a note into a book at a placement — after a member (in its chapter), before one (a pinned neighbour's chapter's first unpinned slot), or at a chapter's end — in the one membership write; `.end` is byte-identical to the old road; a stale anchor falls back to the named chapter's end, never a refusal; the pure placement rule is `Domain/BookMintPlacement`; the wire's `create_note` files through `addPostToReading` and is untouched (VX-1039, `notes/plans/vx-1036-execution-plan.md`).
- **Intake is event-driven** (`notes/plans/phase-13i-b-gatherings.md`). A living book (live, `kind = 'book'`, a readable rule, not finished, not archived) hears the applying act only: `applyTag` and `setStarred` through the one application road. The pure `Domain/IntakeDecision` table decides whether it seats (`status = 'member'`, at the end, unsectioned) or bells (`status = 'arrival'`): capacity waits at the door; the `intake_seating` dial, NULL meaning join quietly; un-tag and un-star are non-events; insert-only; tombstone means decided. An applying act an MCP client takes on the wire never SEATS a note where membership would fence it — a Private book, THE daily Journal — the would-be seat bells instead (an arrival is no membership; her seat from Arrivals is hers), on every road through the one application road; her own acts are untouched (`IntakeDecision.verdict`'s actor; `Operations.heardAsWireClient()`, handed by the MCP door's one call site — `notes/plans/fixes/vx-809-mcp-door-ergonomics.md` BATCH 3). Creation-time backfill seats; resume catch-up (restore, un-finish, un-archive, rule edit) bells. `lockReading` dismisses pending arrivals in its transaction. Judgment: **seatArrival / dismissArrival**. Every road that mints, re-poses or demotes-to an arrival stamps `arrival_provenance` with its kind — proposed · rule_edit · backfill · catchup · tagged · starred · journal_filing · owned_elsewhere · wing_mend — `client` riding any stamp whose actor was heard as a wire client; a seat carries the stamp; the waiting reason (dial/full/owned/fenced) is never stored, derived at read (`notes/plans/fixes/vx-808-arrivals-books.md`). **proposeNotesToBook(client, book, notes, reason?)** is the wire's `propose_notes_to_book` body (`notes/MCPSpec.md`): each named note bells as an arrival stamped `{kind: proposed, client, reason?}` — an AI proposal is never a seat on any road — answering a verdict per note plus the always-present waits sentence; the once-grant spend sits inside the guard with the writes. Bulk judging (Add all · Dismiss all · Add N · Dismiss N) is per-row seatArrival/dismissArrival in listing order — one message per press, choice-needing rows named, kept waiting and kept selected, a book-level refusal ending the run counting the rest as waiting, NO undo (the single acts' own posture); Dismiss all alone asks once, naming the header's N, read in one statement at the press. **saveFilterAsGathering(reading, filter)** mints a gathering from association and filter. Removing a rule never untags.
- **Ownership** (`notes/plans/phase-13i-c-owned-finished-sealed.md`). One pure consult, `Domain/OwnershipDecision`, is read by `addPostToReading` and `seatArrival` after the capacity gate: an owned target and a note membered in another book gives the copy-or-move choice; a plain target and a note owned elsewhere gives copy only; a bookless note is a plain add. The refusals `noteMemberedElsewhere` and `noteOwnedElsewhere` open the membership choice sheet; `shelveInDailyJournalBook` bells on a conflict (`.waitingAtDoor`, never a throw). **setReadingOwned(reading, true)** converts: every member also membered elsewhere forks in place (a full family copy takes this book's exact slot, tags ride the copy, the original's row here is tombstoned, the list is shown in the confirm); sole members own in place; refuses a gathering and a finished or sealed book; no undo entry. **setReadingOwned(reading, false)** lifts exclusivity and members stay. **copyPostIntoReading** copies in (the family copy's membership first, then the outflow; one undo entry); **movePostIntoReading** moves in (every other live row of the note severed and listed; refuses while a severed member sits in a finished book). Each has an `answering:` form for an arrival, the row decided member-class. **The revival pass** (`restoreContainer`, `restoreReading`, the bind's redo, `revertDiverge` / `reapplyDiverge`): the earliest-created membership stands, a later owned-side row demotes to an arrival, a later plain-side row beside a standing claim is tombstoned; a membership revives into a sealed book only when its note is sealed. The membership readers (`membershipElsewhere`, the Pool's exclusion, `readingsContaining`) count book rows only, live books only.
- **sealReading** makes a sealed book: shared members are forked in place first (fork-free on an owned book), the finish runs (pending arrivals dismissed; the confirm's count is the act's set, one shared predicate), `sealed_at = now`, and every member is sealed on that exact stamp with dirty buffers insured. **unsealReading** unseals the stamp-matched members and reopens the book with the catch-up. `unlockReading` on a sealed book refuses `readingSealed`.
- **deleteReadingWithNotes** is the owned book's second delete choice: the book and its member notes on one stamp, versions riding. **restoreReading** then returns the whole: stamp-matched member notes first, then memberships, then the revival pass, then the catch-up.
- **The book name guard is PER-WING (VX-816):** every mint and rename checks collisions only among the target wing's live, unarchived readings (`assertBookNameIsFree(_:inWing:)` / `(_:excluding:)`; a dangling wing reads as Home's), so duplicate names across wings are legal twins; the wire's forms add VX-259's reach scope (`notes/MCPSpec.md`).
- **duplicateReading(name, deep)** copies configuration, not state: rule, outflow, dial, extents, trait, chapters; born unshelved, open, non-owned, unarchived. Shallow shares the same notes; deep makes family copies; an owned source duplicates deep only; a gathering never duplicates.
- **setReadingOutflow(reading, tagIDs)** sets the chosen outflow set: ordered, deduped, every tag live in the book's wing; `[]` means none. `applyAutoTag` applies every outflow tag on mint-inside and hand-add; `tagAllMembers(nil)` applies every outflow tag to every member. **setReadingHideOwned(gathering, Bool?)**: nil follows `hide_owned_default`.
- **shelveInDailyJournalBook(post)** puts the day's entry into the daily Journal as ordinary membership. The Journal is derived from the `'daily'` marker, never from the setting, which survives only as a written cache. An archived Journal comes back on every press: on a fresh pair before the savepointed filing (a refused filing still brings it back), on a decided pair the un-archive alone, nothing re-filed; open-today is kept and opens the day's FIRST entry — the earliest-created of the day's live Journal MEMBERS, the bare day shape only when the Journal holds no member that day (VX-797) — rather than minting a second; the ⌘J road speaks a quiet receipt when the Journal returned. It never throws and returns `shelved`, `alreadyDecided`, `bookFinished`, `bookAtCapacity`, `wrongKind` or `refused`. Any `reading_post` row for the pair, live or tombstoned, means the pair is decided, so a headless round never undoes a deliberate removal. When no Journal is designated or the designation dangles it creates and stars one (a book wearing the `'daily'` marker — the keeper repair's exact mint shape — `entry_date` descending) in the STANDING wing, and the day's entry is born beside the live Journal's effective wing (P-805-B6); ⌘J delegates its whole ensure here; it never replaces a book the author designated (a finished, full or gathering daily book keeps its own status). It is a read-then-act composite, not one transaction (the tombstoned-row race is recorded and unpinnable without an op-level precondition). Its convergence under sync is SyncSpec §7's daily-Journal keeper repair.
- **newJournalEntry(entryDate)** mints a FRESH entry for the day — the Journal's New Entry door and ⌥⌘N's daily branch; several entries a day are legal (VX-797). It refuses BEFORE minting on a finished, sealed, full or malformed Journal, mints beside the Journal's wing, and files through `shelveInDailyJournalBook`'s own gate, so the pair-decided law is untouched; an archived Journal comes back for it exactly as for ⌘J.
- **shiftEntryDate(post, byDays)** moves the STORED day by whole days in one transaction (`JournalDay.shifted` — pure UTC-Gregorian day-key arithmetic) with `setEntryDate`'s exact posture: `updated_at` stamped, no touch, no churn, no undo entry, legal under a seal; an undated or malformed-dated note writes nothing (VX-587, R-805-3). Doors: ⌥⌘J, both `note ▾` menus, File and ⌘K on a mounted dated note; the receipt speaks the day in the app's day voice.
- **createSection / renameSection / deleteSection / reorderSection / assignPostToSection / restoreSection** apply to curated readings only; gatherings refuse. A locked reading freezes chapter structure while rename stays free. `deleteSection` tombstones only the section (memberships keep the pointer and dangle as unsectioned); `restoreSection` is one flip that refuses when live, under a locked reading, or when the section died with its reading (restore the reading first). No undo entry.
- **setReadingWordTarget / setReadingMaxPosts** refuse non-positive values and a locked reading; `word_target` is display only; lowering `max_posts` below membership is legal and further adds refuse. `lockReading` and a non-nil extent refuse a gathering (`wrongReadingKind`); clearing stays legal.
- **convertSmartReadingToCurated(reading, order: nil)** binds a gathering into a book in one transaction (PROVISIONAL #46): the current assembly materializes as `reading_post` rows in the given order (nil means the stored sort), `kind` becomes book, `sort_field` becomes manual, and `query_spec` and `grouping_tag_id` stay on the row, so the bound book keeps collecting. Refuses a non-gathering and a locked reading. Undo and redo: the un-bind leaves no live row on the reverted gathering (every taken row flips to the dismissal class as it tombstones; hand removals keep their member-class tombstones) and the redo restores each row as what it was, ids and statuses alike.
- **setJournalTrait(reading, on)** sets `profile` to `'journal'` or `'book'`; the `'daily'` book refuses because its marker is constitutive (PROVISIONAL); a finished book refuses; no-op guarded. **setDailyJournalBook** moves the `'daily'` marker with the designation in one transaction, demoting every other live `'daily'` row to the trait; refuses a non-book and a dead or missing designee. **setShelfPinned / Queries.shelfPins** read and write `reading.starred`; the `shelf_pins` setting is retired-as-read.
- **Book archive** (`notes/plans/phase-13i-e-daily-journal.md`, PROVISIONALs #179). **archiveReading** archives a book or a gathering, the daily Journal included, with one row write. **archiveReadingWithNotes** is the owned door's second choice: the book's not-yet-archived member notes get `container.archived_at` on one stamp; never tombstones, never versions; the operation refuses only a gathering. **unarchiveReading** clears the flag, returns exact-stamp members whole, and a living book's resume catch-up bells rather than seating. While archived: out of the Bookcase, census, counts and catalog and listed under Archived; auto-ingestion paused in the one intake table (`intakeRuns`) and visibly so; explicit adds land (no `readingArchived` refusal exists; the pickers mark "(archived)"); a gathering assembles empty everywhere; membership stays a fact and an archived book still homes and owns its notes; the name guard skips archived names; pending arrivals keep waiting; Finished, Sealed and locked are orthogonal; a duplicate is born unarchived; restore from Trash returns archived; double archive or unarchive refuse; no undo entry. **The daily Journal** derives from the `'daily'` marker (`Queries.dailyJournalBookID`, the keeper's smallest-id pick). Her delete of the daily Journal LANDS (VX-436): `deleteReading` and `deleteReadingWithNotes` stamp the tombstone `profile='daily_deleted'` in the same row write — SyncSpec §7's delete-vs-retirement discriminator. The Mac's doors draw Delete beside Archive with the ordinary book confirm; the phone keeps Archive in Delete's place until its catch-up; the WIRE keeps worded refusals on both the Journal's move and delete roads (MCPSpec, the shared fences). `restoreReading` of a book wearing `'daily'` or `'daily_deleted'` demotes it to the `'journal'` trait when another Journal stands, else it returns as THE Journal through `setDailyJournalBook` (R-805-2).
- **The Bookcase operations** (`notes/plans/phase-13i-d-bookcase.md`, PROVISIONALs #170–#178). Shelf operations: create, rename, glyph, delete, move; `setReadingShelf`; `placeReading`'s one my-order sequence; deleting a shelf returns its books to unshelved. **ensureWelcomeShelf** adopts by role and is the seeder's home (§12, the seed set). **The union star** is one star in one transaction over both stores; `setShelfPinned` routes through it; the Mac's Pin door is retired into Star and Unstar; the daily Journal and Quicknotes are born starred. Wing operations: mint and rename; delete refuses unless the wing is empty, naming its contents and the bulk road. **moveReadingToWing / moveWingContents** move members whole with tags adopting by path, sever and list stay-behind memberships, carry finished and sealed books whole and archived books archived, dismiss and say pending arrivals, land unshelved, and tombstone source tags left without applications, so the wing ends empty; the daily Journal MOVES like any book (VX-435 — members with it; ⌘J follows its wing, the open switching the app's wing; `setDailyJournalBook` accepts a book in any wing; under sync the keeper is wing-aware and the cross-wing mend converges stray entries — SyncSpec §7); no undo. Cross-wing undo revivals are obsolete: `revivalWingScope` makes a replay that would cross wings do nothing. `seatArrival` seats an archived note as an archived member; intake's automatic seats never seat one; finishing dismisses every waiter.
- **setMembershipPinned(readingPost, Bool)** pins a note within ONE book (`pinned_at`, v1_37): membership-metadata posture (no touch, no churn, no undo, no receipt; `reading_post` carries no `updated_at` and none is forged). A finished or sealed book refuses `lockedReading` (a pin is order and Finished freezes assembly); a sealed note in an OPEN book pins freely (a membership pin is book-side); a gathering refuses `wrongReadingKind` and no door renders. Pinned memberships float above the book's sort in the ONE order home (`Queries.assembleReading`) — within their own chapter in a chaptered book, the pinned group internally ordered by the book's own sort — everywhere the order renders; a seat lands below the pinned group. The exact-slot copies (diverge, the Own/Seal forks, `duplicateReading`) carry the pin with the slot; a repair's in-place demotion keeps it and a fresh re-add is unpinned; Move Up/Down stop at the group edge and a drag never implicitly pins or unpins (the one shared `postDropPlan`). One capability, `.pinNoteInBook` ("Pin to Top" / "Unpin"); the muted pin mark on the two tables of contents only. (A-808-12, `notes/plans/fixes/vx-808-arrivals-books.md`.)
- **Lanes (VX-1037 — gatherings only; the design `notes/plans/vx-1036-organizing-inside-a-book.md` §4f and L-1…L-10; the run record `notes/plans/vx-1085-execution-plan.md`).** A gathering may carry LANES: an ordered JSON list on the row, each lane a rule in the gathering grammar with an optional name (a one-tag lane reads as its tag — `GatheringLanes.displayName`'s ladder). A note files under the FIRST lane whose rule it matches (`GatheringLanes.assignment` — subtree matching, dead terms match nothing); later matches are its "also" lanes; matching none is unfiled, which trails. Lane resolution lives in the ONE order home (`assembleReading` — lane index, also-lanes, the lane name as the section path), ∝ the page × the lanes (P1). **setGatheringLanes(reading, lanes?)** replaces the set whole: gatherings only, no-op guarded, identity-level (no touch, no churn); her door is undo-less (the rule editor Save's class); the wire wraps it in one client-named entry. **moveNoteToLane(gathering, note, lane|unfiled, allowRemoving)** is ONE act through the one application road (living books hear it; a wire actor rides `heardAsWireClient`): ON goes what the destination lane's rule needs (planned by `GatheringMint.outcome` over the conjoined rules — the planner's musts lookahead, scored any-of pick and fallback belt), OFF comes what the source lane matched minus what the destination or the gathering needs; a tag beyond that set REFUSES naming it unless `allowRemoving` covers it (her confirm sheet's yes passes the asked tags — R-1036-32; the wire's refusal names the retry — R-1085-6); the filing is re-checked in-store and a miss rolls back; ONE ⌥⌘Z entry with exact-row redo (the stated exception to tag applications sitting outside structural undo). Star-rule lanes are no move source or target (PROVISIONAL). **newPostInGathering(inLane:)** births a note wearing what the gathering's AND the lane's rules need (earlier lanes composed as NOTs), refused before minting where they cannot both hold. **Bind → chapters:** `convertSmartReadingToCurated` on a laned gathering mints one chapter per lane in lane order, empty lanes included, and seats each shown note in its lane's chapter; the lanes value stays on the row; the un-bind tombstones the minted chapters on the stamp and the redo restores them (PROVISIONALs, QUESTIONS #288). **setTagColor(tag, token?)** is identity-level on ONE tag row; the token family is `TagColor` (sea · clay · ochre · plum · slate · rose); a cross-wing adopt that MINTS a twin carries the source's colour, an existing twin keeps its own; the `tag.path` dedupe keeps the keeper's own colour. The seeded-furniture fold reads a reading's lanes as her engagement (`SeededFurnitureClassifier`).

### Tags, comments, presentation, references
- **renameTag(tag, newName)** rewrites `name` and the subtree's materialized `path` in one transaction; under sync each row is plain CAS, so the worst case is a lost rename. The wire's `rename_tag` wraps it in one client-named undo (`notes/MCPSpec.md`, VX-1050). **applyTag / removeTag** on a post or block insert or tombstone an application; `post_tag` targets must be posts. **deleteTag** registers structural undo (above). **deleteUnusedTags(ids)** deletes, in one transaction on one stamp, each confirmed tag's subtree that is still unused (`Queries.tagSubtreeIsWorn`, Trash-revivable wearers counting) and wholly confirmed; one "Delete Unused Tags" structural-undo entry on deleteTag's inverse and redo; nothing left writes nothing (VX-840).
- **addBlockComment / editBlockComment / deleteBlockComment / restoreBlockComment**: delete is a tombstone; deleted comments stay visible and resurrectable (`Queries.deletedBlockComments`). **purgeBlockComment** is the true delete: the Delete Now shape with a purge intent and the purge horizon, offered as "Delete forever…" beside Restore in the deleted fold, confirmed each time; tombstoned comments only; `restoreBlockComment` and the MCP add_comment redo road void pending intents; the purge fence and `restoreCost`'s deleted-comment count are stamp-aware. All comment writes refuse under a seal (PROVISIONAL #23).
- **Travel.** Extract and divide keep A's comments and copy them to the minted half; divide-W and divideDuplicating copy to B and C; merge carries both sides'; poolDragCopy, duplicateAsVersion and promoteLens carry per-block copies. Copies are fresh owner-stamped rows preserving the source's `created_at`; deleted comments never travel; structural undo needs no extra machinery because reverting a mint cascades the copies.
- **setBlockPresentation / updateBlockPresentation** are identity-level: no-op guarded, no touch or churn; the update is a read-modify-write in one transaction; refuses under a seal (PROVISIONAL #24). Successors inherit the frame; merge keeps it only when both sources agree; duplicateAsVersion and promoteLens copy it with `name`; poolDragCopy copies it and the comments but never `name`. Export maps a callout to a blockquote.
- **setBlockName / setTakeLabel** are identity-level metadata; a seal refuses `setTakeLabel`.
- **addReference / removeReference / updateReferenceViewState** insert, tombstone and update `reference` rows.
- **resolveSyncConflict(variant, losingText, label = 'conflict')** inserts a variant with the losing text on the same block, same parent, at the fan's end (S5). It lands under a seal and refuses a dead block; the engine's in-apply rescue skips one silently.
- **applyBridgeLanding** is retired (tag `archive/fragments-bridge-2026-09-04`); the Fragments bridge no longer exists.

## 10. The "80%-edited" sort

Two stamps per post: `last_touched_at` (every keystroke) and `last_major_revision_at` (meaningful edits). The editor reports a character delta per edit; `churn_accumulator` (inserts and deletes, equal weight) accrues against `baseline_length`. When `churn / max(baseline, 1) ≥ threshold` (the `major_revision_threshold` setting, default 0.8), the operation stamps the major revision, resets the accumulator and rebaselines. A manual commit also stamps. A reading's `sort_field` picks the stamp; journals sort by `entry_date`. The date sort orders EVERY note: a note with no entry date takes the day it was written — the Library's own date rule, so a book and the Library order the same notes the same way (VX-758). Churn math is a pure Domain function. The Library's day filter answers "notes edited on this day" as the union of the last-edit stamp and any savepoint written that day.

## 11. Sync architecture

**Authoritative: `notes/SyncSpec.md`.** Read it in full before touching sync, custody or any schema. In summary: a hand-rolled, state-based row sync over Supabase/Postgres; a dumb server (compare-and-set plus a per-tenant `server_seq` changefeed); all merge intelligence client-side — conflict-as-variant for `working_text` (S5), server-wins for metadata, deterministic apply-time repairs for every live-unique index, deferred-FK batch application, a trigger-fed coalescing outbox with apply-mode echo suppression; the wire is end-to-end-encrypted ciphertext sealed at the payload serializer; multi-tenant with row-level security; the migration-lockstep rule (SyncSpec §12) governs every schema change.

## 12. Views and the UI stance

Many views over one store is the point: each is a different traversal that stress-tests a different edge of the model, and a view that is tortured to build reveals a weak spot in the model. The load-bearing constraint throughout is P3's split between cheap reading and one focused editor. This section states the stance and the rules that cut across surfaces. **The full contract of each surface — every ruled behavior of the Library, the Bookcase, the note's modes, search, import, the MCP door, portability and protection — is `notes/SurfaceContracts.md`, read in full for every surface an effort touches, at preflight.** The design records are the plan files named there and `notes/plans/phase-13-ui-design.md` (rulings R1–R94); the narrative behind every line is record §12.

### The app
- **Two voices, exactly two: Terminal (leads) and Study**, each with tokens and idioms; light designed first; dark a fully black room in both voices under every palette; all fonts macOS-shipped; Study the fresh-store default while an existing store keeps its voice. A colour palette layers under the voice through one pure rule (`PaletteDerivation`); a store with no palette wears the sea-glass, the icon's colour, and the voice's shipped colours live on as Classic (VX-710); appearance (follow system, light, dark) is a local preference. On the phone the whole look is the device's own — the voice, the palette, the note's background (the paper or the cream), the size of her words and the appearance — kept on the device and never read from or written to the library's synced settings, so a look chosen on either device moves the other nothing (VM-247). No literal colour exists outside the token layer (pinned).
- **The sidebar:** Bookcase · Library · Pool · Snippets · Archived, with the Trash door on the Library masthead; an Open list, a Starred list, and the AI section near its bottom (SurfaceContracts, The app — VX-679); a quiet search field in its top band — a door into the Library's one search, never a second finder (VX-822). Library is everything; Pool is bookless notes; Snippets is the scraps area. ⌘K is the palette; ⌘N is New Post; Settings (eleven searchable panes) is tag management's home.
- **Messages carry a kind on the one status seam: refusal, offer, receipt**, decided at the door. The synced `receipt_style` (toast, quiet, off; quiet by default) governs receipts only, as a muted line at the bottom bar's trailing end; refusals and offers always toast; a door that did nothing speaks a refusal. The seam is one brain on both platforms; the phone's face is one line that shows refusals and removals only (SurfaceContracts, The app; `notes/plans/fixes/vm-55-wings-underneath.md`). An AI write's line is a receipt carrying a one-press "Open ›" door (⌥⌘O, "Show the AI's Last Change", alive past the fade and under off). A toast never covers the quick-entry band; the Pool hosts the shared `QuietReceiptLine` at its foot. The sync row speaks a long round’s progress ("Syncing — 40,000 of 108,000" · "— 40,000 so far" with no server total · "— saving 12,000 of 108,000"; byte-unchanged "Syncing…" otherwise) and the one-writer belt’s refusal as its own calm retrying state, typed, never string-matched (`notes/plans/fixes/vx-500-sync-followups.md`).
- **The commit vocabulary:** the app says "commit" wherever a savepoint is named; the sentences that define it say "saved moment"; ⌘S always commits (every way of leaving the name field but ⎋ files; one filing per press; the take the ask named). Full rule: SurfaceContracts, The app.
- **First open:** no popup ever greets a first open; the app's own asks wait for days of use and calm moments and are always answerable in Settings. A fresh store opens on the Bookcase with quick entry at its foot and one welcome card in the band, doors yes · no only (VX-559); the tour (ring and cards, no dimming, Mac-only — thirteen steps, the closing passphrase and twelve-words cards that skip when their ask is not owed, and a five-stop leg that drives its landings and mends a deletion-broken seed, R-292-11/13/17, VX-736) is re-enterable from Help. The seed set and the capture microsyntax (`{#tag/path}`, `{t:"…"}`) are in SurfaceContracts, The app.
- **Keyboard family:** ⌘[ ⌘] indent; ⌥⌘[ ⌥⌘] back and forward; ⌘← ⌘→ back and forward too while no text input holds the keyboard (VX-560); ⌥⌘N a new note in the focused book (VX-570); ⌥⌘S Export Note… (VX-125); ⌥⌘L Move to Wing… and ⇧⌥⌘L Copy to Wing… (VX-632); ⌥⌘J shift the mounted dated note's date a day earlier (VX-587); ⌘↑ ⌘↓ step a book's notes while reading (VX-563); ⌘1–⌘9 go to a wing outside a note (VX-824); ⌘; ⌘: spelling, once (VX-798); ⌘⏎ files the new-note box without opening (VX-911); ⌥⌘Z ⇧⌥⌘Z structural undo and redo (never ⌘⇧Z); ⇧⏎ the in-block newline; the merge chord said on every face from the capability registry.

### The Library
Everything, as List or Cards (Cards always shows notes), with a muted time stamp whose hover is the whole fact, `sort ▾`, the day filter, and the controls row that never changes its line count as the author types, sorts or searches. A return within the session lands where she left it (VX-823). **Search is the one finder:** full body-text over the living corpus on a local-only derived FTS5 index, accent and case folding, versions fenced, archived and commits behind explicit facets, the Trash out; it scales with matches, never the corpus (P1, pinned); a passage click lands in Write at the block with the match selected. The Library and its search are hide-owned-exempt. Full contract: SurfaceContracts, The Library.

### The Bookcase and books
Shelves as a mode-row strip led by the virtual starred shelf; solo and All; Unshelved at the top of All; Welcome for the seeded content; the № census; order a–z or last edited (my order stepped back); no search box and no time filter. A book's Arrivals live on its masthead icon and the one word is "Arrivals"; the door opens the full-book-area review — every waiting row wearing why-it-waits and since-when, multi-select with the bulk doors and keyboard judging — and opening a waiting row never seats. Pinned notes float above the book's sort everywhere the order renders, marked on the tables of contents only. The Book Panel, the wing switcher (the app's one wing follows the focused note), the book settings sheet with its Collecting sentences and state doors (Finished, Seal/Unseal, Own/Stop Owning), the membership choice sheet on every ownership refusal, Delete with the owned book's two choices and Archive in Delete's place on the daily Journal, the badge family, and the book's mode row Outline · List · Index · Book · Read (List: the Library's row scoped to the book with the Library's info panel beside it, VX-1084, VX-1105; tags inside a book behind one per-book switch, VX-1038) whose every open door lands in Write at the author's block. A gathering's LANES render everywhere its order renders — lane headings where chapter headings stand, an empty lane keeping its heading, "unfiled" trailing only while it holds a note, the quiet "also:" mark, the move with its tag-removal ask, each lane's own "+" — and a tag's chosen colour rides every pill and name the one chip renders (VX-1037, VX-1109; the run record `notes/plans/vx-1085-execution-plan.md`). Full contract: SurfaceContracts, The Bookcase and books.

### The note
- **The mode row: Write · Takes · Read · Lenses · Compare · Blocks · Canvas** (⌘1–⌘7 from the one order; Canvas is Debug-only, so Release has six). A note first opens in Write with per-note mode memory; the session's first open shows the start in every mode and an in-session re-open restores the page the author left. Takes is single-column fan work with the lens-aware `show ▾` filter; Read carries the in-place `edit · read` switch (P3's one live editor through `PaneTextAuthority`); Lenses is the one home of all lens machinery; Compare holds Outline; Blocks is the power-user workbench; Canvas is a view on a post or the scraps area.
- **The editor language.** Boundaries invisible at rest, dotted seams on a global toggle; the editing indicator a setting. Comments and callouts render in the whitespace gutter outside the text area on every surface, and the prose column's measure and left edge never move for a decoration (pinned per surface); comment editing lives in the panel; a callout's leading glyph is one grapheme; margins are sacred; everything visible in an editing surface is editable; a corner badge only on fanned blocks. The live editor's markdown face honours a closer at the caret while every non-live reader keeps the flanking rule byte for byte. Write's take panel acts on its block, never the caret block beneath it. An unsubmitted comment is kept for its block and never filed by keeping.
- **The two ceremony sheets**, Divide choosing takes and Merge choosing takes, open on a preset row (§9) with real prose side by side. **This Note's Tray** holds Leaving and Archived. **The reference panel** shows `reference` rows as a viewing aid. **Export** maps a callout to a blockquote. Full contract: SurfaceContracts, The note.

### Doors to the outside
- **Import and Copy full text** read and write the Variorum document format (`Domain/VariorumDocument`, the export's one home); a file imports as a Pool note, a folder as a book; no export path writes a row.
- **The MCP door** is authoritative in `notes/MCPSpec.md`. The rules any session can break without knowingly touching MCP: every AI write is one of §9's operations with the grant check inside its transaction and one ⌥⌘Z entry naming the client; the author's pending typing lands before any wire act; Private, Seal and Own are hers alone (no MCP road writes `ai_private_at`, `sealed_at` or `owned`); the fence answers hidden and missing with one byte-identical shape; grants are local-only and never synced; a rule an AI writes bells and never backfill-seats; the shared icon reads reach only for the rows drawn and nothing while no client is approved (P1), and it and the Private eye draw only while the `ai_marks` switch is on (VX-934), and the eye marks everything the fence holds, the daily Journal and its entries included, derived and never stamped (VX-1007); `show_in_app` never raises windows; a lock ends no MCP connection — the door answers every call while locked with one flat sentence and resumes the same connections at the unlock (VX-818). Full list: SurfaceContracts, Doors.
- **Library portability** sends and opens a library as the road's folder pair (the store and this design's key file), adopts with the current library stepping aside whole into Previous Libraries, and lands held until Resume Sync; the live library is never placed in iCloud Drive. **Library protection** is authoritative in `notes/CastleRules.md`; the road is live in EVERY build since VX-329 (`ProtectionRoad.live` — today's road deleted whole; `notes/plans/vx-329-release-switch.md`), and a store from before the design gets the pre-design face (detect by name, say, set aside whole — never read). Full contract: SurfaceContracts, Doors.

The views the model must support beyond today's surface — side-by-side, swap-and-reread, diff with optional whitespace normalization, infinite scroll, timeline as a Library view mode, the collapsible block index — are capabilities, built functional first; the UI is iterated with the author.

## 13. Build order

`notes/DetailedPlanForPhases.md` governs product advancement; fixes and debt are VX tickets. The shape: substrate (schema → operations → queries) → editor core → structural gestures → readings and views → hardening → the UI design passes with the author → sync → accounts → the mobile app (its own project) → web.

## 14. How a change lands

A change to the product lands in this document as the changed contract line, in place, under the section it belongs to, plus one pointer: the plan or fix file, a ruling id, or a QUESTIONS number. The dated narrative — her rulings in her words, the ladder, the cast, the born tickets, the PR — is appended to `notes/AppSpecRecord.md` at the same closeout, under the same section and operation or surface name. Nothing in this document records who ruled what or when; nothing in the record is ever rolled out. The deltas from the original source spec (`notes/source/SPEC.md`) and the resolved questions of its §14 are recorded in `notes/AppSpecRecord.md` §14 and `notes/AppSpecDeltaArchive.md`. `Tools/canon-size` reports the loaded set's size at every closeout; a session never removes canon to make its own change fit (CLAUDE.md, canon hygiene).

## 15. Risk register

Standing risks and why; deferred work is tickets.

1. **Live block-identity maintenance over `NSTextStorage`** is the single riskiest thing in the project: identity is maintained during editing (block IDs as attributes, exact changed ranges), never recovered by diffing. Hence headless operations first, editor phases of their own, pure boundary snapping, and the per-keystroke identity oracle in DEBUG. If an editor bug corrupts identity the store is still safe, because operations validate against the database.
2. **TextKit 2 viewport, height and scroll-to-location** is the least reliable subsystem of the chosen stack and shifts between point releases. Live geometry is adopted; what survives is re-verifying after every macOS update (`notes/TEXTKIT2_NOTES.md` §5).
3. **Hand-rolled sync** was chosen with eyes open because the engines fail this schema harder. The protection is the two-client fake-server harness and the convergence suites: a sync change without a convergence test is unreviewed (`notes/sync-postmortem-fragments.md` before touching `Sync/`).
4. **Resolved interpretations:** structural undo, not global undo; the reference panel is not a knowledge base.
5. **Decisions that must not silently regress:** jittered fractional-index positions (never REAL midpoints); live-row partial unique indexes (never bare UNIQUE); trigger-fed outbox capture; `server_seq` as the only ordering authority.
6. **Toolchain skew:** any second machine or CI must match the primary's Xcode major before its results count.

## 16. Still genuinely open

A typographic PDF export · an optional derived audit/operation log · the UI, iterated with the author.
