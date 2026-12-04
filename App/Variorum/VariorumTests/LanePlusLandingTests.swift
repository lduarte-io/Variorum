//
//  LanePlusLandingTests.swift
//  VariorumTests
//
//  **A lane's "+" lands its note without a flash (VX-1148).** Her report:
//  pressing a lane's "+" makes the whole book page flash before the fresh note
//  appears — one insert should not re-render the page.
//
//  The traced mechanism (the record, batch 5): the Outline's column was split
//  into SEGMENTS at every expanded note — runs of small rows, each run its own
//  container keyed by its first row. The mint focuses the new note (focus
//  expands), so when the entries deliver it the run it lands in splits in two,
//  and the run after it is a NEW container: every row below the new note is a
//  new view, and a new small row draws its far placeholder until its first
//  geometry report decides it is near (`OutlineRunRow`'s rule) — a committed
//  frame with every row below the new note blank.
//
//  The pin watches FRAME BY FRAME (`FrameSampler` — a run-loop observer
//  ordered after Core Animation's commit, `BookTagsSwitchPlaceTests`' VX-1126
//  sampler): from the press to the arrival's end, no frame shows a row that was
//  on the page, drawn, as its placeholder (`BookOutlineGeometry.runRowFaces`,
//  recorded in each row's body). The press is the lane "+"'s own act
//  (`BookOutlineGeometry.laneMintDoors`).
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// A week laid out as lanes: `#week`, lanes monday … friday (one tag each),
/// ordered by creation so a new note lands at its lane's end; each note
/// carries a three-line card preview, so the page runs well past the fold.
@MainActor
private func withLanedWeek<T>(
    perLane: [Int] = [2, 3, 3, 3, 3],
    _ body: @MainActor (AppSession, AppDatabase, _ gathering: String, _ byLane: [[String]]) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        // Live uuids: the geometry oracle keys on anchor ids, and suites run
        // in parallel (`BookMintLandingTests`' reason).
        $0.uuid = UUIDGenerator { UUID() }
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1148))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let ops = session.operations
        let week = try ops.createTag(name: "week").id
        let days = ["monday", "tuesday", "wednesday", "thursday", "friday"]
        var dayTags: [String] = []
        for day in days { dayTags.append(try ops.createTag(name: day).id) }
        let gathering = try ops.createReading(
            name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
        try ops.setGatheringLanes(gathering.id, lanes: dayTags.map { .init(rule: .tag($0)) })
        try ops.setReadingSort(gathering.id, field: .createdAt, direction: .asc)
        var byLane: [[String]] = []
        for (lane, count) in perLane.enumerated() {
            var ids: [String] = []
            for n in 0..<count {
                let post = try ops.createPost(title: "\(days[lane]) \(n)")
                _ = try ops.newBlock(
                    in: post.id,
                    text: "Prose of \(days[lane]) \(n). Two afternoons and it still comes back; fork it out "
                        + "whole, because every broken root is another plant by June, and the bed by the "
                        + "gate fills first after rain.")
                try ops.applyTag(week, toPost: post.id)
                try ops.applyTag(dayTags[lane], toPost: post.id)
                ids.append(post.id)
            }
            byLane.append(ids)
        }
        return try await body(session, db, gathering.id, byLane)
    }
}

/// **What each committed frame showed** — a run-loop observer at the
/// `beforeWaiting` stage ordered AFTER Core Animation's commit (order
/// 2,000,000), so it runs once per run-loop turn with that turn's layout
/// committed. Each sample reads the book's DEBUG oracles as that frame left
/// them: every small row's face, every row's top and height, and the page's
/// scroll mark (`BookPageScroll.mark`, read off the page's scroll view).
@MainActor
private final class FrameSampler {
    struct Sample {
        let faces: [String: Bool]
        let tops: [String: CGFloat]
        let heights: [String: CGFloat]
        let mark: CGFloat?
    }

    private(set) var samples: [Sample] = []
    private weak var scroll: NSScrollView?
    private var observer: CFRunLoopObserver?

    init(scroll: NSScrollView?) {
        self.scroll = scroll
        let observer = CFRunLoopObserverCreateWithHandler(
            kCFAllocatorDefault, CFRunLoopActivity.beforeWaiting.rawValue, true, 2_000_001
        ) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.sample() }
        }
        self.observer = observer
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)
    }

    private func sample() {
        samples.append(Sample(
            faces: BookOutlineGeometry.runRowFaces,
            tops: BookOutlineGeometry.anchorTops,
            heights: BookOutlineGeometry.rowHeights,
            mark: scroll.map(BookPageScroll.mark)))
    }

    func stop() {
        guard let observer else { return }
        CFRunLoopRemoveObserver(CFRunLoopGetMain(), observer, .commonModes)
        CFRunLoopObserverInvalidate(observer)
        self.observer = nil
    }
}

/// A laned gathering mounted on a window the landing suites' size, with the
/// book's two observations running by hand (a hosted `.task` does not fire
/// under the test host).
@MainActor
private struct LaneRig {
    static let width: CGFloat = 1100
    static let height: CGFloat = 760

    let readingID: String
    let model: BookViewModel
    let structure: BookStructureModel
    let window: NSWindow
    let hosting: NSView
    let tasks: [Task<Void, Never>]

