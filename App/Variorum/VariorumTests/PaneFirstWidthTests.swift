//
//  PaneFirstWidthTests.swift
//  VariorumTests
//
//  A pane publishes no FABRICATED height before its first width
//  (`notes/plans/vx-1170/design-vx-788.md`, road (e) as reframed —
//  `notes/plans/vx-1170/unit-4-pane-guard.md`). A pane is made at a zero
//  frame; measured there it reports a no-wrap height that no frame ever
//  wears, and writing it into SwiftUI state inside `makeNSView` was a write
//  during the view update. A pane re-made for a take it measured before
//  publishes that remembered real height instead. The pins: the seam itself
//  (red on both of its revert arms), the remembered height outliving typing in
//  another pane, the memory's order past its cap, the two measured facts the
//  guard rests on, and a guard that the change moves no frame.
//

import AppKit
import Observation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// Sync pump callable from async pins (`RunLoop.run(until:)` is barred in
/// async contexts).
@MainActor
private func pumpMain(_ seconds: TimeInterval = 0.02) {
    RunLoop.main.run(until: Date().addingTimeInterval(seconds))
}

/// Records the first frame SwiftUI assigns it with a real width.
private final class FirstFrameRecorder: NSView {
    private(set) var firstPlacedHeight: CGFloat?

    override func setFrameSize(_ newSize: NSSize) {
        if firstPlacedHeight == nil, newSize.width > 0 { firstPlacedHeight = newSize.height }
        super.setFrameSize(newSize)
    }
}

/// A representable that writes its host's height state INSIDE `makeNSView` —
/// the shape of a pane that publishes its height at install.
private struct WritesHeightInMake: NSViewRepresentable {
    @Binding var height: CGFloat
    let written: CGFloat
    let recorder: FirstFrameRecorder

    func makeNSView(context: Context) -> FirstFrameRecorder {
        height = written
        return recorder
    }

    func updateNSView(_ view: FirstFrameRecorder, context: Context) {}
}

/// The width a seam pin's host hands its pane: zero first, so the pane is
/// made and laid out with no width, then the real one.
@MainActor
@Observable
private final class HostWidth {
    var width: CGFloat = 0
}

private struct WidthDrivenHost: View {
    let box: HostWidth
    let text: String
    let live: Bool
    let take: String

    var body: some View {
        PaneSurfaceView(text: text, isLive: live, role: "first-width", variantID: take)
            .frame(width: box.width)
    }
}

private struct SeededHost: View {
    let written: CGFloat
    let recorder: FirstFrameRecorder
    @State private var height: CGFloat = 24

    var body: some View {
        WritesHeightInMake(height: $height, written: written, recorder: recorder)
            .frame(width: 400)
            .frame(height: height)
    }
}

@MainActor
@Suite("VX-788 — a pane publishes no fabricated height before its first width", .serialized, .leftWindowsLetGo)
struct PaneFirstWidthTests {
    private static let words = "the river carried her letters past the mill and into the town where nobody read them twice and the evening came down slowly over every roof"
        .split(separator: " ").map(String.init)

    private static func prose(_ count: Int, seed: Int = 0) -> String {
        (0..<count).map { words[($0 * 7 + seed) % words.count] }.joined(separator: " ") + "."
    }

    /// Two wrapping paragraphs — the shape whose install value was furthest
    /// from its real height.
    private static let twoParagraphs = prose(60) + "\n" + prose(40, seed: 5)

    private func panes(in view: NSView) -> [PaneTextView] {
        var found: [PaneTextView] = []
        if let pane = view as? PaneTextView { found.append(pane) }
        for sub in view.subviews { found.append(contentsOf: panes(in: sub)) }
        return found
    }

