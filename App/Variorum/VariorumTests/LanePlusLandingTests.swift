//
//  LanePlusLandingTests.swift
//  VariorumTests
//
//  **A lane's "+" lands its note without a flash (VX-1148), moving the page
//  only as far as it must (VX-1147)** — the second suite's own header says
//  its mechanism. VX-1148's report:
//  pressing a lane's "+" makes the whole book page flash before the fresh note
//  appears — one insert should not re-render the page.
//
//  Two ways a committed frame can show the page blank under the new note, each
//  pinned FRAME BY FRAME (`FrameSampler` — a run-loop observer ordered after
//  Core Animation's commit, `BookTagsSwitchPlaceTests`' VX-1126 sampler), from
//  the press to the arrival's end:
//  - the new note's row standing its first frame on the unmeasured guess
//    (`expandedUnknown`, 800 pt), every row under it pushed off the page
//    (`aLanesPlusNeverEmptiesThePageUnderTheNewNote`, read off each row's top);
//  - a row on the page re-made as a new view by the insert around it, drawing
//    its far placeholder until its first geometry report decides it is near
//    (`OutlineRunRow`'s rule; each row is one direct child of the column,
//    keyed by its own id, so an insert re-makes no other row) —
//    `aLanesPlusDrawsNoBlankFrame`, read off each small row's face
//    (`BookOutlineGeometry.runRowFaces`, recorded in its body).
//  The press is the lane "+"'s own act (`BookOutlineGeometry.laneMintDoors`).
//
//  The same face, read the same way, for the one small row that must be new
//  where the page already stands: a note collapsing to its card draws the card
//  from its first frame (`OutlineCollapseFaceTests`, A-1232-11); and for a
//  gathering grouped by a tag, whose tag-path headings keep their identity
//  under a mint or an arrival above them (`TagPathHeadingIdentityTests`,
//  A-1232-10).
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
        let at: CFAbsoluteTime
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
            at: CFAbsoluteTimeGetCurrent(),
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

    /// Mounts without clearing the shared DEBUG oracles: every read here is
    /// by this book's own anchors and id (live uuids), so a suite running
    /// beside it keeps its own registrations.
    static func mount(_ session: AppSession, _ db: AppDatabase, _ readingID: String) async throws -> LaneRig {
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
@Suite("VX-1148 — a lane's \"+\" lands its note without a flash", .serialized, .leftWindowsLetGo)
struct LanePlusFlashTests {
    /// The flash guard's repetition knob: one press by default; a window asks
    /// for more with `TEST_RUNNER_VARIORUM_LANE_FLASH_REPS=N` in front of
    /// `xcodebuild` (the host sees it without the prefix).
    nonisolated static let flashReps: [Int] = {
        let asked = ProcessInfo.processInfo.environment["VARIORUM_LANE_FLASH_REPS"]
            .flatMap { Int($0) } ?? 1
        return Array(1...max(1, asked))
    }()

    /// **RED ON OLD** (a column drawn in segments, where the insert re-keyed
    /// the run of small rows after the new note): at the top of a laned
    /// gathering, monday's "+": from the press to the arrival's end, no
    /// committed frame shows a row that stood on the page, drawn, as its blank
    /// placeholder. A re-made row starts far and draws its placeholder until
    /// its first geometry report's hop to the next main-queue turn has made it
    /// near and a later update has drawn it; whether a committed frame lands in
    /// that stretch is the delivery's timing against the rig's turns (about one
    /// press in three here, nearly every press in the app), so the knob
    /// repeats the press.
    @Test(arguments: LanePlusFlashTests.flashReps)
    func aLanesPlusDrawsNoBlankFrame(_ rep: Int) async throws {
        try await withLanedWeek { session, db, gathering, byLane in
            let rig = try await LaneRig.mount(session, db, gathering)
            defer { rig.close() }
            let tuesday = BookOutlineRows.Row.chapterAnchor(BookLanes.key(1))
            await rig.settle(until: {
                rig.structure.lanes.count == 5 && BookOutlineGeometry.runRowFaces[tuesday] == true
                    && rig.viewport != nil
            })
            let viewport = try #require(rig.viewport, "the page reported its height")
            // What the page shows before the press: every small row of THIS
            // book on it, drawn.
            let mine = Set(BookView.outlineRows(structure: rig.structure, entries: rig.model.entries).map(\.id))
            let tops = BookOutlineGeometry.anchorTops, heights = BookOutlineGeometry.rowHeights
            let shown = Set(BookOutlineGeometry.runRowFaces.filter { anchor, real in
                guard real, mine.contains(anchor), let top = tops[anchor], let height = heights[anchor]
                else { return false }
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
            let arrivalEnd = sampler.samples.count
            let minted = try #require(rig.model.focusedPostID, "the press made and focused a note")
            try #require(!before.contains(minted), "a new note")
            await rig.hold(seconds: 0.3)
            sampler.stop()

            let newAnchor = BookOutlineRows.Row.noteAnchor(minted)
            #expect(sampler.samples.count > 3, "non-vacuity: frames were sampled from the press to the arrival")
            #expect(BookOutlineGeometry.anchorTops[newAnchor] != nil,
                    "non-vacuity: the new note's row stood on the page")
            // A frame is BLANK where a row that stood on the page, drawn, shows
            // its placeholder while it is on the page in that frame; each blank
            // names its row's place from the new note in the column's order
            // (+1: the row right under it), for the log.
            let order = BookView.outlineRows(structure: rig.structure, entries: rig.model.entries).map(\.id)
            let newIndex = order.firstIndex(of: newAnchor)
            var blankFrames: [Int] = []
            var blanks: [String] = []
            for (n, sample) in sampler.samples.enumerated() {
                var blank = false
                for anchor in shown.sorted() where sample.faces[anchor] == false {
                    guard let top = sample.tops[anchor], let height = sample.heights[anchor],
                          top + height > 0, top < viewport else { continue }
                    blank = true
                    var place = "?"
                    if let index = order.firstIndex(of: anchor), let newIndex {
                        place = (index > newIndex ? "+" : "") + String(index - newIndex)
                    }
                    blanks.append("frame \(n): \(anchor.prefix(18)) at \(Int(top)) (row \(place))")
                }
                if blank { blankFrames.append(n) }
            }
            if let first = blankFrames.first, let last = blankFrames.last {
                let span = sampler.samples[last].at - sampler.samples[first].at
                blanks.insert("the blank frames \(first)–\(last), \(Int((span * 1000).rounded())) ms", at: 0)
            }
            print("VX-1148 FRAMES:", "rep=\(rep)", "samples=\(sampler.samples.count)", "shown=\(shown.count)",
                  "arrival ended at frame \(arrivalEnd)", "blank=\(blanks)")
            #expect(blankFrames.isEmpty, "no frame shows a row of the page blank: \(blanks.prefix(12))")
        }
    }

    /// **RED ON OLD** (every tree before the arrival's row mounted from its
    /// first frame): at the top of a laned gathering, monday's "+": every row
    /// that stood on the page before the press and stands on it after the
    /// arrival stands on it in EVERY frame between — the new note pushes the
    /// rows under it down by its own height, never off the page. The new row's
    /// first frame on the unmeasured guess (`expandedUnknown`, 800 pt) pushed
    /// them off for a frame: the page empty under the new note's header.
    @Test func aLanesPlusNeverEmptiesThePageUnderTheNewNote() async throws {
        try await withLanedWeek { session, db, gathering, byLane in
            let rig = try await LaneRig.mount(session, db, gathering)
            defer { rig.close() }
            let tuesday = BookOutlineRows.Row.chapterAnchor(BookLanes.key(1))
            await rig.settle(until: {
                rig.structure.lanes.count == 5 && BookOutlineGeometry.runRowFaces[tuesday] == true
                    && rig.viewport != nil
            })
            let viewport = try #require(rig.viewport, "the page reported its height")
            func onPage(_ anchor: String, _ tops: [String: CGFloat], _ heights: [String: CGFloat]) -> Bool {
                guard let top = tops[anchor], let height = heights[anchor] else { return false }
                return top + height > 0 && top < viewport
            }
            let mine = Set(BookView.outlineRows(structure: rig.structure, entries: rig.model.entries).map(\.id))
            let before = mine.filter {
                onPage($0, BookOutlineGeometry.anchorTops, BookOutlineGeometry.rowHeights)
            }
            try #require(before.contains(tuesday), "the premise: tuesday's heading stands on the page")
            try #require(before.contains(BookOutlineRows.Row.noteAnchor(byLane[1][0])),
                         "the premise: a row below monday's end is on the page")

            let sampler = FrameSampler(scroll: rig.pageScroll)
            defer { sampler.stop() }
            let press = try #require(BookOutlineGeometry.laneMintDoors[gathering], "the lane \"+\"'s act")
            let notes = Set(rig.model.entries.map(\.postID))
            press(0)
            await rig.settle(until: {
                guard let minted = rig.model.focusedPostID, !notes.contains(minted) else { return false }
                return rig.landed(BookOutlineRows.Row.noteAnchor(minted))
            }, turns: 400)
            let minted = try #require(rig.model.focusedPostID, "the press made and focused a note")
            try #require(!notes.contains(minted), "a new note")
            await rig.hold(seconds: 0.3)
            sampler.stop()

            // The rows on the page before the press AND after the arrival —
            // with 60 pt to spare at the page's foot, so a line's settling in
            // the new note's surfaces can never decide the claim; the guess
            // pushed rows 800 pt.
            let kept = before.filter {
                onPage($0, BookOutlineGeometry.anchorTops, BookOutlineGeometry.rowHeights)
                    && (BookOutlineGeometry.anchorTops[$0] ?? viewport) < viewport - 60
            }
            try #require(kept.contains(tuesday),
                         "the premise: tuesday's heading, right under the new note, is still on the page")
            var gone: [String] = []
            for (n, sample) in sampler.samples.enumerated() {
                for anchor in kept where !onPage(anchor, sample.tops, sample.heights) {
                    gone.append("frame \(n): \(anchor.prefix(18)) at \(sample.tops[anchor].map { Int($0) } ?? -1)")
                }
            }
            let newAnchor = BookOutlineRows.Row.noteAnchor(minted)
            print("VX-1148 PAGE:", "samples=\(sampler.samples.count)", "kept=\(kept.count)",
                  "new row stood=\(sampler.samples.compactMap { $0.heights[newAnchor] }.prefix(8).map { Int($0) })",
                  "gone=\(gone.prefix(12))")
            #expect(sampler.samples.count > 3, "non-vacuity: frames were sampled from the press to the arrival")
            #expect(gone.isEmpty, "no frame pushes a row of the page off it: \(gone.prefix(12))")
        }
    }
}

