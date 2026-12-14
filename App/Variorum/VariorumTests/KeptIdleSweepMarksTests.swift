//
//  KeptIdleSweepMarksTests.swift
//  VariorumTests
//
//  `.keptIdleSweepMarks` leaves both idle-commit sweep marks as it found them
//  (`KeptIdleSweepMarks.swift`). A pin that moves a mark plants known values in the app's own
//  domain first, runs the trait's scope by hand around a body that moves the marks, reads the
//  marks after the scope, and puts the values it found before planting back in its own `defer` —
//  so a red leaves the domain as the pin found it too.
//

import Dependencies
import Foundation
import Testing
@testable import Variorum
import VariorumCore

@Suite("The idle-commit sweep's marks are left as a test found them", .serialized)
struct KeptIdleSweepMarksTests {
    private static let realKey = IdleCommitScheduler.markDefaultsKey(for: .real)
    private static let devKey = IdleCommitScheduler.markDefaultsKey(for: .dev)
    /// An old mark, so a sweep at any later clock writes past it.
    private static let planted = "2000-01-01T00:00:00.000Z"

    /// The marks' values now (nil = absent).
    private static func marks() -> [String: String?] {
        Dictionary(uniqueKeysWithValues: KeptIdleSweepMarks.keys.map { ($0, UserDefaults.standard.string(forKey: $0)) })
    }

    /// Puts `found` back by plain writes, only where a value differs — the pin's own net,
    /// independent of the trait.
    private static func restore(_ found: [String: String?]) {
        for (key, value) in found where UserDefaults.standard.string(forKey: key) != value {
            if let value { UserDefaults.standard.set(value, forKey: key) }
            else { UserDefaults.standard.removeObject(forKey: key) }
        }
    }

    private static func plant() {
        for key in KeptIdleSweepMarks.keys { UserDefaults.standard.set(planted, forKey: key) }
    }

    /// One sweep with the scheduler's DEFAULT persistence (the app's own domain) over an empty
    /// store, its clock far past any mark: it writes its cutoff.
    @MainActor private static func sweep(_ variant: AppDatabase.StoreVariant) async throws {
        let db = try AppDatabase.inMemory()
        let session = withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1320))
        } operation: { @MainActor in
            AppSession(database: db)
        }
        let scheduler = IdleCommitScheduler(
            database: db, runner: session.runner, storeVariant: variant,
            now: { Date(timeIntervalSince1970: 4_102_444_800) })
        await scheduler.sweepNow()
    }

    @Test func theTraitNamesEveryVariantsMark() {
        #expect(Set(KeptIdleSweepMarks.keys) == ["IdleCommitSweepMark.Variorum", "IdleCommitSweepMark.Variorum-dev"],
                "\(KeptIdleSweepMarks.keys)")
    }

    /// The writer itself, inside the scope: the real variant's sweep writes its mark, the dev
    /// variant's mark is removed (as `IdleSweepMarkTests` removes both); after the scope both are
    /// the planted values.
    @Test func aSweepInsideTheScopeLeavesBothMarksAsFound() async throws {
        let found = Self.marks()
        defer { Self.restore(found) }
        Self.plant()
        let test = try #require(Test.current, "premise: a test is running")
        try await KeptIdleSweepMarks().provideScope(for: test, testCase: nil) {
            try await Self.sweep(.real)
            #expect(UserDefaults.standard.string(forKey: Self.realKey) != Self.planted,
                    "premise: the sweep wrote the real variant's mark")
            UserDefaults.standard.removeObject(forKey: Self.devKey)
        }
        #expect(UserDefaults.standard.string(forKey: Self.realKey) == Self.planted,
                "the real variant's mark is as found: \(String(describing: UserDefaults.standard.string(forKey: Self.realKey)))")
        #expect(UserDefaults.standard.string(forKey: Self.devKey) == Self.planted,
                "the dev variant's mark is as found: \(String(describing: UserDefaults.standard.string(forKey: Self.devKey)))")
    }

    /// The guard's decision: kept inside a scope of the trait and in a task the test starts, and
    /// nowhere else.
    @Test func theMarksAreKeptOnlyInsideAScope() async throws {
        #expect(!KeptIdleSweepMarks.keeping, "outside every scope the marks are not kept")
        let test = try #require(Test.current, "premise: a test is running")
        try await KeptIdleSweepMarks().provideScope(for: test, testCase: nil) {
            #expect(KeptIdleSweepMarks.keeping, "inside its scope the marks are kept")
            let started = await Task { KeptIdleSweepMarks.keeping }.value
            #expect(started, "a task the test starts is inside the scope too")
        }
        #expect(!KeptIdleSweepMarks.keeping, "after the scope they are not kept")
    }

    /// The check of the guard itself: called outside every scope of the trait, it records one
    /// issue in its own words. The known issue is matched on those words, so this pin is green
    /// exactly when the guard records that issue, and red when it records none (a known issue
    /// that never comes fails the test).
    @Test func theGuardRecordsAnIssueOutsideTheTrait() {
        #expect(!KeptIdleSweepMarks.keeping, "premise: outside every scope the marks are not kept")
        withKnownIssue("the guard, called outside the trait, records its issue") {
            KeptIdleSweepMarks.expectKept()
        } matching: { issue in
            issue.comments.contains { $0.rawValue.contains("outside `.keptIdleSweepMarks`") }
        }
    }

    /// A write already queued on the main actor when the test's body returns — a sweep's
    /// continuation after a read that returned before `stop()` — lands before the put-back. The
    /// queued block holds the main thread 200 ms before it writes, so without the scope's hop
    /// through the main actor the put-back runs first and the write stays.
    @Test func aWriteQueuedOnTheMainActorLandsBeforeThePutBack() async throws {
        let found = Self.marks()
        defer { Self.restore(found) }
        Self.plant()
        let test = try #require(Test.current, "premise: a test is running")
        try await KeptIdleSweepMarks().provideScope(for: test, testCase: nil) {
            DispatchQueue.main.async {
                Thread.sleep(forTimeInterval: 0.2)
                UserDefaults.standard.set("queued", forKey: Self.realKey)
            }
        }
        await MainActor.run {}
        #expect(UserDefaults.standard.string(forKey: Self.realKey) == Self.planted,
                "the queued write landed before the put-back: \(String(describing: UserDefaults.standard.string(forKey: Self.realKey)))")
    }
}
