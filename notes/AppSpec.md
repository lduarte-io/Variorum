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

- Storage: tiny writes (an edit writes its `variant` row and stamps its note's `container` row), indexed reads, never the blob. WAL and a connection pool; all database I/O off the main thread (P2). SQLite's memory statistics are off in every process, turned off as the core library loads and before any connection opens, because with them on every SQLite allocation in the process runs inside one global mutex. Nothing in the code base reads them (pinned): with them off their readers read zero and the heap limits limit nothing, so a reader turns them back on first (VX-941).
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
- **Uniqueness is scoped to live rows.** Every uniqueness rule on a synced table is a partial unique index `… WHERE deleted_at IS NULL`, never a bare `UNIQUE`, and every such index has an apply-time repair rule (SyncSpec §7).
- Top-level entities carry a nullable `owner_id TEXT` for row-level security (S4).
- **Ordering is a fractional-index `TEXT`** (base-62 keys with per-call jitter, the pure `FractionalIndex.between`). Inserts are O(1), depth is unlimited, and no rebalance operation exists. The sort key is always `(position, id)` (SyncSpec §8).
- Every synced table carries `sync_version INTEGER NOT NULL DEFAULT 0`, the server's compare-and-set token. Outbox population is an AFTER INSERT/UPDATE trigger on every synced table, suppressed during remote apply via `_sync_applying` (SyncSpec §3).
- **Cascades are triggers, not `ON DELETE CASCADE`**, because row sync applies records out of order. Local-only RESTRICT guards (`chosen_variant_id`) stay as constraints. Triggers own exactly three things: tombstone propagation, outbox capture, and the mechanical derived-search-index capture (OverallModel §9). A tag tombstone that carries a fold pointer cascades nothing — the guard is a test of the written row's own column (`notes/plans/vx-1186/design.md` D-3).
- The table for the domain "commit" is `commit_point`. There is no variant→commit_point cascade: commits become unreachable when their variant is tombstoned and are cleaned up only by the purge design, which also thins a live take's old quiet commits (§9).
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
> Order by `(created_at, id)`, never a per-variant `seq` (a global seq collides across offline devices).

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
> **The Home wing is VIRTUAL (R-13ia-2):** rows here are ADDITIONAL wings only; every `wing_id` pointer (`container`/`tag`/`reading`/`shelf`, each `TEXT NOT NULL DEFAULT ''`) means Home when `''` — undeletable and convergence-proof by construction, no seeded row to race. Wings isolate totally: gatherings assemble, and search/tag listings/Arrivals scope, within ONE wing; the only crossings are the explicit move/copy doors and the deliberate all-wings choices — the All Wings Library (its search and ⌘K's widening row included) and all-wings Starred, each governed by her per-wing switches (`notes/plans/vx-1086-execution-plan.md`). (record §7)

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
                                               -- (never a step toward deletion; §9's Book archive); PLAIN (a timestamp)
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
> `query_spec` holds the **v2 rule grammar** (`Domain/RuleGrammar.swift` — a boolean tree of tag-by-ID and star terms: subtree matching, renameTag-proof, dead terms match nothing, and a term naming a tag a sync fold RETIRED reads as its survivor's everywhere — rules, lanes, tagging lists, group-bys (`Queries.ruleReadThroughFolds`; nothing stored is rewritten — `notes/plans/vx-1186/design.md` §7); v1 specs migrated with legacy profile/date terms GRANDFATHERED — still parsed and evaluated, never malformed; a NULL is no rule, malformed fails closed per consumer). `profile='daily'` is THE daily Journal's marker (the mint stamps it, `setDailyJournalBook` moves it, SyncSpec §7's keeper keys on it); `'journal'` is the TRAIT every deliberate notebook door mints. (record §7)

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
> A chapter is an ordered metadata row a membership points at — never a container of posts, never nested.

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
  color      TEXT,                             -- a tag's COLOUR (v1_39): one of the twelve defaults by name, or a
                                               -- custom '#RRGGBB'; NULL, an unknown name or a malformed hex reads
                                               -- as no colour, and reading never rewrites; PLAIN (structure, never
                                               -- words); CAS metadata (R-1151-4)
  folded_into TEXT REFERENCES tag(id),         -- the FOLD POINTER (v1_40): the tag a sync fold retired this row
                                               -- into; NULL on a live or deleted row; PLAIN (an id); a retired row
                                               -- cascades nothing (notes/plans/vx-1186/design.md)
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (parent_id) REFERENCES tag(id)
);
CREATE UNIQUE INDEX uq_tag_path_live ON tag(wing_id, path) WHERE deleted_at IS NULL;  -- the vocabulary is
                                               -- PER-WING; the same path in two wings = legal twins
CREATE INDEX idx_tag_parent ON tag(parent_id);
CREATE INDEX idx_tag_folded_into ON tag(folded_into) WHERE folded_into IS NOT NULL;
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
> No uniqueness (no repair class). Comment `text` is metadata under sync (server-wins CAS), deliberately not S5. `block_comment` is the SIXTH purgeable kind on the purge road (a dead block's comment refuses as a cascade victim). Travel across structural ops is the operations layer's (§9), never a trigger's.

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
--   (validated hex or ''), savepoint_cadence, history_pruning, daily_journal_book (RETIRED-AS-READ — the designation derives
--   from the 'daily' marker; the writers keep the key fresh as a cache), arrival_flash ("1"/"0", default ON — the mode-switch arrival flash),
--   hide_owned_default ("0" = SHOW badged — gatherings/listings/search, Library EXEMPT), ownership_badges
--   ("1" = on — the BOOK marks: the in-book shared mark and the owned-by chip; VX-934) and ai_marks
--   ("1" = on — the shared-with-AI icon and the Private eye; VX-934), and the wing choices (VX-1086):
--   starred_scope ('this_wing' | 'all_wings'), wings_out_of_all + wings_out_of_starred (JSON arrays of wing ids),
--   wing_colors (JSON {wing id: colour name or '#RRGGBB'}), wing_home_position (Home's slot in her order) —
--   ids, enums, hex and position keys only, so the PLAIN promise holds; defaults applied at read.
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
CREATE TABLE sync_sent (table_name TEXT NOT NULL, row_id TEXT NOT NULL, digest TEXT NOT NULL,
  PRIMARY KEY (table_name, row_id, digest)) WITHOUT ROWID;   -- v1_41: a check value for each sending of a row not
                                               -- yet heard back about, so a row's own earlier upload is known when
                                               -- it returns and never replaces a later change; empty at rest; the
                                               -- export drops it (notes/plans/fixes/vx-1334-lost-reply-change.md)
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
wing ──< container · tag · reading · shelf (wing_id)   '' = Home; isolation but for the move/copy doors and the deliberate all-wings choices (§7)
shelf ──< reading (shelf_id)                           nil/dangling = unshelved
```

## 9. Operations as a transactional API

Every mutation is one of these operations, one transaction each, through the operations layer, except sync's own writes: arriving rows are applied as rows, and the apply-time repairs and the purge write their own SQL (SyncSpec §5, §7). Row-level transitions are pinned by the operations test suites; the reasoning behind each operation is record §9 under the same name.

**The full contract of every operation — each one's rows, refusals, stamps, undo posture and doors — is `notes/OperationContracts.md`, read in full before touching `Operations/` or any operation a surface calls.** This section keeps the conventions every operation inherits, the quiet auto-commit occasions, and each operation's contract in one line, under the same subsection names.

**Conventions every operation inherits unless it says otherwise.**
- Text-changing operations update `container.last_touched_at` and churn (§10). Structural operations stamp per operation: those that rewrite a buffer or mint fresh text — plain divide, extract, `newBlock`, `moveSpanToNewTake` — churn as text edits; those that leave every existing buffer as it was and write onto fresh blocks — divide-W and the fanned divides composed from it, `divideDuplicating`, both merges, `poolDragCopy`, `takeToBlockBelow`, `takesToBlocks` — stamp `last_touched_at` without churn; the pure re-orderings (`reorder`, `moveBlock`, `reorderTake`) and the removals (`deleteBlock`, `deleteVariant`, `archiveVariant`) neither churn nor touch, so rearranging never reshuffles the library's meaningful sort (VX-991). Identity-level metadata setters are no-op guarded: nothing changes, so no touch, no churn, no outbox row.
- A sealed post refuses every authoring write under it: edits, commits, order, chosen variants, comments, presentation, take labels, savepoint names. The post itself may still be archived, deleted, retitled, tagged and added to readings.
- A locked take guards its buffer: edits refuse; branch or unlock instead.
- An `expectedText` precondition that no longer matches refuses as `bufferChangedSinceGesture` — except `autosave`'s, which RESCUES instead of refusing (its own entry below; VX-849).
- Comments and the callout frame travel to structural successors (see "Travel" below).
- Structural operations register structural undo with an exact-row redo (see "Structural undo and redo").

### Blocks, variants, savepoints
- **newBlock(container, text, at)** mints a block, one variant holding the text, and its placement; it registers undo except for type-time crystallization, which is not a gesture (`registeringUndo: false`).
- **autosave(variant, text, charDelta, expectedText?)** writes the buffer and accrues churn (§10); when the row no longer holds `expectedText` the write RESCUES — her text keeps the row, the displaced text becomes a `'conflict'` take — and a nil snapshot is the blind write, never a fabricated empty one (VX-849).
- **commit(variant, kind = manual, message?)** appends a `commit_point` of the take's current text and counts as a major revision; refused on a locked take and under a seal.
- **Quiet auto-commits** are commits with `kind = 'auto'`, deduped against the take's last savepoint when the text is unchanged. Two are cadence occasions governed by the `savepoint_cadence` setting: the idle backstop (`idleAutoCommit(post)`, at most one per idle period, `idle_commit_hours` default 2) and `closeAutoCommit` when a note with unsaved changes stops being shown anywhere (the phone asks a read first — `Queries.leavingSavepointCandidates`, the op's own rule — then writes exactly the takes it lists through `closeAutoCommit(_:takes:)`, each re-checked in the one transaction: the same occasion and rows, a take dirtied by another writer after the read being the next leaving's; VM-71, `notes/plans/fixes/vm-64-timing-and-lags.md`). The rest are insurance and always on: sealing a post; locking a dirty take; a structural undo about to overwrite a buffer edited since the operation; a cross-block compound about to overwrite the takes it edits (`insureTakes`); an every-take edit about to overwrite the takes it edits (`editTakesAtomically`; VX-1142); `moveSpanToNewTake`'s pre-move savepoint; a restore about to replace a buffer's words (`restoreCommit(…, insuringBuffer:)`, passed true by the flush-first restore doors on both platforms — QUESTIONS #274); and the MCP door's two brackets, `edit_take`'s and `restore_commit`'s ("before/after ‹client›'s edit", "before/after ‹client›'s restore", each deduped, the after-stamp +1 ms; `notes/MCPSpec.md`).
- **Thinning old quiet commits:** by default the purge road removes a take's quiet commits older than 90 days beyond its newest ten (`Domain/SavepointPruning`); a ⌘S commit is never thinned, and the `history_pruning` setting's "keep every one" thins nothing.
- **restoreCommit(variant, commit, insuringBuffer: false)** loads a commit's text into the buffer, old commits remaining (I5); with `insuringBuffer` it first keeps one quiet savepoint of the words it replaces, and the restore doors pass it true (QUESTIONS #274).
- **renameCommitPoint(commit, message?)** sets or clears a savepoint's `message`, never its text; refuses under a seal, allowed on a locked take (PROVISIONAL #121).
- **branchVariant(block, fromVariant)**, the default gesture, mints a take inheriting the text, right after its source in the fan (R-1236-7); **newBlankVariant(block)** mints an empty one at the fan's end.
- **bringBackCommitAsTake(commit)** mints a savepoint's text as a new take at the fan's end, never chosen; branchVariant's posture — no touch, no churn, no undo entry (VX-431).
- **bringBackFromLineage(source, onto)** mints a take from a lineage relative's take or commit, never chosen, NULL parent; it refuses a source outside the target's lineage neighbourhood (`notInLineage` — the fence lives in the operation) (VX-801).
- **moveSpanToNewTake(variant, span, expectedText)** moves a span, exactly as selected, out of a take into a new take on the same block after a quiet savepoint, in one undo entry; the source keeps its remainder, and empty is legal (I10 untouched).
- **editTakesAtomically(edits, undoLabel)** rewrites the buffers of any number of takes, across blocks, in one transaction, all or nothing: a take it may not edit, or one whose buffer no longer holds its `expectedText`, refuses the whole batch; each take it changes is first insured by a quiet savepoint when dirty; an edit that changes nothing writes nothing; one undo entry under the caller's label; the Mac's Delete in Every Take and Replace All in Every Take are its doors (VX-1177).
- **lockVariant / unlockVariant** set the take's guard; locking a dirty buffer first appends one quiet auto commit; refused under a seal.
- **archiveVariant / deleteVariant** archive or tombstone a take; either refuses the block's last live active take (I10), and a deleted take must not be any slot's chosen variant — the operations-layer check is the only live enforcement.
- **`default_variant_id`** is set at `newBlock`, moves on the delete or archive of the variant it names, and is never NULL while the block is live; `container_block.chosen_variant_id` wins wherever a pointer exists.

### The split taxonomy
One snapping rule serves every cut, the Domain `BoundarySnapping`: between any two words and at newlines, a word-edge floor with a gentle settle onto sentence ends and newlines (S4-22); the typed Return's mid-word cut takes the word's START (VX-806).

- **extract(blockA, span)** — the source survives: a boundary-adjacent prefix or suffix of A's active take becomes adjacent block B, derived_from A; a middle span is a divide.
- **divide(blockA, cut)** — the source is consumed: a single-take block is cut in place (A keeps the text before the cut, C is minted after it); start and end cuts refuse (`invalidCut`); a fanned block's default is keep-on-top, composed from divide-W's parking rule.
- **divideW(blockA, marked takes with cuts, displayedVariantID?)** — the ceremony, "Divide choosing takes…": A is preserved whole as lineage while its marked takes' halves mint B and C where A stood; refuses when every take parks at the same end (`divideSideWouldBeEmpty`, I10 at birth); reversible through `placeBlock`.
- **divideDuplicating(blockA, displayedVariant, cut)** — the displayed take's halves seed B and C, and every other active take is duplicated whole onto both; A is released whole; one undo entry.
- **merge(B, C)** — mirrors divide-W: mints A′ whose one take is chosen(B) + one newline + chosen(C), the rendering join, byte-exact, on every merge door (the delete keystrokes keep their own join, `MergeJoinRule`); B and C are released to lineage; fans are never cartesian-producted.
- **mergeCeremony(B, C, pairings, carries)** — "Merge choosing takes…" (S4-23): each hand-placed pairing mints one joined take and each carried take rides onto A′ whole; zero pairings and zero carries refuse; a merge with no fan is byte-identical to `merge`.
- **takeToBlockBelow(block, take) / takesToBlocks(block)** — a take, or every other take holding text, becomes a block of its own below its block, derived_from it; each source take is archived there with its commits, label and lock, and one undo entry takes it all back.
- **poolDragCopy(P → post, at, includeFan = false)** copies a scrap into a draft with a `pool_copy` lineage edge; P stays — pool to draft is the only copy direction.
- **importDocument(file) / importBook(folder, shelfId?)** read the Variorum document format as the exact inverse of the export, one transaction and one compound undo entry each; no export path ever writes a row.
- **moveBlock / reorder / placeBlock** move a placement to another container (I2 by the live-unique index), re-position it (`FractionalIndex.between`), or place a live block that has none.

### Deletion, restoration, the tray
- **deleteBlock(block, requiring: precondition = .none)** tombstones the block and its placement, the trigger cascade taking its children; the seam carve's `.emptyWithNothingUnshown` precondition is re-checked inside the transaction, never against the editor's stale projection.
- **restoreBlock(block)** revives the block and the children on its exact `deleted_at` stamp (independently deleted rows stay dead), then places it into `last_container_id`.
- **restoreContainer(container)** applies the same exact-stamp rule over the note's placements, blocks, memberships, post tags and references; rows whose story diverged stay as they are.
- **restoreReading(reading)** revives its chapters and memberships on the exact stamp; a membership whose post has since died stays dead; no undo entry.
- **sweepEmptyTrashBlocks(blockIDs)** — the Trash's empty-block sweep: one transaction re-reads the predicate and mints a purge intent only for the confirmed blocks that still qualify; no undo entry (VX-800).
- **Structural undo and redo** are session-scoped and in-memory and cover structural operations plus three buffer-writing acts, one entry each (`editTakesAtomically` and the wire's `edit_take` and `restore_commit`), and every other MCP-door write but `save_commit`; ⌘Z stays text undo and the two stacks never interleave; each registration carries its inverse and an exact-row redo, so IDs survive both; undo and redo emit ordinary operations, so sync never learns they exist; doors ⌥⌘Z and ⇧⌥⌘Z, never ⌘⇧Z; a half runs only after its partner changed something (PROVISIONAL #226).

### Posts, seals, extents, versions
- **lockPost / unlockPost** seal and unseal a post, auto-committing dirty live buffers first; `unlockPost` refuses `noteInSealedBook` while a live sealed book holds the note.
- **setPostWordTarget(post, words?)** sets a per-post words target — display and progress only, never a refusal elsewhere (PROVISIONAL).
- **saveNoteVersion / restoreNoteVersion / promoteNoteVersion** — whole-note versions: a version is a full family copy born archived and sealed (`archived_at == created_at` is the classifier); a restore preserves the note's identity; a version's one home is Note ▸ Versions; Save a Version is one ⌥⌘Z entry, and restore and promote register none (R-1236-6; PROVISIONAL #229).
- **divergePostForReading(post, reading)** gives this book its own copy of a note in the original's exact slot, the original living on elsewhere; curated books only; one undo entry.
- **duplicateAsVersion(_:tags:) / promoteLens** make per-block copies; Duplicate with Tags applies the source's live tags through the one application road, so living books hear the copy; an undated, untitled source's copy takes the source's creation day (`Domain/DuplicateDay`), `created_at` never forged.

### Readings, intake, ownership
- **addPostToReading / removePostFromReading / assertReadingAcceptsPosts(reading)** — the gate (missing, wrong kind, locked, at capacity) is a standalone core read, so a door can refuse before minting.
- **newPostInReading(reading, at: InsertPosition = .end)** mints a note into a book at a placement in the one membership write; a stale anchor falls back to the chapter's end, never a refusal (VX-1039).
- **Intake is event-driven:** a living book hears the applying act only (`applyTag` and `setStarred` through the one application road) and the pure `Domain/IntakeDecision` seats or bells; un-tag and un-star are non-events, so a rule's "not" is checked when a tag is put on, never when one comes off — taking the excluded tag off brings no note in, and a gathering is the list that changes as tags come off (R-1236-27); tombstone means decided; removing a rule never untags; an MCP client's act never seats a note where membership would fence it. **seatArrival / dismissArrival** judge, and every road that mints, re-poses or demotes-to an arrival stamps `arrival_provenance`.
- **proposeNotesToBook(client, book, notes, reason?)** — the wire's proposal: each named note bells as an arrival stamped `proposed`; an AI proposal is never a seat on any road.
- **saveFilterAsGathering(reading, filter)** mints a gathering from association and filter.
- **Ownership:** one pure consult, `Domain/OwnershipDecision`, read after the capacity gate, gives the copy-or-move choice when an owned book meets a note membered elsewhere and copy only when a plain book meets a note owned elsewhere; **setReadingOwned**, **copyPostIntoReading**, **movePostIntoReading** and the revival pass (the earliest-created membership stands) keep the exclusivity.
- **sealReading / unsealReading** — a sealed book is Finished plus text immutability: shared members fork in place first and every member is sealed on the book's exact stamp; unsealing unseals the stamp-matched members and reopens the book with the catch-up.
- **deleteReadingWithNotes** — the owned book's second delete choice: the book and its member notes on one stamp, which `restoreReading` returns whole.
- **The book name guard is PER-WING:** every mint and rename checks collisions only among the target wing's live, unarchived readings, so names may twin across wings (VX-816).
- **duplicateReading(name, deep)** copies configuration, not state; an owned source duplicates deep only; a gathering never duplicates.
- **setReadingOutflow(reading, tagIDs)** sets the chosen outflow set, every tag live in the book's wing; **setReadingHideOwned(gathering, Bool?)**: nil follows `hide_owned_default`.
- **shelveInDailyJournalBook(post)** files the day's entry into the daily Journal as ordinary membership and never throws; any `reading_post` row for the pair, live or tombstoned, means the pair is decided; its convergence under sync is SyncSpec §7's keeper repair.
- **newJournalEntry(entryDate)** mints a fresh entry for the day, refusing before minting on a finished, sealed, full or malformed Journal; several entries a day are legal (VX-797).
- **shiftEntryDate(post, byDays)** moves the stored day by whole days — no touch, no churn, no undo entry, legal under a seal (VX-587).
- **createSection / renameSection / deleteSection / reorderSection / assignPostToSection / restoreSection** — chapters, curated readings only: a locked reading freezes chapter structure while rename stays free; deleting a chapter leaves its memberships dangling as unsectioned; no undo entry.
- **setReadingWordTarget / setReadingMaxPosts** refuse non-positive values and a locked reading; `word_target` is display only, and lowering `max_posts` below membership is legal.
- **convertSmartReadingToCurated(reading, order: nil)** binds a gathering into a book in place: the assembly materializes as membership rows and the rule stays on the row, so the bound book keeps collecting (PROVISIONAL #46).
- **setJournalTrait(reading, on)** sets `profile` to `'journal'` or `'book'` (the `'daily'` book refuses); **setDailyJournalBook** moves the `'daily'` marker with the designation; **setShelfPinned / Queries.shelfPins** read and write `reading.starred`.
- **Book archive — archiveReading / archiveReadingWithNotes / unarchiveReading:** kept-but-out-of-view forever; auto-ingestion pauses and explicit adds land; Finished, Sealed and locked are orthogonal; no undo entry (PROVISIONALs #179).
- **The daily Journal** derives from the `'daily'` marker (`Queries.dailyJournalBookID`); her delete of it lands, stamping the tombstone `profile='daily_deleted'` (VX-436).
- **The Bookcase operations:** shelves (deleting one returns its books to unshelved), **ensureWelcomeShelf** adopting by role, the union star, wings (deleted only when empty), and **moveReadingToWing / moveWingContents**, which move members whole with tags adopting by path and register no undo (PROVISIONALs #170–#178); the wing choices — **setStarredScope · setWingTakesPartInAll · setWingShownInAllStarred · setWingColor · placeWing** — synced `setting` keys, no-op guarded, undo-less, `createWing` minting past Home's stored place and `deleteWing` pruning the dead wing's id from the choice keys (`notes/plans/vx-1086-execution-plan.md`). **A book whose wing is gone reads as Home's EVERYWHERE** (VX-1021, VX-1133): the Bookcase, its counts, bulk tagging and the outflow, the shelf doors, the saved filter's association, the copies' tags, the name guard, the rule read and the living books.
- **setMembershipPinned(readingPost, Bool)** pins a note within one book: pinned memberships float above the book's sort in the one order home (`Queries.assembleReading`) everywhere the order renders; a finished or sealed book refuses (A-808-12).
- **Lanes** (gatherings only): a note files under the first lane whose rule it matches, resolved in the one order home; **setGatheringLanes** replaces the set whole; **moveNoteToLane** is one act through the one application road and one ⌥⌘Z entry, refusing to remove a tag beyond its set unless allowed; **newPostInGathering(inLane:)** births a note wearing what both rules need; a laned bind mints one chapter per lane; **setTagColor** sets one tag's colour, a default or a custom hex, no-op guarded on its canonical spelling (VX-1037; the value R-1151-4).

### Tags, comments, presentation, references
- **renameTag(tag, newName)** rewrites the subtree's materialized paths in one transaction; **applyTag / removeTag** insert or tombstone an application (`post_tag` targets must be posts); **deleteTag(tag, removing: plan)** deletes the tag's subtree and, of what the confirmed plan lists and still stands, the lanes and gatherings whose rule can never match again (a gathering to the Trash), the tag's entry in a tagging list and a stored group-by, never writing a rule, in one structural-undo entry that puts all of it back (R-1186-1, `notes/plans/vx-1323/design.md`); **deleteUnusedTags(ids)** deletes only wholly confirmed subtrees that nothing wears and nothing names (VX-840, R-1186-5).
- **addBlockComment / editBlockComment / deleteBlockComment / restoreBlockComment** — delete is a tombstone, and deleted comments stay visible and resurrectable; **purgeBlockComment** is the true delete, on the purge road; all comment writes refuse under a seal (PROVISIONAL #23).
- **Travel.** Comments ride structural successors and the copy roads as fresh owner-stamped rows preserving the source's `created_at`; deleted comments never travel.
- **setBlockPresentation / updateBlockPresentation** are identity-level and refuse under a seal; successors inherit the frame, and merge keeps it only when both sources agree (PROVISIONAL #24).
- **setBlockName / setTakeLabel** are identity-level metadata; a seal refuses `setTakeLabel`.
- **addReference / removeReference / updateReferenceViewState** insert, tombstone and update `reference` rows.
- **resolveSyncConflict(variant, losingText, label = 'conflict')** inserts the losing text as a new take on the same block at the fan's end (S5); it lands even under a seal.

## 10. The "80%-edited" sort

Two stamps per post: `last_touched_at` (every keystroke) and `last_major_revision_at` (meaningful edits). The editor reports a character delta per edit; `churn_accumulator` (inserts and deletes, equal weight) accrues against `baseline_length`. When `churn / max(baseline, 1) ≥ threshold` (the `major_revision_threshold` setting, default 0.8), the operation stamps the major revision, resets the accumulator and rebaselines. A manual commit also stamps. A reading's `sort_field` picks the stamp; journals sort by `entry_date`. The date sort orders EVERY note: a note with no entry date takes the day it was written — the Library's own date rule, so a book and the Library order the same notes the same way (VX-758). Churn math is a pure Domain function. The Library's day filter answers "notes edited on this day" as the union of the last-edit stamp and any savepoint written that day. The Timeline's stamp lenses list the standing wing — or every wing taking part, under All wings (VX-1188, `notes/plans/vx-1086-execution-plan.md`).

## 11. Sync architecture

**Authoritative: `notes/SyncSpec.md`.** Read it in full before touching sync, custody or any schema. In summary: a hand-rolled, state-based row sync over Supabase/Postgres; a dumb server (compare-and-set plus a per-tenant `server_seq` changefeed); all merge intelligence client-side — conflict-as-variant for `working_text` (S5), server-wins for metadata, apply-time repairs for every live-unique index, deferred-FK batch application, a trigger-fed coalescing outbox with apply-mode echo suppression; the wire is end-to-end-encrypted ciphertext sealed at the payload serializer; multi-tenant with row-level security; the migration-lockstep rule (SyncSpec §12) governs every schema change.

## 12. Views and the UI stance

Many views over one store is the point: each is a different traversal that stress-tests a different edge of the model, and a view that is tortured to build reveals a weak spot in the model. The load-bearing constraint throughout is P3's split between cheap reading and one focused editor. This section states the stance and the rules that cut across surfaces. **The full contract of each surface — every ruled behavior of the Library, the Bookcase, the note's modes, search, import, the MCP door, portability and protection — is `notes/SurfaceContracts.md`, read in full for every surface an effort touches, at preflight.** The design records are the plan files named there and `notes/plans/phase-13-ui-design.md` (rulings R1–R94); the narrative behind every line is record §12.

### The app
- **Two voices, exactly two: Terminal (leads) and Study**, each with tokens and idioms; light designed first; dark a fully black room in both voices under every palette; all fonts macOS-shipped; Study the fresh-store default while an existing store keeps its voice. A colour palette layers under the voice through one pure rule (`PaletteDerivation`); a store with no palette wears the sea-glass, the icon's colour, and the voice's shipped colours live on as Classic (VX-710); appearance (follow system, light, dark) is a local preference. On the phone the whole look is the device's own — the voice, the palette, the note's background (the paper or the cream), the size of her words and the appearance — kept on the device and never read from or written to the library's synced settings, so a look chosen on either device moves the other nothing (VM-247). No literal colour exists outside the token layer but on the pins' named allow-lists (pinned).
- **The sidebar:** Bookcase · Library · Pool · Snippets · Archived, with the Trash door on the Library masthead; an Open list, a Starred list, and the AI section near its bottom (SurfaceContracts, The app — VX-679); a quiet search field in its top band — a door into the Library's one search, never a second finder (VX-822). Library is everything; Pool is bookless notes; Snippets is the scraps area. ⌘K is the palette; ⌘N is New Post; Settings (twelve searchable panes — Wings after Tags, VX-1088) is tag management's home.
- **Messages carry a kind on the one status seam: refusal, offer, receipt**, decided at the door. The synced `receipt_style` (toast, quiet, off; quiet by default) governs receipts only, as a muted line at the bottom bar's trailing end; refusals and offers always toast; a door that did nothing speaks a refusal. The seam is one brain on both platforms; the phone's face is one line that shows refusals and removals only (SurfaceContracts, The app; `notes/plans/fixes/vm-55-wings-underneath.md`). An AI write's line is a receipt carrying a one-press "Open ›" door (⌥⌘O, "Show the AI's Last Change", alive past the fade and under off). A toast never covers the quick-entry band; the Pool hosts the shared `QuietReceiptLine` at its foot. The sync row speaks a long round’s progress ("Syncing — 40,000 of 108,000" · "— 40,000 so far" with no server total · "— saving 12,000 of 108,000"; byte-unchanged "Syncing…" otherwise) and the one-writer belt’s refusal as its own calm retrying state, typed, never string-matched (`notes/plans/fixes/vx-500-sync-followups.md`).
- **The commit vocabulary:** the app says "commit" wherever a savepoint is named; the sentences that define it say "saved moment"; ⌘S always commits (every way of leaving the name field but ⎋ files; one filing per press; the take the ask named). Full rule: SurfaceContracts, The app.
- **First open:** no popup ever greets a first open; the app's own asks wait for days of use and calm moments and are always answerable in Settings. A fresh store opens on the Bookcase with quick entry at its foot and one welcome card in the band, doors yes · no only (VX-559); the tour (ring and cards, no dimming, Mac-only — thirteen steps, the closing passphrase and twelve-words cards that skip when their ask is not owed, and a five-stop leg that drives its landings and mends a deletion-broken seed, R-292-11/13/17, VX-736) is re-enterable from Help. The seed set and the capture microsyntax (`{#tag/path}`, `{t:"…"}`) are in SurfaceContracts, The app.
- **Keyboard family:** ⌘[ ⌘] indent; ⌥⌘[ ⌥⌘] back and forward; ⌘← ⌘→ back and forward too while no text input holds the keyboard (VX-560); ⌥⌘N a new note in the focused book (VX-570); ⌥⌘S Export Note… (VX-125); ⌥⌘L Move to Wing… and ⇧⌥⌘L Copy to Wing… (VX-632); ⌥⌘J shift the mounted dated note's date a day earlier (VX-587); ⌘↑ ⌘↓ step a book's notes while reading (VX-563); ⌘1–⌘9 go to a wing outside a note, in her order (Settings ▸ Wings; VX-824, VX-1088); ⌘; ⌘: spelling, once (VX-798); ⌘⏎ files the new-note box without opening (VX-911); ⌥⌘Z ⇧⌥⌘Z structural undo and redo (never ⌘⇧Z); ⇧⏎ the in-block newline; the merge chord said on every face from the capability registry.

### The Library
Everything, as List, Cards or Timeline (Cards always shows notes), with a muted time stamp whose hover is the whole fact, `sort ▾` and the day filter in List and Cards, and the controls row that never changes its line count as the author types, sorts or searches. A return within the session lands where she left it (VX-823). **Search is the one finder:** full body-text over the living corpus on a local-only derived FTS5 index, accent and case folding, versions fenced, archived and commits behind explicit facets, the Trash out; it scales with matches, never the corpus (P1, pinned); a passage click lands in Write at the block with the match selected. The Library and its search are hide-owned-exempt. **All wings:** picked from the wing dropdown's last entry, the Library — alone among the surfaces — lists every wing taking part, rows wearing their wing's colour, search and ⌘K's widening row crossing with it; any deliberate switch ends it (`notes/plans/vx-1086-execution-plan.md`). Full contract: SurfaceContracts, The Library.

### The Bookcase and books
Shelves as a mode-row strip led by the virtual starred shelf; solo and All; Unshelved at the top of All; Welcome for the seeded content; the № census; order a–z or last edited (my order stepped back); no search box and no time filter. A book's Arrivals live on its masthead icon and the one word is "Arrivals"; the door opens the full-book-area review — every waiting row wearing why-it-waits and since-when, multi-select with the bulk doors and keyboard judging — and opening a waiting row never seats. Pinned notes float above the book's sort everywhere the order renders, marked on the tables of contents only. The Book Panel, the wing switcher (the app's one wing follows the focused note), the book settings sheet with its Collecting sentences and state doors (Finished, Seal/Unseal, Own/Stop Owning), the membership choice sheet on every ownership refusal, Delete with the owned book's two choices and Archive in Delete's place on the daily Journal, the badge family, and the book's mode row Outline · List · Index · Book · Read (List: the Library's row scoped to the book with the Library's info panel beside it, VX-1084, VX-1105; tags inside a book behind one per-book switch, VX-1038) whose every open door lands in Write at the author's block. A gathering's LANES render everywhere its order renders — lane headings where chapter headings stand, an empty lane keeping its heading, "unfiled" trailing only while it holds a note, the quiet "also:" mark, the move with its tag-removal ask, each lane's own "+" — and a tag's chosen colour, one of twelve defaults or a custom hex, rides every pill the one chip renders and the tag's name on a book's headings and settings, the rule editor and the tag pickers (VX-1037, VX-1109; the run records `notes/plans/vx-1085-execution-plan.md` and `notes/plans/vx-1151-execution-plan.md`). Full contract: SurfaceContracts, The Bookcase and books.

### The note
- **The mode row: Write · Takes · Read · Lenses · Compare · Blocks · Canvas** (⌘1–⌘7 from the one order; Canvas is Debug-only, so Release has six). A note first opens in Write with per-note mode memory; the session's first open shows the start in every mode and an in-session re-open restores the page the author left. Takes is single-column fan work with the lens-aware `show ▾` filter; Read carries the in-place `edit · read` switch (P3's one live editor through `PaneTextAuthority`); Lenses is the one home of all lens machinery; Compare holds Outline; Blocks is the power-user workbench; Canvas is a view on a post or the scraps area.
- **The editor language.** Boundaries invisible at rest, dotted seams on a global toggle; the editing indicator a setting. Comments and callouts render in the whitespace gutter outside the text area on every surface, and the prose column's measure and left edge never move for a decoration (pinned per surface); comment editing lives in the panel; a callout's leading glyph is one grapheme; margins are sacred; everything visible in an editing surface is editable; a corner badge only on fanned blocks. The live editor's markdown face honours a closer at the caret while every non-live reader keeps the flanking rule byte for byte. Write's take panel acts on its block, never the caret block beneath it. An unsubmitted comment is kept for its block and never filed by keeping.
- **The two ceremony sheets**, Divide choosing takes and Merge choosing takes, open on a preset row (§9) with real prose side by side. **This Note's Tray** holds Leaving and Archived. **The reference panel** shows `reference` rows as a viewing aid. **Export** maps a callout to a blockquote. Full contract: SurfaceContracts, The note.

### Doors to the outside
- **Import and Copy full text** read and write the Variorum document format (`Domain/VariorumDocument`, the export's one home); a file imports as a Pool note, a folder as a book; no export path writes a row.
- **The MCP door** is authoritative in `notes/MCPSpec.md`. The rules any session can break without knowingly touching MCP: every AI write is one of §9's operations, decided and run in one uninterrupted turn (an edit-rung act re-checks the grant inside its transaction — R-1236-8), and every one but `save_commit` is one ⌥⌘Z entry naming the client; the author's pending typing lands before any wire act; Private, Seal and Own are hers alone (no MCP road writes `ai_private_at`, `sealed_at` or `owned`), and so is deleting a tag (no MCP road deletes one — R-1186-8); the fence answers hidden and missing with one byte-identical shape; grants are local-only and never synced; a rule an AI writes bells and never backfill-seats; the shared icon reads reach only for the rows drawn and nothing while no client is approved (P1), and it and the Private eye draw only while the `ai_marks` switch is on (VX-934), and the eye marks everything the fence holds, the daily Journal and its entries included, derived and never stamped (VX-1007); `show_in_app` never raises windows; a lock ends no MCP connection — the door answers every call while locked with one flat sentence and resumes the same connections at the unlock (VX-818). Full list: SurfaceContracts, Doors.
- **Library portability** sends and opens a library as the road's folder pair (the store and this design's key file), adopts with the current library stepping aside whole into Previous Libraries, and lands held until Resume Sync; the live library is never placed in iCloud Drive. **Library protection** is authoritative in `notes/CastleRules.md`; the road is live in EVERY build since VX-329 (`ProtectionRoad.live` — today's road deleted whole; `notes/plans/vx-329-release-switch.md`), and a store from before the design gets the pre-design face (detect by name, say, set aside whole — never read). Full contract: SurfaceContracts, Doors.

The views the model must support beyond today's surface — side-by-side, swap-and-reread, diff with optional whitespace normalization, infinite scroll, the collapsible block index — are capabilities, built functional first; the UI is iterated with the author.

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
5. **Decisions that must not silently regress:** jittered fractional-index positions (never REAL midpoints); live-row partial unique indexes on synced tables (never bare UNIQUE); trigger-fed outbox capture; `server_seq` as the only ordering authority.
6. **Toolchain skew:** any second machine or CI must match the primary's Xcode major before its results count.

## 16. Still genuinely open

A typographic PDF export · an optional derived audit/operation log · the UI, iterated with the author.
