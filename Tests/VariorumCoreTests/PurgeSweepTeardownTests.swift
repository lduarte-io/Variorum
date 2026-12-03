//
//  PurgeSweepTeardownTests.swift
//  VariorumCoreTests
//
//  VX-855: the purge sweep's in-flight pool READ against the store's
//  in-process teardown.
//
//  The ticket's one .ips: a test host crashed at teardown on
//  `GRDB.DatabasePool.reader.1` inside `PurgeJanitor.collectRoots ←
//  LocalPurge.sweep(afterFamily:) ← AppDatabase.read`, deep in the SQLCipher
//  codec's page decrypt. The suspected class: the sweep's reader still in use
//  while the pool (or its key) is torn down under it.
//
//  THIS SUITE IS THE CONFIRM for the in-process half of that class: it holds
//  the sweep's `collectRoots` read MID-STEP — a progress handler on the pool's
//  one reader connection parks the reader's thread inside `sqlite3_step`, the
//  .ips's own frame — and then tears the store down through the lock road's
//  OWN call (`StoreBinding.lock()`: the binding swapped to locked, the pool
//  closed, the key dropped). Deterministic: the read is provably in flight
//  (the handler said so) before the teardown starts, and released only after.
//
//  What it pins: a close cannot run under an in-flight read — GRDB's
//  `DatabasePool.close()` runs inside the reader pool's barrier, which waits
//  for every reader to be released — so the held read finishes on a live
//  connection, the lock returns only after it, the sweep's next access meets
//  the typed `StoreLockedError`, and nothing of the family is half-done. (The
//  .ips's actual teardown is PROCESS EXIT, which a pin cannot drive
//  in-process; `notes/plans/fixes/vx-849-typed-over-rescue.md` traces it and
//  its two faces.)
//
//  That same barrier is the suite's own hazard: a teardown that locks the
//  store while the read is still parked never returns. So the world's
//  teardown lets the read go before it locks, on every exit, and the sweep
//  rides the observation lane so its park never waits in the run's queue —
//  the two pins at the bottom say why.
//

import Dependencies
import Foundation
import GRDB
import SQLCipher
import Testing

@testable import VariorumCore

/// Waits for `semaphore` on a GCD thread — never a cooperative-pool one — for
/// at most `bound`. An EVENT wait: the bound runs on that thread, so the run's
/// queue cannot eat it; only the caller's own resumption afterwards queues,
/// and nothing is measured across that hop.
private func awaitSignal(_ semaphore: DispatchSemaphore, within bound: Duration) async -> Bool {
    let (seconds, attoseconds) = bound.components
    let timeout = DispatchTime.now() + .nanoseconds(Int(seconds * 1_000_000_000 + attoseconds / 1_000_000_000))
    return await withCheckedContinuation { continuation in
        DispatchQueue.global().async {
            continuation.resume(returning: semaphore.wait(timeout: timeout) == .success)
        }
    }
}

/// Parks a reader connection's thread inside `sqlite3_step` — once, when armed —
/// until released. Installed as the connection's progress handler. Its parks
/// (the gate, and the exit pin's late arrival) are semaphores, so a release
/// that lands BEFORE the read reaches them is remembered: that read passes at
/// once and never waits.
private final class ReaderHold: @unchecked Sendable {
    private let lock = NSLock()
    private var armed = false
    private var fired = false
    private var released = false
    private var letGo = false
    private var parkedAt: ContinuousClock.Instant?
    private var lateArrival: DispatchSemaphore?
    private let arrived = DispatchSemaphore(value: 0)
    private let entered = DispatchSemaphore(value: 0)
    private let gate = DispatchSemaphore(value: 0)

    func arm() { lock.withLock { armed = true } }

    /// True once the test has let the held read go on.
    var isReleased: Bool { lock.withLock { released } }

    /// True once the held read has left its park — let go, or released before
    /// it arrived.
    var hasLetGo: Bool { lock.withLock { letGo } }

    /// When the read parked (nil until it does).
    var parkInstant: ContinuousClock.Instant? { lock.withLock { parkedAt } }

