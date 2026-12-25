//
//  MeasuringStop.swift
//  VariorumMobile
//
//  VM-297 — THE EDITOR'S DEBUG STOP, WRITTEN DOWN AND PASSED. This file is
//  compiled into the measuring build only (`MEASURING_BUILD`, the phone target's
//  Debug configuration on the measuring branch).
//
//  `EditorAssertionSeam.handler` ends a Debug build and does nothing in an
//  optimized one, so the released app goes on where a Debug build stops. This
//  build has to go on as the released one does, or the first fault would end the
//  row that was to measure it. So it binds a handler of its own: each stop is
//  written loudly and counted by its kind, and the call returns.
//
//  TWO LAYERS, and no line of the seam changes. The seam is a task-local.
//  · THE FIRST BINDING is round the app's whole run, made by this build's own
//    `main`. Bound with no task running, it belongs to the MAIN THREAD: a callback
//    that arrives there with no task reads it, and a task made there takes a copy,
//    and so does every task made inside that one. A task made off the main thread,
//    or detached, takes none and meets the seam's own default. Every road of the
//    app's own to a stop is one the first binding reaches.
//  · THE SECOND is made by the editor's own callbacks from UIKit, each for its own
//    length (`passedHere`): should iOS ever call them from a task of its own that
//    the first does not reach, a stop inside them is passed all the same, and the
//    tasks the editor makes from there take the handler with them. Whether the
//    first reached is read before and written into the record (`reachesHere`).
//
//  The fallback canary's stop is not on the seam: it has a handler of its own,
//  which this build sets too, and it is counted apart. After it the editor is no
//  longer on TextKit 2, and the visit says so.
//
//  IN A TEST RUNNER'S HOST NOTHING IS BOUND: the hosted suites keep the default,
//  so a broken identity still ends them.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-24.)
//

#if MEASURING_BUILD

import SwiftUI

/// The measuring build's entry. `VariorumMobileApp` carries no `@main` in this build.
@main
enum MeasuringEntry {
    static func main() {
        MeasuringStop.passed { VariorumMobileApp.main() }
    }
}

@MainActor
enum MeasuringStop {
    /// How many stops were gone past, by kind. The desync recovery runs in an optimized build too. The identity audit
    /// does not: it is a witness, and it repairs nothing. A stop is not a count of block crossings.
    nonisolated struct Counts: Equatable, Sendable {
        var desyncRecoveries = 0
        var identityAudits = 0
        var others = 0
        /// Left TextKit 2. Not a stop of the seam's, so not in `all`.
        var fallbacks = 0

        var all: Int { desyncRecoveries + identityAudits + others }

        mutating func add(_ kind: MeasuringStopped.Kind) {
            switch kind {
            case .desyncRecovery: desyncRecoveries += 1
            case .identityAudit: identityAudits += 1
            case .other: others += 1
            case .fallback: fallbacks += 1
            }
        }
    }

    /// This process's.
    private(set) static var counts = Counts()

    /// Whether the code that asks stands where the FIRST binding reaches. Bound together with it and never by the second,
    /// so it goes on telling of the first from inside the second.
    @TaskLocal static var reachesHere = false

    /// TESTS ONLY: gives the second layer its handler in a test runner's host, where it is otherwise inert.
    @TaskLocal static var standsInForTheApp = false

    private static let isTheApp = AppBootstrap.Launch.thisProcess == .app
    private static let handler: @Sendable @MainActor (String, StaticString, UInt) -> Void = { message, file, line in
        note(message, file: file, line: line)
    }

    /// The first binding: runs the app with every stop passed. In a test runner's host it only runs it.
    static func passed(_ run: () -> Void) {
        guard isTheApp else { return run() }
        MobileFallbackCanary.assertionHandler = { noteFallback($0) }
        EditorAssertionSeam.$handler.withValue(handler) {
            $reachesHere.withValue(true) { run() }
        }
    }

    /// The second: runs one of the editor's callbacks from UIKit with every stop passed.
    static func passedHere<T>(_ callback: () -> T) -> T {
        guard isTheApp || standsInForTheApp else { return callback() }
        return EditorAssertionSeam.$handler.withValue(handler) { callback() }
    }

    /// The sentence `MobileEditorViewModel.desyncRecovery` fires. It has no name of its own there; the hosted suite
    /// `MeasuringStopTests` holds the two together.
    static let desyncSentence = "mobile editor surface desynced from the block index"

    /// The handler: one loud line for each stop, with which one it was, where it was fired, and the counts so far; and the
    /// same into the record of the note it stands in, on the disk before the call returns.
    static func note(_ message: String, file: StaticString, line: UInt) {
        let kind: MeasuringStopped.Kind
        let name: String
        switch message {
        case desyncSentence: (kind, name) = (.desyncRecovery, "the desync recovery")
        case IdentityProjectionAudit.failureMessage: (kind, name) = (.identityAudit, "the identity audit")
        default: (kind, name) = (.other(message), "\"\(message)\"")
        }
        counts.add(kind)
        MeasuringLog.shout(
            "editor stop \(counts.all), passed: \(name), at \(file):\(line); so far: \(MeasuringWords.told(counts))")
        MeasuringRecord.current.stopped(kind, at: "\(file):\(line)")
    }

    /// The canary's handler. Its sentence says which checkpoint found the page no longer on TextKit 2.
    static func noteFallback(_ message: String) {
        counts.add(.fallback)
        MeasuringLog.shout("editor stop, passed: the fallback canary, \(counts.fallbacks) so far: \(message)")
        MeasuringRecord.current.fellBack(message)
    }
}

#endif
