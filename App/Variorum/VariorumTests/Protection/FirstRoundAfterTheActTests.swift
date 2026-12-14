//
//  FirstRoundAfterTheActTests.swift
//  VariorumTests — VX-510 unit A (VX-498 · VX-507): THE FIRST ROUND AFTER THE ACT, end to end over what ships — the bootstrap
//  over the PLANTED road (no keychain; the planted vault and sync keys — `ProtectionAccountSupport`), the app's real
//  `AppServices` and `SyncSession` attached through the ONE composition function (`AppBootstrap.attach(services:)`), and a
//  fake server that accepts everything (no network). Also runs headless in the implementer's SwiftPM harness.
//
//  THE MECHANISM (the run record's T-1): on 0.10, Turn on sync lands on the OPEN session — the vault written, the record
//  naming the account, the keys held — but nothing starts a sync round afterwards, so the row keeps the pre-act round's
//  "Sync locked" until something else triggers one (typing, switching apps, Sync now, a relaunch). VX-329 U1 deleted the
//  old road's post-enrollment round hook and never rewired it.
//    - VX-498: a set-up through the attach glue runs a round with no relaunch and no other trigger. RED on old: zero
//      rounds after the act.
//    - VX-507: the act's sheet does not close on its own at `.made` — it stays to confirm its first round. RED on old: the
//      sheet went at `.made`.
//
//  This world is the first case of VX-509's standing drill (unit B extends it across every arm): `FirstRoundWorld` is the
//  seam it builds on.
//

import Dependencies
import Foundation
import GRDB
import Testing

@testable import Variorum
import VariorumCore

/// A dumb server that accepts every push and has nothing to pull — the engine's round lands clean against it. Counts the
/// round's data calls (a round refused for keys makes none: the engine refuses before any network contact).
actor FirstRoundServer: SyncTransport {
    private(set) var pulls = 0
    private(set) var pushes = 0
    private(set) var enrollments = 0
    private var seq: Int64 = 0
    /// Held: the next pulls park at the gate until `open()` — a round provably in flight at the server.
    private var held = false
    private var gateWaiters: [CheckedContinuation<Void, Never>] = []
    private var arrivalWaiters: [CheckedContinuation<Void, Never>] = []
    private var parked = false
    /// VX-510 unit B1 (D-B1 — the drill's offline arm): every data call refuses as the network being down.
    private var offline = false

    func hold() { held = true }

    func goOffline() { offline = true }

    private func reachable() throws {
        if offline { throw URLError(.notConnectedToInternet) }
    }

    func open() {
        held = false
        let waiters = gateWaiters
        gateWaiters.removeAll()
        for waiter in waiters { waiter.resume() }
    }

    func awaitParked() async {
        if parked { return }
        await withCheckedContinuation { arrivalWaiters.append($0) }
    }

    private func pass() async {
        guard held else { return }
        parked = true
        await withCheckedContinuation { continuation in
            gateWaiters.append(continuation)
            let arrivals = arrivalWaiters
            arrivalWaiters.removeAll()
            for arrival in arrivals { arrival.resume() }
        }
        parked = false
    }

    func fetchChallenges(_ count: Int) async throws -> [String] {
        try reachable()
        return (0..<max(count, 1)).map { _ in
            Data((0..<32).map { _ in UInt8.random(in: 0...255) }).base64EncodedString()
        }
    }
    func enrollKeyProof(legacyProof: String, macKey: String, activeKeyID: String) async throws {
        try reachable()
        enrollments += 1
    }
    func push(_ batch: [SyncRow], activeKeyID: String, keyProof: SyncKeyProof) async throws -> [SyncPushOutcome] {
        try reachable()
        pushes += 1
        return batch.map { row in
            seq += 1
            return .accepted(newVersion: row.syncVersion + 1, serverSeq: seq)
        }
    }
    func pull(since: Int64, limit: Int, activeKeyID: String, keyProof: SyncKeyProof, deviceID: String?) async throws
        -> [SyncPulledRow]
    {
        try reachable()
        pulls += 1
        await pass()
        return []
    }
    func schemaVersion() async throws -> Int {
        try reachable()
        return SyncSchema.lockstepVersion
    }
}

