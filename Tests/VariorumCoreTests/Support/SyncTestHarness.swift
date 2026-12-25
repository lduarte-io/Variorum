import Dependencies
import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// One simulated device: its own in-memory store, its own deterministic
/// dependency world (device-prefixed UUIDs so two devices never mint the
/// same ID, a device-offset clock so wall-time divergence is real — sync
/// must converge in spite of clocks, SyncSpec §9), and an engine over a
/// shared transport.
final class SyncClient {
    let db: AppDatabase
    let name: String
    private let transport: any SyncTransport
    private let uuidCounter = LockIsolated(0)
    private let tickCounter = LockIsolated(0)
    private let devicePrefix: String
    private let clockOffset: TimeInterval
    /// The integration pass (real Supabase) opts in: the server is stateful
    /// across runs, so the deterministic prefixed counter UUIDs below would
    /// CAS-collide with rows a previous run pushed. Random v4 IDs make every
    /// run's rows fresh; convergence assertions never depend on ID values.
    private let mintsRandomUUIDs: Bool
    /// One generator per device, created once: its state advances across
    /// calls (WithRandomNumberGenerator locks internally), so jitter never
    /// repeats within a device but stays deterministic per seed.
    private let randomNumberGenerator: WithRandomNumberGenerator
    /// The device's signed-in owner: the fake server's default account,
    /// because the born-multi-tenant mirror
    /// refuses unowned pushes on the owner-carrying tables, and
    /// a syncing device is ALWAYS signed in (the transport requires a
    /// session). Mutable so a scenario can
    /// model signed-out or a different account — the next `with`/engine
    /// call binds it.
    var ownerID: String? = FakeSyncServer.defaultUserID
    /// The device's E2EE key provider: the suite default is the
    /// shared test key world, so EVERY scenario runs over ciphertext — the
    /// crown assertion. Mutable so a scenario can model a locked/unenrolled
    /// device (`LockedSyncKeyProvider`) mid-life; the next engine call
    /// binds it.
    var keyProvider: any SyncKeyProviding = FixedSyncKeyProvider()
    /// VX-314: the account-binding gate's injected facts — nil by default
    /// (the gate inert). Mutable so a scenario models a mismatched sign-in;
    /// the next engine call binds it.
    var accountBinding: SyncAccountBinding?
    /// THIS DEVICE'S IDENTITY — the protection record's device section in
    /// production, the client's own here, riding whatever key world the
    /// client holds (`engine()` wraps it). Mutable so a scenario can model
    /// a RE-MINTED identity.
    var deviceID: String = UUID().uuidString.lowercased()
    /// The sample-library dedupe's injected facts — nil by default: the
    /// repair is inert unless a scenario wires facts in. Mutable so a
    /// scenario binds it; the next engine call carries it.
    var sampleLibraryFacts: SampleLibraryDedupeFacts?
    /// The engine takes a LIST of facts, one per seeded book: a scenario with
    /// a SECOND book appends its facts here — `engine()` composes the single
    /// above and these into the list, as `SyncSession.configure` hands every
    /// book's.
    var additionalSampleLibraryFacts: [SampleLibraryDedupeFacts] = []
    /// The seeded-furniture fold's facts — nil by default (inert).
    var furnitureFacts: SeededFurnitureDedupeFacts?
    /// The apply profile seam's hook — nil by default, exactly
    /// like production (inert). The gated bench wires one; the next engine
    /// call carries it.
    var applyProfile: ApplyProfileHook?
    /// The echo check (`EchoCheckHook`), wired on EVERY client: a row this
    /// device sent that comes back different from the row it holds fails the
    /// test, naming the table and the columns. A scenario whose subject is
    /// the check itself hands its own recorder in; the next engine call
    /// binds it.
    var echoCheck: EchoCheckHook?
    /// Echoes compared on this device so far — the positive-activity count.
    let echoesCompared = LockIsolated(0)
    /// The test this device was made in, so a difference found on the
    /// store's own queue still says whose it is.
    private let testName = Test.current.map { "\($0.id)" } ?? "outside a test"

