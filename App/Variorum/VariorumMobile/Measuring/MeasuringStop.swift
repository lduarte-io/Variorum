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
//  THE BINDING IS ROUND THE APP'S WHOLE RUN, made by this build's own `main`, and
//  no line of the seam changes. The seam is a task-local. Bound with no task
//  running, it belongs to the MAIN THREAD: a callback that arrives there with no
//  task reads it, and a task made there takes a copy, and so does every task made
//  inside that one. A task made off the main thread, or detached, takes none and
//  meets the seam's own default. (`notes/plans/vm-297-phone-editor-measuring-build.md`,
//  session B1a, which lists the roads a real stop arrives by.)
//
//  IN A TEST RUNNER'S HOST NOTHING IS BOUND: the hosted suites keep the default,
//  so a broken identity still ends them.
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
    /// How many stops this process has gone past, by kind. The desync recovery runs in an optimized build too. The
    /// identity audit does not: it is a witness, and it repairs nothing. A stop is not a count of block crossings.
    struct Counts: Equatable {
        var desyncRecoveries = 0
        var identityAudits = 0
        var others = 0

        var all: Int { desyncRecoveries + identityAudits + others }
    }

    private(set) static var counts = Counts()

    /// Whether the code that asks stands where the binding reaches. Bound together with the handler and read by the
    /// simulator's check, which says it before it fires: where this is false the seam still has its own default.
    @TaskLocal static var reachesHere = false

    /// Runs the app with every stop passed. In a test runner's host it only runs it.
    static func passed(_ run: () -> Void) {
        guard AppBootstrap.Launch.thisProcess == .app else { return run() }
        EditorAssertionSeam.$handler.withValue({ message, file, line in note(message, file: file, line: line) }) {
            $reachesHere.withValue(true) { run() }
        }
    }

    /// The sentence `MobileEditorViewModel.desyncRecovery` fires. It has no name of its own there; the hosted suite
    /// `MeasuringStopTests` holds the two together.
    static let desyncSentence = "mobile editor surface desynced from the block index"

    /// The handler: one loud line for each stop, with which one it was, where it was fired, and the counts so far.
    static func note(_ message: String, file: StaticString, line: UInt) {
        let kind: String
        switch message {
        case desyncSentence:
            counts.desyncRecoveries += 1
            kind = "the desync recovery"
        case IdentityProjectionAudit.failureMessage:
            counts.identityAudits += 1
            kind = "the identity audit"
        default:
            counts.others += 1
            kind = "\"\(message)\""
        }
        MeasuringLog.shout(
            "editor stop \(counts.all), passed: \(kind), at \(file):\(line); so far: desync recovery "
                + "\(counts.desyncRecoveries), identity audit \(counts.identityAudits), other \(counts.others)")
    }
}

#endif
