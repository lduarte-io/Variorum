# VX-1110 — Trace T2: what starts a round on the Mac, and what "Syncing" covers

Tracer T2 (Opus), read-only, on the `vx-1110-mac-always-syncing` worktree as it stood 2026-11-28.
Brief: `notes/plans/fixes/vx-1110-mac-always-syncing.md`, section T2. Every claim carries `file:line` and is
marked **TRACED** (the code path was read end to end) or **INFERRED** (reasoning past what was read, or a
platform behaviour not checked in this repo). Paths are repo-relative.

**Status: COMPLETE (2026-11-28).** Read-only; no build, test, script or app launch.

**In five lines.** (1) A click into the app starts a round at once through the one became-active hook
(`App/Variorum/Variorum/VariorumApp.swift:375-382`) — once per MAIN window, so two main windows mean two rounds.
(2) A click away starts nothing and stops nothing: there is no resign-active road on the Mac, the key window is
sticky, and leaving savepoints are tied to notes leaving windows, never to the app switch; the "Syncing" she sees
after leaving is the click-in's round still running. (3) On a quiet library a round cannot start its own successor:
its writes are apply-mode, outside the observed table, or drain the outbox to 0, which the `pending > 0` guard
ignores; each exception (a pruning mint, a stale intent, a repair that fires, a heal, a permanent residue) costs one
extra round, never a chain. (4) The row says "Syncing" exactly while `SyncScheduler.Status.isSyncing` is true —
from the first line of `runOneRound` through the janitor's sweep — with no display delay of its own. (5) One
activation with nothing changed costs one round (one window, idle scheduler); any click that lands mid-round queues
exactly one more, so switching apps faster than a round lasts keeps the row on "Syncing" continuously.

Starting point verified: the earlier read-only phone trace `notes/plans/vx-1033/phone-sync-lag-report.md` §1a–§2
was re-checked against today's code for the Mac. Its shared-half claims hold (the 3 s settle, the 2 s reachability
debounce, the `removeDuplicates` on the outbox COUNT, the one Mac-owned became-active trigger, no timer or poll);
the details and two additions it did not have (the per-window became-active subscription, and the `pending > 0`
guard firing on a count that DROPS) are below.

---

## 1. Every road that starts a round on the Mac (question 1)

All roads but the scheduler's own follow-ups funnel through `SyncSession.triggerSync()`
(`App/Variorum/Shared/SyncSession.swift:288-300`), `roundNow()` (`:317-329`) or `flush()` (`:354-366`). Each of the
three is gated by the restore hold (`roundsHeld`, `:289`, `:318`, `:355`) and needs a configured chain (`:290`). Each
runs the `beforeRound` occasion first and re-reads the gate and the chain after it (`:295-299`, `:320-327`,
`:357-363`), then calls `SyncScheduler.trigger()` (`Sources/VariorumCore/Sync/SyncScheduler.swift:150-158`).

`trigger()` is the only rate control in the system: if no round is running it starts the loop at once; if one is
running it sets `followUpRequested = true` (`SyncScheduler.swift:152-155`), and the loop runs **exactly one** more
round after the current one however many triggers arrived (`:200-204`). There is no minimum spacing between rounds,
no back-off and no timer (TRACED: `SyncScheduler.swift` read whole; no `sleep` in it).