// MARK: - A-1232-11 — a note collapsing to its card draws the card from its first frame

/// A book of `notes` notes in hand order, no chapters, each with a three-line
/// card preview (the flat book the class probe measured the collapse on).
@MainActor
private func withFlatBook<T>(
    notes count: Int = 12,
    _ body: @MainActor (AppSession, AppDatabase, _ book: String, _ notes: [String]) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        // Live uuids: the oracles key on anchor ids, and suites run in parallel.
        $0.uuid = UUIDGenerator { UUID() }
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1232))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let ops = session.operations
        let book = try ops.createReading(name: "collapse", kind: .book)
        var ids: [String] = []
        for n in 0..<count {
            let post = try ops.createPost(title: "note \(n)")
            _ = try ops.newBlock(
                in: post.id,
                text: "Prose of note \(n). Two afternoons and it still comes back; fork it out whole, "
                    + "because every broken root is another plant by June, and the bed by the gate "
                    + "fills first after rain.")
            try ops.addPostToReading(post.id, to: book.id)
            ids.append(post.id)
        }
        return try await body(session, db, book.id, ids)
    }
}

@MainActor
@Suite("A-1232-11 — a note collapsing to its card draws its card from the first frame", .serialized, .leftWindowsLetGo)
struct OutlineCollapseFaceTests {
    /// **RED ON OLD** (every small row born far, whatever the page knew of its
    /// place): a note on the page, open, then collapsed. Its card is a NEW row
    /// (the row changes form, card ⇄ open note), at a place the page reported a
    /// moment ago; born far, it drew its placeholder in the first frame after
    /// the collapse until its first report's hop had made it near — measured 8
    /// reps of 8 on the tree before. The claim: in no sampled frame from the
    /// collapse on does the card, standing on the page, show its placeholder.
    ///
    /// The face store keeps a removed row's LAST face (the card's `true` from
    /// before the expansion), so the claim stands on two non-vacuity facts per
    /// rep: the card's row was made anew (`BookOutlineRowMakes`), and the last
    /// frame shows it drawn, at a card's height (shorter than the open note).
    @Test func aNoteCollapsingToItsCardNeverDrawsItsPlaceholder() async throws {
        try await withFlatBook { session, db, book, notes in
            let rig = try await LaneRig.mount(session, db, book)
            defer { rig.close() }
            await rig.settle(until: { rig.model.entries.count == notes.count && rig.viewport != nil })
            let viewport = try #require(rig.viewport, "the page reported its height")
            func onPage(_ anchor: String, _ tops: [String: CGFloat], _ heights: [String: CGFloat]) -> Bool {
                guard let top = tops[anchor], let height = heights[anchor] else { return false }
                return top + height > 0 && top < viewport
            }
            let target = notes[1]
            let anchor = BookOutlineRows.Row.noteAnchor(target)
            var report: [String] = []
            var blankReps: [Int] = []
            for rep in 1...8 {
                rig.model.expand(target)
                await rig.settle(until: { false }, turns: 40)
                try #require(rig.model.isExpanded(target), "rep \(rep): the premise — the note opened")
                let openHeight = BookOutlineGeometry.rowHeights[anchor] ?? 0
                try #require(onPage(anchor, BookOutlineGeometry.anchorTops, BookOutlineGeometry.rowHeights),
                             "rep \(rep): the premise — the open note stands on the page")
                let madeBefore = BookOutlineRowMakes.makes(book)[anchor] ?? 0

                let sampler = FrameSampler(scroll: rig.pageScroll)
                rig.model.collapse(target)
                await rig.settle(until: { false }, turns: 40)
                sampler.stop()

                #expect(!rig.model.isExpanded(target), "rep \(rep): the note collapsed")
                #expect((BookOutlineRowMakes.makes(book)[anchor] ?? 0) > madeBefore,
                        "rep \(rep): non-vacuity — the card is a new row, and its body ran")
                #expect(sampler.samples.count > 3, "rep \(rep): non-vacuity — frames were sampled")
                let last = sampler.samples.last
                #expect(last?.faces[anchor] == true && (last?.heights[anchor] ?? .infinity) < openHeight,
                        "rep \(rep): non-vacuity — the last frame shows the card drawn, shorter than the open note")
                var blank: [Int] = []
                for (n, sample) in sampler.samples.enumerated()
                where sample.faces[anchor] == false && onPage(anchor, sample.tops, sample.heights) {
                    blank.append(n)
                }
                if !blank.isEmpty { blankReps.append(rep) }
                report.append("rep \(rep): the card blank in frames \(blank) of \(sampler.samples.count)")
            }
            print("A-1232-11 COLLAPSE:", report)
            #expect(blankReps.isEmpty,
                    "a collapsing note's card never stands on the page as its placeholder (reps \(blankReps))")
        }
    }
}

