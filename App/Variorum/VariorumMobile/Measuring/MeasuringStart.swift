//
//  MeasuringStart.swift
//  VariorumMobile
//
//  VM-297 — THE MEASURING BUILD'S START. This file is compiled into the
//  measuring build only (`MEASURING_BUILD`, the phone target's Debug
//  configuration on the measuring branch). It hands the app's entry a bootstrap
//  over a made-up library of this app's own, with nothing that leaves the
//  device: `notes/plans/vm-297-phone-editor-measuring-build.md`, D-1 (Road A).
//  The first thing it does is put up the fence that refuses every request
//  (`MeasuringFence`), before any client of the app's is made.
//
//  IT CHANGES NO PROTECTION CODE. Everything here goes through doors the
//  protection code already has:
//  · `ProtectionSystem`'s own initializer, handed an Apple-keys leaf that keeps
//    its keys in memory (this build's entitlements list no shared keychain
//    group, and a creation whose Apple key is refused creates nothing) and the
//    unreachable vault leaf, so the protection core has no road to a server;
//  · `AppBootstrap(testStoreURL:protectionRoad:)`, the initializer that takes a
//    composed system. It fixes the dev store and never asks `StoreLocation`, so
//    the opt-in that opens the real store has no effect here; its sign-in is
//    kept in memory and starts empty.
//  The key file, the custody item and the memory item are made by the app's own
//  leaves, in this app's own container and its own keychain group.
//
//  THE TWO INSTALLS HAPPEN INSIDE THE OPEN. That initializer skips installing
//  the open database and the owner identity, which the app does the moment a
//  library opens and before it builds its session. Here they are made by the
//  opener itself, before it hands the library back: the bootstrap cannot reach
//  `.ready` without that value, so no session, no `Operations` and no screen of
//  the shell can exist before the installs (D-4 (b)).
//

#if MEASURING_BUILD

import Foundation
import Synchronization
import VariorumCore

// MARK: - The start

@MainActor
enum MeasuringStart {
    /// The app entry's bootstrap. In a test runner's host it is the app's own inert one (`AppBootstrap.Launch`) with the
    /// fence up and nothing else of this build's running: the hosted suites send no request through the shared session, so
    /// they meet the host they meet in every other build.
    static func bootstrap() -> AppBootstrap {
        MeasuringFence.putUp()
        guard AppBootstrap.Launch.thisProcess == .app else { return AppBootstrap() }
        MeasuringFence.checkItself()
        MeasuringMark.putUp()
        MeasuringRecord.shared.watchTheAppLeave()
        MeasuringRecord.shared.readTheTable()
        MeasuringRecord.shared.tellTheMark()
        let storeURL: URL
        do {
            storeURL = try AppDatabase.defaultStoreURL(variant: .dev)
        } catch {
            // No Application Support folder in the app's own container. Never `AppBootstrap()` instead: that start
            // writes an Apple key to iCloud Keychain.
            fatalError("The measuring build found no folder of its own to keep a library in")
        }
        let scope = AppDatabase.StoreVariant.dev.rawValue
        let system = ProtectionSystem(
            scope: scope, places: ProtectionPlaces(slot: storeURL), syncKeys: KeychainSyncKeysLeaf(scope: scope),
            apple: MeasuringAppleKeysLeaf(), vault: UnreachableVaultLeaf())
        let opener = MeasuringLibraryOpener(storeURL: storeURL, scope: scope)
        let bootstrap = AppBootstrap(
            testStoreURL: storeURL,
            protectionRoad: ProtectionRoadTestHarness(system: system, open: { key in opener.open(key) }))
        #if targetEnvironment(simulator)
        MeasuringRehearsal.follow(bootstrap)
        #endif
        return bootstrap
    }
}

// MARK: - The Apple keys, in memory

