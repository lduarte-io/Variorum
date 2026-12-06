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
//  active moment on, the road's recorder notes every resign- and become-active and every other
//  app that took the front, for the close (`zzzActiveHostCloseTests.swift`) to judge.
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

    /// The frontmost app as the road names it.
    struct Front: Equatable, CustomStringConvertible {
        let pid: pid_t
        let name: String

        init(pid: pid_t, name: String) {
            self.pid = pid
            self.name = name
        }

        init(_ app: NSRunningApplication) {
            self.init(pid: app.processIdentifier, name: app.bundleIdentifier ?? app.localizedName ?? "?")
        }

        var description: String {
            "pid \(pid) \(name)\(pid == getpid() ? " (this test app)" : "")"
        }
    }

    struct Record {
        let pid: Int32
        let askedAt: Date
        var activeAt: Date?
        var waitedMilliseconds: Int
        var recorder: Recorder?
    }

    static var record: Record?

    /// Written straight to the standard output's descriptor, so a line reaches the run's log at
    /// once whatever the process's stdio buffering — the script waits on the READY line.
    nonisolated static func say(_ text: String) {
        FileHandle.standardOutput.write(Data((linePrefix + text + "\n").utf8))
    }

    static func frontmost() -> Front? {
        NSWorkspace.shared.frontmostApplication.map(Front.init)
    }

    static func describe(_ front: Front?) -> String {
        front?.description ?? "none"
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
            let front = describe(frontmost())
            say("HOLD FAILED pid=\(pid) — not active after \(waited) ms; frontmost: \(front)")
            Issue.record(Comment(rawValue: "this run was asked to run in an active app and the app never became active: "
                + "pid \(pid) waited \(waited) ms for the outside act (Tools/active-host); the frontmost app is \(front)"))
            return
        }
        held.activeAt = Date()
        let recorder = Recorder()
        recorder.observe()
        held.recorder = recorder
        record = held
        say("HOLD ACTIVE pid=\(pid) after \(waited) ms at \(stamp(held.activeAt ?? askedAt)); frontmost: "
            + "\(describe(frontmost())); key window: \(keyWindowLine())")
    }

    /// **The close's verdict on a run that asked to be active** — no sentence when the app held the
    /// front from the hold to here, else one sentence per way it did not: a counted event (a real
    /// resign, another app taking the front), the app not active now, or not frontmost now. A
    /// POSTED resign is never counted (`Recorder`).
    static func judge(events: [Recorder.Event], activeNow: Bool, frontNow: Front?, pid: pid_t) -> [String] {
        let asked = "this run was asked to run in an active app and"
        var failures: [String] = []
        let resigns = events.filter { $0.kind == .resigned }
        if !resigns.isEmpty {
            failures.append("\(asked) the app resigned active \(resigns.count) time(s) between the hold and the close: "
                + "\(resigns.map { "\(stamp($0.at)) (frontmost: \($0.frontmost))" })")
        }
        let others = events.filter { $0.kind == .otherAppBecameActive }
        if !others.isEmpty {
            failures.append("\(asked) another app took the front \(others.count) time(s) between the hold and the close: "
                + "\(others.map { "\(stamp($0.at)) \($0.what)" })")
        }
        if !activeNow {
            failures.append("\(asked) the app is not active at the close; the frontmost app is \(describe(frontNow))")
        }
        if frontNow?.pid != pid {
            failures.append("\(asked) the app is not frontmost at the close; the frontmost app is \(describe(frontNow))")
        }
        return failures
    }

    /// **What the hold records from the active moment on** — and how it reads a resign. A
    /// resign-active notification COUNTS only when, at that moment, this app is no longer active or
    /// another app is frontmost. A suite may post the notification itself to drive what closes on a
    /// resign (`BookcaseMastheadPopoverTests`, `TwoWindowMountTests`); in an active run that post
    /// arrives while this app stays active and frontmost, so it is written down as POSTED and never
    /// counted. Another app becoming active is the front lost, so it counts too. Every fact is read
    /// through a seam: the run's recorder reads the app and the workspace, its pins
    /// (`ActiveHostRecorderTests`) feed their own.
    @MainActor
    final class Recorder {
        enum Kind: Equatable {
            /// This app resigned and really lost the front — counted.
            case resigned
            /// A resign notification while this app stayed active and frontmost — written down only.
            case postedResign
            case becameActive
            /// Another app became active: the front was lost — counted.
            case otherAppBecameActive
        }

        struct Event {
            let at: Date
            let what: String
            let frontmost: String
            let kind: Kind
        }

        private(set) var events: [Event] = []
        private let pid: pid_t
        private let isActive: @MainActor () -> Bool
        private let front: @MainActor () -> Front?
        private let say: @MainActor (String) -> Void
        private var observers: [(center: NotificationCenter, token: any NSObjectProtocol)] = []

        init(
            pid: pid_t = getpid(),
            isActive: @escaping @MainActor () -> Bool = { NSApp.isActive },
            front: @escaping @MainActor () -> Front? = { ActiveHostRoad.frontmost() },
            say: @escaping @MainActor (String) -> Void = { ActiveHostRoad.say($0) }
        ) {
            self.pid = pid
            self.isActive = isActive
            self.front = front
            self.say = say
        }

        /// This app's resign- and become-active from `app`, and every other app the system makes
        /// active from `workspace` (who took the front, named at the moment it did).
        func observe(
            app: NotificationCenter = .default,
            workspace: NotificationCenter = NSWorkspace.shared.notificationCenter
        ) {
            observers.append((app, app.addObserver(
                forName: NSApplication.didResignActiveNotification, object: nil, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.resignArrived() }
            }))
            observers.append((app, app.addObserver(
                forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.note("this app became active", .becameActive) }
            }))
            observers.append((workspace, workspace.addObserver(
                forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
            ) { [weak self] notification in
                let other = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
                let otherPID = other?.processIdentifier
                let name = other.map { $0.bundleIdentifier ?? $0.localizedName ?? "?" } ?? "?"
                MainActor.assumeIsolated { self?.otherAppArrived(pid: otherPID, name: name) }
            }))
        }

        func stop() {
            for (center, token) in observers { center.removeObserver(token) }
            observers = []
        }

        private func resignArrived() {
            let active = isActive()
            let frontNow = front()
            if active, frontNow?.pid == pid {
                note("a resign-active notification was POSTED while this app stayed active and frontmost — "
                    + "written down, never counted", .postedResign, frontNow)
            } else {
                note("this app resigned active (active at the notification: \(active))", .resigned, frontNow)
            }
        }

        private func otherAppArrived(pid other: pid_t?, name: String) {
            guard other != pid else { return }
            let who = other.map { Front(pid: $0, name: name).description } ?? "an unnamed app"
            note("another app became active: \(who)", .otherAppBecameActive)
        }

        private func note(_ what: String, _ kind: Kind, _ known: Front?? = nil) {
            let frontNow = known ?? front()
            let event = Event(at: Date(), what: what, frontmost: ActiveHostRoad.describe(frontNow), kind: kind)
            events.append(event)
            say("EVENT \(ActiveHostRoad.stamp(event.at)) \(what); frontmost: \(event.frontmost)")
        }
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