    /// The test's release: the flag first, then EVERY park the hold can make —
    /// the late arrival (`arriveLate`) and the gate — so the world's one
    /// teardown lets the read go wherever it stands, parked or still on its
    /// way. Idempotent — the world's teardown calls it on every exit, after a
    /// test's own release.
    func release() {
        let first: Bool = lock.withLock {
            defer { released = true }
            return !released
        }
        guard first else { return }
        letArrive()
        gate.signal()
    }

    /// Waits for the reader to be parked — an event wait under the harness's
    /// one bound (`HeldValues.defaultBound`), off the cooperative pool. The
    /// sweep's own road to the park rides the lane (`World.startSweep`), so
    /// neither side of this wait queues behind the run.
    func awaitEntered(within bound: Duration = HeldValues<Bool>.defaultBound) async -> Bool {
        await awaitSignal(entered, within: bound)
    }

    /// For `everyExitLetsTheHeldReadGoBeforeTheTeardown` only, before the
    /// sweep starts: the read waits at its first step, BEFORE it parks, until
    /// `letArrive()` or the release — so its park lands after the test body
    /// has left.
    func arriveLate() { lock.withLock { lateArrival = DispatchSemaphore(value: 0) } }

    /// Lets a late read (`arriveLate`) go on to its park.
    func letArrive() { lock.withLock { lateArrival }?.signal() }

    /// The late read (`arriveLate`) is in flight — it holds the pool's
    /// reader — and has not parked.
    func awaitArrival() async -> Bool {
        await awaitSignal(arrived, within: HeldValues<Bool>.defaultBound)
    }

    /// The progress handler's body, on the reader's own thread.
    func step() {
        let (parks, late): (Bool, DispatchSemaphore?) = lock.withLock {
            guard armed, !fired else { return (false, nil) }
            fired = true
            return (true, lateArrival)
        }
        guard parks else { return }
        if let late {
            arrived.signal()
            late.wait()
        }
        lock.withLock { parkedAt = .now }
        entered.signal()
        gate.wait()
        lock.withLock { letGo = true }
    }
}

/// The sqlite progress-handler trampoline (no captures — the hold rides the context).
private let readerHoldCallback: @convention(c) (UnsafeMutableRawPointer?) -> Int32 = { context in
    if let context {
        Unmanaged<ReaderHold>.fromOpaque(context).takeUnretainedValue().step()
    }
    return 0
}

@Suite("VX-855 — the purge sweep's in-flight read against the store's teardown", .serialized)
struct PurgeSweepTeardownTests {
    /// One keyed on-disk store (a `DatabasePool`, as production's) holding one
    /// never-synced deleted note with a Delete Now intent — the local road's
    /// eligible family (`QuitPurgeQuiesceTests`' shape, core-side) — wrapped
    /// rebindable as the composition root wraps the app's store, and the
    /// world's one hold on its reader.
    private struct World {
        let dir: URL
        let url: URL
        let key: StoreKey
        let view: AppDatabase
        let binding: StoreBinding
        let postID: String
        let hold = ReaderHold()

        static let now = Date(timeIntervalSince1970: 1_782_864_000)

