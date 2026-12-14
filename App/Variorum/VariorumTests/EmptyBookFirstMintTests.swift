//
//  EmptyBookFirstMintTests.swift
//  VariorumTests
//
//  VX-1272 — "the note landed but the page moved a little bit because the
//  line that says "this book has no notes yet" went away." An empty book
//  with chapters (or a gathering with lanes) draws its headings, and the
//  empty-state line stood in the column's flow ABOVE them, so the first
//  note's arrival took a line and a row gap out from above every heading —
//  at the page's top, where no scroll can make it up. Ruled (A-1232-17,
//  PROVISIONAL P-1232-B5-3): the line draws in the band under the controls
//  row and takes no room, so the first note moves nothing under it.
//
//  Read through the landing oracle (`BookOutlineGeometry.anchorTops`, the
//  page's visible space): the first heading's top before the first note and
//  after it stands on the page. The note is minted through the book's and
//  the gathering's own mint operations and reaches the page through the
//  book's observation; it lands inside the first chapter or lane, on the
//  page, so no landing has a reason to scroll. RED ON OLD: the heading rose
//  by the line's height and the row gap.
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
@Suite("VX-1272 — the first note in an empty book moves no heading", .serialized, .leftWindowsLetGo)
struct EmptyBookFirstMintTests {
    enum Kind: String, CaseIterable, Sendable { case chapters, lanes }

    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    @Test(arguments: Kind.allCases)
    func theFirstNoteMovesNoHeadingUnderTheEmptyLine(kind: Kind) async throws {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        try await withDependencies {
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1272))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            // An EMPTY book with three chapters (her scene: "walk chapter"
            // first), or an EMPTY gathering with three lanes.
            let reading: String
            let first: String
            let second: String
            let mint: () throws -> Void
            switch kind {
            case .chapters:
                let book = try ops.createReading(name: "shared name", kind: .book)
                let chapters = try ["walk chapter", "garden", "harbour"].map {
                    try ops.createSection(in: book.id, name: $0).id
                }
                reading = book.id
                first = BookOutlineRows.Row.chapterAnchor(chapters[0])
                second = BookOutlineRows.Row.chapterAnchor(chapters[1])
                mint = { _ = try ops.newPostInReading(book.id, section: chapters[0]) }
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
                reading = gathering.id
                first = BookOutlineRows.Row.chapterAnchor(BookLanes.key(0))
                second = BookOutlineRows.Row.chapterAnchor(BookLanes.key(1))
                mint = { _ = try ops.newPostInGathering(gathering.id, inLane: 0) }
            }

            let model = BookViewModel(session: session, readingID: reading)
            await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: reading) })
            let structure = BookStructureModel(session: session, readingID: reading)
            // The two observations, by hand (a hosted `.task` does not fire
            // under the test host — `LaneMoveFacesTests`' road).
            let observe = [Task { await model.start() }, Task { await structure.start() }]
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 1200, height: 900),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let hosting = NSHostingView(
                rootView: BookView(session: session, readingID: reading, model: model, structure: structure))
            hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 900)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            defer {
                for task in observe { task.cancel() }
                window.orderOut(nil)
                window.contentView = nil
                window.close()
            }

            /// The headings' tops, once both are reported and unchanged for
            /// ten turns.
            @MainActor func settledTops(until ready: @MainActor () -> Bool) async -> (first: CGFloat, second: CGFloat)? {
                var last: (CGFloat, CGFloat)?
                var still = 0
                for _ in 0..<250 {
                    hosting.layoutSubtreeIfNeeded()
                    window.layoutIfNeeded()
                    window.displayIfNeeded()
                    pump()
                    await Task.yield()
                    try? await Task.sleep(for: .milliseconds(20))
                    if structure.mode != .outline { structure.mode = .outline }
                    let tops = BookOutlineGeometry.anchorTops
                    guard ready(), let a = tops[first], let b = tops[second] else { still = 0; continue }
                    if let last, abs(last.0 - a) < 0.25, abs(last.1 - b) < 0.25 { still += 1 } else { still = 0 }
                    last = (a, b)
                    if still >= 10 { return (a, b) }
                }
                return last.map { (first: $0.0, second: $0.1) }
            }

            let before = try #require(
                await settledTops(until: { model.entries.isEmpty && structure.reading != nil }),
                "(\(kind)) the empty page's headings reported")
            #expect(model.entries.isEmpty, "(\(kind)) the premise: the book holds no note, so the empty line shows")
            try mint()
            let after = try #require(
                await settledTops(until: {
                    model.entries.count == 1
                        && BookOutlineGeometry.anchorTops[model.entries.first.map { BookOutlineRows.Row.noteAnchor($0.postID) } ?? ""] != nil
                }),
                "(\(kind)) the headings reported after the first note")
            let note = try #require(model.entries.first, "(\(kind)) the first note arrived")
            let noteTop = BookOutlineGeometry.anchorTops[BookOutlineRows.Row.noteAnchor(note.postID)]
            print("VX-1272 FIRST NOTE (\(kind)): first heading \(before.first) → \(after.first), "
                + "second \(before.second) → \(after.second), the note at \(noteTop.map { "\($0)" } ?? "nil")")
            #expect(abs(after.first - before.first) <= 0.5,
                    "(\(kind)) the first heading stands where it stood: \(before.first) → \(after.first)")
            #expect(after.second > before.second,
                    "(\(kind)) non-vacuity: the note stands between the two headings, so the second moved down")
            if let noteTop {
                #expect(noteTop > after.first && noteTop < after.second,
                        "(\(kind)) the note landed under the first heading, on the page")
            }
        }
    }
}
