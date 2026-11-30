//
//  BookLanesFacesTests.swift
//  VariorumTests
//
//  VX-1037 — the lanes FACES' pure brains (the VX-1085 run, batch 4, piece 3):
//  a laned gathering's surfaces lay the assembly's own resolution (each
//  entry's `laneIndex`, `alsoLanes`) under the lanes' headings — every lane,
//  the EMPTY ones too (R-1036-41), the unfiled trailing only while it holds a
//  note (L-9) — and a lane takes a chapter's place in the anchor, follower and
//  position-word roads by its key (`lane-N`). Book and Read open a lane as a
//  chapter and skip an empty one (L-4).
//

import Foundation
import Testing
import VariorumCore
@testable import Variorum

@Suite("Lanes — the faces' brains (VX-1037, L-4/L-5/L-9, R-1036-41)")
struct BookLanesFacesTests {
    /// monday · tuesday · wednesday (empty) · thursday — the mockup's week.
    private let lanes: [Queries.LaneHeading] = ["monday", "tuesday", "wednesday", "thursday"]
        .enumerated()
        .map { .init(index: $0.offset, name: $0.element, lane: .init(rule: .tag("t\($0.offset)"))) }

    /// A lane's name for the helper — TOTAL (B4-S2: the stray-lane case asks
    /// for lane 9, which this list does not hold; a bare subscript there
    /// crashed the test host): a lane the week does not carry reads "lane N".
    private static func laneName(_ index: Int) -> String {
        let names = ["monday", "tuesday", "wednesday", "thursday"]
        return names.indices.contains(index) ? names[index] : "lane \(index)"
    }

    private func entry(_ id: String, lane: Int?, also: [Int] = []) -> Queries.ReadingEntry {
        Queries.ReadingEntry(
            postID: id, title: id, entryDate: nil,
            sectionPath: lane.map(Self.laneName),
            laneIndex: lane, alsoLanes: also)
    }

    /// The page as the assembly hands it: lane by lane, the unfiled last.
    private var page: [Queries.ReadingEntry] {
        [entry("dentist", lane: 0), entry("library", lane: 0),
         entry("bike", lane: 1), entry("plumber", lane: 1, also: [3]),
         entry("permit", lane: 3),
         entry("keys", lane: nil)]
    }

    @Test func everyLaneKeepsItsHeadingAndTheUnfiledTrailsOnlyWhileItHoldsANote() {
        let groups = BookLanes.grouped(entries: page, lanes: lanes)
        #expect(groups.map { $0.lane?.name ?? "unfiled" } == ["monday", "tuesday", "wednesday", "thursday", "unfiled"])
        #expect(groups.map { $0.entries.map(\.postID) }
                == [["dentist", "library"], ["bike", "plumber"], [], ["permit"], ["keys"]],
                "the empty lane keeps its heading with no note; the page order holds inside each lane")
        #expect(groups.map(\.key) == ["lane-0", "lane-1", "lane-2", "lane-3", nil])

        let noUnfiled = BookLanes.grouped(entries: Array(page.dropLast()), lanes: lanes)
        #expect(noUnfiled.last?.lane?.name == "thursday", "no unfiled heading while nothing is unfiled (L-9)")

        // A lane set changing under the page: an entry naming a lane the
        // headings do not carry files unfiled for that beat — never dropped.
        let stray = BookLanes.grouped(entries: [entry("late", lane: 9)], lanes: lanes)
        #expect(stray.last?.lane == nil && stray.last?.entries.map(\.postID) == ["late"])
    }

    @Test func theOutlineRowsStandALaneHeadingWhereAChapterHeadingStands() {
        let rows = BookOutlineRows.rows(lanes: lanes, entries: page)
        #expect(rows.map(\.id) == [
            "chapter-lane-0", "page-dentist", "page-library",
            "chapter-lane-1", "page-bike", "page-plumber",
            "chapter-lane-2",
            "chapter-lane-3", "page-permit",
            "unfiled", "page-keys",
        ])
        // The List regroups the same rows under counted headings, the empty
        // lane's count 0.
        let list = BookListRows.groups(rows: rows)
        #expect(list.map { $0.heading?.count ?? -1 } == [2, 2, 0, 1, 1])
        #expect(list.map(\.id) == ["chapter-lane-0", "chapter-lane-1", "chapter-lane-2", "chapter-lane-3", "unfiled"])
    }

    @Test func aLanesKeyNeverCollidesWithASectionID() {
        #expect(BookLanes.index(ofKey: BookLanes.key(7)) == 7)
        #expect(BookLanes.index(ofKey: UUID().uuidString.lowercased()) == nil)
        #expect(BookLanes.index(ofKey: "lane-x") == nil)
    }

    @Test func theFollowerAndThePositionWordsNameALaneAsAChapter() throws {
        let rows = BookOutlineRows.rows(lanes: lanes, entries: page)
        // A note names the lane heading in force above it, by its key.
        let plumber = try #require(rows.firstIndex { $0.id == "page-plumber" })
        #expect(BookOutlineViewed.named(at: plumber, in: rows)
                == .init(sectionID: "lane-1", postID: "plumber"))
        // A heading names the note it introduces; an EMPTY lane names itself.
        let wednesday = try #require(rows.firstIndex { $0.id == "chapter-lane-2" })
        #expect(BookOutlineViewed.named(at: wednesday, in: rows) == .init(sectionID: "lane-2"))
        // "note 4 of 6 · tuesday", and the unfiled note "· unfiled".
        let total = BookOutlineViewed.NoteTotal(count: 6)
        #expect(BookOutlineViewed.positionLine(
                    pair: .init(sectionID: "lane-1", postID: "plumber"), rows: rows,
                    chaptered: true, filtered: false, total: total) == "note 4 of 6 \u{B7} tuesday")
        #expect(BookOutlineViewed.positionLine(
                    pair: .init(sectionID: nil, postID: "keys"), rows: rows,
                    chaptered: true, filtered: false, total: total) == "note 6 of 6 \u{B7} unfiled")
    }

    @Test func bookAndReadOpenALaneAsAChapterAndSkipAnEmptyOne() {
        let groups = BookLanes.readGroups(entries: page, lanes: lanes, readingID: "g")
        #expect(groups.map { $0.section?.name ?? "unfiled" } == ["monday", "tuesday", "thursday", "unfiled"],
                "wednesday is empty — Book and Read skip it (L-4)")
        #expect(groups.map { $0.section?.id } == ["lane-0", "lane-1", "lane-3", nil])
        #expect(groups.flatMap { $0.entries.map(\.postID) } == page.map(\.postID),
                "the page order is untouched")
    }

    @Test func alsoNamesTheLaterLanesOnceInLaneOrder() throws {
        let plumber = try #require(page.first { $0.postID == "plumber" })
        #expect(BookLanes.alsoNames(plumber, lanes: lanes) == ["thursday"])
        #expect(BookLanes.alsoLine(BookLanes.alsoNames(plumber, lanes: lanes)) == "also: thursday")
        #expect(BookLanes.alsoLine(["thursday", "friday"]) == "also: thursday, friday")
        #expect(BookLanes.alsoLine([]) == nil)
        #expect(BookLanes.alsoNames(entry("x", lane: 0, also: [9]), lanes: lanes) == [],
                "a lane the headings do not carry names nothing")
    }
}
