//
//  OutlineFirstHeadingGapTests.swift
//  VariorumTests
//
//  VX-1273 — "this gap between walk chapter and the top is excessively
//  tall". A heading row on a book's Outline page is its air (28 pt — the
//  room between the notes above it and its title) plus its title line. The
//  page's FIRST heading has no notes above it, so that air stacked on the
//  title block's own 22 pt and the column's 10-pt row gap. The rule as built
//  (PROVISIONAL P-1232-B5-2): the first heading stands at the title block's
//  own spacing, without a mid-page heading's air; every later heading keeps
//  its air.
//
//  Read through the landing oracle (`BookOutlineGeometry`): the controls
//  row's foot (`controlsFeet`) and each heading row's top and height
//  (`anchorTops`, `rowHeights`), all in the page's visible space. The title
//  line's own height is read off the SECOND heading, which keeps its air
//  (its row height − 28), so the first heading's title line stands at its
//  row's top + (its row height − the title line's). RED ON OLD: the first
//  heading's row is a mid-page heading's height, and its title line stands
//  60 pt under the controls row (22 + 10 + 28) where the rule puts it at 32.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1273 — the page's first heading stands at the title block's own spacing", .serialized, .leftWindowsLetGo)
struct OutlineFirstHeadingGapTests {
    /// The title block's bottom air and the column's row gap — the spacing a
    /// first heading stands at under the controls row.
    static let titleBlockSpacing: CGFloat = 22 + BookOutlineHeights.rowSpacing

    enum Kind: String, CaseIterable, Sendable { case chapters, lanes }

    private struct Fixture {
        let session: AppSession
        let db: AppDatabase
        let reading: String
        /// The first and second heading rows' anchors.
        let first: String
        let second: String
    }

