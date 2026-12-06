//
//  AAAActiveHostHoldTests.swift
//  VariorumTests
//
//  The active-host road's HOLD — the first suite of every hosted run. Its FILE NAME is what puts
//  it first: a serial hosted run (the scheme marks this target not parallelizable) runs its
//  suites in the byte order of their source file names, the folder not counting and suites within
//  a file in line order (measured over a whole run: `notes/plans/vx-1260/unit-3-active-host.md`).
//  `theHoldsFileSortsBeforeEveryOtherSourceFileOfTheTarget` fails, naming the file, the day
//  another file sorts before this one.
//
//  A run that does not ask passes through here doing nothing. A run that asks for an active app
//  (`TEST_RUNNER_VARIORUM_ACTIVE_HOST=1` in front of `xcodebuild`; `Tools/active-host` sets it and
//  performs the act) gets one READY line carrying this process's pid and then a wait for the app
//  to be brought forward FROM OUTSIDE. Nothing here asks the system for the front — no
//  `activate`, no activation-policy change — so the app the run measures is exactly the app the
//  outside act made frontmost. When the wait's bound expires the hold fails by name. From the
//  active moment on, the road's record notes every resign- and become-active and every other app
//  that took the front, for the close (`zzzActiveHostCloseTests.swift`) to judge.
//

import AppKit
import Foundation
import Testing

/// The road's one record in this host process, and what the hold and the close share. The record
/// is nil until a hold that was asked runs; a host restarted mid-run starts without one, so its
/// close fails by name rather than vouching for a run it never saw.
@MainActor
enum ActiveHostRoad {
    /// The request as the host sees it: `xcodebuild` hands `TEST_RUNNER_VARIORUM_ACTIVE_HOST` to
    /// the test host without its prefix.
    nonisolated static let requestVariable = "VARIORUM_ACTIVE_HOST"
    /// Every line the road prints starts with this, so a run's log is read with one grep. The
    /// script reads the READY line by it (`Tools/active-host`).
    nonisolated static let linePrefix = "ACTIVE-HOST|"
    /// How long the hold waits for the outside act. The script acts within seconds of the READY
    /// line; the bound only ends a run that nobody brought forward.
    nonisolated static let holdBound: Duration = .seconds(60)

    nonisolated static var requested: Bool {
        ProcessInfo.processInfo.environment[requestVariable] == "1"
    }

    struct Event {
        let at: Date
        let what: String
        let frontmost: String
        let isResign: Bool
    }

    struct Record {
        let pid: Int32
        let askedAt: Date
        var activeAt: Date?
        var waitedMilliseconds: Int
        var events: [Event] = []
    }

    static var record: Record?
    private static var observers: [any NSObjectProtocol] = []

    /// Written straight to the standard output's descriptor, so a line reaches the run's log at
    /// once whatever the process's stdio buffering — the script waits on the READY line.
    nonisolated static func say(_ text: String) {
        FileHandle.standardOutput.write(Data((linePrefix + text + "\n").utf8))
    }

    nonisolated static func describe(_ app: NSRunningApplication?) -> String {
        guard let app else { return "none" }
        let me = app.processIdentifier == getpid() ? " (this test app)" : ""
        return "pid \(app.processIdentifier) \(app.bundleIdentifier ?? app.localizedName ?? "?")\(me)"
    }

    nonisolated static func stamp(_ date: Date) -> String {
        let format = DateFormatter()
        format.dateFormat = "HH:mm:ss.SSS"
        return format.string(from: date)
    }

    nonisolated static func milliseconds(_ duration: Duration) -> Int {
        let parts = duration.components
        return Int(parts.seconds) * 1000 + Int(parts.attoseconds / 1_000_000_000_000_000)
    }

    static func keyWindowLine() -> String {
        NSApp.keyWindow.map { "#\($0.windowNumber) \(type(of: $0))" } ?? "none"
    }