    /// `prefix` must be exactly two hex characters (e.g. "AA", "BB") — it
    /// leads every UUID the device mints, so two devices can never collide.
    ///
    /// `storeURL` (the restore matrix): an ON-DISK store
    /// instead of the in-memory default. That is what makes a RESTORED
    /// device modelable without wall-clock tricks or hand-rolled snapshots:
    /// take a real `AppDatabase.backup(to:)` of a converged device, copy the
    /// file, and open a client on the copy. The restored client then carries
    /// the backup's rows, its cursor and its outbox — and NOT an identity: a
    /// copy of the library is writing, never a device, so a restored client
    /// is a NEW device with a fresh `deviceID`.
    ///
    /// Give a restored client its OWN `prefix`: the UUID counter restarts at
    /// zero, so reusing the source device's prefix would mint ids it already
    /// minted before the backup. Nothing in sync keys on the prefix.
    ///
    /// `custody` (the keyed convergence pass):
    /// explicit per-client key custody for an on-disk store, so two
    /// simulated devices can each hold their OWN store key instead of sharing
    /// the ambient process-ephemeral test key. nil keeps the ambient default.
    init(
        name: String, prefix: String, transport: any SyncTransport,
        clockOffset: TimeInterval = 0, seed: UInt64 = 1, mintsRandomUUIDs: Bool = false,
        storeURL: URL? = nil, custody: StoreKeyCustody? = nil
    ) throws {
        precondition(prefix.count == 2 && prefix.allSatisfy(\.isHexDigit))
        self.db = try storeURL.map { try AppDatabase.openStore(at: $0, custody: custody) }
            ?? AppDatabase.inMemory()
        self.name = name
        self.devicePrefix = prefix
        self.mintsRandomUUIDs = mintsRandomUUIDs
        self.transport = transport
        self.clockOffset = clockOffset
        self.randomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: seed))
    }

    /// Runs `body` with this device's dependency world bound.
    func with<T>(_ body: (Operations, AppDatabase) throws -> T) throws -> T {
        try withDependencies { deps in
            bind(&deps)
        } operation: {
            try body(Operations(), db)
        }
    }

    func withAsync<T>(_ body: (AppDatabase) async throws -> T) async throws -> T {
        try await withDependencies { deps in
            bind(&deps)
        } operation: {
            try await body(db)
        }
    }

    private func bind(_ deps: inout DependencyValues) {
        deps.database = db
        deps.uuid = mintsRandomUUIDs
            ? UUIDGenerator { UUID() }
            : UUIDGenerator { [devicePrefix, uuidCounter] in
                let count = uuidCounter.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return UUID(uuidString: String(
                    format: "\(devicePrefix)000000-0000-4000-8000-%012d", count))!
            }
        // 2026-07-01T00:00:00Z + device offset, ticking one second per read.
        deps.date = DateGenerator { [clockOffset, tickCounter] in
            let seconds = tickCounter.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return Date(timeIntervalSince1970: 1_782_864_000 + clockOffset + Double(seconds))
        }
        deps.withRandomNumberGenerator = randomNumberGenerator
        deps.ownerIdentity = OwnerIdentity { [owner = ownerID] in owner }
    }

    // MARK: Engine

    /// The harness keeps ONE size for both directions (`pullWindowSize: batchSize`), so a scenario's batch size sets
    /// its window count too (the soaks randomize it); the production default is pinned by `ResumableCatchUpTests`.
    func engine(batchSize: Int = 200, maxPushIterations: Int = 5) -> SyncEngine {
        SyncEngine(
            transport: transport, batchSize: batchSize, pullWindowSize: batchSize,
            maxPushIterations: maxPushIterations,
            keyProvider: ClientIdentityKeyProvider(inner: keyProvider, deviceID: deviceID),
            sampleLibraryFacts: (sampleLibraryFacts.map { [$0] } ?? []) + additionalSampleLibraryFacts,
            furnitureFacts: furnitureFacts,
            accountBinding: accountBinding,
            applyProfile: applyProfile,
            echoCheck: echoCheck ?? failingEchoCheck())
    }

    private func failingEchoCheck() -> EchoCheckHook {
        EchoCheckHook { [name, testName, echoesCompared] echoes in
            echoesCompared.withValue { $0 += echoes.count }
            for echo in echoes where !echo.differingColumns.isEmpty {
                Issue.record("""
                    \(name): a `\(echo.table)` row came back different from the one held, in \
                    \(echo.differingColumns.joined(separator: ", ")) — in \(testName)
                    """)
            }
        }
    }

    @discardableResult
    func push(batchSize: Int = 200, maxIterations: Int = 5) async throws -> SyncEngine.PushReport {
        defer { checkWhatWasSentIsStillQueued(after: "push") }
        return try await withDependencies { deps in
            bind(&deps)
        } operation: {
            try await engine(batchSize: batchSize, maxPushIterations: maxIterations).push()
        }
    }

    @discardableResult
    func pull(batchSize: Int = 200) async throws -> SyncEngine.PullReport {
        defer { checkWhatWasSentIsStillQueued(after: "pull") }
        return try await withDependencies { deps in
            bind(&deps)
        } operation: {
            try await engine(batchSize: batchSize).pull()
        }
    }

    /// The engine's pull to head.
    @discardableResult
    func pullToHead(batchSize: Int = 200, maxAttempts: Int = 6) async throws -> SyncEngine.PullReport {
        defer { checkWhatWasSentIsStillQueued(after: "pull to head") }
        return try await withDependencies { deps in
            bind(&deps)
        } operation: {
            try await engine(batchSize: batchSize).pullToHead(maxAttempts: maxAttempts)
        }
    }

    /// The engine's own outbox count.
    func engineOutboxCount() async throws -> Int {
        try await withDependencies { deps in
            bind(&deps)
        } operation: {
            try await engine().outboxCount()
        }
    }

    /// `SentRows`' invariant, checked after EVERY call of every suite, thrown
    /// or not: what this device remembers sending names a row still in its
    /// outbox. A store the scenario has closed or dismantled is not read.
    private func checkWhatWasSentIsStillQueued(after call: String) {
        guard let strays = try? sendsNoLongerQueued(), !strays.isEmpty else { return }
        Issue.record("\(name), after a \(call): remembered as sent, yet no longer queued — \(strays.joined(separator: ", "))")
    }

    /// Rows this device remembers sending that are no longer in its outbox.
    func sendsNoLongerQueued() throws -> [String] {
        try db.read { db in
            try String.fetchAll(db, sql: """
                SELECT DISTINCT s.table_name || ' ' || s.row_id FROM sync_sent s
                WHERE NOT EXISTS (SELECT 1 FROM sync_outbox o
                                  WHERE o.table_name = s.table_name AND o.row_id = s.row_id)
                ORDER BY 1
                """)
        }
    }

    // MARK: State inspection

    func outboxCount() throws -> Int {
        try db.fetchInt("SELECT COUNT(*) FROM sync_outbox") ?? 0
    }

    func outboxContains(_ table: String, _ rowID: String) throws -> Bool {
        try db.outboxContains(table, rowID)
    }

    /// What this device sent and has not heard back about: `[table, row id,
    /// digest]` per sending (`sync_sent`).
    func sentRows() throws -> Set<[String]> {
        try db.read { db in
            Set(try Row.fetchAll(db, sql: "SELECT table_name, row_id, digest FROM sync_sent")
                .map { [$0["table_name"], $0["row_id"], $0["digest"]] })
        }
    }

    /// A canonical dump of every synced table — the byte-equality surface
    /// two converged devices are compared on. Local-only tables (outbox,
    /// cursors, seq bookkeeping) AND local-only columns
    /// (`reference.file_bookmark`) are deliberately absent: per-device
    /// machinery and per-machine data are not synced state.
    func syncedDump() throws -> String {
        try db.read { db in
            var lines: [String] = []
            for table in SyncSchema.tables {
                let rows = try Row.fetchAll(
                    db, sql: "SELECT * FROM \(table.name) ORDER BY \(table.primaryKey)")
                for row in rows {
                    let columns = row.compactMap { name, value in
                        table.excludedColumns.contains(name)
                            ? nil : "\(name)=\(String(describing: value))"
                    }.sorted()
                    lines.append("\(table.name)|\(columns.joined(separator: "|"))")
                }
            }
            return lines.joined(separator: "\n")
        }
    }
}

