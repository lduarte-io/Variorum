//
//  KeptIdleSweepMarks.swift
//  VariorumTests
//
//  `.keptIdleSweepMarks`: a test that composes the app's services leaves the idle-commit sweep's
//  marks as it found them. `AppServices.start()` launches the sweep, whose low-water mark
//  (`IdleCommitScheduler.markDefaultsKey(for:)`, one per store variant) is written into
//  `UserDefaults.standard` — in the test host, the Debug app's own domain, where the dev variant's
//  mark is the Debug app's live one. The trait is `.keptDefaults(appKeys:)` naming both marks,
//  plus a scope the guard reads.
//
//  The guard: every place in this target that composes `AppServices`, or a scheduler with its
//  default persistence, calls `KeptIdleSweepMarks.expectKept()` first, which fails the running
//  test by name unless its suite carries the trait.
//
//  The sweep runs on the main actor and suspends at its store reads; `stop()` cancels it, and a
//  cancelled read throws before or while it runs, so after `stop()` a sweep writes only from a
//  read that had already returned — its continuation queued on the main actor. The scope ends
//  with one hop through the main actor before the put-back, so a continuation queued before the
//  hop has run (and written) by then.
//

import Foundation
import Testing
@testable import Variorum
import VariorumCore

/// `@Suite(…, .keptIdleSweepMarks)`. Recursive: a suite's nested suites carry it too.
struct KeptIdleSweepMarks: TestTrait, SuiteTrait, TestScoping {
    var isRecursive: Bool { true }

    /// Every store variant's mark: a test composes either.
    static var keys: [String] {
        AppDatabase.StoreVariant.allCases.map { IdleCommitScheduler.markDefaultsKey(for: $0) }
    }

    /// True in the task running inside a scope of the trait and in the tasks it starts.
    @TaskLocal static var keeping = false

    /// Fails the running test, by name, unless its suite keeps the marks.
    static func expectKept(sourceLocation: SourceLocation = #_sourceLocation) {
        guard !keeping else { return }
        Issue.record(Comment(rawValue: """
            this test composes the app's services (or a sweep with its default persistence) outside \
            `.keptIdleSweepMarks`, so the idle-commit sweep's mark it writes stays in the Debug app's \
            own defaults: put the trait on its suite
            """), sourceLocation: sourceLocation)
    }

    func provideScope(
        for test: Test, testCase: Test.Case?,
        performing function: @concurrent @Sendable () async throws -> Void
    ) async throws {
        try await KeptDefaults(domain: nil, keys: { Self.keys }).provideScope(for: test, testCase: testCase) {
            do {
                try await Self.$keeping.withValue(true) { try await function() }
            } catch {
                await MainActor.run {}
                throw error
            }
            await MainActor.run {}
        }
    }
}

extension Trait where Self == KeptIdleSweepMarks {
    /// Both idle-commit sweep marks in the app's own defaults are left as the test found them.
    static var keptIdleSweepMarks: Self { Self() }
}