    /// An offscreen window, never ordered in (`TakePaneMeasureTests`' rig).
    private func mount(_ root: some View) -> (NSWindow, NSHostingController<AnyView>) {
        let host = NSHostingController(rootView: AnyView(root))
        let window = NSWindow(
            contentRect: NSRect(x: -20_000, y: -20_000, width: 460, height: 700),
            styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentViewController = host
        host.view.frame = NSRect(x: 0, y: 0, width: 460, height: 700)
        return (window, host)
    }

    /// Driven turns: layout, a pump, and a yield so a deferred main-queue
    /// turn (the publisher's heal) runs too.
    private func settle(_ host: NSHostingController<AnyView>, turns: Int = 5) async {
        for _ in 0..<turns {
            host.view.layoutSubtreeIfNeeded()
            pumpMain()
            await Task.yield()
        }
    }

    // MARK: - The seam

    /// **The seam — no FABRICATED height before width (red on both of its
    /// revert arms):** a pane bound to a take, read or born live, either
    /// voice, is made and laid out with NO width first (its host's width is
    /// zero), then given width.
    /// - Its first-ever mount publishes nothing while it has no width, and its
    ///   first published height is measured at a real width. Red on the code
    ///   before the guard: its install publish left the no-wrap value at
    ///   width 0 (a born-live pane's convergence occasion a second time there),
    ///   each a state write during SwiftUI's view update.
    /// - Re-made for the same take, role and text, it publishes exactly ONE
    ///   height before width — the REAL height its first mount measured,
    ///   never the no-wrap value — and still converges once width arrives. Red
    ///   on the guard as first built, which published nothing before width on
    ///   a remount, so a lazy column never laid out a not-yet-placed row
    ///   (`notes/plans/vx-1170/unit-4-pane-guard.md`, THE TRACE).
    @Test(arguments: [false, true])
    func aPanePublishesNoFabricatedHeightBeforeItHasWidth(_ live: Bool) async throws {
        for voice in ThemeVoice.allCases {
            let saved = EditorTypography.current
            EditorTypography.current = EditorTypography.resolve(voice: voice, inlineComments: false)
            defer { EditorTypography.current = saved }
            let take = "first-width-\(voice)-\(live)-\(UUID().uuidString)"
            let box = HostWidth()
            let (window, host) = mount(WidthDrivenHost(box: box, text: Self.twoParagraphs, live: live, take: take))
            defer { window.contentViewController = nil }

            // The first-ever mount: made and laid out with no width.
            await settle(host)
            let first = try #require(panes(in: host.view).first, "a pane mounted (\(voice), live \(live))")
            #expect(first.heightsPublishedWithoutWidth == 0,
                    "a first-ever mount publishes nothing before width — \(first.heightsPublishedWithoutWidth) left at width 0 (\(voice), live \(live))")
            box.width = 400
            await settle(host)
            #expect(first.heightsPublished > 0, "non-vacuity: the width hook published (\(voice), live \(live))")
            #expect((first.widthAtFirstHeightPublish ?? 0) > 0,
                    "the first published height was measured at a real width, not \(first.widthAtFirstHeightPublish.map { "\($0)" } ?? "none") (\(voice), live \(live))")
            let real = max(PaneMeasurement.height(of: first), 24)
            #expect(abs(first.frame.height - real) <= PanePublisher.convergenceSlack,
                    "the first mount converges: frame \(first.frame.height) against its measurement \(real) (\(voice), live \(live))")

