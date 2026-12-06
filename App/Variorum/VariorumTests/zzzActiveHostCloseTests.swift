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
//  is judged here (`ActiveHostRoad.judge`): it passes only if the hold saw this very process
//  become active, nothing counted happened since — a real resign, another app taking the front —
//  and the app is active and frontmost now. The record is printed either way — how long the app
//  was active and every event with its time and the app that was frontmost at that moment, a
//  POSTED resign written down beside the counted ones. A run asked to be active that was not
//  active throughout is never a pass.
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
        let events = record.recorder?.events ?? []
        let activeNow = NSApp.isActive
        let front = ActiveHostRoad.frontmost()
        let failures = ActiveHostRoad.judge(events: events, activeNow: activeNow, frontNow: front, pid: pid)
        func count(_ kind: ActiveHostRoad.Recorder.Kind) -> Int { events.filter { $0.kind == kind }.count }
        ActiveHostRoad.say("CLOSE pid=\(pid) active since \(ActiveHostRoad.stamp(activeAt)) (\(Int(now.timeIntervalSince(activeAt))) s); "
            + "\(events.count) event(s): \(count(.resigned)) resign(s), \(count(.otherAppBecameActive)) other app(s) took the front, "
            + "\(count(.postedResign)) posted resign(s) not counted; active now: \(activeNow); "
            + "frontmost: \(ActiveHostRoad.describe(front)); key window: \(ActiveHostRoad.keyWindowLine()); "
            + "verdict: \(failures.isEmpty ? "held the front" : "\(failures.count) failure(s)")")
        for event in events {
            ActiveHostRoad.say("CLOSE RECORD \(ActiveHostRoad.stamp(event.at)) (+\(Int(event.at.timeIntervalSince(activeAt))) s) "
                + "[\(event.kind)] \(event.what); frontmost: \(event.frontmost)")
        }
        for failure in failures {
            Issue.record(Comment(rawValue: failure))
        }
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
