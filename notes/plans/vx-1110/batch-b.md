**Not done in this session:** B3's two Mac app-suite pins (`BecameActiveOneRoundTests`) were BUILT, not run — their run is PENDING the stage window; no other app or phone test was run, the phone target was not built, and nothing was walked (this unit has no face; the round's length on her Mac is the gates' and the release's to see).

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
| B1 — the sweep leaves every round and the "Syncing" span (design below) | DONE (`f0fe33888`; pin B1-5's tooth `234ae30ad`) — pins B1-1…B1-9 green; red on the pre-fix tree shown (table below); parity: every core suite that drives a sync client, the fake server, the janitor, the family, the local purge, the scheduler or an engine (67 files, 89 suites) `✔ Test run with 593 tests in 90 suites passed after 121.332 seconds.` with ZERO edits to existing tests. Reverts and mutations: DONE, every one red (table below) |
| B2 — about five calls a round | DONE (`4458097c8`) — pins B2-1…B2-8 green; red on the B1 tree shown (table below); parity 728 tests in 96 suites green, zero edits to existing tests. Reverts and mutations: DONE, every one red (table below; B1-8 strengthened to keep its tooth after B2) |
| B3 — one became-active round per click into the app | DONE (`b3961a342`) — the Mac target and its tests BUILT for testing (`** TEST BUILD SUCCEEDED **`); B3-2's predicates red on the pre-fix sources, green on the fix (script); the pins' RUN PENDING the stage window |
| The whole core suite at the end; the Mac target built for testing | DONE — `nice -n 10 swift test` on `0f64e9b83` (load average 20–33, another session's runs live), SUITE EXIT 0: `✔ Test run with 747 tests in 140 suites passed after 69.876 seconds.` · `━ Test run with 4281 tests in 593 suites passed after 402.527 seconds with 5 known issues.` (the 5 are VX-529's declared markers) · `✔ Test run with 32 tests in 4 suites passed after 30.195 seconds.` The count check: A3's 4,264 in 591 + 17 new pins in 2 suites = 4,281 in 593. Zero edits to existing test files (`git diff --diff-filter=M 32aa8d32a..HEAD -- Tests/ App/Variorum/VariorumTests/` is empty). The Mac target: `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS'` on the B3 tree, `** TEST BUILD SUCCEEDED **` |

**Revert state: no behavioural revert is in flight** (B2's checks ran at `4458097c8`/`bc324d371`, each undone with
`git checkout -- Sources/VariorumCore/Sync/`; `git diff` clean afterwards. B1's ran at `234ae30ad`.)

### B2's checks (each at `bc324d371`; `swift test --filter "VX1110RoundCallsTests|VX1110RoundCadenceTests"`)

| Check | The edit | Result |
|---|---|---|
| R-B2a — behavioural revert of B2 | every half handed no context; the builder's schema check removed (the B1 round shape) | RED: B2-1 `["schema", "challenge", "ledger", "schema", "challenge", "pull", "schema"]`, B2-2 (10 calls), B2-3 (9), B2-4 `["schema", "schema"]`, B2-7 (the server's key fence) — the B1 tree's values exactly |
| R-B2b — behavioural revert of the key-id clause | `admit` always passes | RED, B2-7 alone: the halves ran on mixed keys (`["schema", "challenge", "ledger", "pull"]`, then the fence's "keys were replaced") |
| M-B2-5e — B2-5's teeth, engine | the context-less road skips its schema check | RED, B2-5 (3 issues: `engine.pull`, `engine.push` ×2) |
| M-B2-5j — B2-5's teeth, janitor | the janitor's own road answers the marker without asking | RED, B2-5 (2: `reconcileLedger`, `sweep`) |
| M-B2-6 — B2-6's teeth | the builder asks the schema before reading the keys (and again after) | RED, B2-6 (locked keys made a call) and the call lists of B2-1/2/3/7 |
| M-B2-8 — B2-8's teeth | the signer's stale road keeps the stale stash (`KeyProofChallenge.swift`) | RED, B2-8 (the retry met a stale nonce again; the round failed) |
| R-B1c on the B2 tree | the cancelled-pre-pass guard removed | first GREEN: after B2 the pull half makes no call before its own cancellation stops it, so B1-8's call list could not tell. B1-8 was strengthened (a counting account binding — the pull half's first act — must not run after the cancelled pre-pass); re-run: RED, `bindingReads.value == readsAtThePrePass` |

### B1's checks (each edited only `Sync/SyncScheduler.swift` at `234ae30ad`; logs in the session scratchpad)

| Check | The edit | Result (`swift test --filter VX1110RoundCadenceTests`) |
|---|---|---|
| R-B1a — behavioural revert of the span | the sweep run ahead of the end-of-round publish | RED, B1-1 alone: `during.isSyncing → true`, `during.roundsCompleted → 0` (the pre-fix values) |
| R-B1b — behavioural revert of the cadence | `isDue` always true (a sweep after every clean round) | RED: B1-2 (3), B1-3 (3), B1-4 (1), B1-9 (1) — the pre-fix values |
| R-B1c — behavioural revert of the cancel guard | `if false, Task.isCancelled` | RED, B1-8 alone: `→ ["schema"]` (the pre-fix value) |
| M-B1-56 — the sweep detached from the loop (B1-5's and B1-7's teeth) | the sweep in an unawaited `Task` | RED: B1-5 (`!idled.value` — awaitIdle returned with the sweep still held; the retired sweep then went on and half-did families), B1-7 (calls reached the transport beside the sweep; three rounds, not two), and collateral reds in B1-2/3/4/6 |
| M-B1-6 — a sweep fault un-succeeds the round (B1-6's teeth) | `lastSuccessAt = nil` in the sweep's catch | RED, B1-6 alone |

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

## B3 — the design (settled before building)

**The mechanism (T2 §1, R1):** the became-active hook is a SwiftUI `.onReceive(didBecomeActiveNotification)` on
`mainWindowContent`'s `.ready` branch (`App/Variorum/Variorum/VariorumApp.swift:375-382`); every main window
instantiates the content, so one activation calls `triggerSync()` once per main window — two windows, two rounds
(the second lands mid-round and becomes the follow-up).

**The fix: one subscription at the app's scope.** A small Mac type, `BecameActiveSync`
(`App/Variorum/Variorum/BecameActiveSync.swift`), subscribes ONCE to `NSApplication.didBecomeActiveNotification` on
a notification center (the default one in production; a private one in the pin) and calls its trigger once per
notification. The app delegate — one per app, alive before the first window, already holding the services weakly
for the quit door (`VariorumAppDelegate.services`, wired beside them at every ready) — makes the one instance at
`applicationDidFinishLaunching`, its trigger `services?.sync.triggerSync()`. The per-window `.onReceive` is removed.
A time window is not used.

Consequences, stated: with N main windows, one activation is one `triggerSync()`. With NO main window open (only a
note window, or none), an activation now also asks for a round, where before it asked for none; the services and
their sync session live at the app's scope in both shapes, so this is "one activation asks for one round, however
many windows are open" taken at zero too. Locked, the delegate's services are nil (the lock lets them go), so an
activation asks for nothing, as before. `triggerSync()` keeps every gate it has (the restore hold, the chain, the
occasion before the round). The phone's road (the scene's `.active`) is untouched.

**The pins** (`App/Variorum/VariorumTests/BecameActiveOneRoundTests.swift`; Mac app suite: BUILT with
`xcodebuild build-for-testing`, RUN only in the stage window the orchestrator arranges — PENDING):

| Pin | Kind | On today's tree |
|---|---|---|
| B3-1 with two real main-size windows mounted beside the app-scope subscriber, one `didBecomeActive` posted on its center asks for exactly one trigger; two activations, two | behavioural | compile-red (names the new type); the per-window shape it replaces asked for one per window |
| B3-2 the composition: no scene content in `VariorumApp.swift` subscribes to `didBecomeActiveNotification`; the delegate makes exactly one `BecameActiveSync`, whose trigger is the services' `triggerSync()`; no other app file asks for a round on activation | structural (the source-scan idiom of `MCPAsksWaitTests.noSceneHostsTheAskSheet`) | RED (the `.onReceive` sits in `mainWindowContent`) |

**B3 as built.** `App/Variorum/Variorum/BecameActiveSync.swift` (one Combine subscription on the given center, the
trigger called on the main actor); `VariorumAppDelegate` makes the one instance in `applicationDidFinishLaunching`
(`self?.services?.sync.triggerSync()`); `mainWindowContent`'s `.onReceive` removed (a comment points at the pin).

**B3's evidence (headless; the RUN is PENDING for the stage window):**
- `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS'` from `App/Variorum/` on the B3 tree:
  `** TEST BUILD SUCCEEDED **`, both new files compiled (`SwiftCompile … BecameActiveSync.swift`,
  `… BecameActiveOneRoundTests.swift`), no warning in a touched file.
- B3-2's four predicates evaluated by a script over the sources (the test's exact rules: comments stripped, the
  same strings): on the pre-fix tree `e0a809a7e` — `VariorumApp.swift subscribes to didBecomeActiveNotification` ·
  `delegate makes 0 BecameActiveSync` · `delegate has no services?.sync.triggerSync()` ·
  `Variorum/VariorumApp.swift asks (triggerSync) on activation` (RED, four issues); on the B3 tree — none.
