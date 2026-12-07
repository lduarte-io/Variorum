//
//  ReadingFlowTitlesPlaceTests.swift
//  VariorumTests
//
//  **VX-1098 — Read's note-titles switch keeps the reading place (Suspected;
//  this pin decides).** In Read ▸ Scroll the "note titles" switch adds or
//  removes a quiet title line above every titled note (VX-881 — a constant
//  lead inside each story row, `FlowNoteTitle.lead`), so every story above the
//  viewport grows or shrinks by that line. The same class in the Outline was
//  proven real by its pin (the VX-1036 ladder's R2-2) and corrected in this
//  run's batch 1 (VX-1102, `OutlinePlaceKeeping`).
//
//  The claim, where she sees it: deep in a book, reading partway into a story
//  with several titled stories above the page's top edge, a toggle of the
//  switch leaves the line she was reading where it was on the page; and from
//  the top of the book a toggle leaves the page at its top. The oracle is the
//  flow's own (`ReadingFlowGeometry.anchorTops` — every row's top in the flow's
//  space, the viewport's top at 0), read after every landing the toggle could
//  start has ended (`ReadingFlowGeometry.trace` — each `LAND` has its `DONE:`).
//  The switch's road is the flow's `noteTitles` input: `BookView` hands
//  `readTitles.shown` straight through (`BookReadTitlesModel.toggle` → the
//  chip beside Scroll · Pages), so the host here drives that one input.
//
//  **HOW IT IS JUDGED (the hallucination guard):** committed ALONE first — a
//  pins-only tree — so the stage runs it before the fix exists. RED there (the
//  deep test's `#expect`s) confirms the finding and the fix commit stands;
//  GREEN there means the finding is HOLLOW, and the fix commit is reverted
//  (`git revert`) and recorded record-only. A failed `#require` is a PREMISE
//  failure — it decides nothing. The at-top test is a GUARD, green on both
//  trees by design (the shipped flow re-lands nothing, so nothing moves a page
//  at its top): it holds the fix to leaving that page alone.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import Observation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// The host's two inputs a pin drives: the switch's value and the reveal slot.
@MainActor
@Observable
final class FlowTitlesPlaceBox {
    var shown = false
    var reveal: String?
    var landedCount = 0
}

/// The flow as the book gives it (`BookView`'s Read ▸ Scroll arm, reduced to
/// the two inputs this pin moves).
private struct TitlesPlaceHost: View {
    let session: AppSession
    let entries: [Queries.ReadingEntry]
    let box: FlowTitlesPlaceBox

    var body: some View {
        ReadingFlowView(
            session: session, readingName: "the flow",
            grouped: [(nil, entries)],
            onWake: { _, _ in },
            reveal: box.reveal,
            onRevealLanded: {
                box.landedCount += 1
                box.reveal = nil
            },
            noteTitles: box.shown)
    }
}

private let placeWindowWidth: CGFloat = 1000
private let placeWindowHeight: CGFloat = 760

@MainActor
@Suite("VX-1098 — Read's note-titles switch keeps the reading place (hosted)", .serialized, .leftWindowsLetGo)
struct ReadingFlowTitlesPlaceTests {
    /// ONE tolerance with the flow's landing (`LandingPolicy.readingFlow`).
    static let tolerance: CGFloat = ReadingFlowView.landingTolerance

    private nonisolated static func pumpRunLoop(_ seconds: TimeInterval) {
        MainActor.assumeIsolated {
            RunLoop.main.run(until: Date().addingTimeInterval(seconds))
        }
    }