    private func withFixture<T>(_ kind: Kind, _ body: @MainActor (Fixture) async throws -> T) async throws -> T {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        return try await withDependencies {
            $0.database = db
            // Live uuids: the oracle keys on the book's id and its chapters'.
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1273))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            switch kind {
            case .chapters:
                // Her scene's shape: a book whose first chapter is "walk chapter".
                let book = try ops.createReading(name: "shared name", kind: .book)
                var chapters: [String] = []
                for name in ["walk chapter", "garden", "harbour"] {
                    let chapter = try ops.createSection(in: book.id, name: name).id
                    chapters.append(chapter)
                    for n in 0..<2 {
                        let post = try ops.createPost(title: "\(name) \(n)")
                        _ = try ops.newBlock(in: post.id, text: "A line for \(name), note \(n).")
                        try ops.addPostToReading(post.id, to: book.id)
                        try ops.assignPostToSection(post.id, in: book.id, section: chapter)
                    }
                }
                return try await body(Fixture(
                    session: session, db: db, reading: book.id,
                    first: BookOutlineRows.Row.chapterAnchor(chapters[0]),
                    second: BookOutlineRows.Row.chapterAnchor(chapters[1])))
            case .lanes:
                var tags: [String: String] = [:]
                for path in ["week", "monday", "tuesday", "wednesday"] {
                    tags[path] = try ops.createTag(name: path).id
                }
                let week = try #require(tags["week"])
                let gathering = try ops.createReading(
                    name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
                try ops.setGatheringLanes(gathering.id, lanes: try ["monday", "tuesday", "wednesday"].map {
                    GatheringLanes.Lane(rule: .tag(try #require(tags[$0])))
                })
                for day in ["monday", "tuesday"] {
                    for n in 0..<2 {
                        let post = try ops.createPost(title: "\(day) \(n)")
                        _ = try ops.newBlock(in: post.id, text: "A line for \(day), note \(n).")
                        try ops.applyTag(week, toPost: post.id)
                        try ops.applyTag(try #require(tags[day]), toPost: post.id)
                    }
                }
                return try await body(Fixture(
                    session: session, db: db, reading: gathering.id,
                    first: BookOutlineRows.Row.chapterAnchor(BookLanes.key(0)),
                    second: BookOutlineRows.Row.chapterAnchor(BookLanes.key(1))))
            }
        }
    }

    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    /// The reading, at rest: the controls row's foot, and the two headings'
    /// tops and heights — nil until all are reported.
    private struct Measure: Equatable {
        var foot: CGFloat
        var firstTop: CGFloat
        var firstHeight: CGFloat
        var secondTop: CGFloat
        var secondHeight: CGFloat
    }

    private func read(_ fixture: Fixture) -> Measure? {
        let tops = BookOutlineGeometry.anchorTops
        let heights = BookOutlineGeometry.rowHeights
        guard let foot = BookOutlineGeometry.controlsFeet[fixture.reading],
              let firstTop = tops[fixture.first], let firstHeight = heights[fixture.first],
              let secondTop = tops[fixture.second], let secondHeight = heights[fixture.second]
        else { return nil }
        return Measure(
            foot: foot, firstTop: firstTop, firstHeight: firstHeight,
            secondTop: secondTop, secondHeight: secondHeight)
    }

    @Test(arguments: [ThemeVoice.terminal, .study], Kind.allCases)
    func theFirstHeadingStandsAtTheTitleBlocksOwnSpacing(voice: ThemeVoice, kind: Kind) async throws {
        try await withFixture(kind) { fixture in
            try await withAdoptedTheme(session: fixture.session) { store in
                store.setVoice(voice)
                for _ in 0..<100 where store.settings.voice != voice {
                    pump()
                    try? await Task.sleep(for: .milliseconds(20))
                }
                let model = BookViewModel(session: fixture.session, readingID: fixture.reading)
                await model.adopt(try await fixture.db.read { [id = fixture.reading] in
                    try Queries.assembleReading($0, readingID: id)
                })
                let structure = BookStructureModel(session: fixture.session, readingID: fixture.reading)
                // The two observations, by hand (a hosted `.task` does not fire
                // under the test host — `LaneMoveFacesTests`' road).
                let observe = [Task { await model.start() }, Task { await structure.start() }]
                let window = NSWindow(
                    contentRect: NSRect(x: 60, y: 60, width: 1200, height: 900),
                    styleMask: [.titled], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                let hosting = NSHostingView(
                    rootView: BookView(
                        session: fixture.session, readingID: fixture.reading,
                        model: model, structure: structure
                    ).environment(store))
                hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 900)
                window.contentView = hosting
                window.makeKeyAndOrderFront(nil)
                // Lets go of what the test mounted, at its end — the leaving
                // road `BookLeavingSavepointTests` drives: the window's content
                // goes FIRST, while the window still stands, and the run loop
                // turns until the book's own leaving has run (`BookView`'s
                // `onDisappear` releases every DEBUG oracle registration it
                // made, `BookOutlineGeometry.release(owner:)`, the doors and
                // drop regions whose closures hold the book's models, its
                // session and its store among them — the controls row's foot,
                // released with them, says when it has run); only then does the
                // window order out and close. Bounded at about a second; it
                // expects nothing.
                defer {
                    for task in observe { task.cancel() }
                    window.contentView = nil
                    for _ in 0..<50 where BookOutlineGeometry.controlsFeet[fixture.reading] != nil {
                        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
                    }
                    window.orderOut(nil)
                    window.close()
                }
                // Settle: every value reported, then unchanged for ten turns
                // (a small row stands at its manifest height until its first
                // report's hop draws it).
                var last: Measure?
                var still = 0
                for _ in 0..<250 {
                    hosting.layoutSubtreeIfNeeded()
                    window.layoutIfNeeded()
                    window.displayIfNeeded()
                    pump()
                    await Task.yield()
                    try? await Task.sleep(for: .milliseconds(20))
                    if structure.mode != .outline { structure.mode = .outline }
                    let now = read(fixture)
                    if let now, now == last { still += 1 } else { still = 0 }
                    last = now
                    if still >= 10 { break }
                }
                let measure = try #require(last, "(\(voice), \(kind)) the controls row and both headings reported")
                // A heading row is its air plus its title line; the second
                // heading keeps a mid-page heading's 28 pt.
                let titleLine = measure.secondHeight - BookLanes.headingAir
                let gap = (measure.firstTop - measure.foot) + (measure.firstHeight - titleLine)
                print("VX-1273 GAP (\(voice), \(kind)): controls row's foot → first heading's title line \(gap) pt "
                    + "(first row top +\(measure.firstTop - measure.foot), first h \(measure.firstHeight), "
                    + "mid-page h \(measure.secondHeight), title line \(titleLine))")
                #expect(titleLine > 10, "(\(voice), \(kind)) the premise: a title line under the second heading's air")
                #expect(abs(measure.firstTop - measure.foot - Self.titleBlockSpacing) <= 1,
                        "(\(voice), \(kind)) the first heading's row starts at the title block's own spacing")
                #expect(abs(measure.firstHeight - titleLine) <= 1,
                        "(\(voice), \(kind)) the first heading carries no mid-page air: \(measure.firstHeight) vs its title line \(titleLine)")
                #expect(abs(gap - Self.titleBlockSpacing) <= 1.5,
                        "(\(voice), \(kind)) its title line stands \(Self.titleBlockSpacing) pt under the controls row, not \(gap)")
                #expect(measure.secondTop > measure.firstTop + measure.firstHeight,
                        "(\(voice), \(kind)) the second heading stands below the first's notes")
            }
        }
    }
}
