//
//  ActiveHostRecorderTests.swift
//  VariorumTests
//
//  The pins for the active-host road's RECORDER and the close's verdict
//  (`AAAActiveHostHoldTests.swift`: `ActiveHostRoad.Recorder`, `ActiveHostRoad.judge`). Each test
//  builds its own recorder over PRIVATE notification centers with the app's state fed through
//  its seams, posts the notification itself, and reads what the recorder wrote down and what the
//  close would say — the very lines a run's hold and close use, without touching the run's own
//  record or the app's real centers.
//
//  The claim they hold: a resign-active notification counts against an activated run only when
//  the app really lost the front at that moment (no longer active, or another app frontmost); one
//  a suite posts while the app stays active and frontmost is written down as POSTED and never
//  counted; another app becoming active counts; and the close fails by name on every counted
//  event and on an app not active or not frontmost at its end.
//

import AppKit
import Foundation
import Testing

@MainActor
@Suite("The active-host road's recorder — a resign counts only when the front was really lost", .serialized)
struct ActiveHostRecorderTests {
    typealias Road = ActiveHostRoad
    typealias Recorder = ActiveHostRoad.Recorder

    /// The app's state as a recorder's seams read it, set by the test.
    @MainActor
    final class World {
        var active = true
        var front: Road.Front?
        var said: [String] = []
        let app = NotificationCenter()
        let workspace = NotificationCenter()
        let me = getpid()

        init() { front = Road.Front(pid: getpid(), name: "this test app") }

        /// Another app, by a pid that is not this process's.
        var elsewhere: Road.Front { Road.Front(pid: me == 1 ? 2 : 1, name: "another app") }

        func recorder() -> Recorder {
            let recorder = Recorder(
                pid: me, isActive: { self.active }, front: { self.front }, say: { self.said.append($0) })
            recorder.observe(app: app, workspace: workspace)
            return recorder
        }

        func postResign() {
            app.post(name: NSApplication.didResignActiveNotification, object: NSApp)
        }

        func postBecameActive() {
            app.post(name: NSApplication.didBecomeActiveNotification, object: NSApp)
        }

        func postActivated(_ app: NSRunningApplication) {
            workspace.post(name: NSWorkspace.didActivateApplicationNotification, object: NSWorkspace.shared,
                           userInfo: [NSWorkspace.applicationUserInfoKey: app])
        }
    }

