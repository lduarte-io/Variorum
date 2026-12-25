//
//  ColumnTurns.swift
//  VariorumTests
//
//  How a pin asks whether a side column comes to rest, without hanging the host
//  when it does not.
//
//  A row that never rests keeps the main thread: SwiftUI lays it out again
//  before the run loop is ever let go. So the count is taken where the column's
//  line is drawn (`SeamGeometry.onLine`), inside the loop, and past a limit the
//  same listener writes the column's least width, at which the row rests on the
//  next turn. (A write from another thread does not end it.)
//
//  **The listener outlives the views.** A closed window's views still answer to
//  the settings they read, so putting the remembered width back while they stand
//  starts the loop again, with nobody left to count it. `counted` therefore ends
//  every test in one order: the least width held, the views taken out of their
//  windows, the settings put back, a few turns more, and only then the listener
//  goes.
//
//  Should the main thread go silent all the same, the host ends itself: the case
//  fails as a host that went away, and the run goes on in a new one.
//

import AppKit
import Foundation
@testable import Variorum

@MainActor
final class ColumnTurns {
    /// A row that rests needs a few dozen at the most: a column that grows a
    /// point at a time grows a hundred.
    static let limit = 400
    /// The places the line was drawn at since `begin` or `forget`.
    private(set) var places: [CGFloat] = []
    /// It reached the limit and had to be stopped.
    private(set) var endless = false
    private let key: String
    private let least: Double
    private var sinceStopped = 0
    private var windows: [NSWindow] = []
    private let silence = SilenceEndsTheHost(after: 20)

    private init(_ key: String, least: Double) {
        self.key = key
        self.least = least
    }

    /// Runs `body` with the column remembered under `key` at `width` (nil: at its
    /// first width) and `settings` as named, and puts all of them back. `least`
    /// is the column's least width, which lets an endless row rest.
    static func counted(
        _ key: String, least: Double, at width: Double? = nil, settings: [String: Bool] = [:],
        _ body: @MainActor (ColumnTurns) async throws -> Void
    ) async throws {
        // `.keptDefaults` puts settings back when the test is over, in no order
        // with its windows; here the order is the point, so its two halves are
        // called by hand.
        let defaults = UserDefaults.standard, domain = KeptDefaults.name(nil)
        let names = [key] + settings.keys
        let found = KeptDefaults.persisted(domain, keys: names)
        defaults.removeObject(forKey: key)
        if let width { defaults.set(width, forKey: key) }
        for (name, value) in settings { defaults.set(value, forKey: name) }

        let turns = ColumnTurns(key, least: least)
        var failure: (any Error)?
        do { try await body(turns) } catch { failure = error }

        for window in turns.windows { turns.takeDown(window) }
        await turns.pass(5)
        KeptDefaults.putBack(found, in: domain, ownDomain: true, keys: names)
        await turns.pass(5)
        SeamGeometry.onLine = nil
        turns.silence.stop()
        if let failure { throw failure }
    }

    /// Starts counting, for what is about to happen in `window`.
    func begin(in window: NSWindow) {
        if !windows.contains(where: { $0 === window }) { windows.append(window) }
        forget()
        silence.listen()
        SeamGeometry.onLine = { [weak self] seam, frame in
            guard let self, seam.hasPrefix(self.key + "|"), self.places.last != frame.minX else { return }
            self.places.append(frame.minX)
            self.sinceStopped += 1
            guard self.sinceStopped >= Self.limit else { return }
            self.sinceStopped = 0
            self.endless = true
            UserDefaults.standard.set(self.least, forKey: self.key)
        }
    }

    /// Closes the window with the least width held and the views taken out of it,
    /// so nothing in it answers to a setting any more.
    func takeDown(_ window: NSWindow) {
        UserDefaults.standard.set(least, forKey: key)
        window.orderOut(nil)
        window.contentView = NSView()
        window.close()
    }

    func forget() {
        places = []
        endless = false
        sinceStopped = 0
    }

    /// Turns enough for a press to land and a row to rest.
    func settle(_ window: NSWindow, _ hosting: NSView) async {
        for _ in 1...30 { await HostedEventWait.turn(window, hosting) }
    }

    private func pass(_ turns: Int) async {
        for _ in 1...turns {
            RunLoop.main.run(until: Date().addingTimeInterval(0.02))
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    /// What it counted, for a failure's own words.
    var said: String {
        let first = places.prefix(24).map(pt).joined(separator: " ")
        guard endless else { return "\(places.count) places: \(first)" }
        let round = Set(places.prefix(Self.limit).suffix(200)).sorted()
        return "NEVER RESTS (stopped at \(Self.limit) places): \(first) … "
            + "\(round.count) places come round: \(round.map(pt).joined(separator: " "))"
    }
}

/// Listens for the main thread from another one. A timer on the main run loop
/// answers for it; silent for `seconds`, it is gone for good, and the test host
/// ends itself.
final class SilenceEndsTheHost: @unchecked Sendable {
    private let lock = NSLock()
    private let seconds: TimeInterval
    private var last = Date()
    private var listening = false
    private var timer: Timer?

    init(after seconds: TimeInterval) { self.seconds = seconds }

    @MainActor
    func listen() {
        heard()
        guard timer == nil else { return }
        let timer = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in self?.heard() }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        lock.withLock { listening = true }
        let seconds = seconds
        Thread.detachNewThread { [weak self] in
            while let silent = self?.silence {
                if silent > seconds {
                    print("[VX-1435] the main thread has not answered for \(Int(seconds)) s: this test host ends itself")
                    fflush(stdout)
                    _exit(86)
                }
                Thread.sleep(forTimeInterval: 0.2)
            }
        }
    }

    @MainActor
    func stop() {
        lock.withLock { listening = false }
        timer?.invalidate()
        timer = nil
    }

    private func heard() { lock.withLock { last = Date() } }
    /// nil once nobody is listening any more.
    private var silence: TimeInterval? { lock.withLock { listening ? Date().timeIntervalSince(last) : nil } }
}