        static func make() throws -> World {
            let dir = FileManager.default.temporaryDirectory
                .appendingPathComponent("variorum-vx855-\(UUID().uuidString)", isDirectory: true)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let url = dir.appendingPathComponent("variorum.sqlite")
            let key = StoreKey.mint()
            let store = try AppDatabase.onDisk(url: url, key: key)
            let postID: String = try withDependencies {
                $0.database = store
                $0.uuid = .incrementing
                $0.date = .constant(now)
                $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 855))
            } operation: {
                let ops = Operations()
                let post = try ops.createPost(title: "doomed", profile: .generic)
                _ = try ops.newBlock(in: post.id, text: "Going.", at: .end)
                _ = try ops.newBlock(in: post.id, text: "Going too.", at: .end)
                try ops.deleteContainer(post.id)
                _ = try ops.requestPurge([SyncPurgeTarget(table: "container", rowID: post.id)])
                return post.id
            }
            let (view, binding) = store.asRebindable()
            return World(dir: dir, url: url, key: key, view: view, binding: binding, postID: postID)
        }

        /// THE TEARDOWN, every test's one `defer`: the world's hold lets go of
        /// every park it can make FIRST (`ReaderHold.release()`), then the
        /// store is locked. The close waits for every in-flight read (the
        /// reader pool's barrier), so a lock under a read still parked on the
        /// hold would never return — the order lives here, never in a test
        /// body.
        func cleanUp() {
            hold.release()
            binding.lock()
            try? FileManager.default.removeItem(at: dir)
        }

        /// The world's hold installed on the pool's reader, then armed: the
        /// first read creates the pool's one reader connection and leaves the
        /// handler on it, so the sweep's read (the first available reader) is
        /// the one that parks.
        func plantHold() throws -> ReaderHold {
            let context = Unmanaged.passUnretained(hold).toOpaque()
            try view.read { db in
                sqlite3_progress_handler(db.sqliteConnection, 1, readerHoldCallback, context)
                _ = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM purge_intent")
            }
            hold.arm()
            return hold
        }

        /// The production sweep, bound to this store's view (the ambient view
        /// the app's session holds), started as an unstructured task its caller
        /// holds — the app's held sweep's shape — at the observation lane's
        /// priority: its road to the park crosses the cooperative pool twice
        /// (the task's start, and the return from GRDB's `Pool.wait` actor to a
        /// nonisolated function), and at a test task's own priority both hops
        /// queue behind every job the run has enqueued (`ObservationLane.swift`).
        func startSweep() -> Task<Result<LocalPurge.SweepReport, any Error>, Never> {
            let view = view
            return withDependencies {
                $0.date = .constant(World.now)
            } operation: {
                let purge = LocalPurge(database: view)
                return Task(priority: observationLanePriority) {
                    do { return .success(try await purge.sweep()) } catch { return .failure(error) }
                }
            }
        }

        /// The store as it stands after the teardown, opened fresh with its key
        /// (the unlock's own road): the family's rows and its live intents.
        func reopenedFacts() throws -> (container: Int, blocks: Int, intents: Int, store: AppDatabase) {
            let reopened = try AppDatabase.onDisk(url: url, key: key)
            let facts = try reopened.read { db in
                (
                    try Int.fetchOne(
                        db, sql: "SELECT COUNT(*) FROM container WHERE id = ?", arguments: [postID]) ?? 0,
                    // Reached through the note's placements (`PurgeConvergenceTests.familyRowCount`'s
                    // form) — a note's delete cascades its blocks without stamping `last_container_id`.
                    try Int.fetchOne(
                        db,
                        sql: "SELECT COUNT(*) FROM block WHERE id IN (SELECT block_id FROM container_block WHERE container_id = ?)",
                        arguments: [postID]) ?? 0,
                    try Int.fetchOne(
                        db,
                        sql: "SELECT COUNT(*) FROM purge_intent WHERE row_id = ? AND deleted_at IS NULL",
                        arguments: [postID]) ?? 0
                )
            }
            return (facts.0, facts.1, facts.2, reopened)
        }
    }

    /// The lock road's own teardown, started on a background thread. The task
    /// answers the close outcome and whether the held read had ALREADY been
    /// released when `lock()` returned.
    private func launchLock(
        _ world: World
    ) -> Task<(clean: Bool, failure: String?, returnedAfterRelease: Bool), Never> {
        let binding = world.binding
        let hold = world.hold
        return Task.detached { () -> (clean: Bool, failure: String?, returnedAfterRelease: Bool) in
            let outcome = binding.lock()
            return (clean: outcome.closedCleanly, failure: outcome.closeFailure, returnedAfterRelease: hold.isReleased)
        }
    }

    /// Starts the lock road's teardown and waits for its first act (the swap
    /// to locked) to be visible.
    private func startLock(
        _ world: World
    ) async throws -> Task<(clean: Bool, failure: String?, returnedAfterRelease: Bool), Never> {
        let binding = world.binding
        let locking = launchLock(world)
        let deadline = Date().addingTimeInterval(5)
        while !binding.isLocked, Date() < deadline {
            try await Task.sleep(for: .milliseconds(2))
        }
        try #require(binding.isLocked, "the lock began: the binding swapped to locked")
        return locking
    }

    /// **THE CONFIRM (the lock road's teardown, mid-read):** the sweep's
    /// `collectRoots` read is parked inside `sqlite3_step`; the store is locked
    /// under it (`StoreBinding.lock()` — close + key drop, the app's lock road's
    /// call). The CLASS would read: the lock returns, or the connections close,
    /// while the read is still in flight. What must hold: new accesses refuse at
    /// once (typed); the lock returns only AFTER the held read was let go (the
    /// close waited for it); the read itself finished on a live connection, so
    /// the sweep ends at its next access with the typed `StoreLockedError` — never
    /// a database error from a connection closed under it; the close is clean; the
    /// family stands whole (nothing half-done) and a later sweep purges it.
    @Test func aLockLandingMidSweepClosesOnlyAfterTheHeldReadEnds() async throws {
        let world = try World.make()
        defer { world.cleanUp() }
        let hold = try world.plantHold()

        let sweep = world.startSweep()
        let parked = await hold.awaitEntered()
        try #require(parked, "the sweep's collectRoots read is parked mid-step on the pool's reader")

        let locking = try await startLock(world)
        #expect(throws: StoreLockedError()) {
            _ = try world.view.read { db in try Int.fetchOne(db, sql: "SELECT 1") }
        }
        // The window a close that does not wait would return in.
        try await Task.sleep(for: .milliseconds(500))
        hold.release()

        let ended = await sweep.value
        let lock = await locking.value

        #expect(lock.returnedAfterRelease,
                "the lock returned only after the held read was let go — the close waited for it")
        #expect(lock.clean, "the close is clean: \(lock.failure ?? "")")
        switch ended {
        case .success(let report):
            Issue.record("the sweep cannot finish a family on a locked store: \(report)")
        case .failure(let error):
            #expect(error is StoreLockedError,
                    "the read finished on a live connection; the sweep ended at its NEXT access, typed: \(error)")
        }

        let after = try world.reopenedFacts()
        #expect(after.container == 1 && after.blocks == 2 && after.intents == 1,
                "the family stands whole and its intent live — nothing half-done: \(after)")
        // Control: the world is real — the family WAS eligible, and a sweep over
        // the reopened store purges it.
        let report = try await withDependencies {
            $0.date = .constant(World.now)
        } operation: {
            try await LocalPurge(database: after.store).sweep()
        }
        #expect(report.familiesPurged == 1)
        let remaining = try await after.store.read { db in
            try Int.fetchOne(
                db, sql: "SELECT COUNT(*) FROM container WHERE id = ?", arguments: [world.postID]) ?? 0
        }
        #expect(remaining == 0, "the control sweep purged the family the teardown left whole")
        after.store.asRebindable().binding.lock()
    }

    /// **The lock road's own ORDER (`AppServices.stop()` cancels the held sweep
    /// without awaiting it, THEN the pool closes):** the sweep is cancelled while
    /// its read is parked, then the store is locked under it. Whatever the
    /// cancelled read answers (it may finish, or be interrupted), the lock still
    /// returns only after the read was let go, the close is clean, nothing
    /// purged, and the family stands whole.
    @Test func theLockRoadsCancelThenCloseMidReadEndsTheSweepWithNothingHalfDone() async throws {
        let world = try World.make()
        defer { world.cleanUp() }
        let hold = try world.plantHold()

        let sweep = world.startSweep()
        let parked = await hold.awaitEntered()
        try #require(parked, "the sweep's collectRoots read is parked mid-step on the pool's reader")

        sweep.cancel()
        let locking = try await startLock(world)
        try await Task.sleep(for: .milliseconds(500))
        hold.release()

        let ended = await sweep.value
        let lock = await locking.value

        #expect(lock.returnedAfterRelease,
                "the lock returned only after the held read was let go — the close waited for it")
        #expect(lock.clean, "the close is clean: \(lock.failure ?? "")")
        if case .success(let report) = ended {
            #expect(report.familiesPurged == 0 && report.rowsPurgedLocally == 0,
                    "a cancelled sweep under a lock purges nothing: \(report)")
        }

        let after = try world.reopenedFacts()
        #expect(after.container == 1 && after.blocks == 2 && after.intents == 1,
                "the family stands whole and its intent live — nothing half-done: \(after)")
        after.store.asRebindable().binding.lock()
    }

    // MARK: - The suite's own hazard, pinned

    /// The ways a body can leave between arming the hold and releasing it —
    /// the two tests above, and this pin's own forcing of the miss — each with
    /// the state it leaves behind.
    enum Exit: String, CaseIterable, Sendable, Error {
        /// `try #require(parked)` — the park wait missed: the read is in
        /// flight (it holds the pool's reader) and parks only AFTER the body
        /// has left.
        case parkRequire
        /// The miss's own `try #require(inFlight && !parked)`, failing before
        /// the witness has started — the read is stopped at its late arrival,
        /// holding the pool's reader, and no one but the teardown can let it
        /// on.
        case arrivalRequire
        /// `startLock`'s `try #require(binding.isLocked)` — the read is parked,
        /// the lock road launched and not yet seen.
        case lockRequire
        /// `startLock`'s poll sleep, cancelled — the read is parked, the lock
        /// road launched.
        case lockPollCancelled
        /// The close window's 500 ms sleep, cancelled — the read is parked, the
        /// lock road swapped and waiting in its close.
        case closeWindowCancelled
    }

    /// A body shaped as the two tests above, left by `exit`. The require exits
    /// throw `exit` itself (a failing `#require` would fail this pin too); the
    /// teardown treats every error alike.
    private func leave(by exit: Exit, _ witness: TeardownWitness) async throws {
        let world = try World.make()
        defer { world.cleanUp() }
        let hold = try world.plantHold()
        let arrivesLate = exit == .parkRequire || exit == .arrivalRequire
        if arrivesLate { hold.arriveLate() }
        witness.watch(world.binding, hold, opensTheLateArrival: exit == .parkRequire)

        // The two tests' own wait, which every lock exit leaves after.
        func readParks() async throws {
            let parked = await hold.awaitEntered()
            try #require(parked, "the sweep's collectRoots read is parked mid-step on the pool's reader")
        }

        _ = world.startSweep()
        switch exit {
        case .parkRequire, .arrivalRequire:
            let inFlight = await hold.awaitArrival()
            let parked = await hold.awaitEntered(within: .zero)
            try #require(inFlight && !parked, "the read holds the pool's reader and has not parked")
            witness.bodyLeaves()
            throw exit
        case .lockRequire:
            try await readParks()
            _ = launchLock(world)
            witness.bodyLeaves()
            throw exit
        case .lockPollCancelled:
            try await readParks()
            _ = launchLock(world)
            withUnsafeCurrentTask { $0?.cancel() }
            witness.bodyLeaves()
            try await Task.sleep(for: .milliseconds(2))
        case .closeWindowCancelled:
            try await readParks()
            _ = try await startLock(world)
            withUnsafeCurrentTask { $0?.cancel() }
            witness.bodyLeaves()
            try await Task.sleep(for: .milliseconds(500))
        }
        Issue.record("the forced exit \(exit) did not leave the body")
    }

    /// **Every exit lets the held read go before the teardown.** The
    /// suite's hazard: `DatabasePool.close()` waits for every in-flight read,
    /// so a body that leaves with the read parked (or about to park) under a
    /// teardown that locks first never returns, and the whole run sits at 0 %
    /// CPU — or, where the body's own lock road has already swapped, the
    /// teardown's lock returns at once (`StoreBinding.lock()` is idempotent)
    /// and leaves that road's close blocked on a pool thread forever. Each exit
    /// is forced (the miss's late park lands after the body has left); a
    /// witness on its own thread waits, under the harness's one bound, for the
    /// read to be let go AND the teardown to return — the verdict needs both,
    /// so either harm reds. Red on old (the teardown locking without letting
    /// the read go, or letting go of the gate but not the late arrival): the
    /// bound lapses — the witness says so and frees the hold itself, so the
    /// red never hangs the run.
    @Test(arguments: Exit.allCases)
    func everyExitLetsTheHeldReadGoBeforeTheTeardown(_ exit: Exit) async throws {
        let witness = TeardownWitness()
        let left: (any Error)? = await Task {
            do {
                try await leave(by: exit, witness)
                witness.teardownReturned()
                return nil
            } catch {
                witness.teardownReturned()
                return error
            }
        }.value
        let verdict = await witness.verdict()
        #expect(verdict == .letGo,
                "the held read was let go and the teardown returned (the witness: \(verdict))")
        switch exit {
        case .parkRequire, .arrivalRequire, .lockRequire:
            #expect((left as? Exit) == exit, "the body left by \(exit): \(String(describing: left))")
        case .lockPollCancelled, .closeWindowCancelled:
            #expect(left is CancellationError, "the body left by \(exit): \(String(describing: left))")
        }
    }

    /// How long a hop of the forced backlog lasts.
    private static let backlogHop = 2.0
    /// The premise's floor: the probe waited at least this long behind the
    /// backlog — so a park that beat it beat a real queue.
    private static let premiseFloor: Duration = .milliseconds(750)

    /// **The park does not queue behind the run.** The sweep's road to
    /// its park crosses the cooperative pool twice, and the second hop is
    /// enqueued only after the test's wait has begun — so in a full run, where
    /// Swift Testing's unbounded width keeps the queue refilled, a wall-clock
    /// bound on the park would measure the runner's queue, not the read. The pin
    /// forces that queue in one process — a DEFAULT-priority backlog that
    /// refills, with a probe posted behind it before the sweep starts — and
    /// asserts ORDER: the read parks before the probe starts, and the wait
    /// sees it. Red on old (the sweep at the test task's own priority): its
    /// first hop queues behind the probe — deterministically, with no wall
    /// clock in the verdict. The premise is asserted too: the probe waited
    /// longer than `premiseFloor`.
    @Test func theSweepsReadParksAheadOfTheRunsQueue() async throws {
        let world = try World.make()
        defer { world.cleanUp() }
        let hold = try world.plantHold()
        let backlog = RefillingBacklog(hopSeconds: Self.backlogHop)
        defer { backlog.stop() }

        // Started from the test task itself, as the two tests above start it.
        let sweep = world.startSweep()
        // The verdict is read ON THE LANE, so the pin's own resumptions do not
        // wait the backlog out; nothing in it is measured across a hop.
        try await onTheObservationLane {
            let parked = await hold.awaitEntered()
            backlog.stop()
            hold.release()
            #expect(parked, "the wait saw the park under the backlog")

            let probe = await backlog.probe()
            let parkedAt = hold.parkInstant
            #expect(parkedAt != nil && probe != nil && parkedAt! < probe!.startedAt,
                    "the read parked BEFORE the default-priority probe posted ahead of the sweep started")
            #expect((probe?.waited ?? .zero) > Self.premiseFloor,
                    "the probe waited \(String(describing: probe?.waited)) — longer than \(Self.premiseFloor)")
            // The released sweep ends here, on the lane, so its purge never
            // runs beside the case's teardown.
            _ = await sweep.value
        }
    }
}

