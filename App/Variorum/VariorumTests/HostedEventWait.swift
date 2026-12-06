//
//  HostedEventWait.swift
//  VariorumTests
//
//  The hosted suites' wait for an EVENT. A hosted test that waits a count of
//  turns, or a fixed sleep, is racing every product clock on its road: the
//  landings' holds and corrections, the debounces, the flashes' lifetimes.
//  A whole-target run stretches each turn, so a count that ends before the
//  clock fires in one run ends after it in another. These waits name the
//  thing they wait for, take one generous wall-clock bound, and tell the
//  caller whether it came, so a bound that expires fails BY NAME, apart
//  from the claim the test pins (`notes/plans/vx-1260-what-the-gate-sees.md`,
//  H-1 and H-2).
//

import AppKit
import Foundation

@MainActor
enum HostedEventWait {
    /// One generous wall-clock bound for an event a hosted test waits on.
    nonisolated static let bound: TimeInterval = 10

    /// The board's forced draw: layout and display, synchronously. Nothing
    /// paced by a clock or another queue can run inside it.
    static func draw(_ window: NSWindow, _ hosting: NSView) {
        hosting.layoutSubtreeIfNeeded()
        window.layoutIfNeeded()
        window.displayIfNeeded()
    }

    /// A nested run of the main run loop. Inside a main-actor test it runs no
    /// main-queue block (those run only at the test body's awaits).
    static func pump(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    /// The hosted suites' common turn: the forced draw, a 20-ms pump, a yield
    /// and a 20-ms sleep (where main-queue blocks and timers run).
    static func turn(_ window: NSWindow, _ hosting: NSView) async {
        draw(window, hosting)
        pump(0.02)
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(20))
    }

    /// Turns until `predicate` holds, under one wall-clock bound — never a
    /// count of turns. Returns whether it held; the caller fails by name when
    /// it did not.
    static func until(
        _ window: NSWindow, _ hosting: NSView,
        within seconds: TimeInterval = bound, _ predicate: () -> Bool
    ) async -> Bool {
        if predicate() { return true }
        let deadline = Date().addingTimeInterval(seconds)
        repeat {
            await turn(window, hosting)
            if predicate() { return true }
        } while Date() < deadline
        return false
    }

    /// **The fine poll, for a test that must ACT the moment a signal appears**
    /// (a forcing reaches its order by construction — H-2). The same work as a
    /// turn, cut finer: the forced draw, then the 20-ms pump, a yield and 20
    /// one-millisecond sleeps, with `predicate` read after the draw and after
    /// EVERY await. A main-queue block — a landing's decision, an
    /// `onDisappear` dispatched after an update — runs only at this body's
    /// awaits, so a check after each one sees the signal as soon as it can
    /// exist, and the caller acts with no await between that check and its
    /// act.
    static func poll(
        _ window: NSWindow, _ hosting: NSView,
        within seconds: TimeInterval = bound, _ predicate: () -> Bool
    ) async -> Bool {
        if predicate() { return true }
        let deadline = Date().addingTimeInterval(seconds)
        repeat {
            draw(window, hosting)
            if predicate() { return true }
            pump(0.02)
            if predicate() { return true }
            await Task.yield()
            if predicate() { return true }
            for _ in 0..<20 {
                try? await Task.sleep(for: .milliseconds(1))
                if predicate() { return true }
            }
        } while Date() < deadline
        return false
    }

    /// Milliseconds since `start`, for a failure's text.
    nonisolated static func ms(since start: Date, _ now: Date = Date()) -> Int {
        Int((now.timeIntervalSince(start) * 1000).rounded())
    }
}
