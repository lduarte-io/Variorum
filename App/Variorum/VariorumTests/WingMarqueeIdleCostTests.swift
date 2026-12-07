//
//  WingMarqueeIdleCostTests.swift
//  VariorumTests (Mac)
//
//  VX-1132 — an idle Mac app kept a core busy while the toolbar's long wing
//  name scrolled: the samples put the main thread in
//  `CA::Transaction::commit → NSDisplayCycleFlush → -[NSWindow layoutIfNeeded]
//  → -[NSToolbarView layout] → NSHostingView.layout() → ViewGraph.updateOutputs`
//  with the marquee's and the leading-edge probe's frames on that path, for
//  as long as the name moved. The contract stands (SurfaceContracts, The app):
//  a name longer than its room scrolls like a car radio's display on a
//  visible window, never under Reduce Motion. What these pins hold is its
//  COST.
//
//  THE PINS:
//  · the budget — with an overflowing name mounted in a visible window and
//    nothing else happening, over two seconds of one pass the host holding
//    the label and the window are laid out a bounded number of times, never
//    once per animation frame. Two mounts: a counting hosting view as the
//    window's content (the host's own `layout()` passes and the window's),
//    and the label inside a real SwiftUI toolbar bridged into the window
//    (the window's passes — the samples' road through `NSToolbarView`).
//    Neither can pass on a still label: each first waits for its own words'
//    pass to begin (`WingMarqueePasses`, keyed by the words);
//  · the face — the budget cannot be met by stopping the words: mid-pass the
//    track's rail carries the pass's layer animation at the ruled speed and
//    its presentation has left the start;
//  · the probe — a layout pass whose leading edge did not move schedules
//    no deferred report, and an edge that moved still reports, once.
//
//  RED ON OLD: on the tree before the fix, the words moved by an offset
//  SwiftUI animated, so every frame of a pass re-ran the view graph inside
//  the host's `layout()` — the budget's counts run with the frame rate; and
//  the probe spawned a Task on every layout pass. The behavioural reverts on
//  the fixed tree are named in the record (`notes/plans/vx-1151-execution-plan.md`).
//

import AppKit
import Foundation
import QuartzCore
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1132 — the wing label's ticker costs nothing per frame", .serialized, .leftWindowsLetGo)
struct WingMarqueeIdleCostTests {
    /// Far wider than any column can give it (the column clamps at 360 pt),
    /// so the plan ticks in every placement this suite mounts — and unique,
    /// so the pass count read is this suite's label's alone.
    nonisolated static let longName =
        "in a wing whose name runs far past any column the sidebar could ever give it, and then keeps on going"

    /// **The budget.** Two seconds inside one pass at 60 Hz is 120 frames (240
    /// on a 120-Hz display); a per-frame layout lands near that, a still
    /// window near zero. The bound allows the odd unrelated pass (another
    /// window's caret in the test host, the display cycle's own bookkeeping)
    /// and nothing that grows with frames.
    nonisolated static let budget = 10
    /// How long the counts are read for, inside one pass.
    nonisolated static let span: Duration = .seconds(2)

    // MARK: - The counting views

    /// Counts its own layout passes — the stand-in for the toolbar item's
    /// host, the view the samples showed laid out per frame.
    final class CountingHost: NSHostingView<AnyView> {
        var layouts = 0
        override func layout() {
            layouts += 1
            super.layout()
        }
    }

    /// Counts the window's layout passes — the display cycle's
    /// `-[NSWindow layoutIfNeeded]`, the samples' road into the toolbar.
    final class CountingWindow: NSWindow {
        var layoutPasses = 0
        override func layoutIfNeeded() {
            layoutPasses += 1
            super.layoutIfNeeded()
        }
    }

    // MARK: - Mounting

    /// The production composition of the toolbar's label (`RootView`): the
    /// slot (the column's space and the leading-edge probe), the quiet voiced
    /// button, the marquee in the chrome's small face and muted ink.
    private func label(_ tokens: VoiceTokens) -> some View {
        WingToolbarSlot(sidebarShown: true) { wordsMaxWidth in
            Button {} label: {
                WingMarquee(words: Self.longName, maxWidth: wordsMaxWidth)
                    .font(tokens.small)
                    .foregroundStyle(tokens.muted)
                    .lineLimit(1)
            }
            .buttonStyle(VoicedButtonStyle(tokens: tokens, role: .quiet))
        }
    }