| # | Road | Occasion she would see | Where (file:line) | Debounce / rate limit | Mark |
|---|---|---|---|---|---|
| R1 | **Became active** | every click INTO the app from another app, ⌘-Tab, Dock click, Mission Control return | `App/Variorum/Variorum/VariorumApp.swift:375-382` → `services?.sync.triggerSync()` | **none** — immediate. Coalesced only by the scheduler (a click during a running round = one follow-up round) | TRACED |
| R2 | **Outbox settle** | 3 s after any local write that changes the outbox's row COUNT (typing, a structural act, a savepoint, an MCP write, the hourly idle sweep's auto-commit, the janitor's own intent mints — §3) | `SyncSession.swift:230-237` (observation) → `scheduleSettleTrigger` `:418-425` → `triggerSync` `:423` | **3 s** trailing (`settleDebounce`, `:141`), restarted by each EMITTED count change; the observation is `removeDuplicates()` (`Sources/VariorumCore/Persistence/AppDatabase.swift:266-269`), so a write that leaves the count unchanged neither starts nor restarts it | TRACED |
| R3 | **Configure's first outbox reading** | launch, unlock after a Castle re-lock, sign-in, any chain rebuild | the same observation's initial value (`SyncSession.swift:232-237`; GRDB `ValueObservation` emits the current value first — INFERRED from GRDB's documented contract) | 3 s; fires only if the outbox is non-empty at configure | TRACED (code) / INFERRED (GRDB first emission) |
| R4 | **Network path returns** | Wi-Fi rejoins after a drop, wake with the network down then up | `SyncSession.swift:251-266`, path watch started at `:245`, `SystemNetworkPath` `:81-99`, composed at `AppServices.swift:179` | **2 s** (`reachabilityDebounce`, `:143`); only a not-satisfied → satisfied transition; the first reading never fires (`:259`) | TRACED |
| R5 | **Launch / every services start** | app launch; every unlock after a Castle re-lock (sleep, screen lock, idle minutes — `ProtectionController.swift:80-138`); sign-in | `VariorumApp.swift:309` `fresh.start()` → `AppServices.start()` `AppServices.swift:298-324` → `connectSyncIfAllowed()` `:518-547` → `sync.triggerSync()` `:546` (and `variorumSignInChanged` `:486-497` for a sign-in) | immediate, after owner adoption (`:584-600`) and `configure` | TRACED |
| R6 | **Sync now** | the sidebar row's button (disabled while syncing) | `App/Variorum/Shared/SyncStatusViews.swift:733-749` | none; the door is disabled during a round (`:160-163`) | TRACED |
| R7 | **Resume after a restore hold** | the hold banner's Resume press | `VariorumApp.swift:280-282` → `AppServices.resumeSync()` `AppServices.swift:553-559` | none; rare | TRACED |
| R8 | **Account acts** | Turn on sync, a join, a re-key's first round | `AppBootstrap.swift:1227-1234` → `AppServices.runFirstRound()` `AppServices.swift:567-574` → `SyncSession.roundNow()` | none; rare | TRACED |
| R9 | **Delete Account (refused) reconnect** | a failed account deletion | `AppServices.swift:630-655` (`connectSyncIfAllowed` again) | rare | TRACED |
| R10 | **Scheduler follow-up: a trigger mid-round** | any R1–R9 trigger arriving while a round runs | `SyncScheduler.swift:152-155`, loop `:200-204` | exactly one follow-up round, run **immediately** after the current one | TRACED |
| R11 | **Scheduler follow-up: the orphan heal** | a stalled pull the janitor healed | `SyncScheduler.swift:298-302` | one, immediately; only after a real heal | TRACED |
| R12 | **Scheduler follow-up: the one-writer belt** | another round committed under this one | `SyncScheduler.swift:321-327` | one, immediately, never chained (`isBeltFollowUp`) | TRACED |
| — | **Resign active / window resign key / hide / Space change** | clicking AWAY | none — see §2 | — | TRACED |
| — | **Timer, poll, realtime socket, push** | — | none: no `sleep`/timer in `SyncScheduler.swift` or `SyncSession.swift`; the only periodic clocks in the services are the hourly idle-commit sweep (`IdleCommitScheduler.swift:75-83`), the hourly local purge (no-op while sync is configured, `AppServices.swift:328-334`), the hourly backup recheck (`StoreBackup.swift:99-104`) and Castle's 30 s idle-lock tick (`ProtectionController.swift:102-107`); none calls a trigger road directly | — | TRACED |
| — | **iOS-only roads** (`flush()` at backgrounding, scene `.active`) | not on the Mac | `VariorumMobile/Features/Shell/MobileShellRouter.swift:354`, `:394-403` | — | TRACED (grep: the Mac target has no caller of `flush()`) |

**R1 fires once per main window, not once per click** (TRACED mechanism, INFERRED count). The became-active
subscription is a SwiftUI `.onReceive` on `mainWindowContent`'s `.ready` branch (`VariorumApp.swift:162-382`),
which is the content of the main `WindowGroup` (`:62-63`). Every main window (File ▸ New Window) instantiates its own
copy, so one activation posts one notification and each main window calls `triggerSync()` once. Each call spawns its
own Task that runs `beforeRound` and then `trigger()` (`SyncSession.swift:295-299`): the first starts a round, the
second lands while it runs and becomes a follow-up (`SyncScheduler.swift:152-155`). **Two main windows ⇒ two
rounds per click-in.** Note-only windows (`noteWindows`, `VariorumApp.swift:433-`), the quick-note pad and the
Settings window carry no became-active subscription (TRACED: a grep for `didBecomeActive` over
`App/Variorum/Variorum` and `App/Variorum/Shared` finds only `VariorumApp.swift:376`, `StoreLockView.swift:73` —
the lock face, which refreshes the lobby and triggers nothing — and `ProtectionRoadBar.swift:42`, which
re-evaluates the passphrase reminder against UserDefaults, `PassphraseReminder.swift:77-80`, `:156-168`). The
app delegate's `applicationDidBecomeActive` (`VariorumAppDelegate.swift:130-135`) sanitizes window frames and counts
a day of use in UserDefaults (`CalmAsks.swift:207-214`); neither writes the store. **How many main windows she
keeps open is not known** — see "PROD FACT WANTED / her-hands facts" at the end.

**The MCP door** starts no round of its own (TRACED: no trigger road under `App/Variorum/Variorum/Features/MCP*` —
the grep above for `triggerSync|trigger()` over `App` found none there). An AI write lands through the operations
layer, so it reaches sync only through R2 like any of her own writes (INFERRED from AppSpec §12's "every AI write is
one of §9's operations"; not traced write by write).

---

## 2. A click INTO the app, and a click AWAY (question 2)

### A click into the app (TRACED)

1. AppKit posts `NSApplication.didBecomeActiveNotification`. Each main window's `.onReceive` calls
   `services?.sync.triggerSync()` (`VariorumApp.swift:375-382`) — R1, one call per main window (§1).
2. `triggerSync()` passes the hold gate and the chain check (`SyncSession.swift:289-290`) and spawns a Task that
   awaits `beforeRound` (`:295-296`). On the Mac that closure is `AppServices.swift:263-266`: a lock-protected
   memory read for a pending typed-unlock key load (`AppBootstrap.swift:1240`, `ProtectionOpenRoad.swift:190`), then
   `flushPendingTypingBeforeRound()` (`AppSession.swift:634-639`), which returns at once unless an open note's
   coordinator is dirty. On a click-in nothing is normally dirty: her last keystroke before she left was flushed by
   the 500 ms autosave debounce (`AppSession.swift:309-314`) whether or not the app was frontmost. So the occasion
   costs microseconds and writes nothing (INFERRED for "nothing dirty"; TRACED for the cost when nothing is dirty).
3. `scheduler.trigger()` (`SyncScheduler.swift:150-158`): idle ⇒ the loop starts and `runOneRound` sets
   `status.isSyncing = true` and publishes it as its FIRST act (`:217-220`), before any network call. The sidebar row
   turns to the spinner and "Syncing…" at once (§4). **This is her "whenever I click onto it, it immediately starts
   saying syncing again."** If a round was already running, the click adds exactly one follow-up round instead (`:152-155`).
4. Other things the activation does, none of which writes the store: the delegate's frame sanitizer and day-of-use
   count in UserDefaults (`VariorumAppDelegate.swift:130-135`, `CalmAsks.swift:207-214`); the passphrase reminder's
   re-evaluation against UserDefaults (`ProtectionRoadBar.swift:42-46`, `PassphraseReminder.swift:77-80`, `:156-168`).
5. What the click itself may do AFTER activation, if it lands on something: a click on another note navigates, and
   navigating away from an edited note is a LEAVING — `savepointOnLeaving` → `closeAutoCommit`
   (`SavepointOnLeave.swift:14-23`, `:73-80`; `AppSession.swift:668-695`), one quiet `commit_point` per changed take,
   deduped (AppSpec §9). That row reaches the outbox (`Triggers.swift:106-125`, `commit_point` is captured), the
   count moves, and R2 fires 3 s later — one follow-up if the activation's round is still running. A click that only
   places a caret writes nothing. Navigation state (the Open strip, recency, sidebar width) lives in UserDefaults,
   never the synced `setting` table (`WorkspaceModel.swift:538`, `:801-833`; `ShellSplit.swift:52`) (TRACED).

### A click away (TRACED: it starts nothing and stops nothing)

- **No Mac road listens for the app resigning active in order to write or to sync.** The only
  `didResignActiveNotification` observer is `MenuLifeReporter` (`Core/Views/MenuLifeReporter.swift:55-69`), which
  closes an in-window popover and writes nothing. The only `didResignKeyNotification` observer is the same view
  (`:60-61`). No `windowDidResignKey`, `willResignActive`, `didHide` or occlusion handler exists in
  `App/Variorum/Variorum` or `App/Variorum/Shared` (grep over both).
- **The live editor does not unmount on an app switch**, so no leaving savepoint and no editor finalize runs: the
  key window is STICKY by ruling — `WindowRegistry` has no resign path at all (`Workspace/WindowRegistry.swift:28-35`;
  `RootView.swift:736-739`, "an app switch changes nothing"). The text views' `resignFirstResponder` overrides
  (`CaptureTextView.swift:626-630`, `CommentTextArea.swift:626-630`) only report caret state, and an app switch does
  not move first responder anyway (INFERRED, AppKit behaviour).
- **The quick-note pad files only on close and at quit**, never on deactivation (`QuickNoteView.swift:478-497`,
  the floating `Window` at `VariorumApp.swift:479-490` — a SwiftUI `Window`, not a hides-on-deactivate panel;
  INFERRED for the AppKit default).
- **Leaving savepoints are tied to a note leaving a window, ⌘Q, a lock, or a quick-note filing** — the six roads
  of `SavepointOnLeave.swift:14-47` — never to the app resigning active. (The phone is different: its `.background`
  runs a flush, the leaving savepoints and an awaited round, `MobileShellRouter.swift:286-355`, `:404-437`. None of
  that is compiled into the Mac's road.)
- **Nothing pauses or retires the scheduler on deactivation.** macOS does not suspend the app, and the only things
  that retire a round in flight are a lock (`VariorumApp.swift:303-308` → `AppServices.stop()` `:337-350` →
  `SyncSession.stop()` `SyncSession.swift:376-383`), a chain replacement and quit (`:395-403`).

So **"then when I click away it keeps saying syncing"** is the round the click-in started (plus any one follow-up
queued behind it) simply still running. Three things can lengthen it while she is away, none of which the click away
causes: (a) any edit she made while in the app settles 3 s later into a follow-up (R2 → R10); (b) a second main
window's became-active call already queued a follow-up (§1); (c) INFERRED, not measured: once every Variorum window is
hidden behind other apps, macOS App Nap may throttle the process — nothing in the app opts out (no
`beginActivity`/`NSAppSleepDisabled` anywhere under `App/` or `Sources/`), so a round running while she is away may
run slower than the same round in front.

---

## 3. Can a round cause its own successor? (question 3)

### 3a. What the observation actually fires on (TRACED, with one GRDB-documented step)

- The settle trigger observes `SELECT COUNT(*) FROM sync_outbox` (`SyncSession.swift:232-234`) through
  `AppDatabase.observe`, which is `ValueObservation.tracking(fetch).removeDuplicates().values(in: writer)`
  (`Sources/VariorumCore/Persistence/AppDatabase.swift:250-270`). GRDB re-runs the fetch only after a committed
  transaction that modified the region the fetch read — here the `sync_outbox` table — and `removeDuplicates()`
  drops an equal consecutive count (GRDB's documented region tracking; not re-derived here).
- So writes to `sync_state` (the cursor `SyncEngine.swift:1077-1080`, the ledger scan point
  `PurgeJanitor.swift:875-877`, the dedupe markers), `sync_row_seq` (`SyncEngine.swift:1096-1100`),
  `sync_pull_stage` (`SyncEngine.swift:676-680`) and `_sync_applying` (`AppDatabase.swift:314-345`) never wake it.
  Only a change in the outbox's ROW COUNT does.
- GRDB COALESCES changes that land while a fetch is in flight into ONE following fetch
  (`.build/checkouts/GRDB.swift/GRDB/ValueObservation/Observers/ValueConcurrentObserver.swift:107-118`: "Waiting for
  a fetched value, and for a subsequent fetch after that, because a change has been detected as we were fetching").
  **N → 0 → N therefore may be seen as 0 then N (a trigger) or as N then N (dropped as a duplicate) depending on
  timing.** Either way it can cost at most one settle trigger; it can never cost more than the number of distinct
  emitted values.
- **The guard is `pending > 0`, not "the count grew"** (`SyncSession.swift:235`). Any emitted count above zero
  restarts the 3 s settle — a count that DROPS to a non-zero value included. While the outbox normally drains to 0,
  a round's own push (N → 0) emits 0 and is ignored. That is the property that keeps a round from scheduling its
  successor.

### 3b. Every local write a round makes, and whether it moves the outbox count

| Step | Write | Outside apply mode? | Moves the outbox count? | Can start a successor? | Mark |
|---|---|---|---|---|---|
| `runOneRound` status/count | none (reads `outboxCount`, `SyncScheduler.swift:329`, `:360-362`) | — | no | no | TRACED |
| `reconcileLedger` (pre-round, and again inside `sweep`) | only when the ledger page has entries above the scan point: `PurgeFamily.deleteLocal` + the scan point (`PurgeJanitor.swift:322-339`); `deleteLocal` deletes the family's outbox rows (`PurgeFamily.swift:464-471`) | yes (plain `database.write`) | only DOWN, and only for a family another device purged | only if a residue stays above 0 (3c) | TRACED |
| pull, empty window | nothing, unless a dedupe/fold marker is set (`SyncEngine.swift:721-741`) — then the post-apply repairs run in apply mode and enqueue explicitly only what they change | no | only if a repair fires | yes, one, if it fires — T3 owns whether a marker can stay set | TRACED (road) |
| pull, non-empty window | stage rows (`:676-680`, `sync_pull_stage`), then ONE apply transaction (`:757-894`) in apply mode (`AppDatabase.swift:314-330`): clean rows written verbatim; dirty rows merged (a merged row equal to the server's clears its entry, SyncSpec §5); repairs enqueue explicitly (`SyncEngine.swift:1119-1126`, used in `Repairs.swift`, `BookWingMend.swift`, `SampleLibraryDedupe.swift`, `SeededFurnitureDedupe.swift`, `Merge.swift`) | no | only when a merge or repair changes something | yes, one, per batch whose repairs fire | TRACED (road) / INFERRED (that no repair fires on a quiet window) |
| push, accept | `sync_version` + seq in apply mode, entry cleared only if unchanged since the snapshot (`SyncEngine.swift:285`, `:318-321`, `:966-980`) | no | DOWN (to 0 normally) | no while the drain reaches 0 | TRACED |
| push, reject | merge in apply mode, re-enqueue explicitly (`:322-385`) | no | normally unchanged (the row stays queued) | no | TRACED |
| push, deferred straggler | "left enqueued and untouched" (`:340-344`, `:370-373`, `:380-385`) — re-sent every round | — | no | no (but a permanent residue, 3c) | TRACED |
| push, `purged` refusal | family removal + explicit enqueue of survivors + entry cleared (`:298-317`) | no | DOWN, maybe up by survivors | only with a residue, or survivors | TRACED |
| `sweep` step 4, `.deferred` (all 1,391 roots in her store, E-4) | nothing | — | no | no | TRACED (`PurgeJanitor.swift:206-207`) |
| `sweep` step 4, `.stale` | `UPDATE purge_intent SET deleted_at` (`PurgeJanitor.swift:579-596`) | **yes** — the outbox trigger captures it (the doc says so, `:578`) | UP | **yes, one** | TRACED |
| `sweep` step 4, eligible | `deleteLocal` (+ the mirror purge) | yes | net UP by the survivors it detaches and the intents it completes (`PurgeFamily.swift:350-416`, both captured by the triggers on this plain write); the family's own entries, including those its pointer pre-nulls queued (`:418-454`), are swept in the same transaction (`:464-471`) | yes, one, when a survivor or an intent is left queued | TRACED |
| `sweep` step 5, pruning | `Operations().requestPurge` → `mintPurgeIntents` (`PurgeJanitor.swift:263-274`, `Operations+Purge.swift:49-53`) — new `purge_intent` rows | **yes** (`purge_intent` is captured, `Migrations.swift:474`) | UP | **yes, one per pass that mints** | TRACED |
| orphan heal | `healPurgeOrphan` writes (`PurgeJanitor.swift:730-`, `:794`) and sets `followUpRequested` directly (`SyncScheduler.swift:298-302`) | yes | — | yes, one, by design (R11) | TRACED |

**Step 5 on her store** (INFERRED from the code, the rate unmeasured): `prunableSavepoints` takes the first 64 live
takes by id that hold more than ten quiet savepoints (`PurgeJanitor.swift:636-653`, `pruningTakesPerPass = 64`
`:41`) and skips every savepoint already named by an intent (`:662-664`). An intent purges only past the horizon,
which has not moved since 2026-10-07 (E-2), so those same 64 takes are re-selected every pass and nearly always
yield nothing new. A mint happens only when one of their savepoints crosses the 90-day line or one of them gains a
new savepoint (`Domain/SavepointPruning.swift:43-56`). So step 5 can occasionally start one extra round; it cannot
start one every round. (Side finding for T1: while the horizon is stuck, pruning never looks past those 64 takes.)

### 3c. Conclusion on self-succession

- **On a quiet library a round cannot start its own successor** (TRACED for every write in 3b; INFERRED only for
  "no repair fires on a quiet window", which T3 is tracing). Its own writes are either apply-mode, or not in
  `sync_outbox`'s region, or move the count down to 0, which the `pending > 0` guard ignores.
- **The exceptions are each one extra round, never a chain**: a stale-intent completion, an eligible purge, a
  pruning mint, a repair or dedupe that fires, an orphan heal, the one-writer belt. Each writes once; the extra round
  pushes it, the count returns to 0, and the extra round writes nothing further. A self-sustaining loop would need a
  write that re-fires on every round AND reaches the mirror on every push — which E-1 bounds: 273 mirror writes in a
  day across all her devices (see PROD FACT WANTED 2 for the test that would close it).
- **A permanently non-empty outbox changes this by exactly one round per drain.** With k rows that never leave (a
  deferred straggler re-sent each round, `SyncEngine.swift:380-385`), a round that pushes her m new rows moves the
  count k+m → k; k > 0 passes the guard; 3 s later `triggerSync` runs again — a follow-up if the round is still in
  its sweep, else a fresh round. That round pushes nothing new (the k rows stay untouched, count k → k, no emission),
  and the chain ends. "Every later outbox touch" therefore costs one extra round per drain, not an endless series. A
  touch that re-dirties a row already queued (`INSERT OR REPLACE`, `Triggers.swift:132-145`) moves no count and costs
  nothing in either case. The idle face would show this residue as "Synced 3:02 PM · k pending"
  (`SyncStatusViews.swift:664-667`, `:726-731`) — a fact only her screen can give (below).
- **Configure is the one place a residue starts a round by itself**: at every chain composition (launch, unlock,
  sign-in) the observation's first value is the current count (R3), so a non-empty outbox schedules a second round
  3 s after R5's, which lands as a follow-up if the first round is still running.

---

## 4. What makes the sidebar row say "Syncing" (question 4)

- **Host:** the sidebar's bottom family, `RootView.statusRows` → `SyncStatusRow(services:)`
  (`App/Variorum/Variorum/RootView.swift:710-726`). It is the Mac's only consumer of the syncing state besides the
  account act's first-round sheet (grep for `isSyncing` over `App/`: `SyncStatusViews.swift:480`,
  `RoadAccountModel.swift:331`).
- **Binding:** `SyncStatusRow.face` reads `sync.status.isSyncing` straight from the observable `SyncSession.status`
  (`SyncStatusViews.swift:471-488`). `SyncRowFace.face` tests it right after the fence and the configured check and
  BEFORE any error (`:151-164`): true ⇒ `.syncing`, rendered as a small `ProgressView` beside the line
  (`:602-605`), and the line is "Syncing…" or, only on a catch-up past its first full window, "Syncing — n of m"
  (`:682-689`; `SyncEngine.swift:683-691`). `.retrying` (the one-writer belt's typed fact, `lastErrorIsRetrying`)
  draws the same spinner (`SyncStatusViews.swift:174-188`, `:606-612`).
- **`SyncSession.status`** is assigned from the scheduler's `statusUpdates()` stream in a main-actor Task
  (`SyncSession.swift:218-227`; the stream `SyncScheduler.swift:368-388`, unbounded buffer by `AsyncStream`'s
  default). The only other thing that loop does is VM-65's timing hook, which is inert on the Mac (`AppTiming`'s
  recorder is never enabled there, `AppTiming.swift:178-185`; `SyncSession.swift:451-452`).
- **Held from where to where:** `isSyncing = true` is the first act of `runOneRound` (`SyncScheduler.swift:217-220`)
  and stays true through the pre-round `reconcileLedger` (`:239-257`), `engine.pull` (`:263-265`), `engine.push`
  (`:266`), the janitor's `sweep` (`:281-287`), the orphan heal (`:298-307`) and the closing outbox count
  (`:329`); it goes false at `:330` and is published at `:333`. (The `deviceLeftBehindReloadRequired` early return
  sets it false too, `:243-251`.) **The whole janitor sweep is inside "Syncing".** `beforeRound` is NOT: it runs
  before `trigger()`, while the status still reads idle (`SyncSession.swift:295-298`).
- **Between back-to-back rounds** (a follow-up): the end publish (`:330-333`) and the next round's start publish
  (`:217-220`) happen with no suspension point between them (`runLoop` `:200-204` awaits only `runOneRound`). Both
  values reach the stream; whether SwiftUI ever draws the idle line for that instant is INFERRED (probably not, or
  for one frame). To her eye, a round and its follow-up are one unbroken "Syncing".
- **No minimum display time, no delay, no animation hold** anywhere in the face (TRACED: `SyncStatusViews.swift`
  read whole — no timer, `asyncAfter`, `sleep` or transaction on the row). The row shows exactly the scheduler's
  flag. So her "90%+ of the time showing the syncing symbol" is the fraction of wall time a round is running.

## 5. The `beforeRound` occasion on the Mac (question 5)

- **What the Mac hands in:** one closure, shared with the phone, composed in `AppServices.init`
  (`AppServices.swift:256-266`): `retryTypedUnlockSyncKeysWhileLocked()` (`:284-293`) then
  `session.flushPendingTypingBeforeRound()` (`AppSession.swift:634-639`).
- **Cost when nothing is owed** (the usual case): one lock-protected memory read (`isPending`,
  `AppBootstrap.swift:1240` → `ProtectionOpenRoad.swift:190`) and one walk over the open notes' coordinators
  (`hasPendingAutosave`, `AppSession.swift:421-423` — bounded by the notes this session holds, not the corpus).
  No store read, no network (TRACED).
- **Cost when owed:** (a) a typed unlock that opened offline left a key load pending — then one off-main
  `currentKeys()` and, if still locked, the vault retry, bounded by the vault read's 10 s (`AppServices.swift:276-293`;
  the bound is its doc's, not re-traced into `ProtectionOpenRoad.retryPendingSyncKeyLoad`, `:1007-`); it writes no
  synced row (INFERRED: keys land in custody/session, not the store's synced tables). (b) Typing pending — the dirty
  coordinators flush (`AppSession.swift:636-638`): ordinary autosave writes of `variant` and `container`.
- **Can it re-trigger?** Only through R2, and only case (b): if the flush moves the outbox count (it was empty, or the
  flushed take was not already queued), the observation emits > 0 and schedules a settle trigger 3 s later. The
  round the occasion was running for starts immediately after it (`SyncSession.swift:296-298`), so that settle
  trigger lands mid-round and becomes ONE follow-up (`SyncScheduler.swift:152-155`), which pushes nothing the first
  round did not. It is the same follow-up the 500 ms autosave would have caused anyway, so the occasion adds no round
  of its own; it can never loop (a second occasion finds nothing dirty). On a click-in, (b) is normally false (§2).
- **Rounds the scheduler starts itself (R10–R12) run no occasion** (`SyncSession.swift:281-284`, TRACED: the loop
  calls `runOneRound` directly).

## 6. Rounds per activation when nothing has changed anywhere (question 6)

Premises: one signed-in, unlocked Mac library; no edit, no remote change; no round in flight when she clicks in;
the outbox at 0; no repair, dedupe, stale intent or pruning mint fires (§3).

- **Smallest: 1 round.** One main window ⇒ one `triggerSync()` (R1) ⇒ `beforeRound` finds nothing ⇒ one round. Its
  pull may bring back this device's own last pushes as echoes, written clean in apply mode (`SyncEngine.swift:835-841`)
  — no outbox write. Its push finds nothing. Its sweep defers every root. The outbox count never changes, so the
  observation never emits, so no settle trigger; no follow-up flag was set; the loop ends (`SyncScheduler.swift:200-210`).
  The row reads "Syncing…" for exactly one round's duration (TRACED).
- **Usual: 1–2 rounds of "Syncing" per click-in, and continuous "Syncing" while she switches in and out faster
  than one round lasts.**
  - Two main windows open ⇒ two `triggerSync()` calls ⇒ **2 rounds** (§1; TRACED mechanism, her window count
    unknown).
  - A round already running when she clicks in (the previous click's, an edit's settle) ⇒ the click costs **the
    rest of that round + 1 full follow-up**, however many windows (all triggers mid-round collapse into one follow-up).
  - A click that navigates away from an edited note ⇒ the leaving savepoint ⇒ R2 3 s later ⇒ +1 (§2.5).
  - A permanent outbox residue ⇒ +1 after any round that pushed something (§3c); none on a truly quiet activation.
  - Typing while in the app: the settle fires 3 s after the FIRST count change and is not restarted by further
    keystrokes into the same rows (`removeDuplicates`), so with rounds longer than 3 s the scheduler runs rounds back
    to back for as long as she types — each round's push empties the outbox, her next autosave refills it (0 → n,
    a new emission), and that lands as the next follow-up (TRACED mechanism).
- **After an unlock or a launch:** R5's round, plus R3's second round if the outbox held anything at configure
  (§1, §3c) — usually 1, 2 with a residue.

**Fraction of time "Syncing"** (INFERRED arithmetic, no timing taken): with round duration T and her activations
every D seconds, the row is busy about min(1, w·T/D) of the time for w main windows, and 100% once D < T (every
click lands mid-round and queues a follow-up, so the loop never drains while she keeps switching). T is T1/T3/M1's
number. A phone round on 2026-11-24 had a median of 43.6 s with nothing to send (the brief); if the Mac's T is
of that order, ordinary app-switching every half-minute or so keeps the row on "Syncing" continuously, and it
settles one round after she stops switching — her "it does eventually settle onto synced".

---

## 7. Her sentence, road by road

> "whenever I click onto it, it immediately starts saying "syncing" again, then when I click away it keeps saying
> syncing. and it shows that it's syncing for literal ages … it does eventually settle onto synced but i'm not even
> updating Variorum elsewhere"

| Her words | The code road | Mark |
|---|---|---|
| "whenever I click onto it, it immediately starts saying syncing again" | **R1**: `didBecomeActiveNotification` → `services?.sync.triggerSync()` (`VariorumApp.swift:375-382`) → an empty `beforeRound` (`AppServices.swift:263-266`) → `SyncScheduler.trigger()` (`SyncScheduler.swift:150-158`) → `runOneRound` publishes `isSyncing = true` before any network call (`:217-220`) → the row's spinner and "Syncing…" (`SyncStatusViews.swift:157-164`, `:602-605`). Once per main window (§1). | TRACED |
| "then when I click away it keeps saying syncing" | **No road starts or stops on a click away** (§2). The round R1 started is still running: the whole of `reconcileLedger` → pull → push → the janitor's sweep → the heal sits inside `isSyncing` (`SyncScheduler.swift:217-333`), plus any one follow-up queued behind it (a second main window's R1, an edit's R2 settle, a click-in that landed mid-round). | TRACED |
| "it shows that it's syncing for literal ages" | The round's own duration — T1/T3/M1's measurement; the face adds nothing (§4). Follow-ups extend it with no visible gap between rounds (§4). App Nap may slow a round once her windows are hidden (INFERRED). | TRACED (face) / open (duration) |
| "it does eventually settle onto synced" | The loop drains: no follow-up flagged, nothing periodic, the round's own writes move no outbox count (§3c) — so after the last trigger's round the row goes to "Synced <time>" (`SyncStatusViews.swift:700-702`) and stays there until her next click-in, edit or network return. | TRACED |
| "i'm not even updating Variorum elsewhere" | Consistent: no Mac round is started by a remote change (there is no push channel, timer or poll, §1). Her rounds are her own activations' and edits', and their length is fixed per-round cost, not data. | TRACED |

**Ruled out** (each TRACED unless marked): a resign-active, window-resign-key or hide handler that writes or syncs
(§2); a leaving savepoint or editor finalize on an app switch (the sticky key window, §2); the quick-note pad filing
on deactivation (INFERRED for the AppKit default, §2); a timer, poll or periodic sync (§1); the Settings window,
note-only windows, the quick-note pad or the MCP door posting extra became-active triggers (§1); a face-side minimum
display time or delay (§4); `beforeRound` writing or looping on a click-in (§5); a round scheduling its own
successor on a quiet library (§3c — INFERRED only for "no repair or dedupe fires on a quiet window", which is T3's).

**Not ruled out, and not mine to settle:** a post-apply repair, dedupe or fold whose marker stays set and enqueues
on every pull (T3's question 2) — it would cost one extra round per round and a mirror write per round; E-1's 273
writes a day across her devices bounds it but does not exclude it (PROD FACT WANTED 2).

## 8. PROD FACT WANTED

1. **How often her Mac actually runs a round.** If the project's API/Postgres logs retain RPC calls: the count per
   hour, over the last day, of her account's `sync_horizon` calls (exactly one per clean round with the janitor,
   `PurgeJanitor.swift:155-158`) and `sync_purge_ledger` calls (two per clean round — pre-round
   `SyncScheduler.swift:241` and again inside the sweep `PurgeJanitor.swift:145`), split by device without naming
   any. That is the round rate directly, and set beside her activity it says whether rounds follow activations
   (this trace) or run on their own (which this trace finds no road for).
2. **Whether any row is rewritten round after round.** For her account's mirror: rows whose last write is within
   the last 24 h, grouped by table — the row count and the maximum `sync_version` per table, and the number of rows
   with `sync_version` above, say, 50. A repair or dedupe ping-pong shows as a handful of rows with very high,
   freshly bumped versions; ordinary editing shows as many rows with small ones.
3. **A cheap idle check:** the Mac device's `device_cursor.seen_at` read twice, ten minutes apart, while she is in
   another app and touching nothing. It moves only when a round's first pull window is served
   (`SyncEngine.swift:652-665`); if it moves with no activation, something starts rounds that this trace did not find.

## 9. Facts only her screen can give (not production)

- How many MAIN windows (File ▸ New Window) she keeps open — each adds a round per click-in (§1).
- Whether the idle row reads "Synced 3:02 PM · N pending" or "Sync incomplete — …" — a standing outbox residue
  or a stalled pull (§3c).
- Whether coming back after a while meets the lock face first (Castle's idle minutes, `ProtectionController.swift:131-138`)
  — then that click's round is R5's (services rebuilt; plus R3 with a residue), not R1's.

## 10. What I could not determine

- **The round's duration on the Mac.** Nothing on the Mac measures it: VM-65's timing hook is compiled in but its
  recorder is never enabled there (`AppTiming.swift:178-185`), and the round logs nothing on success. T1/T3/M1 own it.
- Her window count, her switching rhythm, and whether her outbox holds a residue (§9).
- Whether SwiftUI ever paints the idle line in the instant between a round and its follow-up (§4) — it does not
  change the conclusion.
- Whether App Nap throttles a round once every window is hidden (§2) — no opt-out exists; the effect is unmeasured.
- Whether the Touch ID dialog at a Castle unlock bounces activation and lands an R1 trigger just after R5's round
  starts (one extra follow-up) — the ordering against `services` being set is a race I did not trace.
- Side observation, INFERRED and not her symptom: the settle fires on a count CHANGE, so if the push loop's five
  iterations (`SyncEngine.swift:131`, `:243-406`) each meet a re-dirtied row, the round ends with the same count it
  emitted earlier and no new emission; that edit then waits for the next count change or activation. Rare (it needs
  an autosave landing inside each of five server awaits), recorded for completeness.

## 11. Fix options in T2's slice (no fix written; trade-offs only)

| Option | What | Where | Trade-off |
|---|---|---|---|
| A | One became-active trigger per activation, not per main window (the delegate's `applicationDidBecomeActive`, or a per-activation token in `SyncSession`) | App side (`VariorumApp.swift`, `VariorumAppDelegate.swift`) — no `Sync/` line | None found; removes the w× multiplier |
| B | Skip or soften R1 when a clean round ended recently (e.g. within a minute), or never queue a follow-up from R1 while a round is running | App side (`SyncSession`) | A remote change that landed after the running round's pull waits for the next trigger — it already waits today when she stays in the app |
| C | Fire the settle only when the count GROWS (`pending > previous`), not on any non-zero value | App side (`SyncSession.swift:235`) | Removes the residue's extra round per drain; a shrinking-but-non-zero outbox already waits for the next trigger by the scheduler's design |
| D | Take the janitor's sweep out of the "Syncing" span (publish idle after push; sweep as housekeeping), or run it on its own slower cadence | `Sources/VariorumCore/Sync/SyncScheduler.swift` — a `Sync/` change, Fable review | The face then means "exchanging data"; the quit/lock quiesce must still await the sweep (`SyncSession.swift:395-403`); T1 owns the cadence question |
| E | Hold a process activity across a round so App Nap does not stretch it once she leaves | App side | Energy while a round runs; only matters if rounds stay long |

None of A–C or E touches `Sources/VariorumCore/Sync/`; the cause the brief's H1 names (the sweep's per-round cost)
is not something any of them fixes — they shrink how many times that cost is paid and how much of it the row shows.

---

## 12. Follow-up — rounds started by clicking around inside the app

Her report: "just clicking around in the app with only the app open also repeatedly shows syncing as a heads up".
Production now puts a Mac round at 41–55 s, so one started round reads as "Syncing" for most of a minute.

The question was which synced-table writes NAVIGATION ALONE can cause, with no typing. A synced write lands a
`sync_outbox` row through the AFTER INSERT/UPDATE triggers on every synced table (`Sources/VariorumCore/Persistence/Triggers.swift:106-145`,
plus the later tables at `Migrations.swift:177`, `:265-266`, `:308`, `:371`, `:474`, `:613-614`, `:700`); a count
change then fires R2 3 s later (§1, §3a).

### 12a. The one writer navigation itself drives: the leaving savepoint (TRACED, with a condition that is broad)

**When it fires.** EVERY time a note stops being shown in a window, whether or not she touched it:
- any navigation away in a pane (the Library, a book's list, the sidebar's Open/Starred rows, search, back/forward —
  every door funnels through `WorkspaceModel.select`, and `reportingDepartures` reports the set difference,
  `Workspace/WorkspaceModel.swift:117-127`);
- closing a window (`SavepointOnLeave.swift:100-107`);
- inside a BOOK, moving the caret from one note into another, or leaving the book (`BookViewModel.swift:1340-1351`,
  `BookNoteTrail.swift:62-81`; a note becomes "current" only once her caret is in it);
- a Compare peer swapped out (`CompareBoardView.swift:234`, `:564`);
- an MCP `show_in_app` that navigates her pane (`MCPDoor.swift:1320-1330`) — it moves her off a note like any
  navigation.
All of them call `AppSession.savepointOnLeaving` (`SavepointOnLeave.swift:73-118`), which on the Mac does NOT check
whether the note was edited: it flushes (a no-op when nothing is pending, `AutosaveCoordinator.swift:208-213`) and
then runs `Operations.closeAutoCommit(postID)` unconditionally (`Shared/AppSession.swift:668-695`).

**What it writes.** `closeAutoCommit` (`Sources/VariorumCore/Operations/Operations+Variant.swift:311-320`) is gated
only by the note being live and unsealed and the `savepoint_cadence` setting reading `every_session` — her default,
and the read for an absent row (`Queries/IdleCommit.swift:31-35`, `Models/Enums.swift:264-278`). It then runs
`autoCommitDirtyVariants` over **every live, unlocked take under the note's live placements** (`:445-468`), archived
takes included (the query filters `deleted_at` and `locked`, not `status`). A take is dirty by `isDirty`
(`:767-777`):
- **its working text differs from its latest savepoint of ANY kind** (manual or auto, latest by
  `created_at DESC, id DESC`), or
- **it has NO savepoint at all and its text is non-empty.**
Each dirty take gets one new `commit_point` row, `kind = 'auto'` (`insertCommit`, `:755-765`). `commit_point` is
captured (`Triggers.swift:112`), so the outbox grows, R2 fires, and the row is **pushed as a new mirror row**
(a real server write, visible on the mirror as a new `commit_point` with `kind='auto'`).

**Answers to the specific questions:**
- *Is a take with no savepoint at all written one the first time its note is left?* **Yes**, if its text is
  non-empty (`:775`). That covers takes minted with no savepoint by: `newBlock` (crystallization while typing,
  pasting, a quick-entry mint), every structural mint (divide, merge, extract — `Operations+Structural`), import
  (`Operations+DocumentImport.swift`, `Operations+Import.swift` — no `insertCommit` in either), the MCP door's
  `create_note` and `insert_blocks` (`Operations+MCPWrites.swift`, `Operations+MCPInsertBlocks.swift` — no
  `insertCommit`; only `edit_take`'s bracket savepoints, `Operations+MCPNoteEdits.swift`), a sync conflict rescue's
  `'conflict'` take, the seeded books, and every take last changed before the leaving cadence existed (Phase 13j,
  2026-08-19) and not left since. (TRACED for each op's absence of `insertCommit` by grep; INFERRED for the list
  being complete.)
- *Deduped against the last savepoint of any kind?* **Yes** — one query, no `kind` filter (`:768-774`).
- *Does merely OPENING and leaving an untouched note write?* **Yes, whenever any take under it is dirty by the rule
  above.** It writes nothing for a note whose every take already matches its latest savepoint.
- *Is it once per note or every time?* Once per dirty take: the savepoint it writes becomes that take's latest
  savepoint, so the next leaving finds it clean (TRACED). It writes again only after the text changes, here or on
  another device without a savepoint following (an MCP write, an import, a structural act left unsaved). A peer clock
  running ahead could keep a take looking dirty, because the Mac's new savepoint would sort before the peer's later
  `created_at` — INFERRED, needs a skewed clock.
- *How many rows?* One per dirty take in the whole note, not one per note. A long note of never-savepointed blocks
  writes as many `commit_point` rows as it has non-empty takes in one transaction, so one round pushes them all.
- *A second ask in the same leaving* (the last holder's release re-taking it, `AppSession.swift:467-479`) finds the
  takes clean and writes nothing.

**`idleAutoCommit`** is not a navigation writer. Its only caller is `IdleCommitScheduler.sweepNow`, run at services
start and hourly (`IdleCommitScheduler.swift:75-83`, `:93-125`), for notes whose `last_touched_at` crossed
`idle_commit_hours` (2 h by default) since the last sweep (`Queries.idleCommitCandidates`). It uses the same
`isDirty`, so it writes once per dirty take of a note edited about two hours earlier, including notes another
device touched, because `last_touched_at` syncs. It runs at most hourly; it is not on open or on navigation.

### 12b. Door by door (no typing)

| # | Door | Synced write? | Mark |
|---|---|---|---|
| 1 | Open a note (any door) | nothing on open; the editor's mount writes nothing (5) | TRACED |
| 1 | Leave / switch / close a note | **the leaving savepoint (12a): `commit_point` rows for every dirty take — written ONLY when a take differs from its latest savepoint or was never savepointed** | TRACED |
| 2 | Switch mode (Write/Takes/Read/Lenses/Compare/Blocks) | nothing: a mode switch is deliberately not a leaving (`SavepointOnLeave.swift:55-56`); per-note mode memory is UserDefaults (`PostDetailView.swift:141`, `NoteMemoryDefaults.store`); the Takes board's columns are UserDefaults (`TakesViewModel.swift:1506-1509`) | TRACED |
| 2 | Lens picks | `lens_choice` only on a PICK in a lens column (`TakesViewModel.swift:1644-1652`), on Save as Lens, adopt and promote — acts, never on viewing | TRACED |
| 2 | `canvas_layout` | Canvas is Debug-only (AppSpec §12; `PostDetailView.swift:208`, `:269`), so Release never writes it | TRACED (gate) |
| 2 | `reference.view_state` | **writes on every PDF page change** in a reference's PDF pane (`ReferencePanel.swift:147-154` → `ReferencesViewModel.swift:174-177` → `Operations+Reference.swift:43-50`, no no-op guard: `updated_at` always moves). The initial `go(to:)` runs before the observer is installed (`ReferencePanel.swift:186-193`), so opening alone is INFERRED not to write. Only when a PDF reference is open and she pages it. | TRACED |
| 3 | Select a book, shelf, wing; the book's mode row | nothing (a book's mount runs no op — every op in `Features/BookView/`, `Features/Shelf/` and `Features/Library/` is behind a press, mapped function by function); the wing follow is UserDefaults (`WingState.swift:9`, `:42`) | TRACED |
| 3 | The Bookcase order (a–z / last edited), details toggle | UserDefaults (`Features/Shelf/BookcasePrefs.swift:43-51`) | TRACED |
| 3 | The book's order dial (VX-1040) | **`reading.sort_field`/`sort_dir` on a saving pick** (`BookStructureModel.swift:726` → `Operations+Reading.swift:217-236`) — for a gathering or a non-manual book, every pick saves, **with no no-op guard**: re-picking the same order still writes `updated_at` | TRACED |
| 3 | Per-book tags switch (VX-1038) | UserDefaults (`BookCardTags.swift:52-58`, `:95-100`) | TRACED |
| 3 | Library `sort ▾`, the day filter | not traced to their storage line; no op call exists in `Features/Library/` behind them (the function map found only acts) | INFERRED nothing |
| 3 | Star, pin | real writes, `reading.starred` / `reading_post.pinned_at`, explicit acts (`ShelfViewModel.swift` `starBook`; AppSpec §9) | TRACED |
| 4 | Open Settings, change nothing | nothing; the palette seeds commit only on a dirty field losing focus (`PaletteSettingsRow.swift:84-86`, `:246-262`). Caution: every setting setter goes through `upsertSetting`'s UPDATE (`Operations+Appearance.swift:492-503`), which fires the update trigger even for an unchanged value, so re-selecting the CURRENT value in a picker writes, if the picker calls its setter for a same-value pick (not traced per picker) | TRACED / INFERRED |
| 4 | The Trash, Archived, the sidebar's sections | nothing on open (the Trash's sweep is behind its confirm, `RecoveryActs.swift:635`) | TRACED |
| 4 | Arrivals review, opening a waiting row | nothing on open (`BookArrivals.swift` — seat/dismiss/copy/move are presses). The note it opens is then LEFT like any note (12a), and an arrival is often an AI-proposed or tag-ingested note that has never been savepointed | TRACED |
| 5 | Editor mount, caret, selection | nothing: no op is called from a load or mount function in `EditorViewModel`, `EditorSurfaceController`, `CrossBlockCompound` or the brain (each file's op calls mapped to their functions: all are gestures); the open tail crystallizes only typed text (`EditorViewModel.swift:1638-1706`); the caret and current-block memory are local (`Registry/CurrentBlockMemory.swift:19`) | TRACED |
| 6 | Launch / unlock passes | once per services start (each main window's `.task` stops at `guard services == nil`, `VariorumApp.swift:222`): the owner adoption (NULL owners only, `AppServices.swift:584-600`); `LaunchFurniture.seed` (`LaunchFurniture.swift:93-149`) — the sample books, starred gathering, Welcome arrangement and `JournalSegmentationClearing` — each gated by its UserDefaults mark; `ensureWelcomeShelf` adopts and writes nothing when the shelf stands (`Operations+Shelf.swift:159`); the `daily_journal_book` cache is written only by a designation or a Journal mint (`Operations+Appearance.swift:444-465`, `Operations+Container.swift:404-417`). None re-runs on a window opening or on navigation | TRACED (gates) / INFERRED (each seeder a no-op on her settled store) |
| 7 | MCP read calls | nothing synced: the grants, activity and trail tables are local-only and carry no capture trigger (none in the lists above); the pre-act flush is wired for WRITE acts only (`MCPDoor+HerEditor.swift:18-31`, `MCPWriteTools.Job.flushesHerEditorFirst`), and `flushNow` on a clean coordinator returns before any write (`AutosaveCoordinator.swift:208-213`). `show_in_app` that navigates her pane is the exception — through 12a | TRACED |

### 12c. Clicks inside the app that start a round WITHOUT writing a synced row

- **From Variorum's own UI: none** (TRACED). The only became-active hook is `VariorumApp.swift:375-382`. A window
  becoming key (`WindowRegistry.swift:206-242`, which never triggers), a sheet or popover closing, the Settings
  window opening or closing, a new main window, a note-only window or the quick-note pad posts no
  `didBecomeActiveNotification`, because the app is already active, and nothing else is hooked. A second main window
  does not start rounds by itself; it doubles every R1 (§1).
- **`didBecomeActiveNotification` without her switching apps** (INFERRED — OS behaviour, not checkable in this
  repo): it fires whenever another process takes activation and hands it back. Candidates: a system authentication
  or Keychain dialog, if one appears (Touch ID, SecurityAgent); Mission Control, App Exposé or a Spaces swipe (the
  Dock takes activation); the ⌘⇧5 screenshot toolbar; clicking a notification banner. Nothing in Variorum raises a
  system dialog per round: the round's keys come from session memory or the silent item (the earlier phone trace
  §2). Whether her Mac shows any such prompt while she clicks around is unknown.
- **R4** (the network path dropping and returning) also needs no write; it is rare and needs a real
  unsatisfied → satisfied flap (§1).

### 12d. Best-supported explanation of "just clicking around in the app … repeatedly shows syncing"

Browsing writes. Each time she leaves a note — the next Library row, an Open or Starred row, a search hit, a book's
next note, Arrivals — `closeAutoCommit` savepoints every take of that note that has never been savepointed, or whose
text moved past its last savepoint without one. That is one or more new `commit_point` rows. Three seconds later R2
starts a 41–55 s round, and every further fresh note she leaves during that round queues the one follow-up
(`SyncScheduler.swift:152-155`). The row therefore stays on "Syncing" while she browses and for one round after.
Notes she has already left once since their last change write nothing, so the effect is strongest on notes she has
not opened and left on this Mac since they last changed, and on notes she has never opened here: imported,
seeded, AI-written, or last edited before the leaving cadence shipped. The mirror would show it as bursts of
`kind='auto'` `commit_point` rows, many of them the FIRST savepoint of their take. That fits E-1's 39 writes in an
hour of her use; that it explains them is INFERRED, and PROD FACT 4 below would settle it.

### 12e. PROD FACT WANTED (additions)

4. For her account's mirror, `commit_point` rows with `kind = 'auto'` created in the last 24 h, bucketed by minute
   (the plain `created_at`), and the share that are the FIRST `commit_point` of their `variant_id`. Bursts of
   first savepoints at the minutes she was browsing confirm 12d; their absence rules it out.
5. The count of live `variant` rows on the mirror with no `commit_point` at all — the takes still waiting to write a
   savepoint the first time their note is left on any device. Metadata only (ids and the join); whether the
   ciphertext distinguishes an empty `working_text` is not known here, so this is an upper bound.

