import Dependencies
import Foundation

/// Phase 8, amendment A3 — the engine-lifecycle layer.
///
/// The app's triggers (foreground, post-write debounce, background
/// transition) can fire concurrently; engine rounds must serialize. This
/// actor makes the guarantee explicit rather than relying on accidental
/// timing:
///
///  - **one round at a time** — a round is pull → push, pinned in that
///    order (reconcile before draining: the order that materializes
///    conflicts before acks can hide them);
///  - **coalescing** — any number of triggers arriving mid-round collapse
///    into AT MOST ONE follow-up round;
///  - **offline is free** — any error (network down, an iOS
///    file-protection window after device lock) skips the round, keeps the
///    outbox intact, surfaces a status message, and waits for the next
///    trigger. An error is never corruption and never touches state.
///
/// Rounds run in a `Task` inheriting the trigger's task-local dependency
/// context — in the app that is the installed live `\.database`; tests bind
/// their own world around `trigger()`.
public actor SyncScheduler {
    /// The one-row functional sync status surface (SyncSpec §10's "sync
    /// status indicator" scope, nothing more).
    public struct Status: Equatable, Sendable {
        public var isSyncing = false
        /// Wall-clock stamp of the last round that completed without error
        /// (display data only — never sync ordering, SyncSpec §9).
        public var lastSuccessAt: Date?
        /// The last round's failure, verbatim; nil after a clean round.
        public var lastError: String?
        /// True when `lastError` is an offline/unreachable-network class
        /// (Phase 11, Step A0 — the KnownIssues row re-owned from 10):
        /// offline is FREE by design (this scheduler's own posture — outbox
        /// kept, next trigger retries), so the status surface presents it
        /// as waiting/pending, never as a failure. Presentation-only
        /// classification; round behavior is untouched.
        public var lastErrorIsOffline = false
        /// Outbox rows still owed to the server after the last round.
        public var pendingPushCount = 0
        /// RUN B B2 row 12 (17d P31): the pull's straggler-stall signal,
        /// read from the round's own report — the
        /// `BridgeScheduler.status.stalled` precedent, applied here at
        /// last. A stalled pull RETURNS NORMALLY (`PullReport.stalled`,
        /// cursor held at the stall point), so without a production
        /// reader a permanently jammed cursor presented as a clean,
        /// successful round forever — the system saying "fine" under a
        /// one-way divergence, which in a sync engine is worse than the
        /// fault. True when the last completed round's pull truncated at
        /// a row whose referents have not arrived; a transient straggler
        /// self-heals and the next clean round flips it back.
        public var pullStalled = false
        /// The push half's twin (`PushReport.deferred`): rows left
        /// enqueued because their referents never arrived — they stay in
        /// `pendingPushCount`, and this names the CAUSE.
        public var pushDeferredCount = 0
        /// Rounds finished (clean or failed) — test observability.
        public var roundsCompleted = 0
        /// VX-496 (D-496): the running round's catch-up progress — nil on an
        /// ordinary round (the engine publishes only once a round has needed a
        /// second window), cleared when the round ends.
        public var progress: SyncProgress?
        /// VX-505 (D-505): `lastError` is the one-writer belt's refusal AND a
        /// healing follow-up round is about to run — a TYPED fact for the row's
        /// face (never string-matching the engine's sentence). False on every
        /// other error, and on a belt refusal nothing follows (a refused
        /// follow-up waits for the next trigger like any failed round).
        public var lastErrorIsRetrying = false
        public init() {}
    }

    /// The offline/unreachable classification (Phase 11, Step A0) — a pure
    /// function from a round's error to "is this the designed-for offline
    /// state?". True exactly for URLError's network-down/unreachable codes
    /// (directly or anywhere in the NSError underlying chain, so a wrapped
    /// transport/auth-refresh failure classifies too). Everything else —
    /// HTTP refusals, CAS/schema errors, signed-out — keeps the error face.
    public static func isOfflineError(_ error: any Error) -> Bool {
        // URLError bridges to NSURLErrorDomain, so the NSError walk covers
        // both the typed and the bridged form.
        let offlineCodes: Set<Int> = [
            URLError.notConnectedToInternet.rawValue,
            URLError.networkConnectionLost.rawValue,
            URLError.cannotConnectToHost.rawValue,
            URLError.cannotFindHost.rawValue,
            URLError.dnsLookupFailed.rawValue,
            URLError.timedOut.rawValue,
            URLError.dataNotAllowed.rawValue,
            URLError.internationalRoamingOff.rawValue,
        ]
        var current: NSError? = error as NSError
        var depth = 0
        while let nsError = current, depth < 8 {
            if nsError.domain == NSURLErrorDomain, offlineCodes.contains(nsError.code) {
                return true
            }
            current = nsError.userInfo[NSUnderlyingErrorKey] as? NSError
            depth += 1
        }
        return false
    }

    /// **B1 (VX-1110) — WHEN A CLEAN ROUND IS FOLLOWED BY A SWEEP** (PROVISIONAL P-1110-1; the record is
    /// `notes/plans/vx-1110/batch-b.md`). The memo's janitor "trails behind, invisibly … She never waits on it, and
    /// never sees it" (`notes/plans/phase-13j-purge-memo.md` §2, §4b); a sweep after every clean round, inside the
    /// span the sidebar shows as "Syncing", was neither. A clean round is followed by a sweep when ANY of:
    ///  1. this chain has not swept yet (a chain is built per open, unlock and sign-in — the first clean round after
    ///     the library opens sweeps);
    ///  2. an hour has passed since its last sweep by the `date` dependency (a clock that reads EARLIER than the last
    ///     sweep counts as the hour passed);
    ///  3. the live purge intents' mark (`PurgeJanitor.IntentMark`) differs from the one read for the last sweep —
    ///     her Delete forever here, or an intent arriving from another device (a miss costs at most the hour);
    ///  4. the last sweep stopped at A3's bound with roots left.
    /// There is no timer and no round started to sweep or to drain: the rule is read only at the end of a clean
    /// round that ran for its own reasons.
    struct SweepCadence: Equatable, Sendable {
        static let interval: TimeInterval = 60 * 60

        /// nil until this chain's first sweep returned.
        var lastSweepAt: Date?
        /// The mark read for the decision that started the last sweep — read BEFORE it, so a change made while it
        /// ran (or by it) makes the next clean round sweep once more; equal marks cannot chain.
        var intentsAtLastSweep: PurgeJanitor.IntentMark?
        var lastSweepLeftRoots = false

        func isDue(now: Date, intents: PurgeJanitor.IntentMark?) -> Bool {
            guard let last = lastSweepAt else { return true }
            if now < last || now.timeIntervalSince(last) >= Self.interval { return true }
            if intents == nil || intents != intentsAtLastSweep { return true }
            return lastSweepLeftRoots
        }
    }

    @Dependency(\.database) private var database
    @Dependency(\.date) private var date

    private let engine: SyncEngine
    /// Phase 13j: the purge janitor "rides the existing sync scheduler"
    /// (the memo's §4b) — nil where the composition's transport has no
    /// purge surface (test wrappers; the session wires one exactly when
    /// its transport conforms). B1 (VX-1110): a sweep follows a CLEAN
    /// round when the cadence (`SweepCadence`) says it is due, AFTER the
    /// round is over and published — still inside this serialized loop,
    /// so no round overlaps it, `awaitIdle()` waits for it and `retire()`
    /// cancels it at a family boundary. A sweep failure never fails the
    /// round: the round's data work already landed, and the janitor's
    /// designed no-op conditions (no horizon) return quietly rather than
    /// throwing. Genuine sweep faults surface on the status row without
    /// erasing the round's success stamp.
    private let janitor: PurgeJanitor?
    /// B1: this chain's sweep cadence state (per scheduler — a fresh chain sweeps at its first clean round).
    private var sweepCadence = SweepCadence()
    private var running = false
    private var followUpRequested = false
    /// VX-494 (D3): the running loop, so `retire()` can cancel its round.
    private var loopTask: Task<Void, Never>?
    /// Set once by `retire()`; a retired scheduler never starts a round.
    private var retired = false
    /// VX-494 ladder R2, R2-6: the next round was requested by the one-writer
    /// belt's refusal. A refusal in THAT round requests no other — the belt's
    /// follow-up runs once, never a loop; a second refusal waits for the
    /// next trigger like any failed round.
    private var nextRoundIsBeltFollowUp = false
    /// VX-496: which round a progress publish belongs to — a publish that lands
    /// after its round ended (the engine's closure hops onto the actor in a
    /// Task of its own) is dropped, never resurrected onto an idle status.
    private var roundGeneration = 0
    private var idleWaiters: [CheckedContinuation<Void, Never>] = []
    private var statusContinuations: [Int: AsyncStream<Status>.Continuation] = [:]
    private var nextContinuationKey = 0

    public private(set) var status = Status()

    public init(engine: SyncEngine, janitor: PurgeJanitor? = nil) {
        self.engine = engine
        self.janitor = janitor
    }

    // MARK: - Triggering

    /// Requests a sync round. Serialized and coalescing: if a round is
    /// already running, at most one follow-up round is scheduled no matter
    /// how many triggers arrive. A retired scheduler refuses.
    public func trigger() {
        guard !retired else { return }
        guard !running else {
            followUpRequested = true
            return
        }
        running = true
        loopTask = Task { await self.runLoop() }
    }

    /// Retires this scheduler permanently: no NEW round can ever start,
    /// and the current one, if any, is CANCELLED (below — VX-494 D3: its
    /// download stops, a save already running finishes); `awaitIdle`
    /// observes it end.
    /// The session layer retires a chain BEFORE draining and replacing it —
    /// a trigger Task that captured the old scheduler before the swap must
    /// not be able to revive the retired chain after the drain (Phase 8
    /// review round 2; the follow-up flag is cleared for the same reason).
    ///
    /// VX-494 (D3): retiring also CANCELS the round in flight. Before, it ran
    /// on in the background — after a lock it kept downloading the whole feed
    /// until its save failed on the closed library (her first crossing round
    /// did exactly that, ~50 s past the lock). The engine stops between pull
    /// windows; a cancelled network call throws like a dropped connection,
    /// the offline class every round half already survives (outbox intact,
    /// cursor unmoved, the windows it COMPLETED staged — the one in flight is
    /// dropped and fetched again by the next round).
    ///
    /// The cancel never reaches the SAVE (ladder R3, R3-1): the pull's one
    /// apply transaction runs shielded from it
    /// (`SyncEngine.applyingRemoteShieldedFromCancellation`), so a retire that
    /// lands during the save lets it commit — and a lock that follows waits
    /// for it on the writer, exactly as before D3. Cancelled, the save would
    /// roll back and the next round would redo the whole of it.
    public func retire() {
        retired = true
        followUpRequested = false
        nextRoundIsBeltFollowUp = false
        loopTask?.cancel()
    }

    /// Suspends until no round is running and no follow-up is pending —
    /// teardown flushes and deterministic tests.
    public func awaitIdle() async {
        guard running else { return }
        await withCheckedContinuation { idleWaiters.append($0) }
    }

    // MARK: - The serialized loop

    private func runLoop() async {
        repeat {
            followUpRequested = false
            await runOneRound()
        } while followUpRequested
        running = false
        loopTask = nil
        let waiters = idleWaiters
        idleWaiters.removeAll()
        for waiter in waiters { waiter.resume() }
    }

    private func runOneRound() async {
        let isBeltFollowUp = nextRoundIsBeltFollowUp
        nextRoundIsBeltFollowUp = false
        roundGeneration += 1
        let generation = roundGeneration
        status.isSyncing = true
        status.progress = nil
        status.lastErrorIsRetrying = false
        publishStatus()
        // 13j ladder B (B2): the LEDGER RECONCILIATION runs BEFORE the
        // round's drain — a returner's outbox is screened against other
        // devices' purges before anything pushes, so a never-pushed CHILD
        // of a meanwhile-purged family (the one id no ledger can name) is
        // swept with its family instead of landing as a permanent mirror
        // orphan under a missing parent — the poison-row jam every peer's
        // pull would then stall on forever. The round's own pull→push
        // order (A3) is untouched: this is a purge-bookkeeping read+local
        // drop, never engine work. And it cannot starve the round's pull
        // of anything (round-1 residuals, Obs 2): the changefeed is
        // STATE-BASED (SyncSpec §2 — each row appears once, in its
        // current state), so nothing the pre-pass drops locally was a
        // feed event the pull needed; a dangling survivor it exposes is
        // the §5 self-healing straggler class, already designed-for. The SAY-SO floor gate (round 10) now
        // refuses the WHOLE round — outbox intact, cursor unmoved, the
        // §12 grammar — instead of speaking only after one drain already
        // ran; any other pre-pass fault (offline, keys) is left for the
        // round's own error posture, which sees the same transport.
        // B1 (VX-1110): whether the pre-pass ran to its end this round — the
        // sweep that may follow then skips its own reconciliation.
        var ledgerReconciled = false
        // B1 (VX-1110): set on a clean round whose cadence says a sweep is
        // due — the sweep then runs AFTER the round is over and published.
        var sweepDue: (now: Date, intents: PurgeJanitor.IntentMark?, context: SyncRoundContext)?
        do {
            // VX-1110 B2: THE ROUND CONTEXT — the keys read first (no network
            // before them), ONE schema check, ONE challenge signer, handed to
            // the pre-pass, the pull, the push and the sweep. Its refusal is
            // the round's, through the catch below: the same error and face
            // the round's first failing half gave before (keys unavailable,
            // a lockstep mismatch, offline), outbox intact, cursor unmoved.
            let context = try await engine.makeRoundContext()
            if let janitor {
                do {
                    _ = try await janitor.reconcileLedger(context: context)
                    ledgerReconciled = true
                } catch let error as SyncError {
                    if case .deviceLeftBehindReloadRequired = error {
                        status.lastError = String(describing: error)
                        status.lastErrorIsOffline = false
                        status.pendingPushCount =
                            (try? await outboxCount()) ?? status.pendingPushCount
                        status.isSyncing = false
                        status.roundsCompleted += 1
                        publishStatus()
                        return
                    }
                    // Anything else: the round's own attempt decides.
                } catch {
                    // Transport/keys faults: the round's own attempt decides.
                }
                // B1 (VX-1110): A CANCELLED PRE-PASS ENDS THE ROUND. A
                // reconciliation cancelled between its seq groups throws (A3),
                // and one cancelled after its last group returns; either way the
                // outbox may be only partly screened, so nothing pulls and
                // nothing pushes — a failed round, outbox intact, cursor
                // unmoved. Only `retire()` cancels this task (a lock, a chain
                // replacement, quit).
                if Task.isCancelled {
                    status.lastError = String(describing: CancellationError())
                    status.lastErrorIsOffline = false
                    status.pendingPushCount = (try? await outboxCount()) ?? status.pendingPushCount
                    status.isSyncing = false
                    status.progress = nil
                    status.roundsCompleted += 1
                    publishStatus()
                    return
                }
            }
            // Pinned: pull → push (A3).
            // VX-496 (D-496): the engine reports a long catch-up's progress;
            // the closure hops onto this actor and is dropped once this round
            // has ended (the generation).
            let pullReport = try await engine.pull(progress: { [weak self] progress in
                Task { await self?.publish(progress: progress, generation: generation) }
            }, context: context)
            let pushReport = try await engine.push(context: context)
            status.lastError = nil
            status.lastErrorIsOffline = false
            // B1 (VX-1110): the round's one clock read stamps the success AND
            // answers the sweep cadence's hour — no second read per round.
            let now = date.now
            status.lastSuccessAt = now
            // Row 12 (17d P31): the reports' honesty signals reach the
            // status surface — assigned on the success branch only (the
            // BridgeScheduler precedent: a thrown round learned nothing
            // about them, so the previous values stand).
            status.pullStalled = pullReport.stalled
            status.pushDeferredCount = pushReport.deferred
            if let janitor {
                // RUN B B2 row 9 (17d P8): a stalled pull hands its
                // identity to the janitor's ledger-verified orphan heal —
                // the ONLY consumer of the stall detail. A heal triggers
                // one follow-up round (the feed no longer carries the
                // orphan, so the cursor proceeds and `pullStalled` flips
                // back honestly); a refusal leaves the stall standing
                // under row 12's flag (the transient class self-heals; a
                // live stalled row is safe-by-refusal). A heal fault
                // surfaces like a sweep fault, never un-succeeding the
                // round.
                if pullReport.stalled, let stall = pullReport.stall {
                    do {
                        if try await janitor.healPurgeOrphan(stall) {
                            followUpRequested = true
                        }
                    } catch {
                        status.lastError = String(describing: error)
                        status.lastErrorIsOffline = Self.isOfflineError(error)
                    }
                }
                // B1 (VX-1110): the cadence, read at the round's end — one
                // local read of the live intents' mark. A read that fails
                // answers nil, which reads as changed: the safe direction.
                let intents = try? await database.read { try PurgeJanitor.liveIntentMark($0) }
                if sweepCadence.isDue(now: now, intents: intents) {
                    sweepDue = (now, intents, context)
                }
            }
        } catch {
            // Offline / protected-data / server hiccup: the round is
            // skipped, the outbox keeps everything, the next trigger
            // retries. Never a reason to touch state.
            status.lastError = String(describing: error)
            status.lastErrorIsOffline = Self.isOfflineError(error)
            // VX-494 ladder R2, R2-6: the one-writer belt's refusal is
            // self-healing by design — the next round re-plans from the
            // committed cursor — so it runs at once rather than leaving the
            // belt's words on the sync row until something else triggers.
            // Once: a follow-up the belt refuses again waits like any other
            // failed round. A retired scheduler never starts a round.
            if PullStage.isOneWriterRefusal(error), !retired, !isBeltFollowUp {
                followUpRequested = true
                nextRoundIsBeltFollowUp = true
                // VX-505 (D-505): the row may say "retrying" exactly while a
                // follow-up is about to run — the typed fact behind the face.
                status.lastErrorIsRetrying = true
            }
        }
        status.pendingPushCount = (try? await outboxCount()) ?? status.pendingPushCount
        status.isSyncing = false
        status.progress = nil
        status.roundsCompleted += 1
        publishStatus()

        // B1 (VX-1110): THE SWEEP, OUT OF THE SPAN. The round above is over
        // and says so; the janitor runs now, still inside this serialized
        // loop — no round overlaps it, `awaitIdle()` waits for it, `retire()`
        // cancels it at a family boundary (VX-657), and a trigger that
        // arrives meanwhile is the one follow-up round, run when it returns.
        // It runs after the drain saved everything typed (her round-10
        // order). A fault reaches the status row without un-succeeding the
        // round, and leaves the cadence as it was, so the next clean round
        // tries again; the pending count is re-read (the sweep can complete
        // intents, detach survivors, mint pruning intents).
        if let janitor, let due = sweepDue {
            do {
                let report = try await janitor.sweep(
                    ledgerReconciled: ledgerReconciled, context: due.context)
                sweepCadence = SweepCadence(
                    lastSweepAt: due.now, intentsAtLastSweep: due.intents,
                    lastSweepLeftRoots: report.rootsLeftForNextSweep > 0)
            } catch {
                status.lastError = String(describing: error)
                status.lastErrorIsOffline = Self.isOfflineError(error)
            }
            status.pendingPushCount = (try? await outboxCount()) ?? status.pendingPushCount
            publishStatus()
        }
    }

    /// VX-496: a progress publish from the engine — applied only while its
    /// round is the running one, and only when it ADVANCES what the row shows
    /// (the hops onto this actor are unordered Tasks: an earlier window's
    /// publish may land after a later one's; the saving phase never steps
    /// back to downloading).
    private func publish(progress: SyncProgress, generation: Int) {
        guard generation == roundGeneration, status.isSyncing else { return }
        if let current = status.progress, !Self.advances(from: current, to: progress) { return }
        status.progress = progress
        publishStatus()
    }

    /// Whether `next` is a later reading than `current`: a later phase, or the
    /// same phase with at least as many rows done.
    static func advances(from current: SyncProgress, to next: SyncProgress) -> Bool {
        switch (current.phase, next.phase) {
        case (.downloading, .saving): return true
        case (.saving, .downloading): return false
        default: return next.done >= current.done
        }
    }

    /// pre-13x 2b: the engine's own primitive (hoisted — the rotation runner
    /// gates on the same count).
    private func outboxCount() async throws -> Int {
        try await engine.outboxCount()
    }

    // MARK: - Status observation

    /// A live status feed for the status row; yields the current value
    /// immediately, then every change.
    public func statusUpdates() -> AsyncStream<Status> {
        let key = nextContinuationKey
        nextContinuationKey += 1
        return AsyncStream { continuation in
            statusContinuations[key] = continuation
            continuation.yield(status)
            continuation.onTermination = { [weak self] _ in
                Task { await self?.removeStatusContinuation(key) }
            }
        }
    }

    private func removeStatusContinuation(_ key: Int) {
        statusContinuations[key] = nil
    }

    private func publishStatus() {
        for continuation in statusContinuations.values {
            continuation.yield(status)
        }
    }
}