    /// A titled window above everything else, so it is VISIBLE: the budget
    /// is a visible window's (an occluded window's frames may be throttled,
    /// which would hide the cost rather than measure it).
    private func show(_ content: NSView, size: CGSize, closable: Bool = false) -> CountingWindow {
        let window = CountingWindow(
            contentRect: NSRect(x: 80, y: 80, width: size.width, height: size.height),
            styleMask: closable ? [.titled, .closable, .miniaturizable] : [.titled],
            backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.level = .floating
        window.contentView = content
        window.orderFrontRegardless()
        return window
    }

    private func close(_ window: NSWindow) {
        window.orderOut(nil)
        window.contentView = nil
        window.close()
    }

    /// ASYNC-POLL, never sync run-loop pumping (the environment traps' rule).
    private func settle(_ window: NSWindow, _ host: NSView, turns: Int = 6) async {
        for _ in 0..<turns {
            host.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    private func passes() -> Int {
        WingMarqueePasses.began[Self.longName] ?? 0
    }

    /// Waits until this suite's label begins a pass beyond `seen`; false on
    /// timeout. The first pass waits the 2.5-s rest.
    private func passBegins(after seen: Int, timeout: Duration = .seconds(8)) async -> Bool {
        let clock = ContinuousClock()
        let end = clock.now + timeout
        while clock.now < end {
            if passes() > seen { return true }
            try? await Task.sleep(for: .milliseconds(50))
        }
        return false
    }

    static func first<V: NSView>(_ type: V.Type, in root: NSView) -> V? {
        if let match = root as? V { return match }
        for child in root.subviews {
            if let found = first(type, in: child) { return found }
        }
        return nil
    }

    // MARK: - The budget

    /// **The pin, in a counting host.** Mid-pass, the host holding the label
    /// and its window are laid out a bounded number of times over two
    /// seconds — never once per frame.
    @Test func aPassLaysNothingOutPerFrame() async throws {
        let tokens = VoiceTokens.resolve(voice: .study, dark: false)
        let host = CountingHost(rootView: AnyView(
            label(tokens).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)))
        host.frame = NSRect(x: 0, y: 0, width: 480, height: 40)
        let seen = passes()
        let window = show(host, size: CGSize(width: 480, height: 40))
        defer { close(window) }
        await settle(window, host)
        try #require(window.occlusionState.contains(.visible), "premise: the window is on screen")

        let began = await passBegins(after: seen)
        try #require(began, """
            premise: the long name ticks and a pass began — a mounted, moving label, never a still one \
            (under Reduce Motion nothing ticks, by the plan's rule, and this pin has nothing to measure)
            """)
        try? await Task.sleep(for: .milliseconds(300))   // into the pass
        host.layouts = 0
        window.layoutPasses = 0
        try? await Task.sleep(for: Self.span)
        let hostLayouts = host.layouts
        let windowPasses = window.layoutPasses

        #expect(passes() == seen + 1, "premise: the counts lie inside one pass (a pass of this name lasts ≈ 20 s)")
        #expect(hostLayouts <= Self.budget,
                "the label's host was laid out \(hostLayouts) times in \(Self.span) of one pass — per frame")
        #expect(windowPasses <= Self.budget,
                "the window was laid out \(windowPasses) times in \(Self.span) of one pass — per frame")
    }

    /// **The pin, in the toolbar.** The label inside a SwiftUI toolbar the
    /// hosting view bridges into its window (the production road: the
    /// item's own host, the window controller's preferences, `NSToolbarView`).
    /// Mid-pass, the window is laid out a bounded number of times.
    @Test func aPassInTheToolbarLaysNothingOutPerFrame() async throws {
        let tokens = VoiceTokens.resolve(voice: .study, dark: false)
        let host = NSHostingView(rootView: AnyView(
            Color.clear
                .frame(width: 520, height: 40)
                .toolbar {
                    ToolbarItem(placement: .navigation) { label(tokens) }
                }))
        host.sceneBridgingOptions = [.toolbars]
        host.frame = NSRect(x: 0, y: 0, width: 520, height: 40)
        let seen = passes()
        let window = show(host, size: CGSize(width: 520, height: 40), closable: true)
        window.toolbarStyle = .unifiedCompact
        defer { close(window) }
        await settle(window, host)
        try #require(window.occlusionState.contains(.visible), "premise: the window is on screen")

        let began = await passBegins(after: seen)
        try #require(window.toolbar != nil, "premise: the hosting view bridged its toolbar into the window")
        try #require(began, "premise: the label in the toolbar ticks and a pass began")
        try? await Task.sleep(for: .milliseconds(300))
        window.layoutPasses = 0
        try? await Task.sleep(for: Self.span)
        let windowPasses = window.layoutPasses

        #expect(passes() == seen + 1, "premise: the count lies inside one pass")
        #expect(windowPasses <= Self.budget,
                "the window was laid out \(windowPasses) times in \(Self.span) of one pass — per frame")
    }

    // MARK: - The face still moves

    /// **The words still travel** — the budget cannot be met by stopping
    /// them. Mid-pass, the track's rail carries one linear layer animation
    /// from the start to one `travel` left at the ruled speed, its
    /// presentation has left the start and not yet arrived, and the rail's
    /// own (model) place is the start — the rest and the wrap draw there.
    @Test func aPassMovesTheWordsOnTheirOwnLayer() async throws {
        let tokens = VoiceTokens.resolve(voice: .study, dark: false)
        let host = NSHostingView(rootView: AnyView(
            label(tokens).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)))
        host.frame = NSRect(x: 0, y: 0, width: 480, height: 40)
        let seen = passes()
        let window = show(host, size: CGSize(width: 480, height: 40))
        defer { close(window) }
        await settle(window, host)

        let began = await passBegins(after: seen)
        try #require(began, "premise: the long name ticks and a pass began")
        try? await Task.sleep(for: .milliseconds(800))

        let track = try #require(Self.first(WingMarqueeTrack.TrackView.self, in: host),
                                 "the ticking words ride the track")
        let layer = try #require(track.rail.layer)
        let move = try #require(
            layer.animation(forKey: WingMarqueeTrack.TrackView.passKey) as? CABasicAnimation,
            "a pass is one layer animation on the rail: \(layer.animationKeys() ?? [])")
        #expect(move.keyPath == "transform.translation.x")
        let from = try #require((move.fromValue as? NSNumber)?.doubleValue)
        let to = try #require((move.toValue as? NSNumber)?.doubleValue)
        #expect(from == 0, "from the start")
        #expect(to < -300, "one travel left — the long name and the gap: \(to)")
        #expect(abs(move.duration - (-to) / Double(WingMarqueePlan.speed)) < 1e-6,
                "at the ruled speed: \(move.duration) s for \(-to) pt")
        let presented = try #require(
            (layer.presentation()?.value(forKeyPath: "transform.translation.x") as? NSNumber)?.doubleValue)
        #expect(presented < -5 && presented > to, "mid-pass the words have left the start: \(presented)")
        #expect(CATransform3DIsIdentity(layer.transform), "the rail's own place is the start")
    }

    // MARK: - The probe

    /// **The probe reads, and reports only a move.** Thirty layout passes
    /// whose edge held schedule no deferred report (the probe once spawned a
    /// Task per pass); an edge that moved reports once, with its new place.
    @Test func theProbeSchedulesNothingWhileItsEdgeHolds() async throws {
        final class Edges { var seen: [CGFloat] = [] }
        let edges = Edges()
        let host = NSHostingView(rootView: AnyView(
            WindowLeadingEdgeProbe { edges.seen.append($0) }
                .frame(width: 40, height: 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)))
        host.frame = NSRect(x: 30, y: 0, width: 200, height: 40)
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 300, height: 40))
        container.addSubview(host)
        let window = show(container, size: CGSize(width: 300, height: 40))
        defer { close(window) }
        await settle(window, host)

        let probe = try #require(Self.first(WindowLeadingEdgeProbe.ProbeView.self, in: host))
        let arrival = try #require(edges.seen.last, "premise: the probe read its edge on arriving")
        try #require(abs(arrival - 30) < 0.5, "premise: the probe stands 30 pt in: \(edges.seen)")
        let reports = edges.seen.count
        let scheduled = probe.reportsScheduled

        for _ in 0..<30 {
            probe.needsLayout = true
            probe.layoutSubtreeIfNeeded()
            try? await Task.sleep(for: .milliseconds(10))
        }
        #expect(probe.reportsScheduled == scheduled,
                "a layout pass whose edge held scheduled a report: \(probe.reportsScheduled - scheduled) over 30 passes")
        #expect(edges.seen.count == reports, "nothing re-reported: \(edges.seen)")

        // Still reading: the item moves 20 pt, the next pass reports it once.
        host.setFrameOrigin(NSPoint(x: 50, y: 0))
        probe.needsLayout = true
        probe.layoutSubtreeIfNeeded()
        try? await Task.sleep(for: .milliseconds(60))
        #expect(edges.seen.count == reports + 1, "an edge that moved reports once: \(edges.seen)")
        #expect(abs((edges.seen.last ?? 0) - 50) < 0.5, "at its new place: \(edges.seen)")
    }
}
