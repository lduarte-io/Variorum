# VX-1110 — the Mac shows "Syncing" most of the time

**STATUS: CLOSED 2026-11-29 — built, cold-reviewed, gated and merged by PR #40.** /architect-phase ·
branch `vx-1110-mac-always-syncing`. What stays open after the close is listed under FOR A
LATER READER's open items; the 1.6 release this session carries (R-1110-5) is ledger row 17 and
the handoff `notes/handoffs/vx-1110-handoff.md`.

## FOR A LATER READER

*(Written 2026-11-29 once the build and the ladder had closed; the gates, the merge and the
release are filled in as they land — a line saying PENDING is not yet true.)*

**The mechanism, as settled.** After every clean sync round, inside the flag the sidebar shows
as "Syncing", the purge janitor's sweep collected every tombstone older than 30 days and expanded
each one's whole family to judge it. A family not yet allowed to purge was deferred, nothing
remembered that, and the next round did it again. Each expansion read two whole tables (a
block's placements, because both by-block indexes are partial; and the stranded-original
ancestor query, which walked every block). The purge horizon — the smallest cursor among
devices seen in 60 days — had been frozen since 2026-10-07 by five device identities abandoned
in October, so 1,391 families (growing daily) were re-expanded on every round on every device.
A round lasted 41–55 s on her Mac (read off the mirror's push stamps; a synthetic store of her
library's shape measured about 50 s for the sweep on the encrypted store). Every click into the
app starts a round, and so does leaving a note whose takes have never had a savepoint, so the
row read "Syncing" most of the time. Not a push loop, not a slow server.

**The fix as built** (her rulings R-1110-1 … -5; two units, Opus built, Fable cold-reviewed):

| Piece | What | Where |
|---|---|---|
| A1 | A tombstone root published above the horizon that no live intent names is not collected (counted as deferred, never expanded) | `Sync/PurgeJanitor.swift` `collect`, `waitsAboveHorizon` · `d1ab4ca95` |
| A2 | The two table scans served by indexes: placements as live half `UNION ALL` dead half; the ancestor query driven from the ancestor set | `Sync/PurgeFamily.swift` `placementIDs`, `strandedOriginalCandidates` · `886422c24` |
| A3 | A sweep purges at most 16 families, in the unchanged order, and reports `rootsLeftForNextSweep`; the ledger reconciliation takes one seq group (one family) per write, a cancel between groups throws | `Sync/PurgeJanitor.swift` · `438600ad3`, `10a17bdbd` |
| B1 | A clean round is published as over BEFORE any sweep; the sweep runs on a cadence (never swept · an hour · the live intents changed · roots left); a cancelled pre-pass ends the round | `Sync/SyncScheduler.swift` `runOneRound`, `SweepCadence` · `f0fe33888` |
| B2 | One round context (keys, one schema check, one signer) handed to the pre-pass, pull, push and sweep: an idle round is four calls, not thirteen | `Sync/SyncRoundContext.swift`, `SyncEngine.makeRoundContext` · `4458097c8` |
| B3 | One became-active subscription at the app's scope, not one per main window | `App/Variorum/Variorum/BecameActiveSync.swift` · `b3961a342` |

No schema change, no marker move, no server change. No existing test was edited; 50 new pins in
six core suites and one app suite; a gated cost probe stays
(`Tests/VariorumCoreTests/PurgeSweepCostProbe.swift`, `VX1110_PROBE=1`).

**The evidence lines that matter.** A sweep with nothing eligible at her shape: about 14 s →
0.13 s in memory (debug). A full release of 1,389 families: 88 sweeps of at most 16, the longest
3.5 s on the encrypted store, where it had been one pass of 30 s and, on each other device, one
write of 24 s. An idle round: `sync_schema_version · sync_challenge · sync_purge_ledger ·
sync_pull`. The ladder: one round, 0 BLOCKER · 0 MAJOR · 1 MINOR · 2 NIT. The gate, on the tree with
VX-1101 merged: core 4,286 tests in 593 suites; the whole Mac target 6,699 in 1,172, 0 failed
after one stale source-walk pin was moved to the hook's new file (G-1, the run's only edit to an
existing test); the whole phone target 1,335 in 239, main's six known issues.

**Her rulings.** R-1110-1 both units · R-1110-2 the five abandoned cursor rows are removed only
at her word, after the fix (now HELD behind VX-1115) · R-1110-3 Opus builds, Fable reviews ·
R-1110-4 VM-182, VM-183 and VM-262 are verification-only · R-1110-5 the fix ships in 1.6 and
this session carries the release when VX-1101 merged first.

**Open items.**

- **VX-1115 (High, Needs Lillian)** — today's purge can remove a kept original while a
  descendant lives, and cuts lineage; her library holds 30 blocks in the shape; the horizon
  first moves by itself on 2026-12-06. Found by A3's premise check; not fixed here.
- Provisionals for her, in `notes/QUESTIONS.md` at the merge: P-1110-1 the sweep's cadence ·
  P-1110-2 the bound of 16 · P-1110-3 a receiving device drops purges family by family, keeping
  what the purger kept · P-1110-4 a key change mid-round refuses that round · P-1110-5 a click
  into the app with no main window open asks for one round.