    static func mount(_ session: AppSession, _ db: AppDatabase, _ readingID: String) async throws -> LaneRig {
        BookOutlineGeometry.forgetAnchorTops()
        BookOutlineGeometry.forgetRowHeights()
        BookOutlineGeometry.forgetRunRowFaces()
        BookOutlineGeometry.forgetOutlinePins()
        BookOutlineGeometry.trace = []
        let model = BookViewModel(session: session, readingID: readingID)
        await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: readingID) })
        let structure = BookStructureModel(session: session, readingID: readingID)
        let tasks = [Task { await model.start() }, Task { await structure.start() }]
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: width, height: height),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(
            rootView: BookView(session: session, readingID: readingID, model: model, structure: structure)
                .environment(ThemeStore(session: session)))
        hosting.frame = NSRect(x: 0, y: 0, width: width, height: height)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        return LaneRig(
            readingID: readingID, model: model, structure: structure, window: window,
            hosting: hosting, tasks: tasks)
    }

    func close() {
        for task in tasks { task.cancel() }
        window.orderOut(nil)
        window.contentView = nil
        window.close()
    }

    func settle(until predicate: () -> Bool, turns: Int = 150) async {
        for _ in 0..<turns {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            Self.pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
            if predicate() { return }
        }
    }

    /// A synchronous hop of the main run loop (`run(until:)` is unavailable
    /// from an async context — the landing suites' `pump`).
    static func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    /// Turns for at least `seconds` of wall time.
    func hold(seconds: TimeInterval) async {
        let until = Date().addingTimeInterval(seconds)
        await settle(until: { Date() >= until }, turns: 600)
    }

    /// The page's scroll view: the tallest document on screen (the landing
    /// suite's reading — the navigator's list is the other, short one).
    var pageScroll: NSScrollView? {
        var found: [NSScrollView] = []
        func walk(_ v: NSView) {
            if let scroll = v as? NSScrollView { found.append(scroll) }
            for sub in v.subviews { walk(sub) }
        }
        walk(hosting)
        return found.max { ($0.documentView?.frame.height ?? 0) < ($1.documentView?.frame.height ?? 0) }
    }

    var viewport: CGFloat? { BookOutlineGeometry.outlineScrolls[readingID]?.viewport }

    /// The landing on `anchor` has ended (the authority's storyboard says so).
    func landed(_ anchor: String) -> Bool {
        BookOutlineGeometry.trace.contains { $0.hasPrefix("\(anchor) DONE:") }
    }
}

@MainActor
@Suite("VX-1148 — a lane's \"+\" lands its note without a flash", .serialized)
struct LanePlusFlashTests {
    /// **RED ON OLD.** At the top of a laned gathering, monday's "+": from the
    /// press to the arrival's end, no committed frame shows a row that stood
    /// on the page, drawn, as its blank placeholder.
    @Test func aLanesPlusDrawsNoBlankFrame() async throws {
        try await withLanedWeek { session, db, gathering, byLane in
            let rig = try await LaneRig.mount(session, db, gathering)
            defer { rig.close() }
            let tuesday = BookOutlineRows.Row.chapterAnchor(BookLanes.key(1))
            await rig.settle(until: {
                rig.structure.lanes.count == 5 && BookOutlineGeometry.runRowFaces[tuesday] == true
                    && rig.viewport != nil
            })
            let viewport = try #require(rig.viewport, "the page reported its height")
            // What the page shows before the press: every small row on it, drawn.
            let tops = BookOutlineGeometry.anchorTops, heights = BookOutlineGeometry.rowHeights
            let shown = Set(BookOutlineGeometry.runRowFaces.filter { anchor, real in
                guard real, let top = tops[anchor], let height = heights[anchor] else { return false }
                return top + height > 0 && top < viewport
            }.keys)
            try #require(shown.contains(tuesday), "the premise: tuesday's heading stands on the page")
            try #require(shown.contains(BookOutlineRows.Row.noteAnchor(byLane[1][0])),
                         "the premise: a row below monday's end is on the page")
            try #require(shown.count >= 5, "the premise: the page is full of rows (\(shown.count))")

            let sampler = FrameSampler(scroll: rig.pageScroll)
            defer { sampler.stop() }
            let press = try #require(BookOutlineGeometry.laneMintDoors[gathering], "the lane \"+\"'s act")
            let before = Set(rig.model.entries.map(\.postID))
            press(0)
            await rig.settle(until: {
                guard let minted = rig.model.focusedPostID, !before.contains(minted) else { return false }
                return rig.landed(BookOutlineRows.Row.noteAnchor(minted))
            }, turns: 400)
            let minted = try #require(rig.model.focusedPostID, "the press made and focused a note")
            try #require(!before.contains(minted), "a new note")
            await rig.hold(seconds: 0.3)
            sampler.stop()

            // A frame is BLANK where a row that stood on the page, drawn, shows
            // its placeholder while it is on the page in that frame.
            var blanks: [String] = []
            for (n, sample) in sampler.samples.enumerated() {
                for anchor in shown where sample.faces[anchor] == false {
                    guard let top = sample.tops[anchor], let height = sample.heights[anchor],
                          top + height > 0, top < viewport else { continue }
                    blanks.append("frame \(n): \(anchor.prefix(18)) at \(Int(top))")
                }
            }
            print("VX-1148 FRAMES:", "samples=\(sampler.samples.count)", "shown=\(shown.count)",
                  "blank=\(blanks.prefix(12))")
            #expect(sampler.samples.count > 3, "non-vacuity: frames were sampled from the press to the arrival")
            #expect(BookOutlineGeometry.anchorTops[BookOutlineRows.Row.noteAnchor(minted)] != nil,
                    "non-vacuity: the new note's row stood on the page")
            #expect(blanks.isEmpty, "no frame shows a row of the page blank: \(blanks.prefix(12))")
        }
    }
}