- B3-1 PENDING its run (compile-red on the pre-fix tree by construction).
- For the stage window: `xcodebuild test -scheme Variorum -destination 'platform=macOS'
  -only-testing:VariorumTests/BecameActiveOneRoundTests`; its behavioural revert is `git revert` of the B3 commit's
  three app files — B3-2 then reads the four issues above.

## B2 — the design (settled before building)

**The baseline** (T3 Q1d, verified against today's code): an idle round with a janitor is thirteen sequential
calls — pre-pass `schema · challenge · ledger`; pull `schema · challenge · pull`; empty push `schema`; sweep
`schema · [schema · challenge · ledger] · challenge · horizon`. After B1 an idle round inside the hour runs no sweep,
so it is seven: `schema · challenge · ledger · schema · challenge · pull · schema`.

**The context** (`Sources/VariorumCore/Sync/SyncRoundContext.swift`, internal — nothing outside the module can make
or pass one): `SyncRoundContext { keyID; signer }`, made by `SyncEngine.makeRoundContext()` — internal, called only
by `SyncScheduler.runOneRound`, once, at the round's start (after its first publish, before the pre-pass). Its
order is the pull half's own refusal cascade, the one that surfaced first today (the pre-pass swallowed its own
refusals): the account binding (no network), the keys (`roundCrypto`, no network), the device identity (no
network), then ONE `sync_schema_version`, then ONE `SyncChallengeSigner` over the round's keys. A failure ends the
round with that error, through the same failure bookkeeping as the round's catch (same `lastError`, same
offline class, same face) — outbox intact, cursor unmoved, no pre-pass, no pull, no push.

