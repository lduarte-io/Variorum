//
//  OutlinePlaceKeepingTests.swift
//  VariorumTests
//
//  **VX-1102 — the re-stand's place rule, as a table** (`OutlinePlaceKeeping`
//  carries the trace). Pure: no window. The hosted pins that watch the page
//  itself are `BookTagsSwitchPlaceTests`.
//

import CoreGraphics
import Testing
@testable import Variorum

@Suite("VX-1102 — a re-stand never moves a page that had no reason to move")
struct OutlinePlaceKeepingTests {
    private typealias Rule = OutlinePlaceKeeping
    private let tolerance: CGFloat = 2

    private func decide(
        _ road: Rule.Road, offset: CGFloat, topRow: (String, CGFloat)?, firstNote: Rule.FirstNote
    ) -> Rule.Decision {
        Rule.decide(
            road: road, offset: offset, topRow: topRow.map { (id: $0.0, top: $0.1) },
            firstNote: firstNote, tolerance: tolerance)
    }

    /// Her report: at the top of the book the page stays at its top — on
    /// BOTH roads, whatever the row nearest the edge (the first chapter's
    /// heading under the title block, ~100 pt down).
    @Test func thePageAtItsTopIsLeftWhereItStandsOnEveryRoad() {
        for road in [Rule.Road.tagsSwitch, .width] {
            #expect(decide(road, offset: 0, topRow: ("chapter-1", 104), firstNote: .at(160)) == .leave, "\(road)")
            #expect(decide(road, offset: 1.5, topRow: ("chapter-1", 102), firstNote: .at(158)) == .leave,
                    "\(road): within the tolerance is the top")
            #expect(decide(road, offset: 0, topRow: ("page-1", 90), firstNote: .unreported) == .leave,
                    "\(road): nothing above the edge, whatever the rows say")
        }
    }

    /// The switch road: with no NOTE row above the top edge (the title block
    /// and headings only — a move never resizes them), the page stays.
    @Test func theSwitchLeavesThePageWhenNoNoteStandsAboveTheEdge() {
        // The first chapter's heading partly scrolled; its first card below.
        #expect(decide(.tagsSwitch, offset: 130, topRow: ("page-1", 36), firstNote: .at(36)) == .leave)
        // The first note exactly at the edge (a landed page): nothing above it
        // but the title block.
        #expect(decide(.tagsSwitch, offset: 120, topRow: ("page-1", 0), firstNote: .at(0)) == .leave)
        #expect(decide(.tagsSwitch, offset: 120, topRow: ("page-1", -1), firstNote: .at(-1)) == .leave,
                "within the tolerance of the edge is at it")
        // A book with no notes at all.
        #expect(decide(.tagsSwitch, offset: 40, topRow: ("chapter-2", 10), firstNote: .none) == .leave)
    }

    /// The switch road with a note above the edge: the row she was reading
    /// stays where it stood ON THE PAGE — at its own offset when it sat below
    /// the edge, at the edge (the shipped act, R2-2's case) when it was there.
    @Test func withANoteAboveTheEdgeTheRowSheWasReadingStaysWhereItStood() {
        #expect(decide(.tagsSwitch, offset: 70, topRow: ("page-2", 64), firstNote: .at(-60))
                == .keep(anchor: "page-2", top: 64))
        #expect(decide(.tagsSwitch, offset: 9000, topRow: ("page-29", 0.5), firstNote: .at(-8900))
                == .land(anchor: "page-29"), "a landed row stays at the edge — R2-2's act, unchanged")
        #expect(decide(.tagsSwitch, offset: 9000, topRow: ("page-29", 2), firstNote: .at(-8900))
                == .land(anchor: "page-29"), "the tolerance's own edge")
        #expect(decide(.tagsSwitch, offset: 9000, topRow: ("page-29", 30), firstNote: .unreported)
                == .keep(anchor: "page-29", top: 30), "an unreported first note may stand above")
    }

    /// The width road below the top keeps 13u2b UNIT 1's re-land exactly.
    @Test func theWidthRoadBelowTheTopKeepsItsReland() {
        #expect(decide(.width, offset: 130, topRow: ("page-1", 36), firstNote: .at(36)) == .land(anchor: "page-1"))
        #expect(decide(.width, offset: 9000, topRow: ("page-29", 0), firstNote: .at(-8900)) == .land(anchor: "page-29"))
    }

    /// No row has reported: nothing to keep.
    @Test func withNoTopRowNothingIsReLanded() {
        for road in [Rule.Road.tagsSwitch, .width] {
            #expect(decide(road, offset: 400, topRow: nil, firstNote: .at(-300)) == .leave, "\(road)")
        }
    }
}
