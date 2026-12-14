//
//  BookDropLineRuleTests.swift
//  VariorumTests
//
//  **The one rule for where a drag's lit line stands in a book**
//  (`BookDropLine`, R-1233-18 — a line shows exactly where the thing will
//  land, and nothing lights where the drop would change nothing). Pure: the
//  rule over a book's groups, read through the book's own planners. These are
//  the rule's specification; the faces' pins (`BookDropFaceTests`,
//  `BookPanelDropLineTests`) carry the red-on-old claims.
//

import Foundation
import Testing
import VariorumCore
@testable import Variorum

private let ruleStamp = Date(timeIntervalSince1970: 1_782_864_000)

private func section(_ id: String) -> ReadingSection {
    ReadingSection(id: id, readingId: "b", name: id, position: "a", createdAt: ruleStamp, updatedAt: ruleStamp)
}

private func entry(_ id: String, pinned: Bool = false) -> Queries.ReadingEntry {
    Queries.ReadingEntry(postID: id, title: id, entryDate: nil, sectionPath: nil, pinned: pinned)
}

/// A hand-ordered book: walk (w0, w1) · garden (g0, g1, g2) · harbour (h0,
/// h1), and — when `loose` — one note in no chapter (u), last in the
/// reading's order.
private struct Book {
    let sections = ["walk", "garden", "harbour"].map(section)
    let entries: [Queries.ReadingEntry]
    let assignments: [String: String]

    init(loose: Bool = false, pinned: Set<String> = []) {
        var entries = ["w0", "w1", "g0", "g1", "g2", "h0", "h1"].map { entry($0, pinned: pinned.contains($0)) }
        if loose { entries.append(entry("u")) }
        // The assembled order floats pinned notes first (`Queries.assembleReading`).
        self.entries = entries.filter(\.pinned) + entries.filter { !$0.pinned }
        assignments = ["w0": "walk", "w1": "walk", "g0": "garden", "g1": "garden", "g2": "garden",
                       "h0": "harbour", "h1": "harbour"]
    }

    var groups: BookDropLine.Groups {
        BookStructureModel.grouped(entries: entries, sections: sections, assignments: assignments)
    }

    func line(
        _ drag: BookStructureModel.BookDrag?, _ hover: BookDropLine.Hover,
        reposition: Bool = true, frozen: Bool = false
    ) -> BookDropLine? {
        BookDropLine.line(
            carrying: drag, over: hover, groups: groups, entries: entries,
            sections: sections, reposition: reposition, frozen: frozen)
    }
}

@Suite("R-1233-18 — the one rule for where a book drag's line stands")
struct BookDropLineRuleTests {
    @Test func aFrozenBookLightsNothing() {
        // ORACLE: a finished or sealed book (`frozen`) refuses every
        // order-changing drop (`reorderMembershipRow`, `reorderSectionRow`,
        // `assignSectionRow` all refuse on `reading.locked`), so no target
        // may light — the false-offer rule; the drop's own refusal still
        // speaks at the op (`notes/plans/vx-1232/batch-4-fixes.md`).
        let book = Book()
        #expect(book.line(.post("g0"), .note("w0"), frozen: true) == nil, "a note over a card")
        #expect(book.line(.post("g0"), .chapter("harbour"), frozen: true) == nil, "a note over a heading")
        #expect(book.line(.post("g0"), .end, frozen: true) == nil, "a note over the end zone")
        #expect(book.line(.chapter("harbour"), .chapter("walk"), frozen: true) == nil, "a chapter drag")
    }

    @Test func aNoteOverItsOwnRowOrTheNextLightsNothing() {
        let book = Book()
        #expect(book.line(.post("g0"), .note("g0")) == nil, "its own row: the drop changes nothing")
        #expect(book.line(.post("g0"), .note("g1")) == nil, "the row right after it: it would land where it stands")
        #expect(book.line(.post("g0"), .note("g2")) == .aboveNote("g2"))
        #expect(book.line(.post("g1"), .note("g0")) == .aboveNote("g0"))
        #expect(book.line(.post("g0"), .note("w0")) == .aboveNote("w0"), "another chapter's row")
        #expect(book.line(.post("g2"), .note("h0")) == .aboveNote("h0"))
    }

    @Test func aNoteOverAChaptersHeadingLightsUnderItsNameOnlyWhereItMoves() {
        let book = Book()
        #expect(book.line(.post("g0"), .chapter("garden")) == nil, "already first there")
        #expect(book.line(.post("g1"), .chapter("garden")) == .underChapterName("garden"))
        #expect(book.line(.post("g0"), .chapter("harbour")) == .underChapterName("harbour"))
    }