/// VX-510's end-to-end world: a library created on the planted road (its twelve words in hand — the Mac's bootstrap drops a
/// creation's words unseen), the bootstrap opened on it quietly, signed in to the planted account, and the app's services
/// composed over the ready session exactly as `VariorumApp` composes them — attached through `AppBootstrap.attach`.
@MainActor
final class FirstRoundWorld {
    typealias Account = PlantedAccount

    let road: PlantedRoad
    let vault: PlantedVaultLeaf
    let keys: PlantedSyncKeysLeaf
    let words: [String]
    let bootstrap: AppBootstrap
    let server = FirstRoundServer()
    let auth: AuthSession
    private(set) var services: AppServices?
    /// VX-510 unit B1 (D-B0): how many services instances this world composed (a reopen composes a fresh one). A count, never
    /// the instances: production lets a stopped instance go at the teardown, and the bootstrap's roads hold them weakly — a
    /// world that kept them alive would let a road reach a released instance that production could never reach.
    private(set) var composedCount = 0
    /// VX-510 unit B1 (D-B0): the `.ready` arm's compose after a reopen, in flight (`reopensComposeFreshServices`).
    private var readyWatch: Task<Void, Never>?
    /// VX-510 unit B1 (D-B1 — the drill's account-gate arm): the account the SERVICES' session is signed in to (the road's
    /// sign-in is the planted account's, always). Production reads one session for both; the gate arm sets them apart.
    var servicesSignIn = Account.account
    /// VX-544 (the VX-849 run, batch 2): the path watch each composed services' chain gets — production's by default; the
    /// reachability pins plant one (`PlantedNetworkPath`) to drive "Wi-Fi back on".
    var networkPath: @MainActor () -> (any NetworkPathWatching)? = { SystemNetworkPath() }

    /// VX-510 unit B1 (D-B1): the reopened ready arm's services compose settled (nothing in flight after a reopen).
    func awaitReadyCompose() async {
        await readyWatch?.value
    }

    /// **VX-510 unit B1 (D-B1) — Use Castle through the bootstrap's crossing** (rule 11: both secrets — the library's words
    /// and a NEW passphrase — `gate` the choice): the door as the pane reads it, the press through the one reopening seam
    /// (the services stopped and let go, the library re-keyed and reopened in Castle), then the reopen's ready arm composes
    /// fresh services (`reopensComposeFreshServices` must be armed).
    func useCastle(gate: GateStyle) async throws {
        let roads = bootstrap.crossingRoads()
        let faces = try #require(await roads.read(), "the pane reads the crossings")
        let shown = try #require(faces.useCastle.openDoor, "\(faces.useCastle)")
        let press = await roads.cross(RoadCrossingRequest(
            door: .useCastle, shown: shown, typed: TypedSecrets(words: words, newPassphrase: Crossing.passphrase),
            gate: gate))
        #expect(press == .made(exportTurnedOff: false), "\(press)")
        #expect(bootstrap.roadSession?.library.record?.mode == .castle, "in Castle")
        await awaitReadyCompose()
    }

    private static let authConfiguration = AuthConfiguration(
        projectURL: URL(string: "https://vx510-first-round.invalid")!, apiKey: "publishable")

    private init(road: PlantedRoad, vault: PlantedVaultLeaf, keys: PlantedSyncKeysLeaf, words: [String]) {
        self.road = road
        self.vault = vault
        self.keys = keys
        self.words = words
        let url = road.slot.places.slot
        KeptDefaults.expectKept(suite: PassphraseReminderLedger.testSuiteName)
        bootstrap = AppBootstrap(
            testStoreURL: url,
            protectionRoad: ProtectionRoadTestHarness(system: road.system(), session: Account.signedIn, open: { key in
                Result { try AppDatabase.openStore(at: url, custody: .inMemory(initial: key)) }
                    .mapError { $0 as? AppDatabase.StoreOpenError
                        ?? AppDatabase.StoreOpenError(storePath: url.path, reason: String(describing: $0)) }
            }))
        auth = AuthSession(
            configuration: Self.authConfiguration, store: .inMemory(),
            http: { _ in throw AuthSessionError.malformedResponse("no network in this test") })
    }