// MARK: - A-1232-13 — opening a note never empties the page under it

@MainActor
@Suite("A-1232-13 — opening a note never empties the page under it", .serialized, .leftWindowsLetGo)
struct OutlineExpandPageTests {
    /// The flat book of twelve, its third note emptied (no block at all).
    private func withBook<T>(
        _ body: @MainActor (AppSession, AppDatabase, _ book: String, _ notes: [String]) async throws -> T
    ) async throws -> T {
        try await withFlatBook { session, db, book, notes in
            let blocks = try await db.read { db in
                try String.fetchAll(db, sql: """
                    SELECT block_id FROM container_block WHERE container_id = ? AND deleted_at IS NULL
                    """, arguments: [notes[2]])
            }
            for block in blocks { try session.operations.deleteBlock(block) }
            return try await body(session, db, book, notes)
        }
    }

    /// One act, sampled: every row that stood on the page before it (60 pt
    /// clear of its foot) and stands there after it settles must stand on the
    /// page in EVERY committed frame between. Returns the rows that left.
    private func gone(
        _ rig: LaneRig, viewport: CGFloat, excluding acted: String, _ act: () -> Void
    ) async -> (gone: [String], kept: Int, samples: Int) {
        func onPage(_ anchor: String, _ tops: [String: CGFloat], _ heights: [String: CGFloat]) -> Bool {
            guard let top = tops[anchor], let height = heights[anchor] else { return false }
            return top + height > 0 && top < viewport
        }
        let mine = Set(BookView.outlineRows(structure: rig.structure, entries: rig.model.entries).map(\.id))
            .subtracting([acted])
        let before = mine.filter { onPage($0, BookOutlineGeometry.anchorTops, BookOutlineGeometry.rowHeights) }
        let sampler = FrameSampler(scroll: rig.pageScroll)
        act()
        await rig.hold(seconds: 1.5)
        sampler.stop()
        let kept = before.filter {
            onPage($0, BookOutlineGeometry.anchorTops, BookOutlineGeometry.rowHeights)
                && (BookOutlineGeometry.anchorTops[$0] ?? viewport) < viewport - 60
        }
        var gone: [String] = []
        for (n, sample) in sampler.samples.enumerated() {
            for anchor in kept.sorted() where !onPage(anchor, sample.tops, sample.heights) {
                gone.append("frame \(n): \(anchor.prefix(18)) at \(sample.tops[anchor].map { Int($0) } ?? -1)")
            }
        }
        return (gone, kept.count, sampler.samples.count)
    }

    /// **RED ON OLD** (an opened note's row stood its first frames on its
    /// surface's placeholder — for a note never measured at this width the
    /// unmeasured guess, `expandedUnknown`, taller than the page — until its
    /// near-band report's hop mounted the surface: every row under it off
    /// the page, about 83 ms in the live app): a card on the page opened by
    /// its ▸ pushes the rows under it down by its own growth, never off the
    /// page. Three notes: an empty one, one with text and no remembered size
    /// (its first open), the same one again with the size it remembered;
    /// and each one's collapse, the guard on the way back.
    @Test func openingANoteNeverPushesThePageUnderItOffThePage() async throws {
        try await withBook { session, db, book, notes in
            let rig = try await LaneRig.mount(session, db, book)
            defer { rig.close() }
            await rig.settle(until: { rig.model.entries.count == notes.count && rig.viewport != nil })
            let viewport = try #require(rig.viewport, "the page reported its height")
            var report: [String] = []
            var failures: [String] = []
            for (what, note) in [("an empty note", notes[2]), ("a first open", notes[1]), ("a remembered size", notes[1])] {
                let anchor = BookOutlineRows.Row.noteAnchor(note)
                await rig.settle(until: { false }, turns: 20)
                try #require(
                    BookOutlineGeometry.anchorTops[anchor].map { $0 >= 0 && $0 < viewport / 2 } == true,
                    "the premise: \(what)'s card stands in the page's upper half")
                let opened = await gone(rig, viewport: viewport, excluding: anchor) { rig.model.expand(note) }
                #expect(rig.model.isExpanded(note), "\(what): the note opened")
                #expect(opened.kept >= 3 && opened.samples > 3,
                        "non-vacuity (\(what)): rows under it stayed on the page and frames were sampled (\(opened.kept), \(opened.samples))")
                if !opened.gone.isEmpty { failures.append("open, \(what): \(opened.gone.prefix(6))") }
                let closed = await gone(rig, viewport: viewport, excluding: anchor) { rig.model.collapse(note) }
                if !closed.gone.isEmpty { failures.append("close, \(what): \(closed.gone.prefix(6))") }
                report.append("\(what): open gone \(opened.gone.count) of \(opened.samples) frames, kept \(opened.kept); "
                              + "close gone \(closed.gone.count) of \(closed.samples), kept \(closed.kept)")
            }
            print("A-1232-13 EXPAND:", report)
            #expect(failures.isEmpty, "no frame pushes a row of the page off it: \(failures)")
        }
    }
}

// MARK: - A-1232-10 — a tag-path heading keeps its identity under an insert above it

/// A gathering grouped by a tag root (`week`, with children `week/monday` and
/// `week/tuesday`), newest first, so a new note — minted or arriving —
/// stands at the page's top, above both tag-path headings. Tuesday's three
/// notes are made first, monday's three after, so monday's heading leads.
@MainActor
private func withTagGroupedWeek<T>(
    _ body: @MainActor (AppSession, AppDatabase, _ gathering: String, _ tags: [String: String]) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        // Live uuids: the oracles key on anchor ids, and suites run in parallel.
        $0.uuid = UUIDGenerator { UUID() }
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1210))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let ops = session.operations
        let week = try ops.createTag(name: "week").id
        let monday = try ops.createTag(parent: week, name: "monday").id
        let tuesday = try ops.createTag(parent: week, name: "tuesday").id
        let gathering = try ops.createReading(
            name: "grouped week", kind: .gathering, sortField: .createdAt, sortDir: .desc,
            groupingTagId: week, querySpec: try RuleGrammar.encode(.tag(week)))
        for (day, tag) in [("tuesday", tuesday), ("monday", monday)] {
            for n in 0..<3 {
                let post = try ops.createPost(title: "\(day) \(n)")
                _ = try ops.newBlock(
                    in: post.id,
                    text: "Prose of \(day) \(n). Two afternoons and it still comes back; fork it out whole, "
                        + "because every broken root is another plant by June.")
                try ops.applyTag(tag, toPost: post.id)
            }
        }
        return try await body(session, db, gathering.id, ["week": week, "monday": monday, "tuesday": tuesday])
    }
}