    @Test func aChapterOverANotesRowLightsTheBoundaryItLandsAt() {
        let book = Book()
        // The top half of walk: before walk.
        #expect(book.line(.chapter("harbour"), .note("w0")) == .beforeChapter("walk"))
        #expect(book.line(.chapter("walk"), .note("w0")) == nil, "onto itself")
        // The bottom half of walk: before garden — where walk already stands.
        #expect(book.line(.chapter("walk"), .note("w1")) == nil)
        #expect(book.line(.chapter("harbour"), .note("w1")) == .beforeChapter("garden"))
        // The bottom half of garden: before harbour.
        #expect(book.line(.chapter("harbour"), .note("g2")) == nil, "before itself")
        #expect(book.line(.chapter("walk"), .note("g2")) == .beforeChapter("harbour"))
        // The bottom half of the last chapter: the end.
        #expect(book.line(.chapter("walk"), .note("h1")) == .afterChapters)
        #expect(book.line(.chapter("harbour"), .note("h1")) == nil, "already last")
    }

    @Test func aChapterHeadingLightsOnlyWhereTheChapterMoves() {
        let book = Book()
        #expect(book.line(.chapter("walk"), .chapter("walk")) == nil, "itself")
        #expect(book.line(.chapter("walk"), .chapter("garden")) == nil, "the heading right after it")
        #expect(book.line(.chapter("walk"), .chapter("harbour")) == .beforeChapter("harbour"))
        #expect(book.line(.chapter("harbour"), .chapter("walk")) == .beforeChapter("walk"))
    }

    @Test func nothingInFlightLightsNothing() {
        let book = Book()
        for hover: BookDropLine.Hover in [.note("g1"), .chapter("garden"), .end] {
            #expect(book.line(nil, hover) == nil, "a foreign drag over \(hover)")
        }
    }