/// Pushes and pulls both devices until neither has dirty rows and both have
/// consumed the whole changefeed. Returns the number of rounds taken;
/// `Issue`s if the pair fails to quiesce (a divergence loop).
@discardableResult
func syncToQuiescence(
    _ a: SyncClient, _ b: SyncClient, server: FakeSyncServer,
    batchSize: Int = 200, maxRounds: Int = 12
) async throws -> Int {
    for round in 1...maxRounds {
        try await a.push(batchSize: batchSize)
        try await b.push(batchSize: batchSize)
        try await a.pull(batchSize: batchSize)
        try await b.pull(batchSize: batchSize)
        // Heads are per-account — quiescence compares one FLEET's
        // cursors against ITS OWN account's head (the pair is always one
        // account's two devices).
        let head = await server.headSeq(for: a.ownerID ?? FakeSyncServer.defaultUserID)
        let quiet = try a.outboxCount() == 0 && b.outboxCount() == 0
            && a.db.fetchString("SELECT value FROM sync_state WHERE key = 'last_server_seq'") == String(head)
            && b.db.fetchString("SELECT value FROM sync_state WHERE key = 'last_server_seq'") == String(head)
        if quiet { return round }
    }
    throw SyncHarnessError.neverQuiesced(maxRounds: maxRounds)
}