@MainActor
@Suite("A-1232-10 — a tag-path heading keeps its identity under an insert above it", .serialized, .leftWindowsLetGo)
struct TagPathHeadingIdentityTests {
    /// The page's tag-path headings, by id, in this book's rows.
    private func headings(_ rig: LaneRig) -> [String] {
        BookView.outlineRows(structure: rig.structure, entries: rig.model.entries).compactMap {
            if case .tagHeading = $0 { return $0.id } else { return nil }
        }
    }

    /// **RED ON OLD** (a heading's id was its first note's index, so an insert
    /// above re-keyed every heading below it — a new view drawing its far
    /// placeholder until its first report): the gathering's mint (the general
    /// door's road — `newPostInGathering`, then the arrival) and a note
    /// arriving through the book's observation, each at the top of the page,
    /// re-make neither tag-path heading (`BookOutlineRowMakes`); and no frame
    /// from the mint's press to its arrival's end shows a row that stood on
    /// the page, drawn, as its placeholder (the flash guard's rule).
    @Test func aMintOrAnArrivalAboveReMakesNoTagPathHeading() async throws {
        try await withTagGroupedWeek { session, db, gathering, tags in
            let rig = try await LaneRig.mount(session, db, gathering)
            defer { rig.close() }
            await rig.settle(until: { rig.model.entries.count == 6 && rig.viewport != nil })
            let viewport = try #require(rig.viewport, "the page reported its height")
            let before = headings(rig)
            try #require(before.count == 2, "the premise: monday's and tuesday's headings (\(before))")
            await rig.settle(until: { before.allSatisfy { BookOutlineGeometry.runRowFaces[$0] == true } })
            try #require(before.allSatisfy { BookOutlineGeometry.runRowFaces[$0] == true },
                         "the premise: both headings stand drawn on the page")

            // The mint, at the top (it wears the rule's #week alone: no heading).
            let mine = Set(BookView.outlineRows(structure: rig.structure, entries: rig.model.entries).map(\.id))
            let tops = BookOutlineGeometry.anchorTops, heights = BookOutlineGeometry.rowHeights
            let shown = Set(BookOutlineGeometry.runRowFaces.filter { anchor, real in
                guard real, mine.contains(anchor), let top = tops[anchor], let height = heights[anchor]
                else { return false }
                return top + height > 0 && top < viewport
            }.keys)
            var made = BookOutlineRowMakes.makes(gathering)
            let sampler = FrameSampler(scroll: rig.pageScroll)
            let mintedID = await rig.structure.newPostInGathering()
            let minted = try #require(mintedID, "the gathering's mint made a note")
            await rig.model.arrive(at: minted)
            await rig.settle(until: { rig.landed(BookOutlineRows.Row.noteAnchor(minted)) }, turns: 400)
            await rig.hold(seconds: 0.3)
            sampler.stop()
            #expect(headings(rig) == before, "the headings keep their ids under the mint: \(headings(rig))")
            var after = BookOutlineRowMakes.makes(gathering)
            let remadeByTheMint = before.filter { (after[$0] ?? 0) > (made[$0] ?? 0) }
            var blanks: [String] = []
            for (n, sample) in sampler.samples.enumerated() {
                for anchor in shown.sorted() where sample.faces[anchor] == false {
                    guard let top = sample.tops[anchor], let height = sample.heights[anchor],
                          top + height > 0, top < viewport else { continue }
                    blanks.append("frame \(n): \(anchor.prefix(18)) at \(Int(top))")
                }
            }
            #expect(sampler.samples.count > 3, "non-vacuity: frames were sampled from the press to the arrival")
            #expect(remadeByTheMint.isEmpty, "the mint above re-made no tag-path heading: \(remadeByTheMint)")
            #expect(blanks.isEmpty, "no frame shows a row of the page blank: \(blanks.prefix(12))")

            // A note arriving through the observation at the top, wearing the
            // rule's #week alone (headingless, as the mint's note is). A note
            // of monday's path arriving here would stand above the minted
            // note, a SECOND run of monday's path — the one insert above that
            // re-keys a heading by the ruled id (the n-th heading of its path),
            // so it is not this pin's case.
            rig.model.collapseAll()
            await rig.settle(until: { false }, turns: 20)
            made = BookOutlineRowMakes.makes(gathering)
            let arriving = try session.operations.createPost(title: "week arriving")
            try session.operations.applyTag(try #require(tags["week"]), toPost: arriving.id)
            await rig.settle(until: { rig.model.entries.contains { $0.postID == arriving.id } })
            await rig.settle(until: { false }, turns: 20)
            #expect(headings(rig) == before, "the headings keep their ids under an arrival: \(headings(rig))")
            after = BookOutlineRowMakes.makes(gathering)
            let remadeByTheArrival = before.filter { (after[$0] ?? 0) > (made[$0] ?? 0) }
            #expect(remadeByTheArrival.isEmpty, "the arrival above re-made no tag-path heading: \(remadeByTheArrival)")
            print("A-1232-10 HEADINGS:", "before=\(before)", "after=\(headings(rig))",
                  "remade by the mint=\(remadeByTheMint.count)", "by the arrival=\(remadeByTheArrival.count)",
                  "blank=\(blanks.prefix(6))")
        }
    }
}

// MARK: - VX-1147 — the page moves only as far as it must to show the new note