    private func settle(
        _ window: NSWindow, _ hosting: NSView, timeout: TimeInterval,
        until predicate: () -> Bool
    ) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if predicate() { return true }
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            Self.pumpRunLoop(0.03)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
        }
        return predicate()
    }

    /// Turns for at least `seconds` of wall time (a landing's hold is wall
    /// time, so a turn count alone would not cover it).
    private func hold(_ window: NSWindow, _ hosting: NSView, seconds: TimeInterval) async {
        let until = Date().addingTimeInterval(seconds)
        _ = await settle(window, hosting, timeout: seconds + 1) { Date() >= until }
    }

    /// The flow's scroll view (the only one in this host).
    private func flowScroll(in view: NSView) -> NSScrollView? {
        if let scroll = view as? NSScrollView { return scroll }
        for sub in view.subviews {
            if let found = flowScroll(in: sub) { return found }
        }
        return nil
    }

    private func documentHeight(_ view: NSView) -> CGFloat {
        flowScroll(in: view)?.documentView?.frame.height ?? 0
    }

    /// Move the page by `points` (positive = down) the programmatic way — the
    /// clip view (the landing suites' road; a clip scroll carries no scroll
    /// phase, so the flow never reads it as a landing's end).
    private func scrollPage(_ hosting: NSView, by points: CGFloat) throws {
        let scroll = try #require(flowScroll(in: hosting), "the flow's scroll view")
        let clip = scroll.contentView
        clip.scroll(to: NSPoint(x: 0, y: clip.bounds.origin.y + points))
        scroll.reflectScrolledClipView(clip)
    }

    /// Every landing started since `mark` has ended (each `LAND` line has a
    /// `DONE:` after it) — the authority's own storyboard.
    private func landingsQuiet(since mark: Int) -> Bool {
        let trace = ReadingFlowGeometry.trace
        let lines = trace.count > mark ? Array(trace[mark...]) : []
        var open: Set<String> = []
        for line in lines {
            if line.hasSuffix(" LAND") {
                open.insert(String(line.dropLast(" LAND".count)))
            } else if let range = line.range(of: " DONE:") {
                open.remove(String(line[..<range.lowerBound]))
            }
        }
        return open.isEmpty
    }

    /// Titled stories (every block a paragraph of the Sherlock line) in a
    /// fresh world — the title-lines suite's fixture, shorter stories.
    private func withStories<T>(
        count: Int, blocks: Int, seed: UInt64,
        _ body: @MainActor (AppSession, [Queries.ReadingEntry]) async throws -> T
    ) async throws -> T {
        let db = try AppDatabase.inMemory()
        return try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: seed))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            var entries: [Queries.ReadingEntry] = []
            for p in 0..<count {
                let post = try session.operations.createPost(title: "story \(p)")
                for b in 0..<blocks {
                    _ = try session.operations.newBlock(
                        in: post.id,
                        text: "Paragraph \(b) of story \(p). We were seated at breakfast one "
                            + "morning, my wife and I, when the maid brought in a telegram. It was "
                            + "from Sherlock Holmes and ran in this way: have you a couple of days "
                            + "to spare, and will you come with me to the west of England?")
                }
                entries.append(Queries.ReadingEntry(
                    postID: post.id, title: "story \(p)", entryDate: nil, sectionPath: nil))
            }
            return try await body(session, entries)
        }
    }

    private func mount(
        session: AppSession, entries: [Queries.ReadingEntry], box: FlowTitlesPlaceBox
    ) -> (NSWindow, NSHostingView<AnyView>) {
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: placeWindowWidth, height: placeWindowHeight),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(rootView: AnyView(
            TitlesPlaceHost(session: session, entries: entries, box: box)
                .environment(ThemeStore(session: session))))
        hosting.frame = NSRect(x: 0, y: 0, width: placeWindowWidth, height: placeWindowHeight)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        return (window, hosting)
    }

    /// Where a titled story's PROSE begins on the page — its row's top plus
    /// the title line's lead while titles are shown (the line rides inside the
    /// row, above the prose, `FlowStoryRow`). The line she is reading moves
    /// exactly when this does.
    private func proseTop(_ postID: String, shown: Bool) -> CGFloat? {
        ReadingFlowGeometry.anchorTops[postID].map { $0 + (shown ? FlowNoteTitle.lead : 0) }
    }

    /// **RED ON OLD — VX-1098's confirm.** Settled on the sixth of eight titled
    /// stories, then 400 pt into its prose (five titled stories above the top
    /// edge), the switch turned to shown and back to hidden: each toggle
    /// leaves the line she was reading where it was on the page, within the
    /// flow's landing tolerance. Old: every story above the edge gains (loses)
    /// its 25-pt line while the scroll offset stays, so the page moved by six
    /// lines — 150 pt — under her.
    @Test func deepInABookATitlesToggleLeavesTheLineSheWasReadingWhereItWas() async throws {
        try await withStories(count: 8, blocks: 30, seed: 1098) { session, entries in
            ReadingFlowGeometry.forgetAnchorTops()
            ReadingFlowGeometry.trace = []
            let box = FlowTitlesPlaceBox()
            let (window, hosting) = mount(session: session, entries: entries, box: box)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let reading = entries[5].postID
            let next = entries[6].postID
            let mounted = await settle(window, hosting, timeout: 15) {
                documentHeight(hosting) > 8 * 1500
                    && ReadingFlowGeometry.anchorTops[reading] != nil
            }
            try #require(mounted, "the premise: the flow mounted at its honest height (\(documentHeight(hosting)))")

            // Where she is: the sixth story landed at the top of the page…
            let anchor = FlowRows.anchor(reading)
            box.reveal = reading
            let landed = await settle(window, hosting, timeout: 10) {
                ReadingFlowGeometry.trace.contains { $0.hasPrefix("\(anchor) DONE:") }
                    && abs(ReadingFlowGeometry.anchorTops[reading] ?? .infinity) <= Self.tolerance
            }
            try #require(landed,
                         "the premise: the reveal settled the story at the top (\(String(describing: ReadingFlowGeometry.anchorTops[reading])))")
            // …and she read on into it: 400 pt down its prose.
            try scrollPage(hosting, by: 400)
            _ = await settle(window, hosting, timeout: 0.6) { false }
            let into = try #require(ReadingFlowGeometry.anchorTops[reading])
            try #require(into < -300 && into > -500,
                         "the premise: the page stands about 400 pt into the story (\(into))")
            for p in 0..<5 {
                let top = try #require(ReadingFlowGeometry.anchorTops[entries[p].postID])
                try #require(top < -Self.tolerance, "the premise: story \(p) stands above the top edge (\(top))")
            }
            let nextTop = try #require(ReadingFlowGeometry.anchorTops[next])
            try #require(nextTop > placeWindowHeight / 2,
                         "the premise: the story she reads fills the page (the next starts at \(nextTop))")

            for shown in [true, false] {
                let lineBefore = try #require(proseTop(reading, shown: !shown))
                let nextBefore = try #require(ReadingFlowGeometry.anchorTops[next])
                let heightBefore = documentHeight(hosting)
                let mark = ReadingFlowGeometry.trace.count
                // THE SWITCH'S ROAD — the one input `BookView` hands the flow.
                box.shown = shown

                // The premise: the toggle reached every row — the column grew
                // (shrank) by eight title lines, whatever the page then does.
                let change = CGFloat(entries.count) * FlowNoteTitle.lead * (shown ? 1 : -1)
                let reached = await settle(window, hosting, timeout: 3) {
                    abs(documentHeight(hosting) - heightBefore - change) <= 2
                }
                try #require(reached,
                             "titles \(shown): the column changed by \(change) (\(heightBefore) → \(documentHeight(hosting)))")

                // Every landing the toggle could start has had its hold and
                // ended; then where is the line she was reading?
                await hold(window, hosting, seconds: ReadingFlowView.landingPolicy.minimumHold + 0.75)
                _ = await settle(window, hosting, timeout: 6) { landingsQuiet(since: mark) }
                let lineAfter = proseTop(reading, shown: shown)
                let nextAfter = ReadingFlowGeometry.anchorTops[next]
                print("VX-1098 PLACE (titles \(shown ? "shown" : "hidden")):",
                      "the line she was reading \(lineBefore) → \(String(describing: lineAfter));",
                      "the next story \(nextBefore) → \(String(describing: nextAfter));",
                      ReadingFlowGeometry.trace[min(mark, ReadingFlowGeometry.trace.count)...]
                        .suffix(12).joined(separator: " | "))
                #expect(abs((lineAfter ?? .infinity) - lineBefore) <= Self.tolerance,
                        "titles \(shown ? "shown" : "hidden"): the line she was reading stays where it was on the page, not \(String(describing: lineAfter.map { $0 - lineBefore })) pt away")
                #expect(abs((nextAfter ?? .infinity) - nextBefore) <= Self.tolerance,
                        "titles \(shown ? "shown" : "hidden"): …so the story below it stands where it stood too")
            }
        }
    }

    /// **The guard (green on both trees by design).** From the top of the
    /// book a toggle leaves the page at its top: nothing stands above its top
    /// edge, so nothing the toggle grows can move what she sees — and the fix
    /// must not move it either (batch 1's VX-1102 report, in this surface).
    @Test func fromTheTopOfTheBookATitlesToggleLeavesThePageAtItsTop() async throws {
        try await withStories(count: 4, blocks: 30, seed: 1099) { session, entries in
            ReadingFlowGeometry.forgetAnchorTops()
            ReadingFlowGeometry.trace = []
            let box = FlowTitlesPlaceBox()
            let (window, hosting) = mount(session: session, entries: entries, box: box)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let mounted = await settle(window, hosting, timeout: 15) {
                documentHeight(hosting) > 4 * 1500
                    && ReadingFlowGeometry.anchorTops["flow-title"] != nil
                    && ReadingFlowGeometry.anchorTops[entries[0].postID] != nil
            }
            try #require(mounted, "the premise: the flow mounted at its honest height")
            _ = await settle(window, hosting, timeout: 0.6) { false }
            let scroll = try #require(flowScroll(in: hosting), "the flow's scroll view")
            let start = scroll.contentView.bounds.origin.y
            let titleTop = try #require(ReadingFlowGeometry.anchorTops["flow-title"])
            try #require(titleTop >= 0 && titleTop < 120,
                         "the premise: the page stands at its top, the book's title on it (\(titleTop))")

            for shown in [true, false] {
                let heightBefore = documentHeight(hosting)
                let mark = ReadingFlowGeometry.trace.count
                box.shown = shown
                let change = CGFloat(entries.count) * FlowNoteTitle.lead * (shown ? 1 : -1)
                let reached = await settle(window, hosting, timeout: 3) {
                    abs(documentHeight(hosting) - heightBefore - change) <= 2
                }
                try #require(reached, "titles \(shown): the column changed by \(change)")
                await hold(window, hosting, seconds: ReadingFlowView.landingPolicy.minimumHold + 0.75)
                _ = await settle(window, hosting, timeout: 6) { landingsQuiet(since: mark) }
                let origin = scroll.contentView.bounds.origin.y
                let top = ReadingFlowGeometry.anchorTops["flow-title"]
                print("VX-1098 AT THE TOP (titles \(shown ? "shown" : "hidden")): offset \(start) → \(origin);",
                      "the title \(titleTop) → \(String(describing: top))")
                #expect(abs(origin - start) <= 1,
                        "titles \(shown ? "shown" : "hidden"): the page stays at its top, not \(origin - start) pt down")
                #expect(abs((top ?? .infinity) - titleTop) <= 1,
                        "titles \(shown ? "shown" : "hidden"): the book's title stays where it was")
            }
        }
    }
}