- Filed by this run: VX-1115 · VX-1117 (a comment on a kept original blocks its family's purge)
  · VX-1118 (pruning starves) · VX-1119 (the starter-content fold's mark) · VX-1120 (two needless
  writes) · VX-1121 (own rows echo; the second pull call) · VX-1122 (three more table walks) ·
  VX-1123 (a device retires its old identity) · VX-1124 (test helpers; one wiring comment) ·
  VX-1128 (the purge teardown tests can hang the core suite).
- Her own Mac after 1.6 is the use-shaped proof: the mirror's push stamps should space by a few
  seconds, not 45. (The first live rounds of the new code already ran against production, in
  step 0's walk: a fresh library reached "Synced" about four seconds after its confirm.)

## Her report (2026-11-28, verbatim)

> "whenever I click onto it, it immediately starts saying "syncing" again, then when I click
> away it keeps saying syncing. and it shows that it's syncing for literal ages - not really
> sure why. it does eventually settle onto synced but i'm not even updating Variorum elsewhere,
> so it shouldn't be like this. it probably spends 90%+ of the time showing the syncing symbol."

Her framing of the run, verbatim: "make a ticket for this, we'll start an investigation … You can
use multiple opus subagents to trace the cause. if you can't find it, let me know. there is a VM
mobile sync ticket related to how slow mobile sync is - I suspect that mobile sync is not actually
the slow part and that it's every app that's being slow to sync, so be aware of that ticket but
mint a VX ticket for it & if we think that the VX solution will fix it on mobile, the mobile
ticket can be closed or switch to being verification only."

The mobile ticket is the umbrella VM-278 (members VM-232 · VM-262 · VM-263 · VM-264 · VM-182 ·
VM-183 · VM-184); its phone baseline of 2026-11-24: 47 rounds, median 43.6 s, minimum 24.3 s,
median 0 rows sent and 3 received. VX-672 is the older Mac-side note of the same smell.

**Her second report (2026-11-28, mid-investigation, verbatim):** "just clicking around in the app
with only the app open also repeatedly shows syncing as a heads up". Routed to T2 as a follow-up
(its findings file, §12): which clicks inside the app, with no app switch and no typing, start a
round. Ledger row 8.

## Cast

Fable orchestrates. Opus tracers for the investigation, several at once at her word (above).
The `Sync/` implementer is her call once the cause is settled; Fable cold-reviews every `Sync/`
diff. No schema change is expected; one appearing is a stop-and-report.

## Ledger

| # | Item | Status |
|---|---|---|
| 1 | Ticket, branch, worktree, in-flight row, the Sync slot | DONE 2026-11-28 |
| 2 | Production metadata read (E-1 … E-5 below) | DONE 2026-11-28 |
| 3 | Trace T1 — the janitor's per-round cost | DONE 2026-11-28 — `notes/plans/vx-1110/trace-1-janitor-cost.md`; adjudicated below (T1's verdict) |
| 4 | Trace T2 — what starts a round on the Mac, and what "Syncing" covers | DONE 2026-11-28 — `notes/plans/vx-1110/trace-2-round-triggers.md`; adjudicated below (T2's verdict) |
| 5 | Trace T3 — the pull and push legs' fixed cost on a round with nothing to do | DONE 2026-11-28 — `notes/plans/vx-1110/trace-3-pull-push-fixed-cost.md`; adjudicated below (T3's verdict) |
| 6 | Measure M1 — time the sweep at her library's shape, headless | DONE 2026-11-28 — `notes/plans/vx-1110/measure-1-sweep-cost.md`; the probe `Tests/VariorumCoreTests/VX1110SweepCostProbe.swift` is committed, gated on `VX1110_PROBE=1` |
| 7 | Her sitting: the cause, the options, the cast for the fix | DONE 2026-11-28 — SITTING 1, rulings R-1110-1 … -4 |
| 9 | Unit A — the sweep costs nothing when nothing can purge (A1 · A2 · A3) | **DONE 2026-11-28.** A1 `d1ab4ca95` · A2 `886422c24` · A3 `438600ad3` (the bound) + `10a17bdbd` (the reconciliation) + `bd05c9d45` (the probe) — each verified by the orchestrator ("Unit A, first half" and "Unit A, second half" below); records `notes/plans/vx-1110/batch-a.md`, `batch-a3.md` |
| 16 | VX-1115 — a purge can take a kept original while a descendant lives, and cuts lineage (found by A3's premise check; NOT this run's to fix) | FILED 2026-11-28, High, Needs Lillian; R-1110-2 is held behind it |
| 10 | Unit B — the round trimmed, the cleanup out of sight (B1 · B2 · B3) | **BUILT 2026-11-28** — B1 `f0fe33888` · B2 `4458097c8` · B3 `b3961a342`; verified by the orchestrator ("Unit B as built" below); record `notes/plans/vx-1110/batch-b.md`. B3's two app-suite pins are BUILT and PENDING their stage run |
| 11 | The ladder (Fable cold review over the combined diff) | **CLOSED 2026-11-29 after round 1: 0 BLOCKER · 0 MAJOR · 1 MINOR · 2 NIT** (`notes/plans/fixes/vx-1110-ladder-round1.md`); no finding earns a round 2; dispositions under "The ladder" below |
| 12 | The gates: core suite, the whole Mac target, the phone target | **DONE 2026-11-29** — core 4,286 / 593 · Mac 6,699 / 1,172, 0 failed after G-1 · phone 1,335 / 239, 6 known ("The gates" below) |
| 13 | VM-182 · VM-183 · VM-262 reworded to verification only (R-1110-4) | DONE 2026-11-28 (Linear) |
| 14 | The five abandoned cursor rows: the exact statement prepared for her word, after the fixed build is on her devices (R-1110-2) | HELD for the release |
| 15 | Closeout: canon, the side findings ticketed and triaged, the handoff | **DONE 2026-11-29** — QUESTIONS #287; SyncSpec §5 and SurfaceContracts' sync row; the AppSpecRecord entry; the master plan's row retired and closeout paragraph; PL-86; `Tools/canon-size` 144645 (headroom 5355); ten tickets filed and triaged; `notes/handoffs/vx-1110-handoff.md` |
| 17 | The 1.6 release, carried by this session after its merge (R-1110-5), prepared to the point just short of publishing at her word of 2026-11-29 ("everything about the release ready to be launched through sparkle") | **BUILT 2026-11-29, NOT PUBLISHED** — step 0 passed (the drill; the first-run walk, both arms, on the rerun); 1.6 (14054) at `91812f834` notarized and stapled, stopped before the appcast; the record `notes/plans/vx-1110/release-1-6.md`; publishing and the install are hers (the handoff's "Running the release") |
| 8 | T2 follow-up — rounds started by clicking around inside the app (her second report) | DONE 2026-11-28 — the findings file's §12; adjudicated under T2's verdict (the follow-up) |

## Evidence so far (the orchestrator's own readings, 2026-11-28)

All production readings are `Tools/prod-read.sh` SELECTs over metadata only (ids, counters,
timestamps; no text column read). Identifiers are left out of this record.

**E-1 — there is no write loop.** Her account's mirror took 39 row writes in the last hour, 101
in six hours, 273 in a day, 4,940 in a week, across 147,451 rows. Nothing is being pushed over
and over, so "Syncing" is not a push that never settles. The time is going to rounds that have
little or nothing to exchange.

**E-2 — the purge horizon has not moved since 2026-10-07.** The server's `sync_horizon()` is the
smallest `device_cursor.last_seq` among devices seen in the last 60 days
(`Server/supabase/12_phase13y_tenant_seq.sql`). Her account has eight cursor rows. Three are
alive (seen today; cursors about 404,450 – 404,658, the account's counter at 404,662). Five have
not been seen since October and no device will ever present their ids again:

| Last seen (UTC) | Cursor |
|---|---|
| 2026-10-07 18:17 | 124,789 |
| 2026-10-08 07:27 | 131,241 |
| 2026-10-22 18:28 | 226,662 |
| 2026-10-22 21:32 | 226,756 |
| 2026-10-23 00:12 | 229,138 |

So the horizon is 124,789 until that row ages out on 2026-12-06, then 131,241 for a day, then
about 226,662 until 2026-12-21/22, and only then the live devices' own cursors. (The October
22–23 rows are the 0.10 crossing's dates; the cause of each abandoned row is a question for T1.)

**E-3 — nothing tombstoned since then has been purged.** The oldest tombstone left on her mirror
is stamped 2026-10-07T19:01Z, forty-four minutes after the oldest abandoned cursor was last seen.
Every row deleted since sits above the horizon.

**E-4 — the sweep's deferred backlog is 1,391 roots and grows every day.** Running
`PurgeJanitor.collectRoots`' four tombstone queries against the mirror (the same predicates, the
30-day cutoff as of this reading):

| Table | Tombstoned | Roots older than 30 days | Of those, above the horizon |
|---|---|---|---|
| container | 364 | 172 | 172 |
| reading | 16 | 8 | 8 |
| block | 4,619 | 1,192 | 1,192 |
| variant | 4,949 | 19 | 19 |

All 1,391 are above the horizon, so each one's family verdict can only be `.deferred`. The pool
behind them (rows tombstoned less than 30 days ago) joins the backlog day by day.

**E-5 — four live purge intents have waited since 2026-10-28 and 2026-11-02** (a reading and two
containers; a block), each published far above the horizon. The purge ledger holds 12,714
entries, the newest at seq 383,080.

**E-6 — the savepoint-pruning pass has almost nothing to prune, yet reads every quiet savepoint.**
Five takes carry more than ten quiet savepoints (106 savepoints between them); the account holds
35,768 quiet savepoints and 61 deliberate ones. `prunableSavepoints` aggregates over all of them
on every sweep to find those five.

**E-7 — the server answers each call in milliseconds.** Production's own statement statistics
(all accounts, since its last reset): `sync_pull` averages 75 ms, `sync_push` 24 ms,
`sync_purge_ledger` 5 ms, `sync_challenge` 2 ms, `sync_horizon` 1 ms, `sync_schema_version`
0.4 ms. An idle round's thirteen calls therefore cost about a tenth of a second of server time;
what they cost her is thirteen network round trips, a few seconds on an ordinary connection.
A round of tens of seconds is not explained by the wire.

**E-8 — the backlog is released in three dated steps, each a burst.** Her tombstoned rows by
the seq they were last written at, against the horizon's coming values:

| Table | Tombstoned | ≤ 131,241 (from 2026-12-06) | ≤ 226,662 (from 2026-12-07) | ≤ 229,138 (to 2026-12-21/22) |
|---|---|---|---|---|
| container | 364 | 43 | 166 | 167 |
| reading | 16 | 1 | 8 | 8 |
| block | 4,621 | 264 | 1,739 | 1,939 |
| variant | 4,951 | 292 | 1,908 | 2,108 |

The sweep purges every eligible family one by one inside a single round (one server call and
one local write each), so the first round after each step is a long one on whichever device
gets there first, and the others then drop the same families in one local write.

**E-9 — a round on her Mac lasts 41–55 s, read off the mirror's own stamps.** While she was
writing on 2026-11-28 (new blocks every few minutes from 00:24 to 03:15 UTC), her device's pushes
reached the server in bursts spaced 45, 49, 48, 55, 46, 41, 49, 50, 41, 49, 45, 44, 41 and 42
seconds apart, back to back. Under continuous writing each round is followed at once by its
coalesced successor, and a round's push comes a few seconds in (after the pre-pass and the pull),
so the spacing of consecutive pushes is the length of one round. A round whose exchange costs a
few seconds (E-7) therefore spends about 40 s after its push: the sweep. This is her real store on
her real machine, and it agrees with M1's synthetic figure for the encrypted store and with the
phone's 43.6 s median. Two more readings from the same stamps: a quiet device pushes a write in
about 4 s (written 02:17:57, on the server 02:18:01), and a write made while a round is running
waits for that round first (13–32 s seen). And a batch of 14 quiet savepoints stamped in one
instant (01:15:53) reached the server 19 minutes later (01:34:45), and another of 15 (03:35:21)
14 minutes later: savepoints written as the library locked, pushed by the round that follows the
next unlock.

**E-10 — her library holds the shape of M1's never-purging family.** 25 live comments sit on
live, unplaced blocks; 9 of those blocks are the origin of a deleted descendant, 8 of one deleted
more than 30 days ago. Whether each is a stranded original in the purge's exact sense was not
computed; non-zero makes the side finding below plausible on her store.

**The earlier trace.** `notes/plans/vx-1033/phone-sync-lag-report.md` (the Nov 22 sitting's
read-only trace of the phone's lag) already listed the round's 13 server calls and the janitor's
library-scaled reads, and named this very mechanism as INFERRED with "the counts are unknown" and
"whether the purge horizon is held back … needs a production read" (its §4b item 2 and §8).
E-2 … E-5 are that production read: the horizon is held back, and the count is 1,391. The tracers
were pointed at that report after launch, to verify it and go past where it stopped.

**The code these readings point at** (read by the orchestrator, `Sources/VariorumCore/Sync/`):

- `SyncScheduler.runOneRound` holds `status.isSyncing` true across the whole of:
  `janitor.reconcileLedger()` → `engine.pull` → `engine.push` → `janitor.sweep()` (after EVERY
  clean round) → the orphan heal. The sidebar's "Syncing" is that flag.
- `PurgeJanitor.sweep` (`PurgeJanitor.swift:132`): preflight (a schema-version call), the ledger
  reconciliation again (its own preflight and a challenge-signed call), a challenge-signed
  `sync_horizon`, then `collectRoots`, then **for every root, its own `database.read` running
  `PurgeFamily.expand` and `familyVerdict`**. A `.deferred` family costs the whole expansion and
  is collected again by the next round's sweep. Nothing remembers that a root was deferred, and
  nothing compares a root's own seq with the horizon before expanding its family.
- `SyncSession` (`App/Variorum/Shared/SyncSession.swift`) starts a round when the outbox settles
  (3 s), when the network path returns, and from each platform's became-active hook.

## The working hypothesis (NOT yet proven: no timing has been taken)

**H1.** Every round's closing sweep expands ~1,400 tombstone families that cannot purge, because
five abandoned device cursors hold the horizon at early October. The cost is paid on every round
on every device (the engine is shared, so the phone's 24–44 s rounds with nothing to send are the
same cost on a slower processor), and it has grown daily since about 2026-11-06, when the first
post-horizon tombstones turned 30 days old.

**H2.** Every click into the app starts a round by design (the became-active hook), and each round
now takes long enough that the row reads "Syncing" most of the time. Whether leaving the app
starts another round, and whether a round can start its own successor, is T2's question.

**H3.** The pull and push legs add a fixed cost of several server calls per round (schema
version, key-proof challenges, the pull, the ledger). T3 counts them; this may be a second, smaller
share.

What would falsify H1: M1 timing the sweep at her shape and finding it cheap (well under a few
seconds). Then the time is elsewhere and T2/T3 lead.

## THE CAUSE (settled 2026-11-28)

**One sentence.** After every clean sync round, inside the state the sidebar shows as "Syncing",
the purge janitor re-expands every 30-day-old deleted family that is not yet allowed to purge —
1,391 of them on her library today, growing daily — and each expansion reads two whole tables.

The chain, each link with its evidence:

1. **Every click into the app starts a round** (T2: the became-active hook, undebounced, once per
   main window), and the row reads "Syncing" from the round's first line to the end of its
   closing sweep (T2: the face is the scheduler's flag).
2. **The round's exchange is cheap.** Thirteen sequential server calls, a tenth of a second of
   server time, a few seconds of network (T3, E-7); no library-sized work in the pull or the push.
3. **The closing sweep is not.** It collects every tombstone older than 30 days and, for each,
   expands the whole family and judges it (T1). A family that cannot purge yet is `.deferred`,
   nothing remembers that, and the next round does it again.
4. **Each expansion scans two whole tables** (T1, measured by M1): the placement table once per
   block of the family, and the block table once per family. So a sweep costs (deferred families)
   × (library size).
5. **Nothing can purge, because the horizon is frozen** (E-2, E-3): five device identities
   abandoned in October still count for 60 days each, so the horizon sits at 2026-10-07 and every
   deletion since then waits. The 30-day-old pool was empty until about 2026-11-06 and has grown
   daily since (E-4): that is why this got bad in November and keeps getting worse.
6. **Measured (M1, `notes/plans/vx-1110/measure-1-sweep-cost.md`)** on a synthetic store of her
   library's shape (1,300 notes, 27,000 blocks, 39,000 takes, 35,580 savepoints; E-4's 1,391
   deferred roots), a debug build, the Pro under another session's test run:
   - in-memory store: one sweep **about 16 s** (three runs: 15.0, 30.5 under a load spike, 16.0);
   - the app's own on-disk encrypted store: one sweep **51–73 s** (the machine heavily loaded, so
     inflated by an unknown factor; the per-statement shares are the robust part);
   - linear in the backlog: 1,391 roots → ~16 s, 2,782 roots → ~32–33 s in memory;
   - where it goes: the placement scan 9.5 ms a call and the ancestor query 16.2 ms a call on the
     encrypted store, every other statement 0.02–0.07 ms; collection 50–65 ms; the ledger
     reconciliation under 1 ms locally;
   - the encrypted store again, one store grown 696 → 1,391 → 2,782 roots (M1's run 4): calm
     runs of ~26 s, ~50 s and ~95–111 s — linear, about 26 ms a block root and 95 ms a note
     root — with outliers of 7 to 13 minutes for one sweep while the machine was short of memory;
   - page reads, counted: each placement scan reads the table's whole 1,590 pages and each
     ancestor query 1,695 pages (plus 66,850 cache hits), identically on every pass; one sweep
     therefore reads about 6.4 million pages, some 26 GB decrypted, through a page cache of
     about 500 pages;
   - no release-build figure: a release build refuses the suite's `@testable import`, and the
     run was skipped at the orchestrator's word once E-9 had measured the real thing.
7. **Both apps.** The engine and the sweep are shared, so the phone pays the same on a slower
   processor, cold after each unlock: its 24–44 s rounds with nothing to send (VM-278's baseline)
   are this. Her suspicion was right.

**What this is not:** not a push loop (E-1), not a round that restarts itself (T2), not a slow
server (E-7), not a stuck dedupe marker reading the library (T3).

**Why nobody saw it:** the cost was parked in August as "corpus-shaped per clean round" with only
the collection scans named (13j ladder, B6); the Nov 22 phone trace reached the mechanism as an
inference and stopped at "needs a production read". The per-family scans and the frozen horizon
were both new today.

**Side findings (each real, none the cause):**

- **A family holding a stranded original with a live comment reads `.stale` forever** (M1): the
  exemption for stranded originals covers the original's block and takes but not its comments
  (`PurgeJanitor.swift:480-487`, `:528-543`), so the family never purges, even once the horizon
  moves, and is re-expanded by every sweep. Two of the probe's 1,391 synthetic families hit it.
- **The savepoint-pruning pass starves** under a frozen horizon (T1) and reads every quiet
  savepoint each sweep (E-6; 120–430 ms in M1).
- **The seeded-furniture fold's marker can stay set** and re-run the fold on every pull (T3;
  milliseconds; unknown whether her stores carry the shape).
- **The backlog releases in bursts** on 2026-12-06, 12-07 and 12-21/22 (E-8), each a long round
  of one-by-one purges on today's code.

## THE FIX — the architect's proposal for sitting 1 (2026-11-28; nothing here is built or ruled yet)

Two acceptance units, both shared by the Mac and the phone (the engine is one).

**Unit A — the sweep costs nothing when nothing can purge** (`Sync/`, headless evidence).

- A1. In the sweep's four tombstone arms, skip a root whose own seq is above the horizon unless a
  live purge intent names it (T1's equivalence: the store ends byte-identical). Evidence: a pin
  that a sweep over a deferred backlog expands no family, red on today's code; the verdict's
  existing suites unedited; M1's probe before and after at her shape (about 50 s → milliseconds).
- A2. The two statements that scan a whole table inside the family expansion, served by indexes:
  the placement read split into the two partial-index halves (no schema change), and the
  ancestor query driven from the ancestor set. Evidence: plan pins (no scan of the placement or
  block table), and every existing purge suite green with zero test edits (the parity proof).
  This also makes Delete forever, the ledger reconciliation and the coming bursts cheap.
- A3. The drain bounded: a sweep purges at most a set number of eligible families and leaves the
  rest to the next one, so E-8's releases of 2026-12-06, 12-07 and 12-21/22 are never one
  many-minute round. The number is the implementer's proposal for the architect to rule.

**Unit B — the round trimmed, and the cleanup out of sight** (`Sync/` and the app's one hook).

- B1. The sweep leaves the every-round path and the "Syncing" span: it runs at the first clean
  round after the library opens, then hourly, and after a Delete forever — the purge memo's own
  cadence for the signed-out road ("launch + hourly + after each purge confirm"), and its
  promise ("She never waits on it, and never sees it"). Her word on VM-262 (2026-11-22): "trimming
  the rounds and not doing cleanup off every round". The exact cadence lands PROVISIONAL.
- B2. Thirteen server calls a round become about five: one schema check and one challenge signer
  per round, no second ledger read.
- B3. One became-active round per click into the app, however many main windows are open.

**What a round looks like after both:** the exchange only — a few seconds. Leaving a note with
fresh blocks still starts one (the designed savepoint), and it is over in seconds.

**The server's five abandoned cursors — hers alone (any change to production runs at her
explicit word).** Three roads: leave them to age out (the backlog releases on E-8's dates);
delete the five rows by hand once the fixed build is on her devices, so the release is prompt
and bounded (the pre-13x precedent: "the stale pre-window cursor row deleted at her word"); or
delete them tonight for relief on today's build, at the price of one long round of about 1,400
one-by-one purges on the first device and one long local write on each other device. A lasting
remedy — a device retiring its own old identity — is design work for a ticket of its own.

**Not in this run; a ticket each at closeout:** the stranded original's live comment that keeps
its family from ever purging (M1; E-10); the pruning pass that starves under a frozen horizon and
reads every quiet savepoint (T1; E-6); the seeded-furniture fold's marker that can stay set (T3);
the two needless writers (a PDF page turn, the order dial re-picked); a request timeout (T3); the
pull's second call when one row arrives and the device's own rows coming back (T3).

**The mobile umbrella VM-278:** Unit A is VM-182 and VM-183; Unit B is VM-262. VM-232 (marks
inside a round), VM-263 (the phone asks while it sits open), VM-264 (retry and a timeout) and
VM-184 (the first catch-up's long save) are other work and stay.

## SITTING 1 (2026-11-28, the question dialog; her selections recorded as given)

- **R-1110-1 — scope.** Asked which fix this run builds, she chose "Both units (Recommended)":
  Unit A and Unit B as proposed above.
- **R-1110-2 — the five abandoned cursor rows.** She chose "Delete after the fix (Recommended)":
  "Once the fixed build is on your devices, I prepare the exact statement and it runs only at
  your word. The backlog then purges promptly, in bounded steps, with no long round." Nothing
  touches production before that word.
- **R-1110-3 — the cast.** She chose "Opus builds, Fable reviews (Recommended)": a fresh Opus
  implementer per unit, a fresh Fable cold reviewer per ladder round.
- **R-1110-4 — the mobile tickets.** She chose "Verification only (Recommended)": VM-182, VM-183
  and VM-262 "stay open under VM-278, reworded as 'verify on the phone's next install with the
  timing readout', and close when the phone's own numbers confirm." VM-232, VM-263, VM-264 and
  VM-184 stay under VM-278 as they are.

- **R-1110-5 — the release (2026-11-28, in chat, after the coordinator's note that VX-1101
  merges first and 1.6 would ship without this fix).** Her words: "hmm. let's include the syncing
  fix in 1.6. if 1101 is done first, 1110 can do the release." So 1.6 waits for this run; when
  VX-1101 has merged first, this session carries the 1.6 release after its own merge. The
  release's own rules are unchanged: the notes shown to her before anything publishes, the
  coordinator's GO with main frozen, `release.sh` attended.

PROVISIONAL, for her at the handoff: **P-1110-1** the sweep's cadence under B1 (the first clean
round after the library opens, hourly, after a Delete forever); **P-1110-2** A3's bound (16
families a sweep) and how the remainder continues; **P-1110-3** a device hearing of purges from
the ledger now drops them family by family, keeping what the purging device kept. All land in
`notes/QUESTIONS.md` at the merge, with P-1110-4 and P-1110-5 ("Unit B as built").

## Binding principles for the build

The architect skill's constitution P-1 … P-9 binds by reference
(`.claude/skills/architect-phase/SKILL.md`); this fix has no user-facing door, so P-7 and P-8 are
the ones in play: red-on-old stays absolute, and P1 (cost ∝ viewport and edit, never the
library) binds the sweep exactly as it binds the substrate. Added for this run:

- **V-1. Purging is the one physical delete in the app.** No change may make a family eligible
  that today's code would defer or void, nor purge a row today's code would keep. A1 and A2 are
  parity changes: every existing purge suite passes with ZERO test edits.
- **V-2. SyncSpec and the purge memo outrank the brief.** A conflict is a stop-and-report.
- **V-3. No schema change.** No migration, no index, no mirror change. If one looks necessary,
  stop and report (a synced one is a §12 event and hers).
- **V-4. No production contact.** The implementer never runs `Tools/prod-read.sh` or any network
  call; tests use the fake transports.

## The brief — UNIT A: the sweep costs nothing when nothing can purge

**Read first, in full:** CLAUDE.md and its loaded canon; `notes/SyncSpec.md`;
`notes/sync-postmortem-fragments.md`; `notes/plans/phase-13j-purge-memo.md`;
`notes/SessionResiliencyProtocol.md` (the checkpoint protocol binds from the first commit); this
file from the top through this brief; `notes/plans/vx-1110/trace-1-janitor-cost.md` (Q2, Q3 and
its "cases where the root's own seq is NOT enough" table are the design) and
`notes/plans/vx-1110/measure-1-sweep-cost.md`. Then `Sources/VariorumCore/Sync/PurgeJanitor.swift`
and `PurgeFamily.swift` whole, and the suites you will stand on: `PurgeConvergenceTests`,
`PurgeOpsTests`, `PurgeSweepTeardownTests`, and every other test that names `PurgeJanitor`,
`PurgeFamily` or `LocalPurge`.

**The work, in this order, one commit (pushed) per piece, the pin before the fix:**

- **A1 — skip what cannot purge.** In `PurgeJanitor.collectRoots`' four tombstone arms
  (`PurgeJanitor.swift:393-425`), a root whose own `sync_row_seq.server_seq` is above the horizon
  is not collected, UNLESS a live `purge_intent` names it (then it is collected and judged as
  today). Intent-arm roots are untouched. A root with no `sync_row_seq` row (seq absent or 0) is
  collected as today. Do it in the collection SQL, so a deferred backlog costs a seek per
  tombstone and no expansion. T1's equivalence argument is the proof obligation: restate it in
  the code comment in two or three plain sentences. **Pins (red on today's code, each verified by
  behavioural revert):** (a) a sweep over N above-horizon tombstone roots of each kind runs ZERO
  family expansions — count them through a test seam you propose (an internal counter or hook on
  the janitor; say which in your record before building it); (b) the same roots at or below the
  horizon are collected and judged exactly as before; (c) an above-horizon tombstone root named
  by a live intent is still collected, and a restored one still completes its intent as `.stale`;
  (d) local-only families (no seq rows) purge on the local road as before. **Parity:** every
  existing purge and sync suite green with zero test edits. Check `LocalPurge` and every other
  caller of `collectRoots` (the signed-out road passes its own horizon): state in the record what
  each passes and that its behaviour is unchanged, with a pin if the signed-out road could be
  affected.
- **A2 — the two table scans.** (1) `SELECT id FROM container_block WHERE block_id = ?`
  (`PurgeFamily.swift:164-165`) must be served by the two partial indexes that exist
  (`uq_cblock_ownership`, `idx_cblock_dead_block`): the same rows, live and dead, no scan.
  (2) The stranded-originals ancestor query (`PurgeFamily.swift:205-224`) must drive from the
  ancestor set, and cost nothing for a family whose blocks have no `derived_from` edge. Same
  result sets, row for row. **Pins:** plan pins on the app's own SQLite (run `EXPLAIN QUERY PLAN`
  through GRDB in a test and assert no `SCAN container_block` and no scan of `block` for these
  statements — red on today's code); result-equivalence pins that compare old SQL and new SQL
  over a seeded store with lineage, stranded originals, dead and live placements (keep the old
  SQL as a test-only oracle). **Parity:** zero test edits elsewhere. While there, the two smaller
  scans T1 found (`canvas_layout WHERE container_id`, `lens_choice WHERE variant_id` and `WHERE
  lens_id IN`): fix them the same way ONLY if a partial index already serves them with the same
  rows; otherwise leave them and say so (V-3: no new index).
- **A3 — the drain bounded. PROPOSE BEFORE BUILDING** (an architect's fork): write your proposal
  into your batch record and STOP for a ruling. It must answer: how many eligible families one
  sweep may purge; what "the rest waits" means for collection order (stable, so no family
  starves) and for the report; how the remainder continues without waiting on Unit B's cadence;
  whether the ledger reconciliation's single local write for many families
  (`PurgeJanitor.swift:325-339`) needs the same bound or is safe once A2 lands (give the measured
  cost of reconciling 1,400 families after A2); and the pins. Do not touch `SyncScheduler` or the
  app: that is Unit B.
- **The measure.** `Tests/VariorumCoreTests/VX1110SweepCostProbe.swift` is in the tree,
  uncommitted, gated on `VX1110_PROBE=1`. Run its 1,391-root sweep before your first change and
  after A1, and again after A2 with the backlog made ELIGIBLE (the horizon above every root, a
  fake `executePurge`) to time a drain. Record the numbers. Then decide with the architect
  whether a trimmed form of it stays in the PR as a gated measure; as written it does not.

**Out of scope, do not fix, list if you meet them:** the stranded original's live comment
(`.stale` forever), the pruning pass (step 5), `SyncScheduler`, `SyncEngine`, the app.

**Records.** Create `notes/plans/vx-1110/batch-a.md` at the START with a LIVE STATUS section
(per piece: NOT-STARTED / IN-PROGRESS — exactly what remains / DONE (hash)), flipped in the same
commit as each piece; every unverified claim marked PENDING; each pin listed with its
red-on-old evidence (the failing output's key line) and how the revert was done. Announce a
revert in the record before starting it and commit first. Repo-relative paths only (the push
guard refuses a home path). No attribution trailer on commits. Push after every commit; a
refused push is fixed in the commit, never bypassed.

**Machine rules.** Work only in this worktree. Headless only: `swift build` and
`swift test --filter <Suite>` from the worktree root, each prefixed `nice -n 10` (the stage
coordinator's ask while other sessions' test runs are live); never `xcodebuild`, never an app,
a simulator or a store on disk outside the tests' own temporary files. Wait in the foreground
for every run (poll the log; never end your turn on a background wait). At the end run the whole
core suite once (`nice -n 10 swift test`) and report the exact totals line. No subagents, except
at most one Sonnet reader for an external fact. If the tree moves under you (files you did not
change), stop and report.

**Your final message:** the pieces with their commit hashes, each pin with red-on-old confirmed,
the before/after probe numbers, the core suite's totals line, your A3 proposal if it is still
waiting for a ruling, what you met and left alone, and your own self-assessment: where a
reviewer should look hardest.

## Unit A, first half — A1 and A2 as built (the orchestrator's verification, 2026-11-28)

The implementer's record is `notes/plans/vx-1110/batch-a.md`. Verified here, not trusted: the
commits exist and are pushed; the production diff is two files, `Sync/PurgeJanitor.swift` and
`Sync/PurgeFamily.swift`, read line by line against T1's equivalence; no existing test file
changed (`git diff --stat` shows three NEW test files only).

- **A1 (`d1ab4ca95`).** `PurgeJanitor.collect` gives each of the four tombstone arms a `waits`
  column: the root's own `sync_row_seq` present, above 0 and above the horizon, AND no live
  `purge_intent` naming it. A waiting root is counted into `familiesDeferred` and never expanded.
  The intent arm is untouched. `completeStaleIntents` voids intents by the same key the `waits`
  test reads (table, row id, live), so the two agree. Pin (a) red on old (every root expanded
  and judged), reproduced by revert; guards (b), (c), (d) each shown to have teeth by a mutation.
- **A2 (`886422c24`).** `PurgeFamily.placementIDs` reads a block's placements as the live half
  `UNION ALL` the dead half, one per partial index (disjoint, together every row);
  `PurgeFamily.strandedOriginalCandidates` is the same query with `anc CROSS JOIN block`, so it
  starts from the ancestor set. Plan pin red on the A1 tree (22 placement scans, 8 block scans),
  reproduced by revert; two equivalence pins keep the old SQL as oracles. The two small scans
  (`canvas_layout`, `lens_choice`) stay: no existing index serves them and V-3 forbids a new one.
- **Measured (debug build, 1,391 roots):** a sweep with nothing eligible 14.1–14.7 s → 123–129 ms
  in memory, of which 110 ms is the pruning read. A drain of 1,389 eligible families, local work
  only: 33.4 s → 7.0 s in memory, 30.7 s on the encrypted store (22 ms a family). One ledger
  reconciliation of 1,389 families in its single write: 8.3 s → 4.0 s in memory, **24.2 s on the
  encrypted store**.
- **Core suite at the end:** `747 tests in 140 suites passed` · `4259 tests in 589 suites passed
  … with 5 known issues` (VX-529's declared markers) · `32 tests in 4 suites passed`.
- **Met and left alone (tickets at closeout):** `Queries.setAsideOriginals`
  (`Sources/VariorumCore/Queries/RestoreCost.swift:219-229`) carries the same `FROM anc JOIN
  block` shape A2 fixed, very likely a block scan per Restore confirm.

## A3 — RULED (the architect, 2026-11-28; the proposal is `notes/plans/vx-1110/batch-a.md`'s "A3 proposal", adopted with these amendments)

1. **The bound: 16.** A transported sweep purges at most 16 families (synced or local-only
   alike); deferred and stale families never spend it. PROVISIONAL P-1110-2. A time budget is
   declined (it needs a clock to pin and paces by the machine).
2. **The order: intents first, as today; then every tombstone root by its own publication seq
   ascending** (an absent seq sorts first; ties by table name, then id), merged across the four
   arms. Only an earlier-published family can go ahead of a waiting one, so none starves, and the
   order is SyncSpec §9's authority, never a wall clock.
3. **The report** gains `rootsLeftForNextSweep`: the collected roots not reached when the budget
   ran out (0 whenever the sweep purged fewer than 16). A sweep that stops at the budget skips
   step 5 (pruning).
4. **Continuation** needs no scheduler change in Unit A (today's scheduler sweeps after every
   clean round). Unit B's cadence carries the rule: while the last sweep left roots, the next
   clean round sweeps. No round is ever started just to drain.
5. **The ledger reconciliation is bounded by transaction, never by call.** The page sorted by
   `purgedSeq` and cut into chunks of whole seq groups (one `executePurge` is one family and one
   seq, so no family splits); **at most 16 families per write transaction** (the proposal's 64
   is declined: 16 is about a third of a second of writer time on her store, and one number for
   both paths is easier to hold); each chunk advances the scan point to its own highest seq; all
   chunks run inside the one call, so the whole page is still screened before anything pushes
   (the 13j ladder's B2). **A cancel between chunks THROWS** (`CancellationError`); the call
   never returns a count that could be read as a completed screen. Inside `sweep`, that throw is
   caught and the sweep returns its report so far, keeping VX-657's contract.
6. **`LocalPurge` is unchanged.**
7. **Pins:** the proposal's P3-1 … P3-7, plus P3-8: a reconciliation cancelled between chunks
   throws, leaves the scan point at the last finished chunk, and a second call completes to the
   same end state as an uncut one. `PurgeSweepTeardownTests` and every other existing suite stay
   green with zero edits.
8. **The probe stays, trimmed and gated:** one file, `Tests/VariorumCoreTests/PurgeSweepCostProbe.swift`,
   gated on `VX1110_PROBE=1`: the at-shape sweep with nothing eligible, the eligible drain and
   the ledger reconciliation, each in memory and on the encrypted store. The scaling runs, the
   page-read counts and the statement breakdown go (M1's file records them).
   `VX1110SweepCostProbe.swift` is removed in the same commit.

## A3 — RE-RULED (the architect, 2026-11-28; supersedes items 2, 5 and 7 of "A3 — RULED"; items 1, 3, 4, 6 and 8 stand)

**What happened.** The A3 implementer checked the ruling's premise before building and stopped
(`notes/plans/vx-1110/batch-a3.md`): purge families are NOT independent, so a pass's end state
depends on its order and grouping. Purging a note re-dirties a block deleted earlier from it
(survivor detachment, `PurgeFamily.swift:321-340`), and purging a block deletes the lineage
edges the stranded-original rule walks (`:165-168`, `:217-282`). Four twin-world checks on the
A1 + A2 tree show it (E1 … E4 there). The architect's first ruling was wrong on items 2 and 5;
the stop was the brief's own clause working. The orchestrator traced E4's mechanism through the
code independently and it holds.

**The re-ruling:**

- **Item 2 — the order is TODAY'S** (intents; then containers, readings, blocks and takes, each
  by id). No reordering. The bound stops between families and the next sweep re-collects the
  same remainder in the same order, so V-1's "the end state equals today's drain" holds by
  construction. Starvation in principle (a later note going ahead of a waiting block) is accepted:
  at 16 a clean round against a few tens of new 30-day roots a day it cannot build up.
- **Item 5 — the ledger reconciliation takes ONE seq group per write transaction** (one
  `executePurge` is one family and one seq), in ascending seq, each write advancing the scan
  point to its own seq; every group runs inside the one call (the 13j ladder's B2 stands); a
  cancel between groups throws `CancellationError`, and `sweep` catches that and returns its
  report so far. This replays the purging device's own sequence, family by family.
  **It changes behaviour, in the keeping direction only:** where today's single write judges the
  stranded-original join over the whole page at once and drops originals the purging device and
  the mirror kept (E3), the receiver now keeps what the purger kept. No row is purged that
  today's code would keep. Recorded as PROVISIONAL P-1110-3 for her.
- **V-1 for A3, restated:** (sweep) the end state of a bounded drain run to quiescence equals
  today's unbounded drain run to quiescence, under a constant clock; (reconciliation) the rows
  dropped are a SUBSET of today's, and equal to the purging device's own drain wherever the two
  stores held the same rows.
- **Item 7 — the pins:** P3-1 the budget (red on old). P3-2 drain parity against TODAY's code:
  twin stores, unbounded versus repeated bounded sweeps, a constant clock, equal dumps and
  ledgers, including E1's world. P3-3 deferred and stale families never spend the budget. (P3-4,
  the order pin, is withdrawn: the order does not change.) P3-5 one write per seq group, counted
  (red on old). P3-6 a reconciliation cancelled between groups throws, leaves the scan point at
  the last finished group, and a second call completes to the same end state as an uncut run of
  the NEW code. P3-7 the whole page is screened inside the one call before anything can push.
  P3-9 E3's world: the receiver ends holding what the purger holds (red on old: today's one
  write drops the two originals), and its dropped rows are a subset of today's.
  `PurgeSweepTeardownTests` and every other existing suite green with zero edits.
- **Item 8, one correction:** the trimmed probe's ledger page gives one seq per FAMILY, as
  production grants them (the old probe gave one per row).

**Not this run's (VX-1115, filed, Needs Lillian):** E4 — today's code can purge a kept original,
and the take left on it, while a descendant lives; E2 — originals orphaned for ever once the
block between them and a live descendant is purged. Her library holds the shape: 30 deleted
blocks sit between a live, unplaced original (37) and a live descendant (40); 6 become purgeable
when the horizon moves on 2026-12-06, about 12 on 12-07, all 30 by 12-21/22. Nothing in A3
makes this better or worse: the order is unchanged, and a receiver replays what the purger did.
**R-1110-2 is HELD behind VX-1115** (the orchestrator's hold, in the keeping direction: removing
the abandoned cursor rows would release the whole backlog through today's rule at once).

## The brief — UNIT A, second half (A3): the drain bounded

A fresh implementer (Unit A's first session ended at 567k tokens). **Read first, in full:**
CLAUDE.md and its loaded canon; `notes/SyncSpec.md`; `notes/sync-postmortem-fragments.md`;
`notes/plans/phase-13j-purge-memo.md`; `notes/SessionResiliencyProtocol.md`; this file from the
top through this brief; `notes/plans/vx-1110/batch-a.md` whole (A1 and A2 as built, their pins
and seams, the measures, and the A3 proposal this ruling amends). Then
`Sources/VariorumCore/Sync/PurgeJanitor.swift` and `PurgeFamily.swift` whole, `LocalPurge`, and
the suites: `PurgeConvergenceTests`, `PurgeOpsTests`, `PurgeSweepTeardownTests`,
`VX1110SweepSkipTests`, `VX1110FamilyScanTests`.

**Build "A3 — RULED" as amended by "A3 — RE-RULED" above, exactly.** Where they differ, the
re-ruling wins (today's order; one seq group per write; the pins as re-listed; one seq per family
in the probe's page). One commit (pushed) per
piece, each pin written first and shown red on the current tree where the ruling changes
behaviour (P3-1, P3-5, P3-9), parity pins green on both sides with their teeth shown by a
mutation (P3-2, P3-3, P3-6, P3-7). Do not touch `SyncScheduler`, `SyncEngine` or the app.
Binding principles V-1 … V-4 above bind you: V-1 here means the END STATE of a full drain equals
today's unbounded drain (P3-2's twin stores: equal dumps, equal ledgers), and no family purges
that today's code would keep.

**Records.** `notes/plans/vx-1110/batch-a3.md`, opened at the START with LIVE STATUS; the same
rules as Unit A's brief ("Records", "Machine rules"), which bind you word for word: checkpoint
protocol from the first commit, the revert announced and committed-before, repo-relative paths,
no trailer, every `swift` command under `nice -n 10`, headless only, foreground waits, no
subagents, stop if the tree moves under you. At the end: the whole core suite once, its exact
totals lines; the trimmed probe's three in-memory figures and the two encrypted ones (drain,
reconciliation) after A3.

**Your final message:** the pieces with hashes; each pin with its red-on-old or mutation
evidence; the probe figures; the suite's totals lines; what you met and left alone; where a
cold reviewer should look hardest.

## Unit A, second half — A3 as built (the orchestrator's verification, 2026-11-28)

Record: `notes/plans/vx-1110/batch-a3.md`. The production diff is one file,
`Sync/PurgeJanitor.swift`, read line by line against the re-ruling; no existing test file was
edited (two new suites, and the probe renamed and trimmed as ruled).

- **The bound (`438600ad3`).** `familiesPerSweep` (16). Inside the family loop, after the
  already-taken skip and before the next family is staged: once 16 have purged the sweep returns,
  with `rootsLeftForNextSweep` = the distinct roots not yet processed. The order is untouched.
  P3-1 red on old (one sweep purged all 35 and minted pruning intents); P3-2 parity against
  today's code green on both trees (unbounded [37, 0] against bounded [16, 16, 5, 0], E1's world
  included) with teeth shown by a reversed-order mutation; P3-3 with teeth.
- **The reconciliation (`10a17bdbd`).** The page grouped by `purgedSeq`, ascending; one write
  per group, each setting the scan point to its own seq; `Task.isCancelled` checked before each
  group and thrown as `CancellationError`; `sweep` catches that and returns its report with the
  finished groups' rows counted. P3-5, P3-6 and P3-9 red on old (P3-9: today's single write
  drops the two originals the purger kept); P3-7 with teeth.
- **Measured after A3 (debug build, 1,389 eligible families; the encrypted runs beside another
  session's load):** a full drain is 88 sweeps of at most 16 — longest sweep 0.36 s in memory,
  3.5 s on the encrypted store; a reconciliation of the same families is 1,389 one-family writes
  of about 26 ms each on the encrypted store, where it was one write of 24 s.
- **Core suite on `bd05c9d45`:** `747 tests in 140 suites passed` · `4264 tests in 591 suites
  failed … with 6 issues (including 5 known issues)` · `32 tests in 4 suites passed`. The one
  real failure is `PerfBenchmarkTests.timelinePageIsFlatOrUnderBudgetInCorpusSize`, a wall-clock
  budget run under another session's load; alone it passes (`6 tests in 1 suite passed`). The
  whole suite is owed again on a quiet machine at the gates (ledger row 12).
- **For the ladder's eye:** where the bound check sits and what `rootsLeftForNextSweep` counts;
  the scan point now written once per group; the sweep's catch also covers GRDB's own
  cancellation of a group's write (before A3 that made the sweep throw).
- **Left alone, for closeout tickets:** E1's needless push (purging a note re-dirties a block
  deleted earlier from it), now pinned as today's behaviour by P3-2; VX-1115's E2 and E4.

## Unit B as built (the orchestrator's verification, 2026-11-28)

Record: `notes/plans/vx-1110/batch-b.md`. Verified here: the commits are pushed and the tree
clean; `git diff --diff-filter=M` over every test directory is EMPTY (no existing test was
edited, though the brief allowed cadence edits: the existing scheduler-with-janitor compositions
pass unedited because a fresh scheduler's first clean round still sweeps); the new
`SyncScheduler.runOneRound` read whole.

- **B1 (`f0fe33888`).** One round context is made at the top; the ledger pre-pass runs inside
  it; a cancelled pre-pass ends the round before the pull; a clean round publishes not-syncing
  and its counts, and only then may the sweep run, inside the serialized loop, when
  `SweepCadence.isDue` says so (never swept · an hour · the live intents' mark changed · the last
  sweep left roots). The cadence's state moves only when a sweep returns.
- **B2 (`4458097c8`).** `SyncRoundContext` (new file): the round's key id, its one signer and
  the verified schema version, made by `SyncEngine.makeRoundContext()` and handed to the
  pre-pass, the pull, the push and the sweep; absent everywhere else. **An idle round is four
  calls: `sync_schema_version · sync_challenge · sync_purge_ledger · sync_pull`** (thirteen
  before).
- **B3 (`b3961a342`).** The per-window `.onReceive` is gone; `BecameActiveSync` is one app-scope
  subscription made once by the app delegate. Its pins (`BecameActiveOneRoundTests`) compile in
  the Mac test target and wait for the stage.
- **Core suite on `0f64e9b83`** (machine loaded): `747 tests in 140 suites passed` · `4281 tests
  in 593 suites passed … with 5 known issues` (VX-529's markers) · `32 tests in 4 suites passed`.
  Mac target: `** TEST BUILD SUCCEEDED **`.
- **Provisionals added by the build, for her at the handoff:** **P-1110-4** a key change in the
  middle of a round refuses that round with the existing "it retries on the next sync" sentence;
  **P-1110-5** clicking into the app with no main window open now asks for one round (before, no
  window meant no hook and no round). And inside P-1110-1: on a synced library a Delete
  forever's physical removal may now wait for the hourly sweep once its intent has been seen —
  invisible, since the rows leave every surface at the confirm.

## The ladder (2026-11-29)

**Round 1 — a fresh Fable cold reviewer, `notes/REVIEW_PROMPT.md` verbatim, the whole diff
`git diff origin/main...HEAD` at `a6db89dec`.** Findings: `notes/plans/fixes/vx-1110-ladder-round1.md`.
**0 BLOCKER · 0 MAJOR · 1 MINOR · 2 NIT.** The reviewer ran the run's 33 new pins and the four
existing purge and reconciliation suites green on the tree, confirmed no existing test was
edited, and re-derived A1's equivalence, A3's bound and order, the reconciliation's
screen-before-push, the cadence and the round context's refusal order from the code. One thing
it noticed in passing, worth keeping: the ledger pre-pass used to run with no account-binding
check, and the round context now closes that.

Dispositions (no `Sync/` finding, so no reviewer-written fix; no code change this round):

| Finding | Disposition |
|---|---|
| **R1-MINOR** — the phone's round timing (VM-65) reads `isSyncing`, which now drops before the sweep, so the readout the three mobile tickets close on measures the exchange only | **ACCEPTED, as words.** It is the ruled design (the cleanup is no longer part of "Syncing"). VM-182, VM-183 and VM-262 gain a line saying what the readout now spans and that a drain's own evidence is the sweep's report or the mirror's stamps (done in Linear, 2026-11-29); the handoff says the same. |
| **R1-NIT-1** — the round's one signer is built on the engine's transport and spent against the janitor's: one object in every composition today, said at `SyncRoundContext.swift:14-18`, enforced nowhere | **RECORDED, no change now.** A sentence at `SyncSession.configure`'s janitor wiring rides the next touch; in the closeout's small Debt ticket. |
| **R1-NIT-2** — three private copies of the tests' statement log, and private seed helpers beside the shared ones | **RECORDED, no change now.** The same small Debt ticket. |

The ladder closes here: a round that finds no new BLOCKER or MAJOR earns no next round.

## The gates (2026-11-29, on the tree with VX-1101's merge in it)

- **The whole core suite, quiet machine, `nice -n 10 swift test`: GREEN.** `747 tests in 140
  suites passed` · `4286 tests in 593 suites passed after 344.728 seconds with 5 known issues`
  (VX-529's declared markers) · `32 tests in 4 suites passed`; exit 0.
- **One hang before it, in an existing test, traced and ticketed (VX-1128).** The first run
  never finished: `PurgeSweepTeardownTests.aLockLandingMidSweepClosesOnlyAfterTheHeldReadEnds`
  waits ten seconds for the signed-out sweep's first read to park on a hold; inside the parallel
  run that read started later, the test's `#require` failed, and its `defer` closed the store
  while the read then parked with nothing left to release it. A process sample showed the two
  sides (the test in `DatabasePool.close()`, the reader in `LocalPurge.sweep`'s first read on
  the hold's semaphore). This run changed nothing on that road before the read's first step
  (the diff from `LocalPurge` on is `collect`'s body only, which runs after it) and edited no
  existing test; the suite passed in five earlier whole runs on this code and in the re-run
  above. Treated as that test's latent flaw.
- **The whole Mac target (leg 1), 03:10:50 → 04:09:08 on `f714009c3`, bundle `vx1110-gate-mac`:**
  `Test run with 6699 tests in 1172 suites failed after 3337.056 seconds with 15 issues
  (including 14 known issues)` — main's baseline plus this run's two B3 pins, both green
  (`BecameActiveOneRoundTests`), and **ONE real failure, a stale pin of the old shape:**
  `Phase9cAuthWiringTests.theBecomeActiveHookRunsOneSyncRound` (`Phase9cAuthWiringTests.swift:305`)
  source-walks `VariorumApp.swift` for the literal `services?.sync.triggerSync()`. B3 moved the
  became-active hook out of the main window's content into the one app-scope subscription
  (`VariorumAppDelegate.swift:113-115`), so the literal is no longer in that file. The pin's
  intent holds (the hook runs one sync round, through the sync session directly, no bridge-era
  wrapper); its target file is stale. Unit B could not run app tests and its search for tests
  encoding the old shape missed this source-walk. **GATE FIX G-1 (brief for one small
  implementer pass):** in that one test, read `VariorumAppDelegate.swift` beside
  `VariorumApp.swift`; assert the delegate's `BecameActiveSync` closure carries
  `services?.sync.triggerSync()`, that `VariorumApp.swift` no longer carries a
  `didBecomeActiveNotification` subscription of its own, and keep the no-`triggerLifecycleRound`
  check over both files; update the doc comment to say where the door lives. No production
  line changes. Red-on-old is the gate's own failure line above; green is the suite re-run
  alone under the held stage claim (`-only-testing:VariorumTests/Phase9cAuthWiringTests` and
  `-only-testing:VariorumTests/BecameActiveOneRoundTests`, each confirming its own "Test run
  with N tests" line). This is the run's ONE edit to an existing test, made because R-1110-1's
  B3 moved the thing it scans.
  **G-1 landed (`f0ba10ab5`, test file only, +54/−8) and the coordinator ACCEPTED leg 1** as the
  whole target on `f714009c3` plus that one file re-run alone: the pin now reads both files and
  guards both ways (in the delegate exactly one `BecameActiveSync {` and exactly one
  `services?.sync.triggerSync()`, inside it; in `VariorumApp.swift` no `didBecomeActiveNotification`
  and no trigger literal; no `triggerLifecycleRound` in either). Re-run alone under the same
  claim, 04:12:00 → 04:12:13: `Test run with 16 tests in 2 suites passed` (14 in
  `Phase9cAuthWiringTests`, 2 in `BecameActiveOneRoundTests`). So the Mac leg reads: 6,699 tests
  in 1,172 suites, 14 known issues (main's), 0 failed after G-1. Stage released 04:12:57.
- **The whole phone target (leg 2), a fresh iPhone 17 Pro simulator on iOS 26.2 (`vx1110-gate`),
  booted 04:15:13, settled five minutes (load 4.03), 04:20:22 → 04:36:22 at `08b771eff`:**
  `Test run with 1335 tests in 239 suites passed after 933.651 seconds with 6 known issues` —
  main's baseline exactly; the device shut down and deleted. ACCEPTED by the coordinator.
- **The release-notes suites, alone, after the 1.6 notes gained this run's two lines
  (`f4c48e1e4`), 04:39:50 → 04:40:00:** `Test run with 35 tests in 4 suites passed` —
  `WhatsNewTests` (11), `VersionSchemeTests` (4), `VocabularySweepTests` (19) ran and passed;
  `VX343WhatsNewCaptureTests` (1) is a gated capture harness and reports skipped, as designed.
- **Step 0's headless half** ran inside leg 1: `Suite "VX-509 — THE STANDING FIRST-RUN DRILL:
  every first-run arm to its first round, no relaunch" passed after 40.745 seconds`.

## The brief — UNIT B: the round trimmed, the cleanup out of sight

**Starts only after A3 is closed on this branch.** A fresh implementer; nothing is assumed
beyond what the repo holds.

**Read first, in full:** CLAUDE.md and its loaded canon; `notes/SyncSpec.md`;
`notes/sync-postmortem-fragments.md`; `notes/plans/phase-13j-purge-memo.md` (§4b, §6c);
`notes/SessionResiliencyProtocol.md`; this file from the top through this brief;
`notes/plans/vx-1110/batch-a.md` and `batch-a3.md` (what Unit A changed; the report's
`rootsLeftForNextSweep`; the reconciliation's cancel that throws);
`notes/plans/vx-1110/trace-3-pull-push-fixed-cost.md` (Q1's call list is the baseline);
`notes/plans/vx-1110/trace-2-round-triggers.md` (§1–§4, §12). Then
`Sources/VariorumCore/Sync/SyncScheduler.swift`, `SyncEngine.swift`, `PurgeJanitor.swift`,
`KeyProofChallenge.swift`, `SupabaseTransport.swift`, `App/Variorum/Shared/SyncSession.swift`,
`App/Variorum/Variorum/VariorumApp.swift` (the became-active hook), and the suites
`SyncSchedulerTests`, `PurgeConvergenceTests`, `PurgeSweepTeardownTests`, `SyncPullTests`,
`SyncPushTests`, and the app's `SyncBeforeRoundTests` and whatever else names `SyncSession`.

**The work, in this order, one commit (pushed) per piece, the pin before the fix. Write each
piece's design into your batch record BEFORE building it; stop for a ruling only where this
brief's contract cannot be met as written.**

- **B1 — the sweep leaves every round and the "Syncing" span.**
  - *The span.* In `SyncScheduler.runOneRound` a clean round is OVER, and the status says so
    (`isSyncing` false, `lastSuccessAt`, `roundsCompleted`, the pending count, all published),
    BEFORE any sweep starts. The sweep still runs inside the scheduler's serialized loop: no
    round overlaps it, `awaitIdle()` still covers it, `retire()` still cancels it at a family
    boundary (VX-657), and a trigger arriving during it is still the one follow-up round, run
    when the sweep returns. A sweep fault still reaches `lastError` without un-succeeding the
    round. The stalled-pull orphan heal stays with its round, inside the span.
  - *The cadence (PROVISIONAL P-1110-1).* After a clean round the sweep runs when ANY of:
    (1) this scheduler has not swept yet (a chain is built per open, unlock and sign-in, so the
    first clean round after the library opens sweeps); (2) an hour has passed since its last
    sweep, by the `date` dependency, never a wall-clock read; (3) the live purge intents have
    changed since its last sweep — one local read, `COUNT(*)` and the greatest `requested_at`
    over live `purge_intent` rows, compared with the pair remembered at the last sweep (her
    Delete forever here, or an intent arriving from another device; a miss costs at most the
    hour); (4) the last sweep's report left roots (`rootsLeftForNextSweep > 0`). Otherwise the
    round ends with no janitor work beyond the pre-round ledger pass. There is no timer and no
    round started only to sweep or drain.
  - *The ledger pre-pass stays before every round* (the 13j ladder's B2). The sweep's own inner
    `reconcileLedger()` is skipped when the scheduler already ran the pre-pass this round; a
    standalone `sweep()` keeps it.
  - *A cancelled pre-pass ends the round.* If the task is cancelled when the pre-pass returns or
    throws (A3 made a reconciliation cancelled between chunks throw), the round ends there as a
    failed round — outbox intact, cursor unmoved, no pull, no push — so a partly screened outbox
    is never pushed.
  - **Pins:** the status stream of a clean round with a slow fake sweep reads not-syncing while
    the sweep still runs (red today); with a controlled clock, rounds two to N inside the hour
    make no `sync_horizon` call and run no collection, and the first round past the hour does;
    a purge intent minted locally makes the next clean round sweep; a sweep that left roots is
    followed by a sweep at the next clean round, until none are left; `retire()` during a sweep
    ends it at a family boundary and `awaitIdle()` returns; a sweep fault leaves `lastSuccessAt`
    standing; a pre-pass cancelled mid-way is followed by no pull and no push. Existing tests
    that assert a sweep after EVERY clean round encode the old cadence: list each in the record
    with the line that changes and why (R-1110-1); edit no other test.
- **B2 — about five calls a round.** The contract:
  - The scheduler makes ONE round context at the start of `runOneRound`: the keys read first (no
    network before them), ONE `sync_schema_version` check, ONE `SyncChallengeSigner`. A failure
    to make it refuses the whole round with the same error, and the same status-row face, that
    today's first failing half gives for that cause (keys unavailable; lockstep mismatch;
    offline), outbox intact and cursor unmoved.
  - The context is handed to the ledger pre-pass, the pull, the push and (when it runs) the
    sweep. Given one, a half skips its own schema check and uses the context's signer; given
    none, it does exactly what it does today. Every caller other than the scheduler passes none
    (`roundNow`'s scheduler path aside): the rotation runner, the re-onboard road, the heal,
    every existing test. Their tests pass with zero edits.
  - Every check that is not the schema version or the challenge stays in its half (the account
    binding's refusal, the pull stage's header, the purge floor). A half whose own key read
    disagrees with the context's key id refuses the round.
  - A challenge refused as spent or expired still gets its one fresh retry. The round's order
    is unchanged (ledger pre-pass → pull → push), and so is the pull loop's stop condition.
  - **Pins:** a counting transport: an idle round makes exactly schema · challenge · ledger ·
    pull, in that order (red today at thirteen calls); a round whose sweep runs adds only
    `sync_horizon` and its purges; a round with one row to push adds only the push; a lockstep
    mismatch refuses before any other call; the standalone entry points make today's calls.
- **B3 — one became-active round per click into the app.** The hook at
  `App/Variorum/Variorum/VariorumApp.swift:375-382` fires once per MAIN window. One activation
  asks for one round, however many windows are open. Prefer one subscription at the app's scope
  over a time window; if the composition makes that impossible, say why and propose. **Pin:**
  with two main windows mounted, one `didBecomeActive` produces one `triggerSync` (red today).
  This pin is a Mac app-suite test: BUILD it with `xcodebuild build-for-testing` (no stage
  needed) and mark it PENDING — it RUNS only in the stage window the orchestrator arranges.

**Out of scope, do not fix, list if you meet them:** everything Unit A's records list as left
alone; the pull's second call when a row arrives; request timeouts and retries (VM-264); a poll
while the app sits open (VM-263); the status row's words; the pruning pass.

**Records.** `notes/plans/vx-1110/batch-b.md`, opened at the START with LIVE STATUS, kept as
Unit A's was; Unit A's "Records" and "Machine rules" bind you word for word, plus:
`xcodebuild build-for-testing` from `App/Variorum/` is allowed (it compiles, it does not run);
`xcodebuild test` is NOT. Never a custom build configuration. At the end: the whole core suite
once (`nice -n 10 swift test`), its exact totals lines, and the Mac app target built for testing.

**Your final message:** as Unit A's, with the idle round's exact call list after the change and
the list of existing tests you had to edit for the cadence, line by line.

## T3's verdict (adjudicated 2026-11-28 — the orchestrator spot-checked the cited lines)

The pull and push legs hold no cost that grows with the library on an idle round. Findings:
`notes/plans/vx-1110/trace-3-pull-push-fixed-cost.md`.

- **Thirteen sequential calls on an idle round, fourteen when one to three rows arrive** (the
  pull loop stops only on an EMPTY window, `SyncEngine.swift:666`, so any arrival costs a second
  `sync_pull`). Eight of the thirteen repeat a call the same round already made: four of the five
  schema-version checks, three of the four challenge fetches, and the sweep's second ledger read
  (`PurgeJanitor.swift:145`). The floor is five. The Nov 22 report's list holds line for line;
  its "five challenge fetches" is four. With E-7 this is a few seconds a round: H3 is a real,
  smaller share.
- **No sleep, back-off or timeout anywhere in `Sync/`.** A stalled request waits out the system's
  default.
- **The device's own pushed rows come back in its next pull** (the server's pull does not filter
  the caller's rows): each is applied again, costs the second `sync_pull`, and fires the repair
  passes for its table.
- **One marker can stay set round after round: the seeded-furniture fold's**
  (`SeededFurnitureDedupe.swift:195-199`). While set, every pull — an empty one included — opens
  a write transaction and re-runs the fold, whose title reads walk every note row. T3 sizes that
  at milliseconds to tens of milliseconds: not the tens of seconds. Whether her stores carry a
  shape that keeps it set cannot be read from the mirror (titles are sealed); it is an open item,
  not a lead. The sample-library marker cannot stay set; the wing-mend marker costs only its own
  entries.

## T2's verdict (adjudicated 2026-11-28 — the orchestrator spot-checked the cited lines)

Her sentence, explained from the code. Findings: `notes/plans/vx-1110/trace-2-round-triggers.md`.

- **"whenever I click onto it, it immediately starts saying syncing again"** — the became-active
  hook (`App/Variorum/Variorum/VariorumApp.swift:375-382`) calls `triggerSync()` on every click
  into the app, with no debounce and no "a round just finished" check, and the scheduler raises
  `isSyncing` before its first network call (`SyncScheduler.swift:217-220`). The hook sits on
  each MAIN window's content, so two main windows start two rounds per click: the second lands
  mid-round and becomes the one immediate follow-up.
- **"when I click away it keeps saying syncing"** — leaving the app writes nothing and starts
  nothing (no resign-active, resign-key or hide handler touches sync or the store). What she sees
  is the click-in's round, and its follow-up if one is queued, still running. Nothing pauses a
  round when the app is not frontmost.
- **The face is the flag.** The sidebar row reads `SyncScheduler.Status.isSyncing` and nothing
  else (`App/Variorum/Shared/SyncStatusViews.swift:157-164`), with no minimum display time. The
  flag is true from the pre-round ledger check through the pull, the push, the whole janitor
  sweep and the orphan heal, and a round and its follow-up run with no gap between them.
- **A round cannot start its own successor on a quiet library.** Every write a round makes is in
  apply mode, lands outside `sync_outbox`, or drains the outbox to zero, which the settle
  observation ignores (it is deduped on the count and guarded on `pending > 0`). The exceptions
  each cost one extra round, never a chain. So there is no loop: H2 stands as "long rounds,
  started by every click", and nothing more.
- **Rounds per activation with nothing changed:** one; two with two main windows or after an
  unlock with something in the outbox; a click during a running round costs the rest of that
  round plus one more. Switching in more often than one round lasts keeps the row on "Syncing"
  without a break.
- **Not determined:** the Mac's actual round duration (nothing on the Mac measures a round, and a
  clean round logs nothing); whether App Nap slows a round once the app is hidden.

### The follow-up: clicking around inside the app (her second report; adjudicated 2026-11-28 against `AppSession.swift:668-695` and `Operations+Variant.swift:445-468`, `:767-777`)

- **Browsing writes, through the leaving savepoint.** Leaving a note — the next row in the
  Library, a book's next note, a search result, closing its window — runs `closeAutoCommit` for
  that note whether or not she edited it (`App/Variorum/Shared/AppSession.swift:668-695`). It
  writes one quiet savepoint for every live, unlocked take whose text differs from its latest
  savepoint, **or that has never had a savepoint and is not empty**
  (`Sources/VariorumCore/Operations/Operations+Variant.swift:767-777`). Takes are born without
  one: typed blocks, divides and merges, imports, the AI door's `create_note` and
  `insert_blocks`, seeded books. Each is written once; the next leaving finds it clean.
- **Her library's reservoir (production, read-only):** 4,950 live takes have never had a
  savepoint, in 199 of her 943 notes. Each of those notes writes when it is first left. The last
  48 hours' quiet savepoints arrive as single-stamp batches of first savepoints (14 at one
  instant, 15 at another): a note left with its freshly typed blocks.
- **So a click that leaves such a note starts a round three seconds later** (the outbox settle),
  and that round lasts 41–55 s (E-9). A second such note left meanwhile queues the one
  follow-up. That is "repeatedly shows syncing" with only the app open.
- **No click starts a round without writing.** Opening a note, mounting the editor, the caret,
  selection, mode switches (kept in local defaults), picking a book, a shelf or a wing, the
  Trash, Archived, an Arrivals row and an untouched Settings window write nothing. Key-window
  changes, sheets and popovers post no became-active. Two small needless writers were found on
  the way: a PDF reference's page turn rewrites `reference.view_state` every time, and the book's
  order dial rewrites `reading.sort_field` on re-picking the same order.
- **The leaving savepoint is designed behaviour** (OverallModel §3: leaving a note that carries
  unsaved changes keeps one quiet savepoint per edited take). The defect is the length of the
  round it starts, not the write.

## T1's verdict (adjudicated 2026-11-28 — the orchestrator read `PurgeFamily.swift:87-252` and `PurgeJanitor.swift:476-517` against it)

Findings: `notes/plans/vx-1110/trace-1-janitor-cost.md`. Its index claims were checked with
`EXPLAIN QUERY PLAN` on an in-memory copy of the migrations' tables and indexes.

- **No memory, no early exit — confirmed.** A `.deferred` family only bumps a counter
  (`PurgeJanitor.swift:206-207`); the next sweep's tombstone arms (`:393-425`) carry no seq or
  horizon term, so the same roots come back and are expanded whole. The intent arm already makes
  the cheap check on the intent's own seq (`:377`); the tombstone arms never got it.
- **Two statements inside the expansion scan a whole table, and nobody had seen them.**
  (1) `SELECT id FROM container_block WHERE block_id = ?` (`PurgeFamily.swift:164-165`): both
  indexes that lead with `block_id` are partial (`uq_cblock_ownership` on live rows,
  `idx_cblock_dead_block` on dead ones), and a query with no `deleted_at` term can use neither,
  so the whole placement table is read once for EVERY block of EVERY family. (2) The
  stranded-originals ancestor query (`PurgeFamily.swift:205-224`): the planner walks every block
  and only then consults the ancestor set, once per family that holds a block, lineage or not.
  These two are the per-family cost; the verdict's own reads are point lookups.
- **A cheap check reaches the same outcomes.** In the four tombstone arms, a root whose own
  `sync_row_seq` is above the horizon can only come out `.stale` or `.deferred`
  (`PurgeJanitor.swift:496`, `:510`, `:516`), and those two differ in what they write only when a
  live purge intent names the root (`completeStaleIntents`, `:579-596`). So "skip a tombstone
  root whose own seq is above the horizon, unless a live intent names it" leaves the store
  byte-identical to today's expand-and-judge. Roots from the intent arm stay out of the check:
  a restored root must still reach `.stale`, or its leftover intent could later claim a
  re-delete (the 13j ladder's B1).
- **What the check does not cure:** the collection scans stay table-sized (cheap: tens of
  milliseconds), and E-8's bursts stay, each family paying the same two scans again.
- **Nothing ever retires a device cursor.** A device id belongs to the library on that device
  (`App/Variorum/Shared/Protection/NewRoadSyncKeyProvider.swift:59-62`), and a new one is minted
  when a library is created (the 0.10 crossing included), on Make this my library, when a library
  is opened that this Mac holds no memory item for, and on returning to a library after another
  was open. The server's only writer is the pull's upsert and its only deleter is account
  deletion; the 60-day rule drops a row from the minimum and no sooner. The three cursors of
  October 22–23 fit the 0.10 crossing (inferred); the two of October 7–8 predate it and their
  cause cannot be read from code. A cap trigger exists in the repo undeployed
  (`Server/supabase/maintenance/vx919-device-cursor-cap.sql`), and one stale row was once deleted
  by hand at her word (SyncSpec §12, the pre-13x entry).
- **The design said otherwise.** The purge memo (`notes/plans/phase-13j-purge-memo.md`): "The
  janitor trails behind, invisibly … She never waits on it, and never sees it." (`:77-79`) and "A
  small periodic pass, riding the existing sync scheduler" (`:141`). The build runs it after
  every clean round, inside the flag the sidebar shows. The memo has no case for a device that
  takes a new id: to the server each abandoned id is "one phone in a drawer" for 60 days. The
  13j ladder's finding B6 parked the sweep's cost as "corpus-shaped per clean round" in the old
  ledger; it named the collection scans only.
- **Pruning starves, separately.** Step 5 counts savepoints an intent already names, so with the
  horizon frozen the same first 64 takes are chosen forever (`PurgeJanitor.swift:636-677`). Not
  this ticket's cause; a ticket of its own at closeout.

## The briefs (each tracer reads its own section and "Rules for every tracer")

### Rules for every tracer

- You are one of four Opus tracers working at the same time in ONE worktree,
  `~/dev/variorum-vx-1110` (the spawn message gives its absolute path). Use absolute paths under it. Never work in
  `~/dev/variorum` (the main checkout) or any other worktree.
- READ-ONLY, with two exceptions: you write your own findings file, and M1 alone writes its one
  scratch test file. No other file is created or edited. No `git add`, `commit`, `push`, `stash`,
  `checkout` or `restore`: the orchestrator commits. If a file you did not write changes under
  your reads, that is another tracer's findings file; leave it alone.
- Only M1 runs `swift build` / `swift test`. Nobody runs `xcodebuild`, launches any Variorum app,
  touches a simulator, the screen, a store on disk, or the network. Nobody runs
  `Tools/prod-read.sh` or any other `Tools/` script: if a production fact would settle something,
  write it under a heading `PROD FACT WANTED` in your findings file with the exact question, and
  go on.
- Never spawn subagents.
- Write your findings file INCREMENTALLY (create it at the start, add to it as you go): the file
  on disk is the deliverable; your final message is a short summary of it.
- Every claim carries its `file:line`. Mark each claim TRACED (you read the code path end to end)
  or INFERRED (you are reasoning past what you read). Say plainly what you could not determine.
  No fix is to be written; you may list fix options with their trade-offs at the end.
- The repo is public. Write no account id, device id, email address or credential into your file.
- Required reading before tracing: this file down to the end of your own brief;
  `notes/SyncSpec.md` §2–§5 and the paragraph on Phase 13j in §12; for T1 and M1 also
  `notes/plans/phase-13j-purge-memo.md` (the purge design; read its §2, §4 and addenda headings,
  then what your trace needs).

### T1 — the janitor's per-round cost (findings: `notes/plans/vx-1110/trace-1-janitor-cost.md`)

Settle, from the code, exactly what `PurgeJanitor.reconcileLedger()` and `PurgeJanitor.sweep()`
cost on ONE round of a signed-in, unlocked library when nothing can purge. Files:
`Sources/VariorumCore/Sync/PurgeJanitor.swift`, `PurgeFamily.swift`, `SyncTransport.swift`,
`SupabaseTransport.swift`, `KeyProofChallenge.swift`, and the scheduler's call sites
(`SyncScheduler.swift:239`, `:281`).

1. List every server call the two functions make in one round, in order, counting the
   challenge round trips (`SyncChallengeSigner.call`), and say which are repeated needlessly.
2. For one root of each kind (container, reading, block, variant, and an intent root), list every
   SQL statement `PurgeFamily.expand` and `familyVerdict` run and how each scales (rows of the
   family, rows of a table, an index used or a scan). Read the schema's indexes
   (`Sources/VariorumCore/Persistence/`) to say which statements scan. Give the cost of one
   `.deferred` family as a formula, and the per-round total for E-4's backlog.
3. Confirm or refute: a root whose verdict is `.deferred` is re-collected and fully re-expanded
   by every later sweep, with no memory and no early exit. Could `collectRoots` (or a check before
   `expand`) reject a root from its own `sync_row_seq` against the horizon and reach exactly the
   same verdicts? Name every case where the root's own seq is NOT enough (stale intents, restored
   rows, local-only families, an outbox-pending member, the block and variant arms).
4. `prunableSavepoints` and step 5 of the sweep: what do they cost per round, and can step 5 mint
   intents round after round?
5. Where does a device id come from, and when does a client start presenting a NEW one (a
   re-join, Open Library, a reinstall, the 0.10 crossing, Leave/Move account, a test account)?
   Trace `device_cursor`'s writers on the server (`Server/supabase/`) and say whether anything
   ever removes or retires a cursor row before the 60-day age-out. This explains E-2's five rows.
6. What did the purge memo intend for a device that never returns, and for the sweep's cadence
   (every round, or less often)? Quote the memo's lines.

### T2 — what starts a round on the Mac, and what "Syncing" covers (findings: `notes/plans/vx-1110/trace-2-round-triggers.md`)

Files: `App/Variorum/Shared/SyncSession.swift`, `AppServices.swift`, `AppSession.swift`,
`SyncStatusViews.swift`, `App/Variorum/Variorum/VariorumApp.swift`, and whatever they call.

1. Enumerate EVERY road that starts a sync round on the Mac (`triggerSync`, `roundNow`, `flush`,
   direct `scheduler.trigger()`), with the user-visible occasion for each: launch, became-active,
   resign-active, window focus, unlock, the outbox settle, the network path, Sync now, account
   acts, the scheduler's own follow-ups. For each say whether it is debounced or rate-limited.
2. Her words: "whenever I click onto it, it immediately starts saying syncing again, then when I
   click away it keeps saying syncing". Trace what a click INTO the app does and what a click AWAY
   does. Does leaving the app write anything (the leaving savepoint `closeAutoCommit`, a flush, a
   setting) that lands in `sync_outbox` and so starts a round three seconds later?
3. Can a round cause its own successor? Trace every local write a round makes OUTSIDE apply mode
   (the janitor's, a repair's explicit outbox rows, `requestPurge`, `sync_state`, the dedupe and
   fold passes) and whether each fires the outbox observation at `SyncSession.swift:230`. Does
   `database.observe` drop a repeat of the same count? Does a permanently non-empty outbox (a
   deferred or refused row) make every later outbox touch start a round?
4. What exactly makes the sidebar row say "Syncing": which `SyncScheduler.Status` fields, held
   from where to where, and does the face add any minimum display time or delay of its own?
5. The `beforeRound` occasion (VX-683): what the Mac hands in, what it costs, and whether it can
   itself write and re-trigger.
6. State the smallest and the usual number of rounds that one activation of the app produces
   when nothing has changed anywhere, with the reasoning.

### T3 — the pull and push legs on a round with nothing to do (findings: `notes/plans/vx-1110/trace-3-pull-push-fixed-cost.md`)

Files: `Sources/VariorumCore/Sync/SyncEngine.swift`, `PullStage.swift`, `SupabaseTransport.swift`,
`KeyProofChallenge.swift`, `Repairs.swift`, `SampleLibraryDedupe.swift`,
`SeededFurnitureDedupe.swift`, `BookWingMend.swift`, `ApplyProfile.swift`.

1. For `engine.pull` then `engine.push` on a round where the server has zero to three new rows
   and the outbox is empty: list every server call in order (schema version, challenges, the
   pull, `sync_pull_remaining`, auth refresh, anything else), and every local transaction with
   what it reads and writes. Give a count of network round trips for the whole round when T1's
   janitor calls are added (take T1's list from `PurgeJanitor.swift` yourself; do not wait).
2. The post-apply passes: which repairs, dedupes, folds and mends run on an EMPTY pull window or
   a window of a few rows, and what does each cost? Look hard at the one-shot and deferral
   markers in `sync_state` (the sample-library dedupe's marker, the seeded-furniture fold's, the
   book wing mend's): can any marker stay set round after round, so that a whole-library pass
   (rendering and hashing every note of a seeded book, say) runs on every pull?
3. Any per-round work whose cost scales with the library rather than with the window: a scan of
   `sync_row_seq`, `sync_outbox`, a table walk, the lockstep or completeness checks, the pull
   stage's header checks.
4. Any wait, timeout, retry or sleep inside a round (the visibility horizon's 2 s, a backoff).
5. End with a per-round budget table: step → network round trips → local work → scales with.

### M1 — time the sweep at her library's shape (findings: `notes/plans/vx-1110/measure-1-sweep-cost.md`)

Build a THROWAWAY headless probe that times one `PurgeJanitor.sweep()` (and one
`reconcileLedger()`) over a store shaped like E-4, with a fake purge transport. One scratch file
only: `Tests/VariorumCoreTests/VX1110SweepCostProbe.swift` (it is not part of any PR as written;
the fix's implementer may later adopt it as a pin). Read `PurgeConvergenceTests.swift`,
`PurgeSweepTeardownTests.swift` and `FakeSyncServerTests.swift` first for the harness.

1. Seed: about 1,300 notes (containers) holding about 27,000 blocks, 39,000 takes and 36,000
   savepoints in proportion; of those, 172 containers, 8 readings, 1,192 lone blocks and 19 takes
   tombstoned more than 30 days ago, each with `sync_row_seq` entries ABOVE the horizon the fake
   transport answers, plus a pool of younger tombstones (about 3,400 blocks) that must not be
   collected. Seed through the operations layer where that is quick enough and by direct SQL
   where it is not; say which.
2. Time, with `ContinuousClock`: `collectRoots` alone; the whole `sweep()`; `reconcileLedger()`
   with an empty ledger page. Report the count of roots collected, deferred and purged (it must
   be 1,391 collected, 1,391 deferred, 0 purged, or say why not), and the time per root by kind.
3. Run it on the on-disk database stack the app uses if the test harness can open one (the
   encrypted store is the honest measure; an in-memory store flatters). Report both if you can,
   and say which you ran. Debug build numbers are fine; say so, and add a release-mode run
   (`swift test -c release --filter VX1110SweepCostProbe`) if it builds.
4. Then halve and double the deferred backlog (about 700 and 2,800 roots) to show how the time
   scales.
5. Use `swift test --filter VX1110SweepCostProbe` only; never the whole suite. Wait in the
   foreground for every build and run. Report the numbers exactly as measured, with the machine's
   state (other builds running will slow you: say if `pgrep -fl xcodebuild` shows any).

## Environment traps (carried into every brief)

- A real-store or test-host instance may be running; never quit or kill anything. This phase
  launches no app at all.
- Headless `swift build` / `swift test` on the core package needs no stage; every `xcodebuild
  test` does, through the nov28 coordinator (REQUEST → READY → GO → RELEASE).
- Never add a build configuration. Never `git checkout` over uncommitted work. Push after every
  commit; no attribution trailer on commits.
- Production is read-only, through `Tools/prod-read.sh`, by the orchestrator alone.