enum SyncHarnessError: Error {
    case neverQuiesced(maxRounds: Int)
}

/// A scratch folder plus the two file moves a restore
/// actually is. Deliberately thin: the point of the restore matrix is that
/// "restored" means *these bytes, from that moment*, not a fixture that
/// approximates one.
struct RestoreScratch {
    let directory: URL

    init() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("variorum-restore-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    func url(_ name: String) -> URL { directory.appendingPathComponent(name) }

    func cleanUp() { try? FileManager.default.removeItem(at: directory) }

    /// One consistent snapshot through the SAME door the app's scheduler
    /// uses (`AppDatabase.backup(to:)` — SQLite's backup API, WAL-safe).
    func snapshot(_ client: SyncClient, as name: String) throws -> URL {
        let url = self.url(name)
        try client.db.backup(to: url)
        return url
    }

    /// THE RESTORE: put a snapshot's bytes somewhere and open a client on
    /// them. The source device stays alive on its own file — the tests then
    /// simply stop using it, which is what "this store was replaced" means.
    func restore(
        _ snapshot: URL, as name: String, prefix: String,
        transport: any SyncTransport, clockOffset: TimeInterval = 0, seed: UInt64 = 9
    ) throws -> SyncClient {
        let url = self.url("\(name).sqlite")
        if FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
        try FileManager.default.copyItem(at: snapshot, to: url)
        return try SyncClient(
            name: name, prefix: prefix, transport: transport,
            clockOffset: clockOffset, seed: seed, storeURL: url)
    }
}

extension SyncClient {
    /// What the STORE holds under `sync_state`'s `device_id` key: always nil
    /// (pinned) — a backup carries NO identity.
    func storedDeviceID() throws -> String? {
        try db.fetchString("SELECT value FROM sync_state WHERE key = 'device_id'")
    }

    func cursor() throws -> Int64 {
        Int64(try db.fetchString("SELECT value FROM sync_state WHERE key = 'last_server_seq'") ?? "0") ?? 0
    }
}