    /// A synchronous hop of the main run loop, so the activation the outside act sends is
    /// delivered while the hold polls (`run(until:)` is unavailable from an async context).
    private static func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    /// The hold's body: READY, the wait for `NSApp.isActive` under `holdBound`, the record.
    static func hold() async {
        let pid = getpid()
        let askedAt = Date()
        // The host's age and window count say whether the hold met a fresh host, as the first suite does.
        let age = NSRunningApplication.current.launchDate
            .map { String(format: "%.1f s", askedAt.timeIntervalSince($0)) } ?? "unknown"
        say("READY pid=\(pid) — waiting up to \(Int(holdBound.components.seconds)) s for this app to be "
            + "brought forward from outside (Tools/active-host); nothing is asked from inside; "
            + "the host is \(age) old with \(NSApp.windows.count) window(s)")
        let clock = ContinuousClock()
        let start = clock.now
        while !NSApp.isActive, clock.now - start < holdBound {
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(25))
        }
        let waited = milliseconds(clock.now - start)
        var held = Record(pid: pid, askedAt: askedAt, activeAt: nil, waitedMilliseconds: waited)
        guard NSApp.isActive else {
            record = held
            let front = describe(NSWorkspace.shared.frontmostApplication)
            say("HOLD FAILED pid=\(pid) — not active after \(waited) ms; frontmost: \(front)")
            Issue.record(Comment(rawValue: "this run was asked to run in an active app and the app never became active: "
                + "pid \(pid) waited \(waited) ms for the outside act (Tools/active-host); the frontmost app is \(front)"))
            return
        }
        held.activeAt = Date()
        record = held
        observe()
        say("HOLD ACTIVE pid=\(pid) after \(waited) ms at \(stamp(held.activeAt ?? askedAt)); frontmost: "
            + "\(describe(NSWorkspace.shared.frontmostApplication)); key window: \(keyWindowLine())")
    }

    private static func note(_ what: String, isResign: Bool) {
        let event = Event(at: Date(), what: what,
                          frontmost: describe(NSWorkspace.shared.frontmostApplication), isResign: isResign)
        record?.events.append(event)
        say("EVENT \(stamp(event.at)) \(what); frontmost: \(event.frontmost)")
    }

    /// From the active moment: this app's resign- and become-active, and every other app the
    /// system makes active (who took the front, named at the moment it did).
    private static func observe() {
        let app = NotificationCenter.default
        observers.append(app.addObserver(
            forName: NSApplication.didResignActiveNotification, object: nil, queue: .main
        ) { _ in
            MainActor.assumeIsolated { note("this app resigned active", isResign: true) }
        })
        observers.append(app.addObserver(
            forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { _ in
            MainActor.assumeIsolated { note("this app became active", isResign: false) }
        })
        observers.append(NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { notification in
            let other = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            guard other?.processIdentifier != getpid() else { return }
            let who = describe(other)
            MainActor.assumeIsolated { note("another app became active: \(who)", isResign: false) }
        })
    }

    /// The target's Swift source file names (every file under `VariorumTests/` compiles into it,
    /// the ignored scratchpad included) in the order a serial hosted run takes their suites:
    /// String's `<`, which is byte order for these names.
    nonisolated static func targetSourceFileNames(beside filePath: String) -> (mine: String, folder: String, names: [String]) {
        let here = URL(fileURLWithPath: filePath)
        let folder = here.deletingLastPathComponent()
        var names: [String] = []
        if let walk = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil) {
            for case let url as URL in walk where url.pathExtension == "swift" {
                names.append(url.lastPathComponent)
            }
        }
        return (here.lastPathComponent, folder.path, names.sorted())
    }
}

@MainActor
@Suite("The active-host road's hold — the first suite of every hosted run", .serialized)
struct ActiveHostHoldTests {
    /// With no request: nothing. With one: the READY line, then the wait that only an outside act
    /// can end, failing by name at the bound; from the active moment the record runs.
    @Test func aRunAskedToBeActiveWaitsHereForTheOutsideAct() async {
        guard ActiveHostRoad.requested else { return }
        await ActiveHostRoad.hold()
    }

    /// The hold runs first only because its file name sorts first; a file that sorts before it
    /// would run its suites before the hold — in an activated run, in an app not yet active.
    @Test func theHoldsFileSortsBeforeEveryOtherSourceFileOfTheTarget() {
        let listing = ActiveHostRoad.targetSourceFileNames(beside: #filePath)
        #expect(listing.names.contains(listing.mine) && listing.names.count > 1,
                "the hold could not list the target's sources at \(listing.folder): it read \(listing.names.count) Swift file(s)")
        let before = listing.names.prefix { $0 != listing.mine }
        #expect(before.isEmpty,
                "these source files sort before \(listing.mine), so their suites would run before the active-host hold: \(Array(before)) — rename them to sort after it")
    }
}
