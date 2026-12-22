//
//  KeptDefaultsTests.swift
//  VariorumTests
//
//  `.keptDefaults` leaves a domain as it found it (`KeptDefaults.swift`). Each pin runs the
//  trait's scope over a body that adds a key, changes one and removes one, and reads the domain
//  after the scope: exactly as it was before, on the throw path too; and a domain the body left
//  alone is never written. The scratch suites have fixed names, emptied in and out, so the pins
//  add no file to the container per run.
//

import Foundation
import Testing

@Suite("A test leaves a defaults domain as it found it", .serialized)
struct KeptDefaultsTests {
    private static let scratchName = "io.lduarte.Variorum.vx1320-pins.kept"
    /// A key of the app's own domain only this suite names (removed in and out).
    private static let ownDomainEntry = "vx1320-pins.kept-defaults"

    private func emptied() throws -> UserDefaults {
        let suite = try #require(UserDefaults(suiteName: Self.scratchName))
        suite.removePersistentDomain(forName: Self.scratchName)
        return suite
    }

    private func forget() {
        UserDefaults(suiteName: Self.scratchName)?.removePersistentDomain(forName: Self.scratchName)
        UserDefaults.standard.removeObject(forKey: Self.ownDomainEntry)
    }

    private func persisted() -> NSDictionary {
        (UserDefaults.standard.persistentDomain(forName: Self.scratchName) ?? [:]) as NSDictionary
    }

    /// The body every pin runs inside the scope: one key added, one changed, one removed.
    private static func disturb() {
        let suite = UserDefaults(suiteName: scratchName)
        suite?.set(3, forKey: "added")
        suite?.set("after", forKey: "changed")
        suite?.removeObject(forKey: "removed")
    }

    @Test func aSuiteIsLeftAsItWasFound() async throws {
        let suite = try emptied()
        defer { forget() }
        suite.set(1, forKey: "kept")
        suite.set("before", forKey: "changed")
        suite.set(2, forKey: "removed")
        let before = persisted()
        let test = try #require(Test.current, "premise: a test is running")
        try await KeptDefaults(domain: Self.scratchName, keys: nil).provideScope(for: test, testCase: nil) {
            Self.disturb()
            #expect(UserDefaults.standard.persistentDomain(forName: Self.scratchName)?["added"] != nil,
                    "premise: the body's writes reached the domain")
        }
        #expect(persisted() == before, "the suite is as it was found: \(persisted()) against \(before)")
    }

    @Test func aTestThatThrowsLeavesTheSuiteAsItWasFoundAndItsErrorStands() async throws {
        struct Thrown: Error {}
        let suite = try emptied()
        defer { forget() }
        suite.set("before", forKey: "changed")
        suite.set(2, forKey: "removed")
        let before = persisted()
        let test = try #require(Test.current, "premise: a test is running")
        await #expect(throws: Thrown.self, "the scope rethrows the test's own error") {
            try await KeptDefaults(domain: Self.scratchName, keys: nil).provideScope(for: test, testCase: nil) {
                Self.disturb()
                throw Thrown()
            }
        }
        #expect(persisted() == before, "the suite is as it was found: \(persisted()) against \(before)")
    }

    /// Named keys are kept and every other key is the test's own: a key outside the list keeps
    /// what the body wrote.
    @Test func onlyTheNamedKeysAreKept() async throws {
        let suite = try emptied()
        defer { forget() }
        suite.set("before", forKey: "changed")
        suite.set(2, forKey: "removed")
        let test = try #require(Test.current, "premise: a test is running")
        try await KeptDefaults(domain: Self.scratchName, keys: { ["added", "changed", "removed"] })
            .provideScope(for: test, testCase: nil) {
                Self.disturb()
                UserDefaults(suiteName: Self.scratchName)?.set("the body's", forKey: "unnamed")
            }
        #expect(persisted() == ["changed": "before", "removed": 2, "unnamed": "the body's"] as NSDictionary,
                "the named keys as found, the unnamed one as the body left it: \(persisted())")
    }

    /// The guard a road into a fixed suite calls: the suite is kept inside a scope of the trait
    /// for it, in the tasks the test starts too, and nowhere else.
    @Test func aSuiteIsKeptOnlyInsideAScopeForIt() async throws {
        defer { forget() }
        #expect(!KeptDefaults.isKept(suite: Self.scratchName), "outside every scope the suite is not kept")
        let test = try #require(Test.current, "premise: a test is running")
        try await KeptDefaults(domain: Self.scratchName, keys: nil).provideScope(for: test, testCase: nil) {
            #expect(KeptDefaults.isKept(suite: Self.scratchName), "inside its scope the suite is kept")
            #expect(!KeptDefaults.isKept(suite: Self.scratchName + ".other"), "and no other suite is")
            let started = await Task { KeptDefaults.isKept(suite: Self.scratchName) }.value
            #expect(started, "a task the test starts is inside the scope too")
        }
        #expect(!KeptDefaults.isKept(suite: Self.scratchName), "after the scope it is not kept")
    }

    /// The check of the guard itself: called outside every scope of the trait for the suite, it
    /// records one issue naming the suite in its own words. The known issue is matched on those
    /// words, so this pin is green exactly when the guard records that issue, and red when it
    /// records none (a known issue that never comes fails the test).
    @Test func theGuardRecordsAnIssueOutsideTheTrait() {
        #expect(!KeptDefaults.isKept(suite: Self.scratchName), "premise: outside every scope the suite is not kept")
        withKnownIssue("the guard, called outside the trait, records its issue") {
            KeptDefaults.expectKept(suite: Self.scratchName)
        } matching: { issue in
            issue.comments.contains {
                $0.rawValue.contains("`\(Self.scratchName)` outside `.keptDefaults(suite:)` for it")
            }
        }
    }

    /// The app's own domain (`UserDefaults.standard`): a key the test added is gone after it, and
    /// a value it changed is put back.
    @Test func theAppsOwnDomainKeepsTheNamedKeys() async throws {
        defer { forget() }
        UserDefaults.standard.removeObject(forKey: Self.ownDomainEntry)
        let test = try #require(Test.current, "premise: a test is running")
        let kept = KeptDefaults(domain: nil, keys: { [Self.ownDomainEntry] })
        try await kept.provideScope(for: test, testCase: nil) {
            UserDefaults.standard.set(5, forKey: Self.ownDomainEntry)
        }
        let own = KeptDefaults.name(nil)
        try #require(!own.isEmpty, "premise: the host names its own domain")
        #expect(UserDefaults.standard.persistentDomain(forName: own)?[Self.ownDomainEntry] == nil,
                "a key the test added to the app's domain is gone")
        UserDefaults.standard.set("found", forKey: Self.ownDomainEntry)
        try await kept.provideScope(for: test, testCase: nil) {
            UserDefaults.standard.set("changed", forKey: Self.ownDomainEntry)
        }
        #expect(UserDefaults.standard.persistentDomain(forName: own)?[Self.ownDomainEntry] as? String == "found",
                "a value the test changed in the app's domain is put back")
    }
}