    /// A wait for the recorder to have written `count` events, under one wall-clock bound (the
    /// centers deliver on the main queue).
    private func arrived(_ recorder: Recorder, count: Int) async -> Bool {
        let bound = Date().addingTimeInterval(2)
        while recorder.events.count < count, Date() < bound {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(5))
        }
        return recorder.events.count >= count
    }

    /// **A suite's own post, in an active run** (`BookcaseMastheadPopoverTests`,
    /// `TwoWindowMountTests`): the app is active and frontmost when the notification arrives, so
    /// the recorder writes it down as POSTED and the close passes. A become-active is written down
    /// too, and never counted.
    @Test func aResignPostedWhileTheAppStaysActiveAndFrontmostIsWrittenDownAndNeverCounted() async throws {
        let world = World()
        let recorder = world.recorder()
        defer { recorder.stop() }
        world.postResign()
        world.postBecameActive()
        try #require(await arrived(recorder, count: 2), "premise: both notifications reached the recorder")
        #expect(recorder.events.map(\.kind) == [.postedResign, .becameActive])
        #expect(world.said.first?.contains("POSTED") == true,
                "the posted resign is written down by name: \(world.said)")
        let verdict = Road.judge(events: recorder.events, activeNow: true, frontNow: world.front, pid: world.me)
        #expect(verdict.isEmpty, "a posted resign never fails the close: \(verdict)")
    }

    /// **A real resign** — the app no longer active at the notification (the window's leg D: the
    /// terminal taken back to the front mid-run): counted, and the close fails by name even when
    /// the app is active and frontmost again at its end.
    @Test func aResignWhileTheAppIsNoLongerActiveIsCountedAndFailsTheCloseByName() async throws {
        let world = World()
        let recorder = world.recorder()
        defer { recorder.stop() }
        world.active = false
        world.front = world.elsewhere
        world.postResign()
        try #require(await arrived(recorder, count: 1), "premise: the notification reached the recorder")
        #expect(recorder.events.map(\.kind) == [.resigned])
        let cameBack = Road.judge(
            events: recorder.events, activeNow: true, frontNow: Road.Front(pid: world.me, name: "this test app"),
            pid: world.me)
        #expect(cameBack.count == 1 && cameBack.first?.contains("resigned active 1 time(s)") == true,
                "a resign that came back still fails the close, by name: \(cameBack)")
        let stayedAway = Road.judge(events: recorder.events, activeNow: false, frontNow: world.elsewhere, pid: world.me)
        #expect(stayedAway.count == 3, "the resign, not active, not frontmost — each by name: \(stayedAway)")
    }

    /// Fail-closed: a resign while ANOTHER app is frontmost counts even when this app still reads
    /// active at the notification.
    @Test func aResignWhileAnotherAppIsFrontmostCountsEvenWhenTheAppStillReadsActive() async throws {
        let world = World()
        let recorder = world.recorder()
        defer { recorder.stop() }
        world.front = world.elsewhere
        world.postResign()
        try #require(await arrived(recorder, count: 1), "premise: the notification reached the recorder")
        #expect(recorder.events.map(\.kind) == [.resigned])
    }

    /// Another app becoming active is the front lost: counted, and the close names it. This app's
    /// own activation through the same notification is not another app's (posted first, so the one
    /// event the wait sees is the later one by delivery order).
    @Test func anotherAppTakingTheFrontIsCountedAndThisAppsOwnActivationIsNot() async throws {
        let world = World()
        let recorder = world.recorder()
        defer { recorder.stop() }
        let other = try #require(NSWorkspace.shared.runningApplications.first { $0.processIdentifier != world.me },
                                 "premise: another running app to name")
        world.postActivated(NSRunningApplication.current)
        world.postActivated(other)
        try #require(await arrived(recorder, count: 1), "premise: the other app's activation reached the recorder")
        #expect(recorder.events.map(\.kind) == [.otherAppBecameActive],
                "only the other app's activation is recorded: \(recorder.events.map(\.what))")
        let verdict = Road.judge(events: recorder.events, activeNow: true, frontNow: world.front, pid: world.me)
        #expect(verdict.count == 1 && verdict.first?.contains("another app took the front 1 time(s)") == true,
                "the close names it: \(verdict)")
    }

    /// The close's end state, with nothing recorded: active and frontmost passes; not active, or
    /// another app frontmost, or no frontmost app readable, each fails by name.
    @Test func theCloseFailsByNameWhenTheAppIsNotActiveOrNotFrontmostAtTheEnd() {
        let me = getpid()
        let here = Road.Front(pid: me, name: "this test app")
        let there = Road.Front(pid: me == 1 ? 2 : 1, name: "another app")
        #expect(Road.judge(events: [], activeNow: true, frontNow: here, pid: me).isEmpty)
        let inactive = Road.judge(events: [], activeNow: false, frontNow: here, pid: me)
        #expect(inactive.count == 1 && inactive.first?.contains("not active at the close") == true, "\(inactive)")
        let behind = Road.judge(events: [], activeNow: true, frontNow: there, pid: me)
        #expect(behind.count == 1 && behind.first?.contains("not frontmost at the close") == true, "\(behind)")
        let unread = Road.judge(events: [], activeNow: true, frontNow: nil, pid: me)
        #expect(unread.count == 1 && unread.first?.contains("the frontmost app is none") == true, "\(unread)")
    }

    /// A stopped recorder hears nothing (the run's own recorder is never stopped; a pin's must be,
    /// or its observers outlive it on the shared main queue). Read against a second recorder on the
    /// same center, which hears the same post.
    @Test func aStoppedRecorderHearsNothing() async throws {
        let world = World()
        let stopped = world.recorder()
        let listening = world.recorder()
        defer { listening.stop() }
        stopped.stop()
        world.postResign()
        try #require(await arrived(listening, count: 1), "premise: the post reached the listening recorder")
        #expect(stopped.events.isEmpty, "the stopped recorder wrote nothing: \(stopped.events.map(\.what))")
    }
}