            // The remount: the same take, role and text, made again with no width.
            host.rootView = AnyView(EmptyView())
            await settle(host)
            let again = HostWidth()
            host.rootView = AnyView(WidthDrivenHost(box: again, text: Self.twoParagraphs, live: live, take: take))
            await settle(host)
            let remade = try #require(panes(in: host.view).first, "the pane re-made (\(voice), live \(live))")
            #expect(remade !== first, "non-vacuity: a new pane was made (\(voice), live \(live))")
            #expect(remade.heightsPublishedWithoutWidth == 1,
                    "a re-made pane publishes ONE height before width, its remembered one — \(remade.heightsPublishedWithoutWidth) left at width 0 (\(voice), live \(live))")
            #expect(abs((remade.lastPublishedHeight ?? -1) - real) < 0.5,
                    "the height it published before width is the REAL one its first mount measured (\(real)), not \(remade.lastPublishedHeight.map { "\($0)" } ?? "none") (\(voice), live \(live))")
            again.width = 400
            await settle(host)
            let remeasured = max(PaneMeasurement.height(of: remade), 24)
            #expect(abs(remade.frame.height - remeasured) <= PanePublisher.convergenceSlack,
                    "the re-made pane converges: frame \(remade.frame.height) against its measurement \(remeasured) (\(voice), live \(live))")
        }
    }

    // MARK: - The remembered height outlives typing elsewhere

    /// **Typing in another pane does not cost a re-made pane its remembered
    /// height.** A pane bound to take A, read or born live, is measured at a
    /// real width and let go. Then a LIVE pane of another take takes
    /// `capacity + 1` keystrokes through the real input path — every key a new
    /// text, every key measured at a real width. A, re-made for the same take,
    /// role and text with no width, still publishes the ONE remembered real
    /// height before width. Red on a memory that wrote an entry for every text
    /// a pane measured: each keystroke added one, the oldest left past the
    /// cap, A's with them, and the re-made pane published nothing before width
    /// (`notes/plans/vx-1170/ladder.md`, A-1170-28).
    @Test(arguments: [false, true])
    func aRemadePaneKeepsItsRememberedHeightWhileAnotherPaneIsTypedIn(_ live: Bool) async throws {
        let take = "remembered-\(live)-\(UUID().uuidString)"
        let box = HostWidth()
        let (window, host) = mount(WidthDrivenHost(box: box, text: Self.twoParagraphs, live: live, take: take))
        defer { window.contentViewController = nil }

        // A's first mount, measured at a real width, then let go.
        await settle(host)
        box.width = 400
        await settle(host)
        let first = try #require(panes(in: host.view).first, "pane A mounted (live \(live))")
        #expect(first.heightsPublished > 0, "non-vacuity: A was measured at a real width (live \(live))")
        let real = max(PaneMeasurement.height(of: first), 24)
        host.rootView = AnyView(EmptyView())
        await settle(host)

        // Another take's LIVE pane at a real width, typed into key by key.
        let typingWidth = HostWidth()
        typingWidth.width = 400
        host.rootView = AnyView(WidthDrivenHost(
            box: typingWidth, text: "", live: true, take: "typed-\(UUID().uuidString)"))
        await settle(host)
        let typed = try #require(panes(in: host.view).first, "the typing pane mounted")
        #expect(typed.isEditable && typed.bounds.width > 0, "premise: the typing pane is live and has width")
        let keys = PaneHeightMemory.capacity + 1
        let publishedBefore = typed.heightsPublished
        typed.setSelectedRange(NSRange(location: 0, length: 0))
        for _ in 0..<keys {
            typed.insertText("x", replacementRange: typed.selectedRange())
        }
        #expect(typed.string.utf16.count == keys, "non-vacuity: every key landed (\(typed.string.utf16.count) of \(keys))")
        #expect(typed.heightsPublished - publishedBefore >= keys,
                "non-vacuity: every key was measured at a real width (\(typed.heightsPublished - publishedBefore) of \(keys))")
        host.rootView = AnyView(EmptyView())
        await settle(host)

        // A, re-made with no width.
        let again = HostWidth()
        host.rootView = AnyView(WidthDrivenHost(box: again, text: Self.twoParagraphs, live: live, take: take))
        await settle(host)
        let remade = try #require(panes(in: host.view).first, "pane A re-made (live \(live))")
        #expect(remade !== first, "non-vacuity: a new pane was made (live \(live))")
        #expect(remade.heightsPublishedWithoutWidth == 1,
                "after \(keys) keys in another pane, the re-made pane still publishes ONE remembered height before width — \(remade.heightsPublishedWithoutWidth) (live \(live))")
        #expect(abs((remade.lastPublishedHeight ?? -1) - real) < 0.5,
                "the height it published before width is the REAL one its first mount measured (\(real)), not \(remade.lastPublishedHeight.map { "\($0)" } ?? "none") (live \(live))")
    }

    // MARK: - The memory's order: a write makes its identity the newest

    /// **Past the cap, the identity written longest ago leaves — and a
    /// re-written identity counts from its latest write.** A is remembered,
    /// then `capacity - 1` others fill the memory to its cap, then A is
    /// remembered again, then one more other crosses the cap. A survives and
    /// the oldest other leaves; the second-oldest other stays, so exactly one
    /// entry left. Red on a memory that keeps an identity's FIRST write as its
    /// place in the order (first-in eviction): A, written first, is the one
    /// that leaves, and the oldest other stays. The two pins above pass either
    /// way — neither crosses the cap with a re-written identity — so this one
    /// guards the refresh.
    @Test func aReWrittenIdentityOutlivesTheCapWhileTheOldestOtherLeaves() throws {
        PaneHeightMemory.forgetAll()
        defer { PaneHeightMemory.forgetAll() }
        func identity(_ take: String) -> PaneHeightMemory.Identity {
            PaneHeightMemory.Identity(take: take, role: "order", type: "pin")
        }
        func entry(_ text: String) -> PaneHeightMemory.Entry {
            PaneHeightMemory.Entry(width: 400, height: 48, text: .init(text))
        }
        let a = identity("a")
        let others = (1..<PaneHeightMemory.capacity).map { identity("other-\($0)") }
        PaneHeightMemory.remember(entry("a's text"), for: a)
        for other in others { PaneHeightMemory.remember(entry("\(other.take)'s text"), for: other) }
        let oldest = try #require(others.first)
        let secondOldest = others[1]
        #expect(PaneHeightMemory.recall(a, text: "a's text") != nil && PaneHeightMemory.recall(oldest, text: "\(oldest.take)'s text") != nil,
                "premise: at the cap (\(PaneHeightMemory.capacity) identities) nothing has left yet")

        PaneHeightMemory.remember(entry("a's text"), for: a)
        PaneHeightMemory.remember(entry("one more's text"), for: identity("one more"))

        #expect(PaneHeightMemory.recall(a, text: "a's text") != nil,
                "A, re-written before the cap was crossed, survives the crossing")
        #expect(PaneHeightMemory.recall(oldest, text: "\(oldest.take)'s text") == nil,
                "the oldest other — written longest ago once A was re-written — leaves")
        #expect(PaneHeightMemory.recall(secondOldest, text: "\(secondOldest.take)'s text") != nil,
                "non-vacuity: exactly one entry left — the second-oldest other stays")
        #expect(PaneHeightMemory.recall(identity("one more"), text: "one more's text") != nil,
                "the write that crossed the cap is kept")
    }

    // MARK: - The two measured facts the guard rests on (TEXTKIT2_NOTES §5)

    /// **TK fact — a pane made at a zero frame measures every paragraph as one
    /// unwrapped line.** `PaneTextView.makeTakeSurface()` builds the view at a
    /// zero frame with `widthTracksTextView`, so its container is inset-negative
    /// wide (−12 on the bare rig) and TextKit lays each paragraph out as one
    /// line: a 60-word paragraph measures exactly as one word does, three
    /// 60-word paragraphs exactly as three one-letter lines. At a real width the
    /// same paragraph wraps. A point release that changes either half fails
    /// here.
    @Test func aPaneMadeAtAZeroFrameMeasuresEveryParagraphAsOneUnwrappedLine() {
        func made(_ text: String) -> PaneTextView {
            let view = PaneTextView.makeTakeSurface()
            view.string = text
            return view
        }
        for voice in ThemeVoice.allCases {
            let saved = EditorTypography.current
            EditorTypography.current = EditorTypography.resolve(voice: voice, inlineComments: false)
            defer { EditorTypography.current = saved }
            do {
                let long = made(Self.prose(60))
                let word = made("word")
                let threeLong = made([Self.prose(60), Self.prose(60, seed: 1), Self.prose(60, seed: 2)]
                    .joined(separator: "\n"))
                let threeShort = made("a\nb\nc")
                #expect(long.frame.size == .zero, "the factory makes the view at a zero frame (\(voice))")
                let container = long.textContainer?.size.width ?? .nan
                #expect(container <= 0, "the container has no width at a zero frame: \(container) (\(voice))")
                let zeroLong = PaneMeasurement.height(of: long)
                let zeroWord = PaneMeasurement.height(of: word)
                #expect(abs(zeroLong - zeroWord) < 0.5,
                        "a 60-word paragraph at a zero frame measures as one line: \(zeroLong) against one word's \(zeroWord) (\(voice))")
                let zeroThreeLong = PaneMeasurement.height(of: threeLong)
                let zeroThreeShort = PaneMeasurement.height(of: threeShort)
                #expect(abs(zeroThreeLong - zeroThreeShort) < 0.5,
                        "three 60-word paragraphs measure as three short lines: \(zeroThreeLong) against \(zeroThreeShort) (\(voice))")
                long.setFrameSize(NSSize(width: 400, height: 24))
                let wrapped = PaneMeasurement.height(of: long)
                #expect(wrapped > zeroLong + 40,
                        "at a real width the same paragraph wraps: \(wrapped) against \(zeroLong) (\(voice))")
            }
        }
    }

    /// **TK fact — a state write made in `makeNSView` is not applied to the
    /// first layout.** A representable whose `makeNSView` writes its host's
    /// `@State` height (24 → 257) is first placed at the SEED: SwiftUI assigns
    /// the frame it computed before the write. So the pane's old install
    /// publish never decided a first frame, and dropping it moves none.
    @Test func aStateWriteMadeInMakeNSViewIsNotAppliedToTheFirstLayout() async throws {
        let recorder = FirstFrameRecorder()
        let (window, host) = mount(SeededHost(written: 257, recorder: recorder))
        defer { window.contentViewController = nil }
        await settle(host, turns: 3)
        let first = try #require(recorder.firstPlacedHeight, "the representable was placed")
        #expect(abs(first - 24) < 0.5,
                "the first frame SwiftUI assigned is the seed (24), not the value written in makeNSView (257): \(first)")
    }

    // MARK: - The frame guard (green on both sides)

    /// **A guard, not a red-on-old pin:** a bare pane, read or live, in either
    /// voice, converges within one driven turn — its first committed frame,
    /// read by the DEBUG commit trace, is the height it settles at. Green
    /// before and after the guard (the guard drops only publishes made at
    /// width 0, which no frame wore); it fails if a change to the first
    /// measure ever leaves a frame standing off.
    @Test(arguments: [false, true])
    func aFreshPanesFirstCommittedFrameIsItsHeight(_ live: Bool) async throws {
        final class Heights { var history: [CGFloat] = [] }
        for voice in ThemeVoice.allCases {
            let seen = Heights()
            PaneCommitTrace.start { pass in
                for entry in pass.entries where entry.width > 0 {
                    if seen.history.last.map({ abs($0 - entry.height) > 0.25 }) ?? true {
                        seen.history.append(entry.height)
                    }
                }
            }
            defer { PaneCommitTrace.stop() }
            let saved = EditorTypography.current
            EditorTypography.current = EditorTypography.resolve(voice: voice, inlineComments: false)
            defer { EditorTypography.current = saved }
            let (window, host) = mount(PaneSurfaceView(text: Self.twoParagraphs, isLive: live).frame(width: 400))
            defer { window.contentViewController = nil }
            await settle(host)
            let pane = try #require(panes(in: host.view).first, "a pane mounted (\(voice), live \(live))")
            let settled = max(PaneMeasurement.height(of: pane), 24)
            let first = try #require(seen.history.first, "non-vacuity: the trace saw the pane (\(voice), live \(live))")
            #expect(abs(first - settled) <= PanePublisher.convergenceSlack,
                    "the first committed frame \(first) is the settled height \(settled); history \(seen.history) (\(voice), live \(live))")
        }
    }
}
