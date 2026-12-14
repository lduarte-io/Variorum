//
//  KeptDefaults.swift
//  VariorumTests
//
//  `.keptDefaults(…)`: a test leaves a defaults domain as it found it. The test host IS the Debug
//  app, so what a test writes into the app's own domain, or into a fixed-name suite in the app's
//  container, stays there for the app and for every later run.
//
//  Around each test function (and each case of a parameterized one) the trait reads the domain's
//  PERSISTENT values — every key of a suite, or the named keys of the app's own domain — and when
//  the test ends, the throw path included, it puts back every value that changed and removes
//  every key that was added. It reads the persistent domain only, never the registration or
//  global domains a plain read falls through to, so it never writes a key that was not there; and
//  it writes nothing when nothing changed. Like the hosted run, it assumes one test at a time in
//  a host.
//
//  A road that writes there guards itself: the code that mints a test bootstrap (whose reminder
//  ledger the app points at `PassphraseReminderLedger.testSuiteName`) or writes that suite by name
//  calls `KeptDefaults.expectKept(suite:)`, which fails the running test by name unless a scope of
//  the trait keeps that suite — so a suite that writes it without the trait is caught where it
//  writes, however many helpers stand between. A road that only reads it is not guarded.
//

import Foundation
import Testing

/// `@Suite(…, .keptDefaults(suite:))` / `.keptDefaults(appKeys:)`. Recursive: a suite's nested
/// suites carry it too.
struct KeptDefaults: TestTrait, SuiteTrait, TestScoping {
    /// The domain's name; nil is the app's own (`UserDefaults.standard`'s persistent domain).
    let domain: String?
    /// The keys kept, read on the main actor; nil keeps every key of the domain.
    let keys: (@MainActor @Sendable () -> [String])?

    var isRecursive: Bool { true }

    /// The domains the running test's scopes keep: true in the task running inside a scope and
    /// in the tasks it starts.
    @TaskLocal static var keeping: Set<String> = []

    /// Whether the running test keeps the suite `name`.
    static func isKept(suite name: String) -> Bool { keeping.contains(name) }

    /// Fails the running test, by name, unless it keeps the suite `name`.
    static func expectKept(suite name: String, sourceLocation: SourceLocation = #_sourceLocation) {
        guard !isKept(suite: name) else { return }
        Issue.record(Comment(rawValue: """
            this test reaches the defaults suite `\(name)` outside `.keptDefaults(suite:)` for it, \
            so what it writes there stays for every later run: put the trait on its suite
            """), sourceLocation: sourceLocation)
    }

    func provideScope(
        for test: Test, testCase: Test.Case?,
        performing function: @concurrent @Sendable () async throws -> Void
    ) async throws {
        let named = await MainActor.run { keys?() }
        let name = Self.name(domain)
        let found = Self.persisted(name, keys: named)
        do {
            try await Self.$keeping.withValue(Self.keeping.union([name])) { try await function() }
        } catch {
            Self.putBack(found, in: name, ownDomain: domain == nil, keys: named)
            throw error
        }
        Self.putBack(found, in: name, ownDomain: domain == nil, keys: named)
    }

    static func name(_ domain: String?) -> String {
        domain ?? Bundle.main.bundleIdentifier ?? ""
    }

    /// The domain's persistent values now — of `keys` only, when named.
    static func persisted(_ name: String, keys: [String]?) -> [String: Any] {
        let all = UserDefaults.standard.persistentDomain(forName: name) ?? [:]
        guard let keys else { return all }
        return all.filter { keys.contains($0.key) }
    }

    /// Every value that differs from `found` put back, every key `found` did not hold removed.
    static func putBack(_ found: [String: Any], in name: String, ownDomain: Bool, keys: [String]?) {
        guard let defaults = ownDomain ? UserDefaults.standard : UserDefaults(suiteName: name) else { return }
        let now = persisted(name, keys: keys)
        for key in Set(found.keys).union(now.keys) {
            switch (found[key], now[key]) {
            case (nil, _):
                defaults.removeObject(forKey: key)
            case (let old?, let new):
                if let new, (old as AnyObject).isEqual(new) { continue }
                defaults.set(old, forKey: key)
            }
        }
    }
}

extension Trait where Self == KeptDefaults {
    /// Every key of the defaults suite `name` is left as the test found it.
    static func keptDefaults(suite name: String) -> Self { Self(domain: name, keys: nil) }

    /// The named keys of the app's own defaults domain are left as the test found them. `keys` is
    /// read on the main actor, so a suite can name the product's own key constants.
    static func keptDefaults(appKeys keys: @escaping @MainActor @Sendable () -> [String]) -> Self {
        Self(domain: nil, keys: keys)
    }
}
