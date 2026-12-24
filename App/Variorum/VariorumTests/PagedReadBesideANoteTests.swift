//
//  PagedReadBesideANoteTests.swift
//  VariorumTests
//
//  Read, then `read`, then `pages`, in a note that stands beside another one:
//  the app goes on answering (VX-1435,
//  `notes/plans/fixes/vx-1397-split-holds-still.md`, batch V1435).
//
//  The fault these guard against is a main thread that never comes back, which
//  no test can report by itself. So a second thread listens for the main one.
//  Once it has been silent for a while the listener takes the loop's fuel away —
//  it writes the contents column's least width, at which the row rests — and the
//  case fails by name with the host still standing.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Paged Read beside a second note", .serialized, .leftWindowsLetGo)
struct PagedReadBesideANoteTests {
    /// One try: who she is, where the pane stands, how long the note is, and
    /// whether the pane she leaves keeps its surface.
    struct Try: Sendable, CustomTestStringConvertible {
        var voice: ThemeVoice
        var pane = 1
        var blocks = 60
        var keepsWaiting = false
        var fit: SplitFit = .laptop
        /// The first pane's share of the row; nil is the even split.
        var share: CGFloat?

        var testDescription: String {
            "\(voice), pane \(pane == 0 ? "A" : "B"), \(blocks) blocks, \(fit)"
                + (share.map { ", divider at \($0)" } ?? "") + (keepsWaiting ? ", the other pane waiting" : "")
        }

        static let all: [Try] = [
            Try(voice: .study), Try(voice: .terminal),
            Try(voice: .study, pane: 0), Try(voice: .terminal, pane: 0),
            Try(voice: .study, blocks: 3), Try(voice: .terminal, blocks: 3),
            Try(voice: .study, keepsWaiting: true), Try(voice: .terminal, pane: 0, keepsWaiting: true),
            Try(voice: .study, fit: .large), Try(voice: .terminal, fit: .large),
            // The divider at its floor, then where it gives a large window's pane
            // a laptop pane's width.
            Try(voice: .study, share: 0.85), Try(voice: .terminal, share: 0.85),
            Try(voice: .study, fit: .large, share: 0.77), Try(voice: .terminal, fit: .large, share: 0.76),
        ]
    }

    @Test(arguments: Try.all)
    func theThreePressesLeaveTheAppAnswering(_ one: Try) async throws {
        let key = ReadModeView.indexColumnWidthKey
        let kept = UserDefaults.standard.object(forKey: key)
        UserDefaults.standard.removeObject(forKey: key)
        defer {
            if let kept { UserDefaults.standard.set(kept, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
        }
        try await SplitWorld.withStore(voice: one.voice) { session in
            let a = try SplitWorld.seed(session, title: "The first note", mark: "A", count: one.blocks, fanned: false)
            let b = try SplitWorld.seed(session, title: "The second note", mark: "B", count: one.blocks, fanned: false)
            defer { SplitWorld.forget([a, b], session) }
            let router = ShellRouter()
            router.workspace.keepsWaitingSurfaces = one.keepsWaiting
            let (window, hosting) = SplitWorld.mount(session: session, router: router, size: one.fit.size)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let shell = SplitShell(
                session: session, router: router, window: window, hosting: hosting, fit: one.fit, a: a, b: b)
            try await shell.openSplit()
            if let share = one.share {
                router.workspace.setSplitFraction(at: 0, to: share)
                await shell.rest(0.5)
            }
            if one.pane == 0 { await shell.activate(0) }
            await shell.setMode(.read, in: one.pane)
            try shell.press(segment: 1, ofSwitch: 0, in: one.pane)
            try #require(await shell.wait("the page, with its own switch") {
                shell.segmented(in: one.pane).count == 2
            })

            let listener = SilenceListener(after: 3) { UserDefaults.standard.set(240.0, forKey: key) }
            defer { listener.stop() }
            try shell.press(segment: 1, ofSwitch: 1, in: one.pane)
            let drawn = await HostedEventWait.until(window, hosting) {
                listener.heard()
                return !shell.leaves(in: one.pane).isEmpty
            }
            for _ in 1...20 {
                await HostedEventWait.turn(window, hosting)
                listener.heard()
            }
            #expect(!listener.actedOnSilence, "the main thread stopped answering after `pages`, in a pane of \(pt(shell.paneRect(one.pane).width))")
            #expect(drawn, "the leaves are drawn")
        }
    }
}

/// Hears the main thread, from another one. Silent past `seconds`, it runs
/// `act` once, off the main thread, and remembers that it did.
final class SilenceListener: @unchecked Sendable {
    private let lock = NSLock()
    private var last = Date()
    private var acted = false
    private var stopped = false

    init(after seconds: TimeInterval, _ act: @escaping @Sendable () -> Void) {
        Thread.detachNewThread { [weak self] in
            while let self, self.waits(seconds, act) { Thread.sleep(forTimeInterval: 0.1) }
        }
    }

    private func waits(_ seconds: TimeInterval, _ act: @Sendable () -> Void) -> Bool {
        lock.lock()
        let done = stopped || acted
        let silent = !done && Date().timeIntervalSince(last) > seconds
        if silent { acted = true }
        lock.unlock()
        if silent { act() }
        return !done && !silent
    }

    func heard() { lock.lock(); last = Date(); lock.unlock() }
    func stop() { lock.lock(); stopped = true; lock.unlock() }
    var actedOnSilence: Bool { lock.lock(); defer { lock.unlock() }; return acted }
}