/// The exit pin's witness, on a THREAD of its own (off the cooperative pool):
/// from the moment a body leaves, it waits — under the harness's one bound — for the
/// held read to be let go and the teardown to return. At the bound it records
/// the hang as its verdict and frees the hold itself, so a red never hangs the
/// run. For `parkRequire` it also lets the late read arrive the moment the lock
/// begins — the sightings' shape, a park landing under a lock already begun —
/// should the teardown not have let it go first; for `arrivalRequire` it opens
/// nothing, so only the teardown can.
private final class TeardownWitness: @unchecked Sendable {
    enum Verdict: Equatable, Sendable {
        case letGo
        case hung
        case neverLeft
    }

    private let lock = NSLock()
    private var binding: StoreBinding?
    private var hold: ReaderHold?
    private var opensLateArrival = false
    private var returned = false
    private var started = false
    private var result: Verdict?
    private let done = DispatchSemaphore(value: 0)

    func watch(_ binding: StoreBinding, _ hold: ReaderHold, opensTheLateArrival: Bool) {
        lock.withLock {
            self.binding = binding
            self.hold = hold
            opensLateArrival = opensTheLateArrival
        }
    }

    func teardownReturned() { lock.withLock { returned = true } }

    func bodyLeaves() {
        let watched: (StoreBinding, ReaderHold, Bool)? = lock.withLock {
            guard let binding, let hold else { return nil }
            started = true
            return (binding, hold, opensLateArrival)
        }
        guard let watched else { return }
        let (binding, hold, late) = watched
        let bound = HeldValues<Bool>.defaultBound
        Thread { [self] in
            let deadline = ContinuousClock.now + bound
            var opened = !late
            var verdict = Verdict.hung
            while ContinuousClock.now < deadline {
                if !opened, binding.isLocked {
                    hold.letArrive()
                    opened = true
                }
                if hold.hasLetGo, lock.withLock({ returned }) {
                    verdict = .letGo
                    break
                }
                usleep(1_000)
            }
            if verdict == .hung {
                hold.letArrive()
                hold.release()
            }
            lock.withLock { result = verdict }
            done.signal()
        }.start()
    }