/// **VX-1147 — a mint's landing never takes the page further than it must.**
/// The report: the lane "+" scrolled the fresh note to the very top of the
/// viewport, pushing the lane heading off screen. The rule: the page does not
/// move at all where the press's landing place is already visible, and
/// otherwise moves only as far as it must to show the new note.
///
/// The landing is the book's ONE mint road (`mint` → `BookViewModel.arrive`
/// → the Outline's reveal), shared by every mint door; the press here is the
/// lane "+"'s own act. Two mechanisms each put the new note's row at the page's
/// top, and the road pins are RED under either: the arrival's reveal landed
/// as every reveal does (`landOutline`'s `scrollTo(id, anchor: .top)`); and,
/// with the least move in place, the new row's first frame stood on the
/// unmeasured guess (`expandedUnknown`, taller than the page), whose least
/// move IS the top — until the arrival's row mounted from its first frame
/// (`BookViewModel.outlineRowPreMounts`).
@MainActor
@Suite("VX-1147 — a mint's landing moves the page only as far as it must", .serialized, .leftWindowsLetGo)
struct MintArrivalScrollTests {
    /// The landing place is on the page: the page never moves — in no frame
    /// from the press to the arrival's end — and the new note stands wholly
    /// on it.
    @Test func aPressWhoseLandingPlaceIsOnThePageNeverMovesThePage() async throws {
        try await withLanedWeek(perLane: [1, 3, 3, 3, 3]) { session, db, gathering, _ in
            let rig = try await LaneRig.mount(session, db, gathering)
            defer { rig.close() }
            let tuesday = BookOutlineRows.Row.chapterAnchor(BookLanes.key(1))
            await rig.settle(until: {
                rig.structure.lanes.count == 5 && BookOutlineGeometry.anchorTops[tuesday] != nil
                    && rig.viewport != nil && rig.pageScroll != nil
            })
            let viewport = try #require(rig.viewport, "the page reported its height")
            let scroll = try #require(rig.pageScroll, "the page's scroll view")
            // Monday's "+" files the note at monday's end — where tuesday's
            // heading stands now — well inside the page.
            let landing = try #require(BookOutlineGeometry.anchorTops[tuesday])
            // A new, empty note's row is a header and a line (~110 pt): room
            // for it under the landing place, with margin.
            try #require(landing > 0 && landing < viewport - 180,
                         "the premise: the landing place is on the page (\(landing) of \(viewport))")
            let mark0 = BookPageScroll.mark(scroll)

            let sampler = FrameSampler(scroll: scroll)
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

            let moved = sampler.samples.compactMap(\.mark).filter { abs($0 - mark0) > 0.5 }
            let anchor = BookOutlineRows.Row.noteAnchor(minted)
            let top = BookOutlineGeometry.anchorTops[anchor], height = BookOutlineGeometry.rowHeights[anchor]
            // Every height the new note's row stood at, frame by frame.
            let stood = sampler.samples.compactMap { $0.heights[anchor] }
            print("VX-1147 STILL:", "mark0=\(mark0)", "moved=\(moved.prefix(8).map { Int($0) })",
                  "samples=\(sampler.samples.count)", "new top=\(String(describing: top))",
                  "height=\(String(describing: height))", "viewport=\(viewport)",
                  "stood=\(stood.prefix(8).map { Int($0) })",
                  "trace=\(BookOutlineGeometry.trace.filter { $0.hasPrefix(anchor) }.prefix(12))")
            #expect(sampler.samples.count > 3, "non-vacuity: frames were sampled")
            #expect(moved.isEmpty, "the page never moved — not \(moved.prefix(8).map { Int($0) }) from \(Int(mark0))")
            #expect((top ?? -1) >= 0 && (top ?? .infinity) + (height ?? .infinity) <= viewport + 1,
                    "the new note stands wholly on the page: top \(String(describing: top)), height \(String(describing: height))")
            // The mechanism: a new, empty note's row is a header and a line,
            // and in no frame does it stand on the unmeasured guess
            // (`expandedUnknown`) — taller than this page, which made the
            // least move put the new note at the page's top.
            #expect(!stood.isEmpty, "non-vacuity: the new note's row stood in a sampled frame")
            #expect(stood.allSatisfy { $0 < viewport },
                    "the new note's row never stood taller than the page: \(stood.prefix(8).map { Int($0) })")
        }
    }

    /// The least move that shows a row wholly, pure (`BookPageKeepHome`'s
    /// on-page home): none on the page; up to the top from above; the foot to
    /// the page's foot from below, never past the row's own top.
    @Test func theLeastMoveThatShowsARowWhollyIsPure() {
        let viewport: CGFloat = 600
        #expect(BookPageKeepHome.onPageDistance(top: 120, height: 200, viewport: viewport) == 0, "on the page")
        #expect(BookPageKeepHome.onPageDistance(top: 0, height: 600, viewport: viewport) == 0, "exactly the page")
        #expect(BookPageKeepHome.onPageDistance(top: -40, height: 200, viewport: viewport) == -40, "above: up to its top")
        #expect(BookPageKeepHome.onPageDistance(top: 500, height: 200, viewport: viewport) == 100,
                "below: its foot to the page's foot")
        #expect(BookPageKeepHome.onPageDistance(top: 300, height: 900, viewport: viewport) == 300,
                "taller than the page: its top, never past it")
        #expect(BookPageKeepHome.distance(.top(80), top: 120, height: nil, viewport: nil) == 40, "a kept top")
        #expect(BookPageKeepHome.distance(.onPage, top: 900, height: nil, viewport: viewport) == 0,
                "an on-page home before the row's height is known moves nothing")
    }

    /// The arrival marks its reveal; every other request clears the mark, and
    /// taking the reveal spends it — so only a mint's arrival lands on the page.
    /// And the arrival's row mounts its surfaces from its first frame, with no
    /// remembered size (a navigation's row without one keeps VX-91's guard).
    @Test func onlyAMintsArrivalAsksForTheLeastMove() async throws {
        try await withLanedWeek(perLane: [2, 0, 0, 0, 0]) { session, db, gathering, byLane in
            let model = BookViewModel(session: session, readingID: gathering)
            await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: gathering) })
            let minted = try session.operations.newPostInGathering(gathering, inLane: 0).post.id
            await model.arrive(at: minted)
            await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: gathering) })
            #expect(model.pendingReveal == minted && model.pendingRevealIsArrival, "the arrival asks for the least move")
            #expect(model.rememberedSurfaceSize(minted) == nil, "the premise: a new note has no remembered size")
            #expect(model.outlineRowPreMounts(minted), "the arrival's row mounts from its first frame")
            model.consumeReveal()
            #expect(!model.pendingRevealIsArrival, "taking the reveal spends it")
            #expect(model.outlineRowPreMounts(minted), "…and its row keeps mounting while its landing travels")
            model.requestReveal(byLane[0][0])
            #expect(!model.pendingRevealIsArrival, "a navigation's reveal lands at the top, as ever")
            #expect(model.rememberedSurfaceSize(byLane[0][0]) == nil, "the premise: no remembered size")
            #expect(!model.outlineRowPreMounts(byLane[0][0]),
                    "a navigation's row with no remembered size waits until it is near (VX-91's guard)")
            model.requestLanding(LandingTarget(postID: byLane[0][1], blockID: nil))
            #expect(!model.pendingRevealIsArrival)
        }
    }

    /// The keep home's story about one row since trace index `start`
    /// (`BookPageKeepHome`'s DEBUG lines): each report with its top and the
    /// height the host gave, and each move the home made.
    private static func keepStory(
        of anchor: String, since start: Int
    ) -> (reports: [(top: CGFloat, height: CGFloat?)], moves: [CGFloat]) {
        func number(_ line: String, after key: String) -> CGFloat? {
            guard let range = line.range(of: key) else { return nil }
            let rest = line[range.upperBound...].split(separator: " ").first.map(String.init) ?? ""
            return Double(rest).map { CGFloat($0) }
        }
        var reports: [(top: CGFloat, height: CGFloat?)] = []
        var moves: [CGFloat] = []
        let lines = BookOutlineGeometry.trace
        for line in lines.dropFirst(min(start, lines.count)) {
            if line.hasPrefix("\(anchor) KEEP report "), let top = number(line, after: " top=") {
                reports.append((top, number(line, after: " h=")))
            } else if line.hasPrefix("\(anchor) KEEP move "), let distance = number(line, after: " d=") {
                moves.append(distance)
            }
        }
        return (reports, moves)
    }

    /// The landing place is below the fold: the page moves only as far as the
    /// new note's row needs, as that row stood when the page moved — its foot
    /// to the page's foot — and no further; the lane's heading, which fits on
    /// the page with it, stays on screen.
    ///
    /// **What stands between the settled foot and the page's foot is the
    /// row's own settling, and nothing else.** A hosted run measured the foot
    /// settling 7 pt above the page's foot. The traced mechanism: the
    /// arrival's row mounts its surfaces from its first frame, and in that
    /// frame its read surface stands on the read tier's pre-measurement
    /// height (40 pt) beside the live editor's; an empty note's settled
    /// surface is one empty line and its insets (33 pt), so once the editor
    /// shows and the read surface leaves, the row stands 7 pt shorter than
    /// the row the least move read — and a row wholly on the page asks no
    /// move. The claims are exact about that: the first move took the row,
    /// as it first stood, exactly to the page's foot; and the gap left equals
    /// the row's own shrink since — a gap any other road opened (a row above
    /// settling, a second scroll) turns it red, and so does the page moving
    /// to the note's top.
    @Test func aPressBelowTheFoldScrollsOnlyAsFarAsTheNewNote() async throws {
        try await withLanedWeek { session, db, gathering, _ in
            let rig = try await LaneRig.mount(session, db, gathering)
            defer { rig.close() }
            let wednesday = BookOutlineRows.Row.chapterAnchor(BookLanes.key(2))
            let thursday = BookOutlineRows.Row.chapterAnchor(BookLanes.key(3))
            await rig.settle(until: {
                rig.structure.lanes.count == 5 && BookOutlineGeometry.anchorTops[thursday] != nil
                    && rig.viewport != nil && rig.pageScroll != nil
            })
            let viewport = try #require(rig.viewport, "the page reported its height")
            let scroll = try #require(rig.pageScroll, "the page's scroll view")
            // Wednesday's "+" files the note at wednesday's end — where
            // thursday's heading stands. Bring that place to just above the
            // page's foot, so the new note lands mostly below the fold. The
            // move itself is exact, but the rows it brings near stood on
            // their estimated heights while far and settle to their measured
            // ones once near (`OutlineRunRow`), shifting everything under
            // them by a few points: so the place is re-aimed from the page's
            // own report until it stands still.
            let foot = viewport - 60
            var aim: [Int] = []
            for _ in 0..<4 {
                let now = try #require(BookOutlineGeometry.anchorTops[thursday])
                aim.append(Int((now - foot).rounded()))
                if abs(now - foot) < 1 { break }
                BookPageScroll.move(scroll, by: now - foot)
                await rig.settle(until: {
                    abs((BookOutlineGeometry.anchorTops[thursday] ?? 0) - foot) < 1
                }, turns: 60)
            }
            // What the claims need of the place, not a tolerance on its aim:
            // it stands on the page, in the page's last stretch — closer to
            // the foot than a new, empty note's row is tall (a header and a
            // line, ~110 pt), so the page must move to show the note.
            let landing = try #require(BookOutlineGeometry.anchorTops[thursday])
            try #require(landing > viewport - 100 && landing < viewport - 20,
                         "the premise: the landing place stands in the page's last stretch (\(landing) of \(viewport); aim \(aim))")
            let heading0 = try #require(BookOutlineGeometry.anchorTops[wednesday])
            try #require(heading0 >= 0, "the premise: wednesday's heading is on the page (\(heading0))")
            let mark0 = BookPageScroll.mark(scroll)

            let press = try #require(BookOutlineGeometry.laneMintDoors[gathering], "the lane \"+\"'s act")
            let before = Set(rig.model.entries.map(\.postID))
            let traceStart = BookOutlineGeometry.trace.count
            press(2)
            await rig.settle(until: {
                guard let minted = rig.model.focusedPostID, !before.contains(minted) else { return false }
                return rig.landed(BookOutlineRows.Row.noteAnchor(minted))
            }, turns: 400)
            let minted = try #require(rig.model.focusedPostID, "the press made and focused a note")
            try #require(!before.contains(minted), "a new note")
            await rig.hold(seconds: 0.3)

            let anchor = BookOutlineRows.Row.noteAnchor(minted)
            let top = try #require(BookOutlineGeometry.anchorTops[anchor], "the new note's row reported")
            let height = try #require(BookOutlineGeometry.rowHeights[anchor])
            let heading = BookOutlineGeometry.anchorTops[wednesday]
            let story = Self.keepStory(of: anchor, since: traceStart)
            let first = story.reports.first
            let firstHeight = first?.height ?? height
            let firstMove = story.moves.first ?? 0
            let settling = firstHeight - height
            let reportLines: [String] = story.reports.prefix(10).map { report in
                let stood = report.height.map { String(Int($0)) } ?? "?"
                return "\(Int(report.top))/\(stood)"
            }
            let rowLines = Array(BookOutlineGeometry.trace.filter { $0.hasPrefix(String(anchor.prefix(13))) }.prefix(16))
            print("VX-1147 REVEAL:", "aim=\(aim)", "landing=\(landing)", "new top=\(top)", "height=\(height)", "viewport=\(viewport)",
                  "moved=\(BookPageScroll.mark(scroll) - mark0)", "wednesday=\(String(describing: heading))",
                  "first=\(String(describing: first))", "home moves=\(story.moves)",
                  "reports top/height=\(reportLines)", "rows=\(rowLines)")
            #expect(BookPageScroll.mark(scroll) - mark0 > 0.5, "the page moved to show the note")
            #expect(top >= 0, "the new note's top is on the page")
            #expect(top + height <= viewport + 1, "the new note stands wholly on the page: \(top) + \(height) vs \(viewport)")
            #expect(first?.height != nil, "non-vacuity: the keep home heard the new row with its height")
            if let first, let firstHeight = first.height {
                #expect(abs(first.top + firstHeight - firstMove - viewport) <= 1,
                        "the first move took the new row, as it first stood, exactly to the page's foot: \(first.top) + \(firstHeight) − \(firstMove) vs \(viewport)")
            }
            #expect(abs((viewport - (top + height)) - max(settling, 0)) <= 1,
                    "no further: the gap under the settled note is its own settling since the move (\(settling)), nothing else: \(top) + \(height) vs \(viewport)")
            #expect((heading ?? -1) >= 0, "wednesday's heading stays on the page: \(String(describing: heading))")
        }
    }

    /// The lane whose heading stands low on the page at its top and whose
    /// notes run below the fold — the walk's shape (thursday's heading near
    /// the page's foot, its notes below it): a press of its "+" lands the new
    /// note at the lane's end, below the fold. The LAST such lane, so the new
    /// note lands as deep as the shape allows.
    private static func laneBelowTheFold(
        _ byLane: [[String]], viewport: CGFloat
    ) -> (lane: Int, heading: CGFloat, landing: CGFloat)? {
        var chosen: (lane: Int, heading: CGFloat, landing: CGFloat)?
        for (lane, notes) in byLane.enumerated() {
            guard let last = notes.last,
                  let heading = BookOutlineGeometry.anchorTops[BookOutlineRows.Row.chapterAnchor(BookLanes.key(lane))],
                  let lastTop = BookOutlineGeometry.anchorTops[BookOutlineRows.Row.noteAnchor(last)],
                  let lastHeight = BookOutlineGeometry.rowHeights[BookOutlineRows.Row.noteAnchor(last)]
            else { continue }
            let landing = lastTop + lastHeight
            if heading >= viewport * 0.45, heading <= viewport - 30, landing > viewport + 20 {
                chosen = (lane, heading, landing)
            }
        }
        return chosen
    }

    /// The walk's place: the page at its top with a lane's heading low on it
    /// and its notes below the fold. Where this fixture's layout puts no
    /// heading in the page's low half at the top, the first heading below the
    /// page's three-quarter line is brought to it (re-aimed from the page's
    /// own report, `aPressBelowTheFoldScrollsOnlyAsFarAsTheNewNote`'s road) —
    /// the shape, not the top, is what the press needs.
    private static func placeBelowTheFold(
        _ rig: LaneRig, _ byLane: [[String]], viewport: CGFloat, scroll: NSScrollView
    ) async -> (chosen: (lane: Int, heading: CGFloat, landing: CGFloat)?, aim: [Int], headings: [Int]) {
        func heading(_ lane: Int) -> CGFloat? {
            BookOutlineGeometry.anchorTops[BookOutlineRows.Row.chapterAnchor(BookLanes.key(lane))]
        }
        let headings = (0..<byLane.count).map { heading($0).map { Int($0) } ?? -1 }
        if let chosen = laneBelowTheFold(byLane, viewport: viewport) { return (chosen, [], headings) }
        let line = viewport * 0.75
        guard let lane = (0..<byLane.count).first(where: { (heading($0) ?? -1) > line }) else {
            return (nil, [], headings)
        }
        var aim: [Int] = []
        for _ in 0..<4 {
            guard let now = heading(lane) else { break }
            aim.append(Int((now - line).rounded()))
            if abs(now - line) < 1 { break }
            BookPageScroll.move(scroll, by: now - line)
            await rig.settle(until: { abs((heading(lane) ?? 0) - line) < 1 }, turns: 60)
        }
        return (laneBelowTheFold(byLane, viewport: viewport), aim, headings)
    }

    /// What one below-the-fold landing did, for the record: the page's every
    /// move and who made it, the keep home's story, the new row frame by
    /// frame, and every row above it whose height moved after the new row
    /// first stood.
    private static func landingStory(
        _ label: String, anchor: String, viewport: CGFloat, mark0: CGFloat, scroll: NSScrollView,
        sampler: FrameSampler, moves: PageMoves, traceStart: Int
    ) {
        let story = keepStory(of: anchor, since: traceStart)
        let frames = sampler.samples
        let firstIndex = frames.firstIndex { $0.heights[anchor] != nil }
        var perFrame: [String] = []
        var lastLine = ""
        for (index, frame) in frames.enumerated() {
            let line = "mark=\(Int(frame.mark ?? -1)) top=\(frame.tops[anchor].map { String(Int($0)) } ?? "-")"
                + " h=\(frame.heights[anchor].map { String(Int($0)) } ?? "-")"
            if line != lastLine { perFrame.append("#\(index) \(line)") }
            lastLine = line
        }
        var settledAbove: [String] = []
        var facesAtFirst = "-"
        if let firstIndex, let last = frames.last, let newTop = last.tops[anchor] {
            let first = frames[firstIndex]
            for (id, height) in last.heights {
                guard id != anchor, let top = last.tops[id], top < newTop,
                      let before = first.heights[id], abs(before - height) > 0.5 else { continue }
                settledAbove.append("\(id.prefix(14)):\(Int(before))→\(Int(height))@\(Int(top))")
            }
            let onPage = first.tops.filter { $0.value >= 0 && $0.value < viewport }.map(\.key)
            let placeholders = onPage.filter { first.faces[$0] == false }
            facesAtFirst = "\(placeholders.count) of \(onPage.count) on the page drawn as placeholders"
        }
        print("BELOW-THE-FOLD LANDING \(label):", "viewport=\(viewport)", "mark0=\(mark0)",
              "markNow=\(BookPageScroll.mark(scroll))", "samples=\(frames.count)",
              "firstFrame=\(String(describing: firstIndex))", "faces@first=\(facesAtFirst)")
        print("BELOW-THE-FOLD LANDING \(label) keep:", "reports top/h=\(story.reports.prefix(12).map { "\(Int($0.top))/\($0.height.map { String(Int($0)) } ?? "?")" })",
              "moves=\(story.moves)")
        print("BELOW-THE-FOLD LANDING \(label) row by frame:", perFrame.prefix(24).joined(separator: " | "))
        print("BELOW-THE-FOLD LANDING \(label) rows above that settled after the new row first stood:",
              settledAbove.isEmpty ? "none" : settledAbove.joined(separator: " "))
        for (index, move) in moves.moves.enumerated() {
            print("BELOW-THE-FOLD LANDING \(label) page move \(index): d=\(move.delta) to mark=\(move.mark)")
            for frame in move.frames { print("    \(frame)") }
        }
        print("BELOW-THE-FOLD LANDING \(label) authority:",
              BookOutlineGeometry.trace.dropFirst(min(traceStart, BookOutlineGeometry.trace.count))
                .filter { $0.hasPrefix(anchor) && !$0.contains(" KEEP ") }.prefix(12).joined(separator: " | "))
    }

    /// What one below-the-fold press left: the page's height, the new note's
    /// row where it settled, and every move of the page with its mover.
    private struct BelowTheFoldPress {
        let viewport: CGFloat
        let top: CGFloat
        let height: CGFloat
        let moved: CGFloat
        let moves: [PageMoves.Move]
        var gap: CGFloat { viewport - (top + height) }
    }

    /// **The walk's press, in this host**: a laned week, then the "+" of the
    /// lane whose heading stands low on the page with its notes below the
    /// fold (`placeBelowTheFold`). `deliveredFirst`: the mint's two halves in
    /// the order the live trace showed — the write (the lane "+"'s own call),
    /// then the book's observation delivering the new note, whose row stands
    /// and reports as a CARD, and only then the arrival
    /// (`BookViewModel.arrive`) — where the press's own task usually reaches
    /// the arrival before the delivery. Prints the
    /// `BELOW-THE-FOLD LANDING <label>` story and returns where the new note
    /// settled.
    private static func pressBelowTheFold(
        _ label: String, deliveredFirst: Bool = false
    ) async throws -> BelowTheFoldPress {
        try await withLanedWeek { session, db, gathering, byLane in
            let rig = try await LaneRig.mount(session, db, gathering)
            defer { rig.close() }
            await rig.settle(until: {
                rig.structure.lanes.count == 5 && rig.viewport != nil && rig.pageScroll != nil
                    && (0..<5).allSatisfy {
                        BookOutlineGeometry.anchorTops[BookOutlineRows.Row.chapterAnchor(BookLanes.key($0))] != nil
                    }
            })
            let viewport = try #require(rig.viewport, "the page reported its height")
            let scroll = try #require(rig.pageScroll, "the page's scroll view")
            let press = try #require(BookOutlineGeometry.laneMintDoors[gathering], "the lane \"+\"'s act")
            let placed = await placeBelowTheFold(rig, byLane, viewport: viewport, scroll: scroll)
            let chosen = try #require(placed.chosen,
                                      "the premise: a lane whose heading stands low on the page with its notes below the fold (headings at the top \(placed.headings) of \(viewport); aim \(placed.aim))")
            let mark0 = BookPageScroll.mark(scroll)

            let before = Set(rig.model.entries.map(\.postID))
            let traceStart = BookOutlineGeometry.trace.count
            let sampler = FrameSampler(scroll: scroll)
            defer { sampler.stop() }
            let moves = PageMoves(scroll: scroll)
            defer { moves.stop() }
            if deliveredFirst {
                let made = await rig.structure.newPostInGathering(inLane: chosen.lane)
                let id = try #require(made, "the lane's mint made a note")
                let card = BookOutlineRows.Row.noteAnchor(id)
                await rig.settle(until: {
                    rig.model.entries.contains { $0.postID == id }
                        && BookOutlineGeometry.anchorTops[card] != nil && BookOutlineGeometry.rowHeights[card] != nil
                })
                let cardTop = try #require(BookOutlineGeometry.anchorTops[card],
                                           "the premise: the new note's row reported before its arrival (the entries delivered first)")
                let cardHeight = try #require(BookOutlineGeometry.rowHeights[card])
                print("BELOW-THE-FOLD LANDING \(label) delivered first:", "card top=\(cardTop) h=\(cardHeight)",
                      "foot past the page=\(cardTop + cardHeight - viewport)", "moved=\(BookPageScroll.mark(scroll) - mark0)")
                try #require(rig.model.focusedPostID != id, "the premise: the row stood as a card, not yet focused")
                try #require(cardTop + cardHeight > viewport + BookView.landingTolerance,
                             "the premise: the card's foot below the page's foot (\(cardTop) + \(cardHeight) of \(viewport))")
                try #require(abs(BookPageScroll.mark(scroll) - mark0) <= 0.5, "the premise: the delivery moved nothing")
                await rig.model.arrive(at: id)
            } else {
                press(chosen.lane)
            }
            await rig.settle(until: {
                guard let minted = rig.model.focusedPostID, !before.contains(minted) else { return false }
                return rig.landed(BookOutlineRows.Row.noteAnchor(minted))
            }, turns: 400)
            let minted = try #require(rig.model.focusedPostID, "the press made and focused a note")
            try #require(!before.contains(minted), "a new note")
            await rig.hold(seconds: 0.5)
            sampler.stop()
            moves.stop()

            let anchor = BookOutlineRows.Row.noteAnchor(minted)
            print("BELOW-THE-FOLD LANDING \(label): lane=\(chosen.lane) heading=\(chosen.heading) landing=\(chosen.landing)",
                  "headings at the top=\(placed.headings) aim=\(placed.aim)",
                  "responder=\(rig.window.firstResponder.map { String(describing: type(of: $0)) } ?? "none")",
                  "windowKey=\(rig.window.isKeyWindow) appActive=\(NSApp.isActive)")
            landingStory(
                label, anchor: anchor, viewport: viewport, mark0: mark0, scroll: scroll,
                sampler: sampler, moves: moves, traceStart: traceStart)
            let top = try #require(BookOutlineGeometry.anchorTops[anchor], "the new note's row reported")
            let height = try #require(BookOutlineGeometry.rowHeights[anchor])
            print("BELOW-THE-FOLD LANDING \(label): final top=\(top) h=\(height) gap=\(viewport - (top + height))")
            return BelowTheFoldPress(
                viewport: viewport, top: top, height: height,
                moved: BookPageScroll.mark(scroll) - mark0, moves: moves.moves)
        }
    }

    /// The claims of a below-the-fold press: the page moved, ONCE, as far as
    /// the new note's foot standing at the page's foot and no further — the
    /// empty note's own settling (7 pt, P-1151-R2-2) inside the tolerance.
    private static func expectFootAtTheFoot(_ press: BelowTheFoldPress) {
        #expect(press.moved > 0.5, "the page moved to show the note")
        #expect(press.top >= 0 && press.gap >= -1,
                "the new note stands wholly on the page: \(press.top) + \(press.height) vs \(press.viewport)")
        #expect(press.gap <= 10,
                "…its foot at the page's foot, no further (the empty note's own settling aside): \(press.gap) pt under it")
        #expect(press.moves.count == 1, "the page moved once: \(press.moves.map { Int($0.delta) })")
    }

    /// **The walk's shape — a lane's "+" whose lane runs below the fold, the
    /// page at its top** (the walk pressed the navigator's thursday "+"; every
    /// lane "+" is the one act): the new note lands at the lane's end, below
    /// the fold, expanded and live with the caret in it, empty. Here the
    /// press's own task reaches the arrival no later than the book delivers
    /// the new note, so its row has never reported when the landing begins,
    /// and the page moves once, exactly — a guard. The walk's over-move came
    /// from the note delivered first, which
    /// `aMintDeliveredBeforeItsArrivalLandsTheNotesFootAtThePagesFoot` pins.
    ///
    /// Beside `aPressBelowTheFoldScrollsOnlyAsFarAsTheNewNote`, whose landing
    /// place stands ON the page in its last stretch (the new note's top on
    /// the page from its first frame), this one's landing place is below the
    /// fold — the new note's top is below the page when it first stands.
    @Test func aPressWhoseLaneRunsBelowTheFoldLandsTheNotesFootAtThePagesFoot() async throws {
        Self.expectFootAtTheFoot(try await Self.pressBelowTheFold("lane-below-the-fold"))
    }

    /// **The live order — the new note delivered before its arrival** (RED ON
    /// OLD, measured: two moves and the air under the note). The walk's
    /// log: the arrival's reveal moved the page by the new row's last report —
    /// its card, standing before the arrival — and then, in the same update,
    /// the expanded row's report, laid out before that move, moved it again
    /// by the whole least move: the first move counted twice (149 pt of air
    /// there). One move, the foot at the page's foot, is the claim — the
    /// guard's.
    @Test func aMintDeliveredBeforeItsArrivalLandsTheNotesFootAtThePagesFoot() async throws {
        Self.expectFootAtTheFoot(try await Self.pressBelowTheFold(
            "delivered-first", deliveredFirst: true))
    }
}

