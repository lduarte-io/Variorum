**Not done in this session (kept current):** everything below marked NOT-STARTED or PENDING.

# VX-1110 — Unit B: the round trimmed, the cleanup out of sight (batch record)

Implementer: Opus (a fresh session; one batch). Brief: `notes/plans/fixes/vx-1110-mac-always-syncing.md`, "The
brief — UNIT B" (B1 · B2 · B3), with Unit A's "Records" and "Machine rules" binding word for word. Branch
`vx-1110-mac-always-syncing`. Headless core runs (`nice -n 10 swift build` / `swift test --filter`), and
`xcodebuild build-for-testing` from `App/Variorum/` for B3 only (never `xcodebuild test`). Every run waits on the
`.build/vx1110-stage-hold` check first.

## LIVE STATUS

| Piece | State |
|---|---|
| Preflight reading (CLAUDE.md + canon, SyncSpec, the post-mortem, the purge memo §2/§4b/§6b/§6c, the resiliency protocol, the fix file whole, batch-a.md, batch-a3.md, T2 §1–§4 §12, T3, the named code and suites) | DONE |
| B1 — the sweep leaves every round and the "Syncing" span (design below) | DONE (the commit after `c8b5f7ec6`, "VX-1110 B1") — pins B1-1…B1-9 green; red on the pre-fix tree shown (table below); parity: every core suite that drives a sync client, the fake server, the janitor, the family, the local purge, the scheduler or an engine (67 files, 89 suites) `✔ Test run with 593 tests in 90 suites passed after 121.332 seconds.` with ZERO edits to existing tests. Reverts and mutations: NOT-STARTED (next) |
| B2 — about five calls a round | NOT-STARTED |
| B3 — one became-active round per click into the app | NOT-STARTED |
| The whole core suite at the end; the Mac target built for testing | NOT-STARTED |

**Revert state: B1's checks are ANNOUNCED (below) and run next, each editing only
`Sources/VariorumCore/Sync/SyncScheduler.swift` at the committed state named in the commit that announced them,
each undone with `git checkout -- Sources/VariorumCore/Sync/SyncScheduler.swift` before the next. If a session
dies mid-check, `git diff` on that file shows what is reverted; restore it with the same command.**