**The halves given a context** (each an internal overload; every public entry point is unchanged and passes none):

| Half | Given a context | Given none (today, byte for byte) |
|---|---|---|
| `PurgeJanitor.reconcileLedger(context:)` (the pre-pass) | reads its keys; refuses if their id differs from the context's; no schema check; the context's signer | `preflight()` as today |
| `SyncEngine.pull(progress:context:)` | the account binding, the keys and the identity as today; the key id compared; no schema check; the context's signer; the stage header, the belt, the loop and its stop condition untouched | as today |
| `SyncEngine.push(context:)` | the account binding and the keys as today; the key id compared; no schema check; the context's signer | as today |
| `PurgeJanitor.sweep(ledgerReconciled:context:)` (B1's scheduler sweep) | keys read and compared; no schema check; the context's signer for its horizon, its purges (and its reconciliation, if the pre-pass did not run to its end) | `preflight()` as today |
| `healPurgeOrphan` | — | as today (the brief: the heal passes none) |

**A half whose key read disagrees with the context's key id** refuses the round with
`SyncError.keyProofChallengeStale` ("Sync couldn't complete a security check just now — it retries on the next
sync. Nothing is lost while it waits."): the next round makes a fresh context from the keys as they then stand.
PROVISIONAL (for QUESTIONS at the merge; the brief names the refusal, not its words): the options were
`encryptionKeysUnavailable` (names the wrong fix — the keys are present) and a new `SyncError` case (needs new
words on the status row, which this unit does not touch); the stale-challenge sentence is the existing one that is
true here. A stale or spent challenge keeps its one fresh retry: the signer is unchanged, only shared.

**The one signer across the halves.** Its stash (8 nonces) is spent ledger → pull → push chunks → horizon →
purges; when it runs dry the signer fetches another batch, as it does today inside a half. Its enroll road fires at
most once a round instead of once a half. The signer is built on the ENGINE's transport and handed to the janitor's
calls: the composition passes one transport to both (`SyncSession.configure`; every test composition passes the same
server or a forwarding wrapper of it).

**What a round makes, after B2** (janitor wired): idle `schema · challenge · ledger · pull`; with one to three rows
arriving, `+ pull` (the loop's empty-window stop, untouched — out of scope); with rows to push, `+ push` per chunk;
when the sweep is due, `+ horizon` and its purges (one more `challenge` whenever the stash of eight runs dry); a
lockstep mismatch `schema` and nothing else. Without a janitor (every app-side composition today): `schema ·
challenge · pull` (+ push).

**The pins** (`Tests/VariorumCoreTests/VX1110RoundCallsTests.swift`, the B1 instrument `VX1110RoundLog`):

| Pin | Kind | Expected on the B1 tree |
|---|---|---|
| B2-1 an idle round makes exactly `schema · challenge · ledger · pull`, in that order | the bug pin | RED (seven calls) |
| B2-2 a round whose sweep runs adds only `sync_horizon` (and its purges, with nothing else) | | RED |
| B2-3 a round with one row to push adds only the push | | RED |
| B2-4 a lockstep mismatch refuses before any other call; the error and the face are today's; outbox intact, cursor unmoved | | RED (two schema calls) |
| B2-5 the standalone entry points make today's calls (`engine.pull`, `engine.push` empty and with a row, `reconcileLedger`, `sweep`) | parity | green; teeth by mutation |
| B2-6 keys unavailable refuse before any call, with today's error | parity | green |
| B2-7 a half whose key read disagrees with the context's key id refuses the round; outbox intact, cursor unmoved | new clause | compile-red; teeth by mutation |
| B2-8 a challenge gone stale between the halves gets its one fresh retry; the round is clean | the signer's road, shared | green on both; teeth by mutation |

**B2 as built.** `Sync/SyncRoundContext.swift` (the type and its `admit(keyID:)`); `SyncEngine.makeRoundContext()`
(account → keys → identity → the one schema check → the signer); `SyncEngine.pull(progress:context:)` and
`push(context:)` (internal), both through one private `roundSigner(_:context:)` whose `nil` branch is today's
lines (the schema check, then a fresh signer) moved verbatim; `PurgeJanitor.preflight(_:)` with the context branch,
`reconcileLedger(context:)` (internal), and the sweep's internal entries carrying the context to their preflight and
to the reconciliation they still run when the pre-pass did not finish. `SyncScheduler.runOneRound` makes the context
at the top of the round's `do` (so its refusal flows through the round's own catch), runs the pre-pass after it, and
hands it to the pull, the push and the sweep. Public signatures unchanged; `pullToHead`, `healPurgeOrphan`,
`reonboardFromAccount` and every standalone entry pass none.

**Existing tests edited for the call count: NONE.** No existing core or app test counts the round's plumbing
calls: `GatedSpyTransport`, the app's `RecordingTransport`s and `OrderLogTransport` leave the schema and challenge
calls unrecorded or uncounted, and `SyncEncryptionTests.CountingTransport` asserts zero contacts under locked keys,
which still holds (the context reads the keys before any call).

**B2's red on the B1 tree** (`swift test --filter VX1110RoundCallsTests` on `549d1f5de` + the pin file):
`✘ Test run with 8 tests in 1 suite failed after 0.325 seconds with 7 issues.`

| Pin | The B1 tree | After B2 |
|---|---|---|
| B2-1 idle round | RED: `["schema", "challenge", "ledger", "schema", "challenge", "pull", "schema"]` | `["schema", "challenge", "ledger", "pull"]` |
| B2-2 the sweeping round | RED: `[… "pull", "schema", "schema", "challenge", "horizon"]` (10 calls); with two eligible families 12 | `["schema", "challenge", "ledger", "pull", "horizon"]`; `+ "execute", "execute"` |
| B2-3 a row to push | RED: `["schema", "challenge", "ledger", "schema", "challenge", "pull", "schema", "challenge", "push"]` | `["schema", "challenge", "ledger", "pull", "push"]` |
| B2-4 lockstep mismatch | RED: `["schema", "schema"]` | `["schema"]`, today's error and face |
| B2-5 standalone entries | green | green (today's lists) |
| B2-6 locked keys | green (`[]`, the keys sentence) | green |
| B2-7 a key-id disagreement | RED: the round ran on mixed keys and met the server's fence — `"Sync paused: this account's encryption keys were replaced …"`, six calls | `["schema"]`, the stale-challenge sentence, outbox and cursor intact |
| B2-8 a stale challenge between halves | green | green |

After B2: the B1 and B2 pins `✔ Test run with 17 tests in 2 suites passed after 0.986 seconds.`; parity (every core
suite naming a sync client, the fake server, the janitor, the family, the local purge, the scheduler, an engine,
the challenge signer or the key proof — 95 suites) `✔ Test run with 728 tests in 96 suites passed after 89.283
seconds.` with zero edits to existing tests.

**The idle round's exact call list after B1 + B2:** `sync_schema_version · sync_challenge · sync_purge_ledger ·
sync_pull` — four calls (thirteen before). A round that receives one to three rows adds one more `sync_pull` (the
loop's empty-window stop, out of scope); a round with rows to push adds one `sync_push` per 200-row chunk; a round
the cadence sweeps adds `sync_horizon` and one `sync_purge_execute` per purged family (at most 16), with one more
`sync_challenge` each time the eight-nonce stash runs dry.

## Provisionals for QUESTIONS at the merge (the orchestrator numbers them)

- **P-1110-1 (the cadence, as built):** a clean round sweeps when this chain has not swept, an hour has passed (a
  clock set back counts), the live-intent mark (count, greatest `requested_at`) differs from the one read for the
  last sweep, or the last sweep left roots. The mark is the one read BEFORE the last sweep. A sweep that throws
  leaves the cadence as it was (the next clean round tries again). Consequence for her: on a synced store, a
  Delete forever's physical removal can wait for the hourly sweep (the sweep right after it defers the intent, which
  its own round pushed after its pull; the mark it remembers already holds the intent). Invisible (the rows left
  every surface at the confirm). Option, not built: also sweep while the last sweep left a live intent unpublished
  past its cursor.
- **B2's refusal for a key-id disagreement** inside a round: `SyncError.keyProofChallengeStale`'s sentence ("Sync
  couldn't complete a security check just now — it retries on the next sync. Nothing is lost while it waits.").
  Options weighed: `encryptionKeysUnavailable` (names the wrong fix); a new case with new words (the status row's
  words are not this unit's).
- **B3, zero main windows:** an activation now asks for one round even when no main window is open (a note window
  only, or none); before, it asked for none. The services live at the app's scope in both shapes.

## Met and left alone

- `healPurgeOrphan` keeps its own preflight (schema · challenge · the ledger from 0 · the purge), as the brief
  names; it runs only on a stalled pull, inside the span, now AHEAD of the sweep (it was after it; nothing the sweep
  does feeds it).
- The pull's second `sync_pull` whenever a window held rows (the loop's empty-window stop) — out of scope.
- `deviceLeftBehindReloadRequired`'s early return does not clear `status.progress` — pre-existing, byte-unchanged
  (no progress is published before the pull).
- The phone's own activation road (`MobileShellRouter`'s `.active` and background flush) — untouched; the phone
  target was not built (the phone gate is ledger row 12). `VariorumMobileTests` name `SyncScheduler` but only its
  public surface, which is unchanged.
- The janitor's `reonboardFromAccount` and the A3 probe (`PurgeSweepCostProbe`) call the public entries — no context,
  today's calls.
- No app test composes a purge-capable transport, so the app-side schedulers run with no janitor: for them B1 is
  inert and B2 is `schema · challenge · pull` (+ push) a round.

## Where a cold reviewer should look hardest

1. `SyncScheduler.runOneRound`: the context made at the top of the round's `do`, the pre-pass nested after it (its
   three exits: deviceLeftBehind, the cancel guard, and falling through), and the sweep after the end-of-round
   publish — the second publish re-reads only the pending count and, on a fault, the error.
2. The cadence's mark read BEFORE the sweep and remembered at its return; the throw path leaving the cadence
   untouched; the clock read reused from `lastSuccessAt` (no extra `date.now` per round).
3. `makeRoundContext`'s refusal order (account → keys → identity → schema) against today's first failing half
   (the pull's): a deviceLeftBehind refusal under a mismatched account now reads as the account mismatch.
4. The ONE signer built on the engine's transport and spent by the janitor's calls on the janitor's transport (one
   transport in every composition today); its stash spent across halves; its enroll road once a round.
5. `sweep(ledgerReconciled: true)` skipping the inner reconciliation: a peer's purge that lands between the pre-pass
   and the sweep is executed once more by this sweep (idempotent on the mirror) and reconciled at the next pre-pass.
6. B1-8's tooth after B2 rests on the account binding being the pull half's first act.

## G-1 — the gate fix (2026-11-29)

The whole Mac target's leg 1 failed one stale source-walk pin,
`Phase9cAuthWiringTests.theBecomeActiveHookRunsOneSyncRound`: it read `VariorumApp.swift` for the literal
`services?.sync.triggerSync()`, which B3 moved to the app delegate. Test file only; no production line changed.

- **What changed.** The test now reads `App/Variorum/Variorum/VariorumAppDelegate.swift` beside `VariorumApp.swift` and
  guards both ways (the stage coordinator's condition): in the delegate, exactly ONE `BecameActiveSync {` construction,
  no `BecameActiveSync(` form, exactly one `services?.sync.triggerSync()`, and that literal inside the construction's
  brace-matched closure; in `VariorumApp.swift`, no `didBecomeActiveNotification` and no `services?.sync.triggerSync()`
  (read first: the app file carries no `triggerSync` at all today, so the second absence is legitimate); the
  no-`triggerLifecycleRound` check runs over both files. The doc comment names where the one door lives now.
- **Red on old** is the gate's own failure line (record, "The gates"); on `origin/main` the app file still carries the
  hook (`didBecomeActiveNotification` at line 376, the trigger at 381) and the delegate names no `BecameActiveSync`, so
  four of the new expectations fail there. **Teeth (reasoned, not run):** a wrong expected literal, a second
  `BecameActiveSync {`, or a returning per-window `didBecomeActiveNotification` subscription each turns one expectation
  red.
- **Green**, the two suites alone under the orchestrator's held stage claim, bundle `vx1110-gate-mac`: build-for-testing
  04:11:09 → 04:11:55 (incremental, `** TEST BUILD SUCCEEDED **`); test-without-building 04:12:00 → 04:12:13:
  `✔ Test run with 16 tests in 2 suites passed after 2.000 seconds.` (14 tests in `Phase9cAuthWiringTests` + 2 in
  `BecameActiveOneRoundTests` = 16; xcodebuild prints one totals line for the two `-only-testing` suites together, and
  each suite's own line: `✔ Suite "Auth wiring (Phase 9c, Step 5)" passed after 1.366 seconds.` ·
  `✔ Suite "VX-1110 B3 — one became-active round per click into the app" passed after 0.633 seconds.`)