/// **Every move of the page, and who made it** — the page's clip view posts
/// its bounds change synchronously inside the scroll that moved it, so the
/// observer's stack IS the mover's: the keep home's move, the reveal's
/// `scrollTo`, the editor's caret reveal up the clip chain, SwiftUI's own
/// re-application of its offset. Each move keeps the frames that name a
/// scroll, a reveal, a responder or this app's own code, demangled
/// (`PageMoveTrace.callers`, the live app's own trace's reader).
@MainActor
private final class PageMoves {
    struct Move {
        let mark: CGFloat
        let delta: CGFloat
        let frames: [String]
    }

    private(set) var moves: [Move] = []
    private var observer: NSObjectProtocol?
    private weak var scroll: NSScrollView?
    private var last: CGFloat

    init(scroll: NSScrollView) {
        self.scroll = scroll
        last = BookPageScroll.mark(scroll)
        scroll.contentView.postsBoundsChangedNotifications = true
        observer = NotificationCenter.default.addObserver(
            forName: NSView.boundsDidChangeNotification, object: scroll.contentView, queue: nil
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.record() }
        }
    }

    private func record() {
        guard let scroll else { return }
        let now = BookPageScroll.mark(scroll)
        let delta = now - last
        guard abs(delta) > 0.25 else { return }
        last = now
        let frames = PageMoveTrace.callers(Thread.callStackSymbols.dropFirst(2))
        moves.append(Move(mark: now, delta: delta, frames: Array(frames.prefix(30))))
    }

    func stop() {
        if let observer { NotificationCenter.default.removeObserver(observer) }
        observer = nil
    }
}