    /// What a world's library carries before the bootstrap first opens it (VX-510 unit B1, the drill): the planted road, its
    /// vault, the library's session as the road created it, and its twelve words.
    typealias Preparation = @MainActor (PlantedRoad, PlantedVaultLeaf, ProtectionRoadSession, [String]) async throws -> Void

    /// The world, its bootstrap READY on the library (call inside `run`). `biometry`: this Mac's (a finger enrolled —
    /// `.ready` — for the Touch ID arms; set before the road's system is composed). `prepare`: acts on the library before
    /// the bootstrap first opens it (the drill's Move arm binds it to another account there).
    static func make(biometry: BiometryFacts = .none, prepare: Preparation? = nil) async throws -> FirstRoundWorld {
        let (road, vault, keys) = Account.road()
        road.session = Account.signedIn
        road.biometry = biometry
        let (created, words) = try await road.created()
        try await prepare?(road, vault, created, words)
        let world = FirstRoundWorld(road: road, vault: vault, keys: keys, words: words)
        await world.bootstrap.awaitOpen()
        if case .opening = world.bootstrap.state { await world.bootstrap.awaitOpen() }
        guard case .ready = world.bootstrap.state else {
            Issue.record("the planted library opens quietly: \(world.bootstrap.state)")
            throw RoadWorld.RoadWorldError.notCreated
        }
        return world
    }

    var readySession: AppSession? {
        if case .ready(let session) = bootstrap.state { return session }
        return nil
    }

    /// `VariorumApp`'s `.task`, for this world: signed in as the planted account (the library's account once it joins),
    /// the services composed over the ready session with the bootstrap's own key seam and bound-account read, attached
    /// through the ONE composition function, then started (the sign-in's chain: owner adoption, configure, a trigger).
    /// The real store's variant — the A4 fence lets only the real store pair with a server (`Phase9cAuthWiringTests`'
    /// precedent); the server here is the fake.
    func composeServices(beforeStart: ((AppServices) -> Void)? = nil) async throws -> AppServices {
        let session = try #require(readySession)
        await auth.adopt(AuthTokens(
            accessToken: "access", refreshToken: "refresh", expiresAt: Date().addingTimeInterval(3600),
            userID: servicesSignIn, email: Account.email))
        let server = server
        KeptIdleSweepMarks.expectKept()
        let services = AppServices(
            session: session, storeVariant: .real, backupEnabled: false, auth: auth,
            makeSyncTransport: { _ in server },
            makeSyncKeyProvider: { [newRoadSyncKeys = bootstrap.newRoadSyncKeys] in newRoadSyncKeys },
            boundAccountRead: { @Sendable [newRoadSyncKeys = bootstrap.newRoadSyncKeys] in newRoadSyncKeys.boundAccount },
            networkPath: networkPath(),
            legacyCleanup: {})
        self.services = services
        composedCount += 1
        bootstrap.attach(services: services)
        // (`VariorumApp` wires the restore hold's gates here, BEFORE the start — the drill's held arm.)
        beforeStart?(services)
        await services.start()
        return services
    }

