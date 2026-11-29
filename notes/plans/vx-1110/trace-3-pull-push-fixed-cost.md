# VX-1110 — Trace T3: the pull and push legs on a round with nothing to do

**Tracer:** T3 (Opus, read-only). **Brief:** `notes/plans/fixes/vx-1110-mac-always-syncing.md`, section T3.
**Status:** COMPLETE (2026-11-28) — Q1–Q5, the facts wanted, the open items and the fix options below.

Marks: **TRACED** = the code path read end to end; **INFERRED** = reasoning past what was read.

Code read at the worktree's HEAD `a5d5350bb` (branch `vx-1110-mac-always-syncing`). An earlier read-only trace of the
same round exists (`notes/plans/vx-1033/phone-sync-lag-report.md` §4a–§4c, written against main `37cf317fe`). Per the
orchestrator's pointer, questions 1, 4 and 5 VERIFY that list against today's code; the depth goes to question 2.

---

## Q1 — every server call and local transaction, `engine.pull` then `engine.push`, 0–3 new rows, empty outbox

The scheduler's round (`Sources/VariorumCore/Sync/SyncScheduler.swift:212-334`) is, in order: the janitor's
pre-pass `reconcileLedger()` (:239-257) → `engine.pull` (:263) → `engine.push` (:266) → `janitor.sweep()` (:281-287)
→ the orphan heal only when the pull stalled (:298-307). `status.isSyncing` is set true at :217 and false at :330,
so all of it is "Syncing". TRACED.

### Q1a. `engine.pull` (`SyncEngine.swift:556-558` → `pullRound` :578-897)

| # | Step | Network | Local | Where |
|---|---|---|---|---|
| P1 | `refuseIfAccountMismatched()` | none in Core: two injected async closures (`boundAccount`, `signedInAccount`); what they cost is app-side | — | `SyncEngine.swift:582`, :153-160 |
| P2 | `roundCrypto()` → `keyProvider.currentKeys()` | none | Keychain or session memory (app-side provider) | :585, :195-201 |
| P3 | `roundDeviceIdentity()` → `keyProvider.deviceIdentity()` | none | same provider | :590, :1086-1092 |
| P4 | `verifySchemaLockstep()` → `transport.schemaVersion()` | **1 call: `sync_schema_version`** (+1 on a 401 refresh-and-retry) | — | :591, :955-961; `SupabaseTransport.swift:107-129` |
| P5 | `SyncChallengeSigner(...)` constructed | none yet (lazy) | — | :593-595; `KeyProofChallenge.swift:52-62` |
| P6 | read the cursor | — | read txn: one `sync_state` PK lookup | :596, :1071-1075 |
| P7 | `PullStage.plan` | — | read txn: the stage header (one `sync_state` PK row) — see Q3 | :607-609 |
| P8 | (only on `.discardThenFresh`) `PullStage.clear` | — | write txn | :615-616 |
| P9 | first window: `signer.call("sync_pull")` → `nextProof` finds the stash empty → **`sync_challenge(8)`** then **`sync_pull`** (with `for_device` = the device id, because `fetchCursor == since`) | **2 calls** | — | :661-665; `KeyProofChallenge.swift:95-106`; `SupabaseTransport.swift:236-239`, :90-97 |
| P10a | EMPTY window → `break` | — | — | :666 |
| P10b | 1–3 rows: decrypt each (`crypto.decryptFromWire`), `PullStage.encode`, then **write txn** `PullStage.stage` (rows + header) | — | write txn ∝ window | :673-680 |
| P11 | 1–3 rows: the inner loop goes round again — **a second `sync_pull`** (nonce from the stash, `for_device` = nil); it comes back empty → `break` | **+1 call** | — | :643-666 (the loop exits only on an empty window, :666) |
| P12 | `sync_pull_remaining` | **0 on an idle round**: asked only once `reportsProgress` arms, i.e. a full 2,000-row window or a resumed stage | — | :683-692, :567-573 |
| P13 | `PullStage.rows` | — | read txn: every staged row (0–3 rows) | :699 |
| P14a | EMPTY batch → the marker check (Q2) → return | — | read txn: two `sync_state` PK existence reads; a write txn ONLY when a marker is set | :721-741 |
| P14b | 1–3 rows → the save: `applyingRemoteShieldedFromCancellation` — one apply-mode write txn: cursor belt, stage continuity check, FK fixpoint, per-row merge/write + `recordSeq`, `runPostApplyRepairs` (Q2), `setCursor`, `PullStage.clear` | — | write txn ∝ batch, plus Q2's passes | :757-894 |

### Q1b. `engine.push` with an empty outbox (`SyncEngine.swift:227-408`)

| # | Step | Network | Local | Where |
|---|---|---|---|---|
| U1 | `refuseIfAccountMismatched()` | app-side closures | — | :232 |
| U2 | `roundCrypto()` | none | provider | :235 |
| U3 | `verifySchemaLockstep()` | **1 call: `sync_schema_version`** — paid BEFORE the outbox is looked at | — | :236 |
| U4 | signer constructed | none (never used: no chunk) | — | :239-241 |
| U5 | outbox snapshot `SELECT table_name, row_id FROM sync_outbox` → empty → `break` | — | read txn | :244-254 |