    @Test func theEndZoneLightsWhereTheThingLands() {
        let plain = Book()
        #expect(plain.line(.chapter("walk"), .end) == .afterChapters)
        #expect(plain.line(.chapter("harbour"), .end) == nil, "already last")
        #expect(plain.line(.post("g0"), .end) == .bookEnd, "no unfiled note: it lands last")

        let loose = Book(loose: true)
        #expect(loose.line(.post("g0"), .end) == .aboveNote("u"),
                "it keeps its place in the reading's order, before the unfiled note")
        #expect(loose.line(.post("u"), .end) == nil, "already unfiled")
        #expect(loose.line(.chapter("walk"), .end) == .afterChapters)
    }

    /// **RED ON OLD** (the rule before the stamp order's chapter light: a
    /// card of another chapter lit above itself, and a re-place inside the
    /// note's own chapter — which refuses with its road — lit where it was
    /// offered). In a stamp order a note joins another chapter where the
    /// order places it: the chapter lights whole, never a line above the
    /// card; inside its own chapter the drop moves nothing, so nothing lights.
    @Test func aStampOrderLightsTheChapterANoteJoinsAndNothingInsideItsOwn() {
        let book = Book()
        #expect(book.line(.post("g0"), .note("g2"), reposition: false) == nil,
                "a re-place inside its own chapter refuses with the road and moves nothing")
        #expect(book.line(.post("g0"), .note("g1"), reposition: false) == nil, "its own slot")
        #expect(book.line(.post("g0"), .note("w0"), reposition: false) == .intoChapter("walk"),
                "another chapter: it joins where the order places it — the chapter lights")
        #expect(book.line(.post("g0"), .note("h1"), reposition: false) == .intoChapter("harbour"))
        #expect(book.line(.post("g1"), .chapter("garden"), reposition: false) == nil,
                "its own chapter's heading: a re-place that moves nothing")
        // A JUSTIFIED FLIP (`notes/plans/vx-1232/batch-4-fixes.md`; this line
        // read `.underChapterName`): the heading answers what harbour's cards
        // answer for the same drop.
        #expect(book.line(.post("g0"), .chapter("harbour"), reposition: false) == .intoChapter("harbour"),
                "another chapter's heading: the chapter whole, where the order places the note")

        let loose = Book(loose: true)
        #expect(loose.line(.post("g0"), .note("u"), reposition: false) == .intoChapter(nil),
                "out of every chapter, among the unfiled notes where the order places it")
        #expect(loose.line(.post("u"), .note("g0"), reposition: false) == .intoChapter("garden"))
        // The hand order is untouched: another chapter's row names its slot.
        #expect(book.line(.post("g0"), .note("w0")) == .aboveNote("w0"))
    }

    /// The Book Panel reads the same rule: in a stamp order a note held over
    /// another chapter's row lights under that chapter's name (under
    /// "unfiled" for the notes outside every chapter), and nothing inside its
    /// own chapter.
    @Test func thePanelLightsTheChapterANoteJoinsInAStampOrder() {
        let book = Book(loose: true)
        let groups = book.groups
        let lines = BookPanelBrain.lines(groups)
        func panel(_ drag: BookPanelDrag, _ site: BookPanelBrain.DropSite) -> BookPanelBrain.DropLine? {
            BookPanelBrain.dropLine(
                drag, over: site, lines: lines, groups: groups, entries: book.entries,
                sections: book.sections, manualOrder: false, frozen: false)
        }
        #expect(panel(.note("g0"), .note("w0")) == .below(BookPanelBrain.Line.chapterID("walk")))
        #expect(panel(.note("g0"), .note("u")) == .below(BookPanelBrain.Line.unfiled.id))
        #expect(panel(.note("g0"), .note("g2")) == nil)
    }

    @Test func aPinnedRunsEdgeIsWhereTheNoteLands() {
        // g1 pinned: garden reads g1 · g0 · g2. An unpinned note over the
        // pinned row lands at the near edge of its own run — above g0.
        let book = Book(pinned: ["g1"])
        #expect(book.line(.post("g2"), .note("g1")) == .aboveNote("g0"))
        #expect(book.line(.post("g0"), .note("g1")) == nil, "g0 already stands at its run's edge")
        // The pinned note over an unpinned row lands at its run's END —
        // where it stands.
        #expect(book.line(.post("g1"), .note("g2")) == nil)
    }

    /// **RED ON OLD** (`notes/plans/vx-1232/batch-4-fixes.md` — a note over
    /// a chapter's heading always lit under the chapter's name). A note held
    /// over a chapter's heading lights where the drop lands it: under the
    /// name where that is the chapter's top; above the first unpinned note
    /// where pinned notes lead the chapter (an unpinned note lands below the
    /// pinned run); the chapter whole in a stamp order — what the chapter's
    /// cards light for the same drop.
    @Test func aNoteOverAChaptersHeadingLightsWhereItLands() {
        // g1 pinned: garden reads g1 · g0 · g2.
        let pinned = Book(pinned: ["g1"])
        #expect(pinned.line(.post("w0"), .chapter("garden")) == .aboveNote("g0"),
                "below the pinned run, where the note lands")
        #expect(pinned.line(.post("w0"), .chapter("harbour")) == .underChapterName("harbour"),
                "a chapter no pin leads: its top, under its name")

        let book = Book()
        #expect(book.line(.post("g0"), .chapter("harbour"), reposition: false)
                == book.line(.post("g0"), .note("h0"), reposition: false),
                "a stamp order: the heading and a card of the chapter light alike")
        #expect(book.line(.post("g0"), .chapter("harbour"), reposition: false) == .intoChapter("harbour"))
    }

    @Test func aPlanChangesOnlyWhenTheShownOrderMoves() {
        let groups = Book().groups
        func changes(_ plan: BookStructureModel.PostDropPlan, _ id: String) -> Bool {
            BookStructureModel.postDropChanges(plan, dragged: id, groups: groups)
        }
        #expect(!changes(.init(sectionID: "garden", before: "g1"), "g0"))
        #expect(changes(.init(sectionID: "garden", before: "g0"), "g1"))
        #expect(!changes(.init(sectionID: "garden", before: nil), "g0"))
        #expect(changes(.init(sectionID: "walk", before: nil), "g0"))
        #expect(changes(.init(sectionID: nil, before: nil), "g0"), "out of every chapter")
        #expect(changes(.init(sectionID: "garden", before: nil), "elsewhere"), "a note this book does not hold")
    }

    @Test func aChaptersLandingKeepsTheDragsNoOpRules() {
        let sections = Book().sections
        #expect(BookStructureModel.chapterLanding("walk", before: "walk", sections: sections) == nil)
        #expect(BookStructureModel.chapterLanding("walk", before: "garden", sections: sections) == nil)
        #expect(BookStructureModel.chapterLanding("walk", before: "harbour", sections: sections) == .before("harbour"))
        #expect(BookStructureModel.chapterLanding("walk", before: nil, sections: sections) == .end)
        #expect(BookStructureModel.chapterLanding("harbour", before: nil, sections: sections) == nil)
        #expect(BookStructureModel.chapterLanding("gone", before: nil, sections: sections) == nil)
    }
}