B1 checks, in order: R-B1a the sweep back inside the span (the sweep block moved ahead of the end-of-round
publish); R-B1b the cadence ignored (`isDue` always true); R-B1c the cancelled-pre-pass guard removed; M-B1-56 the
sweep detached from the loop (an unawaited `Task`); M-B1-6 a sweep fault un-succeeds the round
(`lastSuccessAt = nil` in the sweep's catch).

## B1 — the design (settled before building)

### The span

`SyncScheduler.runOneRound` keeps its order: the ledger pre-pass → pull → push → (on a stalled pull) the orphan
heal. Those stay inside `isSyncing`. Then the round is OVER: the pending count is read, `isSyncing` goes false,
`progress` is cleared, `roundsCompleted` is counted and the status is published — exactly today's end-of-round
block. Only then, still inside the same `runOneRound` call (so inside the serialized loop and the loop's task):

- if the round was clean, a janitor is wired and the cadence (below) says a sweep is due, `janitor.sweep` runs;
- a sweep fault sets `lastError` / `lastErrorIsOffline` (never touching `lastSuccessAt` or `roundsCompleted`);
- the pending count is read again (the sweep can complete intents, detach survivors, mint pruning intents) and the
  status is published once more.

Consequences, each by construction: no round overlaps the sweep (the loop's `running` stays true until
`runOneRound` returns); `awaitIdle()` covers it (waiters resume only when the loop ends); `retire()` reaches it
(`loopTask.cancel()` cancels the task the sweep runs in, VX-657's family-boundary check does the rest); a trigger
arriving during it sets `followUpRequested`, so it becomes the one follow-up round, run when the sweep returns.

The heal moves AHEAD of the sweep (today it ran after it). It reads the stall from the pull's report and the ledger
from 0; nothing the sweep does feeds it, so the order is free, and the brief keeps it inside the span.

### The cadence (PROVISIONAL P-1110-1)

State on the scheduler (actor-isolated, per chain — a chain is built per open, unlock and sign-in):

- `lastSweepAt: Date?` — nil until this scheduler's first sweep returned;
- `intentsAtLastSweep` — the live-intent mark (below) read for the decision that started the last sweep;
- `lastSweepLeftRoots: Bool` — the last sweep's `rootsLeftForNextSweep > 0` (A3).

After a clean round the sweep is due when ANY of: (1) `lastSweepAt == nil`; (2) one hour or more has passed since
it, or the clock reads EARLIER than it (a clock set back counts as the hour passed); (3) the live-intent mark
differs from `intentsAtLastSweep`; (4) `lastSweepLeftRoots`. The decision is a pure function
(`SyncScheduler.SweepCadence.isDue`), pinned on its own as well as through rounds.

- **The clock** is the round's one existing `date.now` read (the one that stamps `lastSuccessAt`): no extra clock
  read per round, so the harness's ticking clocks see the same number of reads as today.
- **The live-intent mark** is one local read per clean round with a janitor:
  `SELECT COUNT(*), MAX(requested_at) FROM purge_intent WHERE deleted_at IS NULL`
  (`PurgeJanitor.liveIntentMark`). A failed read answers nil, which differs from any remembered mark: the safe
  direction is a sweep.
- **Which mark is remembered:** the one read for the decision, i.e. BEFORE the sweep. A change made while the sweep
  runs (her Delete forever mid-sweep, an intent the sweep's own pruning mints or completes) therefore makes the next
  clean round sweep once more; reading after the sweep would absorb such a change and leave it to the hour. The cost
  is at most one extra sweep after a sweep that changed the intents, and it cannot chain (a sweep that changes
  nothing leaves the mark equal).
- **A sweep that throws** leaves the cadence state as it was, so the next clean round tries again (the scheduler's
  offline posture: a fault is retried by the next trigger). A scheduler whose sweeps always fault therefore sweeps
  after every clean round, which is today's cadence, out of the span.
- **No timer, no round started to sweep:** the cadence is consulted only at the end of a clean round that ran for
  its own reasons.

A consequence recorded for her ruling (P-1110-1): on a SYNCED store, the sweep right after a Delete forever finds
the intent not yet published past its own cursor (the round's push lands the intent after the round's pull moved
the cursor), so that sweep defers it, and the mark it remembers already holds the intent. The physical removal then
waits for the hourly sweep (today: the next round's sweep). The rows left every surface at the confirm either way
(memo §4a), so the wait is invisible; it is the "a miss costs at most the hour" the brief names. An option, not
built: also sweep while the last sweep's collection left a live intent unpublished past the cursor.

### The ledger pre-pass and the sweep's own reconciliation

The pre-pass stays before every round (13j ladder B, B2). When it returned normally this round, the sweep the round
runs skips its own inner `reconcileLedger()` (an internal entry, `sweep(ledgerReconciled: true)`); a standalone
`sweep()` keeps it (the public entry is unchanged and passes false). A pre-pass that threw (offline, keys) does not
count: the sweep, if the round still came out clean, reconciles for itself.

### A cancelled pre-pass ends the round

If the round's task is cancelled when the pre-pass returns or throws (A3 made a reconciliation cancelled between
groups throw `CancellationError`), the round ends there: `lastError` is the `CancellationError`, the pending count is
read, `isSyncing` false, `roundsCompleted` counted, published — no pull, no push, outbox intact, cursor unmoved.
Only `retire()` cancels the loop task, so this is the lock / chain-replacement / quit road.

### The pins (`Tests/VariorumCoreTests/VX1110RoundCadenceTests.swift`; written first, run on the pre-fix tree)

A recording transport wraps the fake server: every call logged by RPC name in order, an optional gate on
`sync_horizon` (only the sweep calls it) and on `sync_purge_execute`, an optional armed fault on `sync_horizon`. The
scheduler's clock is a controlled `LockIsolated<Date>` bound around each `trigger()`.

| Pin | Kind | Expected on today's tree |
|---|---|---|
| B1-1 a clean round reads not-syncing (and counted, stamped) while its sweep is still running | the bug pin | RED |
| B1-2 rounds two to N inside the hour make no `sync_horizon` call and leave an eligible family standing; the first round past the hour sweeps and purges it | cadence (2) | RED |
| B1-3 a purge intent minted locally makes the next clean round sweep, inside the hour | cadence (3) | RED through its no-sweep control |
| B1-4 a sweep that left roots is followed by a sweep at the next clean round, until none are left, then no more | cadence (4) | RED through the last round |
| B1-5 `retire()` while the sweep is parked ends it, `awaitIdle()` returns, nothing half-done; a fresh chain finishes | guard (VX-657 kept) | green; teeth by mutation |
| B1-6 a sweep fault reaches `lastError` and leaves `lastSuccessAt` standing | guard | green; teeth by mutation |
| B1-7 a trigger arriving during the sweep is the one follow-up round, run after it | guard | green; teeth by mutation |
| B1-8 a pre-pass cancelled mid-way is followed by no other call: no pull, no push; outbox intact, cursor unmoved | the cancel guard | RED (the pull half's schema check follows today) |
| B1-9 `SweepCadence.isDue`, rule by rule | the pure rule | compile-red (new) |

Existing tests that encode the old cadence (a sweep after EVERY clean round) are the only existing tests this
batch may edit; each is listed below with file, line, old expectation, new, and why.

**B1 as built.** `SyncScheduler.SweepCadence` (the pure rule) and the actor's `sweepCadence` state;
`runOneRound` reads the live-intent mark at the end of a clean round (`PurgeJanitor.liveIntentMark`), publishes
the round's end, then runs `janitor.sweep(ledgerReconciled:)` when due and publishes once more; the pre-pass
records whether it ran to its end, and a cancelled pre-pass ends the round. `PurgeJanitor.sweep(ledgerReconciled:)`
skips step 1 when true; the public `sweep()` passes false. The app's one comment that said "after each clean
round" (`App/Variorum/Shared/SyncSession.swift`, `configure`) now says the cadence. No status field was added.

**Existing tests edited for the cadence: NONE.** The six existing compositions of a scheduler WITH a janitor
(`PurgeConvergenceTests.swift:998`, `SyncReconciliationProbeTests.swift:585`, `:677`, `:759`, `:809`,
`VX1110LedgerGroupTests.swift:313`) each run one round on a fresh scheduler (whose first clean round sweeps) or
loop rounds whose subject is the heal, not the sweep; all green unedited. No app test composes a purge-capable
transport (`grep SyncPurgeTransport App/` finds only `SyncSession.swift`), so every app-side scheduler runs with no
janitor and B1 changes nothing for them.

**B1's red on the pre-fix tree** (`swift test --filter VX1110RoundCadenceTests` with B1-9 held out — it names the
new rule — on `c8b5f7ec6`): `✘ Test run with 8 tests in 1 suite failed after 0.696 seconds with 10 issues.`

| Pin | Today's tree | The key line |
|---|---|---|
| B1-1 | RED, 2 issues | `during.isSyncing → true`; `during.roundsCompleted → 0` |
| B1-2 | RED, 3 issues | rounds 2–4 called `sync_horizon` (`callCount("horizon") == 1` failed); the eligible family was purged inside the hour (`blockStands` false) |
| B1-3 | RED, 3 issues | the quiet control round swept (`callCount == 1` failed), and so did every later round |
| B1-4 | RED, 1 issue | the round after the drain still swept (`callCount("horizon") == 2` failed at its last line) |
| B1-5, B1-6, B1-7 | green (guards) | — teeth by mutation, below |
| B1-8 | RED, 1 issue | `Array(calls[(ledgerAt + 1)...]) → ["schema"]` — the pull half began after the cancelled pre-pass |
| B1-9 | compile-red (names the new rule) | — |

After the fix: `✔ Test run with 9 tests in 1 suite passed after 0.694 seconds.`