    /// The verdict, once the witness has one (it always does within its bound).
    func verdict() async -> Verdict {
        guard lock.withLock({ started }) else { return .neverLeft }
        _ = await awaitSignal(done, within: HeldValues<Bool>.defaultBound * 2)
        return lock.withLock { result } ?? .hung
    }
}

/// A DEFAULT-priority backlog shaped like the runner's queue: it REFILLS —
/// each 50 ms blocking slice re-posts itself at the back until stopped — so a
/// job posted into it waits about `hopSeconds` however late it is posted (a
/// one-shot backlog drains before the sweep's second hop is enqueued, and
/// cannot model it). One probe, posted last, records when it started and how
/// long it waited. Blocking (`usleep`), not spinning: it holds the pool's
/// threads without loading the CPU; it stops by itself after four hops.
private final class RefillingBacklog: @unchecked Sendable {
    private let stopped = LockIsolated(false)
    private let probeStart = LockIsolated<ContinuousClock.Instant?>(nil)
    private let probeStarted = DispatchSemaphore(value: 0)
    private let posted: ContinuousClock.Instant

    init(hopSeconds: Double) {
        let slices = ProcessInfo.processInfo.activeProcessorCount * (1 + Int((hopSeconds / 0.05).rounded(.up)))
        let cap = ContinuousClock.now + .seconds(hopSeconds * 4)
        for _ in 0..<slices { Self.post(stopped, until: cap) }
        posted = ContinuousClock.now
        let probeStart = probeStart, probeStarted = probeStarted
        Task.detached(priority: .medium) {
            probeStart.setValue(ContinuousClock.now)
            probeStarted.signal()
        }
    }

    private static func post(_ stopped: LockIsolated<Bool>, until cap: ContinuousClock.Instant) {
        Task.detached(priority: .medium) {
            usleep(50_000)
            if !stopped.value, ContinuousClock.now < cap { post(stopped, until: cap) }
        }
    }

    func stop() { stopped.setValue(true) }

    /// When the probe started and how long it waited — an event wait off the
    /// pool, never an `await` on the probe's task (that would escalate it past
    /// the very backlog it times).
    func probe() async -> (startedAt: ContinuousClock.Instant, waited: Duration)? {
        guard await awaitSignal(probeStarted, within: HeldValues<Bool>.defaultBound),
              let startedAt = probeStart.value else { return nil }
        return (startedAt, startedAt - posted)
    }
}