/// **The measuring build's Apple keys: held by this process and written nowhere.** They end with the process, so the
/// library opens at the next launch by the on-device item (CastleRules rule 8), and that open makes a fresh key here.
/// The contract is `AppleKeysLeaf`'s: a key is added under its own id, stamped with its library, and never replaced.
nonisolated final class MeasuringAppleKeysLeaf: AppleKeysLeaf, @unchecked Sendable {
    private struct Held {
        let key: AppleKeyMaterial
        let libraryID: String
    }

    private let lock = NSLock()
    private var held: [String: Held] = [:]

    func readableAppleKeyIDs() throws -> Set<String> {
        lock.withLock { Set(held.keys) }
    }

    func readAppleKey(id: String) throws -> AppleKeyMaterial? {
        lock.withLock { held[id]?.key }
    }

    func addAppleKey(_ key: AppleKeyMaterial, libraryID: String) throws {
        lock.withLock {
            if held[key.id] == nil { held[key.id] = Held(key: key, libraryID: libraryID) }
        }
    }

    func deleteAppleKey(id: String) throws {
        lock.withLock { held[id] = nil }
    }

    func appleKeyIDs(ofLibrary libraryID: String) throws -> Set<String> {
        lock.withLock { Set(held.filter { $0.value.libraryID == libraryID }.keys) }
    }
}

// MARK: - The opener

/// **The store's open, and the two installs.** The bootstrap's road runs it off the main actor with the key in hand, at
/// the first open and again after a lock or a re-keying act.
nonisolated final class MeasuringLibraryOpener: Sendable {
    private let storeURL: URL
    private let scope: String
    private let installed = Mutex(false)

    init(storeURL: URL, scope: String) {
        self.storeURL = storeURL
        self.scope = scope
    }

    /// `AppBootstrap`'s own store open (`openStoreOffMain`), typed again because that function is private: the folder's
    /// protection class first, then the one core call with the road's key.
    func open(_ key: StoreKey) -> Result<AppDatabase, AppDatabase.StoreOpenError> {
        prepareStoreDirectoryProtection()
        do {
            return .success(handOn(try AppDatabase.openStore(at: storeURL, custody: .inMemory(initial: key))))
        } catch let error as AppDatabase.StoreOpenError {
            return .failure(error)
        } catch {
            // `openStore` throws only `StoreOpenError`; this arm closes the switch.
            return .failure(AppDatabase.StoreOpenError(
                storePath: storeURL.path, reason: "The library could not be opened."))
        }
    }

    /// What the bootstrap is given. The FIRST library opened is installed as the app's ambient database through its
    /// rebindable view, with the owner identity beside it, and that view is handed on: wrapping a view again returns the
    /// same view and binding (`AppDatabase.asRebindable`), so the bootstrap keeps the one lock-and-adopt handle over
    /// the pool that was installed. A LATER open hands on the direct store, which is what that handle adopts
    /// (`StoreBinding.adopt` refuses a view); an install is made once in a process.
    private func handOn(_ opened: AppDatabase) -> AppDatabase {
        installed.withLock { done in
            guard !done else { return opened }
            let view = opened.asRebindable().view
            AppDatabase.install(view)
            // The app's own closure, a keychain READ at each mint. Nobody signs in to this build, so it answers nil; it
            // is kept because it is part of what a mint costs in the app this build stands in for.
            let scope = scope
            OwnerIdentity.install(OwnerIdentity {
                KeychainAuthStorage.load(service: KeychainAuthStorage.variorumService, scope: scope)?.userID
            })
            done = true
            MeasuringLog.say("start: the database and the owner identity are installed; the library is handed on")
            return view
        }
    }

    /// A faithful copy of `AppBootstrap.swift`'s private `prepareStoreDirectoryProtection`, and the two MUST STAY IN
    /// STEP: iOS gives a file its folder's protection class when the file is created, so the class set here is the class
    /// of the store and its sidecars. A different class here would let the measuring build's library open, wait or refuse
    /// at moments the app's own does not, and its timings would then be read as the app's.
    private func prepareStoreDirectoryProtection() {
        let directory = storeURL.deletingLastPathComponent()
        let protection: [FileAttributeKey: Any] =
            [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication]
        try? FileManager.default.createDirectory(
            at: directory, withIntermediateDirectories: true, attributes: protection)
        // An existing folder keeps the class asserted, so files made from now on inherit it.
        try? FileManager.default.setAttributes(protection, ofItemAtPath: directory.path)
    }
}

#endif