    /// **VX-510 unit B1 (D-B0) — the composition root's lifecycle across a REOPEN, as `VariorumApp` runs it.** A re-keying
    /// act (a join across postures, Move across postures, every follow — and the crossings) closes the library around its
    /// act and reopens it: the lock's teardown (`bootstrap.onWillLock` — production's `macWillLock { services?.stop();
    /// services = nil }`) STOPS the services and lets them go, and when the reopened `.ready` arm renders, its `.task`
    /// composes FRESH services over the new session and attaches them (`composeServices` — attach, then start). The world's
    /// `onReady` is a watch armed at the teardown: it waits for a ready session that is not the one that closed, then
    /// composes. Call once, before the act.
    func reopensComposeFreshServices() {
        bootstrap.onWillLock = { [weak self] in
            guard let self else { return }
            let closing = self.readySession
            self.services?.stop()
            self.services = nil
            self.readyWatch = Task { @MainActor [weak self] in
                await Self.settle(seconds: 20) {
                    guard let self, let session = self.readySession else { return false }
                    return session !== closing
                }
                guard let self, let session = self.readySession, session !== closing else { return }
                _ = try? await self.composeServices()
            }
        }
    }

    /// The pre-act rounds settled: the sign-in's trigger (and, when the fresh library's outbox holds rows, the settle
    /// trigger 3 s later) — each refused for keys, the library not yet joined.
    func settlePreActRounds(_ services: AppServices) async throws {
        let session = try #require(readySession)
        let pending = try await session.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM sync_outbox") ?? 0 }
        let expected = pending > 0 ? 2 : 1
        await Self.settle(seconds: 10) {
            services.sync.status.roundsCompleted >= expected && !services.sync.status.isSyncing
        }
    }

    /// Turn on sync's set-up arm through the account section, as she presses it: the door read, its confirm opened through
    /// the one presenter, her new passphrase (twice) and the library's twelve words typed, the press.
    func turnOnSync() async throws -> RoadAccountConfirmModel {
        let account = try #require(bootstrap.roadAccount)
        await account.refresh()
        let door = try #require(account.faces?.turnOnSync.openDoor, "\(String(describing: account.faces?.turnOnSync))")
        #expect(door.spec.join == .setsUpInLibrarysMode, "no vault yet — the set-up arm")
        account.open(.turnOnSync)
        let confirm = try #require(account.confirm)
        await confirm.submit(
            passphrase: Account.passphrase, again: Account.passphrase, words: words.joined(separator: " "))
        return confirm
    }

    /// The world's end, quiet: a first round a standing confirm started is awaited, the services stop, and the retired
    /// chain's cancelled tasks are given a moment to unwind — every one of them holds the open library's pool in its task
    /// locals, and a test process exiting under a task still releasing that pool crashes SQLCipher's shutdown (seen once in
    /// the harness, the suite running last: `sqlcipher_extra_shutdown` racing `DatabasePool.deinit`).
    func quiesce() async {
        await readyWatch?.value
        if let confirm = bootstrap.roadAccount?.confirm { _ = await confirm.awaitFirstRound() }
        services?.stop()
        try? await Task.sleep(for: .milliseconds(200))
    }

    /// Polls `condition` on the main actor for at most `seconds`.
    static func settle(seconds: Double, until condition: @MainActor () async -> Bool) async {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline {
            if await condition() { return }
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    /// The dependencies the world runs under: the clock and ids the bootstrap's `.ready` arm reads, the owner identity the
    /// sign-in's adoption stamps (the planted account), and — once the library is open — its database as the ambient one
    /// the engine's rounds read (`AppDatabase.install` is production's; a test bootstrap skips it).
    /// `owner` (VX-510 unit B1, the drill's not-configured arm): the identity the sign-in's owner adoption stamps — nil
    /// makes the adoption refuse (`noOwnerIdentity`), so the chain never composes (the run record's F-5).
    static func run(
        owner: String? = Account.account, biometry: BiometryFacts = .none, prepare: Preparation? = nil,
        _ body: @MainActor (FirstRoundWorld) async throws -> Void
    ) async throws {
        try await withDependencies {
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.uuid = .incrementing
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 510))
            $0.ownerIdentity = OwnerIdentity { owner }
        } operation: { @MainActor in
            let world = try await make(biometry: biometry, prepare: prepare)
            let database = try #require(world.readySession).database
            try await withDependencies {
                $0.database = database
            } operation: { @MainActor in
                try await body(world)
                await world.quiesce()
            }
        }
    }
}

