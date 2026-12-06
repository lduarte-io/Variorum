//
//  zzzActiveHostCloseTests.swift
//  VariorumTests
//
//  The active-host road's CLOSE — the last suite of every hosted run. Its file name puts it last
//  (lower case sorts after every upper-case name, the `ZZ…` throwaway probes included; the order
//  rule is in `AAAActiveHostHoldTests.swift`'s header), and
//  `theClosesFileSortsAfterEveryOtherSourceFileOfTheTarget` fails, naming the file, the day
//  another file sorts after this one.
//
//  A run that does not ask passes through here doing nothing. A run that asked for an active app
//  is judged here: it passes only if the hold saw this very process become active and the app is
//  active now with no resign in between. The record is printed either way — how long the app was
//  active, every resign with its time and the app that was frontmost at that moment. A run asked
//  to be active that was not active throughout is never a pass.
//

import AppKit
import Foundation
import Testing

@MainActor
@Suite("The active-host road's close — the last suite of every hosted run", .serialized)
struct ActiveHostCloseTests {
    /// With no request: nothing. With one: the verdict on the whole run's activity, from the
    /// hold's record — every way it can fail says which.
    @Test func aRunAskedToBeActiveWasActiveFromTheHoldToHere() {
        guard ActiveHostRoad.requested else { return }
        let pid = getpid()
        guard let record = ActiveHostRoad.record else {
            ActiveHostRoad.say("CLOSE FAILED pid=\(pid) — no hold ran in this host process")
            Issue.record("this run was asked to run in an active app, and no hold ran in this host process (pid \(pid)): a host restarted after an unexpected exit, or a selection without ActiveHostHoldTests — nothing shows this app was active")
            return
        }
        guard let activeAt = record.activeAt else {
            ActiveHostRoad.say("CLOSE FAILED pid=\(pid) — the app never became active at the hold")
            Issue.record("this run was asked to run in an active app and the app never became active at the hold (pid \(record.pid) waited \(record.waitedMilliseconds) ms)")
            return
        }
        let now = Date()
        let resigns = record.events.filter(\.isResign)
        let front = ActiveHostRoad.describe(NSWorkspace.shared.frontmostApplication)
        ActiveHostRoad.say("CLOSE pid=\(pid) active since \(ActiveHostRoad.stamp(activeAt)) (\(Int(now.timeIntervalSince(activeAt))) s); "
            + "\(record.events.count) event(s), \(resigns.count) resign(s); active now: \(NSApp.isActive); frontmost: \(front); "
            + "key window: \(ActiveHostRoad.keyWindowLine())")
        for event in record.events {
            ActiveHostRoad.say("CLOSE RECORD \(ActiveHostRoad.stamp(event.at)) (+\(Int(event.at.timeIntervalSince(activeAt))) s) \(event.what); frontmost: \(event.frontmost)")
        }
        let resignLines = resigns.map { "\(ActiveHostRoad.stamp($0.at)) (frontmost: \($0.frontmost))" }
        #expect(resigns.isEmpty,
                "this run was asked to run in an active app and the app resigned active \(resigns.count) time(s) between the hold and the close: \(resignLines)")
        #expect(NSApp.isActive,
                "this run was asked to run in an active app and the app is not active at the close; the frontmost app is \(front)")
    }

    /// The close judges the whole run only because its file name sorts last; a file that sorts
    /// after it would run its suites after the verdict, unjudged.
    @Test func theClosesFileSortsAfterEveryOtherSourceFileOfTheTarget() {
        let listing = ActiveHostRoad.targetSourceFileNames(beside: #filePath)
        #expect(listing.names.contains(listing.mine) && listing.names.count > 1,
                "the close could not list the target's sources at \(listing.folder): it read \(listing.names.count) Swift file(s)")
        let after = listing.names.reversed().prefix { $0 != listing.mine }
        #expect(after.isEmpty,
                "these source files sort after \(listing.mine), so their suites would run after the active-host close: \(Array(after.reversed())) — rename them to sort before it")
    }
}