So an empty push costs ONE network call, the schema-version check, and it is pure redundancy on a round whose pull
made the same check a moment earlier. TRACED.

### Q1c. The janitor's two passes (verified against `PurgeJanitor.swift` today — T1 owns their depth)

- `reconcileLedger()` (`PurgeJanitor.swift:297-340`): `preflight()` (:87-104) = `currentKeys()` + **`sync_schema_version`**
  (:97) + a NEW signer; then a read txn for the scan point and acknowledged floor (:311-314); then
  `signer.call("sync_purge_ledger")` = **`sync_challenge(8)` + `sync_purge_ledger`** (:315-317). Empty page → return
  (:322). **3 calls.**
- `sweep()` (`PurgeJanitor.swift:132-276`): its own `preflight()` = **`sync_schema_version`** + a signer (:134); then
  `reconcileLedger()` AGAIN (:145) = **3 more calls** (its own preflight, so its own schema check and its own
  challenge batch); then `signer.call("sync_horizon")` on the sweep's signer, whose stash is still empty =
  **`sync_challenge(8)` + `sync_horizon`** (:155-158). **6 calls.** Then local work only on a nothing-to-purge round
  (`collectRoots`, per-root expand+verdict, the savepoint-pruning scan) — T1's subject.

### Q1d. The round's network round trips — the earlier report's list, VERIFIED

The vx-1033 report's §4a list (13 sequential calls on an idle round) **still holds line for line** against today's
code; only line numbers needed checking, and they match (`SyncEngine.swift:591`, :643-666, :236; `PurgeJanitor.swift:97`,
:134, :145, :155-158, :297-317). TRACED.

| Leg | Calls | Count |
|---|---|---|
| pre-pass `reconcileLedger` | `sync_schema_version` · `sync_challenge` · `sync_purge_ledger` | 3 |
| `engine.pull` | `sync_schema_version` · `sync_challenge` · `sync_pull` (· a 2nd `sync_pull` when ≥1 row arrived) | 3 (4) |
| `engine.push` (empty outbox) | `sync_schema_version` | 1 |
| `janitor.sweep` (nothing eligible) | `sync_schema_version` · [`sync_schema_version` · `sync_challenge` · `sync_purge_ledger`] · `sync_challenge` · `sync_horizon` | 6 |
| **Total** | 5× schema version · 4× challenge · 2× purge ledger · 1–2× pull · 1× horizon | **13 idle / 14 with 1–3 rows** |

Correction to the earlier report's tally: it says "5× `sync_challenge`"; the calls it lists are FOUR challenge
fetches (pre-pass reconcile, pull, the sweep's nested reconcile, the sweep's horizon). The sweep's own preflight
signer and the pre-pass signer each fetch once; the push signer never fetches. Its total of 13 is right because it
lists 5 schema checks + 4 challenges + 2 ledgers + 1 pull + 1 horizon = 13. TRACED.

