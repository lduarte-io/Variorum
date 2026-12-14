//
//  PaneFirstWidthTests.swift
//  VariorumTests
//
//  A fresh pane publishes no height before its first width
//  (`notes/plans/vx-1170/design-vx-788.md`, road (e)). A pane is made at a
//  zero frame; measured there it reports a no-wrap height that no frame ever
//  wears, and writing it into SwiftUI state inside `makeNSView` was a write
//  during the view update. The pins: the seam itself (red on the guard's
//  revert), the two measured facts the guard rests on, and a guard that the
//  change moves no frame.
//

import AppKit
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

/// A representable that writes its host's height state INSIDE `makeNSView`,
/// as the pane's install publish did before road (e).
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
@Suite("VX-788 — a fresh pane publishes no height before its first width", .serialized, .leftWindowsLetGo)
struct PaneFirstWidthTests {
    private static let words = "the river carried her letters past the mill and into the town where nobody read them twice and the evening came down slowly over every roof"
        .split(separator: " ").map(String.init)

    private static func prose(_ count: Int, seed: Int = 0) -> String {
        (0..<count).map { words[($0 * 7 + seed) % words.count] }.joined(separator: " ") + "."
    }

    /// Two wrapping paragraphs — the shape whose install value was furthest
    /// from its real height.
    private static let twoParagraphs = prose(60) + "\n" + prose(40, seed: 5)

    private func withVoice<T>(_ voice: ThemeVoice, _ body: () throws -> T) rethrows -> T {
        let saved = EditorTypography.current
        defer { EditorTypography.current = saved }
        EditorTypography.current = EditorTypography.resolve(voice: voice, inlineComments: false)
        return try body()
    }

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

    /// **The seam (red on the guard's revert):** a fresh pane — read or born
    /// live, either voice — publishes nothing while it has no width, and its
    /// first published height was measured at a real width. Before the guard
    /// the install publish left at width 0 (and a born-live pane's
    /// convergence occasion published a second time there), each one a state
    /// write during SwiftUI's view update.
    @Test(arguments: [false, true])
    func aFreshPanePublishesNoHeightBeforeItHasWidth(_ live: Bool) async throws {
        for voice in ThemeVoice.allCases {
            let saved = EditorTypography.current
            EditorTypography.current = EditorTypography.resolve(voice: voice, inlineComments: false)
            defer { EditorTypography.current = saved }
            let (window, host) = mount(PaneSurfaceView(text: Self.twoParagraphs, isLive: live).frame(width: 400))
            defer { window.contentViewController = nil }
            await settle(host)
            let pane = try #require(panes(in: host.view).first, "a pane mounted (\(voice), live \(live))")
            #expect(pane.heightsPublished > 0,
                    "non-vacuity: the width hook published (\(voice), live \(live))")
            #expect(pane.heightsPublishedWithoutWidth == 0,
                    "nothing is published before the pane has width — \(pane.heightsPublishedWithoutWidth) left at width 0 (\(voice), live \(live))")
            #expect((pane.widthAtFirstHeightPublish ?? 0) > 0,
                    "the first published height was measured at a real width, not \(pane.widthAtFirstHeightPublish.map { "\($0)" } ?? "none") (\(voice), live \(live))")
            let measured = max(PaneMeasurement.height(of: pane), 24)
            #expect(abs(pane.frame.height - measured) <= PanePublisher.convergenceSlack,
                    "the pane still converges: frame \(pane.frame.height) against its measurement \(measured) (\(voice), live \(live))")
        }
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
        for voice in ThemeVoice.allCases {
            withVoice(voice) {
                func made(_ text: String) -> PaneTextView {
                    let view = PaneTextView.makeTakeSurface()
                    view.string = text
                    return view
                }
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