@Suite("VX-510 unit A — the first round after the act (planted road, real services, a fake server)", .serialized, .keptDefaults(suite: PassphraseReminderLedger.testSuiteName), .keptIdleSweepMarks)
@MainActor
struct FirstRoundAfterTheActTests {
    private static let keysLocked = String(describing: SyncError.encryptionKeysUnavailable)

    /// **VX-498 — THE PIN (red on old: zero rounds after the act).** Before the act the library has not joined: the
    /// sign-in's rounds refuse for keys ("Sync locked"). Turn on sync lands on the open session — and a round then runs
    /// with the account's keys, with NO relaunch and no other trigger (no typing, no app switch, no Sync now): the server
    /// sees the round's pull and push, and the row's status reads a clean round.
    @Test func vx498_aSetUpRunsItsFirstRoundWithNoRelaunch() async throws {
        try await FirstRoundWorld.run { world in
            let services = try await world.composeServices()
            #expect(services.sync.isConfigured, "signed in: the chain composed at the sign-in")
            try await world.settlePreActRounds(services)
            #expect(services.sync.status.lastError == Self.keysLocked, "before the act the rounds refuse for keys")
            #expect(services.sync.status.lastSuccessAt == nil)
            #expect(await world.server.pulls == 0, "a keys refusal makes no network contact")
            let roundsBefore = services.sync.status.roundsCompleted

            _ = try await world.turnOnSync()
            #expect(world.bootstrap.roadSession?.library.record?.account == FirstRoundWorld.Account.account,
                    "the act landed: the record names the account")
            #expect(world.vault.snapshot(FirstRoundWorld.Account.account) != nil, "the vault is written")

            await FirstRoundWorld.settle(seconds: 5) {
                services.sync.status.lastSuccessAt != nil && !services.sync.status.isSyncing
            }
            #expect(services.sync.status.roundsCompleted > roundsBefore, "a round ran after the act — no relaunch")
            #expect(services.sync.status.lastError == nil, "with the account's keys: \(String(describing: services.sync.status.lastError))")
            #expect(services.sync.status.lastSuccessAt != nil, "the row reads a clean round")
            #expect(await world.server.pulls > 0, "the round reached the server")
        }
    }

    /// **VX-507 — THE PIN (red on old: the sheet went at `.made`).** The set-up's confirm does not close on its own when
    /// the act lands: it stays to confirm its first round (or say what blocks it).
    @Test func vx507_theSetUpsSheetStaysAfterTheActLands() async throws {
        try await FirstRoundWorld.run { world in
            let services = try await world.composeServices()
            try await world.settlePreActRounds(services)
            let confirm = try await world.turnOnSync()
            #expect(world.bootstrap.roadSession?.library.record?.account == FirstRoundWorld.Account.account, "the act landed")
            #expect(confirm.refusal == nil)
            #expect(world.bootstrap.roadAccount?.confirm === confirm, "the sheet stays to confirm its first round")
        }
    }

    /// **VX-507 — DONE NEVER CANCELS THE ROUND** (a new seam's pin — red by the record's revert): the round provably in
    /// flight at the server, her Done closes the sheet, and the round goes on to land — the sync row then reads it.
    @Test func vx507_doneClosesTheSheetAndTheRoundGoesOn() async throws {
        try await FirstRoundWorld.run { world in
            let services = try await world.composeServices()
            try await world.settlePreActRounds(services)
            await world.server.hold()
            let confirm = try await world.turnOnSync()
            guard confirm.round == .running else {
                // (Never wait at the server for a round nothing started — a revert of the road must fail, not hang.)
                Issue.record("the round runs while the sheet stands: \(String(describing: confirm.round))")
                await world.server.open()
                return
            }
            await world.server.awaitParked()  // the first round is at the server
            confirm.done()
            #expect(world.bootstrap.roadAccount?.confirm == nil, "Done closed the sheet")
            #expect(services.sync.status.lastSuccessAt == nil, "…while the round was still in flight")
            await world.server.open()
            guard case .ran(let status)? = await confirm.awaitFirstRound() else {
                Issue.record("the round the landing started came back")
                return
            }
            #expect(status.lastError == nil && status.lastSuccessAt != nil, "it came back clean, after Done")
            await FirstRoundWorld.settle(seconds: 5) {
                services.sync.status.lastSuccessAt != nil && !services.sync.status.isSyncing
            }
            #expect(services.sync.status.lastSuccessAt != nil && services.sync.status.lastError == nil,
                    "the round went on and landed — Done never cancelled it")
            #expect(await world.server.pulls > 0)
        }
    }

    /// **VX-507 — THE OUTCOME IN THE SHEET, end to end**: the round comes back clean and the set-up's success line stands
    /// in the sheet until Done (P-VX510-1, PROVISIONAL, hers).
    @Test func vx507_theSheetSaysTheSetUpsFirstRoundLanded() async throws {
        try await FirstRoundWorld.run { world in
            let services = try await world.composeServices()
            try await world.settlePreActRounds(services)
            let confirm = try await world.turnOnSync()
            guard case .ran(let status)? = await confirm.awaitFirstRound() else {
                Issue.record("the round ran")
                return
            }
            #expect(status.lastError == nil && status.lastSuccessAt != nil)
            #expect(confirm.round == .done(.ran(status)))
            #expect(confirm.roundLine == ProtectionWords.firstRoundSetUpLanded)
            #expect(confirm.roundLine == "Synced. Your library is on your account now.")
            #expect(world.bootstrap.roadAccount?.confirm === confirm, "the sheet stands until Done")
            confirm.done()
            #expect(world.bootstrap.roadAccount?.confirm == nil)
        }
    }

    /// The row, as composed from this world's facts: the status the services' rounds leave and the record fact the
    /// bootstrap's standing faces keep (what `VariorumApp` injects).
    private static func rowFace(_ world: FirstRoundWorld, _ services: AppServices) -> SyncRowFace {
        SyncRowFace.face(
            allowsSync: services.sync.allowsSync, isConfigured: services.sync.isConfigured,
            signedIn: services.account.variorum != nil, isSyncing: services.sync.status.isSyncing,
            lastError: services.sync.status.lastError, lastErrorIsOffline: services.sync.status.lastErrorIsOffline,
            stalled: services.sync.status.pullStalled, canOpenProtection: true,
            libraryJoined: world.bootstrap.roadStanding?.syncsWithAnAccount)
    }

    /// **VX-506 — END TO END:** before the library joins, its rounds refuse for keys and the row says the not-yet (never
    /// "locked"); the act lands, the bootstrap re-reads the record fact at the landing, and the row follows the round that
    /// runs — "Synced …", with no relaunch.
    @Test func vx506_theRowSaysNotOnYetUntilTheLibraryJoins() async throws {
        try await FirstRoundWorld.run { world in
            let services = try await world.composeServices()
            try await world.settlePreActRounds(services)
            #expect(world.bootstrap.roadStanding?.syncsWithAnAccount == false, "the record names no account yet")
            let before = Self.rowFace(world, services)
            #expect(before.kind == .notOnYet, "\(before.kind)")
            #expect(SyncStatusRow.line(for: before.kind, lastSuccessAt: nil) == SyncStatusRow.notOnYetLabel)

            let confirm = try await world.turnOnSync()
            _ = await confirm.awaitFirstRound()
            await FirstRoundWorld.settle(seconds: 5) {
                world.bootstrap.roadStanding?.syncsWithAnAccount == true && services.sync.status.lastSuccessAt != nil
            }
            #expect(world.bootstrap.roadStanding?.syncsWithAnAccount == true, "the landing re-read the record fact")
            let after = Self.rowFace(world, services)
            #expect(after.kind == .idle, "\(after.kind)")
            #expect(SyncStatusRow.line(for: after.kind, lastSuccessAt: services.sync.status.lastSuccessAt).hasPrefix("Synced "))
        }
    }
}