Of the 13, **8 repeat a call the same round already made**: 4 of the 5 schema checks (the pull's, the empty push's,
the sweep preflight's and the nested reconcile's, beside the pre-pass's), 3 of the 4 challenge fetches (one signer
per leg; the push's never fetches), and 1 of the 2 ledger reads (the sweep's nested `reconcileLedger`, run right
after the pre-pass ran the same one — the code's own comment at `PurgeJanitor.swift:143-144` calls it "cheap"). The
5 distinct calls an idle round needs are one schema check, one challenge batch, one ledger read, one pull, one
horizon. Removing the 8 changes no verdict — INFERRED (a fix's ladder would have to prove it; a schema-marker flip
between legs is the one case to argue).

Auth: `AuthSession.currentSession()` (`App/Variorum/Shared/AuthSession.swift:621-629`) returns the in-memory token
and refreshes single-flight only inside `expiryMargin` of expiry (:624-627, :638-656), so a token refresh is
**+1 call (`auth/v1/token`) about once per token lifetime**, not per round; a server 401 adds one refresh + one
retry for that call (`SupabaseTransport.swift:260-274`). TRACED.


---

## Q2 — the post-apply passes on an EMPTY window or a window of a few rows, and their markers

### Q2a. The two roads into `runPostApplyRepairs` from a pull

1. **EMPTY window** (`SyncEngine.swift:721-741`). One read transaction runs two primary-key existence probes on
   `sync_state` (`sample_dedupe_pending` via `sampleDedupePending`, `SampleLibraryDedupe.swift:417-421`, and
   `furniture_dedupe_pending`, `SyncEngine.swift:733-735`). Only when one of them is set does the engine open an
   apply-mode WRITE transaction (`applyingRemoteWithDeferredFKs`, :737-739 → `AppDatabase.applyingRemote`,
   `Sources/VariorumCore/Persistence/AppDatabase.swift:339-353`, which inserts and deletes the `_sync_applying` flag
   row) and runs `runPostApplyRepairs` with an EMPTY `TouchedRows(isPullBatch: true)`. The book wing mend's marker
   (`book_wing_mend_deferred`) is NOT one of the probes here, so a pending wing-mend deferral never opens a
   transaction at an empty window on its own. TRACED.
2. **1–3 rows** (`SyncEngine.swift:844`). `runPostApplyRepairs` ALWAYS runs inside the save transaction, with the
   batch's `TouchedRows` (`isPullBatch: true`, :802). TRACED.

### Q2b. Each pass in `runPostApplyRepairs` (`Repairs.swift:754-970`), on an empty `TouchedRows`

| Pass | Gate | Work on an empty `TouchedRows` | Where |
|---|---|---|---|
| Orphan direction 1 | `touched.tombstonedParents` | nothing | `Repairs.swift:765-768` |
| I10 rescue | `candidateBlocks` (touched blocks) | nothing | :756, :775-831 |
| Dangling chosen | one `SELECT … json_each('[]') UNION …` | one statement over empty JSON arrays (index probes on nothing) | :846-873 |
| Dead default | `candidateBlocks` | nothing | :879-915 |
| Daily-Journal keeper | `readingIDs` non-empty or the designation touched | skipped | :921-926 |
| Book wing mend | keeper-moved / member landings / reading-wing landings, OR `isPullBatch && wingMendDeferralPending` | one PK probe on `sync_state` (short-circuit `||`); runs only if the marker is set | :936-941; `BookWingMend.swift:240-244` |
| Sample-library dedupe | `sampleDedupeOccasion` | `isPullBatch` and facts present → `readingIDs` empty → one PK probe on the marker → `appliedPostTagTagIDs` empty → false | :947-949; `SampleLibraryDedupe.swift:231-247` |
| OWNED exclusivity | `membershipPostIDs` or `readingIDs` | skipped | :954-956 |
| Welcome keeper | `shelfIDs` | skipped | :958-960 |
| Seeded-furniture fold | `furnitureDedupeOccasion` | `readingIDs` empty → one PK probe on its marker → `containerIDs` empty → false, UNLESS the marker is set | :966-968; `SeededFurnitureDedupe.swift:132-150` |

So on an empty window with no marker set the passes cost nothing: the pull never opens the write transaction and
none of them runs. When a marker IS set, the table above is what the opened transaction runs. TRACED.

### Q2c. The three markers, statement by statement — can any stay set round after round?

**(1) The sample-library dedupe's `sample_dedupe_pending` — CANNOT stay set. TRACED.**

- Spent FIRST, unconditionally, every time the pass runs: `setSampleDedupePending(db, false)` at
  `SampleLibraryDedupe.swift:269`, before any decision (the R2-3 comment at :262-268 records that this order was
  itself the fix for an earlier forever-leak).
- Re-armed at exactly one line, `SampleLibraryDedupe.swift:301-303`: only when two or more live readings carry the
  seeded book's exact name (:282-290) AND one of those copies' `reading` rows was applied in THIS batch
  (`touched.readingIDs`).
- At an empty-window re-fire `touched` is `TouchedRows(isPullBatch: true)` with an empty `readingIDs`
  (`SyncEngine.swift:738`), so :301 is false and the marker cannot re-arm. An indeterminate copy returns 0 WITHOUT
  re-arming (:320). The signed-out-copy leg (:286-288, :380-409) never arms it.
- So the marker survives at most ONE extra pass per batch that lands a twin copy's `reading` row. It cannot
  self-perpetuate. The earlier report's line is right for this marker.

**But the PASS itself is not always cheap on a non-empty pull. TRACED shape, INFERRED size.** Occasion 1 is ANY
`reading` row applied (`SampleLibraryDedupe.swift:233`, fed by `noteApplied`, `Repairs.swift:537-538`), not only
the seeded book's. When that happens and two or more live same-name copies stand — the both-edited state the
VX-669 comment says her store has held ("her Sherlock books were mutually undeletable from any second device",
`SampleLibraryDedupe.swift:442-445`) — the pass runs, per dedupe-covered book with twins:
`facts.loadNoteHashes()` (:305 — `SampleLibrarySeeder.manifest(for:)`, which re-parses the bundled ~0.5 MB story
resource and hashes thirteen notes on every call; no cache is visible,
`App/Variorum/Shared/SampleLibrary/SampleLibrarySeeder.swift:700-705`, :723-733), then `classify` for each copy
(:313-322) — a book-row read, the memberships, the chapter assignments, and per note until the first sign of
engagement: a container read, a reserved-tag EXISTS, the placements, per block a block read and a variant shape
aggregate, a six-arm engagement EXISTS, then `Queries.renderedText` plus a SHA-256 (:505-740). An edited copy exits
at its first engaged note. Cost ∝ the seeded book's size (about thirteen notes), never the library's. It recurs on
every pull that lands any `reading` row while the twins stand. No marker is involved.

**(2) The seeded-furniture fold's `furniture_dedupe_pending` — CAN stay set round after round. TRACED (code);
whether her store holds a triggering shape is NOT determined.**

- Spent first (`SeededFurnitureDedupe.swift:158-160`), then RE-ARMED whenever ANY grain returns `.deferred`
  (:195-199). Unlike the sample pass, the re-arm does not need a row of this batch: a grain defers on what it
  finds in the store. Every deferral arm:
  - **F-a — a gathering rule naming a tag this store has never seen.** For each seeded gathering whose rule is a
    tag path (classics, Quicknotes — `App/Variorum/Shared/SampleLibrary/SampleLibrarySeeder.swift:752-785`, the gatherings at :760-776), EVERY live gathering is read
    (:223-232) and becomes a candidate when its rule is a single tag term naming an ABSENT tag row (`ruleReading` →
    `.straggling`, :322-325; `signatureMatches` counts `.straggling` as a match whatever the name, :292-293).
    `gatheringIsSeedsOwn` then returns nil (:341-345) and the WHOLE gathering grain returns `.deferred` from inside
    the candidate loop (:242-247) — **before** the `seedOwn.count > 1` guard (:249). **No twin is needed: one such
    gathering of hers keeps the marker armed forever.**
  - **F-b — a seed-shaped gathering whose shelf pointer names a shelf this store has never seen**
    (:368-372 → nil → the same `.deferred`). Also needs no twin.
  - **F-c — the field guide.** Two or more live books with the guide's exact name (:430-438). The quiescence arm
    (:446-448) is transient (a copy's row in this batch; spent at the next pull). The standing arm is
    `guideVerdict` → `.straggling` for any copy in a wing holding two or more (:455-464): its shelf pointer names an
    absent shelf (:557-561), it has NO `reading_post` rows at all of any liveness (:586), or a member note
    straggles (below).
  - **F-d — the reserved containers** (the Mac's five: the quicknote, the guide's twin, the readme as posts;
    "tutorial scraps" and "example snippets" as pools — `SampleLibrarySeeder.swift:777-783`,
    `App/Variorum/Variorum/Features/Tutorial/TutorialSeeder.swift:57-65`,
    `App/Variorum/Variorum/Features/Onboarding/BirthFurnitureSeeders.swift:67-77`, :107-109, :494-496). Two or more
    live same-title containers of the kind in one wing (posts bookless only, :643-655). The quiescence arm
    (:638-640) is transient. The standing arm is `noteVerdict` → `.straggling` (:666-667).
  - `noteVerdict` straggles (`SeededFurnitureDedupe.swift:706-834`) when the container is dead or absent
    (:710-717), when it has **zero live placements** (:772), when a live placement's block is dead or absent
    (:802-806), or when a live block has no live takes (:815) — each reached only after the engagement checks
    (archived, entry date, Private, floating notes, a star, another membership, a foreign tag, a block tag, a
    manual savepoint, a reference — :718-761) all came back clear. **An EMPTIED pool or note** (every snippet or
    block deleted, nothing else touched) beside a same-title twin in the same wing therefore reads `.straggling` on
    every pass, for as long as it stays empty.
- Tags, shelves and wings are never physically removed (`PurgeFamily.expand` roots only container, reading, block
  and variant families plus bare rows, `Sources/VariorumCore/Sync/PurgeFamily.swift:71-85`), so F-a and F-b need a
  row that never arrived (another device never pushed it, or a rule written with an id no store holds). F-c and
  F-d need a twin and a straggling shape. INFERRED: all are uncommon; the emptied-twin-pool shape (F-d) is the most
  plausible in a store whose two Macs each seeded furniture before the fold existed.

**What a stuck furniture marker costs, per pull. TRACED shape, INFERRED size:**

- EVERY EMPTY pull then opens an apply-mode write transaction (`SyncEngine.swift:731-740`) — instead of only a
  read — and runs all of `runPostApplyRepairs` with an empty scope, which now also spends the wing-mend marker if
  one waits (`Repairs.swift:938`, `BookWingMend.swift:139-146`), and the whole fold:
  - 3 × `SELECT … FROM reading WHERE kind = 'gathering' AND deleted_at IS NULL`, each row's rule JSON parsed and at
    most one tag PK probe (:223-235): ∝ the `reading` table (tens of rows);
  - 1 × the guide's name read on `reading` (:430-437);
  - 5 × `SELECT id, wing_id FROM container WHERE kind = ? AND title = ? AND deleted_at IS NULL ORDER BY id`
    (:627-634). No index covers `title`; the schema's `idx_container_kind ON container(kind)` (AppSpec §7) is the
    best the planner has, so each of the THREE post-kind reads walks every `container` row of kind `post` (live,
    tombstoned and saved versions alike) to compare its title — INFERRED from the DDL, not EXPLAINed. That is the
    one piece that scales with the library: ∝ the note count (≈1,300 live plus the dead), three times;
  - the twins' verdicts, which render and hash every take of every note of each twin copy (:800-833): ∝ the
    seeded furniture's size;
  - the re-arm `INSERT OR REPLACE` and the commit (a WAL write).
- Every NON-empty pull runs the same fold too (the marker is occasion 2, :136-138).
- On the Mac this is INFERRED to be milliseconds to a few tens of milliseconds a pull — row lookups by the
  thousand, not by the hundred thousand, and no text beyond the twins'. On a phone with a cold encrypted store it
  is larger, but still nowhere near 20–40 s. **A stuck furniture marker is a real per-round cost and a real
  correctness smell (an "every pull" transaction), but it is not the size of her symptom.**

**Even without a stuck marker**, the full furniture fold runs on every pull that applies ANY `reading` row
(`SeededFurnitureDedupe.swift:135`) or a `container` row wearing a reserved title (:139-149). TRACED.

**(3) The book wing mend's `book_wing_mend_deferred` — can stay set, but costs ∝ its own entries and never fires
an empty window on its own. TRACED.**

- Spent first, but only inside a pull's mend (`BookWingMend.swift:139-146` → `spendWingMendDeferrals` :249-255).
- Re-armed (:228, `armWingMendDeferrals` :259-271) for each note in scope whose membership's book names a wing id
  with no local `wing` row (:168-177). A deferred note re-enters scope only while it still sits in the wing it sat
  in when deferred (:141-144).
- So it stays set while a book points at a wing row this store has never seen (wings are never physically
  removed, so: never arrived). While it does, every NON-empty pull re-judges exactly the deferred notes — one
  container read, one memberships query and the cached wing lookups each (:156-177, :304-323, :342-361). The
  empty-window road does not read this marker (`SyncEngine.swift:731-736`), matching the file's own "Never at an
  empty window" (:94). Cost ∝ the marker, not the library.
- One side effect worth recording: when the FURNITURE marker is stuck, the empty-window transaction it opens
  also spends and re-judges a pending wing-mend deferral (`Repairs.swift:938`), so "never at an empty window" is
  true only while the furniture marker is clear. Harmless; noted.

### Q2d. The verdict on the earlier report's line ("The empty-pull dedupe check is one marker read")

- **Right** for the common state: an empty window with no marker set costs one read transaction of two `sync_state`
  primary-key probes (`SyncEngine.swift:731-736`). TRACED.
- **Right** that the sample-library marker cannot stick (the statements above). TRACED.
- **Incomplete** as a guarantee: the seeded-furniture marker re-arms itself from store state (F-a … F-d), and
  while it does, every pull — empty windows included — opens an apply-mode write transaction and re-runs the
  whole fold, including three walks of the `container` table. TRACED (code path); the data shapes that trigger it
  are INFERRED uncommon and unverified for her store.
- **No marker can turn a pull into a whole-library TEXT pass.** The heaviest stuck-marker work renders and hashes
  only the seeded twins; the only library-scaled piece is the title walk over `container` rows. INFERRED: not the
  source of 20+ s rounds.

### Q2e. The passes on a window of 1–3 rows (what runs, by what lands)

All inside the one save transaction, ∝ the batch unless said (`Repairs.swift:754-970`; occasions from
`noteApplied`, `Repairs.swift:525-555`, and `writeResolvedRow`, :103-294). TRACED.

| A landed row of… | Passes it fires | Cost |
|---|---|---|
| `variant` / `block` / `container_block` | I10 rescue, dangling chosen, dead default — per touched block or placement | a few PK/indexed probes each |
| a tombstone of `container`/`block`/`reading`/`tag`/`lens` that was live here | orphan direction 1: the exact-stamp victim sweep per child table | ∝ that family |
| `reading` (any book or gathering, an echo included) | Journal keeper (`dailyJournalBookCandidates` scans `reading`, `Sources/VariorumCore/Queries/AppearanceQueries.swift:508-519`); OWNED exclusivity (∝ the members of a touched OWNED book); **the sample-library pass** (Q2c-1); **the whole furniture fold** (Q2c-2) | `reading` scans (tens of rows); one container-title walk per reserved post title; the twins' classifications |
| `reading_post` | wing mend (per post), OWNED (per post) | ∝ the posts' memberships |
| `container` | the furniture occasion's PK check of the batch's ids against the reserved titles (`SeededFurnitureDedupe.swift:139-149`); the whole fold if one matches | ∝ batch; else as above |
| `shelf` | Welcome keeper (a `GROUP BY` over `shelf`, :1091-1098) | tiny |
| `post_tag` of a reserved path | the sample pass | as Q2c-1 |

**Echoes are part of every "received" count.** `sync_pull` has no own-device filter
(`Server/supabase/maintenance/vx495-pull-keyset.sql:222-288` — owner, seq and horizon only), and the push clears the
outbox entry at accept (`SyncEngine.swift:979`), so every row this device pushed in round N comes back in round
N+1's pull, lands through the clean branch (`SyncEngine.swift:835-840`: `writeResolvedRow` + `recordSeq`) and fires
the passes above exactly as a foreign row would. A round that pushed a `reading` row therefore buys the next round
the whole furniture fold and the sample pass. TRACED. (A phone round of "0 sent, 3 received" is consistent with the
previous round's own three pushes echoing back — INFERRED.)

---

## Q3 — per-round work that scales with the library rather than the window

In the pull and push LEGS (the janitor is T1's), on an idle round:

| Candidate | Finding | Where |
|---|---|---|
| `sync_row_seq` | Primary-key access only: `recordSeq` (INSERT OR REPLACE), `knownSeq`, and the I10 rescue's per-block join by PK. No scan. TRACED. (The janitor's `collectRoots` joins it — T1.) | `SyncEngine.swift:1096-1107`; `Repairs.swift:791-799`, :808-816 |
| `sync_outbox` | The push snapshot reads every entry (∝ the outbox — zero when idle); `outboxCount()` runs `COUNT(*)` at every round's end (∝ the outbox); `isEnqueued` is a PK probe. TRACED. | `SyncEngine.swift:244-246`, :184-188, :1109-1114; `SyncScheduler.swift:329` |
| Table walks | None in the legs on an idle round. The one library-scaled walk reachable from a pull is the furniture fold's title read over `container` (Q2c-2), which runs only when the fold runs. The Journal keeper's and the gathering grain's `reading` scans and the Welcome keeper's `shelf` scan are ∝ those small tables. TRACED (code) / INFERRED (plan). | `SeededFurnitureDedupe.swift:627-634`; `AppearanceQueries.swift:508-519`; `Repairs.swift:1092-1098` |
| The lockstep check | One network call per leg; the client compares a constant. No completeness walk at runtime: `SyncSchema.liveColumns` and `notNullDefaultedColumns` introspect `PRAGMA table_info` once per process and cache it. TRACED. | `SyncEngine.swift:955-961`; `SyncSchema.swift:455-505` |
| The pull stage's header checks | O(1): one `sync_state` row and the ledger scan point per check (`plan`, `stage`, `verifyRoundsStage`); `clear` deletes ∝ the stage; `stagedRowCount` (`COUNT(*)`) runs only for a RESUMED stage with a progress callback. TRACED. | `PullStage.swift:128-143`, :169-197, :203-212, :233-236; `SyncEngine.swift:636-639` |
| FK introspection | `PRAGMA foreign_key_list(<table>)` runs per row per fixpoint iteration, uncached — ∝ batch × iterations, tiny on a 3-row window. TRACED. | `SyncEngine.swift:784-796`, :1041-1067 |
| A stalled pull | The cursor holds at the stall and the stage is cleared with it, so every round re-downloads from the stall point to the head — ∝ the rows past the stall, growing. TRACED. E-2's three live cursors sit within about 200 seqs of the account counter, and a device reports only its COMMITTED cursor (`for_device` on a round's first window only, :652-660), so no live device is stalled today — INFERRED from E-2. | `SyncEngine.swift:847-856` |
| Echo re-applies | Every row this device pushed returns in the next pull and is re-written (Q2e); a `variant`/`container` re-write also fires the local search-index triggers (AppSpec §6's third trigger duty) — ∝ the echoed text. INFERRED (the trigger bodies were not traced here). | `SyncEngine.swift:835-840` |

**Server side, per idle round** (latest definitions): `sync_pull` is SHAPE B — 21 per-table index probes for the
pick, the bound, 21 bounded range scans returning nothing, the device-cursor upsert (one row), the gate and the
entitlement check (`Server/supabase/maintenance/vx495-pull-keyset.sql:150-291`). Cheap and not library-scaled.
`sync_challenge(8)` is called FOUR times a round and mints 32 nonces to spend 4–5: each call deletes expired
nonces, inserts eight `gen_random_bytes(32)` rows, counts, and trims the owner to 64 (`12_phase13y_tenant_seq.sql:538-575`).
Each GATED call (`sync_purge_ledger` ×2, `sync_pull` ×1–2, `sync_horizon` ×1 — so 4–5 a round) runs
`sync_key_gate`: the vault row FOR SHARE, a `vault.decrypted_secrets` read, the nonce `DELETE … RETURNING`, an HMAC
(:656-790). TRACED (bodies); per-call times are not in the repo.

So: **the pull and push legs carry no library-scaled cost on an idle round.** What scales with the library in a
round is the janitor's sweep (T1/M1), and — only while the furniture fold runs — three walks of the `container`
table. TRACED, with the planner detail INFERRED.

---

## Q4 — waits, timeouts, retries and sleeps inside a round

- **No sleep, timer or back-off exists anywhere in `Sources/VariorumCore/Sync/`** (a search for `Task.sleep`,
  `usleep`, `Thread.sleep`, clock sleeps and timeouts finds none). TRACED by search.
- **The A5 visibility horizon is a SERVER-side filter, not a client wait**: `server_written_at <= clock_timestamp()
  - horizon` in every pick and fetch branch, the horizon read from `sync_visibility_horizon_ms()` (2,000 ms)
  (`vx495-pull-keyset.sql:177`, :231, :253, :266). A row another device wrote less than 2 s before this pull is
  simply not served and arrives one round later. The client never waits on it. TRACED.
  (`visibilityHorizonMillis()` exists on the transport, `SupabaseTransport.swift:220-229`, but nothing on a round's
  road calls it; `RekeyRecencyProbe` is not wired into any round — search.)
- **Retries, all bounded and none with a delay:**
  - one 401 refresh-and-retry per call (`SupabaseTransport.swift:260-274`; :112-116 for the schema check);
  - the signer's stale-challenge fetch-fresh-retry-once and enroll-once (`KeyProofChallenge.swift:67-93`);
  - the scheduler's one immediate follow-up round after a one-writer-belt refusal (`SyncScheduler.swift:321-327`)
    and one after a successful orphan heal (:298-302);
  - `pullToHead`'s six attempts (`SyncEngine.swift:169-179`) are NOT on the scheduler's road, which calls `pull`
    (`SyncScheduler.swift:263`).
- **Timeouts:** no `timeoutInterval` is set anywhere in `Sources/` or `App/Variorum/Shared/` (search), and the
  transport uses `URLSession.shared` (`SupabaseTransport.swift:56`). Each call is therefore bounded only by the
  system's default request timeout (60 s — EXTERNAL fact). A slow or hung call holds "Syncing" for up to a minute
  per call. INFERRED relevance: nothing in the repo says this happens.
- The 3 s settle and 2 s reachability debounces (`App/Variorum/Shared/SyncSession.swift:141-143`) sit BEFORE a
  round starts, not inside it (T2's).

---

## Q5 — the per-round budget (pull + push + the janitor's two passes; nothing to send, 0–3 rows to receive)

| Step | Network round trips | Local work | Scales with |
|---|---|---|---|
| Scheduler opens the round (`isSyncing = true`) | 0 | status publish | — |
| Pre-pass `reconcileLedger` | 3 — schema · challenge · `sync_purge_ledger` | 1 read txn (scan point, floor); a write txn only when the page holds entries | new ledger entries (none when idle) |
| Pull: binding, keys, device id | 0 | app-side closures; the key provider | — (app-side, not traced) |
| Pull: schema | 1 | — | — |
| Pull: cursor + stage plan | 0 | 2 read txns, O(1) | O(1) |
| Pull: window 1 | 2 — challenge · `sync_pull` | — | server: 21 index probes + one upsert |
| Pull: window 2 (only when window 1 held ≥ 1 row) | +1 — `sync_pull` | 1 write txn staging the window | the window |
| Pull: read the stage | 0 | 1 read txn | the window |
| Pull, empty: the markers | 0 | 1 read txn, 2 PK probes — **plus an apply write txn and the whole furniture fold when a marker is set (Q2c)** | O(1); stuck furniture marker: the `container` table ×3 + the seeded twins |
| Pull, 1–3 rows: the save | 0 | 1 apply write txn: belt, FK fixpoint, per-row write + seq, the repairs (Q2e), cursor, stage clear | the batch; + the furniture and sample passes when a `reading` row or a reserved-titled container lands (echoes included) |
| Push, empty outbox | 1 — schema | 1 read txn (outbox snapshot) | the outbox (empty) |
| Sweep: preflight | 1 — schema | — | — |
| Sweep: nested `reconcileLedger` | 3 — schema · challenge · `sync_purge_ledger` | 1 read txn | new ledger entries (none) |
| Sweep: horizon | 2 — challenge · `sync_horizon` | 1 read txn (cursor) | — |
| Sweep: collect + per-root expand + savepoint pruning | 0 (nothing eligible) | T1's: `collectRoots`, one read txn per root (E-4: 1,391), the pruning scan | **the library's 30-day tombstones and savepoints — T1/M1** |
| Round end: `outboxCount` | 0 | `COUNT(*)` on `sync_outbox` | the outbox |
| **Total** | **13 idle · 14 with 1–3 rows** (+1 per 401 · +1 per stale challenge · +1 token refresh about once per token lifetime) | pull/push/janitor-light: about 8–10 local transactions, all O(1) or ∝ the batch; + the sweep's per-root reads | the engine legs: the batch; the round: the sweep |

**The 13 calls in seconds: not determinable from the repo.** It is RTT + server time per call, sequential. A
sensitivity line only (INFERRED arithmetic): 100 ms a call → 1.3 s; 300 ms → 3.9 s; 1 s → 13 s; 2 s → 26 s. The
only per-call figure the code records is "her server's ~1.5–3 s/call" (`SyncEngine.swift:90-91`), and that was for
2,000-row windows of the pre-VX-495 pull body, not these small calls — but if small calls were anywhere near it,
the fixed call count alone would span the phone's 24–44 s rounds. That is why per-call server times are the first
fact wanted below.

Of the 13, 8 repeat a call the round already made (Q1d): 4 schema checks, 3 challenge fetches, 1 ledger read. The
idle floor is 5 distinct calls. INFERRED (see the options).

---

## PROD FACT WANTED

1. **Server time per call** (production, metadata only — `pg_stat_statements` if enabled): `calls`, `mean_exec_time`
   and `max_exec_time` for `sync_schema_version`, `sync_challenge`, `sync_purge_ledger`, `sync_pull`,
   `sync_horizon` and `sync_key_gate`/`sync_key_proof_check`. This turns the 13-call floor into seconds on the server
   side; the network share needs a client-side timing (VM-232's timing marks on the phone; nothing on the Mac).
2. **How often an ordinary pull lands a `reading` row** (production, metadata only): rows of her account's `reading`
   mirror with `server_written_at` in the last 24 hours, against all tables' total for the same window (E-1's 273).
   Each such landing runs the furniture fold and the sample pass on every device that pulls it.
3. **LOCAL, not production — her Mac's store, read-only, at her hand** (`sync_state` is local-only and the titles
   and names it would need are ENCRYPTED on the mirror, SyncSpec §3, so production cannot answer):
   - `SELECT key FROM sync_state WHERE key IN ('sample_dedupe_pending', 'furniture_dedupe_pending',
     'book_wing_mend_deferred', 'pull_stage')` after a round settles. A present `furniture_dedupe_pending` after an
     idle round means Q2c-2's loop is live on that device.
   - The twins: live `container` rows grouped by `(kind, title, wing_id)` for the five reserved titles with a count
     above one, and for each its count of live `container_block` rows (an emptied twin is F-d); live `reading` rows
     grouped by `(name, wing_id)` for the guide's and the dedupe-covered books' names with a count above one.
   - Live gatherings whose `query_spec` is a single tag term naming an id absent from `tag` (F-a).

---

## What I could not determine

- The round's wall time and its split: network RTT and server time per call are not in the repo (above).
- Whether any furniture-marker shape (F-a … F-d) exists in her Mac's or phone's store — needs the local reads.
- The cost of the app-side `boundAccount` closure and of `keyProvider.currentKeys()` / `deviceIdentity()` on the Mac's
  road (called once per leg and once per janitor preflight — 5–6 times a round); not traced (app code).
- The planner's exact choice for the furniture fold's `kind = ? AND title = ?` read (no EXPLAIN was run; INFERRED from
  the DDL that it walks every row of that kind).
- The cost of the search-index triggers on an echo re-apply (not traced).

---

## Fix options (none written; trade-offs only)

Savings below are each option ALONE on an idle round of 13; together options 1–5 reach the floor of 5.

1. **Read the outbox before the push's schema check** (`SyncEngine.swift:236` vs :244). −1 call; no correctness
   change (nothing is sent). Smallest.
2. **Drop the sweep's nested `reconcileLedger`** when the scheduler's pre-pass ran it this round (`PurgeJanitor.swift:145`).
   −3 calls (its schema check, challenge and ledger read). Standalone `sweep()` callers keep it. The comment at
   :143-144 already calls it redundant.
3. **One lockstep check per round**, handed to the legs. −4 calls (5 → 1). Trade: the §12 "every round half opens
   with the check" pin moves; a mirror deploy landing mid-round is caught one round later — needs her ruling.
4. **One challenge signer per round** (stash shared across legs). −3 calls (4 → 1). The signer's stale-retry-once
   already covers a stash outliving its 5-minute TTL.
5. **Skip the second `sync_pull` when window 1 came back short of `pullWindowSize`.** −1 call on every round that
   received anything. Trade: a row crossing the 2 s horizon in between waits one more round.
6. **Recognise an exact echo** (arriving `server_seq` equals `knownSeq` and the row is clean) and skip its write and
   its repair occasions. Saves the apply work and the furniture/sample passes an echoed `reading` row triggers.
   Needs a ladder (the clean branch also normalizes NOT-NULL-defaulted nulls; the equality must hold by
   construction).
7. **Bound the furniture marker**: let only batch-shaped evidence re-arm it, or read an emptied twin (zero live
   placements, no engagement) as resolved rather than straggling. A `Sync/` rule change in a ruled design (R-17y-5) —
   hers.
8. **The `container` title walk**: a local-only index on `container(kind, title)` would make it O(matches). A local
   migration (no mirror change, no §12 event) — but a schema-shaped commit all the same.

Options 1–5 together take a round from 13 calls (14 when it receives) to 5: one schema check, one challenge batch,
one ledger read, one pull, one horizon. They are worth having, but whether they matter beside the sweep depends on
PROD FACT 1 and on M1's timing.

A caution on option 6 and on reading "rows received": the earlier trace's echo point is new here, not in the vx-1033
report — that report counts the second `sync_pull` "when rows arrived" but does not say that this device's own
pushes are among those rows every time.
